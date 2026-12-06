-- Offline tests for ForeverGuide against a small mocked WoW Forever client.
-- Lua 5.1. Loads every file the .toc lists (in order, with the addon's
-- namespace table, as the client does), fires ADDON_LOADED and checks:
--   * saved-variable defaults merge (missing / partial tables survive)
--   * /fg dispatch
--   * every generated data pack: builder shape, task fields, quest meta
--   * progress, cursor and events (tests/progress.lua)
--   * map maths, arrow and arrival (tests/nav.lua)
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
SlashCmdList = {}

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

local Modules = dofile(here .. "/modules.lua")(ROOT, NS.data)
C_AddOns.LoadAddOn = Modules.load
Modules.loadAll()
NS.data.quests = Modules.quests(NS.packs)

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
check(#chat == before + 1 and chat[#chat]:find("window is missing", 1, true) ~= nil, "/fg without its window says so")
before = #chat
SlashCmdList.FOREVERGUIDE("help")
check(#chat > before and chat[before + 1]:find("0.0.1", 1, true) ~= nil, "/fg prints help with the version")
before = #chat
SlashCmdList.FOREVERGUIDE("nonsense")
check(chat[before + 1]:find("unknown command", 1, true) ~= nil, "/fg unknown command")

check(ForeverGuideNS == NS, "the test recorder can reach the addon")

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
    check(#packIds == #NS.data.order and #packIds == 22, "22 guides")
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
    for _, name in ipairs(Modules.names) do
        for _, path in ipairs(Modules.files(name)) do
            local f = assert(io.open(path, "rb"))
            dataKB = dataKB + #f:read("*a") / 1024
            f:close()
        end
    end
    io.write(string.format("INFO data files %.0f KB of Lua; two packs built %.0f KB\n", dataKB, packsKB))
    check(#built == 2 and packsKB < 400, "two built packs stay under 400 KB")
    -- 1110: the areas of the field tasks (plan §7.2) added 7 KB to a total that stood at 1098.
    -- 1150: the class gear steps (research/gear/horde-gear-plan.md, 127 steps) added 36 KB, to 1143.
    check(dataKB < 1150, "generated Lua of the 22 guides stays under 1150 KB on disk")
    local q = NS.data.quests[8]
    check(type(q) == "table" and type(q[1]) == "number", "quest meta for A Rogue's Deal (8)")
end

-- The same tests twice: modules on demand and a client that lists its quest log, then every
-- builder there at login and a client that cannot list it.
for _, mode in ipairs({ "demand", "all" }) do
    io.write("INFO loading: ", mode, "\n")
    dofile(here .. "/progress.lua")(ROOT, tocFiles, check, widget, mode)
end

dofile(here .. "/nav.lua")(ROOT, tocFiles, check)
dofile(here .. "/planner.lua")(ROOT, tocFiles, check)
dofile(here .. "/ui.lua")(ROOT, tocFiles, check)

io.write(failures == 0 and "OK\n" or ("FAILED " .. failures .. "\n"))
os.exit(failures == 0 and 0 or 1)
