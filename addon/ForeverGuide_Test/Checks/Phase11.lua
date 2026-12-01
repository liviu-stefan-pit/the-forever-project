-- Counters, the trainer and the action bars (plan phase 11): what the mock client cannot tell.

local _, T = ...
local safe, call = T.safe, T.call

local function level()
    local l = safe(UnitLevel, "player")
    return T.num(l) and l or 0
end
local function horde() return safe(UnitFactionGroup, "player") ~= "Alliance" end
local function newOrc() return horde() and select(2, safe(UnitRace, "player")) == "Orc" and level() <= 5 end

local function trained()
    local NS = T.guide()
    local v = NS and NS.char and NS.char.trained
    return type(v) == "table" and v or nil
end

T.add({ id = "p11.api", phase = "11", title = "Calls of the trainer and the bars", auto = true, measure = function()
    local missing = {}
    for _, path in ipairs({ "GetActionInfo", "PlaceAction", "ClearCursor", "GetCursorInfo", "GetActionBarPage", "GetBonusBarOffset", "GetActionBarToggles",
        "C_Spell.PickupSpell", "C_SpellBook.GetNumSpellBookSkillLines", "C_SpellBook.GetSpellBookSkillLineInfo", "C_SpellBook.GetSpellBookItemInfo",
        "GetNumTrainerServices", "GetTrainerServiceInfo", "GetTrainerServiceTypeFilter", "C_Trainer.GetTrainerType", "C_Item.GetItemCount", "UnitXPMax" }) do
        if type(T.lookup(path)) ~= "function" then missing[#missing + 1] = path end
    end
    local line = call("C_SpellBook.GetSpellBookSkillLineInfo", 1)
    local spell = type(line) == "table" and T.num(line.itemIndexOffset) and call("C_SpellBook.GetSpellBookItemInfo", line.itemIndexOffset + 1, 0)
    return #missing == 0, { missing = missing, closed = T.eventValid("TRAINER_CLOSED"), show = T.eventValid("TRAINER_SHOW"),
        line = line, spell = spell }
end })

T.add({
    id = "p11.count", phase = "11", title = "The counters", text = "Kill what the guide asks for.", ask = "Did the number go up with each kill?",
    fit = newOrc, who = "a new Orc",
    measure = function()
        local NS = T.guide()
        local UI = NS and NS.UI
        local seen = {}
        for k, g in ipairs(UI and UI.goals or {}) do
            local name, got, want = UI.goal(g)
            seen[k] = { name = name, got = got, want = want, shown = g.meter and g.meter.count:GetText() }
        end
        if not seen[1] then return nil, nil, "Waiting for a task with something to kill or collect." end
        if not seen[1].got or seen[1].got < 2 then return nil, nil, "Waiting for two kills." end
        return true, seen
    end,
})
T.add({
    id = "p11.train", phase = "11", title = "The trainer", text = "Open the training list and close it.", ask = "Did the training task tick?",
    fit = newOrc, who = "a new Orc",
    measure = function(env)
        local v = trained()
        if not env.mem.n then env.mem.n = v and v.n or 0 end
        if not v or (v.n == env.mem.n and env.mem.n == 0) then return nil, nil, "Waiting for you to open and close the training list." end
        local NS = T.guide()
        return true, { level = v.level, stop = v.stop, next = v.next, n = v.n, learned = NS.learned and { ranks = #NS.learned.ranks, spells = #NS.learned.spells } }
    end,
})
T.add({
    id = "p11.bars", phase = "11", title = "A new ability", text = "Put on bar.", ask = "Is the ability on your bar?",
    fit = newOrc, who = "a new Orc",
    measure = function()
        local slots = {}
        for k = 1, 12 do
            local kind, id = call("GetActionInfo", k)
            slots[k] = tostring(kind) .. " " .. tostring(id)
        end
        return true, slots
    end,
})
T.add({
    id = "p11.rank", phase = "11", title = "A higher rank", text = "Learn a higher rank.", ask = "Did the new rank take the old one's place?",
    fit = function() return horde() and level() >= 12 and level() < 50 end, who = "a Horde character of level 12 to 49",
    measure = function()
        local NS, v = T.guide(), trained()
        if not v then return nil, nil, "Waiting for a visit to your class trainer." end
        local N = NS.learned
        return true, { visit = v, done = N and N.done, left = N and N.ranks }
    end,
})
