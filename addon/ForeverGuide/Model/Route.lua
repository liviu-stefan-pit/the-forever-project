-- ForeverGuide route: the task list for this character (plan §4, §5.3).
-- Builds one pack and applies the same filters as the site
-- (web/src/state/visibility.ts): dungeon toggle, race / class, route style.

local _, NS = ...
local safe = NS.safe

local Route = {}
NS.Route = Route

-- Positions in a generated task row (Data/<pack>.lua).
local T = {
    STEP = 1, IDX = 2, KIND = 3, MAP = 4, X = 5, Y = 6, ACTIONS = 7,
    TEXT = 8, DEPS = 9, ROUTE = 10, FILTER = 11, SIMB = 12, SIMS = 13,
}
Route.T = T

-- Client race token -> site race name, where they differ.
local RACES = { Scourge = "Undead" }

-- { race, class } as the site names them.
function Route.character()
    local localRace, raceFile = safe(UnitRace, "player")
    local _, classFile = safe(UnitClass, "player")
    local starts = NS.data and NS.data.starts or {}
    local race = RACES[raceFile or ""] or raceFile
    if race and not starts[race] and localRace and starts[localRace] then race = localRace end
    local class = type(classFile) == "string" and (classFile:sub(1, 1):upper() .. classFile:sub(2):lower()) or nil
    return { race = race, class = class }
end

local function termMatches(term, char)
    local negate = term:sub(1, 1) == "!"
    if negate then term = term:sub(2) end
    local kind, value = term:sub(1, 1), term:sub(3)
    local ok
    if kind == "r" then ok = char.race == value else ok = char.class == value end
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
    if #filter == 0 then return true end
    for _, group in ipairs(filter) do
        local all = true
        for _, term in ipairs(group) do
            if not termMatches(term, char) then all = false end
        end
        if all then return true end
    end
    return false
end

-- Route bits: 1 balanced, 2 speedrun, 3 both.
local function onStyle(bits, style)
    if bits == nil or bits == 3 then return true end
    return bits == (style == "speedrun" and 2 or 1)
end

local function headVisible(head, style, dungeons)
    local flags = head and head[4]
    if not flags then return true end
    if flags:find("D", 1, true) and not dungeons then return false end
    if flags:find("O", 1, true) and dungeons then return false end
    if dungeons and flags:find(style == "speedrun" and "s" or "b", 1, true) then return false end
    return true
end

function Route.start(char)
    local starts = NS.data and NS.data.starts
    return starts and char.race and starts[char.race] or nil
end

-- The pack after this one; nil at the end of the addon's data (the hand-off).
function Route.next(packId, style)
    local meta = NS.data and NS.data.packs and NS.data.packs[packId]
    if not meta then return nil end
    local id = style == "speedrun" and meta[5] or meta[4]
    if id and NS.packs[id] then return id end
    return nil
end

-- { id, title, steps, tasks = visible rows in order, raw = row -> position in the
--   whole pack, rawIndex = "step#idx" -> position in the whole pack }
function Route.build(packId, char, style, dungeons)
    local builder = NS.packs[packId]
    if not builder then return nil end
    local pack = builder()
    local route = { id = packId, title = pack.title, steps = pack.steps, tasks = {}, raw = {}, rawIndex = {} }
    for i, t in ipairs(pack.tasks) do
        route.rawIndex[t[T.STEP] .. "#" .. t[T.IDX]] = i
        if onStyle(t[T.ROUTE], style) and Route.matches(t[T.FILTER], char)
            and headVisible(pack.steps[t[T.STEP]], style, dungeons) then
            route.tasks[#route.tasks + 1] = t
            route.raw[t] = i
        end
    end
    return route
end

-- Index of the task in the visible list; when it is hidden now, the next visible one.
-- nil when the data no longer has that task.
function Route.locate(route, stepId, idx)
    local want = route.rawIndex[tostring(stepId) .. "#" .. tostring(idx)]
    if not want then return nil end
    for i, t in ipairs(route.tasks) do
        if route.raw[t] >= want then return i end
    end
    return #route.tasks + 1
end
