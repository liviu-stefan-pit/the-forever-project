-- ForeverGuide state (plan §7.6): the one place that reads the client (Progress reads the quests of
-- its guide itself: that is its hot path), and the watch that notices when a decision may be due.
--
-- The decisions are in ForeverGuide_Suggest. Its code is kept as text, compiled when one is due and
-- let go a moment later: what must live longer (S.pending, S.seen, S.listener, S.off) is here.

local _, NS = ...
local safe, isSecret = NS.safe, NS.isSecret

local S = {}
NS.State = S

local STAY = 2 -- seconds the decision code stays

-- A client value, nil when there is none or the addon must not see it.
local function read(fn, ...)
    local v = safe(fn, ...)
    if isSecret(v) then return nil end
    return v
end
S.read = read

-- nil while the client does not know it yet.
function S.level()
    local l = read(UnitLevel, "player")
    return type(l) == "number" and l > 0 and l or nil
end
function S.combat() return read(InCombatLockdown) == true end
function S.taxi() return read(UnitOnTaxi, "player") == true end

-- North, west, instance in world yards; nil when the client does not tell. No garbage: the arrow asks 20 times a second.
function S.position()
    local n, w, _, i = safe(UnitPosition, "player")
    if not isSecret(n) and not isSecret(w) and not isSecret(i) and type(n) == "number" and type(w) == "number" then return n, w, i end
end
function S.facing() return read(GetPlayerFacing) end

function S.after(seconds, fn)
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(seconds, fn)
    else
        fn()
    end
end
local after = S.after

-- The decision code: using any function of NS.Suggest brings it. A client that cannot compile text
-- runs the file itself, and then it stays (ForeverGuide_Suggest/Suggest.lua).
local asked, token
NS.Suggest = setmetatable({}, { __index = function(t, key)
    if not asked then
        asked = true
        if not NS.suggestText then NS.Loader.part("Suggest") end
    end
    if NS.suggestText and loadstring and not rawget(t, "check") then
        local chunk = loadstring(NS.suggestText, "=ForeverGuide_Suggest")
        if chunk then
            NS.compiling = true
            NS.safe(chunk)
            NS.compiling = nil
            local mine = {}
            token = mine
            local function drop()
                if token ~= mine then return end
                for k in pairs(t) do t[k] = nil end
            end
            if C_Timer and C_Timer.After then after(STAY, drop) end
        end
    end
    return rawget(t, key)
end })

-- Calls a function of the decision code; nothing when it is not installed.
function S.ask(name, ...)
    local fn = NS.Suggest[name]
    if fn then return NS.safe(fn, ...) end
end

-- The suggestion on the table, or nil; the second value says whether the player has seen it.
function S.suggestion() return S.pending, S.seen == true end

-- fn(suggestion) is called when one should be shown, fn(nil) when it is gone. Without it they go to chat.
function S.listen(fn) S.listener = fn end

-- Something a suggestion depends on changed: looked at in a frame of its own, after the fight. Waiting for the
-- end of a conversation or of a guide that loads comes here too, while a suggestion is waiting.
local queued
local function look()
    queued = false
    if S.combat() then
        S.want = true
    elseif NS.Progress.ready or S.pending then
        S.want = nil
        S.ask("look")
    end
end
function S.look()
    if queued then return end
    queued = true
    after(0.5, look)
end

-- Somebody joined or left the party; registered while the guide has a dungeon to offer.
function S.group()
    local n = read(GetNumGroupMembers)
    if n and n >= 3 then S.look() end
end

-- The fight is over.
function S.resume()
    if not S.want then return end
    S.want = nil
    if not NS.Progress.ready then NS.beginRoute() end
    S.look()
end

-- The guide or the level is another one than at the last update, or a suggestion waits for a guide.
function S.changed()
    local route, level = NS.Progress.route(), S.level()
    if not NS.data.markers or not route or not level then return end
    if route.id ~= S.guide or level ~= S.lvl then
        if route.id ~= S.guide then S.before = S.guide end
        S.guide, S.lvl = route.id, level
        S.look()
    elseif S.pending and not S.seen then
        S.look()
    end
end

-- A quest the route does not have was accepted while a starting zone's guide is played: another zone's?
function S.accepted(q)
    local route = NS.Progress.route()
    if q and route and NS.data.markers and NS.data.packs[route.id][2] < 12 and not route.quests[q] then S.ask("strange") end
end

-- May the route start? A character without a position, or placed without evidence, is looked at first.
function S.decide()
    local c = NS.char
    if not NS.data.markers or not S.level() then return true end
    if S.off then return false end
    if type(c.cursor) == "table" and (c.start or c.sure) and read(UnitFactionGroup, "player") ~= "Alliance" then return true end
    if S.combat() then
        S.want = true
        return false
    end
    return S.ask("login") ~= false
end
