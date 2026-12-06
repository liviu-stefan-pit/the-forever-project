-- ForeverGuide progress tests (plan §7.4, §7.5, §12). Run by tests/run.lua.
-- Each case is a fresh login: the addon is loaded into a new namespace against a
-- scripted quest log and a fake clock. mode: "demand" (modules through LoadAddOn, the client
-- lists its quest log) or "all" (builders registered at login, it does not).

return function(ROOT, tocFiles, check, widget, mode)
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
    if mode == "demand" then
        local ids = {}
        C_QuestLog.GetNumQuestLogEntries = function()
            ids = {}
            for q in pairs(W.log) do ids[#ids + 1] = q end
            return #ids, #ids
        end
        C_QuestLog.GetQuestIDForLogIndex = function(i) return ids[i] end
    end
    C_AddOns.LoadAddOn = mode == "demand" and function(name) return W.load(name) end or nil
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
        return { "p1:" .. step, idx, 1, 1411, 50, 50, actions, extra.text or (step .. "." .. idx), nil,
            extra.filter, extra.sim or 1, extra.gotoFilter }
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
            [20] = { 1, 1, "Twenty" }, [21] = { 1, 1, "Twenty-one" }, [22] = { 1, 1, "Twenty-two" },
        }
    end

    local NS
    local function addonFrom(saved)
        W.frames, W.timers = {}, {}
        ForeverGuideDB, ForeverGuideCharDB = saved and saved.db, saved and saved.char
        NS = {}
        for _, file in ipairs(tocFiles()) do
            if file ~= "Data/Index.lua" or W.realData then
                assert(loadfile(ROOT .. "/" .. file))("ForeverGuide", NS)
            end
        end
        if W.realData then
            local Modules = dofile(ROOT .. "/tests/modules.lua")(ROOT, NS.data)
            W.load = Modules.load
            if mode == "all" then Modules.loadAll() end
        else
            NS.data = {
                starts = { Orc = "p1", Undead = "p1", Tauren = "q1" },
                chains = { p1 = { "p1", "p2" }, q1 = { "q1", "p2" } },
                handoff = "handoff",
                packs = { p1 = { "One", 1, 10, "p2", 0, "p1" }, q1 = { "Other", 1, 10, "p2", 0, "q1" }, p2 = { "Two", 10, 20, "handoff", 0, "p2" } },
            }
            local tasks = W.tasks or defaultTasks()
            local builders = {
                p1 = function() return { title = "One", steps = W.steps or {}, tasks = tasks, quests = quests() } end,
                q1 = function()
                    local first = t("q", 1, { { "A", 20 } })
                    first[1] = "q1:q"
                    return { title = "Other", steps = {}, tasks = { first }, quests = quests() }
                end,
                p2 = function()
                    local list = W.tasks2 or { t("z", 1, { { "A", 20 } }) }
                    for _, task in ipairs(list) do task[1] = task[1]:gsub("^p1:", "p2:") end
                    return { title = "Two", steps = {}, tasks = list, quests = quests() }
                end,
            }
            local commands = dofile(ROOT .. "/tests/modules.lua")(ROOT, { order = {} }).part
            if mode == "all" then
                NS.packs = builders
                commands("Suggest")
                commands("Commands")
            end
            W.load = function(name)
                if name == "ForeverGuide_Commands" then return commands("Commands") end
                if name == "ForeverGuide_Perf" then return commands("Perf") end
                if name == "ForeverGuide_Suggest" then return commands("Suggest") end
                local id = name:match("^ForeverGuide_(.+)$")
                NS.packs[id] = builders[id]
                return true
            end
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
    -- A guide that has to load first is there some frames later; one that was dropped, after a /reload.
    local function cmd(s)
        SlashCmdList.FOREVERGUIDE(s)
        wait(0)
        if NS.Loader.reloadFor then relog() end
    end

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
    is(ForeverGuideCharDB.cursor.step, "p1:d", "taking skipped quests later does not move the cursor back")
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

    -- Gone on to the next guide (playtest, Durotar to the Crossroads): tasks left open pin the cursor, the abandoned
    -- quest is offered again, but the player is at the next guide's level with its quests in the log. Only a client that
    -- lists its quest log can tell.
    local nextTasks = {
        t("z", 1, { { "A", 20 } }), t("y", 1, { { "A", 21 }, { "A", 22 } }),
        t("x", 1, { { "C", 20 } }), t("w", 1, { { "T", 20 }, { "T", 21 }, { "T", 22 } }),
    }
    if mode == "demand" then
        login({ tasks2 = nextTasks })
        accept(1)
        accept(2)
        abandon(1)
        wait(61)
        is(at(), "a.1", "next guide case: the abandoned quest is offered again")
        W.level = 9
        accept(20)
        accept(21)
        accept(22)
        is(ForeverGuideCharDB.cursor.pack, "p1", "quests of the next guide below its level do not leave this one")
        W.level = 10
        fire("PLAYER_LEVEL_UP", 10)
        wait(1)
        is(ForeverGuideCharDB.cursor.pack, "p2", "at the next guide's level with its quests taken, the cursor goes there")
        is(at(), "x.1", "and shows the first open task there")
        relog()
        is(at(), "x.1", "which stays after a relog")
        login({ tasks2 = nextTasks, level = 10 })
        accept(20)
        accept(21)
        is(ForeverGuideCharDB.cursor.pack, "p1", "two quests of the next guide are not enough")
    end

    -- Filters ---------------------------------------------------------------------------------
    local function filtered()
        return {
            t("a", 1, { { "A", 1 } }, { filter = { { "r:Undead" } } }),
            t("b", 1, { { "A", 2 } }, { filter = { classes = { "Mage" } } }),
            t("d", 1, { { "A", 4 } }, { filter = { { "!r:Undead", "c:Warrior" } } }),
            t("e", 1, { { "A", 6 } }),
            t("f", 1, { { "A", 3 } }, { filter = { { "r:Orc+c:Shaman" }, { "r:Undead+c:Mage" } } }),
            t("g", 1, { { "A", 3 } }, { filter = { { "s:q1" } } }),
            t("h", 1, { { "A", 3 } }, { filter = { { "r:Orc+s:p1", "!c:Mage" } } }),
            t("i", 1, { { "A", 3 } }, { filter = { { "!r:Orc+c:Shaman" } } }),
        }
    end
    login({ tasks = filtered() })
    local function list()
        local out = {}
        for _, task in ipairs(NS.Progress.route().tasks) do out[#out + 1] = task[8] end
        return table.concat(out, " ")
    end
    is(list(), "d.1 e.1 h.1 i.1", "race, class and start filters (Orc Warrior)")
    is(at(), "d.1", "negated race and class group")
    login({ tasks = filtered(), race = "Scourge", class = "Mage" })
    is(list(), "a.1 b.1 e.1 f.1 i.1", "a term with race and class needs both; the Scourge token is the site's Undead")
    login({ tasks = filtered(), class = "Shaman" })
    is(list(), "e.1 f.1 h.1", "a negated term with race and class hides only that pair")
    login({ tasks = filtered(), race = "Human" })
    check(NS.Progress.route() == nil, "progress: no start for an unknown race")
    if mode == "demand" then W.load("ForeverGuide_p1") end
    local build = NS.Route.build("p1", { race = "Human", class = "Rogue" }, false)
    local names2 = {}
    for _, task in ipairs(build.tasks) do names2[#names2 + 1] = task[8] end
    is(table.concat(names2, " "), "e.1 g.1 i.1", "an unknown start matches every start")
    is(#NS.Route.build("p1", {}, false).tasks, 8, "nothing known about the character: everything shows")

    -- Filters on actions, text lines and gotos
    local sky = { { "r:Undead" } }
    local function lines()
        return {
            t("a", 1, { { "A", 1 } }),
            t("a", 2, { { "A", 2, f = sky }, { "A", 3 } }, { text = { { "both", sky, "only three" } }, gotoFilter = sky }),
            t("a", 3, { { "T", 2, f = sky } }, { text = { { "hidden", sky } }, gotoFilter = sky }),
            t("a", 4, {}, { text = { { "walk", sky }, { "always" } } }),
        }
    end
    login({ tasks = lines() })
    NS.Progress.route().tasks[1][5] = 11
    is(list(), "a.1 only three always", "filtered actions, lines and gotos are gone")
    is(#row("only three")[7], 1, "the task has only the action that is left")
    is(row("only three")[5], 50, "a hidden goto uses the place of the task before it")
    accept(1)
    accept(3)
    cmd("done")
    check(not NS.Progress.stepDone("p1:a"), "progress: a step counts all its quest actions, as on the site")
    login({ tasks = lines(), race = "Undead" })
    is(list(), "a.1 both hidden walk\nalways", "the others see all of it")

    login({ tasks = { t("a", 1, { { "A", 1 }, { "A", 2, f = sky } }), t("b", 1, { { "A", 3 } }) } })
    is(#row("a.1")[7], 1, "an action filter alone hides its action")
    accept(1)
    is(at(), "b.1", "and the task is done without it")

    -- Starting zone: the player's choice, else race
    login({ tasks = filtered() })
    cmd("start q")
    is(at(), "q.1", "/fg start moves to the chosen start")
    is(ForeverGuideCharDB.start, "q1", "and saves it")
    relog()
    is(at(), "q.1", "the choice survives a relog")
    accept(20)
    cmd("start auto")
    is(ForeverGuideCharDB.start, nil, "/fg start auto forgets it")
    cmd("start nowhere")
    is(ForeverGuideCharDB.start, nil, "an unknown start changes nothing")
    login({ race = "Human", saved = { char = { start = "p1" } } })
    is(at(), "a.1", "a chosen start works for any race")
    login({ race = "Tauren", saved = { char = { start = "gone-1-12" } } })
    is(at(), "q.1", "a start that no longer exists is the race's own")
    login({ race = "Tauren", saved = { char = { start = "p1" } }, tasks = filtered() })
    is(list(), "d.1 e.1 i.1", "start filters follow the choice, race filters the race")
    login({ tasks = { t("a", 1, { { "A", 1 } }), t("b", 1, { { "A", 2 } }), t("c", 1, { { "A", 3 } }) },
        steps = { ["p1:a"] = { flags = "D" }, ["p1:b"] = { flags = "O" } } })
    is(list(), "b.1 c.1", "dungeon steps are hidden by default")
    cmd("dungeons on")
    is(list(), "a.1 c.1", "/fg dungeons on shows them and hides their alternative")
    check(ForeverGuideCharDB.dungeons == true, "progress: dungeons are saved per character")
    login({ tasks = { t("a", 1, { { "A", 1 } }), t("b", 1, { { "A", 2 } }) }, steps = { ["p1:a"] = { flags = "BD" } }, saved = { char = { dungeons = true } } })
    is(list(), "b.1", "a step the dungeon replaces is hidden with dungeons on")
    login({ race = "Human" })
    check(NS.Progress.route() == nil and at() == nil, "progress: no route for another race, no error")
    cmd("status")
    cmd("skip")
    cmd("start 5")
    cmd("level 5")
    cmd("undo")
    login({ done = { [1] = true } })
    cmd("level 4")
    is(at(), "e.1", "/fg level goes to the first task of that level")

    -- Hearthstone, flight path, level ---------------------------------------------------------
    local soft = {
        t("home", 1, { { "H", "Razor Hill" } }), t("fp", 1, { { "F", "Orgrimmar" } }), t("xp", 1, { { "X", 5, 100 } }),
        t("go", 1, {}), t("end", 1, { { "A", 1 } }),
    }
    login({ tasks = soft })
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

    check(NS.placeMatches("The Crossroads", "Crossroads, The Barrens") and NS.placeMatches("Grom'gol", "Grom'gol Base Camp")
        and NS.placeMatches("Brackenwall", "Brackenwall Village, Dustwallow Marsh"), "progress: place names match in whole words")
    check(not NS.placeMatches("Brill", "Brillance") and not NS.placeMatches("The Barrens", "Ratchet, The Barrens")
        and not NS.placeMatches(nil, "Brill") and not NS.placeMatches("Brill", nil) and not NS.placeMatches("Brill", ""),
        "progress: other places and missing names do not")

    -- Passed steps (web/src/lib/passedSteps.test.ts) -------------------------------------------
    local function errands(extra)
        return {
            t("train", 1, { { "R" } }, { sim = 8.5 }), t("q", 1, { { "T", 1 } }, { sim = 9 }),
            t("grind", 1, { { "X", 11, 7300 } }, { sim = 11.8 }), t("late", 1, { { "R" } }, { sim = 23 }), extra,
        }
    end
    local function outgrown(step) return NS.Progress.stepDone("p1:" .. step) end
    login({ tasks = errands(t("end", 1, { { "A", 2 } }, { sim = 24 })), level = 10, saved = { char = { joinedLevel = 10 } } })
    check(outgrown("train") and not outgrown("grind") and not outgrown("late"), "progress: passed below the level the character joined at")
    is(at(), "q.1", "a higher level character is not sent back to train")
    login({ tasks = errands(), level = 9, saved = { char = { joinedLevel = 1 } } })
    check(not outgrown("train"), "progress: leveled here: the level alone is not enough")
    accept(1)
    turnin(1)
    check(outgrown("train"), "progress: the level and something done further on are")
    login({ tasks = errands(), level = 8, done = { [1] = true }, saved = { char = { joinedLevel = 1, cursor = { pack = "p1", step = "p1:late", idx = 1 } } } })
    check(not outgrown("train"), "progress: not before the level after it")
    is(#NS.Progress.behind(), 2, "it waits behind you, with the grind")
    login({ tasks = errands(), level = 10, saved = { char = { joinedLevel = 10 } } })
    NS.Progress.tick(row("train.1"), false)
    check(not outgrown("train"), "progress: unticking a passed step brings it back")
    login({ tasks = errands(), level = 11, xp = 7000,
        saved = { char = { joinedLevel = 12, cursor = { pack = "p1", step = "p1:train", idx = 1 } } } })
    check(not outgrown("grind"), "progress: a grind waits for its level and XP")
    W.xp = 7300
    NS.Progress.recompute(true)
    check(outgrown("grind"), "progress: and is done with them")
    local function fp() return { t("fp", 1, { { "F", "Ratchet" } }, { sim = 8 }), t("end", 1, { { "A", 2 } }, { sim = 24 }) } end
    login({ tasks = fp(), level = 20, saved = { char = { joinedLevel = 20, cursor = { pack = "p1", step = "p1:fp", idx = 1 } } } })
    check(outgrown("fp"), "progress: flight paths not read yet: passed")
    ForeverGuideCharDB.flights["Orgrimmar, Durotar"] = true
    check(not outgrown("fp"), "progress: a flight path that is missing is still worth getting")
    local function arrive() return { t("arrive", 1, {}, { sim = 8 }), t("q", 1, { { "T", 1 } }, { sim = 9 }), t("end", 1, { { "A", 2 } }) } end
    login({ tasks = arrive(), level = 9, steps = { ["p1:arrive"] = { flags = "A" } }, saved = { char = { joinedLevel = 9 } } })
    is(at(), "arrive.1", "an arrival step is never outlevelled")
    check(not outgrown("arrive"), "progress: it stays until something after it is done")
    accept(1)
    turnin(1)
    check(outgrown("arrive"), "progress: then it is passed")
    login({ tasks = { t("run", 1, { { "R" } }, { sim = 2 }), t("end", 1, { { "A", 2 } }) }, level = 9,
        steps = { ["p1:run"] = { flags = "D" } }, saved = { char = { joinedLevel = 9, dungeons = true } } })
    check(not outgrown("run"), "progress: a dungeon step is never passed")
    login({ level = 7 })
    is(ForeverGuideCharDB.joinedLevel, 7, "the joined level is the level the addon first sees")
    W.level = 8
    relog()
    is(ForeverGuideCharDB.joinedLevel, 7, "and stays")

    -- Same step: the trainer stays when only a later stop of the same step is done
    login({ tasks = { t("a", 1, { { "R" } }), t("a", 2, { { "A", 1 } }), t("b", 1, { { "A", 2 } }) } })
    accept(1)
    is(at(), "a.1", "a stop of the same step is not behind the player")

    -- Saved data ------------------------------------------------------------------------------
    login({ saved = { char = { cursor = { pack = "p1", step = "p1:gone", idx = 1 } } } })
    is(at(), "a.1", "a step that no longer exists falls back to the first position")
    login({ saved = { char = { cursor = { pack = "nope" }, ticks = "broken" } } })
    is(at(), "a.1", "broken saved data is tolerated")
    login({ saved = { char = { cursor = { pack = "p1", step = "p1:old", idx = 2 } } }, steps = { ["p1:d"] = { merged = { "p1:old" } } },
        done = { [1] = true }, log = { [2] = {} } })
    is(at(), "d.1", "a step that became part of another one keeps the position")
    login({ saved = { char = { cursor = { pack = "p1", step = "p1:gone", idx = 1 } } }, done = { [1] = true, [2] = true } })
    is(at(), "e.1", "a step that is gone falls back to the frontier, not to step 1")
    login({ saved = {
        db = { version = 1, routeStyle = "speedrun", dungeons = true, scale = 1.2 },
        char = { version = 1, cursor = { pack = "p1", step = "p1:e", idx = 1 }, ticks = { ["p1:c"] = { { done = true, sig = "" } } } },
    }, level = 9, done = { [1] = true, [2] = true } })
    is(at(), "e.1", "version 1 data keeps the cursor")
    is(st("c.1"), "done", "and the ticks")
    check(ForeverGuideDB.version == 2 and ForeverGuideCharDB.version == 2 and ForeverGuideDB.routeStyle == nil
        and ForeverGuideCharDB.dungeons == true and ForeverGuideDB.scale == 1.2, "progress: version 2, no route style, dungeons moved to the character")
    is(ForeverGuideCharDB.joinedLevel, 1, "a character that already played did not join at today's level")
    login({ saved = { char = { version = 1, cursor = { pack = "p2", finished = true } } }, level = 20 })
    check(NS.Progress.finished(), "progress: version 1 data at the end of the last guide")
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
    NS.Progress.recompute(true)
    is(at(), "home.1", "a secret bind location proves nothing")
    issecretvalue = nil
    C_QuestLog.IsQuestFlaggedCompleted = function(q) return W.done[q] == true end

    -- Real data: play 1-40 from every start, by proof only, the player's level following the
    -- route. "start" is the player's choice, so any race may play any of them. Every start once, one with dungeons and
    -- one chosen start; the second loading mode only needs to show that it plays through at all.
    local CASES = {
        { "Orc", "Warrior" }, { "Tauren", "Druid" }, { "Undead", "Mage" }, { "Skyborne", "Shaman" },
        { "Orc", "Shaman", "mulgore" }, { "Undead", "Warlock", nil, true },
    }
    if mode == "all" then CASES = { CASES[1] } end
    for _, case in ipairs(CASES) do
        local race, class, start, dungeons = unpack(case)
        login({ realData = true, race = race, class = class, level = 1, saved = { char = { dungeons = dungeons } } })
        if start then cmd("start " .. start) end
        local name = race .. " " .. class .. (start and (" in " .. start) or "") .. (dungeons and " with dungeons" or "")
        local steps, stuck, lastTask, hand, wrong = 0, nil, nil, 0, nil
        local seen, arrivals, missing = {}, 0, nil
        local chain = NS.data.chains[start and ForeverGuideCharDB.start or NS.data.starts[race]]
        while NS.Progress.current() and steps < 4000 do
            steps = steps + 1
            local task, route = NS.Progress.current(), NS.Progress.route()
            if not seen[route.id] then
                seen[route.id] = true
                seen[#seen + 1] = route.id
                -- Every guide after the first opens on its one arrival step, unticked.
                if #seen > 1 and not NS.Route.flag(route.steps[task[1]], "A") then missing = missing or route.id end
            end
            if NS.Route.flag(route.steps[task[1]], "A") and task ~= lastTask then arrivals = arrivals + 1 end
            for _, a in ipairs(task[7]) do
                if a.f and not NS.Route.matches(a.f, NS.Route.character()) then wrong = task[1] end
            end
            if type(task[8]) ~= "string" then wrong = task[1] end
            if task[11] then W.level = math.max(W.level, math.floor(task[11])) end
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
                        -- As in game: never a quest whose alternative is taken.
                        local other = false
                        for _, x in ipairs((route.quests[q] or {})[6] or {}) do
                            if W.log[x] or W.done[x] then other = true end
                        end
                        if not W.done[q] and not other then W.log[q] = { ready = true, objectives = {} } end
                    elseif a[1] == "T" then
                        W.log[a[2]], W.done[a[2]] = nil, true
                    elseif a[1] == "X" then
                        W.level, W.xp = math.max(W.level, a[2]), 1000000
                    elseif a[1] == "H" then
                        W.bind = a[2]
                    elseif a[1] == "F" then
                        W.nodes[#W.nodes + 1] = { name = a[2] .. ", Somewhere", state = 1 }
                        fire("TAXIMAP_OPENED")
                    end
                end
                fire("QUEST_LOG_UPDATE")
                wait(0.3)
            end
            lastTask = task
        end
        check(not stuck and NS.Progress.finished(), "progress: " .. name ..
            " plays through to the hand-off" .. (stuck and (" (stuck at " .. stuck .. ")") or ""))
        check(table.concat(seen, " ") == table.concat(chain, " "), "progress: " .. name .. " plays every guide of the chain, in order")
        check(not missing, "progress: " .. name .. " opens every guide on its arrival step" .. (missing and (" (not " .. missing .. ")") or ""))
        check(not wrong, "progress: " .. name .. " is never shown someone else's task" .. (wrong and (" (" .. wrong .. ")") or ""))
        check(NS.Route.next(NS.Progress.route().id) == nil and NS.Progress.handoffURL():find(NS.data.handoff or "theforeverproject.app", 1, true) ~= nil,
            "progress: " .. name .. " ends at the website")
        io.write(string.format("INFO %s: %d rounds, %d by hand, %d arrivals, %d behind\n", name, steps, hand, arrivals, #NS.Progress.behind()))
    end

    CreateFrame = realCreateFrame
end
