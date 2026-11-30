-- ForeverGuide arrow (plan §6.2): points at one target, says when the player has arrived, and tells the
-- planner when the player moved.
--
-- States: "arrow"; "here" (arrived); "far" (another continent); "map" (the map has no rect); "taxi"; "none"
-- (the client gives no position or facing, or the target has no place). Only the first two have an OnUpdate:
-- at most 20 a second, two client calls, no garbage. The others wait for an event.
--
-- For the UI:      Arrow.anchor(...), show(on), text(), onChange
-- For the planner: Arrow.point(...), clear(), onMove(), onArrive; Geo.distance, State.position
--
-- Written small on purpose (plan §9): numbers stand where they are used, what is rare shares one function.

local NS = ForeverGuideNS
if NS.Arrow then return end
local Geo, State, safe, read = NS.Geo, NS.State, NS.safe, NS.State.read
local position, facingNow, vector = State.position, State.facing, Geo.vector

local Arrow = {}
NS.Arrow = Arrow

local frame, icon, line, title
local target                    -- { map, x, y, name, row of the guide, north, west, instance }
local state, text, yards        -- yards: what the arrow shows, only in "arrow"
local visible                   -- the frame is on screen
local waiting                   -- a look is on its way
local watching
local turned
local since, sampled, streak = 0, 0, 0
local sNorth, sWest             -- the last arrival sample
local moves = {}                -- { yards, fn, north, west, instance }
local ticked = {}               -- travel tasks ticked in this session: an undo is not fought
local look

-- fn(north, west, instance) whenever the player moved more than so many yards (first call: now), while the
-- arrow is on screen and knows where that is. No fn: the one who asked before under this key is let go.
function Arrow.onMove(key, n, fn)
    moves[key] = fn and { n, fn, 0, 0, false } or nil
end
local function moved(north, west, instance)
    for _, m in next, moves do
        if instance ~= m[5] or (north - m[3]) ^ 2 + (west - m[4]) ^ 2 > m[1] ^ 2 then
            m[3], m[4], m[5] = north, west, instance
            safe(m[2], north, west, instance)
        end
    end
end

-- What says nothing but "go there": the arrival steps of the guides. Other rows without an action may be a
-- kill or an errand (the data does not say), so being near proves nothing.
function Arrow.isTravel(t)
    local route = NS.Progress.route()
    return route and t and t[3] == 3 and not t[7][1] and t[5] and NS.Route.flag(route.steps[t[1]], "A") or false
end

-- The player stands at the target: a travel task is proven. Never against a tick or untick by hand.
local function arrived()
    local t, P, before = target[5], NS.Progress, nil
    if t and t == P.current() and Arrow.isTravel(t) then
        local step = NS.char.ticks[t[1]]
        if not ticked[t[1] .. t[2]] and not (type(step) == "table" and step[t[2]]) then
            ticked[t[1] .. t[2]] = true
            before = NS.char.cursor
            P.tick(t, true)
        end
    end
    -- onArrive(row, cursor): the cursor, for P.undo, only when the row was ticked.
    if Arrow.onArrive then safe(Arrow.onArrive, t, before) end
end

-- Where the target is, in words. far: on another continent; only between the two old ones (0 and 1) there is
-- a zeppelin.
local function place(instance)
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

-- Every tick: two client calls, no C_Map, nothing new in memory. 20 a second; 2 a second once arrived.
local function tick(_, elapsed)
    since = since + elapsed
    if since < (yards and 0.05 or 0.5) then return end
    sampled, since = sampled + since, 0
    local north, west, instance = position()
    if instance ~= target[8] then return look() end
    local far, bearing = vector(north, west, target[6], target[7])
    if sampled >= 0.5 then
        local step = sNorth and (north - sNorth) ^ 2 + (west - sWest) ^ 2 or 0
        sampled, sNorth, sWest = 0, north, west
        if step > 100 then look() end -- 20 yards a second: a flight the client had not told of yet
        if state ~= (yards and "arrow" or "here") then return end
        if far > (yards and 10 or 15) == (yards ~= nil) then
            streak = 0
        else
            -- Two samples in a row. Faster than a run is passing through: that starts the count again.
            streak = yards and step > 25 and 1 or streak + 1
            if streak > 1 and not (yards and read(UnitIsDeadOrGhost, "player") == true) then return look(true) end
        end
    end
    if yards then
        local facing = facingNow()
        if not facing then return look() end
        local turn = Geo.rotation(bearing, facing)
        if turn - turned > 0.01 or turned - turn > 0.01 then
            turned = turn
            icon:SetRotation(turn)
        end
        far = far + 0.5
        far = far - far % 1
        if far ~= yards then
            yards = far
            if line.SetFormattedText then line:SetFormattedText("%d yd", far) else line:SetText(far .. " yd") end
        end
    end
    moved(north, west, instance)
