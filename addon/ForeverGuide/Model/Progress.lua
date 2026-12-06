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

local _, NS = ...
local safe = NS.safe
local read, ask = NS.State.read, NS.State.ask
local Route, Loader = NS.Route, NS.Loader
local T = Route.T
local STEP, IDX, ACTIONS, SIM = T.STEP, T.IDX, T.ACTIONS, T.SIM
local floor = math.floor

-- The rest of it is rarely used: ForeverGuide_Cold.
local P = NS.cold("Progress", { open = 1, keepLeft = 1, stepDone = 1, behind = 1, left = 1, abandon = 1, signature = 1,
    openCursor = 1, tellReload = 1, start = 1, place = 1 })
P.ready, P.count, P.touched = false, 0, 0
P.told, P.focus = false, false -- the task the planner shows, when it is not the next one
NS.Progress = P

local BOTH = 220   -- tasks: the guide left last stays for an undo while it and the next one have no more together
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

-- A class trainer's list was opened and closed (ForeverGuide_Train): at this stop's level or above, or nothing new had come by then.
-- What the player bought is the player's business.
local function visits()
    local v = NS.char.trained
    return v and v.n or 0
end
local function trained(sim)
    local v = NS.char.trained
    sim = floor(sim or 0)
    return v ~= nil and ((v.level or 0) >= sim or (v.stop or 0) >= sim or (v.next or 0) > sim)
end

-- Money to pay a trainer with. A client that does not say counts as having some.
local function hasMoney()
    local m = read(GetMoney)
    return type(m) ~= "number" or m > 0
end

-- Is there anything for the class trainer now? Before the first visit: from level 2 (level 1 has nothing new and no money).
-- After a visit: from the level its list showed as coming next, or else any level above that visit. Never with an empty purse.
local function trainingDue(lvl)
    if not hasMoney() then return false end
    local v = NS.char.trained
    if v == nil then return lvl >= 2 end
    local nextLevel = tonumber(v.next)
    if nextLevel then return lvl >= nextLevel end
    local at = tonumber(v.level)
    return at ~= nil and lvl > at
end

local function proven(a, sim)
    local k = a[1]
    if k == "L" then return trained(sim) end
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
        if not proven(a, t[SIM]) then return "open" end
    end
    return #t[ACTIONS] > 0 and "done" or "open"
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

-- Index of a quest's first accept / turn-in task in the guide.
local function acceptAt(q)
    local k = G.slot[q]
    local i = k and floor(G.info[k] / 1024) % 1024 or 0
    return i > 0 and i or nil
end
local function turninAt(q)
    local k = G.slot[q]
    local i = k and G.info[k] % 1024 or 0
    return i > 0 and i or nil
end

local cursorIndex, aside

-- An objective task of quest q before task i that the route has left open behind it (skipped, or behind the cursor):
-- what comes after it for q cannot be done. Asked only for a quest in the log that is not ready.
local function objectiveLeft(q, i)
    local k = G.slot[q]
    local e = k and floor(G.info[k] / 1048576) or 0
    local c
    while e > 0 do
        local j = G.link[e] % 1024
        if j < i and G.st[j] == "open" then
            for _, a in ipairs(G.tasks[j][ACTIONS]) do
                local kind, id, n = questOf(a)
                if kind == "C" and id == q and not satisfied(kind, id, n) then
                    c = c or cursorIndex() or 1
                    if j < c or aside(j) then return true end
                end
            end
        end
        e = (G.link[e] - j) / 1024
    end
    return false
end

