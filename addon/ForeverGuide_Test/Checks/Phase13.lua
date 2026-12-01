-- The card of what is done in one go (plan §7.2): what the mock client cannot tell, real yards and real counters.

local _, T = ...
local safe = T.safe

local function newOrc()
    local l = safe(UnitLevel, "player")
    return safe(UnitFactionGroup, "player") ~= "Alliance" and select(2, safe(UnitRace, "player")) == "Orc" and T.num(l) and l <= 5
end

T.add({
    id = "p13.card", phase = "13", title = "Several things in one card", text = "Follow the guide to a card with two or more things to kill or collect.",
    ask = "Are all of them on the card, each with its own number?",
    fit = newOrc, who = "a new Orc",
    measure = function()
        local NS = T.guide()
        local L = NS and NS.Planner
        local trip = L and L.trip and L.trip()
        if not trip or #trip < 2 then return nil, nil, "Waiting for a card with two or more things on it." end
        local out = { id = trip.id, others = trip.others, also = #trip.also }
        for k, m in ipairs(trip) do out[k] = { open = m.open, x = m.t[5], y = m.t[6] } end
        return true, out
    end,
})