end
Arrow.tick = tick

local function again()
    waiting = nil
    look()
end
-- A look later on, not more than one at a time.
local function later(seconds)
    if waiting or not (C_Timer and C_Timer.After) then return end
    waiting = true
    C_Timer.After(seconds, again)
end
-- The client may say a moment after the event that this is (not) a flight.
local function event()
    look()
    later(1)
end

-- Events: only while there is something they could change.
local function watch(on)
    if on == watching then return end
    watching = on
    for _, name in ipairs({ "PLAYER_CONTROL_LOST", "PLAYER_CONTROL_GAINED", "PLAYER_ENTERING_WORLD",
        "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_ENABLED" }) do
        (on and NS.on or NS.off)(name, event)
    end
end

-- What can be shown now? flip: the tick saw two samples and "arrow" becomes "here", or the other way round.
-- (Events call it without arguments.)
function look(flip)
    if not target or not visible then return end
    local x = target[2]
    watch(x ~= nil)
    if x and not target[6] and Geo.rect(target[1], true) then -- a map the client did not know before
        target[6], target[7], target[8] = Geo.world(target[1], x, target[3])
    end
    local north, west, instance = position()
    local new, words
    if not x then
        new, words = "none", ""
    elseif State.taxi() then
        new = "taxi"
    elseif not target[6] then
        new, words = "map", place() .. ", see minimap"
    elseif not instance then
        new = "none"
    elseif instance ~= target[8] then
        if read(IsInInstance) == true then new = "none" else new, words = "far", place(instance) end
    elseif not facingNow() then
        new = "none"
    elseif (state == "here") == (flip == true) then
        new = "arrow"
    else
        new, words = "here", "Here"
    end
    local moving = new == "arrow" or new == "here"
    local old, oldText = state, text
    state, text = new, new ~= "arrow" and (words or place()) or nil
    if new ~= old then
        -- The first tick comes at once.
        since, sampled, streak, sNorth, turned = 0.5, 0, 0, nil, 0
        yards = new == "arrow" and -1 or nil
        icon:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\" .. (new == "here" and "here" or "arrow"))
        icon:SetRotation(0);
        (moving and icon.Show or icon.Hide)(icon)
        frame:SetScript("OnUpdate", moving and tick or nil)
    end
    if text then line:SetText(text) end
    title:SetText(target[4] or "")
    if x and new == "none" then later(2) end
    if instance then moved(north, west, instance) end
    if (old ~= new or oldText ~= text) and Arrow.onChange then safe(Arrow.onChange, state, text) end
    if flip and new == "here" then arrived() end
end

local function build()
    if frame then return end
    frame = CreateFrame("Frame", nil, UIParent)
    Arrow.frame = frame
    frame:Hide()
    frame:SetSize(160, 90)
    frame:SetPoint("TOP", 0, -120)
    icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(48, 48)
    icon:SetPoint("TOP")
    icon:SetVertexColor(0.88, 0.72, 0.35)
    title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", icon, "BOTTOM", 0, -2)
    line = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    line:SetPoint("TOP", title, "BOTTOM", 0, -2)
    local function shown(on)
        visible, state = on, nil
        frame:SetScript("OnUpdate", nil)
        watch(false)
        look()
    end
    frame:SetScript("OnShow", function() shown(true) end)
    frame:SetScript("OnHide", function() shown(false) end)
end

-- Shows what there is to show; on: switches it off (false) and on again (true).
function Arrow.show(on)
    if on ~= nil then Arrow.off = not on end
    if target and not Arrow.off and NS.db.arrow then
        build()
        if visible then look() else frame:Show() end
    elseif frame then
        frame:Hide()
    end
end

-- The target: a map position in percent, what it is called, and its row of the guide or nil. Without a position
-- only the name is shown. Pointing at the same place again only changes the name.
function Arrow.point(map, x, y, name, row)
    if not (map and x and y) then map, x, y = nil, nil, nil end
    local t = target
    if t and t[1] == map and t[2] == x and t[3] == y and t[5] == row then
        t[4] = name
    else
        target, state = { map, x, y, name, row, nil, nil, nil }, nil
    end
    Arrow.show()
end

function Arrow.clear()
    target, state = nil, nil
    Arrow.show()
end

-- As Region:SetPoint. The frame is Arrow.frame after it.
function Arrow.anchor(...)
    build()
    frame:ClearAllPoints()
    frame:SetPoint(...)
end

-- State; what the line under the arrow says when it is not the distance; the distance; the target's name; the target
-- (look, do not keep). onChange(state, text) is called when one of the first two changes.
function Arrow.text()
    return state, text, yards and yards >= 0 and yards or nil, target and target[4], target
end
