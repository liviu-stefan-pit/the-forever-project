-- ForeverGuide planner tests (plan §7.1 to §7.3, §7.5, §12). Run by tests/run.lua. Every case is a fresh login on a mocked
-- client; every map is 1000 x 1000 yards, so one percent is ten yards.

return function(ROOT, tocFiles, check)
    local W, NS, P, L
    local real, GLOBALS = {}, { "CreateFrame", "UnitPosition", "GetPlayerFacing", "UnitOnTaxi", "IsInInstance", "UnitIsDeadOrGhost",
        "C_Map", "CreateVector2D", "C_Timer", "UnitRace", "UnitClass", "UnitLevel", "UnitXP", "C_QuestLog", "InCombatLockdown", "UnitExists",
        "UnitGUID", "C_PlayerInfo", "C_GossipInfo", "GetTime", "GetBindLocation", "DEFAULT_CHAT_FRAME", "loadstring", "UnitFactionGroup", "C_TaxiMap", "GetNumGroupMembers" }
    for _, k in ipairs(GLOBALS) do real[k] = _G[k] end
    local loadAddOn, compile = C_AddOns.LoadAddOn, loadstring
    local COMPILE = true

    local function is(got, want, name)
        check(got == want, "planner: " .. name .. (got == want and "" or " (got " .. tostring(got) .. ", want " .. tostring(want) .. ")"))
    end

    local function region()
        local r = { scripts = {}, events = {} }
        local m = {}
        function m.SetScript(self, name, fn) self.scripts[name] = fn end
        function m.RegisterEvent(self, e) self.events[e] = true end
        function m.UnregisterEvent(self, e) self.events[e] = nil end
        function m.CreateTexture() return region() end
        function m.CreateFontString() return region() end
        function m.Show(self)
            if self.shown == false then
                self.shown = true
                if self.scripts.OnShow then self.scripts.OnShow(self) end
            end
        end
        function m.Hide(self)
            if self.shown ~= false then
                self.shown = false
                if self.scripts.OnHide then self.scripts.OnHide(self) end
            end
        end
        return setmetatable(r, { __index = function(_, k) return m[k] or (type(k) == "string" and k:match("^%u") and function() end) or nil end })
    end
    local function fire(event, ...)
        for _, f in ipairs(W.frames) do
            if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
        end
    end
    local function listens(event)
        for _, f in ipairs(W.frames) do if f.events[event] then return true end end
        return false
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
    local function tick(n)
        for _ = 1, n or 1 do
            local f = NS.Arrow.frame
            W.now = W.now + 0.05
            if f and f.shown ~= false and f.scripts.OnUpdate then f.scripts.OnUpdate(f, 0.05) end
        end
    end
    local function stand(x, y) W.north, W.west = 500 - 10 * y, 500 - 10 * x end
    -- Walks there: the arrow looks on the way.
    local function walk(x, y)
        local x0, y0 = (500 - W.west) / 10, (500 - W.north) / 10
        for k = 1, 20 do
            stand(x0 + (x - x0) * k / 20, y0 + (y - y0) * k / 20)
            tick(4)
        end
        wait(0)
    end

    -- A task: kind from the actions, text "step.idx".
    local function t(step, idx, x, y, actions, more)
        more = more or {}
        local kind = more.kind
        if not kind then
            -- In the field unless a case says "stop": there the order is free, which is what most cases here are about.
            -- The people of a town have cases of their own (streets()).
            kind = actions[1] and 2 or 3
        end
        return { "p1:" .. step, idx, kind, 1411, x, y, actions, more.text or (step .. "." .. idx), more.deps, more.filter, more.sim }
    end

    local function world(opts)
        W = { frames = {}, timers = {}, now = 100, level = 5, log = {}, done = {}, quests = {}, steps = {}, north = 0, west = 0, heard = {}, chat = {} }
        for k, v in pairs(opts) do W[k] = v end
        CreateFrame = function()
            local f = region()
            W.frames[#W.frames + 1] = f
            return f
        end
        DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) W.chat[#W.chat + 1] = text end }
        UnitPosition = function()
            if W.lost then return nil end
            return W.north, W.west, 0, W.instance or 1
        end
        GetPlayerFacing = function() return 0 end
        UnitOnTaxi = function() return W.taxi == true end
        IsInInstance = function() return false end
        UnitIsDeadOrGhost = function() return false end
        InCombatLockdown = function() return W.combat == true end
        UnitRace = function() return W.race or "Orc", W.race or "Orc" end
        UnitClass = function() return "Warrior", "WARRIOR" end
        UnitLevel = function() return W.level end
        UnitXP = function() return W.xp or 0 end
        UnitFactionGroup = function() return "Horde" end
        GetBindLocation = function() return W.bind or "Nowhere" end
        GetTime = function() return W.now end
        UnitExists = function(unit) return W.talking == unit end
        UnitGUID = function(unit) return W.talking == unit and W.guid or nil end
        CreateVector2D = function(x, y) return { GetXY = function() return x, y end } end
        C_Timer = { After = function(s, fn) W.timers[#W.timers + 1] = { W.now + s, fn } end }
        C_Map = { GetMapWorldSize = function() return 1000, 1000 end,
            GetWorldPosFromMapPos = function() return 1, CreateVector2D(0, 0) end, GetMapInfo = function() end }
        C_QuestLog = {
            IsQuestFlaggedCompleted = function(q) return W.done[q] == true end,
            GetLogIndexForQuestID = function(q) return W.log[q] and 1 or nil end,
            ReadyForTurnIn = function(q) return W.log[q] ~= nil and W.log[q].ready == true end,
            GetQuestObjectives = function(q) return W.log[q] and W.log[q].objectives or {} end,
        }
        C_PlayerInfo = W.difficulty and { GetContentDifficultyQuestForPlayer = function(q) return W.difficulty[q] end } or nil
        C_TaxiMap = nil
        GetNumGroupMembers = function() return W.party or 0 end
        C_GossipInfo = { GetAvailableQuests = function() return W.gossip or {} end }
        loadstring = COMPILE and compile or nil
    end

    local function boot(saved)
        NS = {}
        ForeverGuideDB, ForeverGuideCharDB = {}, saved
        for _, file in ipairs(tocFiles()) do
            if file ~= "Data/Index.lua" or W.realData then assert(loadfile(ROOT .. "/" .. file))("ForeverGuide", NS) end
        end
        local parts = dofile(ROOT .. "/tests/modules.lua")(ROOT, W.realData and NS.data or { order = {} })
        if not W.realData then
            NS.data = { starts = { Orc = "p1" }, chains = { p1 = { "p1", "p2" } }, handoff = "handoff",
                packs = { p1 = { "One", 1, 10, "p2", 100, "p1" }, p2 = { "Two", 10, 20, "handoff", 100, "p2" } } }
            local builders = {
                p1 = function() return { title = "One", steps = W.steps, tasks = W.tasks, quests = W.quests, npcs = W.npcs, areas = W.areas } end,
                p2 = function()
                    local rows = {}
                    for k = 1, 10 do
                        rows[k] = t("z" .. k, 1, 50, 50, { { "A", 900 + k } })
                        rows[k][1] = "p2:z" .. k
                    end
                    return { title = "Two", steps = {}, tasks = rows, quests = {} }
                end,
            }
            C_AddOns.LoadAddOn = function(name)
                local id = name:match("^ForeverGuide_(.+)$")
                if builders[id] then
                    NS.packs[id] = builders[id]
                    return true
                end
                return id ~= "UI" and parts.part(id) or nil -- the window has its own tests
            end
        else
            C_AddOns.LoadAddOn = parts.load
        end
        fire("ADDON_LOADED", "ForeverGuide")
        fire("PLAYER_ENTERING_WORLD")
        fire("QUEST_LOG_UPDATE")
        wait(6)
        P = NS.Progress
        NS.Loader.part("Planner")
        L = NS.Planner
        L.listen(function(what, arg) W.heard[#W.heard + 1] = what .. (arg and ":" .. arg or "") end)
        L.start()
        wait(0)
    end
    local function login(opts)
        world(opts)
        stand(opts.x or 50, opts.y or 50)
        boot(opts.saved)
    end
    local function relog()
        W.frames, W.timers, W.heard = {}, {}, {}
        boot(ForeverGuideCharDB)
    end
    local function at()
        local row = L.current()
        return row and row[8] or nil
    end
    local function target()
        local x = select(5, NS.Arrow.text())
        return x and x[5] and x[5][8] or nil
    end
    local function heard(what)
        for _, h in ipairs(W.heard) do if h == what then return true end end
        return false
    end
    local function accept(...)
        for _, q in ipairs({ ... }) do
            W.log[q] = { objectives = { { finished = false, numFulfilled = 0, numRequired = 5 } } }
            fire("QUEST_ACCEPTED", q)
        end
        fire("QUEST_LOG_UPDATE")
        wait(0.3)
    end
    local function ready(q)
        W.log[q].ready = true
        fire("QUEST_LOG_UPDATE")
        wait(1.3)
    end
    local function turnin(q)
        W.log[q], W.done[q] = nil, true
        fire("QUEST_REMOVED", q)
        fire("QUEST_TURNED_IN", q)
        fire("QUEST_LOG_UPDATE")
        wait(0.3)
    end
    local function abandon(q)
        W.log[q] = nil
        fire("QUEST_REMOVED", q)
        fire("QUEST_LOG_UPDATE")
        wait(61)
    end
    local function levelTo(n)
        W.level = n
        fire("PLAYER_LEVEL_UP", n)
        wait(0.5)
    end
    local function row(text)
        for _, r in ipairs(P.route().tasks) do if r[8] == text then return r end end
    end
    local function state(text)
        for i = 1, L.count() do
            local r, st, x = L.row(i)
            if r[8] == text then return st .. (x and ":" .. x or "") end
        end
    end
    local function keys(list)
        local out = {}
        for k, r in ipairs(list or {}) do out[k] = tostring(r.name or r.quest) .. "/" .. tostring(r.steps or r.level) end
        return table.concat(out, " ")
    end
    local function Q(n, level, req, pre) return { level or 5, req or 1, "Q" .. n, pre } end
    local QUESTS = {}
    for q = 1, 30 do QUESTS[q] = Q(q) end

    -- A town stop of four, then a field step and the hand-ins.
    local function town(more)
        local o = { quests = QUESTS, tasks = {
            t("town", 1, 50, 50, { { "A", 1 } }), t("town", 2, 60, 50, { { "A", 2 } }), t("town", 3, 70, 50, { { "A", 3 } }),
            t("town", 4, 52, 50, { { "A", 4 } }),
            t("field", 1, 80, 80, { { "C", 1 } }), t("field", 2, 60, 60, { { "C", 2 } }),
            t("back", 1, 50, 50, { { "T", 1 } }), t("back", 2, 60, 50, { { "T", 2 }, { "A", 5 } }),
            t("end", 1, 50, 50, { { "A", 6 } }),
        } }
        for k, v in pairs(more or {}) do o[k] = v end
        return o
    end

    -- The people of a town: the shortest walk through all of them, one at a time (plan §7.1).
    local function streets()
        local function stop(step, idx, x, actions)
            return t(step, idx, x, 50, actions, { kind = 1 })
        end
        local function seq()
            local cur, out = select(10, L.at()), {}
            for _, p in ipairs(cur and cur.seq or {}) do out[#out + 1] = P.route().tasks[p[1]][8] end
            return table.concat(out, " ")
        end
        -- Written: 60, 52, 40.2 (takes 8), 40 (hands in 7); the next group at 70. The player at 50.
        local function street()
            return town({ log = { [7] = { ready = true, objectives = {} } }, tasks = {
                stop("town", 1, 60, { { "A", 1 } }), stop("town", 2, 52, { { "A", 2 } }), stop("town", 3, 40.2, { { "A", 8 } }),
                stop("town", 4, 40, { { "T", 7 } }), stop("out", 1, 70, { { "A", 9 } }) } })
        end
        login(street())
        is(at(), "town.4", "the walk starts where it is shortest: neither the first written nor the nearest")
        is(target(), "town.4", "and the arrow points at it")
        local _, _, _, _, _, n = L.at()
        is(n, 4, "all four can be done now")
        is(seq(), "town.3 town.2 town.1", "then the rest of the walk, one person after the other, towards the next place")
        turnin(7)
        is(at(), "town.3", "at one person, the hand-in comes before what is taken")
        L.nearest()
        is(at(), "town.2", "asked for the nearest: the nearest of all that can be done")
        accept(2)
        is(at(), "town.3", "it is done: the walk again")
        L.go(row("town.1"))
        is(at(), "town.1", "one the player picked")
        accept(1)
        is(at(), "town.3", "and back to the walk after it")
        accept(8)
        is(at(), "out.1", "when the town is done, the next group")
        -- A stop whose quest needs a higher level is not in the walk.
        local o = street()
        o.quests = {}
        for k, v in pairs(QUESTS) do o.quests[k] = v end
        o.quests[2] = Q(2, 8, 7)
        login(o)
        check(at() == "town.4" and state("town.2") ~= "can", "planner: a stop whose quest needs a higher level is passed over")
        -- A breadcrumb is handed in before the quest it leads to is taken, however near that one is.
        local crumbs = {}
        for k, v in pairs(QUESTS) do crumbs[k] = v end
        crumbs[11] = { 5, 1, "Q11", nil, nil, nil, 12 }
        login(town({ x = 45, quests = crumbs, log = { [11] = { ready = true, objectives = {} } }, tasks = {
            stop("b", 1, 40, { { "A", 12 } }), stop("b", 2, 60, { { "T", 11 } }), stop("out", 1, 70, { { "A", 9 } }) } }))
        is(at(), "b.2", "a breadcrumb's hand-in comes first")
        turnin(11)
        is(at(), "b.1", "then the quest it leads to")
        -- Two walks of about the same length: the arrow does not flip between them.
        login(town({ tasks = { stop("s", 1, 40, { { "A", 1 } }), stop("s", 2, 60, { { "A", 2 } }), t("out", 1, 50, 70, { { "A", 9 } }, { kind = 1 }) } }))
        is(at(), "s.1", "of two walks as long, one")
        walk(50.6, 50)
        is(at(), "s.1", "a few yards do not turn the arrow")
        walk(53, 50)
        is(at(), "s.2", "a walk that is a good deal shorter does")
        walk(52, 50)
        is(at(), "s.2", "and it does not flip back")
    end

    local function stops()
        login(town({ x = 69 }))
        is(at(), "town.3", "the walk starts at the end of the street the player is at")
        is(target(), "town.3", "and the arrow points at it")
        local _, held, why = L.current()
        check(not held and why == "group", "planner: it says that it is not the next one of the route")
        is(P.current()[8], "town.1", "the route's own next task stays where it was")
        accept(3)
        is(at(), "town.2", "then the nearest of the others")
        accept(2)
        stand(60, 50)
        P.recompute(true)
        is(at(), "town.4", "from where the player stands")
        accept(4)
        is(at(), "town.1", "and the last one")
        accept(1)
        is(at(), "field.1", "when the group is empty the cursor moves to the next one; in the field the loop that ends at the hand-in")
        check(heard("task") and heard("list"), "planner: listeners hear it")

        login(town({ x = 80, y = 80 }))
        check(at():find("^town") ~= nil, "planner: a task of a later group is never shown, however near")

        -- Movement: 8 yards, 15 yards of hysteresis.
        login(town({}))
        is(at(), "town.1", "standing at the first")
        walk(52.5, 50)
        is(at(), "town.1", "a walk that is only a little shorter from another one does not turn the arrow")
        walk(69, 50)
        is(at(), "town.3", "walking on, the next one")
        NS.Arrow.onMove("test", 8, function() end)
        tick(20)
        local heardBefore = #W.heard
        walk(69.4, 50)
        is(#W.heard, heardBefore, "a few steps are no reason to look")
        W.taxi = true
        fire("PLAYER_CONTROL_LOST")
        stand(50, 50)
        tick(50)
        is(at(), "town.3", "asleep on a flight")
        W.taxi = false
        fire("PLAYER_CONTROL_GAINED")
        wait(2)
        tick(50)
        is(at(), "town.1", "awake after it")
        NS.Arrow.show(false)
        walk(70, 50)
        is(at(), "town.1", "asleep while the arrow is off")
        accept(2)
        is(at(), "town.3", "but a quest is reason enough")

        login(town({ lost = true }))
        is(at(), "town.1", "without a position: the route's own order")
        accept(1)
        is(at(), "town.2", "and on")
        login(town({ instance = 571, x = 69 }))
        is(at(), "town.1", "on another continent too")

        -- Dependencies.
        local function dep()
            return town({ x = 69, tasks = {
                t("a", 1, 50, 50, { { "A", 1 } }), t("a", 2, 60, 50, { { "A", 2 } }, { deps = { 1 } }), t("a", 3, 70, 50, { { "A", 3 } }, { deps = { 1 } }),
                t("b", 1, 50, 50, { { "A", 9 } }),
            } })
        end
        login(dep())
        is(at(), "a.1", "what others depend on comes first")
        accept(1)
        is(at(), "a.3", "then the nearest of those")
        local deps = dep()
        deps.tasks[1][7] = { { "A", 1, f = { { "r:Tauren" } } } }
        login(deps)
        is(at(), "a.3", "a dependency that was filtered out for this character is done")
        login(dep())
        L.tick(row("a.1"), true)
        is(at(), "a.3", "a tick by hand opens what depends on it")
        login(dep())
        L.skip()
        is(at(), "a.3", "a skipped one does not lock the rest")

        -- Order is free only where it is proven.
        local function ordered(second, steps)
            return town({ x = 69, steps = steps or {}, tasks = { t("a", 1, 50, 50, { { "A", 1 } }), second, t("a", 3, 70, 50, { { "A", 3 } }), t("b", 1, 1, 1, { { "A", 4 } }) } })
        end
        login(ordered(t("a", 2, 69, 50, { { "A", 2 } }, { text = "then go there" })))
        is(at(), "a.1", "a text that says then keeps its place")
        accept(1)
        is(at(), "then go there", "and what comes after it waits")
        accept(2)
        is(at(), "a.3", "until it is done")
        for _, word in ipairs({ "after", "Then", "before", "last", "first", "once", "Until" }) do
            login(ordered(t("a", 2, 69, 50, { { "A", 2 } }, { text = "x " .. word .. " y" })))
            is(at(), "a.1", "so does one that says " .. word)
        end
        login(ordered(t("a", 2, 69, 50, { { "A", 2 } }, { text = "learn First Aid, at the Afterglow" })))
        is(at(), "learn First Aid, at the Afterglow", "First Aid and parts of words do not count")
        login(ordered(t("a", 2, 69, 50, { { "A", 2 } }, { text = "a.1" })))
        is(L.current()[2], 3, "of two tasks with one line the second waits for the first; the free one is the nearest")
        accept(3)
        is(L.current()[2], 1, "the first of them comes first")
        for _, case in ipairs({ { {}, 3 }, { { { "S", "Brill" } }, 3 }, { { { "Y", "Brill" } }, 1 }, { { { "X", 9 } }, 2 }, { { { "U", 1 }, { "A", 2 } }, 1 } }) do
            login(ordered(t("a", 2, 69, 50, case[1], { kind = case[2] })))
            is(at(), "a.1", "a task made of " .. (case[1][1] and case[1][1][1] or "nothing") .. " keeps its place")
        end
        login(ordered(t("a", 2, 69, 50, { { "A", 2 } }), { ["p1:a"] = { flags = "S" } }))
        is(at(), "a.1", "so does everything in a step the route marks as ordered")
        login(ordered(t("a", 2, nil, nil, { { "A", 2 } })))
        is(at(), "a.1", "and a task without a place")

        local quests = {}
        for k, v in pairs(QUESTS) do quests[k] = v end
        quests[2] = Q(2, 8, 7)
        login(town({ x = 60, quests = quests }))
        check(at() ~= "town.2", "planner: a quest that cannot be taken yet is not first")
        accept(1, 3, 4)
        is(at(), "town.2", "but it is shown when nothing else is left")
        relog()
        is(at(), "town.2", "a relog plans the same")
    end

    -- Too hard, put off, back.
    local function levels()
        local quests = {}
        for k, v in pairs(QUESTS) do quests[k] = v end
        quests[1], quests[2], quests[7] = Q(1, 10), Q(2, 8), Q(7, 5, 1, { 1 })
        local function field(more)
            local o = { quests = quests, level = 5, x = 80, y = 80, log = { [1] = {}, [2] = {}, [3] = {} }, tasks = {
                t("f", 1, 80, 80, { { "C", 1 } }, { sim = 9 }), t("f", 2, 70, 70, { { "C", 2 } }, { sim = 8 }), t("f", 3, 20, 20, { { "C", 3 } }, { sim = 5 }),
                t("g", 1, 50, 50, { { "T", 1 }, { "A", 7 } }, { sim = 9 }), t("g", 2, 51, 50, { { "T", 2 } }, { sim = 9 }), t("g", 3, 52, 50, { { "T", 3 } }, { sim = 9 }),
                t("h", 1, 50, 50, { { "C", 7 } }, { sim = 9 }), t("i", 1, 50, 50, { { "A", 8 } }, { sim = 9 }), t("j", 1, 50, 50, { { "A", 10 } }, { sim = 9 }),
            }, saved = { sure = true, cursor = { pack = "p1", step = "p1:f", idx = 1 } } }
            for k, v in pairs(more or {}) do o[k] = v end
            return o
        end
        login(field())
        is(at(), "f.3", "what is too hard is put off, also when it is the nearest")
        is(keys(L.postponed()), "Q2/6 Q1/8", "with the level it needs")
        check(heard("later:Q1") and heard("later:Q2"), "planner: the UI is told")
        is(state("f.1"), "later:8", "the list says later, needs level 8")
        is(state("g.1"), "later:8", "its turn-in waits with it")
        is(#P.behind(), 0, "it does not count as skipped")
        is(select(2, L.behind()), 0, "nor is it behind you")
        ready(3)
        is(at(), "g.3", "the route goes on without it")
        turnin(3)
        is(at(), "i.1", "its turn-ins and what follows from it are passed")
        check(not P.finished(), "planner: nothing is stuck and nothing finished")
        relog()
        is(at(), "i.1", "a relog remembers it")
        is(keys(L.postponed()), "Q2/6 Q1/8", "all of it")
        levelTo(6)
        check(heard("back:Q2") and not heard("back:Q1"), "planner: at the level it comes back by itself")
        is(keys(L.postponed()), "Q1/8", "the other one still waits")
        is(at(), "i.1", "the position does not move")
        is(keys((L.behind())), "Q2/2", "it is behind you, with its two steps")
        check(L.behind()[1].back == true, "planner: labelled as fitting now")
        check(L.go(L.behind()[1]), "planner: Go")
        is(at(), "f.2", "leads there")
        ready(2)
        is(at(), "g.2", "then its turn-in")
        turnin(2)
        check(heard("caughtup"), "planner: all caught up")
        is(at(), "i.1", "and back to the route")
        levelTo(8)
        is(keys((L.behind())), "Q1/2", "the last one comes back too")
        L.go(1)
        is(at(), "f.1", "go takes a quest id")
        ready(1)
        is(at(), "g.1", "on to its turn-in")
        turnin(1)
        is(at(), "g.1", "a task is done when all of it is")
        accept(7)
        is(at(), "h.1", "what follows from it joins the catch-up")

        login(field({ level = 7 }))
        is(#L.postponed() .. " " .. at(), "1 f.2", "a level below the route's is near enough: it sends a level 8 to f.2")
        login(field({ level = 8 }))
        is(#L.postponed(), 0, "where the route sends a character of this level nothing is put off")
        login(field({ level = 6 }))
        is(keys(L.postponed()), "Q1/8", "four levels above, and two below the route: put off")
        login(field({ difficulty = { [1] = 2, [2] = 4, [3] = 0 } }))
        is(keys(L.postponed()), "Q2/6", "the client's own difficulty wins for a quest in the log")
        login(field({ steps = { ["p1:f"] = { flags = "E" } } }))
        is(keys(L.postponed()), "Q1/6", "very hard is fine where the route has elites, impossible is not")
        login(field({ steps = { ["p1:f"] = { flags = "D" } }, saved = { sure = true, dungeons = true, cursor = { pack = "p1", step = "p1:f", idx = 1 } } }))
        is(#L.postponed(), 0, "a dungeon the player asked for is never put off")
        login(field())
        L.go(1)
        is(at(), "f.1", "the player wants it now")
        relog()
        is(keys(L.postponed()), "Q2/6", "and it is not put off again")
        login(field())
        ready(1)
        is(keys(L.postponed()), "Q2/6", "done anyway: no longer put off")
        -- Everything left is put off: the next guide starts, and it comes along.
        login(field({ tasks = { t("f", 1, 80, 80, { { "C", 1 } }, { sim = 9 }), t("g", 1, 50, 50, { { "T", 1 } }, { sim = 9 }) } }))
        wait(1)
        check(at() == "z1.1" and P.route().id == "p2", "planner: a guide whose rest is put off is finished")
        is(keys(L.postponed()), "Q1/8", "what was put off is not forgotten")
        levelTo(8)
        is(keys((L.behind())), "Q1/2", "and comes back in the next guide")
        is(L.behind()[1].guide, "One", "its guide is named")
        L.go(L.behind()[1])
        is(at(), "f.1", "which leads back to it")
    end

    -- Skipped, Behind you, catch-up.
    local function behind()
        login(town({ x = 69 }))
        is(at(), "town.3", "before the skip")
        check(L.skip(), "planner: skip")
        check(at() == "town.2" and P.current()[8] == "town.1", "planner: only the task on show is skipped")
        is(state("town.3"), "skipped", "the list says so")
        is(keys((L.behind())), "Q3/1", "it is behind you at once")
        relog()
        is(state("town.3"), "skipped", "also after a relog")
        check(L.undo() == false, "planner: nothing to undo after it")
        accept(1, 2, 4)
        is(at(), "field.1", "the group is left without it")
        is(next(ForeverGuideCharDB.skipped), nil, "the cursor is past it: no mark is kept")
        is(keys((L.behind())), "Q3/1", "and it stays behind you")

        login(town({ x = 69 }))
        L.skip()
        check(L.undo(), "planner: undo")
        is(at(), "town.3", "brings it back")
        is(select(2, L.behind()), 0, "and nothing is behind you")

        -- A skipped task must not come back when an earlier one of the group stays blocked.
        login(town({ tasks = { t("a", 1, 50, 50, { { "A", 1 } }), t("a", 2, 50, 51, { { "C", 1 } }), t("a", 3, 50, 52, { { "A", 2 } }),
            t("b", 1, 50, 50, { { "A", 3 } }), t("c", 1, 50, 50, { { "A", 4 } }) } }))
        L.skip()
        is(at(), "a.3", "its objective is blocked")
        L.skip()
        is(at(), "b.1", "the next group")
        P.recompute(true)
        is(at(), "b.1", "and it stays there")
        accept(3)
        is(at(), "c.1", "and goes on")
        is(keys((L.behind(9))), "Q2/1 Q1/2", "both are behind, newest first, a quest with all its steps")
        local r = L.behind(9)[2]
        check(r.task[8] == "a.1" and r.yards and math.abs(r.yards) < 1 and r.minutes == 2, "planner: with distance and minutes")

        -- Travel the player is past is nothing to go back for; a job without a quest is.
        login({ quests = QUESTS, tasks = { t("fly", 1, 90, 90, { { "Y", "Tarren Mill" } }), t("to-x", 1, 90, 90, {}),
            t("train", 1, 80, 80, {}), t("a", 1, 50, 50, { { "A", 1 } }), t("b", 1, 10, 10, { { "A", 2 } }) } })
        for _ = 1, 3 do
            L.skip()
            check((L.change.travel or false) == (at() ~= "a.1"), "planner: a skip of travel is told apart")
        end
        accept(1)
        is(at(), "b.1", "past the travel")
        is(keys((L.behind(9))), "train.1/1", "travel is not behind you, training is")
        L.go(L.behind(9)[1])
        is(at(), "train.1", "nor does the catch-up lead there")
        L.skip()
        is(at(), "b.1", "and it ends without it")

        -- Catch-up: the picked one, then the others in route order, then back.
        local function skipped()
            login({ quests = QUESTS, tasks = { t("a", 1, 50, 50, { { "A", 1 } }), t("b", 1, 10, 10, { { "A", 2 } }), t("c", 1, 20, 20, { { "A", 3 } }),
                t("d", 1, 30, 30, { { "R" } }), t("e", 1, 40, 40, { { "A", 4 } }), t("f", 1, 50, 50, { { "A", 5 } }), t("g", 1, 50, 50, { { "A", 6 } }) } })
            for _ = 1, 5 do L.skip() end
        end
        skipped()
        is(at(), "f.1", "five steps skipped")
        local rows, all = L.behind()
        is(keys(rows) .. " " .. all, "Q4/1 d.1/1 Q3/1 5", "behind you: the newest three of five")
        check(L.go(rows[3]), "planner: Go on the third")
        is(at(), "c.1", "the picked quest first")
        is(select(3, L.current()), "catchup", "it is a catch-up")
        is(target(), "c.1", "the arrow points there")
        is(P.current()[8], "f.1", "the route stays where it is")
        is(keys(L.catchup()), "Q3/1 Q1/1 Q2/1 d.1/1 Q4/1", "then the others in route order")
        relog()
        is(at(), "c.1", "it survives a relog")
        accept(3)
        is(at(), "a.1", "not back to the route after one")
        L.skip()
        is(at(), "b.1", "Skip quest: not in this catch-up")
        is(keys(L.catchup()), "Q2/1 d.1/1 Q4/1", "and gone from its list")
        check(L.undo() and at() == "a.1", "planner: which can be undone")
        L.skip()
        accept(2)
        is(at(), "d.1", "a step without quests is one too")
        L.tick()
        is(at(), "e.1", "ticked by hand")
        check(not heard("caughtup"), "planner: not done yet")
        accept(4)
        check(heard("caughtup") and at() == "f.1", "planner: all caught up, back on the route")
        is(keys((L.behind())), "Q1/1", "what was skipped again is still behind you")
        skipped()
        L.go(row("b.1"))
        is(at(), "b.1", "clicking an earlier step starts the catch-up there")
        L.stop()
        is(at(), "f.1", "Stop ends it")
        L.go(row("a.1"))
        accept(6)
        is(at(), "a.1", "what happens on the route does not end it")
        check(L.go(row("g.1")) == false and at() == "a.1", "planner: a done step cannot be picked")

        -- The list: a later step moves the position, one of the group is shown.
        login(town({}))
        is(state("town.1") .. " " .. state("town.3") .. " " .. state("field.1") .. " " .. state("end.1"), "now can blocked:1 open", "states of the list")
        local out = L.rows(1, 2, {})
        check(out[1] == row("town.1") and out[2] == "now" and out[4] == row("town.2") and out[5] == "can", "planner: rows of the list at once")
        check(L.go(row("town.3")) and at() == "town.3", "planner: a stop of the group that is picked is shown")
        walk(52, 50)
        is(at(), "town.3", "and stays, whatever is nearer")
        accept(3)
        is(at(), "town.4", "until it is done")
        check(L.go(row("end.1")) and at() == "end.1", "planner: a later step moves the position")
        check(L.undo() and at() == "town.4", "planner: and back")

        -- A quest that was abandoned.
        login(town({}))
        accept(1, 2, 3, 4)
        is(at(), "field.2", "abandoning: in the field")
        abandon(3)
        is(at(), "field.2", "an abandoned quest does not move the position")
        check(L.behind()[1].name == "Q3" and L.behind()[1].abandoned == true, "planner: it is behind you, labelled")
        accept(3)
        is(select(2, L.behind()), 0, "taken again it is not")
        ready(1)
        abandon(2)
        is(at(), "town.2", "the one on show is offered again")
        accept(2)
        is(at(), "field.2", "and the route goes on")

        -- Everything left needs a skipped quest.
        login({ quests = QUESTS, tasks = { t("a", 1, 50, 50, { { "A", 1 } }), t("b", 1, 50, 50, { { "C", 1 } }), t("c", 1, 50, 50, { { "T", 1 } }) } })
        L.skip()
        is(at(), nil, "everything left needs the skipped quest")
        check(not P.finished(), "planner: that is not the end")
        check(L.skip(), "planner: skip")
        wait(1)
        is(at(), "z1.1", "goes on with the next guide")
        is(keys((L.behind())), "Q1/3", "and the quest comes along, with all its steps")
        L.go(L.behind()[1])
        is(at(), "a.1", "a task of a guide that is gone")
        accept(1)
        wait(0.3)
        is(at(), "b.1", "its objective")
        ready(1)
        is(at(), "c.1", "its turn-in")
        turnin(1)
        wait(0.3)
        check(heard("caughtup") and at() == "z1.1", "planner: caught up")
    end

    -- Proof, calm advancing, undo.
    local OPEN = { "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE" }
    local CLOSE = { "GOSSIP_CLOSED", "QUEST_FINISHED", "MERCHANT_CLOSED", "TRAINER_CLOSED", "TAXIMAP_CLOSED" }
    local function windows()
        local function everything()
            local out = { tostring(at()), tostring(P.current() and P.current()[8]), tostring(P.count), tostring(P.touched), ForeverGuideCharDB.cursor.step }
            for i = 1, L.count() do out[#out + 1] = select(2, L.row(i)) end
            for k in pairs(ForeverGuideCharDB.ticks) do out[#out + 1] = k end
            for k in pairs(ForeverGuideCharDB.skipped) do out[#out + 1] = k end
            return table.concat(out, " ")
        end
        for _, case in ipairs({ { 50, "town.1" }, { 69, "town.3" } }) do
            login(town({ x = case[1], npcs = " n1234a1t1 " }))
            local before = everything()
            for _, open in ipairs(OPEN) do
                for _, close in ipairs(CLOSE) do
                    W.talking, W.guid = "npc", "Creature-0-1-1-1-1234-00001"
                    fire(open, 1)
                    wait(0.5)
                    L.talk()
                    W.talking = nil
                    fire(close)
                    wait(0.5)
                end
            end
            fire("MERCHANT_SHOW")
            fire("TRAINER_SHOW")
            fire("TAXIMAP_OPENED")
            fire("TAXIMAP_CLOSED")
            wait(3)
            is(everything(), before, "opening and closing every window changes nothing at " .. case[2])
        end
        local QUEST = { ready = true, objectives = {} }
        login(town({ log = { [1] = QUEST, [2] = QUEST, [3] = {}, [4] = {} } }))
        is(at(), "back.1", "at the turn-in")
        W.talking = "questnpc"
        fire("QUEST_PROGRESS")
        fire("QUEST_COMPLETE")
        wait(1)
        W.talking = nil
        fire("QUEST_FINISHED")
        wait(1)
        is(at(), "back.1", "closing the reward screen turns nothing in")

        -- Calm: the card stays until the conversation is over.
        local function talkDone(how)
            login(town({}))
            W.talking = "npc"
            fire("GOSSIP_SHOW")
            accept(1)
            check(at() == "town.1" and select(2, L.current()) == true, "planner: done while talking: the card shows the check mark (" .. how .. ")")
            is(target(), "town.1", "and the arrow stays")
            is(P.status(row("town.1")), "done", "the progress itself does not wait")
        end
        talkDone("close")
        check(listens("GOSSIP_CLOSED"), "planner: the window's end is waited for")
        W.talking = "questnpc"
        fire("GOSSIP_CLOSED")
        wait(1)
        is(at(), "town.1", "a window that follows another: still talking")
        W.talking = nil
        fire("QUEST_FINISHED")
        wait(0.4)
        check(at() == "town.4" and not select(2, L.current()), "planner: the window is closed: the next stop")
        talkDone("walk")
        tick(5)
        walk(50.4, 50)
        is(at(), "town.1", "a step aside is not leaving")
        walk(51, 50)
        is(at(), "town.4", "walking off is")
        talkDone("no event")
        W.talking = nil
        wait(2.5)
        is(at(), "town.4", "a client that does not tell that the window closed")
        talkDone("burst")
        local changes = 0
        L.listen(function(what) if what == "task" then changes = changes + 1 end end)
        accept(2, 3, 4)
        is(changes, 0, "quests accepted in a row do not change the card")
        W.talking = nil
        fire("GOSSIP_CLOSED")
        wait(1)
        check(changes == 1 and at() == "field.2", "planner: it changes once, when the window closes")
        login(town({}))
        accept(1)
        is(at(), "town.4", "nobody to talk to: at once")
        login(town({}))
        W.talking = "npc"
        L.tick()
        is(at(), "town.4", "a tick by hand does not wait")

        -- Registered only while needed.
        login(town({}))
        check(listens("GOSSIP_SHOW") and listens("QUEST_DETAIL"), "planner: windows are listened to while the group has quests to take")
        accept(1, 2, 3, 4)
        check(not listens("GOSSIP_SHOW") and not listens("GOSSIP_CLOSED") and not listens("QUEST_DETAIL"), "planner: and not in the field")
        ready(1)
        ready(2)
        check(listens("GOSSIP_SHOW"), "planner: and again for the hand-ins")

        -- What to do here.
        login(town({ npcs = " n1234a1a2t5 o55a3 n9t1 ", gossip = { { questID = 77, title = "Stranger" }, { questID = 1, title = "Q1" } } }))
        is(L.talk(), nil, "nobody is there")
        W.talking, W.guid = "npc", "Creature-0-1-1-1-1234-00001"
        fire("GOSSIP_SHOW")
        check(heard("talk"), "planner: a window opens")
        local talk = L.talk()
        is(table.concat(talk.accept, " ") .. "|" .. table.concat(talk.turnin, " ") .. "|" .. table.concat(talk.other, " "), "Q1 Q2||Stranger",
            "what to take from this NPC, and what is not on the route")
        accept(1)
        is(table.concat(L.talk().accept, " "), "Q2", "what was taken is gone from it")
        W.guid = "GameObject-0-1-1-1-55-00001"
        is(table.concat(L.talk().accept, " "), "Q3", "an object")
        W.guid = "Creature-0-1-1-1-9-00001"
        is(table.concat(L.talk().later, " ") .. "|" .. table.concat(L.talk().accept, " "), "Q1|", "somebody whose quests come later in the guide")
        W.guid = "Creature-0-1-1-1-123-00001"
        is(table.concat(L.talk().accept, " "), "", "an id that only begins like it is somebody else")
        W.guid = "Player-1-0000001"
        is(L.talk(), nil, "a player")
        W.guid = nil
        is(L.talk(), nil, "no id")

        -- Undo of what was ticked by itself.
        login(town({}))
        accept(1)
        check(L.change and L.change.kind == "auto" and L.change.tasks[1][8] == "town.1", "planner: an automatic tick can be undone")
        check(L.undo(), "planner: undo")
        check(at() == "town.1" and P.status(row("town.1")) == "open", "planner: it is open again, against what the game says")
        fire("QUEST_LOG_UPDATE")
        wait(1)
        is(at(), "town.1", "and stays open")
        ready(1)
        is(P.status(row("town.1")), "done", "until the game changes that quest")
        login({ quests = QUESTS, tasks = { t("a", 1, 50, 50, { { "A", 1 } }), t("b", 1, 50, 50, { { "A", 2 } }) } })
        accept(1)
        L.undo()
        is(at(), "a.1", "the position goes back too")
        check(L.undo() == false, "planner: once")
        login(town({}))
        accept(1, 4)
        is(#L.change.tasks, 2, "two at once are one change")
        L.undo()
        check(P.status(row("town.1")) == "open" and P.status(row("town.4")) == "open", "planner: undone together")
        login({ quests = QUESTS, tasks = { t("a", 1, 50, 50, { { "A", 1 } }) } })
        accept(1)
        wait(1)
        is(at(), "z1.1", "the last task of a guide")
        check(L.undo(), "planner: undo across the end of a guide")
        wait(1)
        check(at() == "a.1" and P.route().id == "p1", "planner: goes back into it")
        login(town({}))
        L.tick()
        is(at(), "town.4", "ticked by hand")
        check(L.undo() and at() == "town.1" and next(ForeverGuideCharDB.ticks) == nil, "planner: taken back")
        accept(2)
        L.tick(row("town.2"), false)
        is(P.status(row("town.2")), "open", "unticked by hand")
    end

    -- The chat, and a fight.
    local function rest()
        login(town({ x = 69 }))
        local function cmd(s)
            W.chat = {}
            NS.runCommand(s)
            wait(0.5)
            return table.concat(W.chat, "\n")
        end
        local function says(s, want) check(cmd(s):find(want, 1, true) ~= nil, "planner: /fg " .. s) end
        says("next", "town.3")
        says("skip", "town.2")
        says("behind", "Q3")
        says("go 1", "catching up: town.3")
        says("stop", "town.2")
        says("list", "skipped: town.3")
        says("done", "town.4")
        says("undo", "town.2")
        says("here", "talk to somebody")
        W.talking, W.guid = "npc", "Creature-0-1-1-1-1234-00001"
        says("here", "nothing to do")
        says("help", "/fg next")
        W.talking = nil
        login({ quests = QUESTS, tasks = { t("a", 1, 50, 50, { { "A", 1 } }) } })
        wait(3)
        check(NS.packs.p2 ~= nil and #(NS.Loader.list()) == 1, "planner: the next guide waits as its builder")
        local empty = false
        L.listen(function() empty = empty or at() == nil end)
        W.combat = true
        accept(1)
        wait(0.5)
        check(at() == "z1.1" and P.route().id == "p2", "planner: and is built at the change, also in a fight")
        check(not empty, "planner: the card is never empty meanwhile")
    end

    -- Whole runs: all starts, dungeons on and off, only what the planner says.
    local function play(task)
        for _, a in ipairs(task[7]) do
            local q = a[2]
            if a[1] == "A" then
                if not W.done[q] and not W.log[q] then W.log[q] = { objectives = {} } end
            elseif a[1] == "C" or (a[1] == "I" and a[4]) then
                q = a[1] == "C" and q or a[4]
                if not W.done[q] then W.log[q] = { ready = true, objectives = {} } end
            elseif a[1] == "T" then
                W.log[q], W.done[q] = nil, true
            elseif a[1] == "X" then
                W.level, W.xp = math.max(W.level, q), 1000000
                fire("PLAYER_LEVEL_UP", W.level)
            elseif a[1] == "H" then
                W.bind = q
            end
        end
        fire("QUEST_LOG_UPDATE")
        wait(0.5)
    end
    local function runs()
        -- One plain start and one with dungeons: each walk is the same code over the same guides.
        for _, pick in ipairs({ { "Orc", false }, { "Undead", true } }) do
            do
                local race, dungeons = pick[1], pick[2]
                login({ realData = true, race = race, level = 1, saved = { dungeons = dungeons } })
                local name = race .. (dungeons and " with dungeons" or "")
                local rounds, hand, moved, off, guides, lastTask, lastRoute, stuck, outOf = 0, 0, 0, 0, 0, nil, nil, nil, nil
                while L.current() and rounds < 5000 do
                    rounds = rounds + 1
                    local task, _, why = L.current()
                    local route = P.route()
                    if route.id ~= lastRoute then lastRoute, guides = route.id, guides + 1 end
                    if why == "group" then
                        moved = moved + 1
                        -- Never outside the step the route is at.
                        if not P.current() or task[1] ~= P.current()[1] then outOf = task[1] end
                    end
                    if task[5] then stand(task[5], task[6]) end
                    if task[11] and math.floor(task[11]) > W.level then
                        W.level = math.floor(task[11])
                        fire("PLAYER_LEVEL_UP", W.level)
                    end
                    if task == lastTask then
                        hand = hand + 1
                        L.tick()
                        wait(0.5)
                        if L.current() == task then
                            stuck = task[1]
                            break
                        end
                    else
                        play(task)
                    end
                    off = math.max(off, #L.postponed())
                    lastTask = task
                    if P.loading() then wait(3) end
                end
                check(not stuck and P.finished() and guides == #NS.data.chains[NS.data.starts[race]],
                    "planner: " .. name .. " plays 1-40 without a stuck task" .. (stuck and " (stuck at " .. stuck .. ")" or ""))
                check(not outOf, "planner: " .. name .. ": groups are never crossed" .. (outOf and " (" .. outOf .. ")" or ""))
                is(off, 0, name .. ": at the route's own levels nothing is put off")
                is(select(2, L.behind()), 0, name .. ": nothing is left behind")
                io.write(string.format("INFO planner, %s: %d rounds, %d by hand, %d not in authored order\n", name, rounds, hand, moved))
            end
        end
        -- Two levels below the route all the way: things are put off and come back, and the route still ends.
        for _, race in ipairs({ "Orc" }) do
            login({ realData = true, race = race, level = 1 })
            local rounds, lastTask, stuck, off, back = 0, nil, nil, 0, 0
            L.listen(function(what)
                if what == "later" then off = off + 1 end
                if what == "back" then back = back + 1 end
            end)
            while L.current() and rounds < 6000 do
                rounds = rounds + 1
                local task, _, why = L.current()
                if task[11] and why ~= "catchup" and math.floor(task[11]) - 2 > W.level then
                    levelTo(math.floor(task[11]) - 2)
                    local row1 = L.behind(1)[1]
                    if row1 and row1.back then L.go(row1) end
                    task = L.current()
                end
                if task and task[5] then stand(task[5], task[6]) end
                if task and task == lastTask then
                    L.tick()
                    wait(0.5)
                    if L.current() == task then
                        stuck = task[1]
                        break
                    end
                elseif task then
                    local level = W.level
                    play(task)
                    W.level = math.min(W.level, math.max(level, task[11] and math.floor(task[11]) or level))
                end
                lastTask = task
                if P.loading() then wait(3) end
            end
            check(not stuck and P.finished(), "planner: " .. race .. ", two levels below: plays 1-40 without a stuck task"
                .. (stuck and " (stuck at " .. stuck .. ")" or ""))
            check(off > 0 and back > 0, "planner: " .. race .. ": things are put off (" .. off .. ") and come back (" .. back .. ")")
        end
    end

    -- The field (plan §7.2): one loop over the places of what is open, each place what lies together, one at a time, ending
    -- where the quests are handed in. One percent is ten yards.
    local function loop()
        local function field(rows, more)
            local o = { quests = QUESTS, tasks = rows, log = {} }
            for q = 1, 12 do
                o.log[q] = { objectives = { { finished = false, numFulfilled = 0, numRequired = 5 }, { finished = false, numFulfilled = 0, numRequired = 5 } } }
            end
            rows[#rows + 1] = t("end", 1, 50, 50, { { "T", 1 } })
            for k, v in pairs(more or {}) do o[k] = v end
            login(o)
            NS.UI = { shown = true }
            return o
        end
        local function members()
            local trip, out = L.trip(), {}
            for k, m in ipairs(trip or {}) do out[k] = m.t[8] .. (m.open and "" or "+") end
            return table.concat(out, " ")
        end
        local function extra()
            local out = {}
            for k, m in ipairs((L.trip() or {}).also or {}) do out[k] = m.t[8] end
            return table.concat(out, " ")
        end
        local function objective(q, n)
            W.log[q].objectives[n].finished, W.log[q].objectives[n].numFulfilled = true, 5
            fire("QUEST_LOG_UPDATE")
            wait(1.3)
        end
        local function places()
            local cur, out = select(10, L.at()), {}
            for _, p in ipairs(cur and { cur, unpack(cur.seq) } or {}) do
                local names = {}
                for _, i in ipairs(p) do names[#names + 1] = P.route().tasks[i][8] end
                out[#out + 1] = table.concat(names, "+")
            end
            return table.concat(out, " ")
        end

        -- A camp of two (60 yards apart: one place), one east and one west; the hand-in in the north-east. The player in the
        -- camp's west. The nearest first would be the camp; the shortest loop goes west first.
        local function camps(more)
            return field({ t("f", 1, 50, 50, { { "C", 3, 1 } }), t("f", 2, 56, 50, { { "C", 2, 1 } }), t("f", 3, 80, 50, { { "C", 4, 1 } }),
                t("f", 4, 20, 50, { { "C", 5, 1 } }), t("back", 1, 85, 20, { { "T", 3 }, { "T", 2 } }, { kind = 1 }) }, more)
        end
        camps({ x = 45 })
        is(places(), "f.4 f.1+f.2 f.3", "places in the order of the shortest loop that ends at the hand-in")
        is(at(), "f.4", "the first of them is on show")
        is(target(), "f.4", "and the arrow points at it")
        walk(20, 50)
        walk(25, 50)
        is(at(), "f.4", "a place is not done when the player walks past it")
        objective(5, 1)
        is(at(), "f.1", "it is done when its counters are")
        is(members(), "f.1 f.2", "what lies together is one card")
        local id = L.trip().id
        objective(3, 1)
        is(at(), "f.2", "the place stays until all of its counters are done")
        check(members() == "f.1+ f.2" and L.trip().id == id, "planner: what is done stays on the card, ticked; it is the same card")
        objective(2, 1)
        is(at(), "f.3", "then the last place")
        objective(4, 1)
        is(at(), "back.1", "and the hand-in")

        -- Areas from the guide: 170 yards apart, but the monsters of one reach 120 yards around it.
        local function apart(areas)
            field({ t("k", 1, 50, 50, { { "C", 3, 1 } }), t("k", 2, 67, 50, { { "C", 2, 1 } }) }, { areas = areas })
            return members()
        end
        is(apart(nil), "", "two places without the guide's areas")
        is(apart(" 2.1:670,500,120;"), "k.1 k.2", "one where their monsters overlap")
        is(apart(" 2.0:670,500,120;"), "k.1 k.2", "an area of the whole quest counts for each objective")
        is(apart(" 2.2:670,500,120;"), "", "an area of another objective does not")
        local many = {}
        for k = 1, 7 do many[k] = t("k", k, 50 + k, 50, { { "C", k + 1, 1 } }) end
        field(many)
        is(members(), "k.1 k.2 k.3 k.4 k.5", "five at most")

        -- What does not share a place.
        local function middle(row, more)
            field({ t("k", 1, 50, 50, { { "C", 2, 1 } }), row, t("k", 3, 52, 50, { { "C", 3, 1 } }) }, more)
            return members()
        end
        local C = { { "C", 4, 1 } }
        is(middle(t("k", 2, 51, 50, C)), "k.1 k.2 k.3", "nothing separates")
        for name, row in pairs({
            ["a stop"] = t("k", 2, 51, 50, { { "A", 20 } }), ["the same text"] = t("k", 2, 51, 50, C, { text = "k.1" }),
            ["an escort"] = t("k", 2, 51, 50, C, { text = "Escort her." }), ["a cave"] = t("k", 2, 51, 50, C, { text = "Inside the cave." }),
            ["a quest that is missing"] = t("k", 2, 51, 50, { { "C", 25, 1 } }), ["what needs another of it"] = t("k", 2, 51, 50, C, { deps = { 1 } }),
        }) do
            is(middle(row), "k.1 k.3", name .. " is a place of its own")
        end
        for name, row in pairs({
            ["a way"] = t("k", 2, 51, 50, {}), ["no place"] = t("k", 2, nil, nil, C), ["an order"] = t("k", 2, 51, 50, C, { text = "Then this." }),
            ["experience"] = t("k", 2, 51, 50, { { "C", 4, 1 }, { "X", 30 } }, { kind = 2 }),
        }) do
            is(middle(row), "", name .. " keeps its place in the route: what comes after it waits")
        end
        for _, flag in ipairs({ "A", "S", "E", "D", "P" }) do
            is(middle(t("k", 2, 51, 50, C), { steps = { ["p1:k"] = { flags = flag } } }), "", "not in a step with the flag " .. flag)
        end

        -- Too hard (the player is 5): orange (8) waits alone, not with somebody; red (10) waits either way.
        local function hard(level, party)
            local quests = {}
            for q = 1, 30 do quests[q] = Q(q, q == 4 and level or 5) end
            return middle(t("k", 2, 51, 50, C), { quests = quests, party = party })
        end
        is(hard(8), "k.1 k.3", "an orange quest is put off when the player is alone")
        is(state("k.2"), "later:6", "and says when it comes back")
        is(hard(8, 2), "k.1 k.2 k.3", "with somebody it is not")
        is(hard(10, 2), "k.1 k.3", "a red one is, with somebody too")
        is(hard(10), "k.1 k.3", "and alone")

        -- Done, Skip and Back: the card; a row of the list: that row.
        local all = "k.1 k.2 k.3"
        local function camp() return field({ t("k", 1, 50, 50, { { "C", 3, 1 } }), t("k", 2, 54, 50, { { "C", 2, 1 } }), t("k", 3, 52, 52, { { "C", 2, 2 } }) }) end
        camp()
        is(members(), all, "a camp of three is one place")
        local before = NS.char.cursor
        L.tick()
        wait(0.3)
        check(P.status(row("k.1")) == "done" and P.status(row("k.2")) == "done" and P.status(row("k.3")) == "done", "planner: Done ticks the card")
        L.undo()
        wait(0.3)
        is(members(), all, "one Back takes it back")
        check(next(NS.char.ticks) == nil and NS.char.cursor.step == before.step and NS.char.cursor.idx == before.idx, "planner: nothing of it is left")
        L.skip()
        wait(0.3)
        is(at(), "end.1", "Skip leaves the card behind")
        L.undo()
        wait(0.3)
        check(members() == all and next(NS.char.skipped) == nil, "planner: and one Back brings it back")
        L.tick(row("k.2"), true)
        is(members(), "k.1 k.2+ k.3", "ticked in the list: only that")
        L.tick(row("k.2"), false)
        is(members(), all, "and back")
        NS.UI = nil
        L.tick()
        wait(0.3)
        check(P.status(row("k.2")) == "open" and P.status(row("k.1")) == "done", "planner: without the window only the task itself")

        -- No card.
        camp()
        NS.char.catchup.on, NS.char.skipped["p1:k#2"] = true, true
        L.update()
        is(L.trip(), nil, "none while catching up")
        camp()
        NS.char.reaccept = 2
        is(L.trip(), nil, "none while a quest is to be taken again")

        -- Also here: a hint on the card, not a place.
        local function ahead(row, more, between)
            local list = { t("k", 1, 50, 50, { { "C", 2, 1 } }, { sim = 5 }) }
            list[#list + 1] = between
            list[#list + 1] = row
            field(list, more)
            return extra()
        end
        local L1 = { { "C", 5, 1 } }
        is(ahead(t("l", 1, 70, 50, L1, { sim = 6 })), "l.1", "also here: what a later step wants")
        is(P.current()[8] .. at(), "k.1k.1", "also here: nothing else changes")
        for name, row in pairs({
            ["too far"] = t("l", 1, 76, 50, L1, { sim = 5 }), ["too high"] = t("l", 1, 51, 50, L1, { sim = 6.1 }),
            ["not taken"] = t("l", 1, 51, 50, { { "C", 25, 1 } }, { sim = 5 }), ["elites"] = t("l", 1, 51, 50, L1, { sim = 5, text = "Elites." }),
            ["an order"] = t("l", 1, 51, 50, L1, { sim = 5, text = "After that." }), ["the same"] = t("l", 1, 51, 50, { { "C", 2, 1 } }, { sim = 5 }),
        }) do
            is(ahead(row), "", "also here: not " .. name)
        end
        is(ahead(t("l", 1, 51, 50, L1, { sim = 5 }), nil, t("m", 1, 50, 50, { { "A", 20 } }, { kind = 1 })), "", "also here: not past a stop")
        is(ahead(t("l", 1, 51, 50, L1, { sim = 5 }), { steps = { ["p1:l"] = { flags = "E" } } }), "", "also here: no elites")
    end

    local ok, err = xpcall(function()
        for _, compiles in ipairs({ true, false }) do
            COMPILE = compiles
            io.write("INFO planner, text ", compiles and "compiled\n" or "not compiled\n")
            streets()
            stops()
            levels()
            behind()
            windows()
            rest()
            loop()
            if compiles then runs() end
        end
    end, debug.traceback)
    check(ok, "planner: " .. (ok and "no test broke" or tostring(err)))
    for _, k in ipairs(GLOBALS) do _G[k] = real[k] end
    C_AddOns.LoadAddOn = loadAddOn
end