-- The quest that was left behind and keeps this open task from being done, or nil.
local function blockedBy(i)
    local postponed = NS.char.postponed
    for _, a in ipairs(G.tasks[i][ACTIONS]) do
        local k, q, n = questOf(a)
        if k and not satisfied(k, q, n) and not pending[q] then
            if k ~= "A" and (postponed[q] or 0) > 0 and not isReadyCode(code(q)) then return q end
            if k == "A" then
                local m = meta(q)
                local all, some = m and m[5], m and m[4]
                if all then
                    for _, p in ipairs(all) do
                        local at = turninAt(p)
                        if not isDone(code(p)) and not pending[p] and at and at < i then return p end
                    end
                end
                if some then
                    local any, behind = false, nil
                    for _, p in ipairs(some) do
                        if isDone(code(p)) or pending[p] then any = true end
                        local at = turninAt(p)
                        if at and at < i then behind = behind or p end
                    end
                    if behind and not any then return behind end
                end
            elseif not inLog(code(q)) then
                local at = acceptAt(q)
                if at and at < i then return q end
            elseif k == "T" and not isReadyCode(code(q)) and floor(code(q) / 8) % 32 > 0 and objectiveLeft(q, i) then
                return q
            end
        end
    end
    return nil
end

-- The level an open task waits for: its quest, or one it needs, was put off by the planner (§7.2). Else nil.
local function deferred(i)
    if next(NS.char.postponed) == nil then return nil end
    local q = blockedBy(i)
    local n = q and NS.char.postponed[q] or 0
    if not q or n > 0 then return q and n end
    local j = inLog(code(q)) and turninAt(q) or acceptAt(q)
    return j and j < i and deferred(j) or nil
end

-- The route goes on without this task: skipped by hand, or put off.
function aside(i)
    local t, skipped = G.tasks[i], NS.char.skipped
    return next(skipped) ~= nil and skipped[t[STEP] .. "#" .. t[IDX]] == true or deferred(i) ~= nil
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
    if t[ACTIONS][1] and t[ACTIONS][1][1] == "L" then
        -- Nothing to train yet: hidden, until a level or money makes it due (readEnv looks again).
        if not trainingDue(lvl) then return ALWAYS end
        return NS.char.joinedLevel and sim < NS.char.joinedLevel and ALWAYS or NEVER
    end
    if NS.char.joinedLevel and sim < NS.char.joinedLevel then return ALWAYS end
    return lvl >= sim + 1 and LATER or NEVER
end

-- For a task without a quest: a quest task of another step further on is done. It is no place
-- to resume then (skipFlagsForGuide on the site). A task of the same step does not count: its
-- order is free. The tasks of a step are in one piece, so the last done one answers it.
local function isLater(i)
    local last = G.last[i]
    if G.train[i] then return false end
    return last and G.lastDone > (last < 0 and -last or last)
end

-- ... and it counts as done. In a step that has quests, the other tasks go with them.
local function isPassed(i)
    local last = G.last[i]
    if not last then return false end
    -- Training is not carried away by what is done after it, only by the stop for the next training.
    local train = G.train[i]
    if train then return G.old[i] == ALWAYS or G.lastDone > train end
    if last < 0 then return isLater(i) end
    local o = G.old[i]
    return o == ALWAYS or (o == LATER and isLater(i))
end

-- Only a way to somewhere: a step without quests that flies, hearths, arrives or is named "to-...". Once the route is past
-- it, nobody goes back for it. (A step that is only text may be a job, like training.)
local function isTravel(g, i)
    local t, last = g.tasks[i], g.last[i]
    local head = g.route.steps[t[STEP]]
    if not last or last < 0 or Route.flag(head, "D") then return false end
    for _, a in ipairs(t[ACTIONS]) do
        if a[1] ~= "Y" and a[1] ~= "S" then return false end
    end
    return #t[ACTIONS] > 0 or Route.flag(head, "A") or t[STEP]:find(":to-", 1, true) ~= nil
end

-- An opened guide ----------------------------------------------------------------

-- The guide, opened, or nil and why not ("wait", "reload", "failed").
local function need(id, how)
    if guides[id] then return guides[id] end
    local pack, why = Loader.get(id, how)
    if not pack then return nil, why end
    guides[id] = P.open(id, pack, char, dungeons)
    return guides[id]
end

-- State of the active guide --------------------------------------------------------

local function setStatus(i)
    local s = status(G.tasks[i])
    G.st[i] = s
    P.touched = P.touched + 1
    if G.last[i] then return end
    if s == "done" then
        if i > G.lastDone then G.lastDone = i end
    elseif i == G.lastDone then
        local j = i - 1
        while j > 0 and (G.last[j] or G.st[j] ~= "done") do j = j - 1 end
        G.lastDone = j
    end
