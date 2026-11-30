-- ForeverGuide progress (plan §7.4, §7.5, §9): what is done, and where the player is.
--
-- Done-ness is derived from the game, with the site's rules (web/src/state/questProgress.ts
-- isStepDone). A manual tick or untick is a separate layer that wins until the game state of
-- that task's quests changes.
--
-- Cursor: the saved position in the route. It never moves back by itself, and it
-- only moves forward when a task is finished. Tasks that cannot be done yet (their
-- quest was skipped) are passed over for display only, so a quest log that is not
-- loaded yet cannot move it.
--
-- Speed: every quest of the guide has a number (its state) that is kept between updates. An
-- update reads only the quests in the log and the ones an event named, and looks again only
-- at the tasks of a quest whose number changed. An update without a change allocates nothing.
-- tests/reference/Progress.lua is the plain version of the same rules; tests/compare.lua
-- plays both side by side.

local _, NS = ...
local safe, isSecret = NS.safe, NS.isSecret
local Route, Loader = NS.Route, NS.Loader
local T = Route.T
local STEP, IDX, ACTIONS, SIM = T.STEP, T.IDX, T.ACTIONS, T.SIM
local floor = math.floor

local P = { ready = false, count = 0, touched = 0 }
NS.Progress = P

local LEFT_MAX = 40  -- open tasks of finished guides that are kept
local PRELOAD = 5    -- steps left in the guide when the next one starts to load
local LOOKS = 60     -- updates during which a quest that left the log is looked at again

local char, dungeons, chain
local guides = {}               -- guide id -> opened guide (see open)
local G                         -- the active one
local shown                     -- index of the task shown now
local passedOver = {}           -- guides the first placement has already ruled out
local previous                  -- guide left last: kept until the next one loads, for undo
local waiting = false           -- the route goes on in a guide that is not here yet
local pending = {}              -- quest id -> token: left the log, turn-in or abandon not known yet
local turnedIn = {}             -- quest id -> true: QUEST_TURNED_IN seen this session
local listeners = {}
local left = {}                 -- open tasks of finished guides, newest last (P.left)

-- What happened since the last update.
local dirty, dirtyN = {}, 0     -- quest ids an event named
local limbo = {}                -- quest id -> looks left: gone from the log, completed flag may be late
local allDirty, envDirty, xpDirty, flightsDirty = false, false, false, false
local wantLevel                 -- level named by PLAYER_LEVEL_UP, until UnitLevel says so too

-- Client reads ---------------------------------------------------------------

-- Client functions, looked up once at configure().
local isCompleted, logIndex, isReady, objectivesOf, entryCount, entryQuest, clock, secret

local function questApi(name)
    local fn = type(C_QuestLog) == "table" and C_QuestLog[name]
    return type(fn) == "function" and fn or nil
end

local function bindClient()
    isCompleted, logIndex = questApi("IsQuestFlaggedCompleted"), questApi("GetLogIndexForQuestID")
    isReady, objectivesOf = questApi("ReadyForTurnIn"), questApi("GetQuestObjectives")
    entryCount, entryQuest = questApi("GetNumQuestLogEntries"), questApi("GetQuestIDForLogIndex")
    clock = type(GetTime) == "function" and GetTime or nil
    secret = type(issecretvalue) == "function" and issecretvalue or nil
end

-- For the rare reads (level, hearthstone, XP, flight map).
local function read(fn, ...)
    local v = safe(fn, ...)
    if isSecret(v) then return nil end
    return v
end

local function finished(o)
    if type(o) ~= "table" then return false end
    local flag, got, want = o.finished, o.numFulfilled, o.numRequired
    if not (secret and secret(flag)) and flag == true then return true end
    if secret and (secret(got) or secret(want)) then return false end
    return type(want) == "number" and want > 0 and type(got) == "number" and got >= want
end

-- A quest's state is a number: 1 completed, 2 in the log, 4 ready to turn in, 8 * number of
-- objectives, 256 * bits of the finished ones. Counts are left out on purpose: a kill is not
-- a change of state.
local function doneBit(q)
    if not isCompleted then return 0 end
    local v = isCompleted(q)
    if secret and secret(v) then return 0 end
    return v == true and 1 or 0
end

local function logged(q)
    if not logIndex then return false end
    local v = logIndex(q)
    if secret and secret(v) then return false end
    return type(v) == "number" and v > 0
end

local function readyBit(q)
    if not isReady then return 0 end
    local v = isReady(q)
    if secret and secret(v) then return 0 end
    return v == true and 4 or 0
end

local function objectiveBits(q)
    local list = objectivesOf and objectivesOf(q)
    if secret and secret(list) then return 0 end
    if type(list) ~= "table" then return 0 end
    local n, bits, weight = #list, 0, 256
    if n > 31 then n = 31 end
    for i = 1, n do
        local o = list[i]
        -- The usual case written out: this runs for every quest in the log.
        if secret or type(o) ~= "table" or o.finished == true then
            if finished(o) then bits = bits + weight end
        else
            local got, want = o.numFulfilled, o.numRequired
            if type(want) == "number" and type(got) == "number" and got >= want and want > 0 then bits = bits + weight end
        end
        weight = weight * 2
    end
    return 8 * n + bits
