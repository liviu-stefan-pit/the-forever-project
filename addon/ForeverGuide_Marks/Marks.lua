-- ForeverGuide markers (plan §8.8): an arrow of our own on the nameplates of the step's people and monsters. Nothing of the
-- client's plate is changed and nothing protected is called, so it works in a fight and goes by itself.
-- What runs when a plate comes or goes is here; the rest is text (MarksRare.lua).

local NS = ForeverGuideNS
if NS.Marks or not C_NamePlate then return end
local read = NS.State.read

NS.MarksRare = NS.lazy("marksText", "Marks", 0)
local rare = {}
for name in ("change redraw mute frame card plates turn"):gmatch("%a+") do rare[name] = "MarksRare" end
local M = NS.cold("M", rare)
NS.Marks = M

M.ids = {}     -- NPC ids of the step
M.shown = {}   -- unit of a nameplate -> its marker; by unit, because who it was may be unreadable when it goes
M.free = {}    -- markers not in use
M.made = 0
-- id, key, route: what ids are of: the card, and what is open on it. muted: the player does not want them for this card. hears: the events are registered.

function M.remove(unit)
    local f = type(unit) == "string" and M.shown[unit]
    if not f then return end
    M.shown[unit] = nil
    f:Hide()
    M.free[#M.free + 1] = f
end

function M.add(unit)
    if NS.isSecret(unit) or type(unit) ~= "string" then return end
    M.remove(unit)
    local guid = read(UnitGUID, unit)
    local kind, id = (type(guid) == "string" and guid or ""):match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    if (kind ~= "Creature" and kind ~= "Vehicle") or not M.ids[tonumber(id)] or M.muted then return end
    if read(IsInInstance) ~= false or read(UnitIsDead, unit) == true then return end
    local plate = read(C_NamePlate.GetNamePlateForUnit, unit)
    if type(plate) ~= "table" or not plate.GetObjectType then return end
    local f = table.remove(M.free) or M.frame()
    if not f then return end
    M.shown[unit] = f
    f:SetParent(plate)
    f:ClearAllPoints()
    f:SetPoint("BOTTOM", plate, "TOP", 0, 2)
    if read(UnitCanAttack, "player", unit) == true then
        f.icon:SetVertexColor(1, 0.42, 0.34)
    else
        f.icon:SetVertexColor(0.95, 0.78, 0.4)
    end
    f:Show()
end

-- The task whose people and monsters are marked, or none. Asked at every look of the window, which takes the card with add.
-- trip: what is done in one go with it (Planner). Returns what a click on the step does, when there are any.
function M.set(task, route, add, trip)
    if NS.db.marks == false or not task then task, trip = nil, nil end
    local id = trip and trip.id or task
    local key = trip and trip.key
    if id ~= M.id or key ~= M.key or (task and route ~= M.route) then M.change(task, route, trip, id, key) end
    if not M.hears then return end
    if add and not NS.db.platesAsked then M.card(add) end
    return "mark"
end
