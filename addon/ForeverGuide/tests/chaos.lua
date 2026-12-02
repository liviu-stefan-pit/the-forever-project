-- ForeverGuide stress tests (plan §9, §14): what the game may throw at the addon. lua5.1 addon/ForeverGuide/tests/chaos.lua [rounds]
-- The client and the helpers are those of ui.lua (everything above its cases). Nothing here may raise an error, lose the window,
-- tick a task without proof or leave a timer behind.

local here = (arg and arg[0] or ""):match("^(.*)[/\\]") or "."
local ROOT = here .. "/.."
local ROUNDS = tonumber(arg and arg[1]) or 40

C_AddOns = C_AddOns or {}
Enum = Enum or { FlightPathState = { Current = 0, Reachable = 1, Unreachable = 2 } }
local failures, checks = 0, 0
local function check(cond, name)
    checks = checks + 1
    if not cond then
        failures = failures + 1
        io.write("FAIL ", name, "\n")
    end
end
local function tocFiles()
    local out = {}
    for l in io.lines(ROOT .. "/ForeverGuide.toc") do
        l = l:gsub("%s+$", ""):gsub("\\", "/")
        if l ~= "" and not l:match("^#") then out[#out + 1] = l end
    end
    return out
end

local f = assert(io.open(ROOT .. "/tests/ui.lua", "rb"))
local source = f:read("*a"):gsub("\r\n", "\n")
f:close()
local cut = assert(source:find("    -- Cases ", 1, true), "ui.lua has no cases") - 1
CHAOS = { ROUNDS = ROUNDS, failures = function() return failures end }

local body = [==[
    local rand = math.random
    local function pick(t) return t[rand(#t)] end
    math.randomseed(40)

    -- A value the addon must not look at: anything done with it but passing it on is an error.
    local SECRET = newproxy(true)
    local function no() error("a secret value was used", 2) end
    local meta = getmetatable(SECRET)
    for _, k in ipairs({ "__index", "__newindex", "__call", "__concat", "__add", "__sub", "__mul", "__div", "__mod", "__pow", "__unm", "__lt", "__le", "__len",
        "__tostring" }) do meta[k] = no end

    local APIS = { "UnitPosition", "GetPlayerFacing", "UnitOnTaxi", "IsInInstance", "UnitIsDeadOrGhost", "UnitLevel", "UnitXP", "UnitRace", "UnitClass",
        "UnitFactionGroup", "GetBindLocation", "GetNumGroupMembers", "InCombatLockdown", "UnitExists", "UnitGUID", "GetCursorPosition",
        "C_QuestLog.IsQuestFlaggedCompleted", "C_QuestLog.GetLogIndexForQuestID", "C_QuestLog.ReadyForTurnIn", "C_QuestLog.GetQuestObjectives",
        "C_QuestLog.GetNumQuestLogEntries", "C_QuestLog.GetQuestIDForLogIndex", "C_Map.GetMapWorldSize", "C_Map.GetWorldPosFromMapPos", "C_Map.GetMapInfo",
        "C_Map.GetBestMapForUnit", "C_GossipInfo.GetAvailableQuests", "CreateVector2D", "C_TaxiMap.GetAllTaxiNodes", "GetTaxiMapID",
        "C_PlayerInfo.GetContentDifficultyQuestForPlayer", "C_NamePlate.GetNamePlateForUnit", "C_NamePlate.GetNamePlates", "UnitIsDead", "UnitCanAttack", "C_CVar.GetCVar", "C_CVar.SetCVar" }
    local HOW = {
        error = function() error("the client says no") end,
        ["nil"] = function() end,
        secret = function() return SECRET, SECRET, SECRET, SECRET end,
        text = function() return "?", "?", "?", "?" end,
        number = function() return -1, 0 / 0, 1e300, -7 end,
        table = function() return {}, {}, {}, {} end,
        yes = function() return true, true, true, true end,
        list = function() return { SECRET, false, "x", 3, { name = SECRET, state = SECRET, finished = SECRET, numRequired = SECRET, questID = SECRET } } end,
    }
    local function broken(api, fn)
        local t, k = api:match("^(.-)%.(.+)$")
        if t then
            _G[t] = _G[t] or {}
            _G[t][k] = fn
        else
            _G[api] = fn
        end
    end

    -- What a player can do, at random.
    local function quests()
        local out = {}
        local t = P and P.current()
        for _, a in ipairs(t and t[7] or {}) do if type(a[2]) == "number" and a[1] ~= "X" and a[1] ~= "R" and a[1] ~= "U" then out[#out + 1] = a[2] end end
        for q in pairs(W.log) do out[#out + 1] = q end
        if #out == 0 then out[1] = 4641 end
        return out
    end
    local function objectives(n)
        local out = {}
        for i = 1, n do out[i] = { finished = rand(2) == 1, numFulfilled = rand(0, 5), numRequired = 5 } end
        return out
    end
    local DO = {
        function() fire("NAME_PLATE_UNIT_ADDED", "nameplate" .. rand(1, 60)) end,
        function() fire("NAME_PLATE_UNIT_REMOVED", "nameplate" .. rand(1, 60)) end,
        function() fire(pick({ "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED" }), pick({ SECRET, 5, "x" })) end,
        function() if NS and NS.UI and NS.UI.frame then NS.UI.act(pick({ "mark", "marks", "plates" }), rand(2) == 1) end end,
        function() local q = pick(quests()) if not W.done[q] then W.log[q] = { objectives = objectives(rand(0, 4)) } fire("QUEST_ACCEPTED", q) end end,
        function() local q = pick(quests()) if W.log[q] then W.log[q].objectives = objectives(rand(0, 4)) fire("UNIT_QUEST_LOG_CHANGED", "player") end end,
        function() local q = pick(quests()) if W.log[q] then W.log[q].ready = true end end,
        function() local q = pick(quests()) if W.log[q] then W.log[q] = nil W.done[q] = true fire("QUEST_TURNED_IN", q, 1, 1) fire("QUEST_REMOVED", q) end end,
        function() local q = pick(quests()) if W.log[q] then W.log[q] = nil W.done[q] = true fire("QUEST_REMOVED", q) end end, -- turn-in event missing
        function() local q = pick(quests()) if W.log[q] then W.log[q] = nil fire("QUEST_REMOVED", q) end end, -- abandoned, failed or timed out
        function() for _, k in ipairs({ 1, 2, 3 }) do if W.level < 60 then W.level = W.level + 1 fire("PLAYER_LEVEL_UP", W.level) end end end,
        function() fire("PLAYER_XP_UPDATE", "player") end,
        function() W.combat = true fire("PLAYER_REGEN_DISABLED") end,
        function() W.combat = false fire("PLAYER_REGEN_ENABLED") end,
        function() fire("PLAYER_ENTERING_WORLD", false, false) end,
        function() fire("PLAYER_CONTROL_LOST") W.onTaxi = true end,
        function() W.onTaxi = false fire("PLAYER_CONTROL_GAINED") end,
        function() W.north, W.west = rand(-9000, 9000), rand(-9000, 9000) fire("ZONE_CHANGED_NEW_AREA") end,
        function() W.lost = not W.lost end,
        function() W.talking, W.guid = "npc", "Creature-0-1-2-3-" .. rand(1, 20000) .. "-00" fire("GOSSIP_SHOW") fire("QUEST_DETAIL") fire("QUEST_GREETING") end,
        function() W.talking = nil fire("GOSSIP_CLOSED") fire("QUEST_FINISHED") end,
        function() fire("HEARTHSTONE_BOUND") end,
        function() fire("TAXIMAP_OPENED", 1) fire("TAXIMAP_CLOSED") end,
        function() W.party = rand(0, 5) fire("GROUP_ROSTER_UPDATE") end,
        function() fire("PLAYER_DEAD") end,
        function() fire("PLAYER_UNGHOST") end,
        function() fire("QUEST_ACCEPTED", nil) fire("QUEST_REMOVED", nil) fire("QUEST_TURNED_IN", nil) fire("PLAYER_LEVEL_UP", nil) end,
        function() fire("QUEST_ACCEPTED", 999999) fire("QUEST_REMOVED", 999999) end,
        function() for i = 1, 25 do W.log[900000 + i] = { objectives = objectives(1) } end fire("QUEST_LOG_UPDATE") end, -- a full log
        function() for i = 1, 25 do W.log[900000 + i] = nil end fire("QUEST_LOG_UPDATE") end,
        function() local list = UI and UI.frame and rows() or {} if #list > 0 then click(pick(list)) end end,
        function() if UI and UI.frame then click(pick({ UI.frame.bar[1], UI.frame.bar[2], UI.frame.fold, UI.frame.head })) end end,
        function() if UI and UI.list and UI.list.shown then click(pick(UI.list.rows)) end end,
        function() SlashCmdList.FOREVERGUIDE(pick({ "", "done", "skip", "undo", "suggest", "suggest yes", "suggest no", "level 12", "level x", "start auto", "start durotar",
            "guide barrens", "guide ?", "dungeons on", "dungeons off", "status", "help", "perf", "list", "nonsense", "start " .. ("x"):rep(300), "guide %d%s[(" })) end,
    }
    local function storm(n)
        for _ = 1, n do
            local act = pick(DO)
            local fine, why = pcall(act)
            if not fine then W.errors[#W.errors + 1] = tostring(why) end
            if rand(3) == 1 then fire("QUEST_LOG_UPDATE") end
            if rand(2) == 1 then wait(rand() * 3) end
            for _, r in ipairs(W.all) do
                if r.shown and r.scripts.OnUpdate and rand(4) == 1 then
                    local good, err = pcall(r.scripts.OnUpdate, r, 0.1)
                    if not good then W.errors[#W.errors + 1] = tostring(err) end
                end
            end
        end
    end
    local function onUpdates()
        local n = 0
        for _, r in ipairs(W.all) do if r.shown and r.scripts.OnUpdate then n = n + 1 end end
        return n
    end
    -- Errors in a timer or a script are the player's error window too.
    local realWait = wait
    wait = function(s)
        for _, t in ipairs(W.timers) do
            if not t.guarded then
                local fn = t[2]
                t.guarded = true
                t[2] = function()
                    local good, err = pcall(fn)
                    if not good then W.errors[#W.errors + 1] = tostring(err) end
                end
            end
        end
        realWait(s)
    end
    local told = {}
    local function fine(name)
        local e = W.errors[1]
        local key = e and e:gsub("%d+", "#")
        if e and told[key] then e = nil end
        if key then told[key] = true end
        is(e, nil, name .. ": no error")
        W.errors = {}
    end
    local function safely(name, fn, ...)
        local good, err = pcall(fn, ...)
        if not good then
            local key = tostring(err):gsub("%d+", "#")
            if not told[key] then told[key] = true ok(false, name .. ": " .. tostring(err)) end
        end
        return good
    end
    issecretvalue = function(v) return rawequal(v, SECRET) end
    -- Nameplates: mostly of those the step is about.
    local realWorld, plates, vars = world, {}, nil
    world = function(opts)
        realWorld(opts)
        plates, vars = {}, { nameplateShowFriends = "0" }
        local talk = UnitGUID
        UnitGUID = function(unit)
            if type(unit) ~= "string" or not unit:find("^nameplate") then return talk(unit) end
            local id = NS and NS.Marks and next(NS.Marks.ids)
            return ("%s-0-1-2-3-%d-00A"):format(pick({ "Creature", "Creature", "Creature", "Vehicle", "Pet" }), rand(4) > 1 and id or rand(1, 20000))
        end
        UnitIsDead = function() return rand(8) == 1 end
        UnitCanAttack = function() return rand(2) == 1 end
        C_NamePlate = {
            GetNamePlateForUnit = function(u)
                plates[u] = plates[u] or CreateFrame("Frame")
                plates[u].GetObjectType = function() return "Frame" end
                plates[u].namePlateUnitToken = u
                return plates[u]
            end,
            GetNamePlates = function()
                local out = {}
                for _, p in pairs(plates) do out[#out + 1] = p end
                return out
            end,
        }
        C_CVar = { GetCVar = function(n) return vars[n] end, SetCVar = function(n, v)
            -- Only where the addon could know: a client that does not say that there is a fight (InCombatLockdown gives
            -- nothing) blocks the call itself, and the addon can do nothing about it.
            if W.combat and InCombatLockdown() == true then error("blocked in a fight") end
            vars[n] = v
        end }
    end

    -- 1. Saved data of every wrong kind.
    local JUNK = { 0, -1, 0 / 0, 1e308, "", "x", true, false, {}, { {} }, { x = { y = { z = 1 } } }, { "a", 2, false }, { [1] = { [2] = {} } } }
    local KEYS = { "version", "ticks", "skipped", "postponed", "catchup", "abandoned", "flights", "dungeons", "declined", "tracker", "cursor", "reaccept", "place",
        "startLevel", "start", "detected", "sure", "joinedLevel" }
    local real_ = { level = 8 }
    login(real_)
    storm(10)
    local base, baseDB = copy(ForeverGuideCharDB), copy(ForeverGuideDB)
    W.errors = {}
    if os.getenv("ONLY") == "storm" then JUNK, APIS, KEYS = {}, {}, {} end
    for _, k in ipairs(KEYS) do
        for j, junk in ipairs(JUNK) do
            local c = copy(base)
            c[k] = copy(junk)
            local name = "saved " .. k .. " is junk " .. j
            safely(name, function() login({ level = 8 }, c, copy(baseDB)) storm(6) end)
            ok(NS.UI and NS.UI.began, name .. ": the window code is there")
            fine(name)
        end
    end
    for _, k in ipairs({ "version", "minimap", "arrow", "scale", "lock", "opacity", "fade", "marks", "platesAsked", "plateWas", "dungeons", "loader", "hide" }) do
        for j, junk in ipairs(JUNK) do
            local d = copy(baseDB)
            d[k] = copy(junk)
            local name = "account " .. k .. " is junk " .. j
            safely(name, function() login({ level = 8 }, copy(base), d) storm(6) end)
            fine(name)
        end
    end
    for j, junk in ipairs(JUNK) do
        for _, k in ipairs({ "pack", "step", "idx", "finished" }) do
            local c = copy(base)
            c.cursor = type(c.cursor) == "table" and c.cursor or {}
            c.cursor[k] = copy(junk)
            local name = "cursor." .. k .. " is junk " .. j
            safely(name, function() login({ level = 8 }, c, copy(baseDB)) storm(6) end)
            ok(type(NS.char.cursor) == "table", name .. ": there is a cursor again")
            fine(name)
        end
        for _, k in ipairs({ "at", "w", "h", "hide", "arrow", "list", "open" }) do
            local c = copy(base)
            c.tracker = { [k] = copy(junk) }
            local name = "tracker." .. k .. " is junk " .. j
            safely(name, function() login({ level = 8 }, c, copy(baseDB)) storm(4) end)
            fine(name)
        end
        for _, k in ipairs({ "ticks", "abandoned", "flights", "declined", "skipped", "postponed", "catchup" }) do
            local c = copy(base)
            c[k] = { [1] = copy(junk), ["durotar-1-12:001"] = copy(junk), [4641] = copy(junk) }
            local name = k .. " holds junk " .. j
            safely(name, function() login({ level = 8 }, c, copy(baseDB)) storm(6) end)
            fine(name)
        end
    end
    -- The old version, with a step that is gone.
    login({ level = 8 }, { version = 1, cursor = { pack = "durotar-1-12", step = "durotar-1-12:gone", idx = 1 }, ticks = { ["durotar-1-12:gone"] = { { done = true } } } },
        { version = 1, routeStyle = "speedrun" })
    ok(P.route() and P.current(), "a save of version 1 with a step that is gone finds its place")
    fine("a save of version 1")

    -- 2. Every client function, broken in every way, from login and in the middle of play.
    for _, api in ipairs(APIS) do
        -- (Progress calls the quest log bare, checked once at login: those functions do not raise errors.)
        for how, fn in pairs(HOW) do if not (how == "error" and api:find("^C_QuestLog")) then
            local name = api .. " gives " .. how
            safely(name, function()
                world({ level = 6 })
                broken(api, fn)
                boot(nil, nil)
                storm(8)
            end)
            fine(name)
            safely(name .. " later", function()
                login({ level = 6 })
                storm(4)
                broken(api, fn)
                storm(12)
            end)
            fine(name .. " later")
            safely(name .. " after a reload", reload)
            W.errors = {}
        end end
    end

    -- 3. Storms, with reloads, all races and classes, English or not, with and without what the client may lack.
    local before
    for round = 1, CHAOS.ROUNDS do
        local race = pick({ "Orc", "Troll", "Tauren", "Undead", "Scourge", "Skyborne", "Human", "Blutelf" })
        local opts = { race = race, level = pick({ 1, 1, 4, 11, 12, 14, 19, 20, 26, 31, 37, 39, 40, 60 }), noCompile = rand(4) == 1 or nil, menuUtil = rand(2) == 1 or nil,
            noFonts = rand(5) == 1 or nil, noMinimap = rand(5) == 1 or nil, noTooltip = rand(5) == 1 or nil, all_ = rand(5) == 1 or nil,
            faction = rand(8) == 1 and "Alliance" or "Horde", combat = rand(6) == 1 }
        local name = "storm " .. round .. " (" .. race .. " " .. opts.level .. ")"
        safely(name, function()
            login(opts)
            local class = pick({ "Warrior", "Hunter", "Rogue", "Priest", "Shaman", "Mage", "Warlock", "Druid", "Paladin" })
            UnitClass = function() return class, class:upper() end
            UnitOnTaxi = function() return W.onTaxi == true end
            for _ = 1, 4 do
                storm(60)
                fine(name)
                W.combat, W.onTaxi, W.lost = false, false, false
                fire("PLAYER_REGEN_ENABLED")
                fire("PLAYER_CONTROL_GAINED")
                wait(90)
                ok(#W.timers <= 3, name .. ": timers end (" .. #W.timers .. ")")
                ok(onUpdates() <= 1, name .. ": one OnUpdate at most (" .. onUpdates() .. ")")
                ok(#W.all < 420, name .. ": frames are not piled up (" .. #W.all .. ")")
                if UI and UI.frame and UI.shown then is(layout(), nil, name .. ": layout") end
                local n = onUpdates()
                if UI and UI.frame and UI.shown then
                    UI.act("toggle")
                    wait(5)
                    is(onUpdates(), 0, name .. ": nothing runs while hidden")
                    UI.act("toggle")
                end
                if rand(2) == 1 then reload() end
            end
        end)
        fine(name .. " at the end")
    end

    -- 4. Other languages: place names differ, so hearthstone and flights tick by hand only, and nothing breaks.
    login({ level = 1 })
    GetBindLocation = function() return "Das Wegekreuz" end
    fire("HEARTHSTONE_BOUND")
    wait(5)
    fine("a German client")
    ok(P.current() ~= nil, "a German client has a task")

    for _, k in ipairs(GLOBALS) do _G[k] = real[k] end
    C_AddOns.LoadAddOn = loadAddOn
    issecretvalue = nil
end
]==]
local chunk = assert(loadstring(source:sub(1, cut) .. body, "=chaos"))
chunk()(ROOT, tocFiles, check)
io.write(failures == 0 and ("OK " .. checks .. " checks\n") or ("FAILED " .. failures .. " of " .. checks .. "\n"))
os.exit(failures == 0 and 0 or 1)
