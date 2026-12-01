-- What ForeverGuide shows, for web/scripts/addon-conformance.test.ts, which compares it with
-- what the site shows. Run by that test:
--
--   lua5.1 conformance.lua <addon folder> <data folder> <cases file> [full]
--
-- A case line is start|race|class|dungeons ("-" = unknown). For every case and guide, in
-- order, prints "case|guide|steps|hash" over the visible steps and their visible actions.
-- With "full" it prints the steps themselves: "S id", "A action" and "L text line" lines.

local ADDON, DATA, CASES, FULL = arg[1], arg[2], arg[3], arg[4] == "full"

local NS = {}
CreateFrame = function()
    return setmetatable({}, { __index = function() return function() end end })
end
SlashCmdList = {}
local function load(path) assert(loadfile(path))("ForeverGuide", NS) end
load(ADDON .. "/Core.lua")
load(ADDON .. "/ColdText.lua")
load(ADDON .. "/Model/Route.lua")
load(DATA .. "/Index.lua")
for _, id in ipairs(NS.data.order) do load(DATA .. "/" .. id .. ".lua") end

local Route, T = NS.Route, NS.Route.T

-- 31-multiplier string hash, the same in the test. No bit operations in Lua 5.1.
local function hash(h, s)
    for i = 1, #s do h = (h * 31 + s:byte(i)) % 2147483648 end
    return h
end

local function value(s)
    if s == "-" then return nil end
    return s
end

local line = 0
for case in io.lines(CASES) do
    case = case:gsub("\r$", "")
    line = line + 1
    local start, race, class, dungeons = case:match("^([^|]+)|([^|]+)|([^|]+)|([^|]+)$")
    local char = { start = value(start), race = value(race), class = value(class) }
    for _, id in ipairs(NS.data.order) do
        local route = Route.build(id, char, dungeons == "on")
        local out, step, steps = {}, nil, 0
        for _, t in ipairs(route.tasks) do
            if t[T.STEP] ~= step then
                step = t[T.STEP]
                steps = steps + 1
                out[#out + 1] = "S " .. step
                local head = route.steps[step]
                if FULL and head then
                    for _, text in ipairs({ Route.text(head.heading, char) or "", Route.text(head.notes, char) or "" }) do
                        for l in text:gmatch("[^\n]+") do out[#out + 1] = "L " .. l end
                    end
                end
            end
            -- Class training is a task of its own here (build-addon-data.ts): left out on both sides.
            local l = t[T.ACTIONS][1]
            local split = l and l[1] == "L" and l[3]
            for _, a in ipairs(l and l[1] == "L" and {} or t[T.ACTIONS]) do
                local parts = {}
                for i, v in ipairs(a) do parts[i] = tostring(v) end
                out[#out + 1] = "A " .. table.concat(parts, " ")
            end
            if FULL and not split then
                for l in t[T.TEXT]:gmatch("[^\n]+") do out[#out + 1] = "L " .. l end
            end
        end
        if FULL then
            print("# " .. line .. "|" .. id)
            for _, l in ipairs(out) do print(l) end
        else
            local h = 0
            for _, l in ipairs(out) do h = hash(h, l .. "\n") end
            print(line .. "|" .. id .. "|" .. steps .. "|" .. string.format("%d", h))
        end
    end
end
