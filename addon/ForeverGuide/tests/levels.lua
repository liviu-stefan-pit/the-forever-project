-- What guideForLevel of ForeverGuide_Suggest answers, for web/scripts/addon-conformance.test.ts:
--
--   lua5.1 levels.lua <addon folder> <data folder>
--
-- Prints "start|level|guide" for every start and level 1-60.

local ADDON, DATA = arg[1], arg[2]
local NS = {}
CreateFrame = function()
    return setmetatable({}, { __index = function() return function() end end })
end
SlashCmdList = {}
assert(loadfile(ADDON .. "/Core.lua"))("ForeverGuide", NS)
assert(loadfile(DATA .. "/Index.lua"))("ForeverGuide", NS)
for _, file in ipairs({ "Game/State", "Loader", "Model/Route", "Model/Places", "Model/Progress" }) do
    assert(loadfile(ADDON .. "/" .. file .. ".lua"))("ForeverGuide", NS)
end
NS.compiling = true
assert(loadfile(ADDON .. "/../ForeverGuide_Suggest/Suggest.lua"))("ForeverGuide_Suggest", {})
for _, withSim in ipairs({ true, false }) do
    for start, chain in pairs(NS.data.chains) do
        for level = 1, 60 do print((withSim and "sim|" or "plain|") .. start .. "|" .. level .. "|" .. NS.Suggest.guideForLevel(chain, level)) end
    end
    NS.data.packs["durotar-1-12"][8], NS.data.packs["barrens-12-20"][8] = nil, nil
    NS.data.top = nil
end
