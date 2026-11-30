-- ForeverGuide progress tests (plan §7.4, §7.5, §12). Run by tests/run.lua.
-- Each case is a fresh login: the addon is loaded into a new namespace against a
-- scripted quest log and a fake clock.

return function(ROOT, tocFiles, check, widget)
    local W -- the world of the current case

    local realCreateFrame = CreateFrame
    function CreateFrame(kind)
        local f = widget(kind)
        W.frames[#W.frames + 1] = f
        return f
    end

    UnitRace = function() return W.race, W.race end
    UnitClass = function() return W.class, W.class:upper() end
    UnitLevel = function() return W.level end
    UnitXP = function() return W.xp end
    GetBindLocation = function() return W.bind end
    GetTaxiMapID = function() return 1414 end
    C_TaxiMap = { GetAllTaxiNodes = function() return W.nodes end }
    Enum = { FlightPathState = { Current = 0, Reachable = 1, Unreachable = 2 } }
    C_QuestLog = {
        IsQuestFlaggedCompleted = function(q) return W.done[q] == true end,
        GetLogIndexForQuestID = function(q) if W.log[q] then return 1 end end,
        ReadyForTurnIn = function(q) return W.log[q] ~= nil and W.log[q].ready == true end,
        GetQuestObjectives = function(q) return W.log[q] and W.log[q].objectives or {} end,
    }
    C_Timer = { After = function(s, fn) W.timers[#W.timers + 1] = { at = W.now + s, fn = fn } end }

    local function fire(event, ...)
        for _, f in ipairs(W.frames) do
            if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
        end
    end

    -- Runs every timer due within the next s seconds, in order.
    local function wait(s)
        local stop = W.now + s
        while true do
            local best
            for i, t in ipairs(W.timers) do
                if t.at <= stop and (not best or t.at < W.timers[best].at) then best = i end
            end
            if not best then break end
            local t = table.remove(W.timers, best)
            W.now = t.at
            t.fn()
        end
        W.now = stop
    end

    -- A small route: t(step, idx, actions, extra).
    local function t(step, idx, actions, extra)
        extra = extra or {}
        return { "p1:" .. step, idx, 1, 1411, 50, 50, actions, step .. "." .. idx, nil,
            extra.route or 3, extra.filter, extra.sim or 1 }
    end
    local function defaultTasks()
        return {
            t("a", 1, { { "A", 1 }, { "A", 2 } }),
            t("b", 1, { { "C", 1, 1 } }, { sim = 2 }),
            t("b", 2, { { "C", 2 } }, { sim = 2 }),
            t("c", 1, { { "R" } }, { sim = 3 }),
            t("d", 1, { { "T", 1 }, { "T", 2 } }, { sim = 3 }),
            t("e", 1, { { "A", 3 } }, { sim = 4 }),
            t("f", 1, { { "C", 3 } }, { sim = 5 }),
            t("g", 1, { { "T", 3 } }, { sim = 6 }),
        }
    end
    local function quests()
        return {
            [1] = { 1, 1, "One" }, [2] = { 1, 1, "Two" },
            [3] = { 1, 1, "Three", { 1 } },
            [4] = { 1, 1, "Four", nil, nil, { 5 } }, [5] = { 1, 1, "Five", nil, nil, { 4 } },
            [6] = { 1, 1, "Six", nil, nil, nil, 7 }, [7] = { 1, 1, "Seven" },
            [20] = { 1, 1, "Twenty" },
        }
    end

    local NS
    local function addonFrom(saved)
        W.frames, W.timers = {}, {}
        ForeverGuideDB, ForeverGuideCharDB = saved and saved.db, saved and saved.char
        NS = {}
        for _, file in ipairs(tocFiles()) do
            if not file:match("^Data/") or W.realData then
                assert(loadfile(ROOT .. "/" .. file))("ForeverGuide", NS)
            end
        end
        if not W.realData then
            NS.data = {
                quests = quests(),
                starts = { Orc = "p1", Undead = "p1" },
                packs = { p1 = { "One", 1, 10, "p2", nil, 0 }, p2 = { "Two", 10, 20, "handoff", nil, 0 } },
            }
            local tasks = W.tasks or defaultTasks()
            NS.packs = {
                p1 = function() return { title = "One", steps = W.steps or {}, tasks = tasks } end,
                p2 = function()
                    local last = t("z", 1, { { "A", 20 } })
                    last[1] = "p2:z"
                    return { title = "Two", steps = {}, tasks = { last } }
                end,
            }
        end
        fire("ADDON_LOADED", "ForeverGuide")
    end
    local function login(opts)
        W = {
            frames = {}, timers = {}, now = 0, done = {}, log = {}, nodes = {},
            race = "Orc", class = "Warrior", level = 1, xp = 0, bind = "Valley of Trials",
        }
        for k, v in pairs(opts or {}) do W[k] = v end
        addonFrom(W.saved)
        fire("PLAYER_ENTERING_WORLD")
        fire("QUEST_LOG_UPDATE")
        wait(0.3)
    end
    local function relog()
        addonFrom({ db = ForeverGuideDB, char = ForeverGuideCharDB })
        fire("PLAYER_ENTERING_WORLD")
        fire("QUEST_LOG_UPDATE")
        wait(0.3)
    end
    local function accept(q, objectives)
        W.log[q] = { objectives = objectives or { { finished = false, numFulfilled = 0, numRequired = 5 } } }
        fire("QUEST_ACCEPTED", q)
        fire("QUEST_LOG_UPDATE")
        wait(0.3)
    end
    local function ready(q)
        W.log[q].ready = true
        fire("QUEST_LOG_UPDATE")
        wait(0.3)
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
        wait(0.3)
    end
    local function at()
        local c = NS.Progress.current()
        return c and c[8] or nil
    end
    local function row(text)
        for _, task in ipairs(NS.Progress.route().tasks) do
            if task[8] == text then return task end
        end
    end
    local function st(text) return NS.Progress.status(row(text)) end
    local function is(got, want, name)
        check(got == want, "progress: " .. name .. (got == want and "" or (" (got " .. tostring(got) .. ", want " .. tostring(want) .. ")")))
    end
    local function cmd(s) SlashCmdList.FOREVERGUIDE(s) end

    -- Accept, objectives and turn-in tick the right tasks ---------------------------
    login()
    is(at(), "a.1", "new character starts at the first task")
    accept(1)
    is(at(), "a.1", "one of two accepts is not enough")
    accept(2)
    is(at(), "b.1", "both accepts advance")
    is(st("a.1"), "done", "accept task done")
    W.log[1].objectives[1].numFulfilled = 4
    fire("QUEST_LOG_UPDATE")
    wait(0.3)
    is(st("b.1"), "open", "a partial objective is open")
    W.log[1].objectives[1].numFulfilled = 5
    fire("QUEST_LOG_UPDATE")
    wait(0.3)
    is(at(), "b.2", "full objective count advances")
    ready(2)
    is(at(), "c.1", "ready for turn-in finishes the objective task")
    is(st("c.1"), "open", "a trainer task is never ticked by itself")
    cmd("done")
    is(at(), "d.1", "/fg done ticks it by hand")
    turnin(1)
    is(at(), "d.1", "one of two turn-ins is not enough")
    turnin(2)
    is(at(), "e.1", "both turn-ins advance")
    check(NS.Progress.stepDone("p1:b") and not NS.Progress.stepDone("p1:e"), "progress: stepDone per site step")

    -- End of the pack and of the route
    accept(3)
    ready(3)
    turnin(3)
    is(at(), "z.1", "finishing a pack moves to the next one")
    accept(20)
    is(at(), nil, "nothing to show after the last pack")
    check(NS.Progress.finished(), "progress: route finished (hand-off)")
    relog()
    check(NS.Progress.finished(), "progress: still finished after a relog")

    -- Multi-objective quests use the action's objective
    login({ tasks = { t("a", 1, { { "C", 1, 2 } }), t("b", 1, { { "C", 1 } }) } })
    accept(1, { { finished = true }, { finished = false } })
    is(st("a.1"), "open", "objective 2 is not objective 1")
    W.log[1].objectives[2].finished = true
    fire("QUEST_LOG_UPDATE")
    wait(0.3)
    is(st("a.1"), "done", "objective 2 finished")
    is(st("b.1"), "open", "no index and several objectives: needs ready")

    -- No false ticks ---------------------------------------------------------------
    login()
    for _, event in ipairs({ "GOSSIP_SHOW", "GOSSIP_CLOSED", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE",
        "QUEST_FINISHED", "MERCHANT_SHOW", "MERCHANT_CLOSED", "TRAINER_SHOW" }) do
        fire(event, 1)
    end
    wait(1)
    is(at(), "a.1", "opening and closing windows changes nothing")
    local registered = false
    for _, f in ipairs(W.frames) do
        if f.events.QUEST_DETAIL or f.events.GOSSIP_SHOW or f.events.QUEST_COMPLETE then registered = true end
    end
    check(not registered, "progress: window events are not registered")
    fire("QUEST_ACCEPTED", 1)
    wait(0.3)
    is(st("a.1"), "open", "QUEST_ACCEPTED without the quest in the log is no proof")

    -- Coalescing ---------------------------------------------------------------------
    login()
    local count = NS.Progress.count
    W.timers = {}
    for q = 1, 2 do
        W.log[q] = {}
        for _ = 1, 5 do
            fire("QUEST_ACCEPTED", q)
            fire("QUEST_LOG_UPDATE")
        end
    end
    is(NS.Progress.count, count, "nothing is recomputed inside the burst")
    is(#W.timers, 1, "a burst of 20 events starts one timer")
    wait(0.3)
    is(NS.Progress.count, count + 1, "a burst is one recompute")
    for _ = 1, 10 do
        fire("QUEST_LOG_UPDATE")
        wait(1)
    end
    is(NS.Progress.count, count + 1, "an unchanged quest log stops at the diff")
    local changes = 0
    NS.Progress.onChange(function() changes = changes + 1 end)
    ready(1)
    is(changes, 1, "listeners hear a change once")

    -- Turn-in without QUEST_TURNED_IN, flag late ------------------------------------------
    login()
    accept(1)
    accept(2)
    ready(1)
    ready(2)
    cmd("skip")
    is(at(), "d.1", "at the turn-in")
    W.log[1], W.log[2] = nil, nil
    fire("QUEST_REMOVED", 1)
    fire("QUEST_REMOVED", 2)
    fire("QUEST_LOG_UPDATE")
    wait(5)
    is(at(), "d.1", "left the log, not flagged yet: stays")
    W.done[1], W.done[2] = true, true
    wait(20)
    is(at(), "e.1", "the late completed flag counts as the turn-in")
    check(next(ForeverGuideCharDB.abandoned) == nil, "progress: a late turn-in is not an abandon")

    -- Abandon ------------------------------------------------------------------------
    login()
    accept(1)
    accept(2)
    ready(1)
    is(at(), "b.2", "abandon: working on quest 2")
    abandon(1)
    is(st("a.1"), "open", "abandon: accept unticks at once")
    is(st("b.1"), "open", "abandon: objective unticks at once")
    check(not ForeverGuideCharDB.abandoned[1], "progress: not called abandoned before 60 s")
    wait(61)
    check(ForeverGuideCharDB.abandoned[1] == true, "progress: called abandoned after 60 s")
    is(at(), "b.2", "abandon: the cursor does not jump back")
    local behind = NS.Progress.behind()
    local found
    for _, b in ipairs(behind) do
        if b.task[8] == "a.1" then found = b end
    end
    check(found ~= nil and found.abandoned == 1, "progress: abandoned quest is behind you, labelled")
    relog()
    check(ForeverGuideCharDB.abandoned[1] == true and at() == "b.2", "progress: abandoned and cursor survive a relog")
    accept(1)
    is(st("a.1"), "done", "re-accepting ticks it again")
    check(not ForeverGuideCharDB.abandoned[1], "progress: re-accepting clears the label")

    login()
    accept(1)
    accept(2)
    abandon(1)
    wait(61)
    is(at(), "a.1", "abandoning the current quest offers its accept again")
    is(#NS.Progress.behind(), 0, "the task on offer is not also counted behind you")
    accept(1)
    is(at(), "b.1", "and returns to the task after it")
    abandon(1)
    wait(61)
    cmd("skip")
    is(at(), "b.2", "skipping the offer moves on")

    login()
    accept(1)
    abandon(1)
    wait(10)
    accept(1)
    wait(60)
    check(not ForeverGuideCharDB.abandoned[1], "progress: accepted again within 60 s is not abandoned")

    -- Skipped quests block what depends on them ------------------------------------------
    login()
    cmd("skip")
    is(at(), "c.1", "skipping the accepts passes their objectives")
    cmd("done")
    is(at(), nil, "everything left depends on the skipped quests")
    check(not NS.Progress.finished(), "progress: blocked is not finished")
    accept(1)
    accept(2)
    is(at(), "d.1", "taking skipped quests later does not move the cursor back")
    local names = {}
    for _, b in ipairs(NS.Progress.behind()) do names[#names + 1] = b.task[8] end
    is(table.concat(names, " "), "b.2 b.1", "their objectives are behind you, newest first")

    -- Login before the quest log is there --------------------------------------------------
    login()
    accept(1)
    accept(2)
    ready(1)
    local log = W.log
    W.log = {}
    relog()
    W.log = log
    fire("QUEST_LOG_UPDATE")
    wait(0.3)
    is(at(), "b.2", "an empty log at login does not move the cursor")
    addonFrom({ db = ForeverGuideDB, char = ForeverGuideCharDB })
    fire("QUEST_LOG_UPDATE")
    wait(0.3)
    check(not NS.Progress.ready, "progress: not ready before PLAYER_ENTERING_WORLD")
    fire("PLAYER_ENTERING_WORLD")
    wait(1)
    check(not NS.Progress.ready, "progress: waits for the quest log")
    wait(5)
    is(at(), "b.2", "starts anyway when no QUEST_LOG_UPDATE comes")

    -- Manual layer -----------------------------------------------------------------------
    login()
    accept(1)
    accept(2)
    NS.Progress.tick(row("a.1"), false)
    is(st("a.1"), "open", "manual untick wins over proof")
    for _ = 1, 3 do
        fire("QUEST_LOG_UPDATE")
        wait(0.3)
    end
    is(st("a.1"), "open", "manual untick survives QUEST_LOG_UPDATE")
    relog()
    is(st("a.1"), "open", "manual untick survives a relog")
    ready(1)
    is(st("a.1"), "done", "until the state of that quest changes")
    login()
    cmd("done")
    is(st("a.1"), "done", "manual tick")
    cmd("undo")
    is(at(), "a.1", "/fg undo takes the tick back and returns")
    check(next(ForeverGuideCharDB.ticks) == nil, "progress: undo leaves nothing behind")

    -- exclusiveTo and breadcrumbs ----------------------------------------------------------
    login({ tasks = { t("a", 1, { { "A", 4 } }), t("b", 1, { { "A", 6 } }), t("c", 1, { { "A", 1 } }) } })
    accept(5)
    is(st("a.1"), "na", "the other quest of a pair is not needed")
    accept(7)
    is(st("b.1"), "na", "breadcrumb is not needed when its target was taken")
    is(at(), "c.1", "tasks that are not needed are passed")
    login({ tasks = { t("a", 1, { { "A", 6 } }), t("c", 1, { { "A", 1 } }) }, done = { [6] = true, [7] = true } })
    is(st("a.1"), "done", "a breadcrumb that was done stays done")
    login({ tasks = { t("a", 1, { { "A", 4 } }), t("c", 1, { { "A", 1 } }) }, done = { [4] = true, [5] = true } })
    is(st("a.1"), "na", "a pair where the sibling is done is not needed")

    -- First run on a played character ------------------------------------------------------
    login({ done = { [1] = true, [2] = true } })
    is(at(), "e.1", "quests done before installing are skipped over")
    login({ done = { [1] = true }, log = { [3] = {} } })
    is(at(), "f.1", "one missed quest does not send the player back")
    login({ level = 12 })
    is(at(), "z.1", "a level above the pack starts in the next pack")

    -- Filters and route style -----------------------------------------------------------------
    local function filtered()
        return {
            t("a", 1, { { "A", 1 } }, { filter = { { "r:Undead" } } }),
            t("b", 1, { { "A", 2 } }, { filter = { classes = { "Mage" } } }),
            t("c", 1, { { "A", 3 } }, { route = 2 }),
            t("d", 1, { { "A", 4 } }, { filter = { { "!r:Undead", "c:Warrior" } } }),
            t("e", 1, { { "A", 6 } }, { route = 1 }),
        }
    end
    login({ tasks = filtered() })
    is(#NS.Progress.route().tasks, 2, "race, class and style filters (Orc Warrior, balanced)")
    is(at(), "d.1", "negated race and class group")
    cmd("route speedrun")
    is(#NS.Progress.route().tasks, 2, "speedrun shows its own tasks")
    is(at(), "d.1", "changing the style keeps the position")
    login({ tasks = filtered(), race = "Scourge", class = "Mage" })
    is(at(), "a.1", "the Scourge token is the site's Undead")
    login({ tasks = { t("a", 1, { { "A", 1 } }), t("b", 1, { { "A", 2 } }) }, steps = { ["p1:a"] = { nil, nil, nil, "D" } } })
    is(at(), "b.1", "dungeon steps are hidden by default")
    login({ race = "Human" })
    check(NS.Progress.route() == nil and at() == nil, "progress: no route for another race, no error")
    cmd("status")
    cmd("skip")
    cmd("start 5")
    cmd("undo")
    login({ done = { [1] = true } })
    cmd("start 4")
    is(at(), "e.1", "/fg start goes to the first task of that level")

    -- Hearthstone, flight path, level ---------------------------------------------------------
    local soft = {
        t("home", 1, { { "H" } }), t("fp", 1, { { "F" } }), t("xp", 1, { { "X", 5, 100 } }),
        t("go", 1, {}), t("end", 1, { { "A", 1 } }),
    }
    login({ tasks = soft })
    NS.places.home["p1:home"] = { "Razor Hill" }
    NS.places.flight["p1:fp"] = { "Orgrimmar" }
    fire("HEARTHSTONE_BOUND")
    wait(0.3)
    is(at(), "home.1", "talking to the innkeeper is no proof")
    W.bind = "Razor Hill"
    fire("HEARTHSTONE_BOUND")
    wait(0.3)
    is(at(), "fp.1", "bind location proves the hearthstone")
    W.nodes = { { name = "Orgrimmar, Durotar", state = 2 } }
    fire("TAXIMAP_OPENED")
    wait(0.3)
    is(at(), "fp.1", "an unknown flight path is no proof")
    W.nodes[1].state = 0
    fire("TAXIMAP_OPENED")
    wait(0.3)
    is(at(), "xp.1", "a known taxi node proves the flight path")
    W.level, W.xp = 5, 99
    fire("PLAYER_LEVEL_UP", 5)
    wait(0.3)
    is(at(), "xp.1", "level reached, XP part missing")
    W.xp = 100
    fire("PLAYER_XP_UPDATE")
    wait(0.3)
    is(at(), "go.1", "level and XP reached")
    accept(1)
    is(at(), "z.1", "a plain waypoint before a finished quest task is behind the player")

    -- Same step: the trainer stays when only a later stop of the same step is done
    login({ tasks = { t("a", 1, { { "R" } }), t("a", 2, { { "A", 1 } }), t("b", 1, { { "A", 2 } }) } })
    accept(1)
    is(at(), "a.1", "a stop of the same step is not behind the player")

    -- Saved data ------------------------------------------------------------------------------
    login({ saved = { char = { cursor = { pack = "p1", step = "p1:gone", idx = 1 } } } })
    is(at(), "a.1", "a step that no longer exists falls back to the first position")
    login({ saved = { char = { cursor = { pack = "nope" }, ticks = "broken" } } })
    is(at(), "a.1", "broken saved data is tolerated")
    check(type(issecretvalue) ~= "function", "progress: mock has no secret values until this case")
    local secret = {}
    issecretvalue = function(v) return v == secret end
    login()
    C_QuestLog.IsQuestFlaggedCompleted = function() return secret end
    fire("QUEST_LOG_UPDATE")
    wait(0.3)
    is(at(), "a.1", "secret values count as unknown")
    C_QuestLog.IsQuestFlaggedCompleted = function() return false end
    issecretvalue = function(v) return v == "Razor Hill" end
    login({ tasks = soft, bind = "Razor Hill" })
    NS.places.home["p1:home"] = { "Razor Hill" }
    NS.Progress.recompute(true)
    is(at(), "home.1", "a secret bind location proves nothing")
    issecretvalue = nil
    C_QuestLog.IsQuestFlaggedCompleted = function(q) return W.done[q] == true end

    -- Real data: play every chain by proof only ----------------------------------------------
    for _, who in ipairs({ "Orc", "Troll", "Tauren", "Undead", "Skyborne" }) do
        for _, style in ipairs({ "balanced", "speedrun" }) do
            login({ realData = true, race = who, level = 1, saved = { db = { routeStyle = style } } })
            local steps, stuck, lastTask, hand = 0, nil, nil, 0
            while NS.Progress.current() and steps < 2000 do
                steps = steps + 1
                local task = NS.Progress.current()
                if task == lastTask then
                    hand = hand + 1
                    cmd("done") -- trainer, travel, vendor, hearth
                    if NS.Progress.current() == task then
                        stuck = task[1]
                        break
                    end
                else
                    for _, a in ipairs(task[7]) do
                        if a[1] == "A" then
                            if not W.done[a[2]] then W.log[a[2]] = { objectives = {} } end
                        elseif a[1] == "C" or (a[1] == "I" and a[4]) then
                            local q = a[1] == "C" and a[2] or a[4]
                            if not W.done[q] then W.log[q] = { ready = true, objectives = {} } end
                        elseif a[1] == "T" then
                            W.log[a[2]], W.done[a[2]] = nil, true
                        elseif a[1] == "X" then
                            W.level, W.xp = math.max(W.level, a[2]), 1000000
                        end
                    end
                    fire("QUEST_LOG_UPDATE")
                    wait(0.3)
                end
                lastTask = task
            end
            check(not stuck and NS.Progress.finished(), "progress: " .. who .. " " .. style ..
                " plays through to the hand-off" .. (stuck and (" (stuck at " .. stuck .. ")") or ""))
            io.write(string.format("INFO %s %s: %d rounds, %d by hand, %d behind\n", who, style, steps, hand, #NS.Progress.behind()))
        end
    end

    CreateFrame = realCreateFrame
end
