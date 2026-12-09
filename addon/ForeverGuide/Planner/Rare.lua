-- ForeverGuide planner, what is used now and then: the lists of what was skipped, the player's own moves and the chat.
-- The game runs it from RareText.lua (generated from this file: npm run addon:data), compiled at the first use and let go
-- in the next frame. So nothing here may keep state, and nothing outside may keep a function of it.

local NS = ForeverGuideNS
if NS.plannerText and loadstring and not NS.compiling then return end

local L, P, State, Geo, T = NS.Planner, NS.Progress, NS.State, NS.Geo, NS.Route.T
local I = P.inner
local STEP, IDX, ACTIONS, TEXT = T.STEP, T.IDX, T.ACTIONS, T.TEXT
local questOf, satisfied, code = I.questOf, I.satisfied, I.code

local M = {}
NS.PlannerRare.Planner = M

local function ready()
    local G, shown, first, last, cand, n, at = L.at()
    if I.at() ~= G then G = nil end -- another guide is on its way
    return G, G and I.cursorIndex(), shown, first, last, cand, n, at
end

local function markOf(t) return t[STEP] .. "#" .. t[IDX] end

-- The window shows it.
local function shown() return NS.UI and NS.UI.shown end

-- What Done and Skip are about: all that is open on the card, or only the task when there is no card.
local function onCard(t)
    local out = {}
    for _, m in ipairs(shown() and L.trip() or {}) do
        if m.open then out[#out + 1] = m.t end
    end
    return out[1] and out or { t }
end

local function indexOf(t)
    local G = L.at()
    for i, row in ipairs(G and G.tasks or {}) do
        if row == t then return i end
    end
end

local function questName(q, e)
    local m = e and e.quests[q] or I.meta(q)
    return m and m[3] or ("quest " .. q)
end

-- Moves something: what it changes is the player's doing.
local function act(change, fn, ...)
    L.moving, L.pick = true, nil
    fn(...)
    L.update()
    L.moving = nil
    if change then
        change.at = State.read(GetTime) or 0
        L.change = change
    end
end


-- Who the player talks to: "n" + NPC id, "o" + object id, or nil.
local function npc()
    local id = State.read(UnitGUID, "npc") or State.read(UnitGUID, "questnpc")
    if type(id) ~= "string" then return nil end
    local kind, number = id:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
    return number and (kind == "GameObject" and "o" or "n") .. number or nil
end

-- The list of the guide ---------------------------------------------------------------------

function M.count()
    local G = L.at()
    return G and #G.tasks or 0
end

-- The i-th task and its state: "now", "can" (of the group, possible now), "done", "na" (not needed), "passed",
-- "skipped", "later" (and the level it waits for), "blocked" (and the quest it waits for), "open".
function M.row(i)
    local G, c, _, first, last, cand, n = ready()
    local t = G and G.tasks[i]
    if not t then return nil end
    if t == (L.current()) then return t, "now" end
    local st = G.st[i]
    if st ~= "open" then return t, st end
    if I.isPassed(i) then return t, "passed" end
    local level = I.deferred(i)
    if level then return t, "later", level end
    local q = I.blockedBy(i)
    if q then return t, "blocked", q end
    if i < c or I.aside(i) then return t, "skipped" end
    if i >= first and i <= last then
        for k = 1, n do
            if cand[k] == i then return t, "can" end
        end
    end
    return t, "open"
end

-- The rows from..to into out, three values a row (a list that scrolls: one call, no garbage).
function M.rows(from, to, out)
    for i = from, to do
        local k = (i - from) * 3
        out[k + 1], out[k + 2], out[k + 3] = M.row(i)
    end
    return out
end

-- The list as the window shows it: a training with nothing to train yet, one a later stop has taken over, or one the route
-- has gone past, is not there (the next stop's training is the one that counts). Counted again at each call: nothing here
-- keeps state.
local function hidden(G, i, c)
    return G.train[i] ~= nil and G.st[i] ~= "done" and G.tasks[i] ~= (L.current()) and (i < c or I.isPassed(i))
end

function M.listCount()
    local G, c = ready()
    if not G then return M.count() end
    local n = 0
    for i = 1, #G.tasks do
        if not hidden(G, i, c) then n = n + 1 end
    end
    return n
end

-- Rows from..to of the shown list into out, as rows().
function M.listRows(from, to, out)
    local G, c = ready()
    if not G then return M.rows(from, to, out) end
    local k, i, n = 0, 0, #G.tasks
    while k < to and i < n do
        i = i + 1
        if not hidden(G, i, c) then
            k = k + 1
            if k >= from then
                local j = (k - from) * 3
                out[j + 1], out[j + 2], out[j + 3] = M.row(i)
            end
        end
    end
    return out
end

-- The place of task i in the shown list.
function M.listPlace(i)
    local G, c = ready()
    if not G or not i then return i end
    local k = 0
    for j = 1, math.min(i, #G.tasks) do
        if not hidden(G, j, c) then k = k + 1 end
    end
    return k
end

-- Skipped -----------------------------------------------------------------------------------

-- What was left behind, one row a quest (a step without quests is its own): { key, name, steps, task, guide = title
-- when it is another one, yards, minutes, abandoned, back = was put off and fits now }. Oldest first.
local function groups()
    local out, by = {}, {}
    local G, c = ready()
    local north, west, instance = State.position()
    local back = NS.char.catchup.back or {}
    local function add(t, open, e)
        local k = L.key(t)
        local row = by[k]
        if not row then
            row = { key = k, steps = 0, at = #out + 1 }
            by[k] = row
        end
        row.steps = row.steps + 1
        if open and not row.task then
            row.task = t
            row.name = type(k) == "number" and questName(k, e) or L.name(t)
            row.guide = e and e.title or nil
            row.abandoned = NS.char.abandoned[k] == true
            row.back = back[k] == true
            row.yards = Geo.distance(north, west, instance, t[T.MAP], t[T.X], t[T.Y])
            out[#out + 1] = row
        end
    end
    for _, e in ipairs(I.left) do
        local t = e.task
        if not e.travel and P.status(t) == "open" and (NS.char.postponed[L.key(t)] or 0) == 0 then add(t, L.leftOpen(t), e) end
    end
    local skipped = NS.char.skipped
    for i, t in ipairs(G and G.tasks or {}) do
        if (i < c or skipped[markOf(t)]) and G.st[i] == "open" and not I.isPassed(i) and not I.deferred(i)
            and not I.isTravel(G, i) and t ~= P.current() then
            add(t, L.isBehind(G, i, c))
        end
    end
    for _, row in ipairs(out) do
        row.minutes = row.yards and math.ceil(row.yards / 420 + row.steps) or nil
    end
    return out
end

-- Behind you: the newest rows, and how many there are in all.
function M.behind(max)
    local all, out = groups(), {}
    for k = #all, math.max(1, #all - (max or 3) + 1), -1 do out[#out + 1] = all[k] end
    return out, #all
end

-- The catch-up, or nil: the picked row first, then the rest in route order, without those skipped in it.
function M.catchup()
    local cu = NS.char.catchup
    if not cu.on then return nil end
    local out = {}
    for _, row in ipairs(groups()) do
        if row.key == cu.pick then
            table.insert(out, 1, row)
        elseif not (cu.skip and cu.skip[row.key]) then
            out[#out + 1] = row
        end
    end
    return out
end

-- Put off until a level: { quest, name, level }, the lowest level first.
function M.postponed()
    local out = {}
    for q, level in pairs(NS.char.postponed) do
        if level > 0 then
            local name = questName(q)
            for _, e in ipairs(I.left) do
                if e.quests[q] then name = questName(q, e) end
            end
            out[#out + 1] = { quest = q, name = name, level = level }
        end
    end
    table.sort(out, function(a, b) return a.level < b.level or (a.level == b.level and a.quest < b.quest) end)
    return out
end

-- What to do at whoever the player talks to: { npc, accept = names, turnin = names (of the group), later = names (of
-- the guide), other = names (not on the route) }, or nil. Reads only.
function M.talk()
    local G, _, _, first, last = ready()
    local who = npc()
    if not G or not who then return nil end
    local out = { npc = who, accept = {}, turnin = {}, later = {}, other = {} }
    local here = (G.route.npcs or ""):match(" " .. who .. "([at][at%d]*) ") or ""
    for kind, id in here:gmatch("([at])(%d+)") do
        local q = tonumber(id)
        if not satisfied(kind:upper(), q) then
            local to = "later"
            for i = first, last do
                for _, a in ipairs(G.tasks[i][ACTIONS]) do
                    if a[1] == kind:upper() and a[2] == q and G.st[i] == "open" then to = kind == "a" and "accept" or "turnin" end
                end
            end
            -- Only what this character's guide asks for.
            local k = G.slot[q]
            if k and G.info[k] % 1048576 > 0 then table.insert(out[to], questName(q)) end
        end
    end
    local list = C_GossipInfo and State.read(C_GossipInfo.GetAvailableQuests)
    for _, o in ipairs(type(list) == "table" and list or {}) do
        if NS.isSecret(o) or type(o) ~= "table" then break end
        local q, title = o.questID, o.title
        if not NS.isSecret(q) and not NS.isSecret(title) and type(q) == "number" and not G.route.quests[q] then
            table.insert(out.other, type(title) == "string" and title or ("quest " .. q))
        end
    end
    return out
end

-- What the player does ------------------------------------------------------------------------

local function catchUp(k)
    local cu = NS.char.catchup
    act({ kind = "catchup" }, function()
        cu.on, cu.pick = true, k
        if cu.skip and k then cu.skip[k] = nil end
    end)
end

-- A row of behind(), a quest id (put off: the player wants it now), or a task of the list: an earlier one starts the
-- catch-up, one of the group is shown, a later one moves the position there.
function M.go(x)
    local G, c, shown, first, last = ready()
    if not G then return false end
    if type(x) == "number" then
        local q = x
        if (NS.char.postponed[q] or 0) > 0 then NS.char.postponed[q] = 0 end
        P.recompute(true)
        G, c, shown, first, last = ready()
        for i, t in ipairs(G.tasks) do
            for _, a in ipairs(t[ACTIONS]) do
                local k, id, objective = questOf(a)
                if k and id == q and not satisfied(k, id, objective) and G.st[i] == "open" and not I.blockedBy(i) then return M.go(t) end
            end
        end
        catchUp(q)
        return true
    end
    if x.key then
        catchUp(x.key)
        return true
    end
    if P.status(x) ~= "open" then return false end
    local i = indexOf(x)
    for _, a in ipairs(x[ACTIONS]) do
        local k, q = questOf(a)
        if k and (NS.char.postponed[q] or 0) > 0 then NS.char.postponed[q] = 0 end
    end
    if not i or L.isBehind(G, i, c) or i < c then
        catchUp(L.key(x))
    elseif shown and i >= first and i <= last then
        NS.char.catchup.on = nil
        act(nil, function()
            NS.char.skipped[markOf(x)] = nil
            P.recompute(true)
            L.pick = i
        end)
    else
        local before = NS.char.cursor
        NS.char.catchup.on = nil
        act({ kind = "go", cursor = before }, P.jump, i)
    end
    return true
end

-- The nearest task of the step that can be done now, whatever the order they are written in. It stays until it is done.
function M.nearest()
    act(nil, function() L.near = true end)
    L.near = nil
end

-- Leaves what is on show behind; in a catch-up its whole quest, for this catch-up.
function M.skip()
    local G, _, next, _, _, _, _, at = ready()
    local t, held = L.current()
    local cu, before = NS.char.catchup, NS.char.cursor
    if not G or held then
        return false
    elseif cu.on and t and not at then
        local k = L.key(t)
        act({ kind = "skipquest", key = k }, function()
            cu.skip = cu.skip or {}
            cu.skip[k], cu.pick = true, nil
        end)
    elseif NS.char.reaccept then
        act(nil, P.skip)
    elseif t and next then
        local marks = onCard(t)
        for k = 1, #marks do marks[k] = markOf(marks[k]) end
        act({ kind = "skip", marks = marks, cursor = before, travel = I.isTravel(G, indexOf(t)) }, function()
            for _, mark in ipairs(marks) do NS.char.skipped[mark] = true end
            P.recompute(true)
        end)
    elseif not P.finished() and not P.isWaiting() then
        -- Everything left needs a quest that was skipped: on with the next guide.
        act({ kind = "skip", cursor = before }, P.jump, #G.tasks + 1)
    else
        return false
    end
    return true
end

-- Ends the catch-up: back to the route.
function M.stop()
    local cu = NS.char.catchup
    act(nil, function() cu.on, cu.pick, cu.skip = nil, nil, nil end)
end

local function record(t)
    local o = NS.char.ticks[t[STEP]]
    return type(o) == "table" and o[t[IDX]] or nil
end

-- By hand: ticks a task (none: what is on show), or with false unticks it.
function M.tick(t, done)
    local now = L.current()
    local tasks, old = t and { t } or now and onCard(now), {}
    if not tasks then return false end
    for k, x in ipairs(tasks) do old[k] = record(x) or false end
    act({ kind = "tick", tasks = tasks, old = old, cursor = NS.char.cursor }, function()
        for _, x in ipairs(tasks) do P.tick(x, done ~= false) end
    end)
    return true
end

-- Takes the last change back, also an automatic one: L.change = { kind, tasks, cursor, at }. False: there is none.
function M.undo()
    local c = L.change
    if not c then return false end
    L.change = nil
    act(nil, function()
        local cu = NS.char.catchup
        if c.kind == "catchup" then
            cu.on, cu.pick = nil, nil
        elseif c.kind == "skipquest" then
            cu.on = true
            if cu.skip then cu.skip[c.key] = nil end
        elseif c.tasks then
            for _, t in ipairs(c.tasks) do
                -- What the game proved stays open until the game changes it again.
                P.undo(t, c.cursor, c.kind == "auto" and not record(t))
            end
            -- What was ticked or unticked by hand before is so again.
            for k, t in ipairs(c.old and c.tasks or {}) do
                if c.old[k] then
                    local steps = NS.char.ticks
                    steps[t[STEP]] = type(steps[t[STEP]]) == "table" and steps[t[STEP]] or {}
                    steps[t[STEP]][t[IDX]] = c.old[k]
                    P.recompute(true)
                end
            end
        else
            for _, mark in ipairs(c.marks or {}) do NS.char.skipped[mark] = nil end
            P.back(c.cursor)
        end
        -- What was on show is again, whatever the walk says.
        L.pick = c.tasks and c.tasks[1] and indexOf(c.tasks[1]) or nil
    end)
    return true
end

-- Chat, until the tracker is there ------------------------------------------------------------

local function far(row)
    return (row.yards and (", %d yd"):format(row.yards) or "") .. (row.minutes and (", about %d min"):format(row.minutes) or "")
end

local function say(always)
    -- The window shows it: no need to say it again.
    if shown() and always ~= true then return end
    local t, held, why = L.current()
    if not t then
        if P.loading() then return NS.msg("loading the next guide.") end
        return NS.msg(P.finished() and "the route here is finished." or "everything left here needs a quest you skipped. /fg skip goes on with the next guide.")
    end
    NS.msg((held and "done: " or why == "catchup" and "catching up: " or "") .. t[TEXT])
    local _, _, _, _, _, _, n = ready()
    if why ~= "catchup" and n > 1 then NS.msg("  " .. n .. " stops of this step can be done now; this one starts the shortest walk.") end
end

-- Why this task: every task of the step, what it waits for, how its order is decided and how far it is.
local function why()
    local G, _, _, first, last = ready()
    local _, _, _, _, _, _, _, order = L.at()
    local north, west, instance = State.position()
    for i = first, G and last or 0 do
        local t, st, x = M.row(i)
        local yards = Geo.distance(north, west, instance, t[T.MAP], t[T.X], t[T.Y])
        local how = order[i - first + 1]
        NS.msg(("  %d. %s%s, %s, %s: %s"):format(t[IDX],
            ({ now = "shown now", can = "can be done now", na = "not needed", passed = "no longer needed", blocked = "needs a quest first", open = "waits its turn" })[st] or st,
            st == "later" and " (level " .. x .. ")" or st == "blocked" and " (" .. questName(x) .. ")" or "",
            how == 0 and "in the walk" or how == 2 and "after the one before" or "keeps its place",
            yards and ("%d yd"):format(yards) or "distance unknown", L.name(t)))
    end
    local cur = select(10, L.at())
    if cur then
        local out = {}
        for k, p in ipairs({ cur, unpack(cur.seq) }) do
            local names = {}
            for _, i in ipairs(p) do names[#names + 1] = G.tasks[i][IDX] end
            out[k] = table.concat(names, "+")
        end
        NS.msg(("  The shortest walk: %s, %d yd from the first place to where it goes on."):format(table.concat(out, " > "), cur.rest))
    end
    if L.pick then NS.msg("  You picked a task or asked for the nearest: until it is done the order is free.") end
end

local commands = {}

function commands.next()
    M.nearest()
    say(true)
end
function commands.why()
    say(true)
    why()
end

function commands.behind(rest)
    local rows, all = M.behind(tonumber(rest) or 10)
    if all == 0 then NS.msg("nothing is behind you.") end
    for k, row in ipairs(rows) do
        NS.msg(("  %d. %s%s: %d %s%s%s"):format(k, row.name, row.abandoned and " (abandoned)" or row.back and " (fits you now)" or "",
            row.steps, row.steps == 1 and "step" or "steps", far(row), row.guide and ", " .. row.guide or ""))
    end
    if #rows > 0 then NS.msg("/fg go <number> catches up, starting there.") end
    for _, p in ipairs(M.postponed()) do NS.msg(("  later: %s, needs level %d"):format(p.name, p.level)) end
end

function commands.go(rest)
    local row = M.behind(10)[tonumber(rest) or 1]
    if not row then return NS.msg("/fg behind shows what you skipped, /fg go <number> goes there.") end
    M.go(row)
    say()
end

function commands.stop()
    M.stop()
    say()
end

function commands.list()
    local G, _, _, first, last = ready()
    for i = first, G and last or 0 do
        local t, st, x = M.row(i)
        NS.msg(("  %s%s: %s"):format(({ can = "can be done now", na = "not needed", passed = "no longer needed", blocked = "needs a quest first", open = "to do" })[st] or st,
            st == "later" and " (level " .. x .. ")" or "", t[TEXT]:match("^[^\n]*")))
    end
end

function commands.here()
    local talk = M.talk()
    if not talk then return NS.msg("talk to somebody first.") end
    local any = false
    for _, k in ipairs({ "turnin", "accept", "later", "other" }) do
        if #talk[k] > 0 then
            any = true
            NS.msg(({ turnin = "turn in", accept = "accept", later = "later", other = "not on the route" })[k] .. ": " .. table.concat(talk[k], ", "))
        end
    end
    if not any then NS.msg("nothing to do here.") end
end

function commands.done()
    M.tick()
    say()
end
function commands.skip()
    M.skip()
    say()
end
function commands.undo()
    if not M.undo() then NS.msg("nothing to undo.") end
    say()
end

function M.command(name, rest) commands[name](rest) end
