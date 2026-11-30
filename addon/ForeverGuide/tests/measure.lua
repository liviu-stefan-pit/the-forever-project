-- Memory and recompute numbers for docs/FOREVER_GUIDE_ADDON_PLAN.md §9, on a mocked client.
--
--   lua5.1 addon/ForeverGuide/tests/measure.lua
--
-- Desktop Lua: the game is slower and its API calls cost more. Not a test.

local here = (arg and arg[0] or ""):match("^(.*)[/\\]") or "."
local ROOT = here .. "/.."

local frame = setmetatable({ scripts = {} }, { __index = function() return function() end end })
frame.SetScript = function(self, name, fn) self.scripts[name] = fn end
CreateFrame = function() return frame end
SlashCmdList = {}
local done, log, calls, level = {}, {}, 0, 1
UnitRace = function() return "Orc", "Orc", 2 end
UnitClass = function() return "Warrior", "WARRIOR", 1 end
UnitLevel = function() return level end
UnitXP = function() return 0 end
GetBindLocation = function() return "Nowhere" end
local function counted(fn) return function(q) calls = calls + 1 return fn(q) end end
C_QuestLog = {
    IsQuestFlaggedCompleted = counted(function(q) return done[q] == true end),
    GetLogIndexForQuestID = counted(function(q) return log[q] and 1 or nil end),
    ReadyForTurnIn = counted(function() return false end),
    GetQuestObjectives = counted(function() return {} end),
}

local function kb()
    collectgarbage("collect")
    collectgarbage("collect")
    return collectgarbage("count")
end

local NS, order = {}, {}
local base, data = kb(), 0
for line in io.lines(ROOT .. "/ForeverGuide.toc") do
    local file = line:gsub("\r$", ""):match("^([%w][^#]*%.lua)$")
    if file then
        file = file:gsub("\\", "/")
        local before = kb()
        assert(loadfile(ROOT .. "/" .. file))("ForeverGuide", NS)
        local grew = kb() - before
        if file:match("^Data/") then data = data + grew end
        if file == "Data/Index.lua" then print(string.format("Index.lua %.0f KB", grew)) end
    end
end
print(string.format("addon loaded, no guide built: %.0f KB, data %.0f KB of it", kb() - base, data))
for _, id in ipairs(NS.data.order) do order[#order + 1] = id end

for _, id in ipairs(order) do
    local builder = NS.packs[id]
    local before = kb()
    local start = os.clock()
    local n = 20
    for _ = 1, n do builder() end
    local ms = (os.clock() - start) * 1000 / n
    before = kb()
    local pack = builder()
    local built = kb() - before
    NS.packs[id], builder = nil, nil
    local freed = before + built - kb()
    local noteFn, notes = NS.notes[id], 0
    if noteFn then
        before = kb()
        local builtNotes = noteFn()
        notes = kb() - before
        builtNotes = nil
    end
    print(string.format("%-48s built %4.0f KB  its function %4.0f KB  notes built %3.0f KB  build %.2f ms  %d tasks",
        id, built, freed, notes, ms, #pack.tasks))
    local keep = pack
    NS.packs[id] = function() return keep end
end

ForeverGuideDB, ForeverGuideCharDB = nil, nil
frame.scripts.OnEvent(frame, "ADDON_LOADED", "ForeverGuide")
local P = NS.Progress
for _, id in ipairs({ "durotar-1-12", "barrens-12-20", "horde-20-40-05-desolace" }) do
    local route = NS.Route.build(id, NS.Route.character(), false)
    NS.char.cursor = { pack = id, step = route.tasks[1][1], idx = 1 }
    NS.char.ticks = {}
    P.configure()
    P.ready = true
    P.recompute(true)
    local function time(change)
        local n = 300
        local start = os.clock()
        for i = 1, n do
            if change then change(i) end
            P.recompute()
        end
        local ms = (os.clock() - start) * 1000 / n
        collectgarbage("collect")
        collectgarbage("stop")
        local before = collectgarbage("count")
        calls = 0
        if change then change(n + 1) end
        P.recompute()
        local garbage = collectgarbage("count") - before
        collectgarbage("restart")
        return ms, garbage, calls
    end
    local ms, garbage, n = time(nil)
    print(string.format("%-28s unchanged %.2f ms  %.1f KB garbage  %d client calls  (%d visible tasks)", id, ms, garbage, n, #route.tasks))
    local q
    for _, t in ipairs(route.tasks) do
        for _, a in ipairs(t[7]) do if a[1] == "T" then q = a[2] end end
    end
    ms, garbage, n = time(function(i) log[q] = i % 2 == 0 and {} or nil end)
    print(string.format("%-28s changed   %.2f ms  %.1f KB garbage  %d client calls", id, ms, garbage, n))
end
local active, after = P.route().id, 0
for id in pairs(NS.packs) do if id ~= active then NS.packs[id] = nil end end
for id in pairs(NS.notes) do NS.notes[id] = nil end
after = kb() - base
print(string.format("core + index + %s, every other guide dropped: %.0f KB", active, after))
