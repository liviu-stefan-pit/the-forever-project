-- ForeverGuide planner, what is done once a group or a task: kept as text (PlanText.lua, generated from this file:
-- npm run addon:data), compiled when it is needed and let go in the next frame. So nothing here may keep state, and
-- nothing outside may keep a function of it.

local NS = ForeverGuideNS
if NS.planText and loadstring and not NS.compiling then return end

local L, P, T = NS.Planner, NS.Progress, NS.Route.T
local I = P.inner
local STEP, IDX, ACTIONS, TEXT = T.STEP, T.IDX, T.ACTIONS, T.TEXT
local questOf, satisfied, code = I.questOf, I.satisfied, I.code

local M = {}
NS.PlannerPlan.Planner = M

-- Who or what a task is about, short: for the arrow.
function M.name(t)
    local line = t[TEXT]:match("^[^\n]*") or ""
    local name = line:match("^(.-) %(") or line
    name = name:match("^(.-):") or name
    if #name > 40 then name = name:match("^(.+) ") and name:sub(1, 40):match("^(.+) ") or name:sub(1, 40) end
    return name
end

-- What a task may be made of when its order in the group is free; and words that say it is not.
local FREE = "ATCIHFRVL"
local WORDS = { "[Aa]fter", "[Tt]hen", "[Bb]efore", "[Ll]ast", "first", "[Oo]nce", "[Uu]ntil" } -- (First Aid is none)

function M.ordered(text)
    for k = 1, #WORDS do
        if text:find("%f[%a]" .. WORDS[k] .. "%f[%A]") then return true end
    end
    return false
end

local function placeOf(G, i, first)
    local t = G.tasks[i]
    local text, actions, head = t[TEXT], t[ACTIONS], G.route.steps[t[STEP]]
    if not t[T.X] or not actions[1] or (head and head.flags and head.flags:find("[AS]")) then return 1 end
    for k = 1, #actions do
        if not FREE:find(actions[k][1], 1, true) then return 1 end
    end
    if M.ordered(text) then return 1 end
    if i > first and G.tasks[i - 1][TEXT] == text then return 2 end
    return 0
end

-- A new group: the step of the task the route is at. Its first and last task, how free each is (order), and whether
-- somebody in it gives or takes quests. was, first, last: the group before.
function M.prepare(G, shown, was, first, last, order)
    local tasks, id, skipped = G.tasks, G.tasks[shown][STEP], NS.char.skipped
    -- The mark of a skip is needed until the cursor is past it.
    if next(skipped) ~= nil then
        local c = I.cursorIndex()
        for i = first, was == G and last or 0 do
            if i < c then skipped[tasks[i][STEP] .. "#" .. tasks[i][IDX]] = nil end
        end
        if was and was ~= G then NS.char.skipped = {} end
    end
    local people = false
    first, last = shown, shown
    while tasks[first - 1] and tasks[first - 1][STEP] == id do first = first - 1 end
    while tasks[last + 1] and tasks[last + 1][STEP] == id do last = last + 1 end
    for i = first, last do
        order[i - first + 1] = placeOf(G, i, first)
        for _, a in ipairs(tasks[i][ACTIONS]) do people = people or a[1] == "A" or a[1] == "T" end
    end
    return first, last, people
end

-- The level at which a field task is no longer too hard (§7.2), and its quest; nil when it is not. Never when the
-- route itself sends a character of this level there, when the player wants it, or in a dungeon the player asked for.
function M.hard(G, t)
    local actions = t[ACTIONS]
    for k = 1, #actions do
        local kind, q, objective = questOf(actions[k])
        if kind == "C" and not satisfied(kind, q, objective) and NS.char.postponed[q] ~= 0 then
            local m, level = G.route.quests[q], G.level
            local base = m and m[1] or nil
            local how = code(q) % 4 >= 2 and C_PlayerInfo and NS.State.read(C_PlayerInfo.GetContentDifficultyQuestForPlayer, q) or nil
            if type(how) ~= "number" then
                how = base and (base - level >= 5 and 4 or base - level >= 3 and 3) or 0
            end
            local head, sim = G.route.steps[t[STEP]], t[T.SIM] and math.floor(t[T.SIM]) - 1
            local flags = head and head.flags or ""
            -- Orange is fine with somebody (a party of two or more), or on a step of elites; red only both together.
            local party = NS.State.read(GetNumGroupMembers)
            party = type(party) == "number" and party >= 2
            if how >= 3 and not (sim and level >= sim) and not flags:find("D") and not ((how == 3 or party) and flags:find("E"))
                and not (how == 3 and party) then
                local need = base and base - (flags:find("E") and 4 or 2) or level + 1
                if sim and sim < need then need = sim end
                return need > level and need or level + 1, q, m and m[3]
            end
        end
    end
end

-- The walk (plan §7.1, §7.2) ------------------------------------------------------------------

local NEAR, ROOM, MOST, EXACT = 75, 250, 5, 7 -- yards around a place without data; at most this far apart and this many
                                              -- tasks in one place; places solved exactly (more: no walk, the nearest)