end

local function fresh(q)
    local c = doneBit(q)
    if logged(q) then c = c + 2 + readyBit(q) + objectiveBits(q) end
    return c
end

local function code(q)
    local k = G and G.slot[q]
    return k and G.code[k] or fresh(q)
end

local function meta(q)
    return G and G.route.quests[q] or nil
end

local function isDone(c) return c % 2 == 1 end
local function isTaken(c) return c % 4 > 0 end
local function inLog(c) return c % 4 >= 2 end
local function isReadyCode(c) return c % 8 >= 4 end

-- The 1-based objective, or the only one the quest has.
local function objectiveMet(c, n)
    local count, bits = floor(c / 8) % 32, floor(c / 256)
    if count == 0 then return false end
    if count == 1 then return bits > 0 end
    return n ~= nil and n >= 1 and n <= count and floor(bits / 2 ^ (n - 1)) % 2 == 1
end

-- The same as text, for saved ticks: "D" completed, "R" ready, "L" in the log, plus the
-- finished objectives.
local function codeText(q)
    local c = code(q)
    local s = q .. (isDone(c) and "D" or "") .. (isReadyCode(c) and "R" or (inLog(c) and "L" or ""))
    local bits = floor(c / 256)
    for _ = 1, floor(c / 8) % 32 do
        s = s .. (bits % 2 == 1 and "1" or "0")
        bits = floor(bits / 2)
    end
    return s
end

-- Rules ----------------------------------------------------------------------

local function taken(q) return isTaken(code(q)) end

-- The alternative quest, or the quest this one only leads to, was taken.
local function excluded(q)
    local m = meta(q)
    if not m then return false end
    if m[7] and taken(m[7]) then return true end
    local others = m[6]
    if others then
        for i = 1, #others do
            if taken(others[i]) then return true end
        end
    end
    return false
end

local function siblingDone(q)
    local m = meta(q)
    local others = m and m[6]
    if others then
        for i = 1, #others do
            if isDone(code(others[i])) then return true end
        end
    end
    return false
end

-- kind ("A", "T", "C"), quest id, objective; nil when the action is not about a quest.
local function questOf(a)
    local k = a[1]
    if k == "A" or k == "T" then return k, a[2] end
    if k == "C" then return "C", a[2], a[3] end
    if k == "I" and a[4] then return "C", a[4], a[5] end
    return nil
end

local function satisfied(k, q, n)
    if excluded(q) then return true end
    local c = code(q)
    if isDone(c) then return true end
    if k == "T" or not inLog(c) then return false end
    return k == "A" or isReadyCode(c) or objectiveMet(c, n)
end

-- Game state that proves an action which is not about a quest.
local function flightKnown(place)
    for name in pairs(NS.char.flights) do
        if NS.placeMatches(place, name) then return true end
    end
    return false
end

local function proven(a)
    local k = a[1]
    if k == "H" then
        return NS.placeMatches(a[2], read(GetBindLocation))
    elseif k == "F" then
        return flightKnown(a[2])
    elseif k == "X" then
        local level = read(UnitLevel, "player")
        if type(level) ~= "number" then return false end
        if level ~= a[2] then return level > a[2] end
        if not a[3] then return true end
        local xp = read(UnitXP, "player")
        return type(xp) == "number" and xp >= a[3]
    end
    return false
end

-- "done", "na" (not needed: the other quest of a pair was taken) or "open".
local function derived(t)
    local quests, required, open = 0, 0, false
    for _, a in ipairs(t[ACTIONS]) do
        local k, q, n = questOf(a)
        if k then
            quests = quests + 1
            if not excluded(q) then required = required + 1 end
            if not satisfied(k, q, n) then open = true end
        end
    end
    if required > 0 then return open and "open" or "done" end
    if quests > 0 then
        for _, a in ipairs(t[ACTIONS]) do
            local k, q = questOf(a)
            if k and (not isDone(code(q)) or siblingDone(q)) then return "na" end
        end
        return "done"
    end
    -- No quest: done only when every action is proven. A trainer, a vendor or a plain
    -- waypoint is never ticked automatically.
    for _, a in ipairs(t[ACTIONS]) do
        if not proven(a) then return "open" end
    end
    return #t[ACTIONS] > 0 and "done" or "open"
end

