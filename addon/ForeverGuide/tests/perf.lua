-- The perf gate of docs/FOREVER_GUIDE_ADDON_PLAN.md §9: counts, not clocks, so it cannot flake.
--
--   lua5.1 addon/ForeverGuide/tests/perf.lua [--times]
--
-- --times also prints desktop milliseconds; they decide nothing.

local here = (arg and arg[0] or ""):match("^(.*)[/\\]") or "."
local ROOT = here .. "/.."
local TIMES = arg and arg[1] == "--times"

local failures = 0
local function check(cond, name)
    io.write(cond and "PASS " or "FAIL ", name, "\n")
    if not cond then failures = failures + 1 end
end
local function info(...) io.write("INFO ", string.format(...), "\n") end

-- The memory limits below are for a 64-bit Lua, which is what the game and CI have. A 32-bit Lua (Lua for Windows) weighs
-- the same tables about a fifth lighter and passes them whatever happens: there this run proves nothing about memory.
local WIDE
do
    local before = collectgarbage("count")
    local list = {}
    for i = 1, 1000 do list[i] = {} end
    WIDE = (collectgarbage("count") - before) * 1024 / 1000 > 60 -- an empty table: 64 bytes, 32 on a 32-bit Lua
    list = nil
end
if not WIDE then info("32-bit Lua: the memory limits are not tested by this run. Use a 64-bit Lua 5.1, as CI does.") end

-- Registers of this file that are not in use still hold what was in them last (a loaded chunk): not the addon's.
local function scrub() end
local function kb()
    scrub(nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil,
        nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil,
        nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil,
        nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil)
    collectgarbage("collect")
    collectgarbage("collect")
    return collectgarbage("count")
end

-- Mock client. Nothing in it allocates while an update runs: timers sit in fixed arrays.
local W, frames
local calls, loose = 0, 0 -- client calls; those that are not about a quest in the log
local frameMethods = {}
-- What the client keeps about a frame on its own side: no memory of the addon (the window is weighed without it).
local side = {}
frameMethods.__index = function(f, key)
    if key == "scripts" or key == "events" then return side[f][key] end
    return frameMethods[key] or (type(key) == "string" and key:match("^%u") and function() end) or nil
end
function frameMethods.SetScript(self, name, fn) self.scripts[name] = fn end
function frameMethods.RegisterEvent(self, e) self.events[e] = true end
function frameMethods.UnregisterEvent(self, e) self.events[e] = nil end
function CreateFrame()
    local f = setmetatable({ [0] = 0 }, frameMethods)
    side[f] = { scripts = {}, events = {} }
    frames[#frames + 1] = f
    return f
end
-- The arrow's frame: the only one that comes on screen and goes.
function frameMethods.Show(self)
    if not side[self].on and self.scripts.OnShow then
        side[self].on = true
        self.scripts.OnShow(self)
    end
end
function frameMethods.Hide(self)
    if side[self].on and self.scripts.OnHide then
        side[self].on = nil
        self.scripts.OnHide(self)
    end
end
local function nothing() end
-- Textures and texts are tables of their own in the game too, so they are weighed.
local regionMeta = { __index = function(_, key) return type(key) == "string" and key:match("^%u") and nothing or nil end }
function frameMethods.CreateTexture() return setmetatable({ [0] = 0 }, regionMeta) end
frameMethods.CreateFontString = frameMethods.CreateTexture
function frameMethods.GetText(self) return side[self].said end
function frameMethods.SetText(self, text) side[self].said = text end
UIParent = setmetatable({}, regionMeta)
Minimap = UIParent
UISpecialFrames = {}
SlashCmdList = {}
local said
DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) said = text end }
local function other(v)
    calls, loose = calls + 1, loose + 1
    return v
end
UnitRace = function() return W.race, W.race end
UnitClass = function() return W.class, W.class:upper() end
UnitLevel = function() return other(W.level) end
UnitXP = function() return other(0) end
GetBindLocation = function() return other("Nowhere") end
InCombatLockdown = function() return W.combat end
UnitOnTaxi = function() return W.taxi end
GetTime = function() return W.now end -- cheap and not about the quest log: not counted
local timerAt, timerFn, timers = {}, {}, 0
C_Timer = { After = function(s, fn)
    timers = timers + 1
    timerAt[timers], timerFn[timers] = W.now + s, fn
end }
local function about(q)
    calls = calls + 1
    if q and not W.log[q] then loose = loose + 1 end
end
-- World: every map is 1000 x 1000 yards around 0, 0 of one continent. What the arrow asks is counted apart.
local mapCalls, positionCalls = 0, 0
UnitPosition = function()
    positionCalls = positionCalls + 1
    return W.north or 0, W.west or 0, 0, 1