-- A field task that may share its place with others: only objectives of quests taken (and what is used or killed for
-- them). 2 when it is in a cave (one place with what is outside never), else 1; nil when it may not.
local function loose(t)
    local text, any = t[TEXT]:lower(), nil
    if t[T.KIND] ~= 2 or M.ordered(t[TEXT]) or text:find("escort") then return nil end
    for _, a in ipairs(t[ACTIONS]) do
        local kind, q = questOf(a)
        if kind == "C" and code(q) % 4 >= 2 then any = true elseif a[1] ~= "M" and a[1] ~= "U" then return nil end
    end
    return any and ((text:find("inside") or text:find("%f[%a]caves?%f[%A]") or text:find("tunnel")) and 2 or 1)
end

-- How far a field task's monsters and things reach from its place, in yards: the guide's areas (" quest.objective:x,y,r;…",
-- tenths of a map percent), else NEAR.
local function reach(G, t, north, west)
    local far, rect, areas = NEAR, NS.Geo.rect(t[T.MAP]), G.route.areas
    for _, a in ipairs(areas and rect and t[ACTIONS] or {}) do
        local kind, q, objective = questOf(a)
        for o, list in (kind == "C" and areas or ""):gmatch(" " .. tostring(q) .. "%.(%d+):([%d,;]+)") do
            for x, y, r in list:gmatch("(%d+),(%d+),(%d+)") do
                local n, w = NS.Geo.world(t[T.MAP], x / 10, y / 10)
                if n and (not objective or tonumber(o) == objective or o == "0") then
                    far = math.max(far, NS.Geo.vector(north, west, n, w) + rect[3] * r / 1000)
                end
            end
        end
    end
    return math.min(far, ROOM)
end

