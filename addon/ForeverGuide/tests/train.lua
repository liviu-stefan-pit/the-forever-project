-- ForeverGuide at the trainer, on the bars and what the window counts (phase 11). Run by tests/ui.lua with its client.
-- X: what of it the cases need.

return function(X)
    local login, fire, wait, ok, is, has, press, screen, copy, reload = X.login, X.fire, X.wait, X.ok, X.is, X.has, X.press, X.screen, X.copy, X.reload
    local function at() return X.L().current() end
    local function NS() return X.NS() end

    -- A guide of our own: quest 1 and 2 at two places, then training, then quest 3.
    local tasks
    local function t(step, idx, actions, text, sim, kind)
        return { "durotar-1-12:" .. step, idx, kind or 1, 1411, 50, 50, actions, text or step, nil, nil, sim or 1 }
    end
    local PLACES = "Mage:77:Deino:1411:30:40;Warrior:88:Frang:1411:42.89:69.44"
    local function route(list)
        tasks = list
        X.guide(function()
            return { id = "durotar-1-12", title = "Durotar", levels = { 1, 12 }, steps = {}, tasks = copy(tasks),
                quests = { [1] = { 1, 1, "Scorpid Trouble" }, [2] = { 1, 1, "Cactus" }, [3] = { 1, 1, "Three" } } }
        end)
    end
    local function W() return X.W() end
    local function quest(q, ...)
        local o = {}
        for k, x in ipairs({ ... }) do o[k] = { text = x[1], numFulfilled = x[2], numRequired = x[3], finished = x[2] >= x[3] } end
        W().log[q] = { objectives = o }
    end
    local function take(q, ...)
        quest(q, ...)
        fire("QUEST_ACCEPTED", q)
        fire("QUEST_LOG_UPDATE")
        wait(1.5)
    end
    local function meters()
        local out = {}
        for _, m in ipairs(X.UI().meters) do
            if m.shown and m.row and m.row.shown then out[#out + 1] = m.row.text.text_ .. "=" .. (m.count.text_ or "") end
        end
        return table.concat(out, "; ")
    end
    local function killed(q, n, got)
        local o = W().log[q].objectives[n]
        o.numFulfilled, o.finished = got, got >= o.numRequired
        fire("UNIT_QUEST_LOG_CHANGED", "player")
        fire("QUEST_LOG_UPDATE")
        wait(1.5)
    end
    local START = { sure = true, joinedLevel = 1, tracker = { known = true } }
    local function begin(opts, char)
        local c = copy(START)
        for k, v in pairs(char or {}) do c[k] = v end
        login(opts or { level = 1 }, c)
    end

    -- Counters -------------------------------------------------------------------------------------
    route({ t("take", 1, { { "A", 1 } }), t("kill", 1, { { "C", 1 } }, "Scorpids are south.", 1, 2), t("end", 1, { { "T", 1 } }), t("more", 1, { { "A", 3 } }) })
    begin()
    is(meters(), "", "counters: none before the quest is taken")
    take(1, { "Scorpid Worker slain: 0/10", 0, 10 }, { "0/4 Tails", 0, 4 })
    is(meters(), "Scorpid Worker slain=0/10; Tails=0/4", "counters: one row an objective, the count on its own")
    ok(has("Scorpids are south.") and X.hint("Scorpids are south."), "counters: the route's sentence is under the row, and its tooltip")
    is(X.layout(), nil, "counters: layout")
    local tables = X.UI().pool
    killed(1, 1, 4)
    is(meters(), "Scorpid Worker slain=4/10; Tails=0/4", "counters: a kill counts")
    for k = 5, 9 do
        W().log[1].objectives[1].numFulfilled = k
        fire("UNIT_QUEST_LOG_CHANGED", "player")
        wait(0.1)
    end
    wait(1.5)
    is(meters(), "Scorpid Worker slain=9/10; Tails=0/4", "counters: the last kill of a burst is not missed")
    killed(1, 1, 10)
    local m = X.UI().meters[1]
    ok(m.count.set.SetTextColor[1] == 0.36 and m.count.text_ == "10/10", "counters: done is green")
    killed(1, 1, 8)
    is(meters(), "Scorpid Worker slain=8/10; Tails=0/4", "counters: what is lost again counts down")
    -- Abandoned and taken again.
    W().log[1] = nil
    fire("QUEST_REMOVED", 1)
    fire("QUEST_LOG_UPDATE")
    wait(80)
    is(meters(), "", "counters: abandoned: gone")
    take(1, { "Scorpid Worker slain: 0/10", 0, 10 }, { "0/4 Tails", 0, 4 })
    is(meters(), "Scorpid Worker slain=0/10; Tails=0/4", "counters: taken again: from 0")
    killed(1, 2, 2)
    reload()
    is(meters(), "Scorpid Worker slain=0/10; Tails=2/4", "counters: after a reload they are the game's")
    X.UI().show(false)
    ok(X.UI().goals == nil and not X.listens("UNIT_QUEST_LOG_CHANGED", "counted"), "counters: hidden: nothing is counted")
    X.UI().show(true)
    wait(0.5)
    is(meters(), "Scorpid Worker slain=0/10; Tails=2/4", "counters: shown again")
    W().log[1].ready = true
    fire("QUEST_LOG_UPDATE")
    wait(1.5)
    is(meters(), "", "counters: the next task has none")
    X.clean("counters")

    route({ t("take", 1, { { "A", 1 } }), t("both", 1, { { "C", 1, 2 }, { "C", 2 } }, "Both.", 1, 2), t("end", 1, { { "T", 1 }, { "T", 2 } }) })
    begin()
    take(1, { "A: 0/1", 0, 1 }, { "B: 1/5", 1, 5 })
    ok(has("take Cactus first") and meters() == "B=1/5", "counters: only the objective that is meant; a quest that is missing is named (" .. meters() .. ")")
    take(2, { "Explore the cave", 0, 1 })
    ok(has("Scorpid Trouble") and has("Cactus") and meters() == "B=1/5; Explore the cave=-", "counters: two quests have their names (" .. meters() .. ")")
    is(X.layout(), nil, "counters: two quests: layout")
    issecretvalue = function(v) return v == 1 end
    killed(1, 2, 3)
    issecretvalue = nil
    X.clean("counters of secrets")

    -- A town stop, as short as the website's step is long: a line an action, then the tips.
    local function town(idx, x, actions, text) return { "durotar-1-12:town", idx, 1, 1411, x, 50, actions, text, nil, nil, 1 } end
    X.guide(function()
        return { id = "durotar-1-12", title = "Durotar", levels = { 1, 12 }, order = "arrive,field,town,end",
            steps = { ["durotar-1-12:town"] = { heading = "Town stop 2 (level 2). Hand in, then take both quests for the next field:",
                notes = "Train your level 2 spells.\nKeep every skull." } },
            tasks = { town(1, 50, { { "T", 1 }, { "A", 2 } }, "Sarvis (30.8, 66.2): turn in Scorpid Trouble, accept Cactus."),
                town(2, 51, { { "A", 3 } }, "Novice Elreth (next to Sarvis, 30.9, 66.1): accept Three. Come back at level 2."),
                town(3, 52, { { "L", PLACES, 1 } }, ""), t("end", 1, { { "T", 2 } }) },
            quests = { [1] = { 1, 1, "Scorpid Trouble" }, [2] = { 1, 1, "Cactus" }, [3] = { 1, 1, "Three" } } }
    end, function()
        return { ["durotar-1-12:town"] = { tips = { { kind = "general", text = "For everybody." }, { kind = "speed", text = "For mages.", classes = { "Mage" } },
            { kind = "general", text = "For tanks.", roles = { "tank" } } }, elite = { { name = "Big One", group = 3 } } } }
    end)
    begin({ level = 1, log = { [1] = { objectives = {} } } })
    local lines = {}
    for line in (screen() .. "\n"):gmatch("(.-)\n") do
        if line:find("^%[1%]") or line:find("^Train") or line:find("^Tip") or line:find("^Elite") or line:find("^Town") then lines[#lines + 1] = line end
    end
    is(table.concat(lines, " | "), "Town stop 2 (level 2) | [1] Scorpid Trouble  Sarvis | [1] Cactus  Sarvis | [1] Three  Novice Elreth | Train spells  Frang"
        .. " | Tip: Keep every skull. | Tip: For everybody. | Elite, Big One (group of 3): bring help.", "town stop: a line an action, who has it, then the tips of this character")
    ok(not has("turn in Scorpid Trouble") and X.hint("Sarvis (30.8, 66.2): turn in Scorpid Trouble, accept Cactus.") and X.hint("Come back at level 2."),
        "town stop: the website's sentences are the rows' tooltips")
    ok(has("Come back at level 2.") and not has("accept Three"), "town stop: what a sentence says beyond the quests to take is on the card")
    is(X.UI().frame.step.text_, "Step 3 / 4", "town stop: the step's number is the website's")
    is(#X.UI().spots, 1, "town stop: one place, the arrow's")
    is(X.layout(), nil, "town stop: layout")
    W().done = { [1] = true }
    W().log[1] = nil
    take(2)
    ok(has("Scorpid Trouble  Sarvis  Done") and has("Cactus  Sarvis  Done") and has("[1] Three  Novice Elreth"), "town stop: what is done stays, darker (" .. screen() .. ")")
    NS().db.tips = false
    X.UI().refresh()
    wait(0.2)
    ok(not has("Tip: ") and not has("Elite, "), "town stop: no tips for who does not want them")
    NS().db.tips = nil
    X.clean("town stop")
    X.guide(nil)

    -- A card of what is done in one go.
    local function f(idx, x, actions) return { "durotar-1-12:loop", idx, 2, 1411, x, 50, actions, "Kill " .. idx .. ".", nil, nil, 1 } end
    local steps = { ["durotar-1-12:loop"] = { heading = "Graveyard and the edges of Deathknell, all in one loop:" } }
    X.guide(function()
        return { id = "durotar-1-12", title = "Durotar", levels = { 1, 12 }, steps = steps,
            tasks = { f(1, 45, { { "C", 1, 1 } }), f(2, 50, { { "C", 2, 1 } }), f(3, 55, { { "C", 1, 2 } }), t("end", 1, { { "T", 1 }, { "T", 2 } }) },
            quests = { [1] = { 1, 1, "Scorpid Trouble" }, [2] = { 1, 1, "Cactus" } } }
    end)
    local function loop(opts)
        begin({ level = 1, log = {}, west = 100 })
        take(1, { "Paw: 1/6", 1, 6 }, { "Wing: 5/6", 5, 6 })
        take(2, { "Skeleton slain: 0/12", 0, 12 })
    end
    loop()
    is(meters(), "Paw=1/6; Skeleton slain=0/12; Wing=5/6", "card: all counters, in the step's order")
    ok(has("Graveyard and the edges of Deathknell") and X.hint("Kill 1.") and X.hint("Kill 2.") and X.hint("Kill 3.") and has("Kill 1.") and has("Kill 3."), "card: heading, every text under its rows and a tooltip")
    ok(has("Scorpid Trouble") and has("Cactus") and not has("places can be done now"), "card: the quests' names")
    is(#X.UI().spots, 1, "card: the arrow's place and yards")
    is(X.layout(), nil, "card: layout")
    killed(2, 1, 12)
    is(meters(), "Paw=1/6; Skeleton slain=12/12; Wing=5/6", "card: what is done stays, in its place")
    ok(not X.hint("Kill 2.") and X.hint("Kill 3.") and has("Cactus  Done"), "card: but it cannot be ticked any more")
    killed(1, 2, 6)
    is(meters(), "Paw=1/6; Skeleton slain=12/12; Wing=6/6", "card: the next one")
    ok(X.L().current()[2] == 1, "card: the arrow is at what is left")
    X.UI().act("done")
    wait(1)
    ok(at()[1] == "durotar-1-12:end", "card: Done")
    X.UI().act("undo")
    wait(1)
    is(meters(), "Paw=1/6; Skeleton slain=12/12; Wing=6/6", "card: Back")
    X.L().tick(X.P().route().tasks[1], true)
    wait(1)
    loop()
    X.L().tick(X.P().route().tasks[1], true)
    wait(1)
    ok(X.UI().meters[1].count.set.SetTextColor[1] == 0.36 and meters():find("Paw=1/6", 1, true), "card: ticked by hand: green, and the game's number")
    X.clean("card")

    -- What the route says of a later step's quest: on the card, with that quest's numbers.
    X.guide(function()
        return { id = "durotar-1-12", title = "Durotar", levels = { 1, 12 }, steps = {},
            tasks = { { "durotar-1-12:north", 1, 2, 1411, 45, 50, { { "C", 1 } }, "Stay north.\nScorpid Trouble: kill them.\nCactus: pick up every one you pass.", nil, nil, 1 },
                { "durotar-1-12:south", 1, 2, 1411, 45, 90, { { "C", 2 } }, "Cactus: the rest.", nil, nil, 1 }, t("end", 1, { { "T", 1 }, { "T", 2 } }) },
            quests = { [1] = { 1, 1, "Scorpid Trouble" }, [2] = { 1, 1, "Cactus" } } }
    end)
    loop()
    ok(has("Stay north.") and has("pick up every one you pass.") and not has("the rest"), "later: every line of the step is on the card (" .. screen() .. ")")
    ok(has("Also here, for later") and meters() == "Paw=1/6; Wing=5/6; Skeleton slain=0/12", "later: the quest a line names is counted (" .. meters() .. ")")
    is(X.layout(), nil, "later: layout")
    X.clean("later")

    -- Training --------------------------------------------------------------------------------------
    local list, kind, spells, slots, cursor, filter, npcId
    local function client()
        list, kind, slots, cursor, filter, npcId = { { "Rend", "available", 4, "Rank 1" }, { "Thunder Clap", "unavailable", 6, "Rank 1" } }, 0, {}, nil, true, 88
        spells = { { 10, "Strike", "Rank 1" } }
        GetNumTrainerServices = function() return #list end
        GetTrainerServiceInfo = function(i) return list[i][1], list[i][2], 0, list[i][3], list[i][4] end
        GetTrainerServiceTypeFilter = function(f) return f ~= "unavailable" or filter end
        C_Trainer = { GetTrainerType = function() return kind end }
        C_SpellBook = { GetNumSpellBookSkillLines = function() return 1 end,
            GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = #spells } end,
            GetSpellBookItemInfo = function(i) local s = spells[i] return { spellID = s[1], name = s[2], subName = s[3], isPassive = s[4] == true } end }
        C_Spell = { PickupSpell = function(id) cursor = not W().noPickup and id or nil end }
        GetActionInfo = function(s) local a = slots[s] if a then return a[1], a[2] end end
        PlaceAction = function(s) if W().refuse or not cursor then return end local old = slots[s] slots[s] = { "spell", cursor } cursor = old and old[2] end
        ClearCursor = function() cursor = nil end
        GetCursorInfo = function() if cursor then return "spell", cursor end end
        GetActionBarPage = function() return 1 end
        GetBonusBarOffset = function() return 0 end
        GetActionBarToggles = function() return false, false, false, false end
    end
    local function show()
        W().talking, W().guid = "npc", "Creature-0-1-1-1-" .. npcId .. "-000001"
        fire("TRAINER_SHOW")
        wait(0.5)
    end
    local function close()
        W().talking = nil
        fire("TRAINER_CLOSED")
        fire("TRAINER_CLOSED")
        wait(2)
    end
    local function visit() show() close() end
    local function school()
        route({ t("a", 1, { { "A", 1 }, { "A", 2 } }, "Take both.", 4.2), t("a", 2, { { "L", PLACES, 1 } }, "", 4.2), t("b", 1, { { "A", 3 } }, "Then three.", 4.6),
            t("c", 1, { { "L", PLACES, 1 } }, "", 6.3), t("d", 1, { { "A", 4 } }, "Four.", 6.5) })
    end
    local function toTrainer(opts, char)
        school()
        begin(opts or { level = 4 }, char)
        client()
        take(1)
        take(2)
        wait(1)
    end
    local real = C_EventUtils
    -- Once without TRAINER_CLOSED, which run.lua's client does not know: the player walks off.
    toTrainer()
    local first = at()
    show()
    wait(5)
    ok(at() == first, "training: a game without the closing event: still there")
    W().talking = nil
    wait(4)
    ok(at() ~= first and NS().char.trained, "training: a game without the closing event: left")
    C_EventUtils = nil
    toTrainer()
    ok(has("Train spells") and has("Frang (42.9") == false and has("Frang"), "training: the quests of the stop are done, the training stays")
    local row = at()
    ok(row[5] == 42.89 and row[6] == 69.44 and row[7][1][2] == 88, "training: the trainer of the player's class")
    is(X.layout(), nil, "training: layout")
    W().talking, W().guid = "npc", "Creature-0-1-1-1-88-000001"
    fire("GOSSIP_SHOW")
    wait(1)
    fire("GOSSIP_CLOSED")
    W().talking = nil
    wait(3)
    ok(at() == row, "training: talking to the trainer is no visit")
    take(3)
    ok(at() == row and has("Train spells"), "training: what is done after it does not carry it away")
    show()
    ok(at() == row, "training: not while the list is open")
    close()
    ok(at() ~= row and NS().char.trained.level == 4 and NS().char.trained.next == 6, "training: closed with nothing bought: done")
    ok(not has("Rend"), "training: what was not bought is never mentioned")
    X.press("Undo")
    wait(2)
    ok(at() == row, "training: undo brings it back")
    visit()
    ok(at() ~= row, "training: the next visit ticks it again")
    reload()
    client()
    ok(at() and at()[1] ~= "durotar-1-12:a", "training: it stays after a reload")
    W().level = 5
    fire("PLAYER_LEVEL_UP", 5)
    wait(1)
    ok(not has("new since your last visit"), "training: no reminder while nothing is new")
    ok(X.P().status(X.P().route().tasks[2]) == "done", "training: a level does not reopen a stop")

    for _, c in ipairs({ { "a profession trainer", function() kind = 2 end }, { "a pet trainer", function() kind = 3 end },
        { "a weapon master", function() npcId = 5 list = { { "Staves", "available", 1, "" } } end },
        { "an empty list somewhere else", function() npcId = 5 list = {} end } }) do
        toTrainer()
        row = at()
        c[2]()
        visit()
        ok(at() == row and NS().char.trained == nil, "training: " .. c[1] .. " is no visit")
    end
    toTrainer()
    row = at()
    list = {}
    visit()
    ok(at() ~= row, "training: the guide's own trainer with nothing left to show is one")
    -- Not enough money for anything on the list: no visit, and the window says what is missing.
    local money, getCost, getMoney = 40, GetTrainerServiceCost, GetMoney
    GetTrainerServiceCost = function() return 100 end
    GetMoney = function() return money end
    toTrainer()
    row = at()
    visit()
    ok(at() == row and NS().char.trained == nil, "training: nothing on the list can be paid for: the stop stays open")
    ok(has("the cheapest costs 1s 0c and you have 40c") and has("Sell what you do not need"), "training: and the window says what is missing")
    is(X.layout(), nil, "training: short of money: layout")
    money = 250
    X.UI().refresh()
    wait(1)
    ok(has("You can pay for new abilities now"), "training: sold something: back to the trainer")
    show()
    money = 150
    close()
    ok(at() ~= row and NS().char.trained ~= nil and not has("You can pay"), "training: bought: done, and the line goes")
    toTrainer()
    row = at()
    money = 500
    visit()
    ok(at() ~= row, "training: enough money and nothing bought is the player's business")
    GetTrainerServiceCost, GetMoney = getCost, getMoney
    toTrainer()
    npcId = 6
    visit()
    ok(NS().char.trained ~= nil, "training: any trainer with ranks is one")
    toTrainer({ level = 3 })
    row = at()
    visit()
    ok(at() ~= row, "training: at the stop a level early also counts")
    toTrainer()
    filter = false
    visit()
    ok(NS().char.trained.next == nil, "training: a list that hides what comes later knows no next level")
    school()
    begin({ level = 6 }, { joinedLevel = 6 })
    ok(at() and at()[1] ~= "durotar-1-12:a" or at()[7][1][1] ~= "L", "training: a character that joined above it is not sent there")
    toTrainer(nil, { trained = { level = "x", n = {}, next = 0 / 0 } })
    ok(at() ~= nil, "training: nonsense in the saved data")
    X.clean("training")
    -- Hidden until it is due.
    local function isTraining() return at() and at()[7][1] and at()[7][1][1] == "L" end
    school()
    begin({ level = 1 })
    client()
    take(1)
    take(2)
    wait(1)
    ok(at() and at()[1] == "durotar-1-12:b", "due: at level 1 the training is passed over")
    ok(X.L().listCount() == X.L().count() - 2, "due: and the list shows neither training")
    W().level = 2
    fire("PLAYER_LEVEL_UP", 2)
    wait(1)
    take(3)
    ok(isTraining() and at()[1] == "durotar-1-12:c", "due: level 2: the next training is there")
    ok(X.L().listCount() == X.L().count() - 1, "due: the list shows it, the one left behind stays hidden")
    X.clean("due: level")
    getMoney = GetMoney
    money = 0
    GetMoney = function() return money end
    school()
    begin({ level = 4 })
    client()
    take(1)
    take(2)
    wait(1)
    ok(at() and at()[1] == "durotar-1-12:b", "due: no money: passed over")
    money = 5
    fire("PLAYER_MONEY")
    wait(1)
    take(3)
    ok(isTraining() and at()[1] == "durotar-1-12:c", "due: some copper: the next training is there")
    GetMoney = getMoney
    X.clean("due: money")
    school()
    begin({ level = 3 }, { trained = { level = 2, next = 4, n = 1 } })
    client()
    take(1)
    take(2)
    wait(1)
    ok(at() and at()[1] == "durotar-1-12:b", "due: after a visit, not before the level its list showed")
    X.clean("due: after a visit")
    -- The reminder.
    toTrainer()
    visit()
    take(3)
    W().done[4] = true
    route({ t("x", 1, { { "A", 2 } }, "Two.") })
    begin({ level = 6 }, { trained = { level = 4, next = 6, n = 1 } })
    ok(has("new since your last visit"), "training: a reminder when something new has come")
    X.press("Not now")
    ok(not has("new since your last visit"), "training: Not now")
    X.clean("reminder")

    -- Action bars -----------------------------------------------------------------------------------
    local function learn(id, name, rank, passive) spells[#spells + 1] = { id, name, rank, passive } end
    local function slot(n) return slots[n] and slots[n][1] .. slots[n][2] or "-" end
    local function lesson(before, during)
        toTrainer()
        slots[1], slots[2] = { "spell", 10 }, { "macro", 10 }
        if before then before() end
        show()
        during()
        close()
    end
    lesson(nil, function() learn(11, "Strike", "Rank 2") end)
    ok(slot(1) == "spell11" and slot(2) == "macro10" and cursor == nil, "bars: a higher rank takes the place of the old one, a macro stays")
    ok(has("On your action bars now: Strike (rank 2)"), "bars: and says so")
    is(X.layout(), nil, "bars: layout")
    X.press("Put the old ranks back")
    ok(slot(1) == "spell10" and not has("On your action bars now"), "bars: undo")
    lesson(nil, function() learn(11, "Strike", "Rank 2") learn(12, "Strike", "Rank 3") end)
    is(slot(1), "spell12", "bars: of several ranks the highest")
    lesson(function() learn(9, "Heal", "Rank 1") learn(8, "Heal", "Rank 2") slots[3], slots[4] = { "spell", 9 }, { "spell", 8 } end, function() learn(7, "Heal", "Rank 3") end)
    ok(slot(3) == "spell9" and slot(4) == "spell7", "bars: a low rank kept on purpose stays")
    lesson(function() slots[7] = { "spell", 10 } end, function() learn(11, "Strike", "Rank 2") end)
    ok(slot(1) == "spell11" and slot(7) == "spell11", "bars: both places")
    lesson(nil, function() learn(11, "Strike", "Rank 2") slots[1] = { "spell", 11 } end)
    ok(not NS().learned, "bars: where the game did it nothing is said")
    lesson(function() W().combat = false end, function() learn(11, "Strike", "Rank 2") W().combat = true end)
    ok(slot(1) == "spell10" and has("after the fight"), "bars: not in a fight")
    W().combat = false
    fire("PLAYER_REGEN_ENABLED")
    wait(1)
    is(slot(1), "spell11", "bars: but after it")
    lesson(nil, function() learn(11, "Strike", "Rank 2") cursor = 99 end)
    ok(slot(1) == "spell10" and cursor == 99 and has("Your bars still have the old one"), "bars: what is on the cursor stays there")
    cursor = nil
    X.press("Update my bars")
    is(slot(1), "spell11", "bars: by the button then")
    lesson(function() W().refuse = true end, function() learn(11, "Strike", "Rank 2") end)
    ok(slot(1) == "spell10" and has("Your bars still have the old one") and not has("On your action bars now"), "bars: a refused placing is never called done")
    X.press("Not now")
    ok(not has("Your bars still"), "bars: Not now")
    lesson(function() NS().db.ranks = false end, function() learn(11, "Strike", "Rank 2") end)
    ok(slot(1) == "spell10" and has("Update my bars"), "bars: switched off: asks")
    NS().db.ranks = nil
    lesson(nil, function() learn(20, "Rend", "Rank 1") learn(21, "Toughness", "Rank 1", true) end)
    ok(has("New: Rend") and not has("Toughness") and slot(3) == "-", "bars: a new spell is offered, a passive one is not, nothing is placed unasked")
    X.press("Put on bar")
    ok(slot(3) == "spell20" and not has("New: Rend"), "bars: on the first free place")
    lesson(function() for k = 1, 12 do slots[k] = slots[k] or { "macro", k } end end, function() learn(20, "Rend", "Rank 1") end)
    X.press("Put on bar")
    ok(X.toast("no free place") and has("New: Rend"), "bars: no free place: says so")
    X.press("Not now")
    ok(not has("New: Rend"), "bars: Not now for a spell")
    lesson(nil, function() learn(20, "Rend", "Rank 1") end)
    GetBonusBarOffset = function() return 1 end
    X.press("Put on bar")
    ok(X.toast("no free place") and slot(3) == "-", "bars: in a stance the first bar is left alone")
    for _, name in ipairs({ "C_SpellBook", "GetActionInfo", "PlaceAction", "C_Spell", "ClearCursor", "GetCursorInfo", "GetTrainerServiceInfo", "C_Trainer", "GetTrainerServiceTypeFilter" }) do
        lesson(function() _G[name] = nil end, function() learn(11, "Strike", "Rank 2") learn(20, "Rend", "Rank 1") end)
        ok(NS().char.trained ~= nil, "bars: a game without " .. name)
        X.clean("without " .. name)
    end
    for _, k in ipairs({ "GetNumTrainerServices", "GetTrainerServiceInfo", "GetTrainerServiceTypeFilter", "C_Trainer", "C_SpellBook", "C_Spell", "GetActionInfo", "PlaceAction",
        "ClearCursor", "GetCursorInfo", "GetActionBarPage", "GetBonusBarOffset", "GetActionBarToggles" }) do _G[k] = nil end
    C_EventUtils = real
    X.guide(nil)
end
