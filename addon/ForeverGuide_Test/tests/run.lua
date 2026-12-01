-- Offline tests for the test recorder on a mocked WoW Forever client. Lua 5.1.
--
--   lua5.1 addon/ForeverGuide_Test/tests/run.lua [--dump <file>]
--
-- --dump writes the saved variables of a finished run the way the client does (for the reader's test).
-- Exits non-zero when a check fails.

local here = (arg and arg[0] or ""):match("^(.*)[/\\]") or "."
local ROOT = here .. "/.."
local GUIDE = ROOT .. "/../ForeverGuide"
local dumpTo = arg and arg[1] == "--dump" and arg[2] or nil

local failures = 0
local function check(cond, name)
    io.write(cond and "PASS " or "FAIL ", name, "\n")
    if not cond then failures = failures + 1 end
end

-- Mock client --------------------------------------------------------------------

local M -- the client of the running test

local function widget(kind)
    local w = { kind = kind, scripts = {}, events = {}, shown = true, text = "" }
    local m = {}
    function m.CreateTexture() return widget("Texture") end
    function m.CreateFontString() return widget("FontString") end
    function m.SetScript(self, name, fn) self.scripts[name] = fn end
    function m.RegisterEvent(self, e) self.events[e] = true end
    function m.UnregisterEvent(self, e) self.events[e] = nil end
    function m.GetScript(self, name) return self.scripts[name] end
    function m.UnregisterAllEvents(self) self.events = {} end
    function m.Show(self)
        local was = self.shown
        self.shown = true
        if not was and self.scripts.OnShow then self.scripts.OnShow(self) end
    end
    function m.Hide(self)
        local was = self.shown
        self.shown = false
        if was and self.scripts.OnHide then self.scripts.OnHide(self) end
    end
    function m.IsShown(self) return self.shown end
    function m.SetText(self, t) self.text = t end
    function m.GetText(self) return self.text end
    function m.GetPoint() return "CENTER", nil, "CENTER", 1, 2 end
    function m.GetZoom() return M.zoom end
    function m.SetZoom(_, z) M.zoom = z end
    function m.GetZoomLevels() return 6 end
    function m.GetWidth() return 198 end
    function m.GetHeight() return 198 end
    function m.GetEffectiveScale() return 0.71 end
    local noop = function() end
    return setmetatable(w, { __index = function(_, key)
        if key == "SetMinResize" then return nil end
        return m[key] or (type(key) == "string" and key:match("^%u") and noop) or nil
    end })
end

local function fire(event, ...)
    for _, f in ipairs({ unpack(M.frames) }) do
        if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
    end
end

-- Runs the timers until none is left (a timer may start the next one).
local function settle()
    for _ = 1, 500 do
        local t = table.remove(M.timers, 1)
        if not t then return end
        t()
    end
    error("timers never settle")
end

local function seconds(n)
    local f = ForeverGuideTestFrame
    for _ = 1, n * 2 do
        if f and f.shown and f.scripts.OnUpdate then f.scripts.OnUpdate(f, 0.5) end
    end
end

local RECT = { [1411] = true, [2548] = true, [2521] = true }

local function tocFiles(dir, name)
    local files = {}
    for line in io.lines(dir .. "/" .. name .. ".toc") do
        local file = line:gsub("\r$", ""):match("^(%w[^#]*%.lua)$")
        if file then files[#files + 1] = (file:gsub("\\", "/")) end
    end
    return files
end

-- A client with a character and no saved variables.
local function client(char)
    M = { frames = {}, timers = {}, zoom = 2, combat = false, taxi = false, map = char.map or 1411, reloads = 0, errorHandler = function() end }
    ForeverGuideTestDB, ForeverGuideTestFrame, ForeverGuideTestLoad, ForeverGuideNS = nil, nil, nil, nil
    SlashCmdList = {}
    DEFAULT_CHAT_FRAME = { AddMessage = function() end }
    function CreateFrame(_, name)
        local f = widget("Frame")
        M.frames[#M.frames + 1] = f
        if name then _G[name] = f end
        return f
    end
    UIParent, Minimap = widget("Frame"), widget("Frame")
    GameFontHighlight, GameFontNormal = {}, {}
    WOW_PROJECT_ID = 18
    function time() return 1796000000 end
    function GetBuildInfo() return "1.60.1", "71139", "Nov 28 2026", 16001 end
    function GetLocale() return "enUS" end
    function UnitName() return char.first, char.last end
    function GetUnitName() return char.first .. " " .. char.last end
    function UnitRace() return char.race, char.raceFile or char.race, char.raceID or 2 end
    function UnitClass() return "Warrior", "WARRIOR", 1 end
    function UnitLevel() return char.level end
    function UnitFactionGroup() return "Horde" end
    function GetZoneText() return "Durotar" end
    function GetBindLocation() return "Razor Hill" end
    function GetFramerate() return 60 end
    function InCombatLockdown() return M.combat end
    function UnitOnTaxi() return M.taxi end
    function GetPlayerFacing() return M.facing or 1 end
    function UnitPosition() return M.x or 900, M.y or 1200, 0, M.instance or 1 end
    function IsInInstance() return M.dungeon == true end
    function UnitIsDeadOrGhost() return false end
    function CreateVector2D(x, y) return { x = x, y = y, GetXY = function(s) return s.x, s.y end } end
    function debugprofilestop() return 0 end
    function geterrorhandler() return M.errorHandler end
    function seterrorhandler(fn) M.errorHandler = fn end
    function debugstack() return "stack" end
    function ReloadUI() M.reloads = M.reloads + 1 end
    function GetProfessions() return nil, 4 end
    function GetProfessionInfo() return "Skinning", 1, 30, 75, 0, 0, 393 end
    -- 2000 x 1000 yard maps with the player in the middle, at north 900 / west 1200.
    C_Map = {
        GetBestMapForUnit = function() return M.map end,
        GetPlayerMapPosition = function() return CreateVector2D(0.5, 0.5) end,
        GetMapInfo = function(id)
            if RECT[id] then return { name = "Map " .. id, parentMapID = 1 } end
            if id == 2777 then return { name = "Darkspear Islands", parentMapID = 1 } end
            if id == 9998 then return { name = "A cave", parentMapID = 2548 } end
        end,
        GetWorldPosFromMapPos = function(id, v)
            if RECT[id] then return 1, CreateVector2D(1400 - 1000 * v.y, 2200 - 2000 * v.x) end
        end,
        GetMapWorldSize = function(id)
            if RECT[id] then return 2000, 1000 end
            return 0, 0
        end,
    }
    C_Minimap = { GetViewRadius = function() return 233 - M.zoom * 33 end }
    C_QuestLog = { GetLogIndexForQuestID = function() end }
    C_CreatureInfo = { GetRaceInfo = function(id)
        if id == 2 then return { raceName = "Orc", clientFileString = "Orc" } end
        if id == 95 then return { raceName = "Skyborne", clientFileString = "Skyborne" } end
    end }
    C_EventUtils = { IsEventValid = function(e) return e ~= "TRAINER_CLOSED" end }
    C_Timer = { After = function(_, fn) M.timers[#M.timers + 1] = fn end }
    local loaded = { ForeverGuide = true, ForeverGuide_Test = true }
    C_AddOns = {
        GetAddOnMetadata = function() return "0.0.1" end,
        UpdateAddOnMemoryUsage = function() end,
        GetAddOnMemoryUsage = function(n) return n == "ForeverGuide" and 420 or 33 end,
        GetNumAddOns = function() return 4 end,
        GetAddOnInfo = function(i) return ({ "Details", "ForeverGuide", "ForeverGuide_Test", "ForeverGuide_TestLoadA" })[i] end,
        IsAddOnLoaded = function(n) return loaded[n] or false end,
        LoadAddOn = function(n)
            -- The other phases are tested without the window, as they were written.
            if n == "ForeverGuide_UI" and not M.window then return nil, "MISSING" end
            loaded[n] = true
            if n:find("^ForeverGuide_Test") then
                assert(loadfile(ROOT .. "/../" .. n .. "/Marker.lua"))(n, {})
            else
                for _, file in ipairs(tocFiles(ROOT .. "/../" .. n, n)) do assert(loadfile(ROOT .. "/../" .. n .. "/" .. file))(n, {}) end
            end
            fire("ADDON_LOADED", n)
            return true
        end,
    }
end

local withPhase4, withPhase5, withPhase6, withPhase7, withPhase8 = false, false, false, false, false

-- Loads the addons as the client does and logs in. `extra(T)` runs after the checks are registered.
local function login(extra, withoutGuide)
    if not withoutGuide then
        ForeverGuideDB, ForeverGuideCharDB = nil, nil
        local NS = {}
        for _, file in ipairs(tocFiles(GUIDE, "ForeverGuide")) do assert(loadfile(GUIDE .. "/" .. file))("ForeverGuide", NS) end
        fire("ADDON_LOADED", "ForeverGuide")
    end
    local T = {}
    for _, file in ipairs(tocFiles(ROOT, "ForeverGuide_Test")) do assert(loadfile(ROOT .. "/" .. file))("ForeverGuide_Test", T) end
    T.nextStep, T.otherSessions = nil, nil -- the script has its own tests (script.lua); here the checks come in file order
    -- The walk through the window is written for the phase 3 checks; phase 4 has its own part below.
    for i = #T.checks, 1, -1 do
        local c = T.checks[i]
        if not c.auto and ((c.phase == "4" and not withPhase4) or (c.phase == "5" and not withPhase5)
            or (c.phase == "6" and not withPhase6) or (c.phase == "7" and not withPhase7) or (c.phase == "8" and not withPhase8) or c.phase == "9" or c.phase == "11") then table.remove(T.checks, i) end
    end
    if extra then extra(T) end
    fire("ADDON_LOADED", "ForeverGuide_Test")
    fire("PLAYER_ENTERING_WORLD")
    settle()
    return T
end

local function click(name)
    local b = ForeverGuideTestFrame[name]
    if b.shown then b.scripts.OnClick(b) end
end

-- A value the way the client writes saved variables.
local function serialize(v, indent)
    if type(v) == "table" then
        local out = {}
        for i, item in ipairs(v) do out[#out + 1] = indent .. "\t" .. serialize(item, indent .. "\t") .. ", -- [" .. i .. "]" end
        for k, item in pairs(v) do
            if not (type(k) == "number" and k >= 1 and k <= #v and k % 1 == 0) then
                local key = type(k) == "number" and tostring(k) or string.format("%q", k)
                out[#out + 1] = indent .. "\t[" .. key .. "] = " .. serialize(item, indent .. "\t") .. ","
            end
        end
        return "{\n" .. table.concat(out, "\n") .. "\n" .. indent .. "}"
    end
    if type(v) == "string" then return (string.format("%q", v):gsub("\\\n", "\\n")) end
    assert(type(v) == "number" or type(v) == "boolean", "cannot be saved: " .. type(v))
    return tostring(v)
end

-- /reload or relog: everything goes through the text form.
local function reload(char)
    fire("PLAYER_LOGOUT")
    local db, account = "return " .. serialize(ForeverGuideTestDB, ""), "return " .. serialize(ForeverGuideTestAccount, "")
    client(char)
    ForeverGuideTestDB, ForeverGuideTestAccount = assert(loadstring(db))(), assert(loadstring(account))()
    return login()
end

local ORC = { first = "Grommet", last = "Skullpipe", race = "Orc", level = 12 }

-- Auto checks ---------------------------------------------------------------------

client(ORC)
local T = login()
local R = T.db.results
check(#T.db.errors == 0, "no errors at login" .. (T.db.errors[1] and ": " .. T.db.errors[1].msg or ""))
check(R["p3.client"].s == "pass" and R["p3.client"].data.build == "71139", "client build read")
check(R["p3.guide"].s == "pass" and R["p3.guide"].data.start == "durotar-1-12", "the guide knows the character")
check(R["p3.rect.2548"].s == "pass" and R["p3.rect.2521"].s == "pass", "rect found")
check(R["p3.rects.20-40"].s == "fail" and R["p3.rects.20-40"].data.bad:find("1416", 1, true) ~= nil, "missing rects named")
for _, id in ipairs({ 1416, 1417, 1424, 1434, 1435, 1437, 1440, 1441, 1442, 1443, 1445, 1450 }) do
    check(R["p3.rects.20-40"].data.rects["m" .. id] ~= nil, "20-40 map " .. id .. " listed")
end
check(R["p3.rect.darkspear"].s == "info" and R["p3.rect.darkspear"].data.bad == "2777", "Darkspear found by name, zero rect is an answer")
check(R["p3.position.here"].s == "pass" and R["p3.position.here"].data.off == 0, "map formula checked")
check(R["p3.races"].s == "pass" and R["p3.races"].data.races.r95 == "Skyborne/Skyborne", "race tokens")
check(R["p3.skyborne"] == nil, "the Skyborne check does not run on an Orc")
check(R["p3.api.questlog"].s == "fail" and R["p3.api.questlog"].data.missing:find("C_QuestLog.GetInfo", 1, true) ~= nil, "missing API named")
check(R["p3.api.professions"].s == "pass" and R["p3.api.professions"].data.values[1].line == 393, "professions read")
check(R["p3.api.ui"].data.values.SetMinResize == "nil", "API kinds recorded")
check(R["p3.events"].s == "fail" and R["p3.events"].data.missing == "TRAINER_CLOSED", "unknown event named")
check(R["p3.minimap"].s == "pass" and R["p3.minimap"].data.radius.zoom5 == 68 and M.zoom == 2, "minimap radius at every zoom, zoom restored")
check(R["p3.memory"].s == "info" and R["p3.memory"].data.kb == 420, "memory of the guide without the test addons")
check(#T.db.perf == 1 and T.db.perf[1].fps == 60, "performance line at login")
check(T.db.me.race == "Orc" and T.db.client.build == "71139", "who and which build")
for _, id in ipairs({ "p3.api.spells", "p3.api.addons", "p3.api.map", "p3.rects.1-20" }) do check(R[id] ~= nil, id .. " ran") end

-- The window -----------------------------------------------------------------------

local win = ForeverGuideTestFrame
check(win and win.shown and T.current.id == "p3b.window", "the window opens by itself on the first check")
check(win.progress.text:find("Check 1 of 4", 1, true) ~= nil, "progress count")
check(win.yes.shown and win.no.shown and win.skip.shown and not win.back.shown, "Yes / No / Skip shown")
check(win.save.label.text:find("screen reloads", 1, true) ~= nil, "the save button says what it does")
win.note:SetText("  text too small for Grommet Skullpipe ")
click("no")
check(R["p3b.window"].s == "fail" and R["p3b.window"].by == "player", "No is recorded as fail")
check(T.db.notes["p3b.window"] == "text too small for <me> <me>", "note kept without the name")
check(T.current.id == "p3.load.calm" and win.save.label.text:find("Save 2", 1, true) ~= nil, "a fail does not block; unsaved count")
check(win.note.text == "", "the note box is empty for the next check")
check(not win.yes.shown and win.no.label.text == "Does not work", "a measured check has no Yes")
click("back")
check(T.current.id == "p3b.window" and win.note.text ~= "", "Previous goes back, with the note")
click("yes")
check(R["p3b.window"].s == "pass" and R["p3b.window"].n == 2 and not R["p3b.window"].redo, "the new answer replaces the old one")

-- Loading, out of combat and in combat.
seconds(0.5)
check(R["p3.load.calm"].s == "pass" and R["p3.load.calm"].data.events == 1 and R["p3.load.calm"].data.ran, "load-on-demand, calm")
check(T.current.id == "p3.load.combat", "goes on by itself")
seconds(2)
check(R["p3.load.combat"] == nil and win.hint.text:find("Waiting for a fight", 1, true) ~= nil, "waits for a fight")
M.combat = true
win.note:SetText("typed in the fight")
seconds(0.5)
M.combat = false
check(R["p3.load.combat"].s == "pass" and R["p3.load.combat"].data.combat == true and R["p3.load.combat"].combat, "load-on-demand, in combat")
check(T.db.notes["p3.load.combat"] == "typed in the fight", "a note typed while a check answers itself is kept")

-- Flying.
check(T.current.id == "p3.taxi", "taxi check next")
seconds(1)
M.taxi = true
fire("PLAYER_CONTROL_LOST")
fire("UNIT_FLAGS", "player")
fire("UNIT_FLAGS", "target")
seconds(2)
check(R["p3.taxi"] == nil and win.hint.text:find("In the air", 1, true) ~= nil, "in the air")
M.taxi = false
fire("PLAYER_CONTROL_GAINED")
seconds(0.5)
check(R["p3.taxi"].s == "pass" and R["p3.taxi"].data.UNIT_FLAGS == 1, "flight seen, only the player's flags counted")
local listening = 0
for _, f in ipairs(M.frames) do if f.events.PLAYER_CONTROL_LOST then listening = listening + 1 end end
check(listening == 0, "a left check listens to nothing")

-- The end.
check(T.current == nil and win.title.text == "Finished", "finished")
check(win.body.text:find("a Skyborne", 1, true) ~= nil and win.body.text:find("level 36", 1, true) ~= nil, "says which characters are needed")
check(win.body.text:find("tests done", 1, true) ~= nil and not win.yes.shown, "says how to finish")
click("save")
check(M.reloads == 1 and #T.db.perf == 2, "Save reloads")
click("close")
check(not win.shown and T.db.closed, "closed")

local text = serialize(T.db, "") .. serialize(T.account, "")
check(not text:find("Grommet", 1, true) and not text:find("Skullpipe", 1, true), "no player name in the saved data")
io.write("INFO saved data ", #text, " characters\n")
check(#text < 40000, "saved data stays small")
if dumpTo then
    local f = assert(io.open(dumpTo, "wb"))
    f:write("\nForeverGuideTestDB = ", serialize(T.db, ""), "\n")
    f:close()
end

-- Resume -------------------------------------------------------------------------

T = reload(ORC)
check(not ForeverGuideTestFrame, "a closed window stays closed after a reload")
SlashCmdList.FOREVERGUIDETEST("")
check(ForeverGuideTestFrame.shown and T.current == nil, "/fgtest opens it, nothing left to do")
check(T.db.results["p3.taxi"].s == "pass" and T.db.session == 2, "answers survive the reload")
check(T.db.results["p3.client"].n == 2, "auto checks run again in the new session")

-- Stopped half way: the next login goes on at the same check.
ForeverGuideTestAccount = nil
client(ORC)
T = login()
click("yes")
check(T.current.id == "p3.load.calm", "half way")
T = reload(ORC)
check(ForeverGuideTestFrame.shown and T.current.id == "p3.load.calm", "goes on where it stopped")
seconds(0.5)
T.repeatAll()
T.db.results["p3.load.calm"].redo = true
T.advance()
seconds(0.5)
check(T.hint and T.hint:find("Click Save", 1, true) ~= nil and T.db.results["p3.load.calm"].s == "pass", "a load test repeats only after a reload")

-- Another character of the account: what passed is not asked again, what fits it is.
client({ first = "Aria", last = "Cloud", race = "Skyborne", raceFile = "ForeverBird", raceID = 95, level = 3, map = 2521 })
T = login()
check(T.db.results["p3.skyborne"].s == "pass" and T.db.results["p3.skyborne"].data.token == "ForeverBird", "an unknown race token runs the Skyborne check")
check(T.current.id == "p3b.window", "the first check is asked on every character")
click("yes")
check(T.current.id == "p3.load.combat", "what passed on another character is not asked again")
click("skip")
check(T.current.id == "p3.position.2521", "a check that fits only this character")
M.x = 950
seconds(0.5)
check(T.db.results["p3.position.2521"].s == "fail" and T.db.results["p3.position.2521"].data.off == 50, "a wrong position fails, with the distance")
check(ForeverGuideTestFrame.yes.shown and ForeverGuideTestFrame.yes.label.text == "Do those again", "offers to repeat")
M.x = 900
click("yes")
click("skip")
seconds(0.5)
check(T.db.results["p3.position.2521"].s == "pass", "repeated and passed")

-- Not there yet, then arriving (in a cave of that map).
ForeverGuideTestAccount = nil
client({ first = "Old", last = "Timer", race = "Tauren", level = 40, map = 9999 })
T = login()
click("yes")
for _ = 1, 3 do click("skip") end
check(T.current.id == "p3.position.2548" and not ForeverGuideTestFrame.no.shown, "a check in another place cannot be answered from here")
seconds(0.5)
check(ForeverGuideTestFrame.hint.text:find("not in the Riverglades", 1, true) ~= nil, "says where to go")
M.map = 9998
check(T.onMap(2548), "a map inside the zone counts")
M.map = 2548
seconds(0.5)
check(T.db.results["p3.position.2548"].s == "pass", "runs on arrival")
check(#T.repeatable() == 3 and T.account.done["p3.taxi"] == nil, "skipped checks are offered again")
click("yes")
check(T.current and T.current.id == "p3.load.calm", "skipped checks come back")

-- Hiding the interface (Alt+Z) leaves the check, showing it goes on.
ForeverGuideTestFrame:Hide()
check(T.current == nil, "a hidden window runs nothing")
ForeverGuideTestFrame:Show()
check(T.current and T.current.id == "p3.load.calm", "and goes on when shown")

-- Broken checks, errors ------------------------------------------------------------

ForeverGuideTestAccount = nil
client(ORC)
local stopped = 0
T = login(function(t)
    t.checks, t.byId = {}, {}
    t.add({ id = "x.auto", phase = "x", title = "x", auto = true, measure = function() error("auto boom for Grommet") end })
    t.add({ id = "x.start", phase = "x", title = "x", text = "x", ask = "x", start = function() error("start boom") end })
    t.add({ id = "x.fit", phase = "x", title = "x", text = "x", ask = "x", fit = function() error("fit boom") end,
        stop = function() stopped = stopped + 1 error("stop boom") end })
    t.add({ id = "x.measure", phase = "x", title = "x", text = "x", ask = "x?", measure = function() error("measure boom") end })
    t.add({ id = "x.status", phase = "x", title = "x", text = "x", measure = function() return "maybe" end })
    local n = 0
    t.add({ id = "x.both", phase = "x", title = "x", text = "x", ask = "x?", measure = function()
        n = n + 1
        if n < 2 then return nil, nil, "turn" end
        return true, { f = function() end, inf = math.huge, nan = 0 / 0, deep = { { { { { {} } } } } } }
    end })
    t.add({ id = "x.big", phase = "x", title = "x", text = "x", measure = function()
        local big = {}
        for i = 1, 60 do big[i] = string.rep("x", 250) end
        return true, big
    end })
    check(not t.add({ id = "x.big", phase = "x", title = "again", text = "x", ask = "x" }), "a duplicate id is refused")
    check(not t.add({ id = "x.none", phase = "x", title = "x", text = "x" }), "a check without measure and ask is refused")
end)
R = T.db.results
check(R["x.auto"].s == "error" and R["x.auto"].data.error:find("auto boom for <me>", 1, true) ~= nil, "a broken auto check is an error")
check(R["x.start"].s == "error" and T.current.id == "x.fit", "a broken start is recorded and passed over")
click("yes")
check(R["x.fit"].s == "pass" and stopped == 1, "a broken fit and stop do not lose the answer")
seconds(0.5)
check(R["x.measure"].s == "error", "a broken measure is recorded")
seconds(0.5)
check(R["x.status"].s == "error", "an unknown status is an error, not a pass")
check(T.current.id == "x.both", "and the next one runs")
seconds(0.5)
check(not ForeverGuideTestFrame.yes.shown and T.hint == "turn", "Yes waits for the measurement")
seconds(0.5)
check(ForeverGuideTestFrame.yes.shown and not R["x.both"], "then Yes / No")
click("yes")
check(R["x.both"].s == "pass" and R["x.both"].data.f == "function" and type(R["x.both"].data.inf) == "string", "data made storable")
seconds(0.5)
check(R["x.big"].s == "pass" and R["x.big"].data:find("over the size cap", 1, true) ~= nil, "too much data is dropped, the answer stays")
check(pcall(serialize, T.db, ""), "everything can be saved")

local errors = T.db.errors
local count = #errors
M.errorHandler("Interface/AddOns/ForeverGuide/Core.lua:1: boom Grommet")
M.errorHandler("Interface/AddOns/ForeverGuide/Core.lua:1: boom Grommet")
M.errorHandler("Interface/AddOns/Details/x.lua:1: not ours")
check(#errors == count + 1 and errors[#errors].n == 2 and errors[#errors].msg:find("boom <me>", 1, true) ~= nil, "Lua errors logged once, counted, ours only")
ForeverGuideNS.on("QUEST_REMOVED", function() error("handler boom") end)
fire("QUEST_REMOVED", 1)
check(errors[#errors].msg:find("handler boom", 1, true) ~= nil, "an error the guide swallows is logged")
fire("ADDON_ACTION_BLOCKED", "ForeverGuide", "Foo()")
fire("ADDON_ACTION_BLOCKED", "Details", "Foo()")
check(errors[#errors].where == "ADDON_ACTION_BLOCKED" and errors[#errors].n == 1, "blocked actions of ours logged")
for i = 1, 100 do T.logError("test", "error " .. i) end
check(#errors == T.CAP.errors and T.db.errorsDropped > 0, "error log capped")
for _ = 1, 60 do T.samplePerf("x") end
check(#T.db.perf == T.CAP.perf, "performance log capped")
check(#T.clean(string.rep("a", 1000)) <= T.CAP.string + 3, "strings capped")
local loop = {}
loop.me = loop
check(type(T.clean(loop)) == "table", "a table in itself is survived")
check(T.perf(function() return {} end, 10).n == 10, "T.perf measures")
issecretvalue = function(v) return v == "hush" end
check(T.clean({ a = "hush" }).a == "SECRET", "secret values are never stored")
issecretvalue = nil

-- Damaged saved data, a missing guide, a client without most APIs ------------------------

client(ORC)
ForeverGuideTestDB, ForeverGuideTestAccount = { results = { ["p3.taxi"] = 5 }, errors = { "x" }, notes = 3, session = "x" }, "gone"
T = login()
check(T.db.results["p3.taxi"] == nil and T.db.session == 1 and ForeverGuideTestFrame.shown, "damaged saved data is repaired")

ForeverGuideTestAccount = nil
client(ORC)
T = login(nil, true)
check(T.db.results["p3.guide"].s == "fail" and T.current.id == "p3b.window", "without the guide addon the recorder still works")

ForeverGuideTestAccount = nil
client(ORC)
C_Map, C_Minimap, C_QuestLog, C_CreatureInfo, C_EventUtils, C_AddOns = nil, nil, nil, nil, nil, nil
Minimap, GetProfessions, seterrorhandler = nil, nil, nil
T = login(nil, true)
check(T.db.results["p3.minimap"].s == "fail" and T.db.results["p3.api.map"].s == "fail", "missing APIs are fails, not crashes")
click("yes")
seconds(0.5)
check(T.db.results["p3.load.calm"].s == "fail" and T.db.results["p3.load.calm"].data.exists == false, "no LoadAddOn: recorded as a fail")

-- Phase 4: loading, memory, update cost ----------------------------------------------

do
    withPhase4 = true
    local clock, log = 0, {}
    local function fresh(perStep)
        ForeverGuideTestAccount = nil
        client(ORC)
        clock = 0
        debugprofilestop = function()
            clock = clock + perStep
            return clock
        end
        C_QuestLog = {
            GetLogIndexForQuestID = function(q) return log[q] end,
            GetNumQuestLogEntries = function() return 1, 1 end,
            GetQuestIDForLogIndex = function() return 99999 end,
        }
    end
    local function at(id)
        for _ = 1, 30 do
            if not T.current or T.current.id == id then break end
            click("skip")
        end
        return T.current ~= nil and T.current.id == id
    end
    local function res(id) return T.db.results[id] end

    fresh(0.5)
    T = login()
    fire("QUEST_LOG_UPDATE")
    settle()
    check(#T.db.errors == 0, "phase 4: no errors" .. (T.db.errors[1] and ": " .. T.db.errors[1].msg or ""))
    check(res("p4.api").s == "pass" and res("p4.api").data.found == 1, "phase 4: fast paths read")
    check(res("p4.memory.core").s == "info", "phase 4: memory at login")
    local me, NS = T.guide().Progress.route(), T.guide()
    check(me and me.id == "barrens-12-20" and NS.Loader.mode() == "demand", "phase 4: the guide is loaded")
    check(at("p4.load.login"), "phase 4: login stages next")
    seconds(0.5)
    check(res("p4.load.login").s == "pass" and #res("p4.load.login").data.stages == 4, "phase 4: four stages timed at login")
    check(at("p4.memory"), "phase 4: memory next")
    seconds(0.5)
    check(res("p4.memory").s == "pass" and res("p4.memory").data.built == "barrens-12-20", "phase 4: memory with the guide")
    check(at("p4.update"), "phase 4: update next")
    seconds(3)
    check(res("p4.update").s == "pass" and res("p4.update").data.n == 200, "phase 4: unchanged update timed")
    local count, cursor = NS.Progress.count, NS.char.cursor.step
    check(at("p4.frame") and NS.Perf.on, "phase 4: readings on while the frame check is shown")
    for _ = 1, 12 do NS.Progress.recompute() end
    seconds(0.5)
    check(T.hint:find("no fight", 1, true) ~= nil, "phase 4: waits for a fight")
    M.combat = true
    seconds(0.5)
    M.combat = false
    check(ForeverGuideTestFrame.yes.shown, "phase 4: then asks")
    click("yes")
    check(res("p4.frame").s == "pass" and res("p4.frame").data.worst > 0 and not NS.Perf.on, "phase 4: worst frame, readings off again")
    check(at("p4.load.calm"), "phase 4: loading next")
    seconds(0.5)
    local out = res("p4.load.calm")
    check(out.s == "pass" and out.data.registered and out.data.built and NS.packs[out.data.guide] == nil, "phase 4: a spare module loads and is let go")
    check(T.current.id == "p4.load.combat", "phase 4: then in a fight")
    M.combat = true
    seconds(0.5)
    M.combat = false
    click("yes")
    check(res("p4.load.combat").s == "pass" and res("p4.load.combat").data.combat, "phase 4: loaded in a fight")
    check(NS.Progress.count == count and NS.char.cursor.step == cursor, "phase 4: the checks change no progress")

    -- /reload in a fight.
    check(at("p4.login.combat"), "phase 4: reload in a fight next")
    seconds(0.5)
    check(res("p4.login.combat") == nil, "phase 4: waits for the reload")
    fresh(0.5)
    M.combat = true
    local n, real = 0, C_Timer.After
    C_Timer.After = function(s, fn)
        n = n + 1
        if n == 8 then
            M.combat = false
            real(0, function() fire("PLAYER_REGEN_ENABLED") end)
        end
        real(s, fn)
    end
    -- As on the client: not in combat at PLAYER_ENTERING_WORLD, PLAYER_REGEN_DISABLED right after it.
    local lockdown, told = InCombatLockdown, false
    InCombatLockdown = function() return told and lockdown() end
    real(0, function()
        told = true
        fire("PLAYER_REGEN_DISABLED")
    end)
    T = login()
    InCombatLockdown = lockdown
    check(T.startedInCombat, "phase 4: a fight told late is seen")
    fire("QUEST_LOG_UPDATE")
    settle()
    check(at("p4.login.combat"), "phase 4: asked again after the reload")
    seconds(0.5)
    check(ForeverGuideTestFrame.yes.shown, "phase 4: the guide came after the fight")
    click("yes")
    check(res("p4.login.combat").s == "pass", "phase 4: reload in a fight passes")

    -- A slow client fails, without a crash; one without the calls is an answer.
    fresh(5)
    T = login()
    fire("QUEST_LOG_UPDATE")
    settle()
    at("p4.load.login")
    seconds(0.5)
    check(res("p4.load.login").s == "fail" and res("p4.load.login").data.worst == 5, "phase 4: a stage over 4 ms fails")
    fresh(0.5)
    C_AddOns.LoadAddOn, C_QuestLog.GetQuestIDForLogIndex = nil, nil
    T = login()
    fire("QUEST_LOG_UPDATE")
    settle()
    check(res("p4.api").s == "fail" and res("p4.api").data["C_AddOns.LoadAddOn"] == "nil", "phase 4: missing calls are named")
    withPhase4 = false
    function debugprofilestop() return 0 end
end

-- Phase 5: detection on a character that has done quests. ----------------------------------------------

do
    withPhase5 = true
    local function res(id) return T.db.results[id] end
    local function only(id)
        for _ = 1, 30 do
            if not T.current or T.current.id == id then break end
            click("skip")
        end
        return T.current ~= nil and T.current.id == id
    end
    ForeverGuideTestAccount = nil
    client(ORC)
    local done = { [788] = true, [818] = true, [823] = true }
    C_QuestLog = { GetLogIndexForQuestID = function() end, IsQuestFlaggedCompleted = function(q) return done[q] == true end }
    function UnitExists(unit) return unit == "npc" and M.npc == true end
    T = login()
    fire("QUEST_LOG_UPDATE")
    settle()
    local NS = T.guide()
    check(#T.db.errors == 0, "phase 5: no errors" .. (T.db.errors[1] and ": " .. T.db.errors[1].msg or ""))
    check(res("p5.api").data.compiles == true, "phase 5: the client compiles text")
    local cursor = NS.char.cursor.step
    check(only("p5.detect"), "phase 5: detection first")
    seconds(0.5)
    check(ForeverGuideTestFrame.yes.shown, "phase 5: asks whether it is right")
    click("yes")
    local d = res("p5.detect").data
    check(d.start == "durotar-1-12" and d.how == "quests" and d.guide == "durotar-1-12" and d.found == 3, "phase 5: start, reason and guide recorded")
    check(only("p5.cost"), "phase 5: cost next")
    seconds(1)
    settle()
    seconds(1)
    settle()
    seconds(6)
    check(res("p5.cost").s == "pass" and res("p5.cost").data.gone, "phase 5: the code comes and goes")
    check(res("p5.place").s == "pass" and res("p5.place").data.zone == "durotar-1-12", "phase 5: the zone is known")
    settle()
    NS.State.pending, NS.State.seen = nil, nil
    check(only("p5.wait"), "phase 5: waiting next")
    seconds(1)
    check(res("p5.wait") == nil, "phase 5: waits for a conversation")
    M.npc = true
    seconds(0.5)
    settle()
    seconds(3)
    check(res("p5.wait") == nil and NS.State.seen ~= true, "phase 5: nothing is shown while talking")
    M.npc = false
    fire("GOSSIP_CLOSED")
    settle()
    seconds(0.5)
    check(res("p5.wait").s == "pass" and NS.State.pending == nil and NS.State.listener == nil, "phase 5: shown after it, and taken away again")
    settle()
    local waiting = false
    for _, f in ipairs(M.frames) do if f.events.GOSSIP_CLOSED then waiting = true end end
    check(not waiting, "phase 5: no event is left behind")
    check(NS.char.cursor.step == cursor and next(NS.char.declined) == nil, "phase 5: the checks change no progress")
    withPhase5 = false
    UnitExists = nil
end

-- Phase 6: the arrow. ---------------------------------------------------------------------------------

do
    withPhase6 = true
    local function res(id) return T.db.results[id] end
    local function only(id)
        for _ = 1, 40 do
            if not T.current or T.current.id == id then break end
            click("skip")
        end
        return T.current ~= nil and T.current.id == id
    end
    local function win(name) return ForeverGuideTestFrame[name].shown end
    -- Half seconds of the window and of the arrow.
    local function both(n)
        local A = T.guide().Arrow
        for _ = 1, n * 2 do
            for _ = 1, 10 do
                local f = A.frame
                if f and f.shown and f.scripts.OnUpdate then f.scripts.OnUpdate(f, 0.05) end
            end
            seconds(0.5)
        end
    end
    ForeverGuideTestAccount = nil
    client(ORC)
    T = login()
    local NS = T.guide()
    check(#T.db.errors == 0, "phase 6: no errors" .. (T.db.errors[1] and ": " .. T.db.errors[1].msg or ""))
    check(res("p6.api").s == "pass", "phase 6: calls read (" .. tostring(res("p6.api").data.missing) .. ")")
    check(res("p6.rects").s == "fail" and res("p6.rects").data.bad:find("1412", 1, true) ~= nil
        and res("p6.rects").data.m2548:find("inst 1 top 1400.00 left 2200.00 2000.00 x 1000.00", 1, true) ~= nil, "phase 6: every map of the guides")
    local p = res("p6.position")
    check(p.s == "pass" and p.data.yards == 0 and p.data.half == 10 and p.data.width == 2000, "phase 6: position and scale")
    local A = NS.Arrow
    NS.db.arrow = false
    A.point(1411, 10, 10, "Kaltunk")
    local cursor = NS.char.cursor and NS.char.cursor.step
    local function same()
        local _, _, _, name, t = A.text()
        return NS.db.arrow == false and A.off == nil and name == "Kaltunk" and t[2] == 10 and not (A.frame and A.frame.shown)
    end

    check(only("p6.arrow.east"), "phase 6: the arrow test first")
    both(1)
    check(not win("yes") and T.hint:find("face north", 1, true) ~= nil, "phase 6: waits for north")
    M.facing = 6.25
    both(1)
    check(win("yes"), "phase 6: then asks (§6.3)")
    click("yes")
    local d = res("p6.arrow.east").data
    check(res("p6.arrow.east").s == "pass" and d.yards == 50 and d.state == "arrow", "phase 6: 50 yards east")
    check(T.current.id == "p6.arrow.turn", "phase 6: then turned")
    both(0.5)
    check(not win("yes"), "phase 6: waits for the turn")
    M.facing = 1.5 * math.pi
    both(1)
    check(win("yes"), "phase 6: turned to the target")
    click("skip")

    check(only("p6.arrow.arrive"), "phase 6: arrival next")
    M.facing = 0
    both(1)
    check(T.hint:find("Walk where", 1, true) ~= nil, "phase 6: walk")
    for k = 1, 8 do
        M.x = 900 + k * 3.5
        both(0.5)
    end
    both(2)
    check(T.hint:find("walk back", 1, true) ~= nil, "phase 6: arrived, then back")
    M.x = 905
    both(3)
    click("yes")
    check(res("p6.arrow.arrive").s == "pass" and res("p6.arrow.arrive").data.hereAt <= 10, "phase 6: arrival seen")
    M.x = nil

    check(only("p6.cost"), "phase 6: cost next")
    both(0.5)
    check(res("p6.cost").s == "pass" and res("p6.cost").data.tick.n == 2000 and res("p6.cost").data.tick.kb < 0.001, "phase 6: a tick costs nothing")
    check(only("p6.far"), "phase 6: another continent next")
    both(0.5)
    click("yes")
    check(res("p6.far").s == "fail" and res("p6.far").data.state == "map", "phase 6: a map without a size is told")
    check(only("p6.taxi"), "phase 6: flight next")
    both(1)
    M.taxi = true
    fire("PLAYER_CONTROL_LOST")
    both(2)
    check(T.hint:find("In the air", 1, true) ~= nil and A.frame.scripts.OnUpdate == nil, "phase 6: nothing runs in the air")
    M.taxi = false
    fire("PLAYER_CONTROL_GAINED")
    both(0.5)
    click("yes")
    check(res("p6.taxi").s == "pass" and res("p6.taxi").data.quiet, "phase 6: gone in the air, back after it")
    check(only("p6.dungeon") and not win("no"), "phase 6: a dungeon is a place to go to")
    M.dungeon, M.instance = true, 48
    both(0.5)
    check(res("p6.dungeon").s == "pass" and res("p6.dungeon").data.state == "none" and res("p6.dungeon").data.instance == 48, "phase 6: no arrow in a dungeon")
    M.dungeon, M.instance = nil, nil
    check(same(), "phase 6: the arrow and the setting are as they were")
    check((NS.char.cursor and NS.char.cursor.step) == cursor and next(NS.char.ticks) == nil, "phase 6: the checks change no progress")

    for map, char in pairs({ [2521] = { first = "Aria", last = "Cloud", race = "Skyborne", raceID = 95, level = 3, map = 2521 },
        [2548] = { first = "Old", last = "Timer", race = "Tauren", level = 38, map = 2548 } }) do
        ForeverGuideTestAccount = nil
        client(char)
        M.facing = 0
        T = login()
        check(only("p6.arrow." .. map), "phase 6: the arrow on map " .. map)
        both(1)
        click("yes")
        check(res("p6.arrow." .. map).s == "pass" and res("p6.arrow." .. map).data.yards == 0, "phase 6: position and arrow on map " .. map)
    end
    -- Without the guide, without its navigation, without the calls.
    ForeverGuideTestAccount = nil
    client(ORC)
    T = login(nil, true)
    check(res("p6.api").s == "fail" and res("p6.rects").s == "fail", "phase 6: no guide, no crash")
    check(only("p6.arrow.east"), "phase 6: asked all the same")
    seconds(0.5)
    check(T.hint:find("not loaded", 1, true) ~= nil and #T.db.errors == 0, "phase 6: and says why")
    ForeverGuideTestAccount = nil
    client(ORC)
    UnitPosition, GetPlayerFacing, IsInInstance = nil, nil, nil
    C_Map.GetMapWorldSize = nil
    T = login()
    check(res("p6.api").s == "fail" and res("p6.api").data.missing:find("UnitPosition", 1, true) ~= nil and res("p6.position").s == "info"
        and #T.db.errors == 0, "phase 6: missing calls are named")
    check(only("p6.arrow.east"), "phase 6: no position")
    seconds(0.5)
    check(T.hint:find("No position here", 1, true) ~= nil and not win("yes"), "phase 6: no position, no Yes")
    withPhase6 = false
end

-- Phase 7: the planner. -----------------------------------------------------------------------------

do
    withPhase7 = true
    local function res(id) return T.db.results[id] end
    local function only(id)
        for _ = 1, 40 do
            if not T.current or T.current.id == id then break end
            click("skip")
        end
        return T.current ~= nil and T.current.id == id
    end
    local function win(name) return ForeverGuideTestFrame[name].shown end
    local function both(n)
        local A = T.guide().Arrow
        for _ = 1, n * 2 do
            for _ = 1, 10 do
                local f = A.frame
                if f and f.shown and f.scripts.OnUpdate then f.scripts.OnUpdate(f, 0.05) end
            end
            seconds(0.5)
        end
    end
    ForeverGuideTestAccount = nil
    local log = { [4641] = true }
    local function start()
        client({ first = "Grommet", last = "Skullpipe", race = "Orc", level = 1 })
        M.facing = 0
        C_QuestLog = { GetLogIndexForQuestID = function(q) return log[q] and 1 or nil end, IsQuestFlaggedCompleted = function() return false end,
            GetQuestIDForLogIndex = function(i) return i == 1 and 4641 or nil end, ReadyForTurnIn = function() return false end,
            GetQuestObjectives = function() return {} end }
        C_PlayerInfo = { GetContentDifficultyQuestForPlayer = function() return 1 end }
        C_GossipInfo = { GetAvailableQuests = function() return { { questID = 5, title = "Other" } } end }
        function UnitExists(unit) return unit == "npc" and M.npc == true end
        function UnitGUID(unit) return unit == "npc" and M.npc and "Creature-0-1-1-1-3143-000001" or nil end
        T = login()
        fire("QUEST_LOG_UPDATE")
        settle()
    end
    start()
    local NS = T.guide()
    check(#T.db.errors == 0, "phase 7: no errors" .. (T.db.errors[1] and ": " .. T.db.errors[1].msg or ""))
    check(res("p7.api").s == "fail" and res("p7.api").data.missing == "TRAINER_CLOSED", "phase 7: calls and events (" .. tostring(res("p7.api").data.missing) .. ")")
    check(res("p7.difficulty") ~= nil and res("p7.plan").s == "info", "phase 7: what can be read is read")
    check(NS.Planner == nil and NS.Arrow ~= nil, "phase 7: the planner is not loaded by the automatic ones")
    local cursor, ticks = NS.char.cursor.step, next(NS.char.ticks)
    NS.char.postponed[99] = 7

    check(only("p7.nearest"), "phase 7: the nearest task first")
    both(0.5)
    check(not win("yes") and T.hint:find("of 50 yards", 1, true) ~= nil and NS.Arrow.frame.shown, "phase 7: the arrow is there, walk")
    for k = 1, 10 do
        M.x = 900 + k * 6
        both(0.5)
        settle()
    end
    check(win("yes"), "phase 7: then asks")
    click("yes")
    check(res("p7.nearest").s == "pass" and res("p7.nearest").data.task:find("durotar-1-12:", 1, true) ~= nil, "phase 7: the planned task is recorded")
    M.x = nil
    check(only("p7.cost"), "phase 7: cost next")
    both(3)
    settle()
    check(res("p7.cost").s == "pass" and res("p7.cost").data.plan.n == 200, "phase 7: planning is cheap")
    check(only("p7.window"), "phase 7: looking next")
    both(0.5)
    check(T.hint:find("talk to somebody", 1, true) ~= nil, "phase 7: waits for a conversation")
    M.npc = true
    fire("GOSSIP_SHOW")
    both(1)
    check(T.hint:find("close it", 1, true) ~= nil, "phase 7: then close it")
    M.npc = false
    fire("GOSSIP_CLOSED")
    both(2)
    click("yes")
    check(res("p7.window").s == "pass" and res("p7.window").data.npc == "n3143" and res("p7.window").data.other == 1,
        "phase 7: nothing changed, and who it was")
    check(only("p7.calm"), "phase 7: calm next")
    both(0.5)
    check(T.hint:find("Waiting for a quest", 1, true) ~= nil, "phase 7: waits for a quest")
    local row = NS.Planner.current()
    M.npc = true
    for _, a in ipairs(row[7]) do
        if a[1] == "A" or a[1] == "T" then log[a[2]] = true end
    end
    C_QuestLog.IsQuestFlaggedCompleted = function(q)
        for _, a in ipairs(row[7]) do if a[1] == "T" and a[2] == q then return true end end
        return false
    end
    NS.Progress.recompute(true)
    both(0.5)
    check(T.hint:find("close the window", 1, true) ~= nil and select(2, NS.Planner.current()) == true, "phase 7: done, and the card waits")
    M.npc = false
    fire("GOSSIP_CLOSED")
    settle()
    both(0.5)
    click("yes")
    check(res("p7.calm").s == "pass", "phase 7: the window is closed, the card goes on")
    click("skip")
    check(NS.char.postponed[99] == 7 and next(NS.char.skipped) == nil and next(NS.char.ticks) == ticks, "phase 7: the checks change nothing")
    check(NS.Arrow.off == true and not NS.Arrow.frame.shown, "phase 7: the arrow is gone again")

    ForeverGuideTestAccount = nil
    client(ORC)
    T = login(nil, true)
    check(only("p7.nearest"), "phase 7: without the guide")
    seconds(0.5)
    check(T.hint:find("not loaded", 1, true) ~= nil and #T.db.errors == 0, "phase 7: says so, no crash")
    UnitExists, UnitGUID, C_PlayerInfo, C_GossipInfo = nil, nil, nil, nil
    withPhase7 = false
end

-- Phase 8: the window. -----------------------------------------------------------------------------------

do
    withPhase8 = true
    local function res(id) return T.db.results[id] end
    local function only(id)
        for _ = 1, 40 do
            if not T.current or T.current.id == id then break end
            click("skip")
        end
        return T.current ~= nil and T.current.id == id
    end
    local function win(name) return ForeverGuideTestFrame[name].shown end
    ForeverGuideTestAccount, ForeverGuideTracker = nil, nil
    client({ first = "Grommet", last = "Skullpipe", race = "Orc", level = 1 })
    M.window = true
    function UnitExists(unit) return unit == "npc" and M.npc == true end
    function UnitGUID(unit) return unit == "npc" and M.npc and "Creature-0-1-1-1-3143-000001" or nil end
    C_QuestLog = { GetLogIndexForQuestID = function() end, IsQuestFlaggedCompleted = function() return false end, ReadyForTurnIn = function() return false end,
        GetQuestObjectives = function() return {} end }
    T = login()
    fire("QUEST_LOG_UPDATE")
    settle()
    local NS = T.guide()
    local UI = NS.UI
    local function press(word, arg)
        UI.act(word, arg)
        settle()
        seconds(0.5)
    end
    check(UI and UI.shown and #T.db.errors == 0, "phase 8: the window is there, no errors" .. (T.db.errors[1] and ": " .. T.db.errors[1].msg or ""))
    check(res("p8.api").s == "info" and res("p8.saved") ~= nil, "phase 8: what can be read is read")
    check(only("p8.window"), "phase 8: the window first")
    seconds(2)
    check(win("yes"), "phase 8: then asks")
    click("yes")
    check(res("p8.window").s == "pass" and res("p8.window").data.rows > 2 and res("p8.window").data.step:find("Step 1", 1, true) ~= nil, "phase 8: what it says is recorded")
    check(only("p8.move"), "phase 8: moving")
    seconds(0.5)
    check(not win("yes"), "phase 8: waits for the drag")
    UI.frame.scripts.OnDragStop = nil
    UI.save(UI.frame, "at")
    seconds(0.5)
    click("yes")
    check(res("p8.move").s == "pass" and NS.char.tracker.at == nil, "phase 8: moved, and given back")
    check(only("p8.size"), "phase 8: resizing")
    seconds(0.5)
    NS.char.tracker.w = 260
    seconds(0.5)
    click("yes")
    check(res("p8.size").s == "pass" and NS.char.tracker.w == nil, "phase 8: resized, and given back")
    check(only("p8.scale"), "phase 8: size of the letters")
    seconds(0.5)
    press("scale")
    click("yes")
    check(res("p8.scale").s == "pass" and NS.db.scale == 1, "phase 8: scaled, and given back")
    check(only("p8.done"), "phase 8: Done and Back")
    local first = NS.Planner.current()
    seconds(0.5)
    press("done")
    check(T.hint:find("Back", 1, true) ~= nil, "phase 8: then Back")
    press("undo")
    click("yes")
    check(res("p8.done").s == "pass" and NS.Planner.current() == first and next(NS.char.ticks) == nil, "phase 8: nothing is left ticked")
    check(only("p8.list"), "phase 8: the list")
    seconds(0.5)
    press("page", "steps")
    press("scroll", 3)
    check(T.hint:find("close it", 1, true) ~= nil, "phase 8: scrolled, close it")
    press("close")
    click("yes")
    check(res("p8.list").s == "pass", "phase 8: the list works")
    check(only("p8.minimap"), "phase 8: the minimap button")
    seconds(0.5)
    UI.mini.scripts.OnClick(UI.mini, "LeftButton")
    seconds(0.5)
    check(T.hint:find("again", 1, true) ~= nil, "phase 8: hidden, click again")
    UI.mini.scripts.OnClick(UI.mini, "LeftButton")
    seconds(0.5)
    click("yes")
    check(res("p8.minimap").s == "pass" and UI.shown, "phase 8: the minimap button works")
    check(only("p8.talk"), "phase 8: at a quest giver")
    seconds(0.5)
    M.npc = true
    fire("GOSSIP_SHOW")
    settle()
    seconds(0.5)
    M.npc = false
    fire("GOSSIP_CLOSED")
    settle()
    seconds(0.5)
    click("yes")
    check(res("p8.talk").s == "pass" and res("p8.talk").data.npc == "n3143", "phase 8: whom, and what was said")
    check(only("p8.fight"), "phase 8: in a fight")
    seconds(0.5)
    M.combat = true
    press("page", "menu")
    M.combat = false
    seconds(0.5)
    click("yes")
    check(res("p8.fight").s == "pass" and res("p8.fight").data.open == "menu", "phase 8: it works in a fight")
    check(only("p8.cost"), "phase 8: cost")
    seconds(4)
    check(res("p8.cost").s == "pass" and res("p8.cost").data.more.n == 20, "phase 8: its cost")
    check(res("p8.link") == nil and #T.db.errors == 0, "phase 8: no link on this character, no errors" .. (T.db.errors[1] and ": " .. T.db.errors[1].msg or ""))
    ForeverGuideTestAccount = nil
    client({ first = "Grommet", last = "Skullpipe", race = "Orc", level = 58 })
    M.window = true
    C_QuestLog = { GetLogIndexForQuestID = function() end }
    T = login()
    fire("QUEST_LOG_UPDATE")
    settle()
    check(only("p8.link"), "phase 8: level 54 and up: the address")
    seconds(0.5)
    click("yes")
    check(res("p8.link").s == "pass" and res("p8.link").data.url:find("theforeverproject.app/guide/", 1, true) ~= nil, "phase 8: and which")
    ForeverGuideTestAccount = nil
    client(ORC)
    T = login(nil, true)
    check(only("p8.window"), "phase 8: without the guide")
    seconds(0.5)
    check(T.hint:find("not loaded", 1, true) ~= nil and #T.db.errors == 0, "phase 8: says so, no crash")
    UnitExists, UnitGUID = nil, nil
    withPhase8 = false
end

-- Login in a fight: everything waits.
client(ORC)
M.combat = true
local waits, after = 0, C_Timer.After
C_Timer.After = function(s, fn)
    waits = waits + 1
    if waits > 4 then M.combat = false end
    after(s, fn)
end
T = login()
check(waits > 4 and T.ready and T.db.results["p3.client"].combat == nil, "auto checks wait for the end of the fight")

-- The guide addon does not know the recorder exists, apart from the one comment.
for _, file in ipairs(tocFiles(GUIDE, "ForeverGuide")) do
    local f = assert(io.open(GUIDE .. "/" .. file, "rb"))
    if f:read("*a"):find("ForeverGuideTest", 1, true) then check(false, file .. " refers to the recorder") end
    f:close()
end

io.write(failures == 0 and "OK\n" or ("FAILED " .. failures .. "\n"))
os.exit(failures == 0 and 0 or 1)
