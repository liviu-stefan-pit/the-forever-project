-- Which steps the addon calls passed, for web/scripts/addon-conformance.test.ts:
--
--   lua5.1 passed.lua <addon folder> <data folder> <cases file>
--
-- A case line is start|level: an Orc Warrior who installs the addon at that level with an
-- empty quest history. Prints "start|level|guide=step ids" for every guide of the chain.

local ADDON, DATA, CASES = arg[1], arg[2], arg[3]

local frame = setmetatable({ scripts = {} }, { __index = function() return function() end end })
frame.SetScript = function(self, name, fn) self.scripts[name] = fn end
CreateFrame = function() return frame end
SlashCmdList = {}
local LEVEL = 1
UnitRace = function() return "Orc", "Orc", 2 end
UnitClass = function() return "Warrior", "WARRIOR", 1 end
UnitLevel = function() return LEVEL end
UnitXP = function() return 0 end
GetBindLocation = function() return "Nowhere" end
C_QuestLog = {
    IsQuestFlaggedCompleted = function() return false end,
    GetLogIndexForQuestID = function() return nil end,
    ReadyForTurnIn = function() return false end,
    GetQuestObjectives = function() return {} end,
}

-- The steps without quests of a guide that count as passed. Opens that guide.
local function passedSteps(NS, packId)
    local I, out, notPassed = NS.Progress.inner, {}, {}
    local pack = NS.packs[packId]()
    local _, char, _, _, dungeons = I.at()
    I.activate(NS.Progress.open(packId, pack, char, dungeons))
    local G = I.at()
    for i, t in ipairs(G.tasks) do
        if not I.isPassed(i) then notPassed[t[1]] = true end
    end
    for i, t in ipairs(G.tasks) do
        if t[2] == 1 and I.isPassed(i) and not notPassed[t[1]] and G.last[i] > 0 then out[#out + 1] = t[1] end
    end
    return out
end

for case in io.lines(CASES) do
    local start, level = case:gsub("\r$", ""):match("^([^|]+)|(%d+)$")
    LEVEL = tonumber(level)
    local first = { tostring(start), LEVEL }
    ForeverGuideDB, ForeverGuideCharDB = nil, { start = start }
    local NS = {}
    local function load(path) assert(loadfile(path))("ForeverGuide", NS) end
    load(ADDON .. "/Core.lua")
    load(ADDON .. "/ColdText.lua")
    load(DATA .. "/Index.lua")
    for _, id in ipairs(NS.data.order) do load(DATA .. "/" .. id .. ".lua") end
    load(ADDON .. "/Game/State.lua")
    load(ADDON .. "/Loader.lua")
    load(ADDON .. "/Model/Route.lua")
    load(ADDON .. "/Model/Places.lua")
    load(ADDON .. "/Model/Progress.lua")
    frame.scripts.OnEvent(frame, "ADDON_LOADED", "ForeverGuide")
    local P = NS.Progress
    for _, id in ipairs(NS.data.chains[start]) do
        -- Open the guide at its first task, whatever the addon would have picked.
        local route = NS.Route.build(id, NS.Route.character(), false)
        NS.char.cursor = { pack = id, step = route.tasks[1][1], idx = 1 }
        P.configure()
        P.ready = true
        NS.msg = function() end
        -- The cursor may move on to the next guide when everything in this one is passed.
        local passed = passedSteps(NS, id)
        print(first[1] .. "|" .. first[2] .. "|" .. id .. "=" .. table.concat(passed, " "))
    end
end
