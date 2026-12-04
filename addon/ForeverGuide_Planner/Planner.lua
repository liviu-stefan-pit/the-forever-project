-- ForeverGuide planner (plan §7.1 to §7.3, §7.5): which task next.
--
-- Progress knows what is done and where the player is in the route (the cursor, and the next task of it). The planner
-- stands on top: inside the group of that task it walks the shortest way through what can be done now (the people of a
-- town one by one, what lies together in the field as one place, ending where its quests are handed in); it puts off
-- what is too hard, and leads back to what was skipped. The player may ask for the nearest of all of them (L.nearest) or pick one (L.go): then the order is free. It looks again when Progress changed or the player moved 8 yards (the
-- arrow's tick, so it sleeps while the arrow is hidden), never on a timer, and makes no garbage when nothing changed.
--
-- It does nothing before start(). For the UI: current(), count(), row(i), rows(from, to, out), listCount(), listRows(), listPlace(i), behind(), catchup(), postponed(), talk(), last(), go(), skip(), stop(),
-- tick(), undo(), listen(fn). What is rarely used is in Rare.lua, kept as text (NS.lazy).

local NS = ForeverGuideNS
if NS.Planner then return end
if not NS.Arrow then NS.Loader.part("Nav") end
local Arrow, Geo, State, P, T = NS.Arrow, NS.Geo, NS.State, NS.Progress, NS.Route.T
local I, read, distance = P.inner, State.read, Geo.distance
local STEP, IDX, MAP, X, Y, ACTIONS, TEXT = T.STEP, T.IDX, T.MAP, T.X, T.Y, T.ACTIONS, T.TEXT
local questOf, satisfied, isPassed, blockedBy, aside, code = I.questOf, I.satisfied, I.isPassed, I.blockedBy, I.aside, I.code
local huge = math.huge

local STAY = 15 -- yards another task must be nearer before the arrow turns to it

-- What is used once a group or a task (Plan.lua), and now and then (Rare.lua), is kept as text.
NS.PlannerPlan = NS.lazy("planText", "Planner", 0)
NS.PlannerRare = NS.lazy("plannerText", "Planner", 0)
NS.PlannerTrip = NS.lazy("tripText", "Planner", 0)
local names = { trip = "PlannerTrip" }
for name in ("name ordered prepare hard returns nextBehind key isBehind leftOpen solve"):gmatch("%a+") do names[name] = "PlannerPlan" end
for name in ("count row rows listCount listRows listPlace behind catchup postponed talk go skip stop tick undo command nearest"):gmatch("%a+") do names[name] = "PlannerRare" end
local L = NS.cold("Planner", names)
NS.Planner = L

local G, shown                  -- Progress's active guide and the index of its next task
local guide, step               -- the group: its guide (as opened) and step id ...
local first, last = 1, 0        -- ... and its first and last task
local order = {}                -- task - first + 1 -> 0 free (in the walk), 1 in its place, 2 after the task before it
local was = {}                  -- ... -> status at the last look
local cand, n = {}, 0           -- the tasks that can be done now
local wait, nw = {}, 0          -- ... and those that wait only for one of them (in the walk, after it)
local units, wkey, cur          -- the walk (Plan.lua solve): places { task indexes, rest = yards of the best walk from
                                -- it, seq = the places after it, free = it can be first }; its key; the place on show
local at                        -- index of the planned task, nil when it is not one of the group
local now                       -- the task on show (a row)
local held, armed, gone         -- it is done, but the player is still talking (§7.5); ... but walked off
local cursor                    -- the position at the last look
local listeners = {}
local update

-- fn(what): "task" another task is shown or it is done, "list" anything else changed, "talk" a window opened or closed,
-- "later" / "back" + quest name: put off / fits the level now; "caughtup".
function L.listen(fn) listeners[#listeners + 1] = fn end
local function tell(what, arg)
    for k = 1, #listeners do NS.safe(listeners[k], what, arg) end
end

-- Hooks of State (§7.6) that only the planner needs ----------------------------------------

function State.talking() return read(UnitExists, "npc") == true or read(UnitExists, "questnpc") == true end

local OPEN = { "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE" }
local CLOSE = { "GOSSIP_CLOSED", "QUEST_FINISHED", "MERCHANT_CLOSED", "TRAINER_CLOSED", "TAXIMAP_CLOSED" }
local function watch(names, fn, on)
    for _, event in ipairs(names) do (on and NS.on or NS.off)(event, fn) end
end

-- Windows tell the UI what there is to do here; they never change progress. Registered while the group has somebody
-- to talk to and somebody listens.
local talks
local function talked() tell("talk") end
local function watchTalk(on)
    if on == talks then return end
    talks = on
    watch(OPEN, talked, on)
    watch(CLOSE, talked, on)
end

-- Rules -------------------------------------------------------------------------------------

-- The route still goes through this task.
local function pendingTask(i, c)
    if i < c or G.st[i] ~= "open" or isPassed(i) then return false end
    local l = G.last[i]
    return not (l and G.lastDone > (l < 0 and -l or l)) and not aside(i)
end

-- Can it be done now: nothing it needs is open, and no quest of it asks for a higher level.
local function able(i, c)
    local t = G.tasks[i]
    if blockedBy(i) then return false end
    local deps = t[T.DEPS]
    if deps then
        for j = i - 1, first, -1 do
            for k = 1, #deps do
                if G.tasks[j][IDX] == deps[k] and pendingTask(j, c) then return false, j end
            end
        end
    end
    local actions = t[ACTIONS]
    for k = 1, #actions do
        local kind, q = questOf(actions[k])
        local m = kind == "A" and G.route.quests[q]
        if m and m[2] and m[2] > G.level and not satisfied("A", q) then return false end
    end
    return true
end

-- Is it worth a closer look (Plan.lua) whether this task is too hard? Two levels above the player.
local function steep(t)
    local actions, quests = t[ACTIONS], G.route.quests
    for k = 1, #actions do
        local kind, q = questOf(actions[k])
        local m = kind == "C" and quests[q]
        if m and m[1] and m[1] - G.level >= 2 then return true end
    end
end

-- Plan --------------------------------------------------------------------------------------

-- The tasks of the group that can be done now. True when one was put off; and what the walk is made of (a digit a task:
-- can be done, and its quest is taken, for what lies together is only what was taken; or waits).
local function gather()
    local c, off, key = I.cursorIndex(), false, 0
    if c > shown then c = shown end
    n, nw = 0, 0
    -- What the player picked is done or gone: back to the walk.
    local pick = L.pick
    if pick and not (pick >= first and pick <= last and pendingTask(pick, c)) then L.pick, pick = nil, nil end
    for i = first, last do
        if pendingTask(i, c) then
            local how = order[i - first + 1]
            if how == 1 and n > 0 then break end
            local ok, on = able(i, c)
            if ok and how == 2 and pendingTask(i - 1, c) then ok, on = false, i - 1 end
            if not ok and on and how ~= 1 then
                nw = nw + 1
                wait[nw], key = i, key + 3 * 4 ^ (i - first)
            elseif ok then
                local need, q, name
                if steep(G.tasks[i]) then need, q, name = L.hard(G, G.tasks[i]) end
                if need then
                    NS.char.postponed[q], off = need, true
                    tell("later", name or q)
                else
                    n = n + 1
                    local a = G.tasks[i][ACTIONS][1]
                    local q = a and select(2, questOf(a))
                    cand[n], key = i, key + (q and code(q) % 4 >= 2 and 2 or 1) * 4 ^ (i - first)
                end
                if how == 1 then break end
            end
        end
    end
    return off, key
end

-- Where to go now: the place the shortest walk through all of them starts at (without a walk, or asked for the nearest:
-- the nearest). The one on show stays until another is a good deal better.
local function choose(north, west, instance)
    local best, far, mine, mu, list = nil, huge, nil, nil, not L.near and units
    cur = nil
    for k = 1, list and #list or n do
        local u = list and list[k]
        local i = u and u[1] or cand[k]
        local t = G.tasks[i]
        local yards = north and distance(north, west, instance, t[MAP], t[X], t[Y]) or huge
        -- The whole walk from here; of two as long, the one that starts nearer.
        if u and yards ~= huge then yards = yards * 1.05 + u.rest end
        if i == L.pick then yards = -1 elseif u and not u.free then yards = nil end
        if yards then
            if i == at then mine, mu = yards, u end
            if not best or yards < far then best, far, cur = i, yards, u end
        end
    end
    -- One whose distance nobody knows does not hold the arrow when another is known to be near.
    if far >= 0 and mine and (far == huge or (mine ~= huge and mine - far <= STAY)) then best, cur = at, mu end
    return best
end

-- Show --------------------------------------------------------------------------------------

local shownName -- the arrow's words for the task on show
local function show(t)
    local old = now
    now, held = t, nil
    P.focus = t and t ~= P.current() and t or false
    if t then
        for _, a in ipairs(t[ACTIONS]) do
            if a[1] == "X" then G.shownXP, G.sawXP = true, read(UnitXP, "player") end
        end
        -- The same task again, which is what most updates end in: its name is known, and asking for it would compile
        -- the rare code (Plan.lua) for nothing.
        if t ~= old or not shownName then shownName = L.name(t) end
        Arrow.point(t[MAP], t[X], t[Y], shownName, t)
    elseif old then
        Arrow.clear()
    end
    if t ~= old then tell("task") end
end

-- The player is still at the NPC where the last action was proven: the card shows it done until the window is closed
-- or the player walks off. One look later, because a window may follow another.
local function closed()
    if not held or State.talking() then return end
    watch(CLOSE, L.closed, false)
    Arrow.onMove("calm")
    held = nil
    update()
end
function L.closed()
    if held then State.after(0.3, closed) end
end
-- A client that does not tell that a window was closed.
local function lookAgain()
    closed()
    if held then State.after(2, lookAgain) end
end
local function walked()
    if not armed then -- the first call comes at once
        armed = true
        return
    end
    if not held then return end
    watch(CLOSE, L.closed, false)
    held = nil
    -- Not from inside the arrow's loop over those who want to know.
    State.after(0, function()
        Arrow.onMove("calm")
        gone = true
        update()
        gone = nil
    end)
end

local function put(t)
    if held then return end
    if now and t ~= now and P.status(now) ~= "open" and not L.moving and not gone and State.talking() then
        held, armed = true, false
        watch(CLOSE, L.closed, true)
        Arrow.onMove("calm", 5, walked)
        State.after(2, lookAgain)
        tell("task")
    else
        show(t)
    end
end

-- A task of a guide that is gone: Progress does not know its quests any more.
local foreign, looking = false, nil
local function lookThere()
    looking = nil
    if foreign and now and P.status(now) ~= "open" then update() end
end
local function changed()
    if looking then return end
    looking = true
    State.after(0.2, lookThere)
end
local function watchForeign(on)
    if on == foreign then return end
    foreign = on;
    (on and NS.on or NS.off)("QUEST_LOG_UPDATE", changed)
end

-- What the last update ticked by proof: it can be undone.
local function ticks()
    local done
    if guide == G then
        for i = first, last do
            local s = G.st[i]
            if was[i - first + 1] == "open" and s == "done" then
                done = done or {}
                done[#done + 1] = G.tasks[i]
            end
        end
    elseif now and P.status(now) == "done" then
        done = { now }
    end
    if done and not L.moving then
        L.change = { kind = "auto", tasks = done, cursor = cursor, at = read(GetTime) or 0 }
    end
end

-- The group of Progress's next task: what is one step on the site.
local function group()
    local id = G.tasks[shown][STEP]
    if guide ~= G or step ~= id then
        first, last, L.people = L.prepare(G, shown, guide, first, last, order)
        guide, step, at, L.pick, wkey, units = G, id, nil, nil, nil, nil
    end
end

-- One more update of Progress, in a frame of its own.
local queued
local function recompute()
    queued = nil
    P.recompute(true)
end
local function later()
    if queued then return end
    queued = true
    State.after(0, recompute)
end

-- Progress changed.
function update()
    if L.asleep then return end
    local char
    G, char, char, shown = I.at()
    -- The next guide is built in the next frames: what is shown stays until then.
    local id, why = P.loading()
    if id and not why and not shown and now then return end
    if not G or not shown then
        if G then ticks() end
        n, at, first, last = 0, nil, 1, 0
        guide, step, units, cur, wkey = nil, nil, nil, nil, nil
        local row, i
        if G and NS.char.catchup.on then row, i = L.nextBehind(NS.char.catchup.pick) end
        watchForeign(row ~= nil and not i)
        cursor = NS.char.cursor
        watchTalk(false)
        put(row)
        return tell("list")
    end
    ticks()
    group()
    if next(NS.char.postponed) ~= nil and L.returns(G) then later() end
    local off, key = gather()
    for i = first, last do was[i - first + 1] = G.st[i] end
    cursor = NS.char.cursor
    if off then
        later()
        if n == 0 and now then return end -- the route goes on in the next frame
    end
    if NS.char.reaccept or n == 0 then n, cand[1], nw, key = 1, shown, 0, nil end
    -- The walk is made again when what it is made of changed: not at every look.
    local instance = select(3, State.position())
    if NS.char.catchup.on then key = nil end
    if key ~= wkey then
        wkey = instance and key
        units = wkey and L.solve(G, first, last, cand, n, wait, nw, order) or nil
    end
    watchTalk(L.people and #listeners > 0)
    local cu, row, i = NS.char.catchup, nil, nil
    if cu.on then
        row, i = L.nextBehind(cu.pick)
        if not row then
            cu.on, cu.pick, cu.skip = nil, nil, nil
            tell("caughtup")
        end
        at = nil
    end
    watchForeign(row ~= nil and not i)
    if not row then
        if L.near then at = nil end
        at = choose(State.position())
        row = G.tasks[at]
        -- Asked for the nearest: it stays until it is done.
        if L.near then L.pick = at end
    end
    put(row)
    tell("list")
end
L.update, L.tell, L.pending, L.able = update, tell, pendingTask, able

-- The player moved 8 yards: is another task of the group nearer now?
local function moved(north, west, instance)
    if (n < 2 and not units) or not at or held then return end
    local i = choose(north, west, instance)
    if i ~= at then
        at = i
        show(G.tasks[i])
    end
end

-- The task to show; true when it is done and only the conversation is not over; "route", "group" (not the next one of
-- the route), or "catchup".
function L.current()
    if not now then return nil end
    return now, held == true, NS.char.catchup.on and not at and "catchup" or now == P.current() and "route" or "group"
end

-- For Rare.lua, Trip.lua and the tests.
function L.at() return G, shown, first, last, cand, n, at, order, held, cur end

-- The window is hidden: nothing is planned, nothing is listened to, until start().
function L.sleep()
    L.asleep, P.focus, held = true, false, nil
    Arrow.onMove("calm")
    watch(CLOSE, L.closed, false)
    watchTalk(false)
    watchForeign(false)
end

-- From now on it plans, and the arrow points at what it plans.
function L.start()
    L.asleep = nil
    if L.started then return P.ready and update() end
    L.started = true
    P.onChange(update)
    Arrow.onMove("planner", 8, moved)
    if P.ready then update() end
end
