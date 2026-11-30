-- ForeverGuide /fg probe: checks the client facts the plan relies on
-- (docs/FOREVER_GUIDE_ADDON_PLAN.md §2 "Still to confirm" and §6.3) and shows
-- them in a window whose text can be copied (Ctrl+A, Ctrl+C) and pasted into a
-- bug report. The same text is saved to ForeverGuideDB.probe on /reload.
--
-- Read-only: nothing here changes guide progress. The two test arrows only use
-- our own media/arrow.tga (points up) and Texture:SetRotation.

local _, NS = ...
local safe, isSecret = NS.safe, NS.isSecret

local PI = math.pi
local TWO_PI = 2 * PI
local ARROW = "Interface\\AddOns\\ForeverGuide\\media\\arrow"
-- Durotar, Mulgore, The Barrens, Tirisfal Glades, Silverpine Forest,
-- Orgrimmar, Thunder Bluff, Undercity, Zephras Isle.
-- 20-40: Alterac, Arathi, Hillsbrad, Stranglethorn, Swamp of Sorrows, Ashenvale, Thousand
-- Needles, Stonetalon, Desolace, Dustwallow, Wetlands, Moonglade, and the Riverglades (new in Forever).
local MAPS = { 1411, 1412, 1413, 1420, 1421, 1454, 1456, 1458, 2521,
    1416, 1417, 1424, 1434, 1435, 1440, 1441, 1442, 1443, 1445, 1437, 1450, 2548 }
-- Maps whose id nobody has read yet: looked up by name.
local NAMED = { "Darkspear" }
-- A load-on-demand addon with nothing in it but a marker (plan 5.4).
local LOD = "ForeverGuide_LoadTest"

local state = {
    samples = {}, -- label -> sample (see takeSample)
    answers = {}, -- question -> answer from the window buttons
    text = "",
}

-- Formatting -----------------------------------------------------------------

local function isNum(v)
    return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
end

local function fmt(v, decimals)
    if isSecret(v) then return "SECRET" end
    if v == nil then return "nil" end
    if type(v) == "boolean" then return v and "yes" or "no" end
    if type(v) == "number" then
        if not isNum(v) then return tostring(v) end
        return string.format("%." .. (decimals or 2) .. "f", v)
    end
    return tostring(v)
end

local function deg(rad)
    if not isNum(rad) or isSecret(rad) then return "?" end
    return string.format("%.1f", (rad % TWO_PI) * 180 / PI)
end

local function has(t, key)
    return type(t) == "table" and type(t[key]) == "function"
end

local function yesno(b)
    return b and "yes" or "no"
end

-- Client reads --------------------------------------------------------------

local function vec(x, y)
    if type(CreateVector2D) == "function" then
        local v = safe(CreateVector2D, x, y)
        if v then return v end
    end
    return { x = x, y = y }
end

local function getXY(pos)
    if type(pos) ~= "table" then return nil end
    if type(pos.GetXY) == "function" then
        local ok, x, y = pcall(pos.GetXY, pos)
        if ok then return x, y end
    end
    return pos.x, pos.y
end

-- World position of a normalised map position: instance, x (north), y (west).
local function worldPos(mapID, nx, ny)
    if not has(C_Map, "GetWorldPosFromMapPos") then return nil end
    local instance, pos = safe(C_Map.GetWorldPosFromMapPos, mapID, vec(nx, ny))
    local x, y = getXY(pos)
    return instance, x, y
end

-- Map rect the way §6.1 caches it: centre + GetMapWorldSize, as HereBeDragons does.
local function mapRect(mapID)
    local r = { id = mapID }
    if has(C_Map, "GetMapInfo") then
        local info = safe(C_Map.GetMapInfo, mapID)
        r.name = type(info) == "table" and info.name or nil
    end
    r.instance, r.cx, r.cy = worldPos(mapID, 0.5, 0.5)
    r.i00, r.x00, r.y00 = worldPos(mapID, 0, 0)
    r.i11, r.x11, r.y11 = worldPos(mapID, 1, 1)
    if has(C_Map, "GetMapWorldSize") then
        r.w, r.h = safe(C_Map.GetMapWorldSize, mapID)
    end
    if isNum(r.cx) and isNum(r.cy) and isNum(r.w) and isNum(r.h) and r.w ~= 0 and r.h ~= 0 then
        r.top = r.cx + r.h / 2
        r.left = r.cy + r.w / 2
    end
    return r
