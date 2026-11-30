-- ForeverGuide route: the task list for this character (plan §4, §5.3, §7.0).
-- Builds one pack and applies the same filters as the site (web/src/state/visibility.ts):
-- dungeon toggle, race / class / start, on steps, text lines and actions.
-- web/scripts/addon-conformance.test.ts runs both over the same characters.

local _, NS = ...
local safe = NS.safe
local floor = math.floor

local Route = {}
NS.Route = Route

-- Positions in a generated task row (Data/<pack>.lua).
local T = {
    STEP = 1, IDX = 2, KIND = 3, MAP = 4, X = 5, Y = 6, ACTIONS = 7,
    TEXT = 8, DEPS = 9, FILTER = 10, SIM = 11, GOTO_FILTER = 12,
}
Route.T = T

-- Client race token -> site race name, where they differ.
local RACES = { Scourge = "Undead" }

-- The starting zone: the player's choice, what the evidence says (ForeverGuide_Suggest), else the
-- race's own.
function Route.start(char)
    local D = NS.data or {}
    for _, key in ipairs({ "start", "detected" }) do
        local id = NS.char and NS.char[key]
        if id and D.chains and D.chains[id] then return id end
    end
    return D.starts and char.race and D.starts[char.race] or nil
end

-- { race, class, start } as the site names them.
function Route.character()
    local localRace, raceFile = safe(UnitRace, "player")
    local _, classFile = safe(UnitClass, "player")
    local starts = NS.data and NS.data.starts or {}
    local race = RACES[raceFile or ""] or raceFile
    if race and not starts[race] and localRace and starts[localRace] then race = localRace end
    local class = type(classFile) == "string" and (classFile:sub(1, 1):upper() .. classFile:sub(2):lower()) or nil
    local char = { race = race, class = class }
    char.start = Route.start(char)
    return char
end

-- "r:Orc", "c:Druid", "s:durotar-1-12", several joined by "+" (all must hold), "!" negates.
-- An unknown start matches every start, as on the site.
local function termMatches(term, char)
    local negate = term:sub(1, 1) == "!"
    if negate then term = term:sub(2) end
    local ok = true
    for kind, value in term:gmatch("(%a):([^+]+)") do
        if kind == "r" then
            if char.race ~= value then ok = false end
        elseif kind == "c" then
            if char.class ~= value then ok = false end
        elseif char.start ~= nil and char.start ~= value then
            ok = false
        end
    end
    if negate then return not ok end
    return ok
end

-- OR of AND-groups, and the class whitelist.
function Route.matches(filter, char)
    if not filter then return true end
    if filter.classes and char.class then
        local ok = false
        for _, c in ipairs(filter.classes) do
            if c == char.class then ok = true end
        end
        if not ok then return false end
    end
    if #filter == 0 or not (char.race or char.class or char.start) then return true end
    for _, group in ipairs(filter) do
        local all = true
        for _, term in ipairs(group) do
            if not termMatches(term, char) then all = false end
        end
        if all then return true end
    end
    return false
end
local matches = Route.matches

local function headVisible(head, dungeons)
    local flags = head and head.flags
    if not flags then return true end
    if not dungeons and flags:find("D", 1, true) then return false end
    return not (dungeons and flags:find("[OB]"))
end

function Route.flag(head, letter)
    return head ~= nil and head.flags ~= nil and head.flags:find(letter, 1, true) ~= nil
end

-- A text as this character reads it: plain, or a list of { line, filter, what the others read }.
function Route.text(text, char)
    if type(text) ~= "table" then return text end
    local lines = {}
    for _, l in ipairs(text) do
        lines[#lines + 1] = matches(l[2], char) and l[1] or l[3]
    end
    return #lines > 0 and table.concat(lines, "\n") or nil
end

-- The pack after this one; nil at the end of the addon's data (the hand-off).
function Route.next(packId)
    local meta = NS.data and NS.data.packs and NS.data.packs[packId]
    local id = meta and meta[4]
    if id and NS.data.packs[id] then return id end
    return nil
end

-- The task row for this character: the row itself when no action, text or goto has a
-- filter, else a copy without what the character does not see. nil = nothing left of it.
local function rowFor(t, char, dropped, before)
    local actions, filtered = t[T.ACTIONS], false
    for _, a in ipairs(actions) do
        if a.f and not matches(a.f, char) then filtered = true end
    end
    local placed = matches(t[T.GOTO_FILTER], char)
    if not filtered and placed and type(t[T.TEXT]) ~= "table" then return t end
    local row, kept = {}, {}
    for k, v in pairs(t) do row[k] = v end
    for _, a in ipairs(actions) do
        if matches(a.f, char) then
            kept[#kept + 1] = a
        else
            local list = dropped[t[T.STEP]]
            if not list then
                list = {}
                dropped[t[T.STEP]] = list
            end
            list[#list + 1] = a
        end
    end
    if #kept == 0 and (#actions > 0 or not placed) then return nil end
    if not placed then
        row[T.MAP], row[T.X], row[T.Y] = nil, nil, nil
        if before and before[T.STEP] == t[T.STEP] then
            row[T.MAP], row[T.X], row[T.Y] = before[T.MAP], before[T.X], before[T.Y]
        end
    end
    row[T.ACTIONS] = kept
    row[T.TEXT] = Route.text(t[T.TEXT], char) or ""
    return row
end

-- pack: the guide's tables (Loader), by default built here. Returns
-- { id, title, steps, quests, tasks = visible rows in order,
--   first = step id -> 256 * its first position in the whole pack + its number of tasks,
--   dropped = step id -> its actions this character does not see (a step's done-ness still
--   counts them) }
function Route.build(packId, char, dungeons, pack)
    if not pack then
        local builder = NS.packs[packId]
        if not builder then return nil end
        pack = builder()
    end
    local route = {
        id = packId, title = pack.title, steps = pack.steps, quests = pack.quests or {},
        tasks = {}, first = {}, dropped = {},
    }
    local tasks, first = route.tasks, route.first
    local step, visible = nil, false
    for i, t in ipairs(pack.tasks) do
        local id = t[T.STEP]
        if id ~= step then
            step = id
            first[id] = i * 256
            visible = matches(t[T.FILTER], char) and headVisible(pack.steps[id], dungeons)
        end
        first[id] = first[id] - first[id] % 256 + t[T.IDX]
        local row = visible and rowFor(t, char, route.dropped, tasks[#tasks])
        if row then tasks[#tasks + 1] = row end
    end
    -- A cursor saved on a step that is now part of another one.
    for id, head in pairs(pack.steps) do
        for _, old in ipairs(head.merged or {}) do
            if not first[old] then first[old] = first[id] - first[id] % 256 + 1 end
        end
    end
    return route
end

-- Index of the task in the visible list; when it is hidden now, the next visible one.
-- nil when the data no longer has that step.
function Route.locate(route, stepId, idx)
    local want = stepId and route.first[stepId]
    if not want then return nil end
    local count = want % 256
    want = (want - count) / 256
    if type(idx) == "number" and idx >= 1 and idx <= count then want = want + idx - 1 end
    for i, t in ipairs(route.tasks) do
        if floor(route.first[t[T.STEP]] / 256) + t[T.IDX] > want then return i end
    end
    return #route.tasks + 1
end
