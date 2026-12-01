-- Test only, never shipped: the phase 3 version of this file, frozen. tests/compare.lua plays
-- the addon against it. Do not edit.

-- ForeverGuide progress (plan §7.4, §7.5): what is done, and where the player is.
--
-- Done-ness is derived from the game every time, with the site's rules
-- (web/src/state/questProgress.ts isStepDone). A manual tick or untick is a
-- separate layer that wins until the game state of that task's quests changes.
--
-- Cursor: the saved position in the route. It never moves back by itself, and it
-- only moves forward when a task is finished. Tasks that cannot be done yet (their
-- quest was skipped) are passed over for display only, so a quest log that is not
-- loaded yet cannot move it.

local _, NS = ...
local safe, isSecret = NS.safe, NS.isSecret
local Route = NS.Route
local T = Route.T
local STEP, IDX, ACTIONS, SIM = T.STEP, T.IDX, T.ACTIONS, T.SIM

local P = { ready = false, count = 0 }
NS.Progress = P

local char, dungeons
local route                     -- Route.build result of the active pack
local questStep = {}            -- step id -> true: it has quest actions, seen by this character or not
local tracked = {}              -- quest ids whose state decides something in this pack
local acceptAt, turninAt = {}, {} -- quest id -> index of its first accept / turn-in task
local cache = {}                -- quest id -> state, for the current recompute
local signature                 -- game state at the last recompute
local pending = {}              -- quest id -> token: left the log, turn-in or abandon not known yet
local turnedIn = {}             -- quest id -> true: QUEST_TURNED_IN seen this session
local shown                     -- index of the task shown now
local listeners = {}

-- Client reads ---------------------------------------------------------------

local function read(fn, ...)
    local v = safe(fn, ...)
    if isSecret(v) then return nil end
    return v
end

local function state(q)
    local s = cache[q]
    if s then return s end
    s = { done = false, log = false, ready = false, objectives = nil }
    cache[q] = s
    local Q = C_QuestLog
    if type(Q) ~= "table" then return s end
    s.done = read(Q.IsQuestFlaggedCompleted, q) == true
    local index = read(Q.GetLogIndexForQuestID, q)
    s.log = type(index) == "number" and index > 0
    if s.log then
        s.ready = read(Q.ReadyForTurnIn, q) == true
        local o = read(Q.GetQuestObjectives, q)
        if type(o) == "table" then s.objectives = o end
    end
    return s
end

local function meta(q)
    return NS.data and NS.data.quests and NS.data.quests[q] or nil
end

local function finished(o)
    if type(o) ~= "table" then return false end
    local flag, got, want = o.finished, o.numFulfilled, o.numRequired
    if not isSecret(flag) and flag == true then return true end
    if isSecret(got) or isSecret(want) then return false end
    return type(want) == "number" and want > 0 and type(got) == "number" and got >= want
end

-- The 1-based objective, or the only one the quest has.
local function objectiveMet(s, n)
    local list = s.objectives
    if not list or #list == 0 then return false end
    if #list == 1 then return finished(list[1]) end
    return n ~= nil and finished(list[n])
end

-- "L" in the log, "R" ready, "D" completed, plus the finished objectives. Counts
-- are left out on purpose: a kill is not a change of state.
local function code(q)
    local s = state(q)
    local c = (s.done and "D" or "") .. (s.ready and "R" or (s.log and "L" or ""))
    for _, o in ipairs(s.objectives or {}) do c = c .. (finished(o) and "1" or "0") end
    return q .. c
end

-- Rules ----------------------------------------------------------------------

local function taken(q)
    local s = state(q)
    return s.done or s.log
end

-- The alternative quest, or the quest this one only leads to, was taken.
local function excluded(q)
    local m = meta(q)
    if not m then return false end
    if m[7] and taken(m[7]) then return true end
    for _, id in ipairs(m[6] or {}) do
        if taken(id) then return true end
    end
    return false
end

local function siblingDone(q)
    local m = meta(q)
    for _, id in ipairs(m and m[6] or {}) do
        if state(id).done then return true end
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

local function questBacked(t)
    for _, a in ipairs(t[ACTIONS]) do
        if questOf(a) then return true end
    end
    return false
end

local function satisfied(k, q, n)
    if excluded(q) then return true end
    local s = state(q)
    if s.done then return true end
    if k == "T" or not s.log then return false end
    return k == "A" or s.ready or objectiveMet(s, n)
end

-- Game state that proves an action which is not about a quest.
local function flightKnown(place)
    for name in pairs(NS.char.flights) do
        if NS.placeMatches(place, name) then return true end
    end
    return false
end