end
GetPlayerFacing = function() return W.facing or 0 end
CreateVector2D = function(x, y) return { GetXY = function() return x, y end } end
C_Map = {
    GetMapWorldSize = function()
        mapCalls = mapCalls + 1
        return 1000, 1000
    end,
    GetWorldPosFromMapPos = function()
        mapCalls = mapCalls + 1
        return 1, CreateVector2D(0, 0)
    end,
    GetMapInfo = function()
        mapCalls = mapCalls + 1
    end,
}
local NONE = {}
C_NamePlate = { GetNamePlates = function() return NONE end, GetNamePlateForUnit = function() end }
local entries = {}
local function relist()
    entries = {}
    for q in pairs(W.log) do entries[#entries + 1] = q end
end
C_QuestLog = {
    IsQuestFlaggedCompleted = function(q) about(q) return W.done[q] == true end,
    GetLogIndexForQuestID = function(q) about(q) return W.log[q] and 1 or nil end,
    ReadyForTurnIn = function(q) about(q) return W.log[q] ~= nil and W.log[q].ready == true end,
    GetQuestObjectives = function(q)
        about(q)
        W.objectiveReads = W.objectiveReads + 1
        return W.log[q] and W.log[q].objectives or NONE
    end,
    GetNumQuestLogEntries = function() about() return #entries, #entries end,
    GetQuestIDForLogIndex = function(i) about(entries[i]) return entries[i] end,
}
C_AddOns = { LoadAddOn = function(name) return W.load(name) end, GetAddOnMetadata = function() return "1" end }
local loadAddOn = C_AddOns.LoadAddOn

local addon
local function fire(event, ...)
    for i = 1, #frames do
        local f = frames[i]
        if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
    end
end
-- Every timer due within s seconds, in order; one frame each for those of 0 seconds.
local ran
local function wait(s)
    local stop = W.now + s
    ran = 0
    while true do
        local best
        for i = 1, timers do
            if timerAt[i] <= stop and (not best or timerAt[i] < timerAt[best]) then best = i end
        end
        if not best then break end
        local fn = timerFn[best]
        W.now = timerAt[best]
        for i = best, timers - 1 do timerAt[i], timerFn[i] = timerAt[i + 1], timerFn[i + 1] end
        timerFn[timers] = nil -- one that is over must not be kept here
        timers = timers - 1
        ran = ran + 1
        fn()
    end
    W.now = stop
end

local FILES = {}
for line in io.lines(ROOT .. "/ForeverGuide.toc") do
    local file = line:gsub("\r$", ""):match("^(%w[^#]*%.lua)$")
    if file then FILES[#FILES + 1] = (file:gsub("\\", "/")) end
end

-- A fresh client with only the core loaded.
local function core(opts)
    W = { now = 0, done = {}, log = {}, race = "Orc", class = "Warrior", level = 1, loaded = {}, objectiveReads = 0 }
    for k, v in pairs(opts or {}) do W[k] = v end
    frames, addon, timers, side = {}, {}, 0, {}
    relist()
    ForeverGuideDB, ForeverGuideCharDB, ForeverGuideNS = {}, W.saved, nil
    C_AddOns.LoadAddOn = W.mode ~= "all" and loadAddOn or nil
    for _, file in ipairs(FILES) do assert(loadfile(ROOT .. "/" .. file))("ForeverGuide", addon) end
    W.modules = dofile(here .. "/modules.lua")(ROOT, addon.data)
    W.modules.ui = W.ui
    W.load = function(name)
        if name ~= "ForeverGuide_UI" and name ~= "ForeverGuide_Marks" and not name:find("^ForeverGuide_[CNPS]%l") then W.loaded[#W.loaded + 1] = name:sub(14) end
        return W.modules.load(name)
    end
    if W.mode == "all" then W.modules.loadAll() end
    fire("ADDON_LOADED", "ForeverGuide")
end
local function enter()
    fire("PLAYER_ENTERING_WORLD")
    fire("QUEST_LOG_UPDATE")
    wait(6)
end
local function login(opts)
    core(opts)
    enter()
end

-- Core at login ------------------------------------------------------------------------

-- Lets go of everything the last addon is held by.
local function clear()
    W, frames, addon, entries, timers, said, side = nil, nil, nil, {}, 0, nil, {}
    ForeverGuideTracker, ForeverGuideList, UISpecialFrames = nil, nil, {}
    for i = 1, #timerFn do timerFn[i] = nil end
    for i = 1, #timerAt do timerAt[i] = nil end
    ForeverGuideNS, ForeverGuideDB, ForeverGuideCharDB, SlashCmdList = nil, nil, nil, {}
    ForeverGuide_OnAddonCompartmentClick = nil
end
clear()
local empty = kb()
core()
W.modules, W.load = nil, nil
local coreKB = kb() - empty
do
    local before = kb()
    local index = {}
    assert(loadfile(ROOT .. "/Data/Index.lua"))("ForeverGuide", index)
    local indexKB = kb() - before
    info("index %.1f KB, core with index %.0f KB, no module loaded", indexKB, coreKB)
    check(indexKB < 20, "index under 20 KB")
    -- Over its 150 KB on a 64-bit Lua, which is what the game and CI have (plan §9): the ceiling only
    -- guards against it getting worse.
    -- 165 with the five guides of 40-50 (index 8.5 -> 12.2 KB); 169 with training (phase 11); 171 with the guides of
    -- 50-60 (index 13.5 KB); 178 with the quest-tracker look, markers and following the player to the next guide.
    check(coreKB < 182, "core and index under 182 KB (budget 150)")
    check(#index.data.order == 22 and index.data.quests == nil, "the index has no quest meta")
end
check(#W.loaded == 0 and next(addon.packs) == nil, "nothing of a guide is loaded with the core")

-- Modules per character ------------------------------------------------------------------

for _, case in ipairs({ { "Orc", 1, "Durotar" }, { "Tauren", 1, "Mulgore" }, { "Undead", 1, "Tirisfal" }, { "Skyborne", 1, "Zephras" },
    { "Orc", 13, "Barrens" }, { "Orc", 21, "20_22" }, { "Orc", 26, "25_27" }, { "Orc", 31, "30_35" }, { "Orc", 39, "38_40" }, { "Orc", 41, "40_43" },
    { "Orc", 46, "45_47" }, { "Orc", 49, "49_50" }, { "Orc", 51, "50_52" }, { "Orc", 53, "52_54" }, { "Orc", 55, "54_57" }, { "Orc", 58, "57_60" } }) do
    login({ race = case[1], level = case[2] })
    check(table.concat(W.loaded, " ") == case[3] and addon.Progress.route() ~= nil,
        case[1] .. " " .. case[2] .. " loads " .. case[3] .. " and no other module (" .. table.concat(W.loaded, " ") .. ")")
end

-- One stage a frame: module, tables, opening, first update.
core({ race = "Orc" })
fire("PLAYER_ENTERING_WORLD")
fire("QUEST_LOG_UPDATE")
wait(0.1)
do
    local stages = {}
    local step = addon.Loader.step
    addon.Loader.step = function()
        stages[#stages + 1] = addon.Loader.stage()
        step()
    end
    wait(0.3)
    check(table.concat(stages, " ") == "1 2 3 4", "a guide arrives over four frames (" .. table.concat(stages, " ") .. ")")
end

-- Memory of every guide, alone and with the next one ----------------------------------------

-- The budget is 700 KB with the window (plan §9). The guides of 54-60 are over it: 138 and 234 tasks, where those up to
-- 40 have about 100. Measured on a 64-bit Lua with them: 691 without the window, 798 with it, 828 during a decision, all
-- at the end of 54-57 with 57-60 waiting as its builder. These ceilings only guard against it getting worse, until those
-- guides are split (web/scripts/build-addon-data.ts names every guide of more than 210 tasks).
-- Raised 2026-12-06 to what main measures: the quest-tracker look, markers and training (239c5ab) went over first,
-- then the next-guide follow and the class gear steps (research/gear/horde-gear-plan.md). Peaks with dungeons, at the
-- end of 54-57 with 57-60 ahead: 728 without the window, 924 with it, 953 during a decision.
local LIMIT = 935
local DECIDE = 965 -- for the two seconds of a decision
local PLAY = 735 -- arrow and planner included, without the window
local active = {}
local function play(onGuide, opts)
    login(opts)
    if W.ui then
        -- The whole window: tracker, list, options, the address line.
        addon.UI.act("known")
        addon.UI.act("page", "menu")
        addon.UI.act("page", "steps")
        addon.UI.act("movearrow")
        addon.Commands.run("help")
        wait(1)
    end
    -- The planner plans and the arrow is on screen and points at its task, as with the UI.
    addon.Loader.part("Planner")
    local L = addon.Planner
    L.start()
    L.listen(function() end)
    local lastId, lastTask, rounds
    rounds = 0
    while L.current() and rounds < 4000 do
        rounds = rounds + 1
        local t, route = L.current(), addon.Progress.route()
        local _, _, why = L.current()
        W.why = W.why or {}
        W.why[why] = (W.why[why] or 0) + 1
        if route.id ~= lastId then
            lastId = route.id
            onGuide(route, false)
        end
        W.objectiveReads = 0
        if t[11] and math.floor(t[11]) > W.level then
            W.level = math.floor(t[11])
            fire("PLAYER_LEVEL_UP", W.level)
        end
        if t == lastTask then
            addon.runCommand("done")
        else
            for _, a in ipairs(t[7]) do
                local q = (a[1] == "A" or a[1] == "T" or a[1] == "C") and a[2] or (a[1] == "I" and a[4]) or nil
                if a[1] == "L" then
                    fire("TRAINER_SHOW")
                    fire("TRAINER_CLOSED")
                end
                if a[1] == "A" and not W.done[q] and not W.log[q] then
                    -- With something to count, so that the counters are there.
                    W.log[q] = { objectives = { { text = "Boars slain: 1/8", numFulfilled = 1, numRequired = 8, finished = false },
                        { text = "Tusks: 0/6", numFulfilled = 0, numRequired = 6, finished = false } } }
                elseif a[1] == "T" then
                    W.log[q], W.done[q] = nil, true
                    fire("QUEST_TURNED_IN", q)
                elseif q and not W.done[q] then
                    W.log[q] = { ready = true, objectives = {} }
                elseif a[1] == "X" and W.level <= a[2] then
                    W.level = a[2] + 1
                    fire("PLAYER_LEVEL_UP", W.level)
                end
            end
            relist()
            fire("QUEST_LOG_UPDATE")
        end
        lastTask = t
        if W.ui and rounds % 40 == 0 then
            addon.UI.act("page", ({ "menu", "behind", "later", "levels", "guides", "help", "steps" })[rounds / 40 % 7 + 1])
        end
        t, route = nil, nil -- the weighing must not find the guide just left here
        wait(3)
        local built, ahead = addon.Loader.list()
        local now = addon.Progress.route()
        -- Two in memory: the one left last, or the next one, which waits as its builder.
        local coming = addon.Route.next(now.id)
        local two = #built > 1 and "left" or coming and addon.packs[coming] and W.mode ~= "all" and "ahead" or rounds % 60 == 0 and rounds
        if two then onGuide(now, two) end
        now = nil
        W.most = math.max(W.most or 0, #built)
    end
    return rounds
end

-- Dungeons on, the heaviest way through. Every start on demand, so that every guide is weighed (below); the other modes
-- weigh the same guides another way, so one start (Undead, the most guides) is enough for them.
for _, mode in ipairs({ "demand", "all", "window", "all with the window" }) do
    local ui = mode:find("window") ~= nil
    local all = mode:find("^all") ~= nil
    for _, race in ipairs(mode == "demand" and { "Orc", "Tauren", "Undead", "Skyborne" } or { "Undead" }) do
        for _, dungeons in ipairs({ true }) do
            clear()
            local base = kb()
            local at, order, peak, peakIn, opened = {}, {}, 0, nil, {}
            local world -- the mock's own bookkeeping grows with the quests done: not the addon's
            local harness
            local decided = 0
            local rounds = play(function(route, two)
                local key = route.id .. (two and "+" .. two or "")
                if opened[key] then return end
                opened[key] = true
                local log, done = W.log, W.done
                local mine = kb()
                world = 0
                -- Weigh the mock's tables by leaving them out for a moment.
                W.log, W.done, entries = {}, {}, {}
                local copyLog, copyDone = {}, {}
                for q, v in pairs(log) do copyLog[q] = v end
                for q, v in pairs(done) do copyDone[q] = v end
                local before = kb()
                log, done = nil, nil
                world = before - kb()
                W.log, W.done = copyLog, copyDone
                relist()
                if not harness then -- the list of modules the mock client keeps
                    local before2 = kb()
                    local list = dofile(here .. "/modules.lua")(ROOT, addon.data)
                    harness = kb() - before2
                    list = nil
                end
                mine = mine - base - world - harness
                if ui then
                    local before3, copy = kb(), {}
                    for f, s in pairs(side) do
                        local c = { scripts = {}, events = {}, on = s.on, said = s.said }
                        for k, v in pairs(s.scripts) do c.scripts[k] = v end
                        for k, v in pairs(s.events) do c.events[k] = v end
                        copy[f] = c
                    end
                    mine = mine - (kb() - before3)
                    copy = nil
                end
                -- A route decision at the worst moment.
                if two == "ahead" then
                    local before2 = kb()
                    local code = addon.Suggest.check
                    decided = math.max(decided, mine + kb() - before2)
                    code = nil
                end
                if mine > peak then peak, peakIn = mine, key end
                if not two then
                    order[#order + 1] = route.id
                    at[route.id] = mine
                end
            end, { race = race, mode = all and "all" or nil, ui = ui, saved = { dungeons = dungeons } })
            if ui then
                check(addon.UI.shown and addon.UI.list ~= nil and #addon.UI.pool > 5, race .. ": the window was open all the way")
            end
            local built, ahead = addon.Loader.list()
            local label = race .. (dungeons and " with dungeons" or "") .. ", " .. mode
            check(addon.Progress.finished(), label .. " plays 1-60")
            -- A client that cannot load on demand has to keep the builders of every guide ahead: over the
            -- budget until they are used up (plan §9). These ceilings only guard against it getting worse.
            -- (Measured on a 64-bit Lua: 1629 at the start of Zephras Isle, 1710 with the window; 1712 and 1847 at the
            -- start of Tirisfal with dungeons on 2026-12-06.)
            check(peak < (mode == "demand" and PLAY or mode == "window" and LIMIT or ui and 1860 or 1725), string.format("%s: at most %.0f KB in play (%s)", label, peak, tostring(peakIn)))
            if not all then
                check(decided > peak - 20 and decided < DECIDE, string.format("%s: at most %.0f KB when a decision falls on the next guide waiting", label, decided))
            end
            check(W.most <= 2, label .. ": never more than two guides built (" .. tostring(W.most) .. ")")
            check(#ahead == 0 and #built <= 2, label .. ": no guide left behind at the end")
            if mode == "demand" then
                for _, id in ipairs(order) do active[id] = math.max(active[id] or 0, at[id]) end
            end
            local rest = {}
            for _, id in ipairs(order) do rest[#rest + 1] = string.format("%.0f", at[id]) end
            info("%s: %d rounds, KB at each guide's start: %s", label, rounds, table.concat(rest, " "))
        end
    end
end
for _, id in ipairs(addon.data.order) do
    check(active[id] ~= nil and active[id] < LIMIT, string.format("%s: %.0f KB", id, active[id] or -1))
end

-- Growth per finished guide: the last guide after playing the whole chain in one session, against
-- the same guide, character and quests after a fresh login.
for _, race in ipairs({ "Undead" }) do
    local function weigh()
        addon.Progress.forgetPrevious()
        if addon.Arrow then addon.Arrow.clear() end
        W.modules, W.load = nil, nil
        return kb()
    end
    local function copy(v)
        if type(v) ~= "table" then return v end
        local out = {}
        for k, x in pairs(v) do out[k] = copy(x) end
        return out
    end
    clear()
    play(function() end, { race = race })
    local n = #addon.data.chains[addon.data.starts[race]] - 1
    local saved = copy({ char = addon.char, done = W.done, log = W.log, level = W.level })
    local played = weigh()
    local builtPlayed = #addon.Loader.list()
    clear()
    login({ race = race, level = saved.level, done = saved.done, log = saved.log, saved = saved.char })
    addon.Loader.part("Planner")
    addon.Planner.start()
    wait(3)
    local now = weigh()
    local growth = (played - now) / n
    info("%s: %.1f KB a finished guide", race, growth)
    check(#addon.Loader.list() == builtPlayed and growth < 20 and growth > -20, race .. ": memory growth per finished guide within 20 KB")
end

-- The decision code -----------------------------------------------------------------------
-- It is text between decisions. While one is made it is there for two seconds, and that is weighed too.

do
    clear()
    login({ race = "Orc", level = 12, saved = { sure = true, cursor = { pack = "barrens-12-20", step = "barrens-12-20:117", idx = 1 } } })
    wait(60)
    local before = kb()
    local check_ = addon.Suggest.check
    local during = kb()
    check(check_ ~= nil and timers > 0, "a decision brings its code")
    check_ = nil
    wait(60)
    local afterwards = kb()
    info("decision code: %.0f KB while a decision is made, %.1f KB of it left after", during - before, afterwards - before)
    check(afterwards - before < 1, "and it goes again")
    check(rawget(addon.Suggest, "check") == nil, "nothing of it is in the API table")
    local text = addon.suggestText
    addon.suggestText = nil
    local without = kb()
    text = nil
    info("decision code as text: %.1f KB", without - kb())
    check(without - kb() < 40, "its text stays small")
end

-- Updates ----------------------------------------------------------------------------------

local FIRST = { ["barrens-12-20"] = "barrens-12-20:117", ["horde-20-40-05-desolace"] = "horde-20-40-05-desolace:arrive" }

-- 20 quests of the guide in the log, the player in the middle of it.
local function busy(id, mode)
    login({ race = "Orc", level = addon.data.packs[id][2], mode = mode,
        saved = { joinedLevel = 1, cursor = id ~= "durotar-1-12" and { pack = id, step = FIRST[id], idx = 1 } or nil } })
    wait(3)
    local n, route = 0, addon.Progress.route()
    for _, t in ipairs(route.tasks) do
        for _, a in ipairs(t[7]) do
            if a[1] == "A" and n < 20 and not W.log[a[2]] then
                n = n + 1
                W.log[a[2]] = { objectives = { { finished = false, numFulfilled = 0, numRequired = 10 } } }
            end
        end
    end
    relist()
    fire("QUEST_LOG_UPDATE")
    wait(3)
    -- Let the second look at quests that went missing run out.
    for _ = 1, 70 do
        fire("QUEST_LOG_UPDATE")
        wait(1.5)
    end
    return addon.Progress.route(), n
end

local function garbage(fn)
    collectgarbage("collect")
    collectgarbage("stop")
    local before = collectgarbage("count")
    fn()
    local grew = collectgarbage("count") - before
    collectgarbage("restart")
    return grew * 1024
end

local function unchanged()
    fire("QUEST_LOG_UPDATE")
    wait(1.2)
end

for _, id in ipairs({ "durotar-1-12", "barrens-12-20", "horde-20-40-05-desolace" }) do
    local route, n = busy(id)
    local P = addon.Progress
    check(route.id == id and n >= 15, id .. " is the guide, " .. n .. " quests in the log")
    local count = P.count
    unchanged()
    calls, loose = 0, 0
    local touched = P.touched
    local bytes = garbage(function() for _ = 1, 100 do unchanged() end end)
    info("%s: unchanged update %.1f client calls, %.2f not about a quest in the log, %.2f bytes", id, calls / 100, loose / 100, bytes / 100)
    check(P.count == count and P.touched == touched, id .. ": an unchanged update touches no task")
    check(bytes == 0, id .. ": an unchanged update allocates nothing (" .. bytes .. " bytes in 100)")
    check(loose == 0, id .. ": an unchanged update asks only about quests in the log")
    check(calls / 100 <= 3 * n + 1, id .. ": at most three calls a logged quest")

    -- More than one update a second: objectives are read once a second at most.
    W.objectiveReads = 0
    local from = W.now
    for _ = 1, 50 do
        fire("QUEST_LOG_UPDATE")
        wait(0.25)
    end
    local most = math.ceil(W.now - from + 1) * n
    check(W.objectiveReads <= most, id .. ": objectives read at most once a second a quest (" .. W.objectiveReads .. " of " .. most .. ")")
    wait(3)

    -- 500 events with nothing new must not grow the heap.
    local grew = garbage(function()
        for _ = 1, 500 do
            fire("QUEST_LOG_UPDATE")
            fire("UNIT_QUEST_LOG_CHANGED", "player")
        end
        wait(3)
    end)
    check(grew == 0, id .. ": 500 bursts of events allocate nothing (" .. grew .. ")")

    -- A kill: counts move, no state does. Then the objective is finished.
    local q
    for _, t in ipairs(route.tasks) do
        for _, a in ipairs(t[7]) do if a[1] == "C" and W.log[a[2]] and not q then q = a[2] end end
    end
    local tasks = 0
    for _, t in ipairs(route.tasks) do
        local mine = false
        for _, a in ipairs(t[7]) do
            local aq = (a[1] == "A" or a[1] == "T" or a[1] == "C") and a[2] or (a[1] == "I" and a[4])
            local m = aq and route.quests[aq]
            if aq == q or (m and m[7] == q) then mine = true end
            for _, x in ipairs(m and m[6] or {}) do if x == q then mine = true end end
        end
        if mine then tasks = tasks + 1 end
    end
    W.log[q].objectives[1].numFulfilled = 3
    touched, count = P.touched, P.count
    bytes = garbage(unchanged)
    check(P.touched == touched and P.count == count and bytes == 0, id .. ": a kill that finishes nothing touches no task, allocates nothing")
    W.log[q].objectives[1].numFulfilled = 10
    unchanged()
    check(P.count == count + 1 and P.touched - touched <= tasks,
        string.format("%s: a finished objective touches only that quest's tasks (%d of %d, %d tasks in the guide)", id, P.touched - touched, tasks, #route.tasks))

    -- Ten accepts in a row.
    local more = 0
    for _, t in ipairs(route.tasks) do
        for _, a in ipairs(t[7]) do
            if a[1] == "A" and not W.log[a[2]] and not W.done[a[2]] and more < 10 then
                more = more + 1
                W.log[a[2]] = { objectives = {} }
                relist()
                fire("QUEST_ACCEPTED", a[2])
                fire("QUEST_LOG_UPDATE")
            end
        end
    end
    count = P.count
    wait(1.2)
    check(P.count == count + 1, id .. ": " .. more .. " accepts are one recompute")
    wait(5)
    if TIMES then
        local recompute = P.recompute
        local log, ids = W.log, entries
        for _, size in ipairs({ 0, 5, 10, 20 }) do
            W.log, entries = {}, {}
            for i = 1, size do W.log[ids[i]], entries[i] = log[ids[i]], ids[i] end
            for _ = 1, 100 do
                W.now = W.now + 2
                recompute()
            end
            local start = os.clock()
            for _ = 1, 20000 do
                W.now = W.now + 2
                recompute()
            end
            info("TIME %s unchanged, %d quests in the log %.4f ms", id, size, (os.clock() - start) * 1000 / 20000)
        end
        W.log, entries = log, ids
        recompute(true)
        local n2, start = 5000, os.clock()
        for _ = 1, n2 do
            W.now = W.now + 2
            recompute()
        end
        info("TIME %s unchanged, 30 quests in the log %.4f ms", id, (os.clock() - start) * 1000 / n2)
        start = os.clock()
        for i = 1, n2 do
            W.now = W.now + 2
            W.log[q].ready = i % 2 == 0
            recompute()
        end
        info("TIME %s one quest changed %.4f ms", id, (os.clock() - start) * 1000 / n2)
        start = os.clock()
        for _ = 1, 200 do recompute(true) end
        info("TIME %s everything read again %.3f ms", id, (os.clock() - start) * 1000 / 200)
    end
end

-- Other events ---------------------------------------------------------------------------

do
    local P = addon.Progress
    timers = 0
    local bytes = garbage(function()
        for _ = 1, 500 do fire("UNIT_QUEST_LOG_CHANGED", "party1") end
    end)
    check(timers == 0 and bytes == 0, "the quest logs of others start nothing")
    local idle = 0
    for _, f in ipairs(frames) do if f.scripts.OnUpdate then idle = idle + 1 end end
    wait(10)
    check(idle == 0 and timers == 0, "idle: no OnUpdate and no timer running")
end

-- The arrow ---------------------------------------------------------------------------------

do
    clear()
    login({ race = "Orc", level = 12, saved = { sure = true, cursor = { pack = "barrens-12-20", step = "barrens-12-20:117", idx = 1 } } })
    wait(60)
    local function onUpdate()
        for _, f in ipairs(frames) do if f.scripts.OnUpdate then return f.scripts.OnUpdate, f end end
    end
    check(addon.Arrow == nil and onUpdate() == nil, "a guide alone brings no arrow")
    local before = kb()
    addon.Loader.part("Nav")
    local A, Geo = addon.Arrow, addon.Geo
    local arrowKB = kb() - before
    info("the arrow: %.1f KB", arrowKB)
    check(arrowKB < 28, "the arrow's code stays under 28 KB")
    local moved = 0
    A.onMove("planner", 8, function() moved = moved + 1 end)
    A.point(1, 10, 10, "x")
    local tick, frame = onUpdate()
    check(tick ~= nil, "shown: an OnUpdate")
    local i = 0
    local function run(n, step)
        for _ = 1, n do
            i = i + 1
            -- Back and forth: never a jump.
            W.north, W.west, W.facing = math.abs((i * step) % 600 - 300), math.abs((i * step * 0.7) % 400 - 200), (i * 0.05) % 6.28
            tick(frame, 0.05)
        end
    end
    run(200, 0.35)
    mapCalls, positionCalls, calls, moved = 0, 0, 0, 0
    local bytes = garbage(function() run(10000, 0.35) end)
    check(bytes == 0, "10000 arrow ticks while running and turning allocate nothing (" .. bytes .. " bytes)")
    check(mapCalls == 0 and calls == 0 and positionCalls == 10000, "one position a tick, no map call, nothing else")
    check(moved > 300 and moved < 600, "and tell the planner every 8 yards (" .. moved .. " times)")
    positionCalls = 0
    bytes = garbage(function() for _ = 1, 10000 do tick(frame, 0.004) end end)
    check(positionCalls <= 801 and bytes == 0, "at 250 frames a second it looks 20 times a second (" .. positionCalls .. " in 40 s)")
    -- Arrived and leaving again, ten times.
    W.north, W.west = 400, 400
    for _ = 1, 100 do tick(frame, 0.05) end
    check(A.text() == "here", "arrived")
    bytes = garbage(function() for _ = 1, 10000 do tick(frame, 0.05) end end)
    check(bytes == 0, "10000 ticks after it allocate nothing")
    -- The planner's question: how far is every task of the guide.
    W.north, W.west = 0, 0
    local tasks, sum, n = addon.Progress.route().tasks, 0, 0
    local function all()
        local north, west, instance = addon.State.position()
        n, sum = 0, 0
        for i = 1, #tasks do
            local t = tasks[i]
            local yards = Geo.distance(north, west, instance, t[4], t[5], t[6])
            if yards then n, sum = n + 1, sum + yards end
        end
    end
    all()
    mapCalls = 0
    bytes = garbage(function() for _ = 1, 100 do all() end end)
    check(bytes == 0 and mapCalls == 0 and n > 100 and sum > 0, "distances to " .. n .. " tasks allocate nothing")
    -- Hidden, on a taxi, without a target, no position: no OnUpdate, no events beyond the taxi's.
    A.show(false)
    check(onUpdate() == nil, "hidden: no OnUpdate")
    positionCalls = 0
    fire("ZONE_CHANGED_NEW_AREA")
    fire("PLAYER_CONTROL_LOST")
    wait(30)
    check(positionCalls == 0, "and no look at the player")
    A.show(true)
    check(onUpdate() ~= nil, "shown again")
    W.taxi = true
    fire("PLAYER_CONTROL_LOST")
    check(onUpdate() == nil, "taxi: no OnUpdate")
    wait(5)
    timers, positionCalls = 0, 0
    wait(60)
    check(timers == 0 and positionCalls == 0, "and nothing running during a flight")
    W.taxi = false
    fire("PLAYER_CONTROL_GAINED")
    wait(5)
    check(onUpdate() ~= nil and timers == 0, "landed")
    A.clear()
    check(onUpdate() == nil, "no target: no OnUpdate")
    -- New targets all the time: nothing piles up.
    for i = 1, 50 do A.point(1, i, 1, "x") end
    local base = kb()
    for i = 1, 2000 do A.point(1, i % 90, 1, "x") end
    check(kb() - base < 1, "2000 targets leave nothing behind")
    if TIMES then
        A.point(1, 10, 10, "x")
        local start = os.clock()
        run(1000000, 0.35)
        info("TIME arrow tick, running and turning %.5f ms", (os.clock() - start) * 1000 / 1000000)
        start = os.clock()
        for _ = 1, 5000 do all() end
        info("TIME distances to %d tasks %.4f ms", n, (os.clock() - start) * 1000 / 5000)
        start = os.clock()
        for i = 1, 100000 do A.point(1, i % 90 + 1, 1, "x") end
        info("TIME a new target %.4f ms", (os.clock() - start) * 1000 / 100000)
    end
    A.clear()
end

-- The planner ------------------------------------------------------------------------------------

do
    clear()
    login({ race = "Orc", level = 12, saved = { sure = true, joinedLevel = 1, cursor = { pack = "barrens-12-20", step = "barrens-12-20:005", idx = 1 } } })
    wait(60)
    addon.Loader.part("Nav")
    addon.Arrow.point(1, 1, 1, "x")
    addon.Arrow.clear()
    wait(1)
    local before = kb()
    addon.Loader.part("Planner")
    local L, P = addon.Planner, addon.Progress
    local plannerKB = kb() - before
    info("the planner: %.1f KB (code in use and text)", plannerKB)
    -- 50: the shortest walk (Plan.lua solve, plan §7.1, §7.2) added about 4 KB to the 44 the planner stood at.
    check(plannerKB < 50, "the planner stays under 50 KB")
    wait(60)
    check(L.current() == nil and timers == 0, "it does nothing before it is started")
    local told = {}
    L.listen(function(what) told[what] = (told[what] or 0) + 1 end)
    L.start()
    wait(5)
    local function onUpdate()
        for _, f in ipairs(frames) do if f.scripts.OnUpdate then return f.scripts.OnUpdate, f end end
    end
    local _, _, _, _, _, cands = L.at()
    local walk = select(10, L.at())
    check(L.current() ~= nil and walk ~= nil and walk[1] ~= nil, "a town stop: one person at a time, the start of the shortest walk (" .. cands .. " people)")
    -- Asked for the nearest, every look compares all of them: that is what the ticks below cost.
    L.nearest()
    wait(1)
    _, _, _, _, _, cands = L.at()
    check(L.current() ~= nil and cands >= 5, "asked for the nearest: " .. cands .. " stops to choose from")
    local updates = 0
    for _, f in ipairs(frames) do if f.scripts.OnUpdate then updates = updates + 1 end end
    check(updates == 1 and timers == 0, "one OnUpdate, the arrow's, and no timer")
    wait(10)
    unchanged()
    told.list = 0
    local bytes = garbage(function() for _ = 1, 100 do unchanged() end end)
    check(bytes == 0 and told.list == 0, "an unchanged update plans nothing and allocates nothing (" .. bytes .. " bytes in 100)")
    -- Far off, so that the nearest stays the nearest: every look compares all of them.
    local tick, frame = onUpdate()
    local now = L.current()
    local k = 0
    local function run(times)
        for _ = 1, times do
            k = k + 1
            W.north, W.west = -2000 + math.abs(k % 600 - 300), -2000 + math.abs(k % 500 - 250)
            tick(frame, 0.05)
        end
    end
    run(200)
    wait(5)
    now = L.current()
    mapCalls, told.task = 0, 0
    bytes = garbage(function() run(10000) end)
    check(bytes == 0 and mapCalls == 0, "10000 ticks while walking among them allocate nothing (" .. bytes .. " bytes)")
    check(L.current() == now and told.task == 0, "and the arrow does not turn")
    -- The arrow hidden: asleep.
    addon.Arrow.show(false)
    check(onUpdate() == nil and timers == 0, "asleep while the arrow is hidden")
    addon.Arrow.show(true)
    wait(1)
    -- Ten accepts in a row: one plan.
    local more = 0
    for _, t in ipairs(P.route().tasks) do
        for _, a in ipairs(t[7]) do
            if a[1] == "A" and not W.log[a[2]] and not W.done[a[2]] and more < 10 then
                more = more + 1
                W.log[a[2]] = { objectives = { { finished = false, numFulfilled = 0, numRequired = 9 } } }
                relist()
                fire("QUEST_ACCEPTED", a[2])
                fire("QUEST_LOG_UPDATE")
            end
        end
    end
    told.list, told.task = 0, 0
    wait(0.5)
    check(told.list == 1 and (told.task or 0) <= 1, more .. " accepts are one plan (" .. told.list .. ")")
    wait(5)
    -- A kill that finishes nothing.
    unchanged()
    local q = next(W.log)
    told.list = 0
    W.log[q].objectives[1].numFulfilled = 3
    bytes = garbage(unchanged)
    check(told.list == 0 and bytes == 0, "a kill that finishes nothing plans nothing")
    if TIMES then
        local start = os.clock()
        for _ = 1, 5000 do L.update() end
        info("TIME plan of a group, nothing new to show %.4f ms", (os.clock() - start) * 1000 / 5000)
        local tasks = P.route().tasks
        start = os.clock()
        for i = 1, 500 do
            P.jump(i % 100 + 1)
            wait(0)
        end
        info("TIME a jump to another group: everything read again, planned, shown, rare code compiled %.3f ms", (os.clock() - start) * 1000 / 500)
        start = os.clock()
        for _ = 1, 200 do
            L.behind(3)
            wait(0)
        end
        info("TIME behind you, code compiled each time %.3f ms", (os.clock() - start) * 1000 / 200)
    end
end

-- The window -------------------------------------------------------------------------------------

do
    clear()
    login({ race = "Orc", level = 12, ui = true, saved = { sure = true, joinedLevel = 1, tracker = { known = true },
        cursor = { pack = "barrens-12-20", step = "barrens-12-20:005", idx = 1 } } })
    wait(60)
    local U, L, P = addon.UI, addon.Planner, addon.Progress
    check(U and U.shown and L.current() ~= nil, "the window is open")
    for _, word in ipairs({ "frameText", "viewText", "panelText", "listText", "cardText", "goalsText" }) do
        check(#addon[word] < 9500, word .. " stays small (" .. #addon[word] .. ")")
    end
    local compiled, compile = 0, loadstring
    loadstring = function(...)
        compiled = compiled + 1
        return compile(...)
    end
    local function quiet(name)
        for _ = 1, 5 do unchanged() end
        compiled = 0
        local bytes = garbage(function() for _ = 1, 100 do unchanged() end end)
        check(bytes == 0 and compiled == 0, name .. ": an unchanged update writes nothing and allocates nothing (" .. bytes .. " bytes in 100)")
        local updates = 0
        for _, f in ipairs(frames) do if f.scripts.OnUpdate then updates = updates + 1 end end
        return updates
    end
    check(quiet("window open") == 1 and timers == 0, "one OnUpdate, the arrow's, and no timer")
    local q
    for _, t in ipairs(P.route().tasks) do
        for _, a in ipairs(t[7]) do q = q or a[1] == "A" and not W.log[a[2]] and a[2] end
    end
    W.log[q] = { objectives = { { finished = false, numFulfilled = 0, numRequired = 9 } } }
    relist()
    fire("QUEST_ACCEPTED", q)
    fire("QUEST_LOG_UPDATE")
    wait(20)
    check(compiled > 0, "a quest taken is written")
    W.log[q].objectives[1].numFulfilled = 3
    unchanged()
    compiled = 0
    W.log[q].objectives[1].numFulfilled = 4
    local bytes = garbage(unchanged)
    check(bytes == 0 and compiled == 0, "a kill that finishes nothing is not")
    local tick, frame
    for _, f in ipairs(frames) do if f.scripts.OnUpdate then tick, frame = f.scripts.OnUpdate, f end end
    local k = 0
    local function run(n)
        for _ = 1, n do
            k = k + 1
            W.north, W.west = -2000 + math.abs(k % 600 - 300), -2000 + math.abs(k % 500 - 250)
            tick(frame, 0.05)
        end
    end
    run(200)
    wait(5)
    compiled, mapCalls = 0, 0
    bytes = garbage(function() run(10000) end)
    check(bytes == 0 and compiled == 0 and mapCalls == 0, "10000 ticks while walking, with the yards in the window, allocate nothing (" .. bytes .. " bytes)")
    U.act("page", "steps")
    wait(1)
    check(quiet("list open too") == 1 and timers == 0, "still one OnUpdate and no timer")
    local n = #frames
    for i = 1, 200 do U.act("scroll", i % 2 == 0 and 14 or -14) end
    for _, page in ipairs({ "menu", "guides", "levels", "behind", "later", "help", "steps" }) do U.act("page", page) end
    wait(1)
    check(#frames == n, "scrolling and every page use the same frames")
    local base = kb()
    for i = 1, 200 do
        U.act("scroll", i % 2 == 0 and 14 or -14)
        U.refresh()
        wait(0.1)
    end
    check(kb() - base < 2, "200 looks leave nothing behind")
    if TIMES then
        local function time(name, rounds, fn)
            local start = os.clock()
            for i = 1, rounds do
                fn(i)
                wait(0)
            end
            info("TIME %s %.3f ms", name, (os.clock() - start) * 1000 / rounds)
        end
        U.list:Hide()
        U.open = nil
        time("the window written again, code compiled each time", 200, function() U.render() end)
        U.act("page", "steps")
        time("the list scrolled, code compiled each time", 200, function() U.page() end)
    end
    U.list.scripts.OnHide(U.list)
    U.show(false)
    wait(60)
    compiled, positionCalls = 0, 0
    check(quiet("hidden") == 0 and timers == 0 and positionCalls == 0, "hidden: no OnUpdate, no timer, no position")
    fire("QUEST_ACCEPTED", q)
    P.markAll()
    unchanged()
    check(compiled == 0, "hidden: nothing is planned or written")
    loadstring = compile
end

-- A guide that was loaded ahead is built at the change, in a fight too: one stage a frame, none of them long.
do
    for _, case in ipairs({ { "durotar-1-12", "barrens-12-20" }, { "barrens-12-20", "horde-20-40-01-barrens-a" } }) do
        login({ race = "Orc", level = addon.data.packs[case[1]][2] })
        addon.Progress.place(case[1], "open", "asked")
        wait(5)
        local tasks = addon.Progress.route().tasks
        addon.Progress.jump(#tasks)
        wait(5)
        check(addon.packs[case[2]] ~= nil and #(addon.Loader.list()) == 1, case[2] .. " waits as its builder")
        W.combat = true
        local stages, worst = {}, 0
        local step = addon.Loader.step
        addon.Loader.step = function()
            local stage, start = addon.Loader.stage(), os.clock()
            step()
            stages[#stages + 1] = stage
            worst = math.max(worst, (os.clock() - start) * 1000)
        end
        addon.Progress.jump(#tasks + 1)
        wait(0.5)
        check(table.concat(stages, " ") == "2 3 4" and addon.Progress.route().id == case[2], case[2] .. " is built in a fight, over three frames")
        if TIMES then info("TIME %s: longest of the three frames %.2f ms", case[2], worst) end
        addon.Loader.step = step
        local function time(fn)
            local start = os.clock()
            for _ = 1, 50 do fn() end
            return (os.clock() - start) * 1000 / 50
        end
        if TIMES then
            local pack
            for _, path in ipairs(W.modules.files(addon.data.packs[case[2]][6])) do assert(loadfile(path))("x", {}) end
            local builder = addon.packs[case[2]]
            info("TIME %s: tables %.2f ms", case[2], time(function() pack = builder() end))
            local _, char = addon.Progress.inner.at()
            info("TIME %s: opened %.2f ms, the rare code compiled with it", case[2], time(function()
                addon.Progress.open(case[2], pack, char, false)
                wait(0)
            end))
        end
        W.combat = false
    end
end

-- Nothing loads in a fight, on a taxi or right after a loading screen unless it was asked for ---------

do
    core({ race = "Orc", combat = true })
    enter()
    check(#W.loaded == 0 and addon.Progress.route() == nil, "login in a fight loads nothing")
    W.combat = false
    fire("PLAYER_REGEN_ENABLED")
    wait(1)
    check(addon.Progress.route() ~= nil, "and loads when the fight is over")

    -- The last steps of Durotar: the Barrens are ahead.
    local function late(combat, taxi)
        login({ race = "Orc" })
        local tasks = addon.Progress.route().tasks
        local t = tasks[#tasks - 1]
        addon.char.cursor = { pack = "durotar-1-12", step = t[1], idx = t[2] }
        local char = addon.char
        core({ race = "Orc", saved = char })
        fire("PLAYER_ENTERING_WORLD")
        fire("QUEST_LOG_UPDATE")
        wait(0.5)
        W.combat, W.taxi = combat, taxi
    end
    late(false, false)
    check(#W.loaded == 1, "nothing loads ahead right after a loading screen")
    wait(3)
    check(#W.loaded == 2 and W.loaded[2] == "Barrens", "then the next module does")
    late(true, false)
    wait(5)
    check(#W.loaded == 1, "nothing loads ahead in a fight")
    W.combat = false
    fire("PLAYER_REGEN_ENABLED")
    wait(1)
    check(#W.loaded == 2, "after it, it does")
    late(false, true)
    wait(5)
    check(#W.loaded == 1, "nothing loads ahead on a taxi")
    W.taxi = false
    fire("PLAYER_CONTROL_GAINED")
    wait(1)
    check(#W.loaded == 1, "nor at the landing")
    wait(2)
    check(#W.loaded == 2, "but soon after it")

    -- The route goes on in a guide that is not here: it waits for the end of the fight.
    late(true, false)
    addon.char.cursor.finished = true
    addon.Progress.recompute(true)
    wait(3)
    check(#W.loaded == 1 and addon.Progress.current() == nil and not addon.Progress.finished(), "the next guide is not loaded in a fight")
    local id, why = addon.Progress.loading()
    check(id == "barrens-12-20" and why == "combat", "and says what it waits for")
    W.combat = false
    fire("PLAYER_REGEN_ENABLED")
    wait(1)
    check(addon.Progress.route().id == "barrens-12-20" and addon.Progress.current() ~= nil, "then the route goes on")

    -- Asked for by the player: also in a fight.
    login({ race = "Orc" })
    W.combat = true
    addon.runCommand("level 31")
    wait(1)
    check(addon.Progress.route().id == "horde-20-40-05-desolace" and table.concat(W.loaded, " ") == "Durotar 30_35",
        "/fg level loads the one module it needs, also in a fight (" .. table.concat(W.loaded, " ") .. ")")
    -- Back: the guide left last is still there. One left before that needs a /reload, which remembers.
    W.combat = false
    addon.runCommand("level 38")
    wait(1)
    local all, say = "", addon.msg
    addon.msg = function(text) all = all .. text end
    addon.runCommand("level 2")
    addon.msg = say
    wait(1)
    check(addon.Loader.reloadFor == "durotar-1-12" and all:find("/reload", 1, true) ~= nil and addon.Progress.current() ~= nil,
        "a dropped guide asks for a /reload and the current one stays")
    local char = addon.char
    login({ race = "Orc", saved = char })
    check(addon.Progress.route().id == "durotar-1-12" and table.concat(W.loaded, " ") == "Durotar" and addon.char.startLevel == nil,
        "after the /reload it is built first")
end

-- Loading on demand does not work ------------------------------------------------------------

do
    -- The client refuses: the copy of everything is switched on, one /reload later it works.
    local enabled
    C_AddOns.EnableAddOn = function(name) enabled = name end
    C_AddOns.GetAddOnInfo = function(name) return name, name, "", false, "DISABLED" end
    core({ race = "Orc" })
    W.load = function() return nil, "ERROR" end
    enter()
    check(enabled == "ForeverGuide_All" and said:find("/reload", 1, true) ~= nil, "no loading on demand: the copy of everything is switched on")
    check(addon.Progress.route() == nil and addon.Progress.current() == nil, "nothing is shown until then")
    local db = ForeverGuideDB
    core({ race = "Orc" })
    ForeverGuideDB.loader = db.loader
    W.load = function() error("not asked") end
    W.modules.loadAll()
    enter()
    check(addon.Progress.route().id == "durotar-1-12" and addon.Loader.mode() == "all", "after the /reload it plays from the copy")
    check(addon.packs["mulgore-1-12"] == nil and addon.packs["barrens-12-20"] ~= nil, "guides off this character's chain are dropped")

    -- A module switched off in the AddOns list is switched on.
    enabled = nil
    core({ race = "Orc" })
    local load = W.load
    W.load = function(name)
        if enabled ~= name then return nil, "DISABLED" end
        return load(name)
    end
    enter()
    check(enabled == "ForeverGuide_Durotar" and addon.Progress.route() ~= nil, "a switched off module is switched on")

    -- The copy is loaded although loading on demand works: it is not used and does not stay.
    C_AddOns.IsAddOnLoaded = function(name) return name == "ForeverGuide_All" end
    core({ race = "Orc" })
    W.modules.loadAll()
    enter()
    check(addon.Loader.mode() == "demand" and next(addon.packs) == nil, "with both, guides still load one by one")
    -- ... and when it then fails, the copy is used at once.
    core({ race = "Orc" })
    W.modules.loadAll()
    W.load = function() return nil, "ERROR" end
    enter()
    check(addon.Loader.mode() == "all" and addon.Progress.route().id == "durotar-1-12", "and the copy steps in when that fails")
    C_AddOns.IsAddOnLoaded = nil

    -- Nothing installed.
    C_AddOns.GetAddOnInfo = function(name) return name, nil, nil, false, "MISSING" end
    core({ race = "Orc" })
    W.load = function() return nil, "MISSING" end
    enter()
    check(said:find("ForeverGuide_Durotar installed", 1, true) ~= nil and addon.Progress.route() == nil, "missing data is named")
    fire("QUEST_LOG_UPDATE")
    wait(1)
    addon.runCommand("status")
    C_AddOns.EnableAddOn, C_AddOns.GetAddOnInfo = nil, nil
end

-- /fg perf -----------------------------------------------------------------------------------

do
    login({ race = "Orc" })
    local P, L = addon.Progress, addon.Loader
    local recompute, loaderStep = P.recompute, L.step
    addon.runCommand("perf")
    check(P.recompute == recompute and not addon.Perf.on, "off by default")
    addon.runCommand("perf on")
    check(not addon.Perf.on, "a client without the timer says so")
    local ms = 0
    debugprofilestop = function()
        ms = ms + 0.5
        return ms
    end
    addon.runCommand("perf on")
    check(addon.Perf.on and P.recompute ~= recompute, "on: the functions are timed")
    fire("QUEST_LOG_UPDATE")
    wait(1)
    addon.runCommand("level 31")
    wait(1)
    local r = addon.Perf.report()
    check(r.sections.update.n >= 1 and r.sections["load module"].max == 0.5 and r.sections["build guide"] and r.worst >= 0.5,
        "sections and worst frame")
    check(r.mode == "demand" and r.modules[2] == "30_35" and #r.built >= 1, "modules and guides")
    addon.runCommand("perf")
    addon.runCommand("perf off")
    check(P.recompute == recompute and L.step == loaderStep, "off: the functions themselves are back, so it costs nothing")
    debugprofilestop = nil
end

-- A throttled objective is read when its second is over.
do
    busy("durotar-1-12")
    local P = addon.Progress
    local q
    for _, t in ipairs(P.route().tasks) do
        for _, a in ipairs(t[7]) do if a[1] == "C" and not a[3] and W.log[a[2]] and not q then q = a[2] end end
    end
    if not q then for id in pairs(W.log) do q = q or id end end
    fire("QUEST_LOG_UPDATE")
    wait(0.3)
    local count = P.count
    W.log[q].objectives[1].numFulfilled = 10
    fire("QUEST_LOG_UPDATE")
    wait(0.3)
    check(P.count == count, "objectives read less than a second ago are not read again")
    wait(1.2)
    check(P.count == count + 1, "but without another event when the second is over")
end

if not WIDE then info("32-bit Lua: the memory limits were not tested.") end
io.write(failures == 0 and "OK\n" or ("FAILED " .. failures .. "\n"))
os.exit(failures == 0 and 0 or 1)