local function taskSignature(t)
    local parts = {}
    for _, a in ipairs(t[ACTIONS]) do
        local k, q = questOf(a)
        if k then parts[#parts + 1] = codeText(q) end
    end
    return table.concat(parts, ",")
end

-- Manual layer: ticks[stepId][task index] = { done, sig = game state when set }.
local function override(t)
    local step = NS.char.ticks[t[STEP]]
    return type(step) == "table" and step[t[IDX]] or nil
end

local function setOverride(t, record)
    local step = NS.char.ticks[t[STEP]]
    if type(step) ~= "table" then
        step = {}
        NS.char.ticks[t[STEP]] = step
    end
    step[t[IDX]] = record
    if next(step) == nil then NS.char.ticks[t[STEP]] = nil end
end

local function status(t)
    local o = override(t)
    if o then return o.done and "done" or "open" end
    return derived(t)
end

-- The quest that was left behind and keeps this open task from being done, or nil.
local function blockedBy(i)
    local acceptAt, turninAt, slot = G.acceptAt, G.turninAt, G.slot
    for _, a in ipairs(G.tasks[i][ACTIONS]) do
        local k, q, n = questOf(a)
        if k and not satisfied(k, q, n) and not pending[q] then
            if k == "A" then
                local m = meta(q)
                local all, some = m and m[5], m and m[4]
                if all then
                    for _, p in ipairs(all) do
                        local at = turninAt[slot[p]]
                        if not isDone(code(p)) and not pending[p] and at and at < i then return p end
                    end
                end
                if some then
                    local any, behind = false, nil
                    for _, p in ipairs(some) do
                        if isDone(code(p)) or pending[p] then any = true end
                        local at = turninAt[slot[p]]
                        if at and at < i then behind = behind or p end
                    end
                    if behind and not any then return behind end
                end
            elseif not inLog(code(q)) then
                local at = acceptAt[slot[q]]
                if at and at < i then return q end
            end
        end
    end
    return nil
end

local function level()
    local l = read(UnitLevel, "player")
    return type(l) == "number" and l or 1
end

-- Port of isPassedStep (web/src/lib/passedSteps.ts) for a task of a step without quests.
-- Outgrown training, shopping and travel lies behind the character; a grind not reached, a
-- flight path still missing, or an arrival step with nothing done after it never does.
-- Whether a quest task of another step further on is done changes often, so it is not asked
-- here: the answer is never, always, or only with such a task.
local NEVER, ALWAYS, LATER = 0, 1, 2

local function outgrown(t, lvl)
    local head = G.route.steps[t[STEP]]
    if override(t) or Route.flag(head, "D") then return NEVER end
    if Route.flag(head, "A") then return LATER end
    for _, a in ipairs(t[ACTIONS]) do
        if a[1] == "X" and not proven(a) then return NEVER end
        if a[1] == "F" and next(NS.char.flights) ~= nil and not flightKnown(a[2]) then return NEVER end
    end
    local sim = t[SIM] and floor(t[SIM])
    if not sim then return NEVER end
    if NS.char.joinedLevel and sim < NS.char.joinedLevel then return ALWAYS end
    return lvl >= sim + 1 and LATER or NEVER
end

-- For a task without a quest: a quest task of another step further on is done. It is no place
-- to resume then (skipFlagsForGuide on the site). A task of the same step does not count: its
-- order is free. The tasks of a step are in one piece, so the last done one answers it.
local function isLater(i)
    return not G.backed[i] and G.lastDone > G.stepEnd[i]
end

-- ... and it counts as done. In a step that has quests, the other tasks go with them.
local function isPassed(i)
    if G.backed[i] then return false end
    if G.questStep[G.tasks[i][STEP]] then return isLater(i) end
    local o = G.old[i]
    return o == ALWAYS or (o == LATER and isLater(i))
end

-- An opened guide ----------------------------------------------------------------

-- The place of a quest in the guide's lists; a new one when it has none.
local function track(g, q)
    local k = g.slot[q]
    if not k then
        k = #g.quests + 1
        g.slot[q], g.quests[k], g.seen[k], g.head[k] = k, q, 0, 0
        g.acceptAt[k], g.turninAt[k] = false, false
    end
    return k
end

local function link(g, q, i)
    local k = track(g, q)
    local e = g.head[k]
    if e > 0 and g.task[e] == i then return end
    local n = #g.task + 1
    g.task[n], g.nextOf[n], g.head[k] = i, e, n
end

-- Filters the guide for this character and indexes it. Reads nothing from the client.
local function open(id, pack)
    local route = Route.build(id, char, dungeons, pack)
    local tasks = route.tasks
    local g = {
        id = id, route = route, tasks = tasks,
        quests = {}, slot = {},       -- quest ids that decide something in this guide; id -> k, its place there
        seen = {},                    -- k -> the update that last saw it in the log
        code = {},                    -- k -> state number
        log = {}, logN = 0, at = {},  -- the k of those in the log; k -> position there
        read = {},                    -- k -> when its objectives were read last
        head = {}, nextOf = {}, task = {}, -- k -> the tasks it decides (linked lists)
        acceptAt = {}, turninAt = {}, -- k -> index of its first accept / turn-in task
        questStep = {},               -- step id -> true: it has quest actions, seen by this character or not
        backed = {}, stepEnd = {},    -- task index -> has a quest; last task of its step
        st = {}, old = {},            -- task index -> status; NEVER / ALWAYS / LATER
        lastDone = 0,                 -- last quest task that is done
        stamp = 0, hidden = 0, pendingSum = 0, preloadAt = 1, hasXP = false,
    }
    for stepId, actions in pairs(route.dropped) do
        for _, a in ipairs(actions) do
            local k, q = questOf(a)
            if k then
                g.questStep[stepId] = true
                track(g, q)
            end
        end
    end
    for i, t in ipairs(tasks) do
        local backed = false
        for _, a in ipairs(t[ACTIONS]) do
            local k, q = questOf(a)
            if k then
                backed = true
                g.questStep[t[STEP]] = true
                link(g, q, i)
                local s = g.slot[q]
                if k == "A" and not g.acceptAt[s] then g.acceptAt[s] = i end
                if k == "T" and not g.turninAt[s] then g.turninAt[s] = i end
                local m = route.quests[q]
                if m then
                    for field = 4, 6 do
                        if m[field] then
                            for _, other in ipairs(m[field]) do
                                track(g, other)
                                if field == 6 then link(g, other, i) end
                            end
                        end
                    end
                    if m[7] then
                        link(g, m[7], i)
                    end
                end
            elseif a[1] == "X" then
                g.hasXP = true
            end
        end
        g.backed[i] = backed
    end
    local steps = 0
    for i = #tasks, 1, -1 do
        local same = tasks[i + 1] and tasks[i + 1][STEP] == tasks[i][STEP]
        g.stepEnd[i] = same and g.stepEnd[i + 1] or i
        if not same then steps = steps + 1 end
        if steps == PRELOAD + 1 then g.preloadAt = i end
    end
    return g
end

-- The guide, opened, or nil and why not ("wait", "reload", "failed").
local function need(id, how)
    if guides[id] then return guides[id] end
    local pack, why = Loader.get(id, how)
    if not pack then return nil, why end
    guides[id] = open(id, pack)
    return guides[id]
end

-- State of the active guide --------------------------------------------------------

local function setStatus(i)
    local s = status(G.tasks[i])
    G.st[i] = s
    P.touched = P.touched + 1
    if not G.backed[i] then return end
    if s == "done" then
        if i > G.lastDone then G.lastDone = i end
    elseif i == G.lastDone then
        local j = i - 1
        while j > 0 and not (G.backed[j] and G.st[j] == "done") do j = j - 1 end
        G.lastDone = j
    end
end

local function countFlights()
    local n = 0
    for _ in pairs(NS.char.flights) do n = n + 1 end
    return n
end

-- Level, hearthstone, flight paths and XP: what the tasks without quests depend on.
local function readEnv(force)
    local lvl, bind, flights = level(), read(GetBindLocation), countFlights()
    local xp = G.hasXP and read(UnitXP, "player") or nil
    if not force and lvl == G.level and bind == G.bind and xp == G.xp and flights == G.flights
        and G.joined == NS.char.joinedLevel then
        return
    end
    G.level, G.bind, G.xp, G.flights, G.joined = lvl, bind, xp, flights, NS.char.joinedLevel
    for i, t in ipairs(G.tasks) do
        if not G.backed[i] then
            setStatus(i)
            G.old[i] = outgrown(t, lvl)
        end
    end
end

local function dropStaleOverride(i)
    local t = G.tasks[i]
    local o = override(t)
    if not o or o.sig == taskSignature(t) then return false end
    setOverride(t, nil)
    return true
end

local function dropStaleOverrides()
    local other = false
    for i = 1, #G.tasks do
        if dropStaleOverride(i) then
            setStatus(i)
            if not G.backed[i] then other = true end
        end
    end
    if other then readEnv(true) end
end

-- Keeps a quest's new state; true when it differs.
local function store(k, c)
    if c == G.code[k] then return false end
    G.code[k] = c
    local at, q = G.at[k], G.quests[k]
    if inLog(c) then
        if not at then
            G.logN = G.logN + 1
            G.log[G.logN], G.at[k] = k, G.logN
        end
        limbo[q] = nil
    else
        if at then
            local lastOne = G.log[G.logN]
            G.log[at], G.at[lastOne] = lastOne, at
            G.log[G.logN], G.at[k] = nil, false
            G.logN = G.logN - 1
            if not isDone(c) then limbo[q] = LOOKS end
        end
        if isDone(c) then limbo[q], turnedIn[q] = nil, nil end
    end
    return true
end

-- Looks again at the tasks this quest decides.
local function touch(k)
    local e = G.head[k]
    while e > 0 do
        local i = G.task[e]
        dropStaleOverride(i)
        setStatus(i)
        e = G.nextOf[e]
    end
end

local function pendingNow()
    local sum = 0
    for q in pairs(pending) do
        if G.slot[q] then sum = sum + q end
    end
    return sum
end

local function clearDirty()
    dirtyN, allDirty, envDirty, xpDirty, flightsDirty = 0, false, false, false, false
end

-- Has something other than a quest changed since the last update?
local function otherChanged()
    return G.level ~= G.sawLevel or G.bind ~= G.sawBind or G.flights ~= G.sawFlights
        or pendingNow() ~= G.pendingSum or (G.shownXP and read(UnitXP, "player") ~= G.sawXP)
end

-- Reads everything again: a guide that becomes the active one, a click, a loading screen.
-- True when a quest changed.
local function readAll()
    clearDirty()
    local changed, now = false, clock and clock() or nil
    for k, q in ipairs(G.quests) do
        G.at[k] = G.at[k] or false
        if store(k, fresh(q)) then changed = true end
        G.read[k] = now and G.at[k] and now or G.read[k] or false
    end
    G.lastDone = 0
    readEnv(true)
    for i = 1, #G.tasks do
        if G.backed[i] then setStatus(i) end
    end
    return changed
end

local lookAgain = false
local function lateUpdate()
    lookAgain = false
    P.recompute()
end

-- A quest in the log: ready and objectives. GetQuestObjectives makes new tables every time, so
-- at most once a second a quest; what was put off is read when the second is over.
local function readLogged(q, k, c, now, lastRead)
    local n = c % 4 + readyBit(q)
    local last = now and lastRead[k]
    if last and now >= last and now - last < 1 then
        if not lookAgain and C_Timer and C_Timer.After then
            lookAgain = true
            C_Timer.After(1, lateUpdate)
        end
        return n + c - c % 8
    end
    if now then lastRead[k] = now end
    return n + objectiveBits(q)
end

local function reread(q)
    local k = G.slot[q]
    if k and store(k, fresh(q)) then
        touch(k)
        G.changed = true
    end
end

-- Marks the quests in the log, from the log itself. False when the client cannot list them, or
-- when quests under a closed header (which are not listed) may have changed: all are asked then.
local function listLog()
    if not (entryCount and entryQuest) then return false end
    local entries, total = entryCount()
    if secret and (secret(entries) or secret(total)) then return false end
    if type(entries) ~= "number" then return false end
    local stamp, listed, seen, codes, slot = G.stamp + 1, 0, G.seen, G.code, G.slot
    G.stamp = stamp
    for i = 1, entries do
        local q = entryQuest(i)
        if secret and secret(q) then return false end
        if type(q) == "number" and q > 0 then
            listed = listed + 1
            local k = slot[q]
            if k then
                seen[k] = stamp
                if codes[k] % 4 < 2 then reread(q) end
            end
        end
    end
    local hidden = type(total) == "number" and total > listed and total or 0
    if hidden == G.hidden then return true end
    G.hidden = hidden
    return hidden == 0
end

-- What changed since the last update? Reads the quests in the log, the ones an event named
-- and the ones whose turn-in is not certain yet; nothing else.
local function refresh()
    G.changed = false
    local listed = listLog()
    local log, seen, codes, lastRead, stamp, quests = G.log, G.seen, G.code, G.read, G.stamp, G.quests
    local now = clock and clock()
    for i = G.logN, 1, -1 do
        local k = log[i]
        local q, c = quests[k], codes[k]
        local n
        if (listed and seen[k] == stamp) or logged(q) then
            n = readLogged(q, k, c, now, lastRead)
        else
            n = fresh(q)
        end
        if n ~= c then
            store(k, n)
            touch(k)
            G.changed = true
        end
    end
    if not listed then
        for k = 1, #quests do
            local q = quests[k]
            if codes[k] % 4 < 2 and logged(q) then reread(q) end
        end
    end
    for i = 1, dirtyN do reread(dirty[i]) end
    for q in pairs(pending) do reread(q) end
    for q, n in pairs(limbo) do
        limbo[q] = n > 1 and G.slot[q] and n - 1 or nil
        reread(q)
    end
    local changed = G.changed
    if envDirty or wantLevel then
        local lvl = level()
        if wantLevel and lvl >= wantLevel then wantLevel = nil end
        if lvl ~= G.sawLevel or read(GetBindLocation) ~= G.sawBind then changed = true end
    end
    if xpDirty and G.shownXP and read(UnitXP, "player") ~= G.sawXP then changed = true end
    if flightsDirty and countFlights() ~= G.sawFlights then changed = true end
    if pendingNow() ~= G.pendingSum then changed = true end
    clearDirty()
    return changed
end

-- Cursor ---------------------------------------------------------------------

local function saveCursor(i)
    local t = G.tasks[i]
    NS.char.cursor = {
        pack = G.id,
        step = t and t[STEP] or nil,
        idx = t and t[IDX] or nil,
        finished = not t or nil,
    }
end

local function cursorIndex()
    local c = NS.char.cursor
    if c.finished then return #G.tasks + 1 end
    return Route.locate(G.route, c.step, c.idx)
end

local function activate(g)
    if G and G ~= g then previous = G.id end
    G, shown = g, nil
    readAll()
end

-- Only the active guide stays opened; one more stays built.
local function keepOnly(other)
    local keep = { [G.id] = true }
    if other then keep[other] = true end
    for id in pairs(guides) do
        if id ~= G.id then guides[id] = nil end
    end
    Loader.settle(chain, G.id, keep)
end

-- Finished and open quest actions of a task (a stop with one missed quest is mostly done).
local function tally(t)
    local done, open = 0, 0
    for _, a in ipairs(t[ACTIONS]) do
        local k, q, n = questOf(a)
        if k and not excluded(q) then
            if satisfied(k, q, n) then done = done + 1 else open = open + 1 end
        end
    end
    return done, open
end

-- First position for a character that already played: the split of the route with
-- the fewest open quest actions before it and finished ones after it.
local function frontier()
    local after, before = 0, 0
    for _, t in ipairs(G.tasks) do after = after + tally(t) end
    local best, bestCost = 1, after
    for i, t in ipairs(G.tasks) do
        local done, open = tally(t)
        after, before = after - done, before + open
        if before + after < bestCost then best, bestCost = i + 1, before + after end
    end
    return best
end

-- First position on the chain. A guide whose levels are behind the character is not opened.
local function place()
    local id = char.start
    while id do
        local nextId = Route.next(id)
        if not (nextId and (passedOver[id] or level() > NS.data.packs[id][3])) then
            local g, why = need(id, "need")
            if not g then return false, why, id end
            activate(g)
            local i = frontier()
            if not nextId or i <= #G.tasks then
                saveCursor(i)
                return true
            end
            passedOver[id] = true
        end
        id = nextId
    end
    return false
end

-- /fg level: the cursor goes to the first task the route reaches at this level. The index
-- knows the highest level in a guide, so guides below it stay closed.
local function seek()
    local wanted, id = NS.char.startLevel, char.start
    while id do
        local nextId, top = Route.next(id), NS.data.packs[id][7]
        if not nextId or not top or top >= wanted then
            local g, why = need(id, "asked")
            if not g then return false, why, id end
            local found = not nextId and #g.tasks + 1 or nil
            for i, t in ipairs(g.tasks) do
                if t[SIM] and t[SIM] >= wanted then
                    found = i
                    break
                end
            end
            if found then
                if G ~= g then activate(g) end
                saveCursor(found)
                shown = nil
                return true
            end
        end
        id = nextId
    end
    return false
end

-- First finished-run end from c, and the first task after it that can be done now.
local function scan(c)
    local st, n = G.st, #G.tasks
    while c <= n and (st[c] ~= "open" or isLater(c) or isPassed(c)) do c = c + 1 end
    for i = c, n do
        if st[i] == "open" and not isLater(i) and not isPassed(i) and not blockedBy(i) then return c, i end
    end
    return c, nil
end

-- The quest the player abandoned while it was the current task: offer it again.
local function reacceptIndex()
    local q = NS.char.reaccept
    local i = q and G.slot[q] and G.acceptAt[G.slot[q]]
    if not i or taken(q) or G.st[i] ~= "open" then
        NS.char.reaccept = nil
        return nil
    end
    return i
end

-- The open tasks of a guide that was finished stay, as whole rows (plan §5.4): its tables go.
local function keepLeft()
    for i, t in ipairs(G.tasks) do
        if G.st[i] == "open" and not isPassed(i) and not blockedBy(i) then
            local metas = {}
            for _, a in ipairs(t[ACTIONS]) do
                local k, q = questOf(a)
                if k then metas[q] = meta(q) or {} end
            end
            left[#left + 1] = { pack = G.id, title = G.route.title, task = t, quests = metas }
            if #left > LEFT_MAX then table.remove(left, 1) end
        end
    end
end

local tellReload

local function advance()
    waiting = false
    local again = reacceptIndex()
    if again then
        shown = again
        return
    end
    local c = cursorIndex()
    if shown and shown >= c and G.tasks[shown] and G.st[shown] ~= "open" then
        c = shown + 1
    end
    local i
    c, i = scan(c)
    -- The next pack starts only when this one is really finished: blocked tasks alone
    -- (c still inside the pack) could be a quest log that is not loaded yet.
    local nextId = c > #G.tasks and Route.next(G.id)
    while nextId do
        local g, why = need(nextId, "need")
        if not g then
            waiting = true
            if why == "reload" then tellReload(nextId) end
            break
        end
        keepLeft()
        activate(g)
        c, i = scan(1)
        nextId = c > #G.tasks and Route.next(G.id)
    end
    saveCursor(c)
    shown = i
end

-- Recompute ------------------------------------------------------------------

-- The next guide loads when few steps are left in this one.
local function preload()
    local nextId = Route.next(G.id)
    if not nextId or (shown or cursorIndex()) < G.preloadAt then return end
    previous = nil
    keepOnly(nextId)
    Loader.get(nextId, waiting and "need" or "early")
end

local told
function tellReload(id)
    Loader.reloadFor = id
    if told == id then return end
    told = id
    local m = NS.data.packs[id]
    NS.msg("type /reload to go to " .. (m and m[1] or id) .. ": it was dropped to save memory.")
end

-- Makes a guide the active one. False when none is here (yet).
local function openCursor()
    local c = NS.char.cursor
    if type(c) == "table" and c.pack and NS.data.packs[c.pack] then
        local g, why = need(c.pack, "need")
        if not g then
            if why == "reload" then tellReload(c.pack) end
            return false
        end
        activate(g)
        if cursorIndex() then return true end
    end
    local ok, why, id = place()
    if ok then return true end
    if why == "reload" then tellReload(id) end
    G = nil
    return false
end

-- Where /fg level wants to go. True when it arrived.
local function trySeek()
    local ok, why, id = seek()
    if ok or (why ~= "wait" and why ~= "reload") then NS.char.startLevel = nil end
    if why == "reload" then tellReload(id) end
    return ok
end

-- Returns true when something changed.
function P.recompute(force)
    if not P.ready then return false end
    local before = G
    local full = NS.char.startLevel ~= nil and trySeek()
    if not G then
        if NS.char.startLevel and Loader.pending() then return false end
        if not openCursor() then return false end
        full = true
    elseif not full then
        if force or allDirty then
            full = readAll() or force or otherChanged()
            if not full then return false end
        elseif refresh() then
            readEnv()
        else
            return false
        end
    end
    if full then dropStaleOverrides() end
    for q in pairs(NS.char.abandoned) do
        if taken(q) then NS.char.abandoned[q] = nil end
    end
    local opened = G
    advance()
    if G ~= opened then dropStaleOverrides() end
    local seeking = NS.char.startLevel ~= nil -- its guides are still coming in
    if G ~= before and not seeking then keepOnly(previous) end
    local t = shown and G.tasks[shown]
    G.shownXP = false
    if t then
        for _, a in ipairs(t[ACTIONS]) do
            if a[1] == "X" then G.shownXP = true end
        end
    end
    G.sawLevel, G.sawBind, G.sawFlights = G.level, G.bind, G.flights
    G.sawXP = G.shownXP and read(UnitXP, "player") or nil
    G.pendingSum = pendingNow()
    if not seeking then preload() end
    P.count = P.count + 1
    for _, fn in ipairs(listeners) do safe(fn) end
    return true
end

-- Called by the Loader, each in a frame of its own.
function P.opened(id, pack)
    if not guides[id] then guides[id] = open(id, pack) end
end
function P.arrived(how)
    if how ~= "early" or waiting then P.recompute(true) end
end

function P.onChange(fn) listeners[#listeners + 1] = fn end

-- Event edges: what may have changed. The next update looks at just that.
function P.markQuest(q)
    if type(q) ~= "number" then return end
    for i = 1, dirtyN do
        if dirty[i] == q then return end
    end
    dirtyN = dirtyN + 1
    dirty[dirtyN] = q
end
function P.markAll() allDirty = true end
function P.markEnv(newLevel)
    envDirty = true
    if type(newLevel) == "number" then wantLevel = newLevel end
end

-- XP: a kill or a turn-in. Only the task on show can care: it asks for XP, or one of its quests
-- was turned in without being in the log and without QUEST_TURNED_IN. True when it does.
function P.markXP()
    xpDirty = true
    local t = G and shown and G.tasks[shown]
    if not t then return false end
    local care = G.shownXP
    for _, a in ipairs(t[ACTIONS]) do
        local k, q = questOf(a)
        if k and code(q) % 4 == 0 then
            P.markQuest(q)
            care = true
        end
    end
    return care
end

-- The task to show; nil when the route is finished, unknown or not loaded.
function P.current()
    return G and shown and G.tasks[shown] or nil
end

function P.finished()
    return G ~= nil and not waiting and NS.char.cursor.finished == true
end

-- Id of the guide the player is waiting for, or nil; the second value says it waits for the
-- end of a fight.
function P.loading()
    if not P.ready or (G and not waiting and not NS.char.startLevel) then return nil end
    return Loader.pending()
end
function P.isWaiting() return waiting end

function P.route() return G and G.route or nil end
P.status = status

function P.handoffURL()
    return "https://theforeverproject.app" .. (NS.data and NS.data.handoff and "/guide/" .. NS.data.handoff or "")
end

-- Site step: done when all of its quest tasks are. Other tasks only count when the step has
-- no quest task, as in isStepDone, and then a passed one counts as done. Quest actions this
-- character does not see count too, as on the site.
function P.stepDone(stepId)
    if not G then return false end
    readEnv()
    for _, a in ipairs(G.route.dropped[stepId] or {}) do
        local k, q, n = questOf(a)
        if k and not satisfied(k, q, n) then return false end
    end
    local quests, questsDone, others, othersDone = 0, 0, 0, 0
    for i, t in ipairs(G.tasks) do
        if t[STEP] == stepId then
            local s = status(t)
            if not G.backed[i] then
                others, othersDone = others + 1, othersDone + ((s == "done" or isPassed(i)) and 1 or 0)
            elseif s ~= "na" then
                quests, questsDone = quests + 1, questsDone + (s == "done" and 1 or 0)
            end
        end
    end
    if quests > 0 then return quests == questsDone end
    return others > 0 and others == othersDone
end

-- For tests: lets the guide left last go before its time.
function P.forgetPrevious()
    previous = nil
    if G then keepOnly(nil) end
end

-- For tests: the steps without quests of a guide that count as passed. Opens that guide.
function P.passedSteps(packId)
    local out, notPassed = {}, {}
    local pack = Loader.now(packId)
    if not pack then return out end
    activate(open(packId, pack))
    for i, t in ipairs(G.tasks) do
        if not isPassed(i) then notPassed[t[STEP]] = true end
    end
    for i, t in ipairs(G.tasks) do
        if t[IDX] == 1 and isPassed(i) and not notPassed[t[STEP]] and not G.questStep[t[STEP]] then out[#out + 1] = t[STEP] end
    end
    return out
end

-- Open tasks behind the cursor (not the one shown), newest first: { task, abandoned = quest id or nil }.
function P.behind()
    local out = {}
    if not G then return out end
    readEnv()
    for i = math.min(cursorIndex() - 1, #G.tasks), 1, -1 do
        local t = G.tasks[i]
        if i ~= shown and status(t) == "open" and not isPassed(i) and not blockedBy(i) then
            local gone
            for _, a in ipairs(t[ACTIONS]) do
                if a[1] == "A" and NS.char.abandoned[a[2]] then gone = a[2] end
            end
            out[#out + 1] = { task = t, abandoned = gone }
        end
    end
    return out
end

-- Tasks left open in guides finished this session, newest first: { pack, title, task, quests =
-- quest id -> meta }. One whose quests are all done by now is gone from it.
function P.left()
    local out = {}
    for n = #left, 1, -1 do
        local quests, undone = 0, 0
        for q in pairs(left[n].quests) do
            quests = quests + 1
            if not isDone(fresh(q)) then undone = undone + 1 end
        end
        if quests > 0 and undone == 0 then
            table.remove(left, n)
        else
            out[#out + 1] = left[n]
        end
    end
    return out
end

-- Manual layer: done true / false, or nil to go back to what the game says.
function P.tick(t, done)
    if not G or not t then return end
    if done == nil then
        setOverride(t, nil)
    else
        readAll()
        setOverride(t, { done = done and true or false, sig = taskSignature(t) })
    end
    P.recompute(true)
end

-- Takes a manual tick back and returns to the position it was made from.
function P.undo(t, cursor)
    setOverride(t, nil)
    NS.char.cursor = cursor
    if G and cursor and G.id == cursor.pack then
        shown = nil
    else
        previous = G and G.id or previous
        G, shown = nil, nil
    end
    P.recompute(true)
end

-- Leaves the shown task behind without ticking it.
function P.skip()
    if not G or not shown then return end
    if NS.char.reaccept then
        NS.char.reaccept = nil
    else
        saveCursor(shown + 1)
    end
    shown = nil
    P.recompute(true)
end

-- Reads race, class, starting zone and dungeon setting again; keeps the position, unless
-- the cursor is in a guide that is not on this start's line.
function P.configure()
    bindClient()
    char = Route.character()
    dungeons = NS.char.dungeons and true or false
    if NS.char.joinedLevel == nil then
        local l = read(UnitLevel, "player")
        if type(l) == "number" and l > 0 then NS.char.joinedLevel = l end
    end
    chain = char.start and NS.data.chains and NS.data.chains[char.start] or nil
    local cursor = NS.char.cursor
    if chain and type(cursor) == "table" and cursor.pack then
        local on = false
        for _, id in ipairs(chain) do
            if id == cursor.pack then on = true end
        end
        if not on then NS.char.cursor = nil end
    end
    previous = G and G.id or previous
    guides, passedOver, waiting, told = {}, {}, false, nil
    G, shown, Loader.reloadFor = nil, nil, nil
end

-- Cursor to the first task the route reaches at this level.
function P.start(wanted)
    if not P.ready or not char.start then return false end
    NS.char.reaccept = nil
    NS.char.startLevel = wanted
    P.recompute(true)
    return true
end

-- Quest removal: turned in, or abandoned? -------------------------------------
-- QUEST_TURNED_IN can be late or missing, so ask the completed flag for 60 s.

local WAITS = { 1, 2, 4, 8, 15, 30 }

local function abandon(q)
    local m = meta(q)
    local wasCurrent = false
    local t = P.current()
    for _, a in ipairs(t and t[ACTIONS] or {}) do
        local k, id = questOf(a)
        if k and k ~= "A" and id == q then wasCurrent = true end
    end
    NS.char.abandoned[q] = true
    if wasCurrent and G.slot[q] and G.acceptAt[G.slot[q]] then NS.char.reaccept = q end
    NS.msg("abandoned " .. (m and m[3] or ("quest " .. q)) .. ", its step is open again.")
    P.recompute(true)
end

local function verify(q, token, n)
    if pending[q] ~= token then return end
    if isTaken(fresh(q)) or turnedIn[q] then
        pending[q] = nil
        P.markQuest(q)
        P.recompute()
    elseif not WAITS[n] then
        pending[q] = nil
        abandon(q)
    elseif C_Timer and C_Timer.After then
        C_Timer.After(WAITS[n], function() verify(q, token, n + 1) end)
    else
        pending[q] = nil
    end
end

function P.questRemoved(q)
    P.markQuest(q)
    local k = G and q and G.slot[q]
    if not k or not (G.acceptAt[k] or G.turninAt[k]) then return end
    local token = {}
    pending[q] = token
    verify(q, token, 1)
end

function P.questTurnedIn(q)
    if not q then return end
    turnedIn[q] = true
    P.markQuest(q)
    if G and G.slot[q] and not isDone(code(q)) then limbo[q] = LOOKS end
end

function P.questAccepted(q)
    if not q then return end
    pending[q] = nil
    turnedIn[q] = nil
    P.markQuest(q)
end

-- Flight paths are only readable while the flight map is open: remember them.
function P.readFlights()
    if type(C_TaxiMap) ~= "table" then return end
    local map = read(GetTaxiMapID)
    local nodes = map and read(C_TaxiMap.GetAllTaxiNodes, map)
    if type(nodes) ~= "table" then return end
    local unreachable = Enum and Enum.FlightPathState and Enum.FlightPathState.Unreachable or 2
    for _, node in ipairs(nodes) do
        local name, st = node.name, node.state
        if not isSecret(name) and not isSecret(st) and type(name) == "string"
            and type(st) == "number" and st ~= unreachable then
            NS.char.flights[name] = true
            flightsDirty = true
        end
    end
end