local function proven(a, sim)
    local k = a[1]
    -- Phase 11: a class trainer was visited.
    if k == "L" then
        local v = NS.char.trained or {}
        sim = math.floor(sim or 0)
        return math.max(v.level or 0, v.stop or 0) >= sim and NS.char.trained ~= nil or (v.next or 0) > sim
    end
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
            if k and (not state(q).done or siblingDone(q)) then return "na" end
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

local function taskSignature(t)
    local parts = {}
    for _, a in ipairs(t[ACTIONS]) do
        local k, q = questOf(a)
        if k then parts[#parts + 1] = code(q) end
        if a[1] == "L" then parts[#parts + 1] = "L" .. (NS.char.trained and NS.char.trained.n or 0) end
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

local function dropStaleOverrides()
    for _, t in ipairs(route.tasks) do
        local o = override(t)
        if o and o.sig ~= taskSignature(t) then setOverride(t, nil) end
    end
end

local function status(t)
    local o = override(t)
    if o then return o.done and "done" or "open" end
    return derived(t)
end

-- The quest that was left behind and keeps this open task from being done, or nil.
local function blockedBy(i)
    for _, a in ipairs(route.tasks[i][ACTIONS]) do
        local k, q, n = questOf(a)
        if k and not satisfied(k, q, n) and not pending[q] then
            if k == "A" then
                local m = meta(q) or {}
                for _, p in ipairs(m[5] or {}) do
                    if not state(p).done and not pending[p] and turninAt[p] and turninAt[p] < i then return p end
                end
                local any, behind = false, nil
                for _, p in ipairs(m[4] or {}) do
                    if state(p).done or pending[p] then any = true end
                    if turninAt[p] and turninAt[p] < i then behind = behind or p end
                end
                if behind and not any then return behind end
            elseif not state(q).log and acceptAt[q] and acceptAt[q] < i then
                return q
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
-- later: a quest task of another step further on is done.
local function outgrown(t, later)
    local head = route.steps[t[STEP]]
    if override(t) or Route.flag(head, "D") then return false end
    if Route.flag(head, "A") then return later end
    for _, a in ipairs(t[ACTIONS]) do
        if a[1] == "X" and not proven(a) then return false end
        if a[1] == "F" and next(NS.char.flights) ~= nil and not flightKnown(a[2]) then return false end
    end
    local sim = t[SIM] and math.floor(t[SIM])
    if not sim then return false end
    if NS.char.joinedLevel and sim < NS.char.joinedLevel then return true end
    if t[ACTIONS][1] and t[ACTIONS][1][1] == "L" then return false end
    return later and level() >= sim + 1
end

-- For every task without a quest: passed (counts as done) and later (a quest task of another
-- step further on is done, so it is no place to resume, skipFlagsForGuide on the site). A
-- task of the same step does not count: its order is free. In a step that has quests, the
-- other tasks go with it.
local function passedFlags()
    local passed, skip, nearest, several = {}, {}, nil, false
    local train, lastDone = 9999, 0 -- the next training task; the last quest task that is done
    for i, t in ipairs(route.tasks) do
        if questBacked(t) and status(t) == "done" then lastDone = i end
    end
    for i = #route.tasks, 1, -1 do
        local t = route.tasks[i]
        if not questBacked(t) then
            local later = several or (nearest ~= nil and nearest ~= t[STEP])
            local a = t[ACTIONS][1]
            if a and a[1] == "L" then
                passed[i] = (outgrown(t, false) or lastDone > train) or nil
                train = i
            elseif questStep[t[STEP]] then
                passed[i] = later or nil
            else
                passed[i] = outgrown(t, later) or nil
            end
            skip[i] = a and a[1] == "L" and passed[i] or not (a and a[1] == "L") and (later or passed[i])
        elseif status(t) == "done" then
            if nearest and nearest ~= t[STEP] then several = true end
            nearest = t[STEP]
        end
    end
    return passed, skip
end

-- Cursor ---------------------------------------------------------------------

local function saveCursor(i)
    local t = route.tasks[i]
    NS.char.cursor = {
        pack = route.id,
        step = t and t[STEP] or nil,
        idx = t and t[IDX] or nil,
        finished = not t or nil,
    }
end

local function cursorIndex()
    local c = NS.char.cursor
    if c.finished then return #route.tasks + 1 end
    return Route.locate(route, c.step, c.idx)
end

local function load(packId)
    route = Route.build(packId, char, dungeons)
    tracked, acceptAt, turninAt, questStep, shown = {}, {}, {}, {}, nil
    if not route then return false end
    for stepId, actions in pairs(route.dropped) do
        for _, a in ipairs(actions) do
            local k, q = questOf(a)
            if k then
                questStep[stepId] = true
                tracked[q] = true
            end
        end
    end
    for i, t in ipairs(route.tasks) do
        for _, a in ipairs(t[ACTIONS]) do
            local k, q = questOf(a)
            if k then
                questStep[t[STEP]] = true
                tracked[q] = true
                if k == "A" and not acceptAt[q] then acceptAt[q] = i end
                if k == "T" and not turninAt[q] then turninAt[q] = i end
                local m = meta(q) or {}
                for field = 4, 6 do
                    for _, id in ipairs(m[field] or {}) do tracked[id] = true end
                end
                if m[7] then tracked[m[7]] = true end
            end
        end
    end
    return true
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
    for _, t in ipairs(route.tasks) do after = after + tally(t) end
    local best, bestCost = 1, after
    for i, t in ipairs(route.tasks) do
        local done, open = tally(t)
        after, before = after - done, before + open
        if before + after < bestCost then best, bestCost = i + 1, before + after end
    end
    return best
end

local function place()
    local id = char.start
    if not id or not load(id) then return false end
    local i = frontier()
    local nextId = Route.next(id)
    while nextId and (i > #route.tasks or level() > NS.data.packs[route.id][3]) do
        load(nextId)
        i = frontier()
        nextId = Route.next(nextId)
    end
    saveCursor(i)
    return true
end

-- First finished-run end from c, and the first task after it that can be done now.
local function scan(c)
    local _, skip = passedFlags()
    while route.tasks[c] and (status(route.tasks[c]) ~= "open" or skip[c]) do c = c + 1 end
    for i = c, #route.tasks do
        if status(route.tasks[i]) == "open" and not skip[i] and not blockedBy(i) then return c, i end
    end
    return c, nil
end

-- The quest the player abandoned while it was the current task: offer it again.
local function reacceptIndex()
    local q = NS.char.reaccept
    local i = q and acceptAt[q]
    if not i or taken(q) or status(route.tasks[i]) ~= "open" then
        NS.char.reaccept = nil
        return nil
    end
    return i
end

local function advance()
    local again = reacceptIndex()
    if again then
        shown = again
        return
    end
    local c = cursorIndex()
    if shown and shown >= c and route.tasks[shown] and status(route.tasks[shown]) ~= "open" then
        c = shown + 1
    end
    local i
    c, i = scan(c)
    -- The next pack starts only when this one is really finished: blocked tasks alone
    -- (c still inside the pack) could be a quest log that is not loaded yet.
    local nextId = c > #route.tasks and Route.next(route.id)
    while nextId do
        load(nextId)
        c, i = scan(1)
        nextId = c > #route.tasks and Route.next(route.id)
    end
    saveCursor(c)
    shown = i
end

-- Recompute ------------------------------------------------------------------

local function snapshot()
    local parts = {}
    for q in pairs(tracked) do
        parts[#parts + 1] = code(q) .. (pending[q] and "?" or "")
    end
    for name in pairs(NS.char.flights) do parts[#parts + 1] = name end
    table.sort(parts)
    parts[#parts + 1] = tostring(level())
    parts[#parts + 1] = "L" .. (NS.char.trained and NS.char.trained.n or 0)
    parts[#parts + 1] = tostring(read(GetBindLocation))
    -- XP changes with every kill: only look at it when the shown task asks for it.
    local t = shown and route.tasks[shown]
    for _, a in ipairs(t and t[ACTIONS] or {}) do
        if a[1] == "X" then parts[#parts + 1] = tostring(read(UnitXP, "player")) end
    end
    return table.concat(parts, "|")
end

-- Returns true when something changed.
function P.recompute(force)
    if not P.ready then return false end
    cache = {}
    if not route then
        local c = NS.char.cursor
        local known = type(c) == "table" and c.pack and load(c.pack) and cursorIndex()
        if not known and not place() then
            route = nil
            return false
        end
        force = true
    end
    if not force and snapshot() == signature then return false end
    dropStaleOverrides()
    for q in pairs(NS.char.abandoned) do
        if taken(q) then NS.char.abandoned[q] = nil end
    end
    local before = route
    advance()
    if route ~= before then dropStaleOverrides() end
    signature = snapshot()
    P.count = P.count + 1
    for _, fn in ipairs(listeners) do safe(fn) end
    return true
end

function P.onChange(fn) listeners[#listeners + 1] = fn end

-- The task to show; nil when the route is finished, unknown or not loaded.
function P.current()
    return route and shown and route.tasks[shown] or nil
end

function P.finished()
    return route ~= nil and NS.char.cursor.finished == true
end

function P.route() return route end
P.status = status

function P.handoffURL()
    return "https://theforeverproject.app" .. (NS.data and NS.data.handoff and "/guide/" .. NS.data.handoff or "")
end

-- Site step: done when all of its quest tasks are. Other tasks only count when the step has
-- no quest task, as in isStepDone, and then a passed one counts as done. Quest actions this
-- character does not see count too, as on the site.
function P.stepDone(stepId)
    for _, a in ipairs(route and route.dropped[stepId] or {}) do
        local k, q, n = questOf(a)
        if k and not satisfied(k, q, n) then return false end
    end
    local passed = route and passedFlags()
    local quests, questsDone, others, othersDone = 0, 0, 0, 0
    for i, t in ipairs(route and route.tasks or {}) do
        if t[STEP] == stepId then
            local s = status(t)
            if not questBacked(t) then
                others, othersDone = others + 1, othersDone + ((s == "done" or passed[i]) and 1 or 0)
            elseif s ~= "na" then
                quests, questsDone = quests + 1, questsDone + (s == "done" and 1 or 0)
            end
        end
    end
    if quests > 0 then return quests == questsDone end
    return others > 0 and others == othersDone
end

-- For tests: the steps without quests of a guide that count as passed. Opens that guide.
function P.passedSteps(packId)
    cache = {}
    local out, open = {}, {}
    if not load(packId) then return out end
    local passed = passedFlags()
    for i, t in ipairs(route.tasks) do
        if not passed[i] then open[t[STEP]] = true end
    end
    for i, t in ipairs(route.tasks) do
        if t[IDX] == 1 and passed[i] and not open[t[STEP]] and not questStep[t[STEP]] then out[#out + 1] = t[STEP] end
    end
    return out
end

-- Open tasks behind the cursor (not the one shown), newest first: { task, abandoned = quest id or nil }.
function P.behind()
    local out = {}
    if not route then return out end
    local passed = passedFlags()
    for i = math.min(cursorIndex() - 1, #route.tasks), 1, -1 do
        local t = route.tasks[i]
        if i ~= shown and status(t) == "open" and not passed[i] and not blockedBy(i) then
            local gone
            for _, a in ipairs(t[ACTIONS]) do
                if a[1] == "A" and NS.char.abandoned[a[2]] then gone = a[2] end
            end
            out[#out + 1] = { task = t, abandoned = gone }
        end
    end
    return out
end

-- Manual layer: done true / false, or nil to go back to what the game says.
function P.tick(t, done)
    if not route or not t then return end
    cache = {}
    if done == nil then
        setOverride(t, nil)
    else
        setOverride(t, { done = done and true or false, sig = taskSignature(t) })
    end
    P.recompute(true)
end

-- Takes a manual tick back and returns to the position it was made from.
function P.undo(t, cursor)
    setOverride(t, nil)
    NS.char.cursor = cursor
    route, shown = nil, nil
    P.recompute(true)
end

-- Leaves the shown task behind without ticking it.
function P.skip()
    if not route or not shown then return end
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
    char = Route.character()
    dungeons = NS.char.dungeons and true or false
    if NS.char.joinedLevel == nil then
        local l = read(UnitLevel, "player")
        if type(l) == "number" and l > 0 then NS.char.joinedLevel = l end
    end
    local chain = char.start and NS.data.chains and NS.data.chains[char.start]
    local cursor = NS.char.cursor
    if chain and type(cursor) == "table" and cursor.pack then
        local on = false
        for _, id in ipairs(chain) do
            if id == cursor.pack then on = true end
        end
        if not on then NS.char.cursor = nil end
    end
    route, shown = nil, nil
end

-- Cursor to the first task the route reaches at this level.
function P.start(wanted)
    if not P.ready then return false end
    local id = char.start
    if not id then return false end
    NS.char.reaccept = nil
    while id do
        load(id)
        for i, t in ipairs(route.tasks) do
            if t[SIM] and t[SIM] >= wanted then
                saveCursor(i)
                P.recompute(true)
                return true
            end
        end
        id = Route.next(id)
    end
    saveCursor(#route.tasks + 1)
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
    if wasCurrent and acceptAt[q] then NS.char.reaccept = q end
    NS.msg("abandoned " .. (m and m[3] or ("quest " .. q)) .. ", its step is open again.")
    P.recompute(true)
end

local function verify(q, token, n)
    if pending[q] ~= token then return end
    cache = {}
    local s = state(q)
    if s.done or s.log or turnedIn[q] then
        pending[q] = nil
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
    if not route or not q or not (acceptAt[q] or turninAt[q]) then return end
    local token = {}
    pending[q] = token
    verify(q, token, 1)
end

function P.questTurnedIn(q)
    if q then turnedIn[q] = true end
end

function P.questAccepted(q)
    if not q then return end
    pending[q] = nil
    turnedIn[q] = nil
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
        end
    end
end
