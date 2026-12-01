-- Markers on nameplates (plan §8.8): what the mock client cannot tell. Every answer is in the recorder's file.

local _, T = ...
local safe, call = T.safe, T.call

local function level()
    local l = safe(UnitLevel, "player")
    return T.num(l) and l or 0
end
local function horde() return safe(UnitFactionGroup, "player") ~= "Alliance" end
local function newOrc() return horde() and select(2, safe(UnitRace, "player")) == "Orc" and level() <= 5 end

local VARS = { "nameplateShowFriendlyNpcs", "nameplateShowFriendlyNPCs", "nameplateShowFriends", "nameplateShowFriendlyPlayers", "nameplateShowAll",
    "nameplateShowEnemies", "nameplateMaxDistance" }
local function settings()
    local out = {}
    for _, name in ipairs(VARS) do out[name] = tostring(call("C_CVar.GetCVar", name)) end
    return out
end
local function marks()
    local NS = T.guide()
    return NS and NS.Marks
end
-- How many plates there are, whose id can be read and which have a marker, people and monsters apart.
local function seen()
    local M = marks()
    local out = { people = 0, peopleRead = 0, peopleMarked = 0, foes = 0, foesRead = 0, foesMarked = 0 }
    local list = call("C_NamePlate.GetNamePlates")
    for _, plate in ipairs(type(list) == "table" and list or {}) do
        local unit = type(plate) == "table" and plate.namePlateUnitToken
        if type(unit) == "string" and not T.isSecret(unit) then
            local who = safe(UnitCanAttack, "player", unit) == true and "foes" or "people"
            local guid = safe(UnitGUID, unit)
            out[who] = out[who] + 1
            if type(guid) == "string" and not T.isSecret(guid) then out[who .. "Read"] = out[who .. "Read"] + 1 end
            if M and M.shown[unit] and M.shown[unit]:IsShown() then out[who .. "Marked"] = out[who .. "Marked"] + 1 end
        end
    end
    return out
end

T.add({ id = "p12.api", phase = "12", title = "Calls of the markers", auto = true, measure = function()
    local missing = {}
    for _, path in ipairs({ "C_NamePlate.GetNamePlateForUnit", "C_NamePlate.GetNamePlates", "C_CVar.GetCVar", "C_CVar.SetCVar", "UnitCanAttack", "UnitIsDead" }) do
        if type(T.lookup(path)) ~= "function" then missing[#missing + 1] = path end
    end
    return #missing == 0, { missing = missing, added = T.eventValid("NAME_PLATE_UNIT_ADDED"), removed = T.eventValid("NAME_PLATE_UNIT_REMOVED"), vars = settings() }
end })

T.add({ id = "p12.on", phase = "12", title = "Friendly nameplates on", text = "Turn them on.", ask = "Are there names over the people around you?",
    fit = newOrc, who = "a new Orc",
    measure = function()
        return true, { vars = settings(), plates = seen() }
    end })
T.add({ id = "p12.npc", phase = "12", title = "A marker over a person", text = "Walk up to the person of the step.", ask = "Is there a marker over them?",
    fit = newOrc, who = "a new Orc",
    measure = function()
        local M, s = marks(), seen()
        if s.people == 0 and s.foes == 0 then return nil, nil, "Waiting for somebody with a nameplate." end
        return true, { plates = s, hears = M and M.hears, made = M and M.made }
    end })
T.add({ id = "p12.mob", phase = "12", title = "A marker over monsters", text = "Fight one.", ask = "Are they marked, and was it gone afterwards?",
    fit = newOrc, who = "a new Orc",
    measure = function(env)
        local s = seen()
        if s.foesMarked > 0 then env.mem.marked = s end
        if not T.inCombat() and not env.mem.fought then return nil, nil, "Waiting for a fight." end
        env.mem.fought = true
        return true, { plates = env.mem.marked or s }
    end })
T.add({ id = "p12.off", phase = "12", title = "Friendly nameplates off", text = "Turn them off again.", ask = "Are the names gone?",
    fit = newOrc, who = "a new Orc",
    measure = function()
        local NS = T.guide()
        return true, { vars = settings(), was = tostring(NS and NS.db and NS.db.plateWas) }
    end })