end

local function countFlights()
    local n = 0
    for _ in pairs(NS.char.flights) do n = n + 1 end
    return n
end

local function dropStaleOverride(i)
    local t = G.tasks[i]
    local o = override(t)
    if not o or o.sig == P.signature(t) then return false end
    setOverride(t, nil)
    return true
end

-- Level, hearthstone, flight paths and XP: what the tasks without quests depend on.
local function readEnv(force)
    local lvl, bind, flights = level(), read(GetBindLocation), countFlights()
    local xp = G.hasXP and read(UnitXP, "player") or nil
    local seen, purse = visits(), hasMoney()
    if not force and lvl == G.level and seen == G.visits and bind == G.bind and xp == G.xp and flights == G.flights
        and G.joined == NS.char.joinedLevel and purse == G.purse then
        return
    end
    G.visits, G.purse = seen, purse
    G.level, G.bind, G.xp, G.flights, G.joined = lvl, bind, xp, flights, NS.char.joinedLevel
    for i, t in ipairs(G.tasks) do
        if G.last[i] then
            if G.train[i] then dropStaleOverride(i) end
            setStatus(i)
            G.old[i] = outgrown(t, lvl)
        end
    end
end

local function dropStaleOverrides()
    local other = false
    for i = 1, #G.tasks do
        if dropStaleOverride(i) then
            setStatus(i)
            if G.last[i] then other = true end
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
            G.log[G.logN], G.at[k] = nil, nil
            G.logN = G.logN - 1
            if not isDone(c) then limbo[q] = LOOKS end
        end
        if isDone(c) then limbo[q], turnedIn[q] = nil, nil end
    end
    return true
end

-- Looks again at the tasks this quest decides.
local function touch(k)
    local e = floor(G.info[k] / 1048576)
    while e > 0 do
        local i = G.link[e] % 1024
        dropStaleOverride(i)
        setStatus(i)
        e = (G.link[e] - i) / 1024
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
    return G.level ~= G.sawLevel or G.bind ~= G.sawBind or G.flights ~= G.sawFlights or visits() ~= G.sawVisits
        or hasMoney() ~= G.sawPurse
        or pendingNow() ~= G.pendingSum or (G.shownXP and read(UnitXP, "player") ~= G.sawXP)
end

-- Reads everything again: a guide that becomes the active one, a click, a loading screen.
-- True when a quest changed.
local function readAll()
    clearDirty()
    local changed, now = false, clock and clock() or nil
    for k, q in ipairs(G.quests) do
        if store(k, fresh(q)) then changed = true end
        if now and G.at[k] then G.read[k] = now end
    end
    G.lastDone = 0
    readEnv(true)
    for i = 1, #G.tasks do
        if not G.last[i] then setStatus(i) end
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
        if lvl ~= G.sawLevel or visits() ~= G.visits or read(GetBindLocation) ~= G.sawBind or hasMoney() ~= G.sawPurse then changed = true end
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

function cursorIndex()
    local c = NS.char.cursor
    if not c then return nil end
    if c.finished then return #G.tasks + 1 end
    return Route.locate(G.route, c.step, c.idx)
end

local function activate(g)
    if G and G ~= g then previous = G.id end
    G, shown = g, nil
    readAll()
end

-- Only the active guide stays opened; one more stays built, when the two are small enough.
local function keepOnly(other)
    local D = NS.data.packs
    if other == previous and D[other] and D[G.id] and (D[other][5] or 0) + (D[G.id][5] or 0) > BOTH then other = nil end
    local keep = { [G.id] = true }
    if other then keep[other] = other == previous and "left" or true end
    for id in pairs(guides) do
        if id ~= G.id then guides[id] = nil end
    end
    Loader.settle(chain, G.id, keep)
end