end

local function playerFacing()
    if type(GetPlayerFacing) ~= "function" then return nil, "missing" end
    local f = safe(GetPlayerFacing)
    if isSecret(f) then return nil, "secret" end
    if not isNum(f) then return nil, "nil" end
    return f, "ok"
end

local function takeSample(label)
    local s = { label = label }
    s.facing, s.facingState = playerFacing()
    if type(UnitPosition) == "function" then
        s.x, s.y, s.z, s.instance = safe(UnitPosition, "player")
    end
    if has(C_Map, "GetBestMapForUnit") then
        s.map = safe(C_Map.GetBestMapForUnit, "player")
        if isNum(s.map) and has(C_Map, "GetPlayerMapPosition") then
            s.mx, s.my = getXY(safe(C_Map.GetPlayerMapPosition, s.map, "player"))
        end
    end
    state.samples[label] = s
    return s
end

local function eventList(names)
    local out = {}
    for _, name in ipairs(names) do
        out[#out + 1] = name .. "=" .. yesno(NS.eventAllowed(name))
    end
    return table.concat(out, " ")
end

local function memoryKB()
    local update = (C_AddOns and C_AddOns.UpdateAddOnMemoryUsage) or UpdateAddOnMemoryUsage
    local get = (C_AddOns and C_AddOns.GetAddOnMemoryUsage) or GetAddOnMemoryUsage
    if type(update) == "function" then safe(update) end
    return safe(get, NS.name)
end

-- Zones of the NAMED list, found by name over the whole map id range.
local function namedMaps()
    local out = {}
    if not has(C_Map, "GetMapInfo") then return out end
    for id = 1, 3500 do
        local info = safe(C_Map.GetMapInfo, id)
        local name = type(info) == "table" and info.name
        if type(name) == "string" and not isSecret(name) then
            for _, part in ipairs(NAMED) do
                if name:find(part, 1, true) then out[#out + 1] = id end
            end
        end
    end
    return out
end

-- Every race the client knows, with its token: UnitRace only says the player's own.
local function raceTokens()
    local out = {}
    if not has(C_CreatureInfo, "GetRaceInfo") then return "C_CreatureInfo.GetRaceInfo MISSING" end
    for id = 1, 120 do
        local info = safe(C_CreatureInfo.GetRaceInfo, id)
        if type(info) == "table" and info.clientFileString then
            out[#out + 1] = id .. "=" .. fmt(info.raceName) .. "/" .. fmt(info.clientFileString)
        end
    end
    return table.concat(out, ", ")
end

-- /fg probe load: loads the test addon once. An addon loads once per session, so the answer
-- out of combat and the answer in combat need a /reload between them. Both are kept.

local function inCombat()
    return safe(InCombatLockdown) == true
end

function NS.probeLoad()
    local load = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
    local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    local list = NS.db.probeLoad or {}
    NS.db.probeLoad = list
    local combat = inCombat()
    if safe(isLoaded, LOD) then
        NS.msg("the test addon is already loaded in this session: /reload first.")
        return
    end
    local seen = 0
    local listener = CreateFrame("Frame")
    listener:RegisterEvent("ADDON_LOADED")
    listener:SetScript("OnEvent", function(_, _, name)
        if name == LOD then seen = seen + 1 end
    end)
    local start = type(debugprofilestop) == "function" and debugprofilestop() or nil
    local ok, loaded, reason = pcall(load, LOD)
    local took = start and debugprofilestop() - start or nil
    listener:UnregisterEvent("ADDON_LOADED")
    local line = (combat and "in combat" or "out of combat") .. ": " ..
        (type(load) ~= "function" and "LoadAddOn MISSING" or
        ("call ok " .. yesno(ok) .. ", returned " .. fmt(loaded) .. " " .. fmt(reason))) ..
        ", file ran " .. yesno(ForeverGuideLoadTest ~= nil) ..
        ", ADDON_LOADED " .. seen ..
        ", IsAddOnLoaded " .. fmt(safe(isLoaded, LOD)) ..
        ", " .. fmt(took, 3) .. " ms"
    list[combat and "combat" or "calm"] = line
    NS.msg("load test " .. line)
end

-- Report ---------------------------------------------------------------------

local function buildReport(window)
    local L = {}
    local function add(s) L[#L + 1] = s end

    add("ForeverGuide probe " .. NS.addonVersion())
    local version, build, _, toc = safe(GetBuildInfo)
    add("client: " .. fmt(version) .. " build " .. fmt(build) .. " toc " .. fmt(toc, 0) .. " project " .. fmt(WOW_PROJECT_ID, 0))
    if type(date) == "function" then add("when: " .. fmt(safe(date, "!%Y-%m-%d %H:%M UTC"))) end
    local race, raceFile, raceID = safe(UnitRace, "player")
    local class, classFile, classID = safe(UnitClass, "player")
    local level = safe(UnitLevel, "player")
    add("player: " .. fmt(race) .. " " .. fmt(class) .. " " .. fmt(level, 0) .. ", " ..
        fmt(safe(GetZoneText)) .. " / " .. fmt(safe(GetSubZoneText)))
    -- The route filters use site race names; the addon maps them to these tokens.
    local me = NS.Route and NS.Route.character() or {}
    add("guide character: race " .. fmt(me.race) .. " class " .. fmt(me.class) .. " start " .. fmt(me.start) ..
        (me.race and NS.data and NS.data.starts and not NS.data.starts[me.race] and " (RACE NOT KNOWN TO THE GUIDE)" or ""))
    add("race token " .. fmt(raceFile) .. " id " .. fmt(raceID, 0) .. ", class token " .. fmt(classFile) .. " id " .. fmt(classID, 0))

    add("races: " .. raceTokens())

    add("")
    add("== position (stand still)")
    local s = state.samples.open
    add("best map: " .. fmt(s.map, 0) .. " xy " .. fmt(s.mx, 4) .. ", " .. fmt(s.my, 4))
    add("UnitPosition: x=" .. fmt(s.x) .. " y=" .. fmt(s.y) .. " z=" .. fmt(s.z) .. " instance=" .. fmt(s.instance, 0))
    local iName, iType, _, _, _, _, _, iID = safe(GetInstanceInfo)
    add("GetInstanceInfo: " .. fmt(iName) .. " type=" .. fmt(iType) .. " instanceID=" .. fmt(iID, 0))
    add("on taxi: " .. fmt(safe(UnitOnTaxi, "player")) .. ", in instance: " .. fmt((safe(IsInInstance))))
    if isNum(s.map) and isNum(s.mx) and isNum(s.my) and isNum(s.x) and isNum(s.y) then
        local r = mapRect(s.map)
        if r.top then
            local north = r.top - r.h * s.my
            local west = r.left - r.w * s.mx
            local diff = math.sqrt((north - s.x) ^ 2 + (west - s.y) ^ 2)
            add("plan 6.1 check: map->world north=" .. fmt(north) .. " west=" .. fmt(west) ..
                ", off from UnitPosition by " .. fmt(diff) .. " yd (expect < 1)")
        else
            add("plan 6.1 check: no rect for map " .. fmt(s.map, 0))
        end
    end

    add("")
    add("== facing")
    add("GetPlayerFacing: " .. (type(GetPlayerFacing) == "function" and "exists" or "MISSING") .. ", state " .. fmt(s.facingState))
    add("at open (face north): " .. fmt(s.facing, 4) .. " rad = " .. deg(s.facing) .. " deg")
    local east = state.samples.east
    if east then
        add("after turning right to face east: " .. fmt(east.facing, 4) .. " rad = " .. deg(east.facing) .. " deg")
        if isNum(east.facing) and isNum(s.facing) then
            local turn = (east.facing - s.facing) % TWO_PI
            local verdict = "UNCLEAR"
            if math.abs(turn - 1.5 * PI) < 0.6 then verdict = "facing is CCW from north (as planned)"
            elseif math.abs(turn - 0.5 * PI) < 0.6 then verdict = "facing is CW from north (flip the sign in Geo)" end
            add("turn right changed facing by " .. deg(turn) .. " deg -> " .. verdict)
        end
    else
        add("after turning right to face east: not sampled (button 2)")
    end
    local walked = state.samples.walked
    if walked then
        local dx = isNum(walked.x) and isNum(s.x) and walked.x - s.x or nil
        local dy = isNum(walked.y) and isNum(s.y) and walked.y - s.y or nil
        local dmy = isNum(walked.my) and isNum(s.my) and walked.my - s.my or nil
        add("after walking north: dX=" .. fmt(dx) .. " dY=" .. fmt(dy) .. " (expect dX > 0, dY ~ 0), map dy=" .. fmt(dmy, 4) .. " (expect < 0)")
    else
        add("after walking north: not sampled (button 3)")
    end

    add("")
    add("== map rects: instance | GetMapWorldSize w x h | centre x,y | corner 0,0 | corner 1,1 | top, left")
    local maps = {}
    for _, id in ipairs(MAPS) do maps[#maps + 1] = id end
    local named = namedMaps()
    for _, id in ipairs(named) do maps[#maps + 1] = id end
    for _, id in ipairs(maps) do
        local r = mapRect(id)
        add(id .. " " .. fmt(r.name) .. ": inst " .. fmt(r.instance, 0) ..
            " | " .. fmt(r.w) .. " x " .. fmt(r.h) ..
            " | " .. fmt(r.cx) .. ", " .. fmt(r.cy) ..
            " | " .. fmt(r.x00) .. ", " .. fmt(r.y00) ..
            " | " .. fmt(r.x11) .. ", " .. fmt(r.y11) ..
            " | " .. fmt(r.top) .. ", " .. fmt(r.left))
    end

    if #named == 0 then add("no map named " .. table.concat(NAMED, ", ")) end

    add("")
    add("== APIs")
    local tex = window and window.probeTexture
    add("MenuUtil: " .. yesno(type(MenuUtil) == "table") ..
        " (CreateContextMenu " .. yesno(has(MenuUtil, "CreateContextMenu")) .. ")")
    add("Frame:SetResizeBounds: " .. yesno(window and type(window.SetResizeBounds) == "function") ..
        ", SetMinResize: " .. yesno(window and type(window.SetMinResize) == "function"))
    add("Texture:SetRotation: " .. yesno(tex and type(tex.SetRotation) == "function") ..
        ", SetColorTexture: " .. yesno(tex and type(tex.SetColorTexture) == "function"))
    add("C_Map GetMapWorldSize " .. yesno(has(C_Map, "GetMapWorldSize")) ..
        ", GetWorldPosFromMapPos " .. yesno(has(C_Map, "GetWorldPosFromMapPos")) ..
        ", GetPlayerMapPosition " .. yesno(has(C_Map, "GetPlayerMapPosition")) ..
        ", CreateVector2D " .. yesno(type(CreateVector2D) == "function"))
    add("C_QuestLog GetLogIndexForQuestID " .. yesno(has(C_QuestLog, "GetLogIndexForQuestID")) ..
        ", IsQuestFlaggedCompleted " .. yesno(has(C_QuestLog, "IsQuestFlaggedCompleted")) ..
        ", GetQuestObjectives " .. yesno(has(C_QuestLog, "GetQuestObjectives")) ..
        ", ReadyForTurnIn " .. yesno(has(C_QuestLog, "ReadyForTurnIn")))
    add("C_PlayerInfo.GetContentDifficultyQuestForPlayer " .. yesno(has(C_PlayerInfo, "GetContentDifficultyQuestForPlayer")) ..
        ", GetBindLocation " .. yesno(type(GetBindLocation) == "function") .. " = " .. fmt(safe(GetBindLocation)) ..
        ", C_TaxiMap.GetAllTaxiNodes " .. yesno(has(C_TaxiMap, "GetAllTaxiNodes")))
    local entries, quests = nil, nil
    if has(C_QuestLog, "GetNumQuestLogEntries") then entries, quests = safe(C_QuestLog.GetNumQuestLogEntries) end
    local firstInfo = has(C_QuestLog, "GetInfo") and safe(C_QuestLog.GetInfo, 1) or nil
    add("C_QuestLog.GetNumQuestLogEntries " .. yesno(has(C_QuestLog, "GetNumQuestLogEntries")) ..
        " = " .. fmt(entries, 0) .. ", " .. fmt(quests, 0) ..
        "; GetInfo " .. yesno(has(C_QuestLog, "GetInfo")) .. " type " .. type(firstInfo))
    local prof = {}
    if type(GetProfessions) == "function" then
        local a, b, c, d, e = safe(GetProfessions)
        for _, index in pairs({ a, b, c, d, e }) do
            prof[#prof + 1] = type(GetProfessionInfo) == "function" and fmt((safe(GetProfessionInfo, index))) or fmt(index, 0)
        end
    end
    add("GetProfessions " .. yesno(type(GetProfessions) == "function") .. " = " .. table.concat(prof, ", "))
    add("C_SpellBook.IsSpellKnown " .. yesno(has(C_SpellBook, "IsSpellKnown")) ..
        ", IsSpellKnown " .. yesno(type(IsSpellKnown) == "function") ..
        ", C_Minimap.GetViewRadius " .. yesno(has(C_Minimap, "GetViewRadius")) ..
        " = " .. fmt(has(C_Minimap, "GetViewRadius") and safe(C_Minimap.GetViewRadius) or nil) .. " yd")
    add("C_AddOns.LoadAddOn " .. yesno(has(C_AddOns, "LoadAddOn")) ..
        ", LoadAddOn " .. yesno(type(LoadAddOn) == "function") ..
        ", IsAddOnLoadOnDemand(" .. LOD .. ") " .. fmt(has(C_AddOns, "IsAddOnLoadOnDemand") and safe(C_AddOns.IsAddOnLoadOnDemand, LOD) or nil))
    local results = NS.db and NS.db.probeLoad or {}
    add("load test (/fg probe load) out of combat: " .. fmt(results.calm or "not run"))
    add("load test (/fg probe load) in combat: " .. fmt(results.combat or "not run"))
    add("issecretvalue " .. yesno(type(issecretvalue) == "function") ..
        ", C_EventUtils.IsEventValid " .. yesno(has(C_EventUtils, "IsEventValid")) ..
        ", C_Timer.After " .. yesno(has(C_Timer, "After")) ..
        ", debugprofilestop " .. yesno(type(debugprofilestop) == "function") ..
        ", AddonCompartmentFrame " .. yesno(AddonCompartmentFrame ~= nil))
    add("events: " .. eventList({ "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "QUEST_LOG_UPDATE",
        "UNIT_QUEST_LOG_CHANGED", "QUEST_DATA_LOAD_RESULT", "PLAYER_LEVEL_UP" }))
    add("events: " .. eventList({ "GOSSIP_SHOW", "GOSSIP_CLOSED", "QUEST_DETAIL", "QUEST_FINISHED",
        "TAXIMAP_OPENED", "TAXIMAP_CLOSED", "HEARTHSTONE_BOUND", "MERCHANT_CLOSED", "TRAINER_CLOSED",
        "PLAYER_REGEN_ENABLED", "ZONE_CHANGED_NEW_AREA" }))
    add("events: " .. eventList({ "UNIT_FLAGS", "PLAYER_CONTROL_LOST", "PLAYER_CONTROL_GAINED",
        "SKILL_LINES_CHANGED", "SPELLS_CHANGED", "BAG_UPDATE_DELAYED", "PLAYER_DEAD", "PLAYER_UNGHOST" }))

    add("")
    add("== screen")
    local mm = Minimap
    if mm then
        add("Minimap: " .. fmt(safe(mm.GetWidth, mm), 1) .. " x " .. fmt(safe(mm.GetHeight, mm), 1) ..
            ", scale " .. fmt(safe(mm.GetScale, mm)) .. ", effective " .. fmt(safe(mm.GetEffectiveScale, mm)) ..
            ", zoom " .. fmt(safe(mm.GetZoom, mm), 0) ..
            ", shape " .. fmt(type(GetMinimapShape) == "function" and safe(GetMinimapShape) or "ROUND (no GetMinimapShape)"))
    else
        add("Minimap: MISSING")
    end
    if UIParent then
        add("UIParent: " .. fmt(safe(UIParent.GetWidth, UIParent), 0) .. " x " .. fmt(safe(UIParent.GetHeight, UIParent), 0) ..
            ", effective scale " .. fmt(safe(UIParent.GetEffectiveScale, UIParent)))
    end

    add("")
    add("== arrow test")
    add("red arrow (SetRotation -90 deg, should point RIGHT): " .. (state.answers.static or "not answered"))
    add("green arrow (should point to world north while you turn): " .. (state.answers.live or "not answered"))

    add("")
    add("== addon")
    local packs, names = 0, {}
    for id in pairs(NS.packs) do
        packs = packs + 1
        names[#names + 1] = id
    end
    table.sort(names)
    local collect = type(collectgarbage) == "function"
    if collect then safe(collectgarbage, "collect") end
    add("data packs registered: " .. packs .. (packs > 0 and (" (" .. table.concat(names, ", ") .. ")") or ""))
    add("memory: " .. fmt(memoryKB(), 1) .. " KB" .. (collect and " (after a full garbage collection)" or ""))
    return table.concat(L, "\n")
end

-- Window ---------------------------------------------------------------------

local window

local function solid(tex, r, g, b, a)
    if type(tex.SetColorTexture) == "function" then
        tex:SetColorTexture(r, g, b, a)
    else
        safe(tex.SetTexture, tex, r, g, b, a)
    end
end

local function text(parent, template, layer)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY")
    local font = _G[template] or _G.GameFontHighlightSmall
    if font then fs:SetFontObject(font) end
    fs:SetJustifyH("LEFT")
    return fs
end

local function button(parent, label, width, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, 22)
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    solid(bg, 0.28, 0.21, 0.11, 0.95)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    solid(hl, 0.88, 0.72, 0.35, 0.25)
    local fs = text(b, "GameFontHighlightSmall")
    fs:SetPoint("CENTER")
    fs:SetJustifyH("CENTER")
    fs:SetText(label)
    b:SetScript("OnClick", onClick)
    return b
end

local function refresh()
    if not window then return end
    state.text = buildReport(window)
    window.edit:SetText(state.text)
    if NS.db then
        NS.db.probe = { text = state.text, at = type(time) == "function" and time() or nil }
    end
end

local function selectAll()
    window.edit:SetFocus()
    window.edit:HighlightText()
end

local function answer(question, value)
    return function()
        state.answers[question] = value
        refresh()
    end
end

local function liveUpdate(self, elapsed)
    self.acc = (self.acc or 0) + elapsed
    if self.acc < 0.05 then return end
    self.acc = 0
    local f = playerFacing()
    if f then
        self.live:SetRotation(-f)
        self.live:Show()
        self.liveText:SetText("facing " .. deg(f) .. " deg")
    else
        self.live:Hide()
        self.liveText:SetText("no facing value")
    end
end

local function createWindow()
    local f = CreateFrame("Frame", "ForeverGuideProbeFrame", UIParent)
    f:SetSize(760, 460)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if type(f.SetClampedToScreen) == "function" then f:SetClampedToScreen(true) end
    if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, "ForeverGuideProbeFrame") end

    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    solid(bg, 0.07, 0.05, 0.04, 0.94)
    local edge = f:CreateTexture(nil, "BORDER")
    edge:SetPoint("TOPLEFT")
    edge:SetPoint("TOPRIGHT")
    edge:SetHeight(2)
    solid(edge, 0.88, 0.72, 0.35, 1)
    f.probeTexture = edge

    local title = text(f, "GameFontNormal")
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText("ForeverGuide probe: click Select all, press Ctrl+C, paste it into your reply")

    -- Report (left): read-only multi-line edit box in a scroll frame.
    local scroll = CreateFrame("ScrollFrame", nil, f)
    scroll:SetPoint("TOPLEFT", 12, -34)
    scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", 482, 44)
    local sbg = scroll:CreateTexture(nil, "BACKGROUND")
    sbg:SetAllPoints()
    solid(sbg, 0, 0, 0, 0.5)
    local edit = CreateFrame("EditBox", nil, scroll)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetWidth(462)
    local font = _G.ChatFontNormal or _G.GameFontHighlightSmall
    if font then edit:SetFontObject(font) end
    edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() f:Hide() end)
    edit:SetScript("OnTextChanged", function(self, userInput)
        if userInput then self:SetText(state.text) end -- keep it read-only
    end)
    edit:SetScript("OnCursorChanged", function(_, _, y, _, h)
        local top = scroll:GetVerticalScroll()
        local height = scroll:GetHeight()
        local cursor = -y
        if cursor < top then
            scroll:SetVerticalScroll(cursor)
        elseif cursor + h > top + height then
            scroll:SetVerticalScroll(cursor + h - height)
        end
    end)
    scroll:SetScrollChild(edit)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = self:GetVerticalScrollRange() or 0
        local v = self:GetVerticalScroll() - delta * 40
        if v < 0 then v = 0 elseif v > range then v = range end
        self:SetVerticalScroll(v)
    end)
    f.edit = edit

    local sel = button(f, "Select all", 110, selectAll)
    sel:SetPoint("BOTTOMLEFT", 12, 12)
    local again = button(f, "Re-run", 80, function() takeSample("open") refresh() end)
    again:SetPoint("LEFT", sel, "RIGHT", 8, 0)

    -- Steps and arrows (right).
    local x0 = 500
    local function line(y, s, template)
        local fs = text(f, template or "GameFontHighlightSmall")
        fs:SetPoint("TOPLEFT", x0, y)
        fs:SetWidth(248)
        fs:SetText(s)
        return fs
    end
    line(-34, "1. Face north (minimap N straight up), then:")
    button(f, "Sample: facing north", 248, function() takeSample("open") refresh() end):SetPoint("TOPLEFT", x0, -50)
    line(-80, "2. Turn right until you face east, then:")
    button(f, "Sample: facing east", 248, function() takeSample("east") refresh() end):SetPoint("TOPLEFT", x0, -96)
    line(-126, "3. Face north again, walk ~20 yards straight ahead, then:")
    button(f, "Sample: walked north", 248, function() takeSample("walked") refresh() end):SetPoint("TOPLEFT", x0, -142)

    line(-176, "4. Which way does the red arrow point?")
    local static = f:CreateTexture(nil, "ARTWORK")
    static:SetTexture(ARROW)
    static:SetSize(48, 48)
    static:SetPoint("TOPLEFT", x0, -194)
    static:SetVertexColor(0.9, 0.25, 0.2)
    if type(static.SetRotation) == "function" then static:SetRotation(-PI / 2) end
    local bw = 46
    local dirs = { "Right", "Left", "Up", "Down" }
    for i, d in ipairs(dirs) do
        button(f, d, bw, answer("static", d:upper())):SetPoint("TOPLEFT", x0 + 56 + (i - 1) * (bw + 2), -206)
    end

    line(-256, "5. Turn around slowly. Does the green arrow keep pointing to world north (where the minimap N is)?")
    local live = f:CreateTexture(nil, "ARTWORK")
    live:SetTexture(ARROW)
    live:SetSize(48, 48)
    live:SetPoint("TOPLEFT", x0, -290)
    live:SetVertexColor(0.24, 0.6, 0.35)
    f.live = live
    f.liveText = line(-342, "")
    button(f, "Yes", 60, answer("live", "YES, follows north")):SetPoint("TOPLEFT", x0 + 56, -300)
    button(f, "No, mirrored", 100, answer("live", "NO, turns the wrong way")):SetPoint("TOPLEFT", x0 + 120, -300)

    line(-366, "Then click Select all and copy. The text is also saved to SavedVariables\\ForeverGuide.lua after /reload.")

    local close = button(f, "Close", 80, function() f:Hide() end)
    close:SetPoint("BOTTOMRIGHT", -12, 12)

    f:SetScript("OnShow", function(self) self:SetScript("OnUpdate", liveUpdate) end)
    f:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    f:SetScript("OnUpdate", liveUpdate)
    return f
end

function NS.runProbe()
    if not window then window = createWindow() end
    takeSample("open")
    refresh()
    window:Show()
    NS.msg("probe ready: " .. #state.text .. " characters. Follow the steps in the window, then Select all and Ctrl+C.")
    return state.text
end

-- For tests: take a sample and build the report without the window buttons.
NS.probeSample = takeSample

-- For tests: the report without the window.
function NS.probeReport()
    if not state.samples.open then takeSample("open") end
    return buildReport(window)
end

NS.addCommand("probe", function(rest)
    if rest:lower() == "load" then NS.probeLoad() else NS.runProbe() end
end, "client check: copy the window text into a bug report (/fg probe load: load-on-demand test)")
