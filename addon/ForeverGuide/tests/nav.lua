-- ForeverGuide navigation tests (plan §6, §12): map maths, arrow states, arrival. Run by tests/run.lua.
-- Every case is a fresh login on a mocked client whose world is W.

return function(ROOT, tocFiles, check)
    local W, NS
    local TURN = 2 * math.pi
    local function near(a, b, by) return type(a) == "number" and math.abs(a - b) <= (by or 0.01) end

    local function region(kind)
        local r = { kind = kind, shown = true, scripts = {}, events = {}, rotations = 0, texts = 0 }
        local m = {}
        function m.CreateTexture()
            W.icon = region("Texture")
            return W.icon
        end
        function m.CreateFontString()
            local f = region("FontString")
            if W.title then W.line = f else W.title = f end
            return f
        end
        function m.SetScript(self, n, fn) self.scripts[n] = fn end
        function m.RegisterEvent(self, e) self.events[e] = true end
        function m.UnregisterEvent(self, e) self.events[e] = nil end
        -- As the client: the scripts run when the region comes on screen or leaves it.
        function m.Show(self)
            local was = self.shown
            self.shown = true
            if not was and self.scripts.OnShow then self.scripts.OnShow(self) end
        end
        function m.Hide(self)
            local was = self.shown
            self.shown = false
            if was and self.scripts.OnHide then self.scripts.OnHide(self) end
        end
        function m.SetText(self, t) self.text, self.texts = t, self.texts + 1 end
        function m.SetRotation(self, a) self.rotation, self.rotations = a, self.rotations + 1 end
        function m.SetTexture(self, t) self.texture = t end
        function m.SetPoint(self, ...) self.point = { ... } end
        if not W.noFormat then
            function m.SetFormattedText(self, f, ...) self.text, self.texts = f:format(...), self.texts + 1 end
        end
        return setmetatable(r, { __index = function(_, k)
            if m[k] then return m[k] end
            return type(k) == "string" and k:match("^%u") and k ~= "SetFormattedText" and function() end or nil
        end })
    end

    local SECRET = setmetatable({}, { __lt = function() error("secret") end, __sub = function() error("secret") end })

    -- Real sizes from the probe of 2026-11-29 (Durotar, Tirisfal, Orgrimmar, the Barrens, Zephras Isle):
    -- instance, width, height, centre north, west.
    local RECTS = {
        [1411] = { 1, 5287.5, 3525, 45.83, -4606.25 },
        [1413] = { 1, 10133.33, 6756.25, -1765.62, -2443.75 },
        [1420] = { 0, 4518.75, 3012.5, 2331.25, 773.96 },
        [1454] = { 1, 1402.6, 935.42, 1806.17, -4381.9 },
        [2521] = { 2991, 5562.5, 3708.33, 3102.08, 1450 },
        -- Thousand Needles: the size behind the mockup's example. 2548 has not been read in the game yet.
        [1441] = { 1, 4400, 2933.33, -5433.33, -2633.33 },
        [2548] = { 0, 3000, 2000, -9000, -3000 },
        [2777] = { 1, 0, 0, 0, 0 },
    }
    local NAMES = { [1411] = { "Durotar", 3, 1414 }, [1420] = { "Tirisfal Glades", 3, 1415 }, [2521] = { "Zephras Isle", 2, 947 },
        [1414] = { "Kalimdor", 2, 947 }, [1415] = { "Eastern Kingdoms", 2, 947 }, [1441] = { "Thousand Needles", 3, 1414 },
        [2548] = { "Riverglades", 3, 1415 }, [2777] = { "Darkspear Islands", 3, 1414 } }

    local real, GLOBALS = {}, { "CreateFrame", "UnitPosition", "GetPlayerFacing", "UnitOnTaxi", "IsInInstance", "UnitIsDeadOrGhost",
        "C_Map", "CreateVector2D", "C_Timer", "issecretvalue", "UnitRace", "UnitClass", "UnitLevel", "C_QuestLog", "InCombatLockdown" }
    for _, k in ipairs(GLOBALS) do real[k] = _G[k] end

    local function fire(event, ...)
        for _, f in ipairs(W.frames) do
            if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
        end
    end
    local function wait(s)
        local stop = W.now + s
        while true do
            local best
            for i, t in ipairs(W.timers) do
                if t[1] <= stop and (not best or t[1] < W.timers[best][1]) then best = i end
            end
            if not best then break end
            local t = table.remove(W.timers, best)
            W.now = math.max(W.now, t[1])
            t[2]()
        end
        W.now = stop
    end
    local function update() -- the OnUpdate of the arrow, nil when it has none
        local f = NS.Arrow.frame
        return f and f.shown and f.scripts.OnUpdate or nil
    end
    local function ticks(seconds, every)
        every = every or 0.05
        for _ = 1, math.floor(seconds / every + 0.5) do
            W.now = W.now + every
            local fn = update()
            if fn then fn(NS.Arrow.frame, every) end
        end
    end
    local function listens(event)
        for _, f in ipairs(W.frames) do
            if f.events[event] then return true end
        end
        return false
    end

    local function start(opts)
        W = { frames = {}, timers = {}, now = 0, level = 1, race = "Orc", north = 0, west = 0, instance = 1, facing = 0, mapCalls = 0,
            reads = 0, log = {}, done = {}, rects = RECTS }
        for k, v in pairs(opts or {}) do W[k] = v end
        CreateFrame = function()
            local f = region("Frame")
            W.frames[#W.frames + 1] = f
            return f
        end
        UnitPosition = function()
            W.reads = W.reads + 1
            if W.error then error("boom") end
            return W.north, W.west, 0, W.instance
        end
        GetPlayerFacing = function() return W.facing end
        UnitOnTaxi = function() return W.taxi == true end
        IsInInstance = function() return W.dungeon == true end
        UnitIsDeadOrGhost = function() return W.dead == true end
        InCombatLockdown = function() return W.combat == true end
        issecretvalue = function(v) return rawequal(v, SECRET) end
        UnitRace = function() return W.race, W.race end
        UnitClass = function() return "Warrior", "WARRIOR" end
        UnitLevel = function() return W.level end
        CreateVector2D = function(x, y) return { x = x, y = y, GetXY = function(s) return s.x, s.y end } end
        C_Timer = { After = function(s, fn) W.timers[#W.timers + 1] = { W.now + s, fn } end }
        C_QuestLog = {
            IsQuestFlaggedCompleted = function(q) return W.done[q] == true end,
            GetLogIndexForQuestID = function(q) return W.log[q] and 1 or nil end,
            ReadyForTurnIn = function() return false end,
            GetQuestObjectives = function() return {} end,
        }
        C_Map = {
            GetMapWorldSize = function(id)
                W.mapCalls = W.mapCalls + 1
                local r = W.rects[id]
                if r then return r[2], r[3] end
            end,
            GetWorldPosFromMapPos = function(id, v)
                W.mapCalls = W.mapCalls + 1
                local r = W.rects[id]
                if r then return r[1], CreateVector2D(r[4], r[5]) end
            end,
            GetMapInfo = function(id)
                W.mapCalls = W.mapCalls + 1
                local n = NAMES[id]
                return n and { name = n[1], mapType = n[2], parentMapID = n[3] }
            end,
        }
        if W.client then W.client() end
        NS = {}
        ForeverGuideDB, ForeverGuideCharDB, ForeverGuideNS = {}, W.saved, nil
        for _, file in ipairs(tocFiles()) do assert(loadfile(ROOT .. "/" .. file))("ForeverGuide", NS) end
        W.load = dofile(ROOT .. "/tests/modules.lua")(ROOT, NS.data).load
        C_AddOns.LoadAddOn = function(n) return W.load(n) end
        fire("ADDON_LOADED", "ForeverGuide")
        if NS.Geo or NS.Arrow then check(false, "nothing of the navigation is loaded with the core") end
        NS.Loader.part("Nav")
        return NS.Geo, NS.Arrow
    end
    local function stand(id, x, y) -- puts the player on a map position
        W.north, W.west, W.instance = NS.Geo.world(id, x, y)
    end

    -- Geo: rects ---------------------------------------------------------------------------

    local Geo, A = start()
    check(Geo ~= nil and A ~= nil, "the navigation is a part that loads on demand")
    local n, w, i = Geo.world(1411, 42.82, 68.21)
    check(near(n, -596.2, 0.5) and near(w, -4226.6, 0.5) and i == 1, "the live sample in the Valley of Trials: map to world")
    n, w = Geo.world(1411, 0, 0)
    check(near(n, 1808.33) and near(w, -1962.5), "top left corner, as the probe read it")
    n, w = Geo.world(1411, 100, 100)
    check(near(n, -1716.67) and near(w, -7250), "bottom right corner")
    local calls = W.mapCalls
    for _ = 1, 50 do Geo.world(1411, 1, 1) end
    check(W.mapCalls == calls, "a rect is asked for once")
    check(select(3, Geo.world(2521, 50, 50)) == 2991 and select(3, Geo.world(2548, 50, 50)) == 0,
        "2521 and 2548: their rects decide, they are usable")

    for name, r in pairs({ zero = { 0, 0, 0, 0, 0 }, width = { 1, 0, 100, 5, 5 }, negative = { 1, 100, -5, 5, 5 }, inf = { 1, 1 / 0, 5, 5, 5 },
        nan = { 1, 0 / 0, 5, 5, 5 }, secretWidth = { 1, SECRET, 5, 5, 5 }, secretInstance = { SECRET, 5, 5, 5, 5 },
        secretCentre = { 1, 5, 5, SECRET, 5 }, noInstance = { nil, 5, 5, 5, 5 }, text = { 1, "5", "5", 5, 5 }, nanCentre = { 1, 5, 5, 0 / 0, 0 } }) do
        for _, id in ipairs({ 2521, 2548, 1411 }) do
            Geo, A = start({ rects = { [id] = r } })
            check(Geo.rect(id) == false and Geo.world(id, 1, 1) == nil, name .. " rect of " .. id .. ": not usable, whatever the zone")
        end
    end
    Geo, A = start({ rects = {} })
    check(Geo.rect(1411) == false and Geo.rect(nil) == false and Geo.rect(SECRET) == false, "missing rect, no id, secret id")
    calls = W.mapCalls
    Geo.rect(1411)
    check(W.mapCalls == calls, "a missing rect is not asked for again by itself")
    W.rects = RECTS
    check(Geo.rect(1411) == false and Geo.rect(1411, true)[3] == 5287.5 and Geo.rect(1411)[3] == 5287.5, "only when told to")
    check(Geo.world(1411, nil, 5) == nil and Geo.world(1411, 5, nil) == nil and Geo.world(nil, 5, 5) == nil, "no coordinates, no place")
    for name, client in pairs({
        ["no C_Map"] = function() C_Map = nil end,
        ["no CreateVector2D"] = function() CreateVector2D = nil end,
        ["no GetMapWorldSize"] = function() C_Map.GetMapWorldSize = nil end,
        ["no GetWorldPosFromMapPos"] = function() C_Map.GetWorldPosFromMapPos = nil end,
        ["GetMapWorldSize that fails"] = function() C_Map.GetMapWorldSize = function() error("x") end end,
        ["a vector without GetXY"] = function() CreateVector2D = function() return {} end end,
        ["a secret vector"] = function() C_Map.GetWorldPosFromMapPos = function() return 1, SECRET end end,
    }) do
        Geo, A = start({ client = client })
        check(Geo.rect(1411) == false, name .. ": no rect, no error")
        A.point(1411, 50, 50, "x")
        check(A.text() == "map", name .. ": text only")
    end

    -- Geo: maths ---------------------------------------------------------------------------

    Geo, A = start()
    local pn, pw, pi = Geo.world(1441, 53.9, 43.1)
    local tn, tw = Geo.world(1441, 46, 50.9)
    local d, b = Geo.vector(pn, pw, tn, tw)
    check(near(tw - pw, 347.6, 0.05) and near(tn - pn, -228.8, 0.05), "worked example: 347.6 west, 228.8 south")
    check(near(d, 416, 0.5) and near(math.deg(b), 123, 0.5), "worked example: 416 yards at 123 degrees")
    check(near(math.deg(Geo.rotation(b, 0)), 123, 0.5), "worked example: facing north the arrow points down-left")
    for _, q in ipairs({ { "north", 10, 0, 0 }, { "north-west", 10, 10, 45 }, { "west", 0, 10, 90 }, { "south-west", -10, 10, 135 },
        { "south", -10, 0, 180 }, { "south-east", -10, -10, 225 }, { "east", 0, -10, 270 }, { "north-east", 10, -10, 315 } }) do
        local far, dir = Geo.vector(100, -200, 100 + q[2], -200 + q[3])
        check(near(far, math.sqrt(q[2] ^ 2 + q[3] ^ 2)) and near(math.deg(dir % TURN), q[4]), "bearing " .. q[1])
        local all = true
        for turn = 0, 7 do
            local rot = Geo.rotation(dir, turn * math.pi / 4)
            local want = math.rad((q[4] - turn * 45) % 360)
            if rot < 0 or rot >= TURN or not near(math.cos(rot - want), 1, 1e-6) then all = false end
        end
        check(all, q[1] .. " seen from eight directions")
    end
    d, b = Geo.vector(5, 5, 5, 5)
    check(d == 0 and b == 0, "the same place: no distance, no error")
    check(near(Geo.rotation(math.rad(-90), 0), math.rad(270)), "50 yards east, facing north: points right (§6.3)")
    -- §6.3: half a percent on each axis is that part of the map's size.
    for _, id in ipairs({ 1411, 1420, 2521, 2548 }) do
        local r = RECTS[id]
        n, w, i = Geo.world(id, 40, 60)
        check(near(Geo.distance(n, w, i, id, 40.5, 60), r[2] / 200) and near(Geo.distance(n, w, i, id, 40, 59.5), r[3] / 200),
            "half a percent of map " .. id .. " is half a percent of its size")
    end
    check(Geo.distance(pn, pw, pi, 1420, 50, 50) == nil, "another continent has no distance")
    check(Geo.distance(pn, pw, pi, 2777, 50, 50) == nil and Geo.distance(nil, nil, nil, 1411, 5, 5) == nil
        and Geo.distance(1, 1, nil, 1411, 5, 5) == nil, "nor a map without a rect, nor a player without a position")
    check(near(Geo.distance(pn, pw, pi, 1441, 46, 50.9), 416, 0.5) and Geo.distance(pn, pw, pi, 1454, 50, 50) > 5000,
        "across maps of one continent it has")

    -- State: position ------------------------------------------------------------------------

    local S = NS.State
    W.north, W.west, W.instance = 0, 0, 0
    check(select("#", S.position()) == 3 and S.position() == 0, "0, 0 is a position")
    for _, v in ipairs({ "north", "west", "instance" }) do
        W.north, W.west, W.instance = 1, 2, 3
        W[v] = SECRET
        check(S.position() == nil, "secret " .. v .. ": no position")
    end
    W.north, W.west = nil, nil
    check(S.position() == nil, "no position")
    W.error = true
    check(S.position() == nil, "UnitPosition that fails: no position")
    W.facing = SECRET
    check(S.facing() == nil, "secret facing: none")
    UnitPosition, GetPlayerFacing = nil, nil
    check(S.position() == nil and S.facing() == nil, "a client without the calls: none")

    -- Arrow: states ----------------------------------------------------------------------------

    local log = {}
    Geo, A = start()
    check(A.frame == nil and A.text() == nil, "no frame before there is a target")
    stand(1411, 50, 50)
    local home = { W.north, W.west }
    local function at(dn, dw) W.north, W.west = home[1] + dn, home[2] + dw end
    A.onChange = function(state, text) log[#log + 1] = state .. ":" .. tostring(text) end
    at(0, 50) -- the player 50 yards west of the target
    A.point(1411, 50, 50, "Kaltunk")
    check(A.text() == "arrow" and log[1] == "arrow:nil" and W.title.text == "Kaltunk", "normal: an arrow with the target's name")
    check(A.frame.shown and update() ~= nil and W.icon.shown and W.icon.texture == "Interface\\AddOns\\ForeverGuide\\media\\arrow",
        "own art, on screen")
    ticks(0.05)
    check(near(W.icon.rotation, math.rad(270)) and W.line.text == "50 yd", "target 50 yards east, facing north: points right")
    W.facing = math.rad(90)
    ticks(0.05)
    check(near(W.icon.rotation, math.rad(180)), "turned left: points back")
    W.facing = math.rad(270)
    ticks(0.05)
    check(near(W.icon.rotation, 0), "turned right, to the target: points up")
    check(select(3, A.text()) == 50 and select(4, A.text()) == "Kaltunk", "text() has distance and name")
    local rotations, texts, reads = W.icon.rotations, W.line.texts, W.reads
    calls = W.mapCalls
    ticks(5)
    check(W.icon.rotations == rotations and W.line.texts == texts, "nothing moved: nothing is drawn")
    check(W.mapCalls == calls and W.reads - reads <= 100 and W.reads - reads >= 95, "two calls a tick, none of them for the map")
    W.facing = W.facing - 0.005
    ticks(0.05)
    check(W.icon.rotations == rotations, "a turn too small to see is not drawn")
    reads = W.reads
    ticks(5, 0.005) -- 200 frames a second
    check(W.reads - reads <= 100, "at most 20 looks a second at any frame rate (" .. W.reads - reads .. " in 5 s)")
    W.facing = 0
    at(-50, 0)
    ticks(0.1)
    check(near(math.cos(W.icon.rotation), 1), "target north: points up")

    -- Arrival.
    local arrivals = {}
    A.onArrive = function(t, cursor) arrivals[#arrivals + 1] = { t, cursor } end
    at(-30, 0)
    ticks(1)
    at(0, 9)
    ticks(0.4)
    check(A.text() == "arrow", "inside 10 yards: not at the first look")
    ticks(1.6)
    check(A.text() == "here" and W.line.text == "Here" and W.icon.texture:find("here", 1, true) and W.icon.rotation == 0 and #arrivals == 1,
        "two samples: Here, with the check mark")
    at(0, 14.9)
    ticks(3)
    check(A.text() == "here", "up to 15 yards it stays")
    at(0, 16)
    ticks(0.5)
    at(0, 12)
    ticks(1)
    at(0, 16)
    ticks(0.5)
    check(A.text() == "here", "two samples outside must be in a row")
    ticks(1)
    check(A.text() == "arrow" and update() ~= nil, "then the arrow is back")
    ticks(0.05)
    check(W.line.text == "16 yd" and W.icon.texture:find("arrow", 1, true) ~= nil, "with its distance")
    at(0, 12)
    ticks(3)
    check(A.text() == "arrow" and #arrivals == 1, "between 10 and 15 yards it is no arrival")
    at(0, 3)
    ticks(2)
    check(A.text() == "here" and #arrivals == 2, "back")
    reads = W.reads
    ticks(5)
    check(W.reads - reads <= 11, "once arrived it looks twice a second (" .. W.reads - reads .. " in 5 s)")
    -- Riding through at 60% (11 yards a second) and at 100% (14).
    for _, speed in ipairs({ 11.2, 14 }) do
        at(0, 60)
        A.clear()
        A.point(1411, 50, 50, "Kaltunk")
        local through = true
        for k = 0, 60 * 20 * 2 / speed do
            at(0, 60 - k * speed / 20)
            ticks(0.05)
            if A.text() ~= "arrow" then through = false end
        end
        check(through, "riding through at " .. speed .. " yards a second is no arrival")
    end
    at(0, 2)
    ticks(2)
    check(A.text() == "here", "stopping there is")
    W.dead = true
    A.clear()
    A.point(1411, 50, 50, "Kaltunk")
    ticks(5)
    check(A.text() == "arrow", "a ghost does not arrive")
    W.dead = false
    ticks(1)
    check(A.text() == "here", "until it is alive again")

    -- Another continent.
    Geo, A = start()
    stand(1411, 50, 50)
    A.point(1420, 61.7, 52.1, "Innkeeper Renee")
    check(A.text() == "far" and W.line.text == "Go to Tirisfal Glades (Eastern Kingdoms), take the zeppelin. 61.7, 52.1",
        "another continent: " .. W.line.text)
    check(update() == nil and not W.icon.shown and W.title.text == "Innkeeper Renee", "no arrow, no OnUpdate")
    stand(1420, 10, 10)
    fire("PLAYER_ENTERING_WORLD")
    check(A.text() == "arrow" and update() ~= nil, "after the loading screen the arrow is there")
    stand(1411, 5, 5)
    ticks(0.1)
    check(A.text() == "far" and update() == nil, "taken to another continent without an event: the tick sees it")
    A.point(2521, 50, 50)
    check(A.text() == "far" and W.line.text == "Go to Zephras Isle. 50.0, 50.0", "an island of its own has no zeppelin: " .. W.line.text)
    stand(2521, 50, 45)
    W.dungeon = true
    fire("ZONE_CHANGED_NEW_AREA")
    check(A.text() == "arrow", "on the isle the rect decides, whatever the client calls its instance")
    W.dungeon = nil
    A.point(2548, 50, 50)
    check(A.text() == "far" and W.line.text:find("Riverglades (Eastern Kingdoms)", 1, true) ~= nil, "the Riverglades are like any zone")
    stand(2548, 40, 50)
    fire("ZONE_CHANGED_NEW_AREA")
    check(A.text() == "arrow", "with an arrow once there")

    -- Dungeon, no position, no facing, secret values, taxi, no rect, no place.
    Geo, A = start()
    stand(1411, 50, 50)
    local pos = { W.north, W.west }
    local function back() W.north, W.west, W.instance, W.facing, W.error, W.dungeon = pos[1], pos[2], 1, 0, nil, nil end
    A.point(1411, 43.29, 68.53, "Kaltunk")
    for _, o in ipairs({
        { "a dungeon", function() W.instance, W.dungeon = 48, true end },
        { "no position", function() W.north, W.west, W.instance = nil, nil, nil end },
        { "no instance id", function() W.instance = nil end },
        { "a secret position", function() W.north = SECRET end },
        { "no facing", function() W.facing = nil end },
        { "a secret facing", function() W.facing = SECRET end },
        { "a call that fails", function() W.error = true end },
    }) do
        back()
        fire("ZONE_CHANGED_NEW_AREA")
        check(A.text() == "arrow" and update() ~= nil, "before " .. o[1])
        wait(5)
        o[2]()
        ticks(0.1)
        check(A.text() == "none" and update() == nil and not W.icon.shown and W.line.text == "Durotar 43.3, 68.5",
            o[1] .. ": coordinates only, no OnUpdate")
        back()
        wait(2.5)
        check(A.text() == "arrow", o[1] .. ": the arrow comes back by itself when it ends")
        wait(5)
        check(#W.timers == 0, o[1] .. ": and nothing goes on running")
    end
    W.taxi = true
    fire("PLAYER_CONTROL_LOST")
    check(A.text() == "taxi" and update() == nil and not W.icon.shown and W.line.text == "Durotar 43.3, 68.5", "taxi: coordinates only, no OnUpdate")
    wait(60)
    check(#W.timers == 0, "and nothing runs during the flight")
    W.taxi = false
    fire("PLAYER_CONTROL_GAINED")
    check(A.text() == "arrow", "landed: the arrow is back")
    wait(2)
    fire("PLAYER_CONTROL_LOST")
    check(A.text() == "arrow", "a fear is no flight")
    W.taxi = true
    wait(1.5)
    check(A.text() == "taxi", "the client says late that it is a flight: seen a second later")
    W.taxi = false
    fire("PLAYER_CONTROL_GAINED")
    wait(2)
    W.taxi = true
    for k = 1, 60 do
        W.north = pos[1] + k * 1.5
        ticks(0.05)
    end
    check(A.text() == "taxi", "or not at all: the speed gives it away")
    W.taxi = false
    back()
    fire("PLAYER_CONTROL_GAINED")
    wait(2)
    A.point(2777, 12.3, 45.6, "Vol'jin")
    check(A.text() == "map" and W.line.text == "Darkspear Islands 12.3, 45.6, see minimap" and update() == nil,
        "a map without a rect: " .. W.line.text)
    A.point(9999, 12.3, 45.6, "x")
    check(A.text() == "map" and W.line.text == "12.3, 45.6, see minimap", "a map the client does not know")
    A.point(nil, nil, nil, "Grind to 12")
    check(A.text() == "none" and W.line.text == "" and W.title.text == "Grind to 12" and update() == nil, "a task without a place: its name only")
    check(not listens("PLAYER_CONTROL_LOST"), "and no event is listened to")
    wait(10)
    check(#W.timers == 0, "nor a timer started")

    -- The client gives the rect later.
    Geo, A = start({ rects = {}, north = 0, west = -4606 })
    A.point(1411, 43.29, 68.53, "Kaltunk")
    check(A.text() == "map", "no rect yet")
    W.rects = RECTS
    fire("PLAYER_ENTERING_WORLD")
    check(A.text() == "arrow", "a rect that comes late is used")
    Geo, A = start({ client = function() C_Timer = nil end })
    W.north = nil
    A.point(1411, 50, 50, "x")
    check(A.text() == "none", "no C_Timer: no endless retry")
    Geo, A = start({ noFormat = true })
    stand(1411, 50, 50)
    A.point(1411, 51, 50, "x")
    ticks(0.1)
    check(W.line.text == "53 yd", "a client without SetFormattedText")

    -- Hidden, shown, cleared, anchored ------------------------------------------------------------

    Geo, A = start()
    stand(1411, 50, 50)
    A.anchor("LEFT", UIParent, "LEFT", 10, 20)
    check(A.frame and A.frame.point[1] == "LEFT" and not A.frame.shown, "anchor: moves it, shows nothing")
    A.point(1411, 60, 50, "x")
    check(listens("PLAYER_CONTROL_LOST") and update() ~= nil, "shown")
    A.show(false)
    check(not A.frame.shown and A.frame.scripts.OnUpdate == nil and not listens("PLAYER_CONTROL_LOST"), "hidden: no OnUpdate, no event")
    A.point(1411, 61, 50, "y")
    check(not A.frame.shown and A.text() == nil, "a new target does not bring it back")
    reads = W.reads
    fire("ZONE_CHANGED_NEW_AREA")
    wait(20)
    check(W.reads == reads and #W.timers == 0, "and it reads nothing")
    A.show(true)
    check(A.frame.shown and A.text() == "arrow" and W.title.text == "y", "shown again, with the new target")
    A.frame.scripts.OnHide(A.frame) -- Alt+Z
    check(A.frame.scripts.OnUpdate == nil and not listens("ZONE_CHANGED_NEW_AREA"), "interface hidden: no OnUpdate, no event")
    A.frame.scripts.OnShow(A.frame)
    check(update() ~= nil and listens("ZONE_CHANGED_NEW_AREA"), "interface back")
    NS.db.arrow = false
    A.show()
    check(not A.frame.shown, "switched off in the settings")
    NS.db.arrow = true
    A.show()
    check(A.frame.shown, "switched on")
    A.clear()
    check(not A.frame.shown and A.text() == nil and update() == nil and not listens("ZONE_CHANGED_NEW_AREA"), "no target: nothing")
    A.point(1411, 60, 50, "x")
    ticks(0.2)
    local far = select(3, A.text())
    W.icon.rotations = 0
    A.point(1411, 60, 50, "renamed")
    check(A.text() == "arrow" and select(3, A.text()) == far and W.title.text == "renamed" and W.icon.rotations == 0,
        "the same place again: only the name changes")
    A.onChange = function() error("boom") end
    A.point(2777, 1, 1)
    check(A.text() == "map", "an error of the listener does no harm")

    -- Moved ----------------------------------------------------------------------------------------

    Geo, A = start()
    stand(1411, 50, 50)
    home = { W.north, W.west }
    local eight, five = 0, 0
    A.onMove("planner", 8, function(nn, ww, ii) eight = eight + ((nn == W.north and ww == W.west and ii == 1) and 1 or 100) end)
    A.onMove("calm", 5, function() five = five + 1 end)
    check(eight == 0, "nothing before the arrow is on screen")
    A.point(1411, 60, 50, "x")
    ticks(1)
    check(eight == 1 and five == 1, "then where the player is, once")
    at(5.5, 0)
    ticks(0.1)
    check(eight == 1 and five == 2, "each with its own yards")
    at(8.5, 0)
    ticks(0.1)
    check(eight == 2 and five == 2, "counted from where it was told last")
    A.onMove("calm")
    at(20, 0)
    ticks(0.1)
    check(eight == 3 and five == 2, "let go")
    A.show(false)
    at(40, 0)
    ticks(1)
    check(eight == 3, "not while it is hidden")
    A.show(true)
    check(eight == 4, "at once when it is back")
    A.onMove("planner", 8, function() error("boom") end)
    ticks(1)
    check(A.text() == "arrow" and update() ~= nil, "an error in it does no harm")

    -- Travel tasks -----------------------------------------------------------------------------------
    -- The real Barrens guide, on its arrival step.

    local function barrens()
        Geo, A = start({ level = 13, saved = { joinedLevel = 1, start = "durotar-1-12", sure = true,
            cursor = { pack = "barrens-12-20", step = "barrens-12-20:117", idx = 1 } } })
        fire("PLAYER_ENTERING_WORLD")
        fire("QUEST_LOG_UPDATE")
        wait(6)
        arrivals = {}
        A.onArrive = function(task, cursor) arrivals[#arrivals + 1] = { task, cursor } end
        return NS.Progress, NS.Progress.current()
    end
    local P, t = barrens()
    check(t and t[1] == "barrens-12-20:117" and A.isTravel(t), "an arrival step is a travel task")
    local travel, rows, other = 0, 0, 0
    for _, r in ipairs(P.route().tasks) do
        rows = rows + 1
        if A.isTravel(r) then
            travel = travel + 1
            if not NS.Route.flag(P.route().steps[r[1]], "A") or #r[7] > 0 then other = other + 1 end
        end
    end
    check(travel >= 1 and travel < 8 and other == 0, "nothing else is (" .. travel .. " of " .. rows .. " tasks)")
    check(A.isTravel(nil) == false and A.isTravel({ "barrens-12-20:083", 1, 3, 1413, 5, 5, {}, "Kill 8 of them." }) == false,
        "a row without an action may be a kill: it is none")

    stand(t[4], t[5], t[6])
    ticks(5)
    fire("QUEST_LOG_UPDATE")
    wait(3)
    check(P.current() == t, "standing there without an arrow target ticks nothing")
    local cursor = NS.char.cursor
    W.north = W.north + 60
    A.point(t[4], t[5], t[6], "Far Watch Post", t)
    ticks(3)
    check(P.current() == t, "60 yards away ticks nothing")
    W.north = W.north - 55
    ticks(0.5)
    check(P.current() == t, "one sample ticks nothing")
    ticks(1.6)
    check(P.current() ~= t and P.status(t) == "done", "two samples: the travel task is done")
    check(#arrivals == 1 and arrivals[1][1] == t and arrivals[1][2] == cursor, "and the UI gets what its Undo needs")
    P.undo(t, arrivals[1][2])
    check(P.current() == t and P.status(t) == "open", "undone")
    A.clear()
    A.point(t[4], t[5], t[6], "Far Watch Post", t)
    ticks(5)
    check(A.text() == "here" and P.current() == t and #arrivals == 2 and arrivals[2][2] == nil, "an undo is not fought")

    P, t = barrens()
    P.tick(t, false)
    stand(t[4], t[5], t[6])
    A.point(t[4], t[5], t[6], "x", t)
    ticks(5)
    check(A.text() == "here" and P.status(t) == "open", "nor an untick by hand")
    P, t = barrens()
    stand(t[4], t[5], t[6])
    W.dead = true
    A.point(t[4], t[5], t[6], "x", t)
    ticks(5)
    check(P.status(t) == "open", "a ghost ticks nothing")
    W.dead, W.north = false, nil
    ticks(5)
    wait(10)
    check(P.status(t) == "open", "no position ticks nothing")
    P, t = barrens()
    stand(t[4], t[5], t[6])
    W.taxi = true
    A.point(t[4], t[5], t[6], "x", t)
    ticks(5)
    wait(10)
    check(P.status(t) == "open", "flying over ticks nothing")
    -- A stop with quests: being there proves nothing.
    W.taxi = false
    local stop
    for _, r in ipairs(P.route().tasks) do
        if not stop and r[3] == 1 and r[4] and r[7][1] then stop = r end
    end
    NS.char.cursor = { pack = "barrens-12-20", step = stop[1], idx = stop[2] }
    P.recompute(true)
    stand(stop[4], stop[5], stop[6])
    A.point(stop[4], stop[5], stop[6], "x", stop)
    ticks(5)
    check(A.text() == "here" and P.status(stop) == "open" and next(NS.char.ticks) == nil, "standing at a quest giver ticks nothing")
    P, t = barrens()
    stand(t[4], t[5], t[6])
    P.skip()
    A.point(t[4], t[5], t[6], "x", t)
    ticks(5)
    check(P.current() ~= t and next(NS.char.ticks) == nil, "a travel task that is not the current one is not ticked")

    for _, k in ipairs(GLOBALS) do _G[k] = real[k] end
end
