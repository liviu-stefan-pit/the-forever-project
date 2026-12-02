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
    -- The people of a town are written as a walk: one after the other. What is done in the field is free.
    return t[T.KIND] == 1 and 3 or 0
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
            if how >= 3 and not (sim and level >= sim) and not flags:find("D") and not (how == 3 and flags:find("E")) then
                local need = base and base - (flags:find("E") and 4 or 2) or level + 1
                if sim and sim < need then need = sim end
                return need > level and need or level + 1, q, m and m[3]
            end
        end
    end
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
