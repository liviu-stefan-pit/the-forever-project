-- ForeverGuide route: the task list for this character (plan §4, §5.3, §7.0).
-- Builds one pack and applies the same filters as the site (web/src/state/visibility.ts):
-- dungeon toggle, race / class / start, on steps, text lines and actions.
-- web/scripts/addon-conformance.test.ts runs both over the same characters.

local _, NS = ...
local floor = math.floor
local NONE = {}

-- Building it is rare: ForeverGuide_Cold.
local Route = NS.cold("Route", { start = 1, character = 1, matches = 1, text = 1, build = 1 })
NS.Route = Route

-- Positions in a generated task row (Data/<pack>.lua).
local T = {
    STEP = 1, IDX = 2, KIND = 3, MAP = 4, X = 5, Y = 6, ACTIONS = 7,
    TEXT = 8, DEPS = 9, FILTER = 10, SIM = 11, GOTO_FILTER = 12,
}
Route.T = T

function Route.flag(head, letter)
    return head ~= nil and head.flags ~= nil and head.flags:find(letter, 1, true) ~= nil
end

-- The pack after this one; nil at the end of the addon's data (the hand-off).
function Route.next(packId)
    local meta = NS.data and NS.data.packs and NS.data.packs[packId]
    local id = meta and meta[4]
    if id and NS.data.packs[id] then return id end
    return nil
end

-- Index of the task in the visible list; when it is hidden now, the next visible one.
-- nil when the data no longer has that step.
function Route.locate(route, stepId, idx)
    local want = stepId and route.first[stepId]
    if stepId and not want then
        -- A cursor saved on a step that is now part of another one.
        for id, head in pairs(route.steps) do
            for _, old in ipairs(head.merged or NONE) do
                if old == stepId and route.first[id] then want = route.first[id] - route.first[id] % 256 + 1 end
            end
        end
    end
    if not want then return nil end
    local count = want % 256
    want = (want - count) / 256
    if type(idx) == "number" and idx >= 1 and idx <= count then want = want + idx - 1 end
    for i, t in ipairs(route.tasks) do
        if floor(route.first[t[T.STEP]] / 256) + t[T.IDX] > want then return i end
    end
    return #route.tasks + 1
end
