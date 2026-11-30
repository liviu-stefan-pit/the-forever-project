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
local STEP, IDX, ACTIONS = T.STEP, T.IDX, T.ACTIONS

local P = { ready = false, count = 0 }
NS.Progress = P

local char, style, dungeons
local route                     -- Route.build result of the active pack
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
local function proven(t, a)
    local k = a[1]
    if k == "H" then
        return NS.placeMatches(NS.places.home[t[STEP]], read(GetBindLocation))
    elseif k == "F" then
        for name in pairs(NS.char.flights) do
            if NS.placeMatches(NS.places.flight[t[STEP]], name) then return true end
        end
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
        if not proven(t, a) then return "open" end
    end
    return #t[ACTIONS] > 0 and "done" or "open"
end

local function taskSignature(t)
    local parts = {}
    for _, a in ipairs(t[ACTIONS]) do
        local k, q = questOf(a)
        if k then parts[#parts + 1] = code(q) end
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

-- Tasks without a quest (trainer, travel) before a later finished quest task are
-- behind the player. A task of the same step does not count: its order is free.
local function passedFlags()
    local passed, nearest, several = {}, nil, false
    for i = #route.tasks, 1, -1 do
        local t = route.tasks[i]
        if not questBacked(t) then
            if several or (nearest and nearest ~= t[STEP]) then passed[i] = true end
        elseif status(t) == "done" then
            if nearest and nearest ~= t[STEP] then several = true end
            nearest = t[STEP]
        end
    end
    return passed
end

-- Cursor ---------------------------------------------------------------------

local function level()
    local l = read(UnitLevel, "player")
    return type(l) == "number" and l or 1
end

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
    route = Route.build(packId, char, style, dungeons)
    tracked, acceptAt, turninAt, shown = {}, {}, {}, nil
    if not route then return false end
    for i, t in ipairs(route.tasks) do
        for _, a in ipairs(t[ACTIONS]) do
            local k, q = questOf(a)
            if k then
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
    local id = Route.start(char)
    if not id or not load(id) then return false end
    local i = frontier()
    local nextId = Route.next(id, style)
    while nextId and (i > #route.tasks or level() > NS.data.packs[route.id][3]) do
        load(nextId)
        i = frontier()
        nextId = Route.next(nextId, style)
    end
    saveCursor(i)
    return true
end

-- First finished-run end from c, and the first task after it that can be done now.
local function scan(c, passed)
    while route.tasks[c] and (status(route.tasks[c]) ~= "open" or passed[c]) do c = c + 1 end
    for i = c, #route.tasks do
        if status(route.tasks[i]) == "open" and not passed[i] and not blockedBy(i) then return c, i end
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
    c, i = scan(c, passedFlags())
    -- The next pack starts only when this one is really finished: blocked tasks alone
    -- (c still inside the pack) could be a quest log that is not loaded yet.
    local nextId = c > #route.tasks and Route.next(route.id, style)
    while nextId do
        load(nextId)
        c, i = scan(1, passedFlags())
        nextId = c > #route.tasks and Route.next(route.id, style)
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

-- Site step: done when all of its quest tasks are. Other tasks only count when the
-- step has no quest task, as in isStepDone.
function P.stepDone(stepId)
    local quests, questsDone, others, othersDone = 0, 0, 0, 0
    for _, t in ipairs(route and route.tasks or {}) do
        if t[STEP] == stepId then
            local s = status(t)
            if not questBacked(t) then
                others, othersDone = others + 1, othersDone + (s == "done" and 1 or 0)
            elseif s ~= "na" then
                quests, questsDone = quests + 1, questsDone + (s == "done" and 1 or 0)
            end
        end
    end
    if quests > 0 then return quests == questsDone end
    return others > 0 and others == othersDone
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

-- Reads race, class, route style and dungeon setting again; keeps the position.
function P.configure()
    char = Route.character()
    style = NS.db.routeStyle == "speedrun" and "speedrun" or "balanced"
    dungeons = NS.db.dungeons and true or false
    route, shown = nil, nil
end

-- Cursor to the first task the route reaches at this level.
function P.start(wanted)
    if not P.ready then return false end
    local id = Route.start(char)
    if not id then return false end
    NS.char.reaccept = nil
    while id do
        load(id)
        for i, t in ipairs(route.tasks) do
            local sim = style == "speedrun" and t[T.SIMS] or t[T.SIMB]
            if sim and sim >= wanted then
                saveCursor(i)
                P.recompute(true)
                return true
            end
        end
        id = Route.next(id, style)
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