-- First finished-run end from c, and the first task after it that can be done now.
local function scan(c)
    local st, n = G.st, #G.tasks
    while c <= n and (st[c] ~= "open" or isLater(c) or isPassed(c) or aside(c)) do c = c + 1 end
    for i = c, n do
        if st[i] == "open" and not isLater(i) and not isPassed(i) and not blockedBy(i) and not aside(i) then return c, i end
    end
    return c, nil
end

-- The quest the player abandoned while it was the current task: offer it again.
local function reacceptIndex()
    local q = NS.char.reaccept
    local i = q and acceptAt(q)
    if not i or taken(q) or G.st[i] ~= "open" then
        NS.char.reaccept = nil
        return nil
    end
    return i
end

-- The player plays the next guide already: at its level, having accepted quests this guide does not have while it was
-- the active one (NS.char.strange), and with quests the next guide accepts taken (in the log or turned in). Open tasks
-- here, skipped quests or a quest offered again do not keep them here then. Only then is the next guide opened to look:
-- quests carried from an earlier guide (the 20-60 guides turn some in a guide later) never count, so playing the
-- route never opens it early. A quest log that is not loaded yet says nothing.
local AHEAD = 3
local function strangers()
    local s, n = NS.char.strange, 0
    if type(s) ~= "table" or s.id ~= G.id then return 0 end
    for q in pairs(s) do
        if q ~= "id" and (doneBit(q) == 1 or logged(q)) then n = n + 1 end
    end
    return n
end

local function outrun(nextId)
    local m = NS.data.packs[nextId]
    if strangers() < AHEAD or not m or level() < floor(m[8] or m[2] or 99) then return false end
    if not G.ahead then
        G.ahead, previous = true, nil -- as preload does: the next guide stays when it is opened
        keepOnly(nextId)
    end
    local g = need(nextId, "need")
    if not g then return false end
    local n = 0
    for k, q in ipairs(g.quests) do
        if floor(g.info[k] / 1024) % 1024 > 0 and not G.slot[q] and (doneBit(q) == 1 or logged(q)) then
            n = n + 1
            if n >= AHEAD then return true end
        end
    end
    return false
end

