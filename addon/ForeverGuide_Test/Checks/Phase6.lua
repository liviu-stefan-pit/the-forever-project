-- Navigation (plan §6): map sizes, positions, where the arrow points. Every check gives the arrow back as it was.

local _, T = ...
local safe, num, call = T.safe, T.num, T.call

local function horde()
    return safe(UnitFactionGroup, "player") ~= "Alliance"
end

-- The guide's navigation, loaded when it is not yet; nil and why not.
local function nav()
    local NS = T.guide()
    if not NS or not NS.Loader or not NS.State.position then return nil end
    if not NS.Arrow then NS.Loader.part("Nav") end
    return NS.Arrow and NS or nil
end

local function auto(id, title, measure)
    T.add({ id = id, phase = "6", title = title, auto = true, measure = function()
        local NS = nav()
        if not NS then return "fail", { why = "ForeverGuide_Nav is not loaded" } end
        return measure(NS)
    end })
end

auto("p6.api", "Calls of the arrow", function(NS)
    local out, missing = {}, {}
    for _, path in ipairs({ "UnitPosition", "GetPlayerFacing", "UnitOnTaxi", "IsInInstance", "UnitIsDeadOrGhost", "CreateVector2D",
        "C_Map.GetMapWorldSize", "C_Map.GetWorldPosFromMapPos", "C_Map.GetMapInfo", "C_Timer.After", "math.atan2" }) do
        if type(T.lookup(path)) ~= "function" then missing[#missing + 1] = path end
    end
    for _, e in ipairs({ "PLAYER_CONTROL_LOST", "PLAYER_CONTROL_GAINED", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA",
        "PLAYER_REGEN_ENABLED" }) do
        if not T.eventValid(e) then missing[#missing + 1] = e end
    end
    local f = T.frame
    local tex, str = f:CreateTexture(), f:CreateFontString()
    for name, owner in pairs({ SetRotation = tex, SetVertexColor = tex, SetFormattedText = str }) do
        if type(owner[name]) ~= "function" then missing[#missing + 1] = name end
    end
    out.missing = table.concat(missing, " ")
    out.continent = T.lookup("Enum.UIMapType.Continent")
    out.north, out.west, out.instance = NS.State.position()
    out.facing = NS.State.facing()
    return #missing == 0, out
end)

-- Every map of the guides, as the guide itself caches it.
local MAPS = { 1411, 1412, 1413, 1416, 1417, 1420, 1421, 1424, 1434, 1435, 1437, 1440, 1441, 1442, 1443, 1445, 1450, 1454, 1456, 1458,
    2521, 2548 }
auto("p6.rects", "Every map of the guides has a place in the world", function(NS)
    local out, bad = {}, {}
    for _, id in ipairs(MAPS) do
        local r = NS.Geo.rect(id, true)
        local info = call("C_Map.GetMapInfo", id)
        local name = type(info) == "table" and not T.isSecret(info.name) and tostring(info.name) or "?"
        if r then
            out["m" .. id] = string.format("%s inst %d top %.2f left %.2f %.2f x %.2f type %s", name, r[5], r[1], r[2], r[3], r[4],
                tostring(type(info) == "table" and info.mapType))
        else
            bad[#bad + 1] = tostring(id)
        end
    end
    out.bad = #bad > 0 and table.concat(bad, " ") or nil
    return #bad == 0, out
end)

-- §6.1 and the cross-check of §6.3, where this character happens to stand.
local function here(NS)
    local p = T.position()
    if not num(p.map) or not num(p.mx) or not num(p.my) then return nil, p end
    local Geo = NS.Geo
    local north, west, instance = Geo.world(p.map, p.mx * 100, p.my * 100)
    local n, w, i = NS.State.position()
    p.rect = nil
    if not north or not n then return nil, p end
    local r = Geo.rect(p.map)
    p.yards = Geo.vector(n, w, north, west)
    p.half = Geo.distance(north, west, instance, p.map, p.mx * 100 + 0.5, p.my * 100)
    p.width, p.sameInstance = r[3], i == instance
    return p.yards < 1 and i == instance and math.abs((p.half or 0) - r[3] / 200) < 0.1, p
end
auto("p6.position", "Guide's position of this character", function(NS)
    local ok, p = here(NS)
    if ok == nil then return "info", p end
    return ok, p
end)

-- Arrow on screen --------------------------------------------------------------------------

-- Keeps what the arrow shows and the setting, and gives both back. A task of the guide may move it meanwhile: hold
-- points it at the test's target again.
local function borrow(env)
    local NS = nav()
    if not NS then return end
    local A = NS.Arrow
    env.mem.kept = { target = select(5, A.text()), off = A.off, arrow = NS.db.arrow }
    A.off, NS.db.arrow = false, true
end
local function giveBack(env)
    local NS, kept = nav(), env.mem.kept
    if not NS or not kept then return end
    local A, t = NS.Arrow, kept.target
    A.off, NS.db.arrow = kept.off, kept.arrow
    if t then A.point(t[1], t[2], t[3], t[4], t[5]) else A.clear() end
    A.show()
end

-- The map position so many yards north and west of where the player stands, on the map they are on.
local function place(NS, north, west)
    local map = call("C_Map.GetBestMapForUnit", "player")
    local n, w, i = NS.State.position()
    local r = num(map) and NS.Geo.rect(map, true)
    if not n or not r or r[5] ~= i then return nil end
    return { map, (r[2] - w - west) / r[3] * 100, (r[1] - n - north) / r[4] * 100 }
end

-- The test's target: made once, kept for this check; still: made again when the player walked off. nil and a hint
-- while there is no position.
local function aim(env, name, make, still)
    local NS, m = nav(), env.mem
    if not NS then return nil, "The guide's navigation is not loaded. Click Does not work." end
    local n, w = NS.State.position()
    if still and m.from and n and (n - m.from[1]) ^ 2 + (w - m.from[2]) ^ 2 > 4 then m.at = nil end
    if not m.at then
        m.at = make(NS)
        if not m.at then return nil, "No position here. Go outside, out of a dungeon. If it stays like this, click Does not work." end
        m.from = { n, w }
    end
    NS.Arrow.point(m.at[1], m.at[2], m.at[3], name)
    return NS.Arrow
end

-- Radians between where the player looks and this direction.
local function off(direction)
    local f = safe(GetPlayerFacing)
    if not num(f) then return nil end
    local d = (f - direction) % (2 * math.pi)
    return math.min(d, 2 * math.pi - d), f
end

local function eastTarget(NS) return place(NS, 0, -50) end

local function pointing(id, title, text, ask, direction, turn)
    T.add({
        id = id, phase = "6", title = title, text = text, ask = ask,
        here = function() return not T.inCombat() and safe(UnitOnTaxi, "player") ~= true end, go = "Finish the fight or the flight first.",
        start = borrow, stop = giveBack,
        measure = function(env)
            local A, why = aim(env, "Test", eastTarget, true)
            if not A then return nil, nil, why end
            local state, _, yards = A.text()
            local away, facing = off(direction)
            if state ~= "arrow" then return nil, nil, "Waiting for the arrow (" .. tostring(state) .. ")." end
            if not away then return nil, nil, "The game does not say where you look. If it stays like this, click Does not work." end
            if away > 0.2 then return nil, nil, turn end
            return true, { facing = facing, yards = yards, state = state }
        end,
    })
end

pointing("p6.arrow.east", "The arrow points right",
    "Stand still outdoors. A bronze arrow with the word Test is at the top of the screen: its target is 50 yards east of you. " ..
    "Turn (without walking) until the small arrow of your character on the minimap points straight up. Yes appears then.",
    "Does the bronze arrow point to the right, with about 50 yd under it?", 0,
    "Turn until you face north (straight up on the minimap).")

pointing("p6.arrow.turn", "The arrow turns with you",
    "Stand still and turn to the right (without walking) until the small arrow of your character on the minimap points to the right, " ..
    "so that you face the target of the test.",
    "Does the bronze arrow now point straight up, and did it turn smoothly?", 1.5 * math.pi,
    "Turn right until you face east (to the right on the minimap).")

T.add({
    id = "p6.arrow.arrive", phase = "6", title = "Arriving",
    text = "Look at a place with about 30 yards of free ground in front of you, then click nothing and wait for the arrow at the top " ..
        "of the screen: it points straight ahead. Follow it and stop where it says Here. After that walk back a good bit.",
    ask = "Did a check mark and Here show up when you were there, and go away when you left?",
    here = function() return not T.inCombat() and safe(UnitOnTaxi, "player") ~= true end, go = "Finish the fight or the flight first.",
    start = borrow, stop = giveBack,
    measure = function(env)
        local A, why = aim(env, "Test", function(NS)
            local f = NS.State.facing()
            return f and place(NS, 30 * math.cos(f), 30 * math.sin(f))
        end)
        if not A then return nil, nil, why end
        local m, state, _, yards = env.mem, A.text()
        if state == "here" and not m.here then
            m.here = true
            local n, w = nav().State.position()
            local tn, tw = nav().Geo.world(m.at[1], m.at[2], m.at[3])
            m.hereAt = n and nav().Geo.vector(n, w, tn, tw)
        end
        if not m.here then return nil, nil, "Walk where the arrow points." end
        if state ~= "arrow" then return nil, nil, "Now walk back, 20 yards or more." end
        return (m.hereAt or 99) <= 10.5 and (yards or 0) >= 14, { hereAt = m.hereAt, backAt = yards }
    end,
})

T.add({
    id = "p6.cost", phase = "6", title = "Cost of the arrow",
    text = "Stand still for a moment. Nothing else to do.",
    here = function() return not T.inCombat() and safe(UnitOnTaxi, "player") ~= true end, go = "Finish the fight or the flight first.",
    each = true, fit = horde, who = "a Horde character",
    start = borrow, stop = giveBack,
    measure = function(env)
        local A, why = aim(env, "Test", eastTarget)
        if not A then return nil, nil, why end
        if A.text() ~= "arrow" then return nil, nil, "Waiting for the arrow." end
        local NS = nav()
        local tick = T.perf(function() A.tick(A.frame, 0.05) end, 2000)
        local route = NS.Progress.route()
        local n, w, i = NS.State.position()
        local all = route and T.perf(function()
            for _, t in ipairs(route.tasks) do NS.Geo.distance(n, w, i, t[4], t[5], t[6]) end
        end, 20)
        return (tick.ms or 0) < 0.02 and (tick.kb or 0) < 0.001, { tick = tick, distances = all, tasks = route and #route.tasks }
    end,
})

-- The continent the player is not on, as a place everybody knows.
T.add({
    id = "p6.far", phase = "6", title = "A target on another continent",
    text = "Read the text at the top of the screen: it stands where the arrow was.",
    ask = "Does it tell you to go to a zone on the other continent, and is no arrow drawn?",
    here = function() return safe(UnitOnTaxi, "player") ~= true end, go = "Finish the flight first.",
    start = borrow, stop = giveBack,
    measure = function(env)
        local A, why = aim(env, "Test", function(NS)
            local _, _, i = NS.State.position()
            return i and (i == 0 and { 1411, 43.3, 68.5 } or { 1420, 61.7, 52.1 })
        end)
        if not A then return nil, nil, why end
        local state, text = A.text()
        return state == "far", { state = state, text = text }
    end,
})

T.add({
    id = "p6.taxi", phase = "6", title = "The arrow during a flight",
    text = "Go to any flight master and take any flight. The arrow points at a made-up spot: where it points does not matter, do not " ..
        "follow it. Leave this window open until you have landed.",
    ask = "Was the arrow gone during the flight, and is it back now?",
    fit = function()
        local l = safe(UnitLevel, "player")
        return num(l) and l >= 6
    end, who = "a character of level 6 or more that knows two flight paths",
    start = borrow, stop = giveBack,
    measure = function(env)
        local A, why = aim(env, "Made-up spot", function(NS) return place(NS, 300, 300) end)
        if not A then return nil, nil, why end
        local m, state = env.mem, A.text()
        if safe(UnitOnTaxi, "player") == true then
            m.ticks = (m.ticks or 0) + 1
            if state == "taxi" then m.seen = m.seen or m.ticks / 2 end
            if state == "taxi" and A.frame:GetScript("OnUpdate") == nil then m.quiet = true end
            return nil, nil, "In the air. Waiting for the landing."
        end
        if not m.ticks then return nil, nil, "Waiting for the flight to start." end
        m.landed = (m.landed or 0) + 1
        if state ~= "arrow" and m.landed < 10 then return nil, nil, "Waiting for the arrow." end
        return m.seen ~= nil and m.seen < 3 and m.quiet == true and (state == "arrow" or state == "far"),
            { seenAfter = m.seen, quiet = m.quiet, backAfter = m.landed / 2, state = state }
    end,
})

T.add({
    id = "p6.dungeon", phase = "6", title = "Inside a dungeon",
    text = "Step through the portal of any dungeon or the gate of a battleground, wait two seconds and go out again. No group is needed.",
    here = function() return safe(IsInInstance) == true end,
    go = "Go into any dungeon, only just past the portal. Skip it if none is near.",
    start = borrow, stop = giveBack,
    measure = function(env)
        local NS = nav()
        if not NS then return "fail", { why = "not loaded" } end
        local n, w, i = NS.State.position()
        NS.Arrow.point(1411, 43.3, 68.5, "Test")
        local state, text = NS.Arrow.text()
        return state ~= "arrow" and state ~= "here", { state = state, text = text, north = n, west = w, instance = i, facing = NS.State.facing() }
    end,
})

-- The two zones nobody has read UnitPosition in: position and arrow together.
local function stand(id, map, name, fit, who)
    T.add({
        id = id, phase = "6", title = "The arrow in " .. name,
        text = "Stand still outdoors in " .. name .. " and turn (without walking) until the small arrow of your character on the minimap " ..
            "points straight up. The target of the test is 50 yards east.",
        ask = "Does the bronze arrow point to the right, with about 50 yd under it?",
        here = function() return T.onMap(map) end, go = "You are not in " .. name .. " yet. Skip it if you cannot go there.",
        fit = function() return T.onMap(map) or fit() end, who = who,
        start = borrow, stop = giveBack,
        measure = function(env)
            local A, why = aim(env, "Test", eastTarget, true)
            if not A then return nil, nil, why end
            local ok, p = here(nav())
            local away = off(0)
            if ok == false then return false, p end
            p.state = A.text()
            if p.state ~= "arrow" then return nil, nil, "Waiting for the arrow (" .. tostring(p.state) .. ")." end
            if not away or away > 0.2 then return nil, nil, "Turn until you face north (straight up on the minimap)." end
            return true, p
        end,
    })
end

local CLASSIC = { Orc = 1, Troll = 1, Tauren = 1, Scourge = 1, Human = 1, Dwarf = 1, NightElf = 1, Gnome = 1 }
stand("p6.arrow.2521", 2521, "Zephras Isle", function()
    local _, token = safe(UnitRace, "player")
    return type(token) == "string" and not CLASSIC[token]
end, "a Skyborne")
stand("p6.arrow.2548", 2548, "the Riverglades", function()
    local l = safe(UnitLevel, "player")
    return horde() and num(l) and l >= 36
end, "a Horde character of level 36 or more (Riverglades)")