-- The shortest walk through the tasks that can be done now (cand) and those that wait for one of them (wait), from the
-- place the player starts at to where the walk goes on: the first later task that hands in one of their quests, else the
-- next place after them. Places, each { task indexes, rest = yards of the shortest walk that starts there, seq = the places
-- after it in that walk, free = it can be the first }; nil when there is nothing to choose or something cannot be measured.
function M.solve(G, first, last, cand, n, wait, nw, order)
    local tasks, world, vector, huge = G.tasks, NS.Geo.world, NS.Geo.vector, math.huge
    local on, set, quests, N, W, here = {}, {}, {}, {}, {}, nil
    for k = 1, n do on[cand[k]] = 1 end
    for k = 1, nw do on[wait[k]] = 2 end
    -- Where everything is: the same world, or no walk.
    for i = first, last do
        local t = tasks[i]
        if on[i] then
            local north, west, instance = world(t[T.MAP], t[T.X], t[T.Y])
            if not north or (here and instance ~= here) then return nil end
            set[#set + 1], N[i], W[i], here = i, north, west, instance
            for _, a in ipairs(t[ACTIONS]) do
                local kind, q = questOf(a)
                if kind == "C" then quests[q] = true end
            end
        end
    end
    local function yards(i, j) return (vector(N[i], W[i], N[j], W[j])) end
    local function has(t, kind, q)
        for _, a in ipairs(t[ACTIONS]) do
            if a[1] == kind and (not q or a[2] == q) then return true end
        end
    end
    -- What comes before what: what it depends on, the task before it with the same line, a breadcrumb's hand-in before
    -- the quest it leads to, and at one person what is handed in before what is taken. One that waits for something that
    -- is not in the walk is not in it either.
    local before = {}
    for _, i in ipairs(set) do
        local t, pre = tasks[i], {}
        for _, j in ipairs(set) do
            local u = tasks[j]
            local by = j == i - 1 and order[i - first + 1] == 2
                or j ~= i and has(u, "T") and has(t, "A") and not has(t, "T") and yards(i, j) < 5
            for _, d in ipairs(j < i and t[T.DEPS] or {}) do by = by or u[IDX] == d end
            for _, a in ipairs(j ~= i and u[ACTIONS] or {}) do
                local m = a[1] == "T" and G.route.quests[a[2]]
                by = by or m and m[7] and has(t, "A", m[7])
            end
            if by then pre[#pre + 1] = j end
        end
        before[i] = pre
        if on[i] == 2 and not pre[1] then on[i] = nil end
    end
    -- Places: a task each; field tasks whose monsters overlap share one.
    local places, of, R = {}, {}, {}
    for _, i in ipairs(set) do
        local side, join = on[i] == 1 and loose(tasks[i]), nil
        if side then
            R[i] = reach(G, tasks[i], N[i], W[i])
            for _, p in ipairs(places) do
                local ok, near = p.side == side and #p < MOST, false
                for _, j in ipairs(ok and p or {}) do
                    ok, near = ok and yards(i, j) <= ROOM, near or yards(i, j) <= R[i] + R[j]
                end
                join = join or ok and near and p
            end
        end
        if on[i] and not join then
            join = { side = side }
            places[#places + 1] = join
        end
        if on[i] then join[#join + 1], of[i] = i, join end
    end
    local m, stop, nextOne, top = #places, nil, nil, set[#set] or 0
    if m > EXACT then return nil end
    -- The end of the walk.
    for k = top + 1, math.min(#tasks, top + 80) do
        local t = tasks[k]
        for _, a in ipairs(t[T.X] and t[ACTIONS] or {}) do
            if a[1] == "T" and quests[a[2]] then stop = stop or k end
        end
        if stop then break end
        if t[T.X] and G.st[k] == "open" then nextOne = nextOne or k end
    end
    stop = tasks[stop or nextOne or 0]
    local sN, sW, sI
    if stop then sN, sW, sI = world(stop[T.MAP], stop[T.X], stop[T.Y]) end
    -- Exactly: the shortest walk through every set of places from each place of it (Held and Karp), backwards from the end.
    local bit, pre, f, nx = {}, {}, {}, {}
    for a = 1, m do bit[a], pre[a], places[a].k = 2 ^ (a - 1), {}, a end
    for a = 1, m do
        for _, i in ipairs(places[a]) do
            for _, j in ipairs(before[i]) do
                if of[j] and of[j] ~= places[a] then pre[a][#pre[a] + 1] = of[j].k end
            end
        end
    end
    local function holds(S, a) return S % (2 * bit[a]) >= bit[a] end
    for S = 1, 2 ^ m - 1 do
        for a = 1, m do
            local ok, rest, best, by, i = holds(S, a), S - bit[a], huge, nil, places[a][1]
            for _, b in ipairs(ok and pre[a] or {}) do ok = ok and not holds(S, b) end
            if ok and rest == 0 then best = sN and sI == here and vector(N[i], W[i], sN, sW) or 0 end
            for b = 1, ok and rest > 0 and m or 0 do
                local v = holds(rest, b) and f[rest * m + b]
                v = v and v + yards(i, places[b][1])
                if v and v < best then best, by = v, b end
            end
            if best < huge then f[S * m + a], nx[S * m + a] = best, by end
        end
    end
    local full, any = 2 ^ m - 1, false
    for a, p in ipairs(places) do
        local S, x = full, a
        p.rest, p.free, p.seq, p.side, p.k = f[full * m + a] or huge, f[full * m + a] and on[p[1]] == 1, {}, nil, nil
        any = any or p.free
        while p.free and nx[S * m + x] do
            S, x = S - bit[x], nx[S * m + x]
            p.seq[#p.seq + 1] = places[x]
        end
    end
    return any and places or nil
end

-- What the planned task of a catch-up is about: its first open quest, else its step.
local function key(t)
    for _, a in ipairs(t[ACTIONS]) do
        local k, q, objective = questOf(a)
        if k and not satisfied(k, q, objective) then return q end
    end
    return t[STEP]
end
M.key = key

-- Is the i-th task one that was left behind, and can it be done now?
local function isBehind(G, i, c)
    if G.st[i] ~= "open" or I.isPassed(i) or I.blockedBy(i) or I.isTravel(G, i) then return false end
    if i < c then return true end
    local t, skipped = G.tasks[i], NS.char.skipped
    return next(skipped) ~= nil and skipped[t[STEP] .. "#" .. t[IDX]] == true
end
M.isBehind = isBehind

-- The same for a task left open in a guide that is gone.
local function leftOpen(t)
    if P.status(t) ~= "open" then return false end
    for _, a in ipairs(t[ACTIONS]) do
        local k, q, objective = questOf(a)
        if k and not satisfied(k, q, objective) and ((k ~= "A" and code(q) % 4 < 2) or (NS.char.postponed[q] or 0) > 0) then
            return false
        end
    end
    return true
end
M.leftOpen = leftOpen

-- The next task of the catch-up, and its index when it is in this guide: the picked quest's, then the others in route
-- order; nil when nothing is left.
function M.nextBehind(pick)
    local G = L.at()
    local skip = NS.char.catchup.skip or {}
    local c, other, at = I.cursorIndex(), nil, nil
    for _, e in ipairs(I.left) do
        if not e.travel and leftOpen(e.task) then
            local k = key(e.task)
            if k == pick then return e.task end
            if not skip[k] then other = other or e.task end
        end
    end
    for i = 1, #G.tasks do
        if isBehind(G, i, c) then
            local k = key(G.tasks[i])
            if k == pick then return G.tasks[i], i end
            if not other and not skip[k] then other, at = G.tasks[i], i end
        end
    end
    return other, at
end

-- What was put off and fits now, or is done anyway.
function M.returns(G)
    local postponed, again = NS.char.postponed, false
    for q, need in next, postponed do
        if type(need) ~= "number" then
            postponed[q] = nil
        elseif need > 0 then
            local c, m = code(q), I.meta(q)
            if c % 2 == 1 or c % 8 >= 4 then
                postponed[q] = nil
            elseif G.level >= need then
                postponed[q], again = nil, true
                local cu = NS.char.catchup
                cu.back = cu.back or {}
                cu.back[q] = true
                L.tell("back", m and m[3] or q)
            end
        end
    end
    return again
end
