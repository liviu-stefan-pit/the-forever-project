-- Open client questions of phases 0-3 (plan §2 "Still to confirm in the game", §6.3).

local _, T = ...
local safe, num, call = T.safe, T.num, T.call

local function level()
    local l = safe(UnitLevel, "player")
    return num(l) and l or 0
end

local function horde()
    return safe(UnitFactionGroup, "player") ~= "Alliance"
end

-- A race that is none of the known ones: how the client names a Skyborne is what we want to find out.
local CLASSIC = { Orc = 1, Troll = 1, Tauren = 1, Scourge = 1, Human = 1, Dwarf = 1, NightElf = 1, Gnome = 1 }
local function skyborne()
    local _, token = safe(UnitRace, "player")
    return type(token) == "string" and not CLASSIC[token]
end

-- Facts read without the player -----------------------------------------------------

local function auto(id, title, measure, fit, who)
    T.add({ id = id, phase = "3", title = title, auto = true, measure = measure, fit = fit, who = who })
end

auto("p3.client", "Client build", function()
    local version, build, when, toc = safe(GetBuildInfo)
    return toc == 16001, { version = version, build = build, date = when, toc = toc, project = WOW_PROJECT_ID }
end)

auto("p3.guide", "The guide loads and knows this character", function()
    local NS = T.guide()
    if not NS then return "fail", { why = "ForeverGuide is not loaded" } end
    local me, D = NS.Route.character(), NS.data
    return me.race ~= nil and D.starts[me.race] ~= nil and D.chains[me.start or ""] ~= nil,
        { race = me.race, class = me.class, start = me.start }
end, horde, "a Horde character")

auto("p3.races", "Every race the client knows", function()
    local races, found = {}, false
    for id = 1, 120 do
        local info = call("C_CreatureInfo.GetRaceInfo", id)
        if type(info) == "table" and info.clientFileString then
            local line = tostring(info.raceName) .. "/" .. tostring(info.clientFileString)
            races["r" .. id] = line
            if line:find("Skyborne", 1, true) then found = true end
        end
    end
    return found, { races = races }
end)

auto("p3.skyborne", "Skyborne race token", function()
    local name, token, id = safe(UnitRace, "player")
    local NS = T.guide()
    local me = NS and NS.Route.character() or {}
    return me.race == "Skyborne" and me.start == "zephras-isle",
        { name = name, token = token, id = id, guideRace = me.race, guideStart = me.start }
end, skyborne, "a Skyborne")

