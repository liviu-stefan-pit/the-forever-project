-- The detection suite of docs/FOREVER_GUIDE_ADDON_PLAN.md §7.0 and §12: who is playing, where they start, what is
-- suggested and what never happens by itself. Real data, a scripted client.
--
--   lua5.1 addon/ForeverGuide/tests/detection.lua

local here = (arg and arg[0] or ""):match("^(.*)[/\\]") or "."
local ROOT = here .. "/.."

local failures = 0
local function check(cond, name)
    io.write(cond and "PASS " or "FAIL ", name, "\n")
    if not cond then failures = failures + 1 end
end
local function is(got, want, name)
    check(got == want, name .. (got == want and "" or " (got " .. tostring(got) .. ", want " .. tostring(want) .. ")"))
end

-- Mock client ------------------------------------------------------------------------

local W, NS, frames, timers, chat
local methods = {}
methods.__index = function(_, key)
    return methods[key] or (type(key) == "string" and key:match("^%u") and function() end) or nil
end
function methods.SetScript(self, name, fn) self.scripts[name] = fn end
function methods.RegisterEvent(self, e) self.events[e] = true end
function methods.UnregisterEvent(self, e) self.events[e] = nil end
function CreateFrame()
    local f = setmetatable({ scripts = {}, events = {} }, methods)
    frames[#frames + 1] = f
    return f
end
SlashCmdList = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) chat[#chat + 1] = text end }
UnitRace = function() return W.race == "Scourge" and "Undead" or W.race, W.race end
UnitClass = function() return W.class, W.class:upper() end
UnitLevel = function() return W.level end
UnitXP = function() return 0 end
UnitFactionGroup = function() return W.faction end
UnitExists = function(unit) return unit == "npc" and W.npc == true end
UnitIsDeadOrGhost = function() return W.dead == true end
UnitOnTaxi = function() return false end
InCombatLockdown = function() return W.combat == true end
GetNumGroupMembers = function() return W.party or 0 end
GetBindLocation = function() return "Nowhere" end
GetTime = function() return W.now end
C_Map = {
    GetBestMapForUnit = function() return W.map end,
    GetMapInfo = function(id) return { parentMapID = W.parents and W.parents[id] or nil } end,
}
C_Timer = { After = function(s, fn) timers[#timers + 1] = { at = W.now + s, fn = fn } end }
C_QuestLog = {
    IsQuestFlaggedCompleted = function(q) return W.done[q] == true end,
    GetLogIndexForQuestID = function(q) return W.log[q] and 1 or nil end,
    ReadyForTurnIn = function() return false end,
    GetQuestObjectives = function() return {} end,
}
C_AddOns = { GetAddOnMetadata = function() return "1" end }

local function fire(event, ...)
    for _, f in ipairs(frames) do
        if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
    end
end
local function wait(s)
    local stop = W.now + s
    while true do
        local best
        for i, t in ipairs(timers) do
            if t.at <= stop and (not best or t.at < timers[best].at) then best = i end
        end
        if not best then break end
        local t = table.remove(timers, best)
        W.now = math.max(W.now, t.at)
        t.fn()
    end
    W.now = stop
end
local function registered(event)
    for _, f in ipairs(frames) do if f.events[event] then return true end end
    return false
end

local FILES = {}
for line in io.lines(ROOT .. "/ForeverGuide.toc") do
    local file = line:gsub("\r$", ""):match("^(%w[^#]*%.lua)$")
    if file then FILES[#FILES + 1] = (file:gsub("\\", "/")) end
end

local compile = loadstring
local MODE, TEXT = "demand", true -- how modules load; can the client compile text
local errors = {}

local function start(opts)
    W = { now = 0, done = {}, log = {}, race = "Orc", class = "Warrior", level = 1, faction = "Horde", loaded = {} }
    for k, v in pairs(opts or {}) do W[k] = v end
    frames, timers, chat, NS = {}, {}, {}, {}
    ForeverGuideNS, ForeverGuideDB, ForeverGuideCharDB = nil, nil, W.saved
    loadstring = TEXT and compile or nil
    for i, file in ipairs(FILES) do
        assert(loadfile(ROOT .. "/" .. file))("ForeverGuide", NS)
        if i == 1 then
            -- A handler that breaks is a failure, not a silence.
            local safe = NS.safe
            NS.safe = function(fn, ...)
                if type(fn) ~= "function" then return nil end
                local args, n = { ... }, select("#", ...)
                return safe(function()
                    local r = { pcall(fn, unpack(args, 1, n)) }
                    if not r[1] then errors[#errors + 1] = tostring(r[2]) end
                    return unpack(r, 2, 9)
                end)
            end
        end
    end
    local modules = dofile(here .. "/modules.lua")(ROOT, NS.data)
    C_AddOns.LoadAddOn = MODE == "demand" and function(name)
        if name == "ForeverGuide_UI" then return end -- the window has its own tests
        W.loaded[#W.loaded + 1] = name:sub(14)
        if W.missing == name:sub(14) then return nil, "MISSING" end
        return modules.load(name)
    end or nil
    if MODE == "all" then modules.loadAll() end
    fire("ADDON_LOADED", "ForeverGuide")
end
local function login(opts)
    start(opts)
    fire("PLAYER_ENTERING_WORLD")
    fire("QUEST_LOG_UPDATE")
    wait(2.5)
end
local function relog(opts)
    opts = opts or {}
    for _, k in ipairs({ "done", "log", "race", "class", "level", "map" }) do
        if opts[k] == nil then opts[k] = W[k] end
    end
    opts.saved = opts.saved or ForeverGuideCharDB
    login(opts)
end
local function levelTo(n)
    W.level = n
    fire("PLAYER_LEVEL_UP", n)
    wait(3)
end
-- A guide whose data was dropped needs a /reload, as everywhere; the decision survives it.
local function cmd(s)
    SlashCmdList.FOREVERGUIDE(s)
    wait(3)
    if NS.Loader.reloadFor then relog() end
end
local function said(text)
    for _, line in ipairs(chat) do if line:find(text, 1, true) then return true end end
    return false
end

local function route() return NS.Progress.route() and NS.Progress.route().id end
local function step() return NS.Progress.current() and NS.Progress.current()[1] end
local function pending() return (NS.State.suggestion()) end
local function kind() return pending() and pending().kind end
local function position() return tostring(route()) .. " " .. tostring(step()) end
local PARTS = { Cold = true, Planner = true, Commands = true, Suggest = true, Perf = true }
local function dataModules()
    local n = 0
    for _, name in ipairs(W.loaded) do if not PARTS[name] then n = n + 1 end end
    return n
end

local D = {}
assert(loadfile(ROOT .. "/Data/Index.lua"))("x", D)
D = D.data
local function markers(id, from, to)
    local out, i = {}, 0
    for q in D.markers[id]:gmatch("%d+") do
        i = i + 1
        if i >= (from or 1) and i <= (to or 99) then out[tonumber(q)] = true end
    end
    return out
end
local function all(...)
    local out = {}
    for _, t in ipairs({ ... }) do for k, v in pairs(t) do out[k] = v end end
    return out
end
-- The tables of a guide, and every quest it hands in.
local function load(id)
    local keep = ForeverGuideNS
    ForeverGuideNS = { packs = {}, notes = {} }
    assert(loadfile(ROOT .. "/../ForeverGuide_" .. D.packs[id][6] .. "/Data/" .. id .. ".lua"))("x", {})
    local pack = ForeverGuideNS.packs[id]()
    ForeverGuideNS = keep
    return pack
end
local function whole(id)
    local out = {}
    for _, t in ipairs(load(id).tasks) do
        for _, a in ipairs(t[7]) do if a[1] == "T" then out[a[2]] = true end end
    end
    return out
end

local RACES = { Orc = "durotar-1-12", Troll = "durotar-1-12", Tauren = "mulgore-1-12", Scourge = "tirisfal-1-12", Skyborne = "zephras-isle" }
local ORDER = { "Orc", "Troll", "Tauren", "Scourge", "Skyborne" }
local STARTS = { "durotar-1-12", "mulgore-1-12", "tirisfal-1-12", "zephras-isle" }
local LAST = "horde-40-60-07-hyjal-winterspring"
local lastArrival = load(LAST).tasks[1][1]
local SOUTH = "barrens-12-20:117" -- the arrival step from Durotar
local durotarStep = load("durotar-1-12").tasks[60][1]

do
    local seen, double, few = {}, nil, nil
    for id, list in pairs(D.markers) do
        local n = 0
        for q in list:gmatch("%d+") do
            if seen[q] then double = q end
            seen[q], n = true, n + 1
        end
        if n < 8 then few = id end
    end
    check(not double, "a marker quest belongs to one guide")
    check(not few, "every guide has at least 8 markers")
    for _, s in ipairs(STARTS) do check(D.maps[s] ~= nil, s .. " has a map") end
end

local old = all(whole("durotar-1-12"), whole("barrens-12-20"), whole("horde-20-40-01-barrens-a"))

-- Every race by every rule ---------------------------------------------------------------

local function starts()
    for _, race in ipairs(ORDER) do
        login({ race = race })
        is(route(), RACES[race], race .. ", level 1: by race")
        check(pending() == nil and not said("suggest"), race .. ", level 1: starts directly, without a question")
        login({ race = race, level = 3 })
        is(route(), RACES[race], race .. ", level 3, nothing known: by race")
        for _, s in ipairs(STARTS) do
            login({ race = race, level = 7, done = markers(s, 1, 4) })
            is(route(), s, race .. " by evidence in " .. s)
            is(kind(), "first", race .. " in " .. s .. ": the first card is there")
            check(pending() and pending().text:find("4 of ", 1, true) ~= nil and pending().text:find(D.packs[s][1], 1, true) ~= nil,
                race .. " in " .. s .. ": and gives the reason")
            login({ race = race, level = 6, log = markers(s, 2, 3) })
            is(route(), s, race .. " by the quest log in " .. s)
            login({ race = race, level = 2, map = D.maps[s] })
            is(route(), s, race .. " by place in " .. s)
            login({ race = race, level = 1, map = D.maps[s] })
            is(route(), s, race .. ", level 1, stands in " .. s)
            login({ race = race, level = 4, map = 77777, parents = { [77777] = D.maps[s] } })
            is(route(), s, race .. ", level 4, in a cave of " .. s)
            login({ race = race, level = 6, map = D.maps[s] })
            is(route(), RACES[race], race .. ", level 6 in " .. s .. ": the place says nothing any more")
            login({ race = race, level = 8, done = markers(s, 1, 5), saved = { start = "mulgore-1-12" } })
            is(route(), "mulgore-1-12", race .. ": the player's choice wins over evidence in " .. s)
        end
    end

    login({ level = 6, done = all(markers("mulgore-1-12", 1, 2), markers("tirisfal-1-12", 1, 2)) })
    is(route(), "durotar-1-12", "a tie goes on to race")
    login({ level = 5, map = D.maps["tirisfal-1-12"], done = all(markers("mulgore-1-12", 1, 2), markers("tirisfal-1-12", 1, 2)) })
    is(route(), "tirisfal-1-12", "a tie goes on to place first")
    login({ level = 10, done = all(markers("durotar-1-12", 1, 2), markers("mulgore-1-12", 1, 6)) })
    is(route(), "mulgore-1-12", "an Orc leveling in Mulgore, with two quests of Durotar done")
    relog({ level = 11 })
    is(route(), "mulgore-1-12", "and after a relog")
    check(NS.char.sure and NS.char.detected == "mulgore-1-12" and NS.char.start == nil, "evidence is remembered, not as the player's choice")
    login({ level = 14, done = markers("silverpine-11-15", 1, 4) })
    is(NS.Route.character().start, "tirisfal-1-12", "Silverpine counts for Tirisfal")
    login({ race = "Scourge", level = 16, done = all(markers("tirisfal-1-12"), markers("silverpine-11-15")) })
    is(route(), "barrens-12-20", "an Undead past Silverpine is in the Barrens")
    login({ race = "Scourge", level = 13, done = all(markers("tirisfal-1-12"), markers("silverpine-11-15", 1, 3)) })
    is(route(), "silverpine-11-15", "an Undead in Silverpine stays there")
    login({ race = "Scourge", level = 14, done = all(whole("tirisfal-1-12"), whole("silverpine-11-15")) })
    is(route(), "barrens-12-20", "all of Silverpine done: the next guide, whatever the level")
    login({ race = "Skyborne", level = 14, done = whole("zephras-isle") })
    is(position(), "barrens-12-20 barrens-12-20:arrive-zephras", "a level 14 Skyborne opens the Barrens on its arrival step, Town stop 5")
    check(pending() and pending().text:find("Skyborne Warrior 14, 12 of 12 key Zephras Isle quests done -> The Barrens 12-20", 1, true) ~= nil,
        "with the reason (" .. tostring(pending() and pending().text) .. ")")
    login({ level = 12, done = whole("durotar-1-12") })
    is(position(), "barrens-12-20 " .. SOUTH, "an Orc from Durotar opens the Barrens on their arrival step")
end

-- Guide and step --------------------------------------------------------------------------

local function places()
    login({ level = 12, done = markers("durotar-1-12", 1, 3) })
    is(route(), "durotar-1-12", "level 12 with most of Durotar open: stays")
    login({ level = 13, done = markers("durotar-1-12", 1, 3) })
    is(route(), "barrens-12-20", "but not once it is outlevelled")
    login({ level = 18, done = all(markers("durotar-1-12"), markers("barrens-12-20", 1, 6), markers("horde-20-40-01-barrens-a", 1, 3)) })
    is(route(), "horde-20-40-01-barrens-a", "quests of a later guide: that one")
    login({ level = 18, done = all(markers("durotar-1-12"), markers("horde-20-40-01-barrens-a", 1, 1)) })
    is(route(), "barrens-12-20", "a single one of them proves nothing")
    for _, case in ipairs({ { "Orc", 22 }, { "Tauren", 26 }, { "Scourge", 31 }, { "Skyborne", 39 } }) do
        login({ race = case[1], level = case[2] })
        local t, s = NS.Progress.current(), pending()
        is(kind(), "guess", case[1] .. " " .. case[2] .. " without a single flag: a guess")
        check(s and s.lines and s.lines[1]:find("guess", 1, true) ~= nil, "... and says so")
        is(route(), NS.Suggest.guideForLevel(D.chains[RACES[case[1]]], case[2]), "... by level")
        local first = NS.Progress.route().tasks[1]
        check(t == first or (t and t[11] and math.floor(t[11]) >= case[2] - 1), "... never before the level - 1 (" .. tostring(t and t[11]) .. ")")
        is(dataModules(), MODE == "demand" and 1 or 0, "... and only that module is loaded")
    end
    login({ level = 18 })
    check(NS.Progress.current()[11] >= 17, "level 18 without flags is not sent to the start of the Barrens")
    login({ level = 22, done = old })
    is(kind(), "first", "level 22 import: no guess")
    is(route(), "horde-20-40-02-barrens-b", "level 22 import")
    login({ level = 30, saved = { joinedLevel = 30 } })
    is(kind(), "guess", "level 30 with no flags")

    -- Saved data that did not come back: the same place again.
    login({ level = 10, done = markers("mulgore-1-12", 1, 8) })
    local where = position()
    relog({ saved = {} })
    is(position(), where, "saved data lost: the evidence puts the player at the same place")
    relog({ saved = { cursor = "broken", declined = 5, detected = 7, sure = 1, place = "x", start = {} } })
    is(position(), where, "broken saved data: too")
    local cursor = { pack = "durotar-1-12", step = durotarStep, idx = 1 }
    login({ level = 8, saved = { cursor = all(cursor) } })
    local kept = position()
    check(kind() == nil and kept:find("^durotar") ~= nil, "a character from before this version keeps its position, no card (" .. tostring(kind()) .. ")")
    login({ level = 8, done = markers("mulgore-1-12", 1, 6), saved = { cursor = all(cursor) } })
    is(position(), kept, "also when the evidence says otherwise")
    is(kind(), "first", "... but then it is suggested")
    cmd("suggest yes")
    is(route(), "mulgore-1-12", "... and followed after a yes")
    login({ level = 8, done = markers("durotar-1-12", 1, 6), saved = { cursor = all(cursor) } })
    check(kind() == nil and NS.char.detected == "durotar-1-12" and NS.char.sure, "evidence that agrees is remembered without a word")
end

-- Missing and late ----------------------------------------------------------------------

local function late()
    login({ level = 9 })
    is(route(), "durotar-1-12", "flags not there yet: by race")
    local where = position()
    W.done = markers("mulgore-1-12", 1, 6)
    wait(4)
    is(position(), where, "late flags do not move the player")
    check(pending() and pending().start == "mulgore-1-12" and pending().act.guide == "mulgore-1-12", "but are suggested")
    cmd("suggest yes")
    is(route(), "mulgore-1-12", "and followed after a yes")
    check(NS.char.sure, "and remembered")
    login({ level = 9 })
    W.log = markers("zephras-isle", 4, 5)
    wait(13)
    check(pending() and pending().start == "zephras-isle", "a quest log that arrives late counts too")
    login({ level = 9 })
    wait(100)
    is(#timers, 0, "without any evidence it stops looking")
    local api = C_QuestLog.IsQuestFlaggedCompleted
    C_QuestLog.IsQuestFlaggedCompleted = nil
    login({ level = 25, done = old })
    is(kind(), "guess", "a client without completed flags: a guess")
    local secret = {}
    issecretvalue = function(v) return v == secret end
    C_QuestLog.IsQuestFlaggedCompleted = function() return secret end
    local zone = C_Map.GetBestMapForUnit
    C_Map.GetBestMapForUnit = function() return secret end
    login({ level = 3 })
    is(route(), "durotar-1-12", "secret values are unknown")
    C_QuestLog.IsQuestFlaggedCompleted, C_Map.GetBestMapForUnit, issecretvalue = api, zone, nil
    local map = C_Map
    C_Map = nil
    login({ level = 3 })
    is(route(), "durotar-1-12", "a client without C_Map")
    C_Map = map
    start({ level = 8, done = markers("mulgore-1-12", 1, 6) })
    fire("PLAYER_ENTERING_WORLD")
    wait(1)
    check(not NS.Progress.ready, "waits for the quest log")
    wait(8)
    is(route(), "mulgore-1-12", "and starts without it after 5 s")
end

-- No route ------------------------------------------------------------------------------

local function none()
    login({ race = "Skyborne", level = 5, faction = "Alliance", done = markers("zephras-isle", 1, 4) })
    check(kind() == "none" and route() == nil and dataModules() == 0, "Alliance: no route, nothing is loaded")
    cmd("suggest no")
    relog({ faction = "Alliance" })
    check(pending() == nil and route() == nil, "told once")
    cmd("status")
    cmd("guide barrens")
    is(route(), nil, "nor can one be chosen")
    for _, level in ipairs({ 54, 57, 60 }) do
        login({ level = level, done = old })
        check(kind() == "end" and pending().url:find(D.handoff, 1, true) ~= nil and route() == nil and dataModules() == 0,
            "level " .. level .. ": the hand-off, nothing is loaded")
    end
    cmd("status")
    check(said(D.handoff), "/fg status says where it goes on")
    cmd("guide felwood")
    is(route(), LAST, "a guide can still be chosen")
    login({ level = 55, saved = { sure = true, cursor = { pack = LAST, step = lastArrival, idx = 1 } } })
    is(route(), LAST, "who is in the last guide at 54 finishes it")
    login({ race = "Human", level = 5 })
    W.faction = nil
    check(route() == nil and pending() == nil, "an unknown race has no start and no error")
end

-- Suggest, do not seize --------------------------------------------------------------------

local function at(level, id, stepId, more)
    login(all({ level = level, saved = { sure = true, cursor = { pack = id, step = stepId, idx = 1 } } }, more or {}))
end
local BARRENS = "barrens-12-20"

local function changes()
    at(12, BARRENS, SOUTH)
    is(kind(), nil, "where they should be: no card")
    local where = position()
    W.level = 13
    fire("PLAYER_LEVEL_UP", 13)
    wait(3)
    is(position(), where, "a level alone moves nothing")

    at(9, BARRENS, SOUTH)
    is(kind(), "below", "below the guide's level")
    where = position()
    check(pending().lines[1]:find("level 12", 1, true) ~= nil, "... names the grind")
    cmd("suggest no")
    is(position(), where, "declined: nothing moves")
    levelTo(10)
    is(kind(), nil, "... and it does not come back while the reason is the same")
    relog()
    is(kind(), nil, "... not after a relog either")
    cmd("suggest")
    is(kind(), "below", "... but /fg suggest asks again")
    cmd("suggest yes")
    is(route(), "durotar-1-12", "accepted: the guide before")
    check(NS.Progress.current() and NS.Progress.status(NS.Progress.current()) == "open", "... at what is open there")

    at(22, BARRENS, SOUTH)
    is(kind(), "ahead", "2 levels above the guide's end")
    check(pending().lines and pending().lines[1]:find("leave behind", 1, true) ~= nil, "... lists what would be lost")
    is(pending().guide, "horde-20-40-02-barrens-b", "... and the guide for the level")
    where = position()
    fire("QUEST_LOG_UPDATE")
    wait(3)
    is(position(), where, "... without moving")
    cmd("suggest yes")
    is(route(), "horde-20-40-02-barrens-b", "accepted: goes there")
    at(22, BARRENS, SOUTH)
    cmd("suggest no")
    levelTo(23)
    check(kind() ~= "ahead", "declined: a level more is no new reason")
    levelTo(25)
    is(kind(), "ahead", "another guide fits now: it is asked again")
    at(12, "durotar-1-12", durotarStep)
    is(kind(), nil, "a level 12 in Durotar is not bothered: its quests are still worth doing")
    UnitQuestTrivialLevelRange = function() return 1 end
    at(19, BARRENS, SOUTH)
    UnitQuestTrivialLevelRange = nil
    check(kind() == "ahead" and pending().text:find("are grey", 1, true) ~= nil, "most of what is left is grey")
    cmd("suggest yes")
    check(route() == BARRENS and (NS.Progress.current()[11] or 0) >= 18, "accepted: on at the steps for the level")
    at(57, LAST, lastArrival)
    is(kind(), "end", "far above the last guide: the hand-off")

    -- Another starting zone
    at(5, "durotar-1-12", durotarStep, { map = D.maps["mulgore-1-12"] })
    where = position()
    local strangers = {}
    for q in pairs(markers("mulgore-1-12", 1, 3)) do strangers[#strangers + 1] = q end
    for n = 1, 2 do
        is(kind(), nil, (n == 1 and "no" or "one") .. " quest of another starting zone is no reason")
        W.log[strangers[n]] = {}
        fire("QUEST_ACCEPTED", strangers[n])
        wait(3)
    end
    is(kind(), "zone", "two are")
    is(position(), where, "... and nothing moved")
    cmd("suggest yes")
    is(route(), "mulgore-1-12", "followed")
    relog()
    is(route(), "mulgore-1-12", "... also after a relog")
    at(5, "durotar-1-12", durotarStep, { log = markers("mulgore-1-12", 1, 3) })
    is(kind(), "zone", "markers of another zone in the log say it too")
    cmd("suggest no")
    relog()
    is(kind(), nil, "declined: not again")
    at(12, BARRENS, SOUTH, { map = D.maps["mulgore-1-12"], log = markers("mulgore-1-12", 9, 11) })
    is(kind(), nil, "in a shared guide old starting quests mean nothing")

    -- Dungeons
    at(14, BARRENS, SOUTH)
    is(kind(), "dungeon", "a dungeon of the guide in level range is offered")
    check(not NS.char.dungeons, "... and off until then")
    cmd("suggest yes")
    check(NS.char.dungeons == true, "accepted: on, for this character")
    is(kind(), nil, "... and not offered again")
    at(12, BARRENS, SOUTH)
    check(registered("GROUP_ROSTER_UPDATE"), "the party is watched while the guide has a dungeon to offer")
    for size = 2, 3 do
        is(kind(), nil, "a party of " .. size - 1 .. " is no reason")
        W.party = size
        fire("GROUP_ROSTER_UPDATE")
        wait(3)
    end
    is(kind(), "dungeon", "a party of three is")
    cmd("suggest no")
    fire("GROUP_ROSTER_UPDATE")
    wait(3)
    is(kind(), nil, "declined: not again")
    cmd("dungeons on")
    check(not registered("GROUP_ROSTER_UPDATE"), "nobody watches the party when the steps are on")

    -- A guide is finished
    login({ level = 12, done = whole("durotar-1-12"), saved = { sure = true, start = "durotar-1-12",
        cursor = { pack = "durotar-1-12", step = durotarStep, idx = 1 } } })
    for _ = 1, 400 do
        if route() ~= "durotar-1-12" or not NS.Progress.current() then break end
        cmd("done")
    end
    wait(4)
    is(route(), BARRENS, "a finished guide goes on in the next")
    is(kind(), "next", "... with a card")
    check(pending() and pending().lines[1]:find("Get there", 1, true) ~= nil and pending().lines[1]:find("With you", 1, true) ~= nil,
        "... that says what the arrival step says")
end

local function moments()
    for _, m in ipairs({ { "combat", "PLAYER_REGEN_ENABLED" }, { "npc", "GOSSIP_CLOSED" }, { "npc", "QUEST_FINISHED" },
        { "npc", "MERCHANT_CLOSED" }, { "dead", "PLAYER_UNGHOST" } }) do
        at(12, BARRENS, SOUTH)
        local before = #chat
        W[m[1]] = true
        levelTo(22)
        check(#chat == before and select(2, NS.State.suggestion()) == false, "nothing is shown during " .. m[1])
        wait(60)
        check(#chat == before and #timers == 0, "... however long it takes, and nothing polls")
        if m[1] ~= "combat" then check(registered(m[2]), "... " .. m[2] .. " is waited for") end
        W[m[1]] = false
        fire(m[2])
        wait(4)
        check(#chat > before and kind() == "ahead", "... but after " .. m[2])
        check(not registered("GOSSIP_CLOSED") and not registered("QUEST_FINISHED"), "... and then the event is let go")
    end
    -- The fight starts between the decision and the moment to show it.
    at(12, BARRENS, SOUTH)
    W.npc = true
    levelTo(22)
    local before = #chat
    W.npc, W.combat = false, true
    fire("GOSSIP_CLOSED")
    wait(4)
    check(#chat == before, "from a conversation straight into a fight: still nothing")
    W.combat = false
    fire("PLAYER_REGEN_ENABLED")
    wait(4)
    check(#chat > before, "... and shown after it")

    start({ level = 25, done = old, combat = true })
    fire("PLAYER_ENTERING_WORLD")
    fire("QUEST_LOG_UPDATE")
    wait(8)
    check(not NS.Progress.ready and #W.loaded == 0, "a login in a fight decides and loads nothing")
    W.combat = false
    fire("PLAYER_REGEN_ENABLED")
    wait(5)
    check(route() ~= nil and kind() == "first", "it does after the fight")
end

-- Choosing, and the API of the card -----------------------------------------------------------

local function api()
    login({ level = 25, done = old })
    cmd("guide")
    check(said("1. Durotar 1-12") and said("(fits you)"), "/fg guide lists the guides, this character's line first")
    cmd("guide hillsbrad")
    is(route(), "horde-20-40-02-barrens-b", "/fg guide <name>")
    cmd("guide stranglethorn")
    check(said("more than one"), "/fg guide with a name that is not clear")
    cmd("guide nonsense")
    check(said("no guide is called"), "/fg guide with a name that does not exist")
    login({ level = 6 })
    cmd("guide tirisfal")
    check(route() == "tirisfal-1-12" and NS.char.start == "tirisfal-1-12", "a guide of another start chooses that start")
    login({ level = 9, done = markers("mulgore-1-12", 1, 6), saved = { start = "durotar-1-12" } })
    is(route(), "durotar-1-12", "chosen by hand")
    cmd("start auto")
    is(NS.Route.character().start, "mulgore-1-12", "/fg start auto looks at the evidence again")

    at(21, BARRENS, SOUTH)
    local heard, gone = nil, 0
    NS.State.listen(function(s) if s then heard = s else gone = gone + 1 end end)
    NS.Suggest.decline()
    chat, gone = {}, 0
    levelTo(28)
    check(heard and heard.kind == "ahead" and heard.act and heard.text, "a listener gets the suggestion")
    check(#chat == 0, "... and chat does not")
    local o = NS.Suggest.options()
    check(#o == 20 and o[1].mine and o[1].guide == "durotar-1-12" and not o[20].mine, "options: all 20 guides, this character's line first")
    check(NS.Suggest.choose("nonsense") == false, "a guide that does not exist cannot be chosen")
    local guide = heard.guide
    check(NS.Suggest.accept() == true and pending() == nil and gone == 1, "accepted: it is gone, and the listener knows")
    check(NS.Suggest.accept() == false and NS.Suggest.decline() == false, "nothing to answer")
    wait(1)
    is(route(), guide, "and the route is there")

    wait(60)
    if TEXT then
        check(rawget(NS.Suggest, "check") == nil, "the decision code is let go")
        local probe = setmetatable({ NS.Suggest.evidence }, { __mode = "v" })
        wait(5)
        collectgarbage("collect")
        check(probe[1] == nil, "... for real: nothing holds on to it")
        at(22, BARRENS, SOUTH)
        probe = setmetatable({ NS.Suggest.evidence }, { __mode = "v" })
        wait(60)
        collectgarbage("collect")
        check(pending() ~= nil and probe[1] == nil, "... not even a suggestion nobody answered")
    else
        check(type(rawget(NS.Suggest, "check")) == "function", "a client that cannot compile text keeps it")
    end

    login({})
    for _, e in ipairs({ "GOSSIP_SHOW", "GOSSIP_CLOSED", "QUEST_DETAIL", "QUEST_FINISHED", "MERCHANT_CLOSED", "ZONE_CHANGED_NEW_AREA",
        "BAG_UPDATE_DELAYED", "SKILL_LINES_CHANGED", "SPELLS_CHANGED", "PLAYER_DEAD", "PLAYER_UNGHOST" }) do
        check(not registered(e), e .. " is not registered")
    end
end

for _, way in ipairs({ { "demand", true }, { "demand", false }, { "all", true }, { "all", false } }) do
    MODE, TEXT = way[1], way[2]
    io.write("INFO loading: ", MODE, TEXT and ", compiles text\n" or ", cannot compile text\n")
    starts()
    places()
    late()
    none()
    changes()
    moments()
    api()
end

MODE, TEXT = "demand", true
login({ level = 3, missing = "Suggest" })
is(route(), "durotar-1-12", "without ForeverGuide_Suggest the race's guide opens")
cmd("suggest")
check(said("a part is missing"), "and /fg suggest says what is missing")

for _, e in ipairs(errors) do io.write("ERROR ", e, "\n") end
check(#errors == 0, "no handler broke")
io.write(failures == 0 and "OK\n" or ("FAILED " .. failures .. "\n"))
os.exit(failures == 0 and 0 or 1)
