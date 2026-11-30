-- ForeverGuide: The Forever Project leveling guide in game (Horde 1-40).
-- Plan: docs/FOREVER_GUIDE_ADDON_PLAN.md.
--
-- Core: the addon namespace, safe() / eventAllowed() helpers, saved variables
-- (initialised in ADDON_LOADED with a defaults merge, because SavedVariables can
-- fail to restore on a cold start) and the /fg slash command. Other files add
-- their subcommands with NS.addCommand.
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

-- Saved variables -----------------------------------------------------------

NS.DB_VERSION = 2

local DB_DEFAULTS = {
    version = NS.DB_VERSION,
    minimap = { angle = 200, hide = false },
    arrow = true,
    scale = 1,
    lock = false,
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
    tracker = {},
}

-- Fills missing keys of dst from src (recursively); never overwrites a value.
local function mergeDefaults(dst, src)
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
NS.mergeDefaults = mergeDefaults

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
    -- The account's old switch, until every character has its own.
    if type(db.dungeons) == "boolean" and char.dungeons == nil then char.dungeons = db.dungeons end
end

local function initDB()
    if type(ForeverGuideDB) ~= "table" then ForeverGuideDB = {} end
    if type(ForeverGuideCharDB) ~= "table" then ForeverGuideCharDB = {} end
    migrate(ForeverGuideDB, ForeverGuideCharDB)
    NS.db = mergeDefaults(ForeverGuideDB, DB_DEFAULTS)
    NS.char = mergeDefaults(ForeverGuideCharDB, CHAR_DEFAULTS)
end

-- Slash commands ------------------------------------------------------------

local commands, order = {}, {}
local complete = false -- ForeverGuide_Commands was asked for

-- name: first word after /fg; fn(rest); help: one line for /fg help.
function NS.addCommand(name, fn, help)
    if not commands[name] then order[#order + 1] = name end
    commands[name] = { fn = fn, help = help }
end

local function loadCommands()
    if complete then return end
    complete = true
    NS.Loader.part("Commands")
end

local function showHelp()
    NS.msg("version " .. NS.addonVersion() .. ". Commands:")
    for _, name in ipairs(order) do
        local c = commands[name]
        if c.help then NS.msg("  /fg " .. name .. " - " .. c.help) end
    end
end
NS.addCommand("help", showHelp, "this list")

function NS.runCommand(input)
    loadCommands()
    local text = type(input) == "string" and input or ""
    local name, rest = text:match("^%s*(%S*)%s*(.-)%s*$")
    name = (name or ""):lower()
    local c = commands[name]
    if name == "" or not c then
        if name ~= "" then NS.msg("unknown command '" .. name .. "'.") end
        showHelp()
        return
    end
    c.fn(rest or "")
end

SLASH_FOREVERGUIDE1 = "/fg"
SLASH_FOREVERGUIDE2 = "/foreverguide"
if type(SlashCmdList) == "table" then
    SlashCmdList.FOREVERGUIDE = function(input) NS.runCommand(input) end
end

-- Addon Compartment entry (## AddonCompartmentFunc in the .toc).
function ForeverGuide_OnAddonCompartmentClick()
    NS.runCommand("")
end

-- Events --------------------------------------------------------------------

local frame = CreateFrame("Frame")
NS.eventFrame = frame
if NS.eventAllowed("ADDON_LOADED") then frame:RegisterEvent("ADDON_LOADED") end

-- Event bus: several handlers per event; events the client lacks are not registered.
local handlers = {}
function NS.on(event, fn)
    if not NS.eventAllowed(event) then return false end
    if not handlers[event] then
        handlers[event] = {}
        frame:RegisterEvent(event)
    end
    handlers[event][#handlers[event] + 1] = fn
    return true
end

frame:SetScript("OnEvent", function(self, event, arg1, ...)
    for _, fn in ipairs(handlers[event] or {}) do NS.safe(fn, arg1, ...) end
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        initDB()
        self:UnregisterEvent("ADDON_LOADED")
        if type(NS.onLoaded) == "function" then NS.safe(NS.onLoaded) end
    end
end)