-- One line a map; missing or zero ones are named in `bad`.
local FIELDS = { "inst", "w", "h", "cx", "cy", "x00", "y00", "x11", "y11" }
local function readRects(ids)
    local out, bad = {}, {}
    for _, id in ipairs(ids) do
        local r = T.mapRect(id)
        if not r.ok then bad[#bad + 1] = tostring(id) end
        local row = { T.isSecret(r.name) and "SECRET" or tostring(r.name) }
        for _, key in ipairs(FIELDS) do
            local v = r[key]
            row[#row + 1] = T.isSecret(v) and "SECRET" or num(v) and string.format("%.2f", v) or tostring(v)
        end
        out["m" .. id] = table.concat(row, " | ")
    end
    return #bad == 0, { row = "name | inst | w | h | centre x | y | corner 0,0 x | y | corner 1,1 x | y", rects = out,
        bad = #bad > 0 and table.concat(bad, " ") or nil }
end

local function rects(id, title, ids)
    auto(id, title, function() return readRects(ids) end)
end

rects("p3.rects.1-20", "Map sizes, levels 1-20", { 1411, 1412, 1413, 1420, 1421, 1454, 1456, 1458 })
rects("p3.rects.20-40", "Map sizes, levels 20-40", { 1416, 1417, 1424, 1434, 1435, 1437, 1440, 1441, 1442, 1443, 1445, 1450 })
rects("p3.rect.2548", "Map size, Riverglades", { 2548 })
rects("p3.rect.2521", "Map size, Zephras Isle", { 2521 })

auto("p3.rect.darkspear", "Map size, Darkspear Islands", function()
    local ids = {}
    for id = 1, 3500 do
        local info = call("C_Map.GetMapInfo", id)
        local name = type(info) == "table" and info.name
        if type(name) == "string" and not T.isSecret(name) and name:find("Darkspear", 1, true) then ids[#ids + 1] = id end
    end
    if #ids == 0 then return "info", { found = 0 } end
    local ok, data = readRects(ids)
    return ok and "pass" or "info", data -- a zero rect is an answer too: the arrow hides there (§6.1)
end)

auto("p3.position.here", "Map to world formula where this character stands", function()
    local p = T.position()
    if not p.off then return "info", p end
    return p.off < 1, p
end)

-- APIs: every path must be a function. `read` adds values.
local function apis(id, title, paths, read)
    auto(id, title, function()
        local missing = {}
        for _, path in ipairs(paths) do
            if type(T.lookup(path)) ~= "function" then missing[#missing + 1] = path end
        end
        return #missing == 0, { missing = #missing > 0 and table.concat(missing, " ") or nil, values = safe(read) }
    end)
end

apis("p3.api.questlog", "Quest log calls", {
    "C_QuestLog.GetLogIndexForQuestID", "C_QuestLog.IsQuestFlaggedCompleted", "C_QuestLog.GetQuestObjectives",
    "C_QuestLog.ReadyForTurnIn", "C_QuestLog.GetNumQuestLogEntries", "C_QuestLog.GetInfo",
}, function()
    local entries, quests = call("C_QuestLog.GetNumQuestLogEntries")
    local info = call("C_QuestLog.GetInfo", 1)
    return { entries = entries, quests = quests, info = type(info), questID = type(info) == "table" and info.questID or nil }
end)
apis("p3.api.professions", "Profession calls", { "GetProfessions", "GetProfessionInfo" }, function()
    local out = {}
    local a, b, c, d, e = safe(GetProfessions)
    for _, index in pairs({ a = a, b = b, c = c, d = d, e = e }) do
        local name, _, rank, max, _, _, line = safe(GetProfessionInfo, index)
        out[#out + 1] = { name = name, rank = rank, max = max, line = line }
    end
    return out
end)
apis("p3.api.spells", "Spell calls", { "C_SpellBook.IsSpellKnown" }, function()
    return { old = type(IsSpellKnown) == "function" }
end)
apis("p3.api.addons", "Addon loading calls", {
    "C_AddOns.LoadAddOn", "C_AddOns.IsAddOnLoaded", "C_AddOns.IsAddOnLoadOnDemand", "C_AddOns.GetAddOnMetadata",
}, function()
    return { old = type(LoadAddOn) == "function", onDemand = call("C_AddOns.IsAddOnLoadOnDemand", "ForeverGuide_TestLoadA") }
end)
apis("p3.api.map", "Map and travel calls", {
    "C_Map.GetMapWorldSize", "C_Map.GetWorldPosFromMapPos", "C_Map.GetPlayerMapPosition", "C_Map.GetBestMapForUnit",
    "CreateVector2D", "UnitPosition", "GetPlayerFacing", "C_TaxiMap.GetAllTaxiNodes", "GetBindLocation", "UnitOnTaxi",
}, function()
    return { bind = (safe(GetBindLocation)) }
end)
apis("p3.api.ui", "Window and timer calls", {
    "MenuUtil.CreateContextMenu", "C_Timer.After", "C_EventUtils.IsEventValid", "debugprofilestop", "issecretvalue",
    "C_PlayerInfo.GetContentDifficultyQuestForPlayer",
}, function()
    local f = T.frame
    local tex = f:CreateTexture()
    return {
        SetResizeBounds = type(f.SetResizeBounds), SetMinResize = type(f.SetMinResize),
        SetRotation = type(tex.SetRotation), SetColorTexture = type(tex.SetColorTexture),
        compartment = AddonCompartmentFrame ~= nil, profiler = type(C_AddOnProfiler),
        reload = type(T.lookup("C_UI.Reload") or ReloadUI), errorHandler = type(seterrorhandler),
    }
end)

local EVENTS = [[QUEST_ACCEPTED QUEST_REMOVED QUEST_TURNED_IN QUEST_LOG_UPDATE UNIT_QUEST_LOG_CHANGED QUEST_DATA_LOAD_RESULT
    PLAYER_LEVEL_UP PLAYER_XP_UPDATE GOSSIP_SHOW GOSSIP_CLOSED QUEST_GREETING QUEST_DETAIL QUEST_FINISHED TAXIMAP_OPENED
    TAXIMAP_CLOSED HEARTHSTONE_BOUND MERCHANT_CLOSED TRAINER_CLOSED PLAYER_REGEN_DISABLED PLAYER_REGEN_ENABLED
    ZONE_CHANGED_NEW_AREA UNIT_FLAGS PLAYER_CONTROL_LOST PLAYER_CONTROL_GAINED SKILL_LINES_CHANGED SPELLS_CHANGED
    BAG_UPDATE_DELAYED PLAYER_DEAD PLAYER_UNGHOST GROUP_ROSTER_UPDATE]]
auto("p3.events", "Game events the guide listens to", function()
    local missing = {}
    for name in EVENTS:gmatch("%S+") do
        if not T.eventValid(name) then missing[#missing + 1] = name end
    end
    return #missing == 0, { missing = #missing > 0 and table.concat(missing, " ") or nil }
end)

auto("p3.minimap", "Minimap radius in yards at every zoom", function()
    local mm = Minimap
    if not mm then return "fail", { why = "no Minimap" } end
    local zoom, levels = safe(mm.GetZoom, mm), safe(mm.GetZoomLevels, mm)
    local now, radius = call("C_Minimap.GetViewRadius"), {}
    if num(zoom) then
        for z = 0, math.min(num(levels) and levels or 6, 10) - 1 do
            safe(mm.SetZoom, mm, z)
            radius["zoom" .. z] = call("C_Minimap.GetViewRadius")
        end
        safe(mm.SetZoom, mm, zoom)
    end
    return num(now) and now > 0, {
        zoom = zoom, levels = levels, now = now, radius = radius,
        w = safe(mm.GetWidth, mm), h = safe(mm.GetHeight, mm), scale = safe(mm.GetEffectiveScale, mm),
        shape = safe(GetMinimapShape) or "round", indoors = safe(IsIndoors),
        ui = UIParent and safe(UIParent.GetEffectiveScale, UIParent) or nil,
    }
end)

auto("p3.memory", "Memory after a full garbage collection", function()
    safe(collectgarbage, "collect")
    local total, each = T.memory()
    return "info", { kb = total, addons = each }
end)

-- Things the player does --------------------------------------------------------------

T.add({
    id = "p3b.window", phase = "3b", title = "This window", each = true,
    text = "Welcome! This window shows one check at a time. Take your time. You can drag the window, close it with X and " ..
        "open it again by typing /fgtest.\n\nAnswers are written to disk only when you click Save (the screen reloads for a " ..
        "moment) or log out normally. If the game crashes, only the answers since the last Save are lost.",
    ask = "Can you read all of this, with nothing cut off?",
})

local function loadTest(letter, inCombat, hint)
    local name = "ForeverGuide_TestLoad" .. letter
    return function(env)
        if T.inCombat() ~= inCombat then return nil, nil, hint end
        if T.loaded(name) then
            return nil, nil, "Already loaded since the last screen reload. Click Save: it runs again after that."
        end
        local out = T.loadAddon(name)
        out.ran = type(ForeverGuideTestLoad) == "table" and ForeverGuideTestLoad[letter] == true
        return (out.ok and out.loaded and out.ran and out.events > 0) and true or false, out
    end
end

T.add({
    id = "p3.load.calm", phase = "3", title = "Loading a piece of the guide",
    text = "Stand anywhere safe, out of combat. Nothing else to do.",
    measure = loadTest("A", false, "You are in combat. It runs when the fight is over."),
})

T.add({
    id = "p3.load.combat", phase = "3", title = "Loading during a fight",
    text = "Attack any easy monster and keep fighting for a second or two.",
    measure = loadTest("B", true, "Waiting for a fight."),
})

T.add({
    id = "p3.taxi", phase = "3", title = "Flying",
    text = "Go to any flight master and take any flight to another place. Leave this window open until you land.",
    fit = function() return level() >= 6 end, who = "a character of level 6 or more that knows two flight paths",
    start = function(env)
        local count = {}
        env.mem.count = count
        T.listen(env, { "UNIT_FLAGS", "PLAYER_CONTROL_LOST", "PLAYER_CONTROL_GAINED", "TAXIMAP_OPENED", "TAXIMAP_CLOSED" },
            function(event, unit)
                if event ~= "UNIT_FLAGS" or unit == "player" then count[event] = (count[event] or 0) + 1 end
            end)
    end,
    measure = function(env)
        local mem = env.mem
        if safe(UnitOnTaxi, "player") == true then
            mem.flew = true
            return nil, nil, "In the air. Waiting for the landing."
        end
        if not mem.flew then return nil, nil, "Waiting for the flight to start." end
        return (mem.count.PLAYER_CONTROL_LOST or 0) > 0 and (mem.count.PLAYER_CONTROL_GAINED or 0) > 0, mem.count
    end,
})

-- The §6.1 check on a map whose UnitPosition nobody has read.
local function stand(id, map, place, fit, who)
    T.add({
        id = id, phase = "3", title = "Position in " .. place,
        text = "Go to " .. place .. " (outdoors, not in a dungeon) and stand still for a moment.",
        here = function() return T.onMap(map) end, go = "You are not in " .. place .. " yet. Skip it if you cannot go there.",
        fit = function() return T.onMap(map) or fit() end, who = who,
        measure = function(env)
            local p = T.position()
            env.mem.position = p
            if not p.off then return nil, nil, "No position yet. Walk a few steps. If it stays like this, click Does not work." end
            return p.off < 1, p
        end,
    })
end

stand("p3.position.2521", 2521, "Zephras Isle", skyborne, "a Skyborne")
stand("p3.position.2548", 2548, "the Riverglades", function()
    return horde() and level() >= 36
end, "a Horde character of level 36 or more (Riverglades)")
