-- The first minutes of a new character (plan §13.1): what the guide does with a quest.

local _, T = ...
local safe = T.safe

local function level()
    local l = safe(UnitLevel, "player")
    return T.num(l) and l or 0
end
local function new() return safe(UnitFactionGroup, "player") ~= "Alliance" and level() <= 5 end
local WHO = "a new Horde character"
local QUEST = 4641 -- Your Place In The World

local function route()
    local NS = T.guide()
    local P = NS and NS.Progress
    if not P or not P.ready or not P.route() then return nil, "Waiting for the guide. Give it a few seconds." end
    return P.route(), P
end
local function state()
    local r, P = route()
    local t = r and P.current()
    return { guide = r and r.id, step = t and t[1], text = t and t[8],
        logged = T.call("C_QuestLog.GetLogIndexForQuestID", QUEST), done = T.call("C_QuestLog.IsQuestFlaggedCompleted", QUEST) }
end
local function inLog()
    local i = T.call("C_QuestLog.GetLogIndexForQuestID", QUEST)
    return T.num(i) and i > 0
end
-- The guide wants the player to accept it.
local function asked()
    local _, P = route()
    local L = T.guide() and T.guide().Planner
    local t = L and L.current and L.current() or P and P.current and P.current()
    for _, a in ipairs(t and t[7] or {}) do
        if a[1] == "A" and a[2] == QUEST then return true end
    end
    return false
end

T.add({
    id = "p9.first", phase = "9", title = "The first look", text = "Look at the guide's window.", ask = "Does it fit?",
    fit = function() return new() and select(2, safe(UnitRace, "player")) == "Orc" end, who = "a new Orc",
    measure = function()
        local r, why = route()
        if not r then return nil, nil, why end
        return r.id == "durotar-1-12", state()
    end,
})
T.add({
    id = "p9.accept", phase = "9", title = "Taking a quest", text = "Accept the quest.", ask = "Did it go on?",
    fit = function() return new() and select(2, safe(UnitRace, "player")) == "Orc" end, who = "a new Orc",
    measure = function(env)
        if not inLog() then return nil, nil, "Waiting for you to accept the quest." end
        env.mem.n = (env.mem.n or 0) + 1
        if asked() and env.mem.n < 20 then return nil, nil, "Waiting for the guide." end
        return not asked(), state()
    end,
})
T.add({
    id = "p9.abandon", phase = "9", title = "Abandoning it", text = "Abandon the quest.", ask = "Does the guide ask for it again?",
    fit = function() return new() and select(2, safe(UnitRace, "player")) == "Orc" end, who = "a new Orc",
    measure = function(env)
        if inLog() then return nil, nil, "Waiting for you to abandon the quest." end
        env.mem.n = (env.mem.n or 0) + 1
        if not asked() and env.mem.n < 180 then return nil, nil, "The guide makes sure that it was not handed in. That takes about a minute." end
        return asked(), state()
    end,
})
T.add({
    id = "p9.again", phase = "9", title = "Taking it again", text = "Accept the quest again.", ask = "Is the guide on the next task?",
    fit = function() return new() and select(2, safe(UnitRace, "player")) == "Orc" end, who = "a new Orc",
    measure = function(env)
        if not inLog() then return nil, nil, "Waiting for you to accept the quest." end
        env.mem.n = (env.mem.n or 0) + 1
        if asked() and env.mem.n < 20 then return nil, nil, "Waiting for the guide." end
        return not asked(), state()
    end,
})
T.add({
    id = "p9.level", phase = "9", title = "The first levels", text = "Play to level 3.", ask = "Did every step tick?",
    fit = function() return new() and select(2, safe(UnitRace, "player")) == "Orc" end, who = "a new Orc",
    measure = function()
        if level() < 3 then return nil, nil, "Level " .. level() .. " of 3." end
        return true, state()
    end,
})
T.add({
    id = "p9.race", phase = "9", title = "The right start", text = "Look at the guide's window.", ask = "Is it right?",
    fit = function() return new() and select(2, safe(UnitRace, "player")) ~= "Orc" end, who = "a new Tauren, Undead, Troll or Skyborne", each = true,
    measure = function()
        local r, why = route()
        if not r then return nil, nil, why end
        local NS = T.guide()
        return r.id == NS.data.starts[NS.Route.character().race or ""], state()
    end,
})
