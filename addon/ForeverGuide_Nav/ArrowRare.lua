-- ForeverGuide arrow, what is rare: kept as text (ArrowText.lua, generated from this file: npm run addon:data), compiled
-- when it is needed and let go in the next frame. So nothing here may keep state, and nothing outside may keep a function
-- of it.

local NS = ForeverGuideNS
if NS.arrowText and loadstring and not NS.compiling then return end

local Arrow, read = NS.Arrow, NS.State.read
local M = {}
NS.ArrowRare.Arrow = M

-- What says nothing but "go there": the arrival steps of the guides. Other rows without an action may be a
-- kill or an errand (the data does not say), so being near proves nothing.
function M.isTravel(t)
    local route = NS.Progress.route()
    return route and t and t[3] == 3 and not t[7][1] and t[5] and NS.Route.flag(route.steps[t[1]], "A") or false
end

-- The player stands at the target: a travel task is proven. Never against a tick or untick by hand.
function M.arrived(target, ticked)
    local t, P, before = target[5], NS.Progress, nil
    if t and t == P.current() and M.isTravel(t) then
        local step = NS.char.ticks[t[1]]
        if not ticked[t[1] .. t[2]] and not (type(step) == "table" and step[t[2]]) then
            ticked[t[1] .. t[2]] = true
            before = NS.char.cursor
            P.tick(t, true)
        end
    end
    -- onArrive(row, cursor): the cursor, for P.undo, only when the row was ticked.
    if Arrow.onArrive then NS.safe(Arrow.onArrive, t, before) end
end

-- Where the target is, in words. far: on another continent; only between the two old ones (0 and 1) there is
-- a zeppelin.
function M.place(target, instance)
    local id, zone, land = target[1], nil, nil
    for _ = 1, instance and 8 or 1 do
        local info = id and C_Map and read(C_Map.GetMapInfo, id)
        if type(info) ~= "table" or NS.isSecret(info.name) then break end
        land = info.name
        zone = zone or land
        if info.mapType == 2 then break end -- the continent
        id = info.parentMapID
    end
    local at = ("%.1f, %.1f"):format(target[2], target[3])
    if not zone then return at end
    if not instance then return zone .. " " .. at end
    return "Go to " .. zone .. (land ~= zone and " (" .. land .. ")" or "")
        .. (target[8] + instance == 1 and target[8] * instance == 0 and ", take the zeppelin. " or ". ") .. at
end

function M.make()
    local frame = CreateFrame("Frame", nil, UIParent)
    Arrow.frame = frame
    frame:Hide()
    frame:SetSize(160, 90)
    frame:SetPoint("TOP", 0, -120)
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(48, 48)
    icon:SetPoint("TOP")
    icon:SetVertexColor(0.88, 0.72, 0.35)
    local function words(font)
        local fs = frame:CreateFontString(nil, "OVERLAY", _G[font] and font or nil)
        if not _G[font] and fs.SetFont then fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 12, "OUTLINE") end
        return fs
    end
    local title = words("GameFontNormal")
    title:SetPoint("TOP", icon, "BOTTOM", 0, -2)
    local line = words("GameFontHighlight")
    line:SetPoint("TOP", title, "BOTTOM", 0, -2)
    return frame, icon, line, title
end