local function advance()
    waiting = false
    local nextId = Route.next(G.id)
    local gone = nextId and outrun(nextId)
    local again = not gone and reacceptIndex()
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
    -- (c still inside the pack) could be a quest log that is not loaded yet. Or when the player plays it already.
    if gone then
        NS.char.reaccept = nil
        NS.msg("you have quests of " .. (NS.data.packs[nextId][1] or nextId) .. " already: the guide goes on there.")
    end
    nextId = (gone or c > #G.tasks) and nextId
    while nextId do
        local g, why = need(nextId, "need")
        if not g then
            waiting = true
            if why == "reload" then P.tellReload(nextId) end
            break
        end
        P.keepLeft(G, left)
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
    if not G.ahead then
        G.ahead, previous = true, nil
        keepOnly(nextId)
    end
    Loader.get(nextId, waiting and "need" or "early")
end

-- NS.char.place = { guide, how, when }: where a suggestion goes; NS.char.startLevel: where /fg level does.
local function seeking() return NS.char.startLevel ~= nil or NS.char.place ~= nil end

-- Where /fg level or a suggestion wants to go. True when it arrived.
local function trySeek()
    local ok, why, id = ask("seek")
    if ok then shown = nil end
    if ok or (why ~= "wait" and why ~= "reload") then NS.char.startLevel, NS.char.place = nil, nil end
    if why == "reload" then P.tellReload(id) end
    return ok
end

-- Returns true when something changed.
function P.recompute(force)
    if not P.ready then return false end
    local before = G
    local full = seeking() and trySeek()
    if not G then
        if seeking() and Loader.pending() then return false end
        if not P.openCursor() then
            G = nil
            return false
        end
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
    local coming = seeking() -- its guides are still coming in
    if G ~= before and not coming then keepOnly(previous) end
    local t = shown and G.tasks[shown]
    G.shownXP = false
    if t then
        for _, a in ipairs(t[ACTIONS]) do
            if a[1] == "X" then G.shownXP = true end
        end
    end
    G.sawVisits, G.sawPurse = G.visits, G.purse
    G.sawLevel, G.sawBind, G.sawFlights = G.level, G.bind, G.flights
    G.sawXP = G.shownXP and read(UnitXP, "player") or nil
    G.pendingSum = pendingNow()
    if not coming then preload() end
    P.count = P.count + 1
    for _, fn in ipairs(listeners) do safe(fn) end
    return true
end

-- Called by the Loader, each in a frame of its own.
function P.opened(id, pack)
    if not guides[id] then guides[id] = P.open(id, pack, char, dungeons) end
end
function P.arrived(how)
    if how ~= "early" or waiting then P.recompute(true) end
end

-- For the decision code (ForeverGuide_Suggest): the first position, /fg level and suggestions are decided there.
P.inner = { need = need, activate = activate, saveCursor = saveCursor, scan = scan, questOf = questOf, excluded = excluded,
    satisfied = satisfied, isTaken = isTaken, level = level, isPassed = isPassed, blockedBy = blockedBy, status = status,
    meta = meta, code = code, fresh = fresh, readEnv = readEnv, cursorIndex = cursorIndex, acceptAt = acceptAt, left = left, deferred = deferred, ask = ask,
    aside = aside, isTravel = isTravel, visits = visits, trainingDue = trainingDue }
function P.inner.at() return G, char, passedOver, shown, dungeons end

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
    local t = G and (P.focus or shown and G.tasks[shown])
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
    if not P.ready or (G and not waiting and not seeking()) then return nil end
    return Loader.pending()
end
function P.isWaiting() return waiting end

function P.route() return G and G.route or nil end
P.status = status

function P.handoffURL()
    return "https://theforeverproject.app" .. (NS.data and NS.data.handoff and "/guide/" .. NS.data.handoff or "")
end

-- For tests: lets the guide left last go before its time.
function P.forgetPrevious()
    previous = nil
    if G then keepOnly(nil) end
end

-- Manual layer: done true / false, or nil to go back to what the game says.
function P.tick(t, done)
    if not G or not t then return end
    if done == nil then
        setOverride(t, nil)
    else
        readAll()
        setOverride(t, { done = done and true or false, sig = P.signature(t) })
    end
    P.recompute(true)
end

-- Takes a manual tick back and returns to the position it was made from. open: also against what the game says.
function P.undo(t, cursor, open)
    setOverride(t, open and { done = false, sig = P.signature(t) } or nil)
    P.back(cursor)
end

-- Returns to a position.
function P.back(cursor)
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

-- Moves the position to the i-th task.
function P.jump(i)
    if not G then return end
    NS.char.reaccept, shown = nil, nil
    saveCursor(i)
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
    guides, passedOver, waiting, P.told = {}, {}, false, false
    G, shown, Loader.reloadFor = nil, nil, nil
end

-- Quest removal: turned in, or abandoned? -------------------------------------
-- QUEST_TURNED_IN can be late or missing, so ask the completed flag for 60 s.

local WAITS = { 1, 2, 4, 8, 15, 30 }

local function verify(q, token, n)
    if pending[q] ~= token then return end
    if not G then -- the guide was changed while it was not known yet
        pending[q] = nil
    elseif isTaken(fresh(q)) or turnedIn[q] then
        pending[q] = nil
        P.markQuest(q)
        P.recompute()
    elseif not WAITS[n] then
        pending[q] = nil
        P.abandon(q)
    elseif C_Timer and C_Timer.After then
        C_Timer.After(WAITS[n], function() verify(q, token, n + 1) end)
    else
        pending[q] = nil
    end
end

function P.questRemoved(q)
    P.markQuest(q)
    local k = G and q and G.slot[q]
    if not k or G.info[k] % 1048576 == 0 then return end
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
    -- A quest this guide does not have, taken while it is the one played: see outrun.
    if G and type(q) == "number" and not G.slot[q] then
        local s = NS.char.strange
        if type(s) ~= "table" or s.id ~= G.id then
            s = { id = G.id }
            NS.char.strange = s
        end
        s[q] = true
    end
end

function P.markFlights() flightsDirty = true end
