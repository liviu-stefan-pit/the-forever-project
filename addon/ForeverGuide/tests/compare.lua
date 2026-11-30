-- Plays the addon side by side with the plain phase 3 implementation (tests/reference/) and
-- fails at the first difference: current task, cursor, every status, behind, step done-ness,
-- ticks and abandoned quests. The 1-40 simulation for all four starts with dungeons on and
-- off, then random sequences of accepting, finishing, turning in, abandoning, leveling, skipping,
-- ticking, undoing, jumping and relogging.
--
--   lua5.1 addon/ForeverGuide/tests/compare.lua [sequences] [first seed] [quick]

local here = (arg and arg[0] or ""):match("^(.*)[/\\]") or "."
local ROOT = here .. "/.."
local SEQUENCES, SEED = tonumber(arg and arg[1]) or 60, tonumber(arg and arg[2]) or 1
local QUICK = arg and arg[3] == "quick"

local W -- the world both see
local frames -- event frames of the addon being loaded

local frameMethods = {}
frameMethods.__index = function(_, key)
    return frameMethods[key] or (type(key) == "string" and key:match("^%u") and function() end) or nil
end
function frameMethods.SetScript(self, name, fn) self.scripts[name] = fn end
function frameMethods.RegisterEvent(self, e) self.events[e] = true end
function frameMethods.UnregisterEvent(self, e) self.events[e] = nil end
function CreateFrame()
    local f = setmetatable({ scripts = {}, events = {} }, frameMethods)
    frames[#frames + 1] = f
    return f
end
SlashCmdList = {}
DEFAULT_CHAT_FRAME = { AddMessage = function() end }
UnitRace = function() return W.race, W.race end
UnitClass = function() return W.class, W.class:upper() end
UnitLevel = function() return W.level end
UnitXP = function() return W.xp end
GetBindLocation = function() return W.bind end
GetTaxiMapID = function() return 1414 end
C_TaxiMap = { GetAllTaxiNodes = function() return W.nodes end }
C_Timer = { After = function(s, fn) W.timers[#W.timers + 1] = { at = W.now + s, fn = fn } end }
local listed = {}
C_QuestLog = {
    IsQuestFlaggedCompleted = function(q) return W.done[q] == true end,
    GetLogIndexForQuestID = function(q) if W.log[q] then return 1 end end,
    ReadyForTurnIn = function(q) return W.log[q] ~= nil and W.log[q].ready == true end,
    GetQuestObjectives = function(q) return W.log[q] and W.log[q].objectives or {} end,
}
local function countEntries()
    listed = {}
    for q in pairs(W.log) do
        if q % 3 ~= 0 or not W.closed then listed[#listed + 1] = q end -- a closed header hides some
    end
    local all = 0
    for _ in pairs(W.log) do all = all + 1 end
    return #listed, all
end
local function entryQuest(i) return listed[i] end
C_AddOns = { LoadAddOn = function(name) return W.load(name) end }
local loadAddOn = C_AddOns.LoadAddOn

local function copy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = copy(x) end
    return out
end

local function toc()
    local out = {}
    for line in io.lines(ROOT .. "/ForeverGuide.toc") do
        local file = line:gsub("\r$", ""):match("^(%w[^#]*%.lua)$")
        if file then out[#out + 1] = (file:gsub("\\", "/")) end
    end
    return out
end
local FILES = toc()
local REPLACED = { ["Model/Progress.lua"] = true, ["Model/Route.lua"] = true, ["Events.lua"] = true }
local LEFT_OUT = { ["Loader.lua"] = true, ["Game/State.lua"] = true }

local function fireOn(a, event, ...)
    for _, f in ipairs(a.frames) do
        if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
    end
end

-- One copy of the addon: the new one, or with the files of tests/reference/.
local function load(reference, saved)
    local a = { NS = {}, frames = {}, reference = reference }
    frames = a.frames
    ForeverGuideDB, ForeverGuideCharDB = {}, saved
    if reference then
        -- The commands were in Core and Events then.
        local commands = {}
        function a.NS.addCommand(name, fn) commands[name] = fn end
        a.run = function(input)
            local name, rest = input:match("^(%S+)%s*(.-)$")
            commands[name](rest)
        end
    end
    for _, file in ipairs(FILES) do
        if not (reference and LEFT_OUT[file]) then
            local path = reference and REPLACED[file] and (ROOT .. "/tests/reference/" .. file:match("[^/]+$")) or (ROOT .. "/" .. file)
            assert(loadfile(path))("ForeverGuide", a.NS)
        end
    end
    -- Phase 5 decides start and first position from evidence, on purpose; the reference knows race and level only.
    -- Without markers it stays out of it, so this still compares Progress, rule by rule.
    a.NS.data.markers = nil
    local Modules = dofile(ROOT .. "/tests/modules.lua")(ROOT, a.NS.data)
    if reference then
        a.NS.Loader = { part = function() end } -- its commands are in its own Events.lua
        for _, n in ipairs(Modules.names) do Modules.load("ForeverGuide_" .. n) end
        a.NS.data.quests = W.quests or Modules.quests(a.NS.packs)
        W.quests = a.NS.data.quests
    else
        W.load = function(name)
            ForeverGuideNS = a.NS
            return Modules.load(name)
        end
        if W.mode == "all" then Modules.loadAll() end
    end
    fireOn(a, "ADDON_LOADED", "ForeverGuide")
    return a
end

local ref, new
local function fire(event, ...)
    fireOn(ref, event, ...)
    fireOn(new, event, ...)
end

local function wait(s)
    local stop = W.now + s
    while true do
        local best
        for i, t in ipairs(W.timers) do
            if t.at <= stop and (not best or t.at < W.timers[best].at) then best = i end
        end
        if not best then break end
        local t = table.remove(W.timers, best)
        W.now = t.at
        t.fn()
    end
    W.now = stop
end

local relog
local function settle()
    wait(0.3)
    -- A guide still on its way, one that has to come back with a /reload, a late preload.
    for _ = 1, 3 do
        if new.NS.Progress.loading() then wait(2.5) end
        if new.NS.Loader.reloadFor then relog() end
    end
end

local function login(refSaved, newSaved)
    W.timers = {}
    C_AddOns.LoadAddOn = W.mode == "demand" and loadAddOn or nil
    C_QuestLog.GetNumQuestLogEntries = W.mode == "demand" and countEntries or nil
    C_QuestLog.GetQuestIDForLogIndex = W.mode == "demand" and entryQuest or nil
    ref, new = load(true, refSaved), load(false, newSaved)
    fire("PLAYER_ENTERING_WORLD")
    fire("QUEST_LOG_UPDATE")
    settle()
end
relog = function() login(copy(ref.NS.char), copy(new.NS.char)) end

local function cmd(s)
    ref.run(s)
    new.NS.runCommand(s)
end

-- Text of a task, without the table it is in.
local function name(t) return t and (t[1] .. "#" .. t[2]) or "nothing" end

local function ticks(char)
    local out = {}
    for step, list in pairs(char.ticks) do
        for idx, o in pairs(list) do out[#out + 1] = step .. "#" .. idx .. "=" .. tostring(o.done) .. ":" .. o.sig end
    end
    table.sort(out)
    return table.concat(out, " ")
end

local function keys(t)
    local out = {}
    for k in pairs(t) do out[#out + 1] = tostring(k) end
    table.sort(out)
    return table.concat(out, " ")
end

local compared = 0
local function difference(deep)
    local a, b = ref.NS.Progress, new.NS.Progress
    local ra, rb = a.route(), b.route()
    local function cursor(char)
        local c = char.cursor or {}
        return table.concat({ tostring(c.pack), tostring(c.step), tostring(c.idx), tostring(c.finished) }, " ")
    end
    local pairsOf = {
        { "guide", ra and ra.id, rb and rb.id }, { "current", name(a.current()), name(b.current()) },
        { "cursor", cursor(ref.NS.char), cursor(new.NS.char) }, { "finished", a.finished(), b.finished() },
        { "ticks", ticks(ref.NS.char), ticks(new.NS.char) }, { "abandoned", keys(ref.NS.char.abandoned), keys(new.NS.char.abandoned) },
        { "reaccept", ref.NS.char.reaccept, new.NS.char.reaccept }, { "joined", ref.NS.char.joinedLevel, new.NS.char.joinedLevel },
    }
    for _, p in ipairs(pairsOf) do
        if p[2] ~= p[3] then return p[1] .. ": reference " .. tostring(p[2]) .. " / addon " .. tostring(p[3]) end
    end
    if not ra then return nil end
    if #ra.tasks ~= #rb.tasks then return "tasks: " .. #ra.tasks .. " / " .. #rb.tasks end
    for i, t in ipairs(ra.tasks) do
        compared = compared + 1
        local sa, sb = a.status(t), b.status(rb.tasks[i])
        if sa ~= sb then return "status of " .. name(t) .. ": reference " .. sa .. " / addon " .. sb end
    end
    local ba, bb = {}, {}
    for _, x in ipairs(a.behind()) do ba[#ba + 1] = name(x.task) .. tostring(x.abandoned) end
    for _, x in ipairs(b.behind()) do bb[#bb + 1] = name(x.task) .. tostring(x.abandoned) end
    ba, bb = table.concat(ba, " "), table.concat(bb, " ")
    if ba ~= bb then return "behind: reference " .. ba .. " / addon " .. bb end
    if deep then
        local last
        for _, t in ipairs(ra.tasks) do
            if t[1] ~= last then
                last = t[1]
                if a.stepDone(last) ~= b.stepDone(last) then return "stepDone " .. last .. ": reference " .. tostring(a.stepDone(last)) end
            end
        end
    end
    return nil
end

local failures = 0
local function report(ok, text)
    io.write(ok and "PASS " or "FAIL ", text, "\n")
    if not ok then failures = failures + 1 end
end

local function world(opts)
    W = { timers = {}, now = 0, done = {}, log = {}, nodes = {}, race = "Orc", class = "Warrior", level = 1, xp = 0,
        bind = "Valley of Trials", mode = "demand", quests = W and W.quests }
    for k, v in pairs(opts) do W[k] = v end
end

local function levelTo(n)
    if n <= W.level then return end
    W.level, W.xp = n, 0
    fire("PLAYER_LEVEL_UP", n)
end

local function learnFlight(place)
    W.nodes[#W.nodes + 1] = { name = place .. ", Somewhere", state = 1 }
    fire("TAXIMAP_OPENED")
    fire("TAXIMAP_CLOSED")
end

local function bindTo(place)
    W.bind = place
    fire("HEARTHSTONE_BOUND")
end

-- The player does what a task asks, with the events the client sends.
local function play(t)
    for _, a in ipairs(t[7]) do
        local k = a[1]
        if k == "A" then
            if not W.done[a[2]] then
                W.log[a[2]] = { objectives = { { finished = false, numFulfilled = 0, numRequired = 3 } } }
                fire("QUEST_ACCEPTED", a[2])
            end
        elseif k == "C" or (k == "I" and a[4]) then
            local q = k == "C" and a[2] or a[4]
            if not W.done[q] then
                if not W.log[q] then
                    W.log[q] = { objectives = {} }
                    fire("QUEST_ACCEPTED", q)
                end
                W.log[q].ready = true
            end
        elseif k == "T" then
            W.log[a[2]], W.done[a[2]] = nil, true
            fire("QUEST_REMOVED", a[2])
            fire("QUEST_TURNED_IN", a[2])
        elseif k == "X" then
            levelTo(a[2])
            W.xp = 1000000
            fire("PLAYER_XP_UPDATE", "player")
        elseif k == "H" and a[2] then
            bindTo(a[2])
        elseif k == "F" and a[2] then
            learnFlight(a[2])
        end
    end
    fire("QUEST_LOG_UPDATE")
end

-- The 1-40 simulation ------------------------------------------------------------------

local function simulate(race, class, dungeons, mode)
    world({ race = race, class = class, mode = mode })
    login({ dungeons = dungeons }, { dungeons = dungeons })
    local rounds, lastTask, bad = 0, nil, difference(true)
    while not bad and ref.NS.Progress.current() and rounds < 4000 do
        rounds = rounds + 1
        local t = ref.NS.Progress.current()
        if t[11] then levelTo(math.floor(t[11])) end
        if t == lastTask then cmd("done") else play(t) end
        lastTask = t
        settle()
        bad = difference(rounds % 10 == 0)
        if rounds % 97 == 0 then relog() lastTask = nil end
        if bad then bad = "round " .. rounds .. ", " .. name(t) .. ": " .. bad end
    end
    report(not bad and ref.NS.Progress.finished(), string.format("1-40 %s %s%s, %s: %d rounds agree%s", race, class,
        dungeons and " with dungeons" or "", mode, rounds, bad and " until " .. bad or ""))
end

for i, case in ipairs({ { "Orc", "Warrior" }, { "Tauren", "Druid" }, { "Undead", "Mage" }, { "Skyborne", "Shaman" } }) do
    for k, dungeons in ipairs({ false, true }) do
        -- Both ways of loading, each with every start and with and without dungeons over the two.
        if not QUICK or i == 1 then
            simulate(case[1], case[2], dungeons, (i + k) % 2 == 0 and "demand" or "all")
            if not QUICK then simulate(case[1], case[2], dungeons, (i + k) % 2 == 0 and "all" or "demand") end
        end
    end
end

-- Random sequences -----------------------------------------------------------------------

local seed
local function rnd(n)
    seed = (seed * 16807) % 2147483647
    return seed % n + 1
end

local function randomTask()
    local route = ref.NS.Progress.route()
    if not route or #route.tasks == 0 then return nil end
    local n = #route.tasks
    if rnd(3) > 1 then
        -- Mostly near the player.
        local at = 1
        for i, t in ipairs(route.tasks) do if t == ref.NS.Progress.current() then at = i end end
        return route.tasks[math.max(1, math.min(n, at + rnd(9) - 4))]
    end
    return route.tasks[rnd(n)]
end

local function anyQuest(want)
    for _ = 1, 12 do
        local t = randomTask()
        for _, a in ipairs(t and t[7] or {}) do
            local q = (a[1] == "A" or a[1] == "T" or a[1] == "C") and a[2] or (a[1] == "I" and a[4]) or nil
            if q and want(q) then
                -- Sometimes the other quest of a pair instead.
                local m = W.quests[q]
                if m and rnd(4) == 1 then
                    local other = m[7] or (m[6] and m[6][1]) or (m[4] and m[4][1])
                    if other and want(other) then return other end
                end
                return q
            end
        end
    end
end
local function inLog(q) return W.log[q] ~= nil end
local function newQuest(q) return not W.log[q] and (not W.done[q] or rnd(20) == 1) end

local function objectives()
    local out = {}
    for i = 1, rnd(4) - 1 do out[i] = { finished = false, numFulfilled = 0, numRequired = rnd(5) } end
    return out
end

local function rowIn(a, t)
    for _, row in ipairs(a.NS.Progress.route().tasks) do
        if row[1] == t[1] and row[2] == t[2] then return row end
    end
end

local OPS = {
    accept = function()
        local q = anyQuest(newQuest)
        if not q then return end
        W.log[q] = { objectives = objectives() }
        if rnd(3) > 1 then fire("QUEST_ACCEPTED", q) end -- the event may be missing
        fire("QUEST_LOG_UPDATE")
    end,
    progress = function()
        local q = anyQuest(inLog)
        if not q then return end
        for _, o in ipairs(W.log[q].objectives) do
            if rnd(2) == 1 then
                o.numFulfilled = math.min(o.numRequired, o.numFulfilled + rnd(3))
                o.finished = rnd(2) == 1 and o.numFulfilled == o.numRequired
            end
        end
        fire("UNIT_QUEST_LOG_CHANGED", "player")
        fire("QUEST_LOG_UPDATE")
    end,
    ready = function()
        local q = anyQuest(inLog)
        if not q then return end
        W.log[q].ready = rnd(8) > 1 or nil
        fire("QUEST_LOG_UPDATE")
    end,
    turnin = function()
        local q = anyQuest(inLog)
        if not q then return end
        local late, how = rnd(3) == 1, rnd(4)
        W.log[q] = nil
        if not late then W.done[q] = true end
        if how > 2 then fire("QUEST_REMOVED", q) end
        if how % 2 == 1 then fire("QUEST_TURNED_IN", q) end
        fire("QUEST_LOG_UPDATE")
        if late then
            wait(rnd(20))
            W.done[q] = true
            fire("QUEST_LOG_UPDATE")
        end
    end,
    abandon = function()
        local q = anyQuest(inLog)
        if not q then return end
        W.log[q] = nil
        fire("QUEST_REMOVED", q)
        fire("QUEST_LOG_UPDATE")
        if rnd(2) == 1 then wait(rnd(70)) end
    end,
    instant = function() -- accepted and handed in at once, never seen in the log
        local q = anyQuest(newQuest)
        if not q then return end
        W.done[q] = true
        fire("QUEST_TURNED_IN", q)
        fire("QUEST_LOG_UPDATE")
    end,
    pair = function() -- the other quest of a pair, or the one a breadcrumb leads to
        local route = ref.NS.Progress.route()
        local pairsHere = {}
        for _, t in ipairs(route and route.tasks or {}) do
            for _, a in ipairs(t[7]) do
                local m = (a[1] == "A" or a[1] == "T") and W.quests[a[2]]
                if m and (m[6] or m[7]) then pairsHere[#pairsHere + 1] = m[6] and m[6][rnd(#m[6])] or m[7] end
            end
        end
        local q = pairsHere[1] and pairsHere[rnd(#pairsHere)]
        if not q then return end
        if W.log[q] then
            W.log[q] = nil
        elseif rnd(3) == 1 then
            W.done[q] = true
            fire("QUEST_TURNED_IN", q)
        else
            W.log[q] = { objectives = objectives() }
        end
        fire("QUEST_LOG_UPDATE")
    end,
    play = function()
        local t = ref.NS.Progress.current()
        if t then play(t) end
    end,
    level = function()
        if W.level < 45 then levelTo(W.level + 1) end
    end,
    xp = function()
        W.xp = W.xp + rnd(3000)
        fire("PLAYER_XP_UPDATE", "player")
        fire("QUEST_LOG_UPDATE")
    end,
    bind = function()
        local t = randomTask()
        for _, a in ipairs(t and t[7] or {}) do
            if a[1] == "H" and a[2] then bindTo(a[2]) end
            if a[1] == "F" and a[2] then learnFlight(a[2]) end
        end
    end,
    nothing = function()
        fire("QUEST_LOG_UPDATE")
        fire("UNIT_QUEST_LOG_CHANGED", "party1")
        wait(rnd(3))
    end,
    header = function()
        W.closed = not W.closed
        fire("QUEST_LOG_UPDATE")
    end,
    done = function() cmd("done") end,
    undo = function() cmd("undo") end,
    skip = function() cmd("skip") end,
    tick = function()
        local t = randomTask()
        if not t or not new.NS.Progress.route() then return end
        local done = ({ true, false })[rnd(3)]
        ref.NS.Progress.tick(rowIn(ref, t), done)
        new.NS.Progress.tick(rowIn(new, t), done)
    end,
    zone = function() fire("PLAYER_ENTERING_WORLD") end,
    relog = function() relog() end,
    jump = function() cmd("level " .. rnd(40)) end,
    start = function() cmd("start " .. ({ "durotar", "mulgore", "tirisfal", "zephras", "auto" })[rnd(5)]) end,
    dungeons = function() cmd("dungeons " .. ({ "on", "off" })[rnd(2)]) end,
    burst = function()
        for _ = 1, rnd(6) do
            local q = anyQuest(newQuest)
            if q then
                W.log[q] = { objectives = objectives() }
                fire("QUEST_ACCEPTED", q)
            end
        end
        fire("QUEST_LOG_UPDATE")
    end,
}
local BAG = {}
for op, weight in pairs({ accept = 12, progress = 12, ready = 10, turnin = 12, abandon = 5, instant = 3, pair = 8, play = 16, level = 3, xp = 3,
    bind = 3, nothing = 3, header = 2, done = 6, undo = 3, skip = 4, tick = 5, zone = 2, relog = 4, jump = 1, start = 1, dungeons = 1, burst = 2 }) do
    for _ = 1, weight do BAG[#BAG + 1] = op end
end
table.sort(BAG)

local RACES = { { "Orc", "Warrior" }, { "Troll", "Shaman" }, { "Tauren", "Druid" }, { "Scourge", "Mage" }, { "Skyborne", "Hunter" } }
local LENGTH = 120
local badSeeds, ops = 0, 0
for s = SEED, SEED + SEQUENCES - 1 do
    seed = s * 7919 + 13
    for _ = 1, 5 do rnd(10) end
    local who = RACES[rnd(#RACES)]
    local saved = { dungeons = rnd(2) == 1, joinedLevel = rnd(2) == 1 and 1 or nil }
    world({ race = who[1], class = who[2], level = rnd(40), mode = rnd(2) == 1 and "demand" or "all", closed = rnd(2) == 1 })
    if rnd(2) == 1 then saved.flights = { ["Orgrimmar, Durotar"] = true } end
    login(copy(saved), copy(saved))
    local bad = difference(true)
    local trail = { who[1] .. " " .. who[2] .. " level " .. W.level .. " " .. W.mode }
    for n = 1, LENGTH do
        if bad then break end
        local op = BAG[rnd(#BAG)]
        trail[#trail + 1] = op
        ops = ops + 1
        OPS[op]()
        settle()
        bad = difference(n % 10 == 0)
    end
    if bad then
        badSeeds = badSeeds + 1
        io.write("DIFF seed ", s, " after ", table.concat(trail, " "), "\n     ", bad, "\n")
    end
end
report(badSeeds == 0, SEQUENCES .. " random sequences agree (" .. ops .. " actions)")
io.write("INFO ", compared, " task states compared\n")

io.write(failures == 0 and "OK\n" or ("FAILED " .. failures .. "\n"))
os.exit(failures == 0 and 0 or 1)
