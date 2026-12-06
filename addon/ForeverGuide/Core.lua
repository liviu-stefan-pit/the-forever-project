-- ForeverGuide: The Forever Project leveling guide in game (Horde 1-60).
-- Plan: docs/FOREVER_GUIDE_ADDON_PLAN.md.
--
-- Core: the addon namespace, safe() / eventAllowed() helpers, saved variables
-- (initialised in ADDON_LOADED with a defaults merge, because SavedVariables can
-- fail to restore on a cold start), code kept as text, and the /fg slash command.
--
-- Lua 5.1, WoW Forever 1.60.1 (Interface 16001, Mainline C_* API). No libraries.
-- Every client API is feature-detected and called through safe().

local ADDON_NAME, NS = ...
ADDON_NAME = ADDON_NAME or "ForeverGuide"
NS = NS or {}

NS.name = ADDON_NAME
-- For ForeverGuide_Test (development only): its checks read the addon through this.
ForeverGuideNS = NS
-- Generated data files (Data/*.lua) register one builder function per pack here.
NS.packs = NS.packs or {}
-- ... and, where the guide has any, one for its tips, elites and profession hooks.
NS.notes = NS.notes or {}

local COLOR = "|cffe0b85a" -- bronze, docs/DESIGN.md

function NS.msg(text)
    local frame = DEFAULT_CHAT_FRAME
    if frame and frame.AddMessage then
        frame:AddMessage(COLOR .. "ForeverGuide:|r " .. tostring(text))
    else
        print("ForeverGuide: " .. tostring(text))
    end
end

-- pcall wrapper returning up to 8 results, or nothing on error.
function NS.safe(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e, f, g, h = pcall(fn, ...)
    if ok then return a, b, c, d, e, f, g, h end
    return nil
end

-- True when the value is a secret (restricted) value the addon must not read.
function NS.isSecret(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, v)
    return ok and secret and true or false
end

-- Register only events the client knows (Forever drops some Mainline events).
function NS.eventAllowed(name)
    if C_EventUtils == nil or type(C_EventUtils.IsEventValid) ~= "function" then
        return true
    end
    local ok, valid = pcall(C_EventUtils.IsEventValid, name)
    return ok and valid and true or false
end

function NS.addonVersion()
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local v = NS.safe(get, ADDON_NAME, "Version")
    return type(v) == "string" and v or "?"
end

-- Code that is rarely needed is kept as text (NS[key], packed: packText in web/scripts/build-addon-data.ts): using any function of the table compiles it, and after a
-- moment it goes again. A client that cannot compile text gets the addon part that has the code itself, and keeps it.
-- other: names that are in another such table, which is NS[elsewhere].
local function unpacked(text)
    local list, body = text:match("^(.-)`\n(.*)$")
    local words, n = {}, 33
    for word in list:gmatch("[^\n]+") do
        words[string.char(n)] = word
        n = n == 95 and 97 or n + 1
    end
    return (body:gsub("`(.)", words))
end
function NS.lazy(key, part, stay, other, elsewhere)
    local asked, here
    return setmetatable({}, { __index = function(t, k)
        if other and other[k] then return NS[elsewhere][k] end
        if not asked then
            asked = true
            if not (NS[key] and loadstring) then NS.Loader.part(part) end
        end
        local chunk = not here and NS[key] and loadstring and loadstring(unpacked(NS[key]), "=" .. part)
        if chunk then
            here = true
            NS.compiling = true
            NS.safe(chunk)
            NS.compiling = nil
            if C_Timer and C_Timer.After then
                C_Timer.After(stay, function()
                    here = nil
                    for name in pairs(t) do t[name] = nil end
                end)
            end
        end
        return rawget(t, k)
    end })
end

-- A module's table whose functions called so in names are in the rare code: name -> 1 (ForeverGuide_Cold) or the
-- name of another NS.lazy table in NS.
NS.Cold = NS.lazy("coldText", "Cold", 0)
function NS.cold(module, names)
    return setmetatable({}, { __index = function(_, k)
        local from = names[k]
        local code = from and NS[from == 1 and "Cold" or from][module]
        return code and code[k]
    end })
end

-- Saved variables -----------------------------------------------------------

NS.DB_VERSION = 2

local DB_DEFAULTS = {
    version = NS.DB_VERSION,
    minimap = { angle = 200, hide = false },
    arrow = true,
    scale = 1,
    lock = false,
    marks = true,
}

local CHAR_DEFAULTS = {
    version = NS.DB_VERSION,
    ticks = {},
    skipped = {},
    postponed = {},
    catchup = {},
    abandoned = {}, -- quest id -> true
    flights = {}, -- known taxi node name -> true
    dungeons = false,
    declined = {}, -- key of a declined suggestion -> true
    tracker = {},
}

-- Fills missing keys of dst from src (recursively); never overwrites a value.
local mergeDefaults
function mergeDefaults(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            mergeDefaults(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

-- Version 1 -> 2: there is one route (no routeStyle), dungeons are per character.
-- Ticks and cursor stay: they are keyed by step ids, which never change.
local function migrate(db, char)
    if type(db.version) ~= "number" or db.version < 2 then
        db.routeStyle = nil
        db.version = 2
    end
    if type(char.version) ~= "number" or char.version < 2 then
        -- A character that already played: it did not join at today's level.
        if type(char.cursor) == "table" and char.joinedLevel == nil then char.joinedLevel = 1 end
        char.version = 2
    end
    if type(char.place) ~= "table" then char.place = nil end
    -- The account's old switch, until every character has its own.
    if type(db.dungeons) == "boolean" and char.dungeons == nil then char.dungeons = db.dungeons end
end

-- A file edited by hand or half written: what has the wrong kind is dropped here, once, so that nothing has to look again.
local function clean(db, char)
    local function only(t, name, kind)
        if type(t[name]) ~= kind or t[name] ~= t[name] then t[name] = nil end
    end
    local function each(t, ok)
        if type(t) ~= "table" then return end
        for k, v in pairs(t) do
            if not ok(k, v) then t[k] = nil end
        end
    end
    local function quest(k) return type(k) == "number" end
    for _, name in ipairs({ "joinedLevel", "startLevel", "reaccept" }) do only(char, name, "number") end
    for _, name in ipairs({ "start", "detected" }) do only(char, name, "string") end
    for _, name in ipairs({ "dungeons", "sure" }) do only(char, name, "boolean") end
    for _, name in ipairs({ "cursor", "place", "ticks", "skipped", "postponed", "catchup", "abandoned", "flights", "declined", "tracker", "trained", "strange" }) do
        only(char, name, "table")
    end
    each(char.abandoned, quest)
    each(char.flights, function(k) return type(k) == "string" end)
    each(char.postponed, function(k, v) return quest(k) and type(v) == "number" and v == v end)
    each(char.ticks, function(k, v)
        each(v, function(_, o) return type(o) == "table" end)
        return type(k) == "string" and type(v) == "table"
    end)
    each(char.trained, function(_, v) return quest(v) and v == v end)
    if char.catchup then
        for _, name in ipairs({ "skip", "back" }) do only(char.catchup, name, "table") end
    end
    for _, name in ipairs({ "arrow", "lock", "fade", "ranks", "marks", "platesAsked", "enemyPlatesAsked" }) do only(db, name, "boolean") end
    for _, name in ipairs({ "scale", "opacity" }) do only(db, name, "number") end
    only(db, "plateWas", "string")
    only(db, "enemyPlateWas", "string")
    only(db, "loader", "string")
end

local function initDB()
    if type(ForeverGuideDB) ~= "table" then ForeverGuideDB = {} end
    if type(ForeverGuideCharDB) ~= "table" then ForeverGuideCharDB = {} end
    clean(ForeverGuideDB, ForeverGuideCharDB)
    migrate(ForeverGuideDB, ForeverGuideCharDB)
    NS.db = mergeDefaults(ForeverGuideDB, DB_DEFAULTS)
    NS.char = mergeDefaults(ForeverGuideCharDB, CHAR_DEFAULTS)
end

-- Slash commands ------------------------------------------------------------

-- The commands are text in ForeverGuide_Commands, loaded by the first /fg.
NS.Commands = NS.lazy("commandsText", "Commands", 2)
function NS.runCommand(input)
    if not NS.Commands.run then
        return NS.msg("version " .. NS.addonVersion() .. ". ForeverGuide_Commands is not installed or switched off in the AddOns list.")
    end
    NS.Commands.run(input)
end

SLASH_FOREVERGUIDE1 = "/fg"
SLASH_FOREVERGUIDE2 = "/foreverguide"
if type(SlashCmdList) == "table" then
    SlashCmdList.FOREVERGUIDE = function(input) NS.runCommand(input) end
end

-- Addon Compartment entry (## AddonCompartmentFunc in the .toc).
function ForeverGuide_OnAddonCompartmentClick(_, button)
    NS.runCommand(button == "RightButton" and "menu" or "")
end

-- Events --------------------------------------------------------------------

local frame = CreateFrame("Frame")
NS.eventFrame = frame
if NS.eventAllowed("ADDON_LOADED") then frame:RegisterEvent("ADDON_LOADED") end

-- Event bus: several handlers per event; events the client lacks are not registered.
local handlers = {}
local NONE = {}
function NS.on(event, fn)
    if not NS.eventAllowed(event) then return false end
    if not handlers[event] then
        handlers[event] = {}
        frame:RegisterEvent(event)
    end
    handlers[event][#handlers[event] + 1] = fn
    return true
end

-- Takes a handler back; an event nobody needs any more is not registered.
function NS.off(event, fn)
    local old, kept = handlers[event], {}
    if not old then return end
    for _, h in ipairs(old) do
        if h ~= fn then kept[#kept + 1] = h end
    end
    handlers[event] = kept[1] and kept or nil
    if not kept[1] then frame:UnregisterEvent(event) end
end

frame:SetScript("OnEvent", function(self, event, arg1, ...)
    for _, fn in ipairs(handlers[event] or NONE) do NS.safe(fn, arg1, ...) end
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        initDB()
        initDB, migrate, mergeDefaults, clean = nil, nil, nil, nil -- done for this session
        self:UnregisterEvent("ADDON_LOADED")
        if type(NS.onLoaded) == "function" then NS.safe(NS.onLoaded) end
    end
end)
