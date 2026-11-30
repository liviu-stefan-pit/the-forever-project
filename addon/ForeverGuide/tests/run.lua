-- Offline tests for ForeverGuide against a small mocked WoW Forever client.
-- Lua 5.1. Loads every file the .toc lists (in order, with the addon's
-- namespace table, as the client does), fires ADDON_LOADED and checks:
--   * saved-variable defaults merge (missing / partial tables survive)
--   * /fg dispatch and /fg probe (report lines, feature detection, no errors)
--   * every generated data pack: builder shape, task fields, quest meta
--   * progress, cursor and events (tests/progress.lua)
--
--   lua5.1 addon/ForeverGuide/tests/run.lua
-- Exits non-zero on the first failure.

local here = (arg and arg[0] or ""):match("^(.*)[/\\]") or "."
local ROOT = here .. "/.."

local failures = 0
local function check(cond, name)
    if cond then
        io.write("PASS ", name, "\n")
    else
        io.write("FAIL ", name, "\n")
        failures = failures + 1
    end
end

-- Mock client -----------------------------------------------------------------

local chat = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) chat[#chat + 1] = text end }

-- Widgets: any method (capitalised key) is a no-op unless defined, except the ones listed in
-- MISSING (absent on purpose so feature detection is exercised).
local MISSING = { SetMinResize = true }
local frames = {}
local function widget(kind)
    local w = { kind = kind, scripts = {}, events = {}, shown = true, rotation = 0 }
    local methods = {}
    function methods.CreateTexture() return widget("Texture") end
    function methods.CreateFontString() return widget("FontString") end
    function methods.SetScript(self, name, fn) self.scripts[name] = fn end
    function methods.GetScript(self, name) return self.scripts[name] end
    function methods.RegisterEvent(self, e) self.events[e] = true end
    function methods.UnregisterEvent(self, e) self.events[e] = nil end
    function methods.Show(self)
        self.shown = true
        if self.scripts.OnShow then self.scripts.OnShow(self) end
    end
    function methods.Hide(self)
        self.shown = false
        if self.scripts.OnHide then self.scripts.OnHide(self) end
    end
    function methods.IsShown(self) return self.shown end
    function methods.SetText(self, t) self.text = t end
    function methods.GetText(self) return self.text end
    function methods.SetRotation(self, r) self.rotation = r end
    function methods.GetWidth() return 140 end
    function methods.GetHeight() return 140 end
    function methods.GetScale() return 1 end
    function methods.GetEffectiveScale() return 0.71 end
    function methods.GetZoom() return 0 end
    function methods.GetVerticalScroll() return 0 end
    function methods.GetVerticalScrollRange() return 100 end
    local noop = function() end
    setmetatable(w, {
        __index = function(_, key)
            if methods[key] then return methods[key] end
            if MISSING[key] then return nil end
            -- Widget methods start with a capital letter; other keys are plain fields.
            if type(key) == "string" and key:match("^%u") then return noop end
            return nil
        end,
    })
    return w
end

function CreateFrame(kind, name)
    local f = widget(kind)
    frames[#frames + 1] = f
    if name then _G[name] = f end
    return f
end
UIParent = widget("Frame")
Minimap = widget("Frame")
UISpecialFrames = {}
SlashCmdList = {}
WOW_PROJECT_ID = 18

local function fire(event, ...)
    for _, f in ipairs(frames) do
        if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
    end
end

function GetBuildInfo() return "1.60.1", "71037", "Nov 21 2026", 16001 end
function UnitRace() return "Undead", "Scourge", 5 end
function UnitClass() return "Mage", "MAGE", 8 end
function UnitLevel() return 6 end
function GetZoneText() return "Tirisfal Glades" end
function GetSubZoneText() return "Brill" end
function GetInstanceInfo() return "Eastern Kingdoms", "none", 0, "", 5, 0, false, 0 end
function IsInInstance() return false, "none" end
function UnitOnTaxi() return false end
function GetBindLocation() return "Brill" end
function time() return 1795219200 end
function date(fmt) return os.date(fmt, 1795219200) end

-- Tirisfal Glades rect (centre + size) and the player at 61.72, 52.05 (Brill inn).
local RECTS = {
    [1420] = { inst = 0, cx = 1500, cy = 1000, w = 4500, h = 3000 },
}
local PLAYER = { map = 1420, mx = 0.6172, my = 0.5205, facing = 0.05 }
local function rectWorld(id, nx, ny)
    local r = RECTS[id]
    if not r then return nil end
    local top, left = r.cx + r.h / 2, r.cy + r.w / 2
    return r.inst, top - r.h * ny, left - r.w * nx
end
local px, py
do
    local _, x, y = rectWorld(PLAYER.map, PLAYER.mx, PLAYER.my)
    px, py = x, y
end
function UnitPosition() return px, py, 50, 0 end
function GetPlayerFacing() return PLAYER.facing end
function CreateVector2D(x, y)
    return { x = x, y = y, GetXY = function(self) return self.x, self.y end }
end

C_Map = {}
function C_Map.GetBestMapForUnit() return PLAYER.map end
function C_Map.GetPlayerMapPosition() return CreateVector2D(PLAYER.mx, PLAYER.my) end
function C_Map.GetMapInfo(id)
    if id == 1420 then return { name = "Tirisfal Glades", mapType = 3 } end
    if id == 2777 then return { name = "Darkspear Islands", mapType = 3 } end
    if id == 2521 then return { name = "Zephras Isle", mapType = 3 } end
    return nil
end
function C_Map.GetWorldPosFromMapPos(id, v)
    if id == 2521 then return 2600, CreateVector2D(0, 0) end -- separate instance, zero rect
    local inst, x, y = rectWorld(id, v.x, v.y)
    if not inst then return nil end
    return inst, CreateVector2D(x, y)
end
function C_Map.GetMapWorldSize(id)
    local r = RECTS[id]
    if not r then return 0, 0 end
    return r.w, r.h
end

C_QuestLog = {
    GetLogIndexForQuestID = function() return nil end,
    IsQuestFlaggedCompleted = function() return false end,
    GetQuestObjectives = function() return {} end,
    ReadyForTurnIn = function() return false end,
}
C_EventUtils = {
    IsEventValid = function(name) return name ~= "TRAINER_CLOSED" end,
}
C_Timer = { After = function() end }
C_AddOns = {
    GetAddOnMetadata = function(_, key) if key == "Version" then return "0.0.1" end end,
    UpdateAddOnMemoryUsage = function() end,
    GetAddOnMemoryUsage = function() return 123.4 end,
}
C_CreatureInfo = {
    GetRaceInfo = function(id)
        if id == 2 then return { raceName = "Orc", clientFileString = "Orc", raceID = 2 } end
        if id == 95 then return { raceName = "Skyborne", clientFileString = "Skyborne", raceID = 95 } end
    end,
}
MenuUtil = { CreateContextMenu = function() end }
GameFontHighlightSmall, GameFontNormal, ChatFontNormal = {}, {}, {}

-- Load the addon the way the client does ------------------------------------------

local function tocFiles()
    local files = {}
    for line in io.lines(ROOT .. "/ForeverGuide.toc") do
        line = line:gsub("\r$", ""):match("^%s*(.-)%s*$")
        if line ~= "" and not line:match("^#") then files[#files + 1] = (line:gsub("\\", "/")) end
    end
    return files
end

local NS = {}
for _, file in ipairs(tocFiles()) do
    local chunk = assert(loadfile(ROOT .. "/" .. file))
    chunk("ForeverGuide", NS)
end

-- Saved variables: a partial table from an earlier session keeps its values.
ForeverGuideDB = { minimap = { angle = 45 }, scale = 1.2, routeStyle = "speedrun", version = 1 }
ForeverGuideCharDB = nil
fire("ADDON_LOADED", "SomeOtherAddon")
check(NS.db == nil, "ADDON_LOADED of another addon is ignored")
fire("ADDON_LOADED", "ForeverGuide")
check(NS.db == ForeverGuideDB, "account DB is the saved table")
check(ForeverGuideDB.minimap.angle == 45 and ForeverGuideDB.minimap.hide == false, "minimap defaults merge, saved angle kept")
check(ForeverGuideDB.scale == 1.2 and ForeverGuideDB.routeStyle == nil and ForeverGuideDB.version == 2, "saved scale kept, route style dropped, version 2")
check(type(ForeverGuideCharDB) == "table" and type(ForeverGuideCharDB.ticks) == "table", "character DB created")
check(ForeverGuideCharDB.version == NS.DB_VERSION, "character DB version")

-- Slash commands.
check(type(SlashCmdList.FOREVERGUIDE) == "function" and SLASH_FOREVERGUIDE1 == "/fg", "/fg registered")
local before = #chat
SlashCmdList.FOREVERGUIDE("")
check(#chat > before and chat[before + 1]:find("0.0.1", 1, true) ~= nil, "/fg prints help with the version")
before = #chat
SlashCmdList.FOREVERGUIDE("nonsense")
check(chat[before + 1]:find("unknown command", 1, true) ~= nil, "/fg unknown command")

-- Probe.
SlashCmdList.FOREVERGUIDE("probe")
local win = ForeverGuideProbeFrame
check(win ~= nil and win.shown, "probe window shown")
local report = win.edit.text or ""
local function has(s) return report:find(s, 1, true) ~= nil end
check(has("client: 1.60.1 build 71037 toc 16001 project 18"), "probe: client line")
check(has("race token Scourge id 5, class token MAGE id 8"), "probe: race and class tokens")
check(has("best map: 1420 xy 0.6172, 0.5205"), "probe: best map")
check(has("UnitPosition: x="), "probe: UnitPosition")
check(has("instanceID=0"), "probe: instance id (8th return of GetInstanceInfo)")
check(has("off from UnitPosition by 0.00 yd"), "probe: map->world formula matches UnitPosition")
check(has("at open (face north): 0.0500 rad = 2.9 deg"), "probe: facing")
check(has("1420 Tirisfal Glades: inst 0 | 4500.00 x 3000.00"), "probe: Tirisfal rect")
check(has("2521 Zephras Isle: inst 2600 | 0.00 x 0.00"), "probe: Zephras zero rect")
check(has("1411 nil: inst nil"), "probe: unknown map does not error")
for _, id in ipairs({ 1416, 1417, 1424, 1434, 1435, 1437, 1440, 1441, 1442, 1443, 1445, 1450, 2548 }) do
    check(has("\n" .. id .. " "), "probe: 20-40 map " .. id .. " listed")
end
check(has("2777 Darkspear Islands"), "probe: a map found by its name")
check(has("95=Skyborne/Skyborne"), "probe: race tokens of every race")
check(has("guide character: race Undead class Mage start tirisfal-1-12"), "probe: race, class and start the guide uses")
check(has("load test (/fg probe load) in combat: not run"), "probe: load test not run yet")
check(has("UNIT_FLAGS=yes"), "probe: taxi event")
check(has("MenuUtil: yes (CreateContextMenu yes)"), "probe: MenuUtil")
check(has("SetResizeBounds: yes, SetMinResize: no"), "probe: resize API detection")
check(has("Texture:SetRotation: yes"), "probe: SetRotation")
check(has("TRAINER_CLOSED=no"), "probe: invalid event reported")
check(has("Minimap: 140.0 x 140.0"), "probe: minimap size")
check(has("memory: 123.4 KB"), "probe: memory")
check(NS.db.probe and NS.db.probe.text == report, "probe text saved to ForeverGuideDB")

-- Facing samples: turning right to face east on a CCW client gives ~3π/2.
check(report:find("not sampled (button 2)", 1, true) ~= nil, "probe: east sample pending until clicked")
PLAYER.facing = 0.05
NS.probeSample("open")
PLAYER.facing = 4.75
NS.probeSample("east")
check(NS.probeReport():find("CCW from north (as planned)", 1, true) ~= nil, "probe: CCW facing verdict")
PLAYER.facing = 1.6
NS.probeSample("east")
check(NS.probeReport():find("CW from north (flip the sign", 1, true) ~= nil, "probe: CW facing verdict")
px = px + 20
NS.probeSample("walked")
check(NS.probeReport():find("after walking north: dX=20.00 dY=0.00", 1, true) ~= nil, "probe: walk sample")
px = px - 20

-- Live arrow: OnUpdate turns the green arrow by -facing, only while shown.
PLAYER.facing = 1.0
win.scripts.OnUpdate(win, 0.1)
check(math.abs(win.live.rotation + 1.0) < 1e-9, "live arrow rotation = -facing")
win:Hide()
check(win.scripts.OnUpdate == nil, "no OnUpdate while the probe window is hidden")
win:Show()
check(win.scripts.OnUpdate ~= nil, "OnUpdate back when shown")
win:Hide()

-- Secret / missing facing does not error.
GetPlayerFacing = nil
check(NS.probeReport():find("GetPlayerFacing: MISSING", 1, true) ~= nil, "probe: missing GetPlayerFacing")

-- Load test: a load-on-demand addon that works, then a client without LoadAddOn.
do
    local loadedNow = false
    C_AddOns.IsAddOnLoaded = function() return loadedNow end
    C_AddOns.LoadAddOn = function(name)
        loadedNow, ForeverGuideLoadTest = true, true
        fire("ADDON_LOADED", name)
        return true
    end
    SlashCmdList.FOREVERGUIDE("probe load")
    check(NS.probeReport():find("out of combat: call ok yes, returned yes nil, file ran yes, ADDON_LOADED 1", 1, true) ~= nil,
        "probe load: loads, runs the file and fires ADDON_LOADED")
    SlashCmdList.FOREVERGUIDE("probe load")
    check(chat[#chat]:find("/reload first", 1, true) ~= nil, "probe load: once per session")
    loadedNow, ForeverGuideLoadTest = false, nil
    C_AddOns.LoadAddOn = nil
    InCombatLockdown = function() return true end
    SlashCmdList.FOREVERGUIDE("probe load")
    local text = NS.probeReport()
    check(text:find("in combat: LoadAddOn MISSING, file ran no", 1, true) ~= nil
        and text:find("out of combat: call ok yes", 1, true) ~= nil, "probe load: missing API reported, the other answer kept")
    InCombatLockdown = nil
end

-- Data packs (generated by web/scripts/build-addon-data.ts) ----------------------

local KINDS = { [1] = "stop", [2] = "field", [3] = "travel" }
local packIds = {}
for id in pairs(NS.packs) do packIds[#packIds + 1] = id end
table.sort(packIds)
if #packIds > 0 then
    check(type(NS.data) == "table" and type(NS.data.quests) == "table", "data index loaded")
    for _, id in ipairs(packIds) do
        local ok, pack = pcall(NS.packs[id])
        check(ok and type(pack) == "table", id .. ": builder runs")
        if ok and type(pack) == "table" then
            check(type(pack.tasks) == "table" and #pack.tasks > 0, id .. ": has tasks")
            local good, seen, firstBad = true, {}, nil
            for i, t in ipairs(pack.tasks) do
                local stepId, idx, kind = t[1], t[2], t[3]
                local key = tostring(stepId) .. "#" .. tostring(idx)
                local valid = type(stepId) == "string"
                    and type(idx) == "number" and KINDS[kind] ~= nil and not seen[key]
                    and (t[4] == nil or type(t[4]) == "number")
                    and type(t[7]) == "table" and (type(t[8]) == "string" or type(t[8]) == "table")
                if type(t[9]) == "table" then
                    for _, d in ipairs(t[9]) do
                        if type(d) ~= "number" or d >= idx then valid = false end
                    end
                end
                seen[key] = true
                if not valid and good then
                    good = false
                    firstBad = i
                end
            end
            check(good, id .. ": every task well formed" .. (firstBad and (" (first bad #" .. firstBad .. ")") or ""))
        end
    end
    check(#packIds == #NS.data.order and #packIds == 13, "13 guides")
    for start, chain in pairs(NS.data.chains) do
        local whole = NS.data.packs[chain[#chain]][4] == NS.data.handoff
        for i, id in ipairs(chain) do
            if not NS.packs[id] or (chain[i + 1] and NS.Route.next(id) ~= chain[i + 1]) then whole = false end
        end
        check(whole and NS.Route.next(chain[#chain]) == nil, start .. ": chain is whole and ends at the hand-off")
    end
    local noted, orphan = 0, nil
    for id, build in pairs(NS.notes) do
        local steps = {}
        for _, t in ipairs(NS.packs[id]().tasks) do steps[t[1]] = true end
        for stepId in pairs(build()) do
            noted = noted + 1
            if not steps[stepId] then orphan = stepId end
        end
    end
    check(noted > 100 and not orphan, "tips, elites and profession hooks belong to steps")
    for id, builder in pairs(NS.packs) do
        for _, h in pairs(builder().steps) do
            if h.dungeon and not NS.data.dungeons[h.dungeon] then orphan = id .. " " .. h.dungeon end
        end
    end
    check(not orphan, "every dungeon has a name" .. (orphan and (" " .. orphan) or ""))
    -- §9: memory. The whole addon is measured by tests/measure.lua; this guards two built packs.
    collectgarbage("collect")
    local before = collectgarbage("count")
    local built = { NS.packs["tirisfal-1-12"](), NS.packs["silverpine-11-15"]() }
    collectgarbage("collect")
    local packsKB = collectgarbage("count") - before
    local dataKB = 0
    for _, file in ipairs(tocFiles()) do
        if file:match("^Data/") then
            local f = assert(io.open(ROOT .. "/" .. file, "rb"))
            dataKB = dataKB + #f:read("*a") / 1024
            f:close()
        end
    end
    io.write(string.format("INFO data files %.0f KB of Lua; two packs built %.0f KB\n", dataKB, packsKB))
    check(#built == 2 and packsKB < 400, "two built packs stay under 400 KB")
    check(dataKB < 800, "generated Lua of the 13 guides stays under 800 KB on disk")
    local q = NS.data.quests[8]
    check(type(q) == "table" and type(q[1]) == "number", "quest meta for A Rogue's Deal (8)")
end

dofile(here .. "/progress.lua")(ROOT, tocFiles, check, widget)

io.write(failures == 0 and "OK\n" or ("FAILED " .. failures .. "\n"))
os.exit(failures == 0 and 0 or 1)
