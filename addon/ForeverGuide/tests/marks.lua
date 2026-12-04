-- ForeverGuide markers (plan §8.8). Run by tests/ui.lua with its client. X: what of it the cases need.

return function(X)
    local login, fire, wait, ok, is, has, press, copy = X.login, X.fire, X.wait, X.ok, X.is, X.has, X.press, X.copy
    local function NS() return X.NS() end
    local function W() return X.W() end
    local names = { "C_NamePlate", "C_CVar", "UnitIsDead", "UnitCanAttack", "issecretvalue" }
    local real = {}
    for _, k in ipairs(names) do real[k] = _G[k] end

    local units, plates, vars, sets, listed
    local SECRET = {}
    local function client()
        units, plates, sets = {}, {}, 0
        C_NamePlate = {
            GetNamePlateForUnit = function(u) return plates[u] end,
            GetNamePlates = function()
                listed = (listed or 0) + 1
                local out = {}
                for _, p in pairs(plates) do out[#out + 1] = p end
                return out
            end,
        }
        C_CVar = { GetCVar = function(n) return vars[n] end, SetCVar = function(n, v)
            assert(not W().combat, "set in a fight")
            vars[n], sets = v, sets + 1
        end }
        UnitIsDead = function(u) return units[u] and units[u].dead == true end
        UnitCanAttack = function(_, u) return units[u] and units[u].foe == true end
        issecretvalue = function(v) return rawequal(v, SECRET) end
    end
    local function look()
        UnitGUID = function(u) return units[u] and units[u].guid end
    end
    local function plate(u, id, more)
        units[u] = { guid = id == SECRET and SECRET or type(id) == "string" and id or ("Creature-0-4170-1-41-%d-00001A2B3C"):format(id) }
        for k, v in pairs(more or {}) do units[u][k] = v end
        local p = CreateFrame("Frame")
        p.GetObjectType, p.namePlateUnitToken = function() return "Frame" end, u
        plates[u] = p
        fire("NAME_PLATE_UNIT_ADDED", u)
    end
    local function gone(u, unreadable)
        if unreadable then units[u] = nil end
        fire("NAME_PLATE_UNIT_REMOVED", u)
        units[u], plates[u] = nil, nil
    end
    local function marked(u)
        local f = NS().Marks.shown[u]
        return f ~= nil and f.shown == true and f.parent == plates[u]
    end
    local function count()
        local n = 0
        for _ in pairs(NS().Marks.shown) do n = n + 1 end
        return n
    end
    local function t(step, actions, text, kind)
        return { "durotar-1-12:" .. step, 1, kind or 1, 1411, 50, 50, actions, text, nil, nil, 1 }
    end
    local PLACES = "Warrior:88:Frang:1411:42.89:69.44"
    local tasks = { t("a", { { "A", 1 } }, "Gornek: accept Boars."), t("b", { { "C", 1 } }, "Kill boars.", 2), t("c", { { "T", 1 }, { "A", 12 } }, "Zureetha: hand in."),
        t("d", { { "L", PLACES, 1 } }, ""), t("e", { { "A", 3 } }, "Last.") }
    X.guide(function()
        return { id = "durotar-1-12", title = "Durotar", levels = { 1, 12 }, steps = {}, tasks = copy(tasks),
            npcs = " n10a1t12 n20t1a12 n30a11t11 o40a1 n50a3 ", mobs = " 1:1o,1 b:1q ",
            quests = { [1] = { 1, 1, "Boars" }, [12] = { 1, 1, "Twelve" }, [3] = { 1, 1, "Three" } } }
    end)
    local function begin(v, db, opts)
        vars = v or { nameplateShowFriendlyNpcs = "1" }
        client()
        login(opts or { level = 1 }, { sure = true, joinedLevel = 1, tracker = { known = true } }, db)
        look()
        wait(1)
    end
    local function take(q)
        W().log[q] = { objectives = { { text = "Boar slain", numFulfilled = 0, numRequired = 5, finished = false } } }
        fire("QUEST_ACCEPTED", q)
        fire("QUEST_LOG_UPDATE")
        wait(2)
    end

    begin()
    ok(NS().Marks ~= nil and X.L().current()[1] == "durotar-1-12:a", "markers: the first task is on show")
    plate("nameplate1", 10)
    ok(marked("nameplate1"), "markers: who gives the quest")
    for u, id in pairs({ nameplate2 = 20, nameplate3 = 30, nameplate4 = 40, nameplate5 = 60, nameplate6 = 99 }) do
        plate(u, id)
        ok(not marked(u), "markers: not NPC " .. id)
        gone(u)
    end
    plate("nameplate2", SECRET)
    plate("nameplate3", "Player-4170-00001A")
    plate("nameplate4", "Pet-0-4170-1-41-10-00001A")
    plate("nameplate5", 10, { dead = true })
    is(count(), 1, "markers: nobody unreadable, no player, pet or corpse")
    ok(pcall(fire, "NAME_PLATE_UNIT_ADDED", SECRET) and pcall(fire, "NAME_PLATE_UNIT_ADDED", nil), "markers: a unit that is none")
    plate("nameplate6", 10)
    is(count(), 2, "markers: two of them")
    for k = 2, 6 do gone("nameplate" .. k) end
    gone("nameplate1", true)
    is(count(), 0, "markers: gone with the plate, even when nobody can say who it was")
    local made = NS().Marks.made
    plate("nameplate1", 10)
    plate("nameplate1", 10)
    is(NS().Marks.made, made, "markers: used again")
    is(count(), 1, "markers: one a plate")
    plate("nameplate1", 99)
    is(count(), 0, "markers: a plate that became somebody else's")

    -- The step changes: theirs goes, those on screen already get one.
    plate("nameplate1", 10)
    plate("nameplate2", 60, { foe = true })
    take(1)
    ok(X.L().current()[1] == "durotar-1-12:b", "markers: the next task")
    ok(not marked("nameplate1") and marked("nameplate2"), "markers: from the giver to the monster")
    plate("nameplate3", 61)
    ok(marked("nameplate3"), "markers: each of its monsters")
    plate("nameplate4", 62)
    ok(not marked("nameplate4"), "markers: quest 11's are not quest 1's")
    local before = listed
    for _ = 1, 5 do X.UI().refresh() wait(0.1) end
    is(listed, before, "markers: the same task is not looked up again")

    -- The click.
    ok(press("Kill boars."), "markers: the step can be clicked")
    is(count(), 0, "markers: hidden by a click")
    plate("nameplate5", 60)
    is(count(), 0, "markers: and no new ones")
    press("Kill boars.")
    is(count(), 3, "markers: back with the next click")
    press("Kill boars.")
    W().log[1].ready, W().log[1].objectives[1].finished, W().log[1].objectives[1].numFulfilled = true, true, 5
    fire("QUEST_LOG_UPDATE")
    wait(2)
    ok(X.L().current()[1] == "durotar-1-12:c", "markers: on to the hand-in")
    plate("nameplate6", 20)
    ok(marked("nameplate6"), "markers: a click holds for its task only")
    gone("nameplate6")
    plate("nameplate1", 10)
    ok(not marked("nameplate1"), "markers: one who takes quest 12 is not who gives it")

    -- Hidden, shown, switched off.
    plate("nameplate6", 20)
    NS().UI.show(false)
    ok(count() == 0 and not X.heard("NAME_PLATE_UNIT_ADDED"), "markers: none and nothing heard while the window is hidden")
    NS().UI.show(true)
    wait(0.5)
    ok(marked("nameplate6") and X.heard("NAME_PLATE_UNIT_ADDED"), "markers: back with the window")
    NS().UI.act("marks")
    wait(0.5)
    ok(count() == 0 and NS().db.marks == false and not X.heard("NAME_PLATE_UNIT_ADDED"), "markers: switched off")
    ok(not press("Zureetha"), "markers: then the step is no button")
    NS().UI.act("marks")
    wait(0.5)
    ok(marked("nameplate6"), "markers: switched on")
    W().combat = true
    gone("nameplate6")
    plate("nameplate6", 20)
    ok(marked("nameplate6"), "markers: in a fight too")
    W().combat = false
    IsInInstance = function() return true, "party" end
    gone("nameplate6")
    plate("nameplate6", 20)
    ok(not marked("nameplate6"), "markers: not in a dungeon")
    IsInInstance = function() return false end
    for k = 10, 59 do plate("nameplate" .. k, 20) end
    ok(NS().Marks.made == 40 and count() == 40, "markers: forty at most")

    -- The trainer: at level 2 (at 1 there is nothing to train yet).
    W().level = 2
    fire("PLAYER_LEVEL_UP", 2)
    W().log[1], W().done[1] = nil, true
    fire("QUEST_TURNED_IN", 1, 1, 1)
    fire("QUEST_REMOVED", 1)
    take(12)
    ok(X.L().current()[1] == "durotar-1-12:d", "markers: on to the training")
    is(count(), 0, "markers: all of the last task gone")
    plate("nameplate1", 88)
    ok(marked("nameplate1"), "markers: the trainer")

    -- Friendly nameplates.
    begin({ nameplateShowFriendlyNPCs = "0" })
    ok(has("friendly nameplates") and sets == 0, "markers: asks, and changes nothing unasked")
    is(X.layout(), nil, "markers: layout")
    press("Not now")
    ok(not has("friendly nameplates") and NS().db.platesAsked == true, "markers: asks once")
    is(vars.nameplateShowFriendlyNPCs .. sets, "00", "markers: No leaves the setting alone")
    begin({ nameplateShowFriendlyNPCs = "0" })
    press("Turn on")
    is(vars.nameplateShowFriendlyNPCs, "1", "markers: Turn on")
    is(NS().db.plateWas, "0", "markers: what it was is kept")
    NS().UI.act("plates", false)
    ok(vars.nameplateShowFriendlyNPCs == "0" and NS().db.plateWas == nil, "markers: put back")
    W().combat = true
    NS().UI.act("plates", true)
    is(vars.nameplateShowFriendlyNPCs, "0", "markers: not in a fight")
    NS().UI.act("plates", false)
    NS().UI.act("plates", true)
    W().combat = false
    fire("PLAYER_REGEN_ENABLED")
    wait(0.5)
    is(vars.nameplateShowFriendlyNPCs, "1", "markers: but after it, the last answer")
    is(sets, 3, "markers: set once")
    fire("PLAYER_REGEN_ENABLED")
    wait(0.5)
    is(sets, 3, "markers: and not again")

    -- Enemy nameplates: asked on a step with monsters, after the friendly ones.
    begin({ nameplateShowFriendlyNpcs = "0", nameplateShowEnemies = "0" })
    ok(has("friendly nameplates") and not has("enemy nameplates"), "markers: no monsters, not asked about enemy nameplates")
    press("Not now")
    take(1)
    ok(has("enemy nameplates") and sets == 0, "markers: a step with monsters asks about enemy nameplates")
    is(X.layout(), nil, "markers: enemy nameplates: layout")
    press("Turn on")
    ok(vars.nameplateShowEnemies == "1" and vars.nameplateShowFriendlyNpcs == "0" and NS().db.enemyPlateWas == "0", "markers: Turn on enemy nameplates")
    ok(NS().db.enemyPlatesAsked == true and not has("enemy nameplates"), "markers: asked once about enemy nameplates")
    W().combat = true
    NS().UI.act("enemyplates", false)
    NS().UI.act("plates", true)
    W().combat = false
    fire("PLAYER_REGEN_ENABLED")
    wait(0.5)
    ok(vars.nameplateShowEnemies == "0" and NS().db.enemyPlateWas == nil and vars.nameplateShowFriendlyNpcs == "1", "markers: both after the fight, enemy ones put back")
    begin({ nameplateShowFriendlyNpcs = "1", nameplateShowEnemies = "1" })
    take(1)
    ok(not has("enemy nameplates"), "markers: not asked when they are on")
    begin({ nameplateShowFriends = "0" })
    ok(NS().Marks.plates() == false, "markers: another name of the setting")
    begin({})
    ok(not has("friendly nameplates") and NS().Marks.plates() == nil, "markers: a client without it is not asked about it")
    begin({ nameplateShowFriendlyNpcs = "0" }, { marks = false })
    ok(not has("friendly nameplates"), "markers: not asked when switched off")
    begin(nil, nil, { level = 1, noCompile = true })
    plate("nameplate1", 10)
    ok(marked("nameplate1"), "markers: without text code")
    begin(nil, nil, { level = 1, missing = { CreateAnimationGroup = true } })
    plate("nameplate1", 10)
    ok(marked("nameplate1"), "markers: without animations")

    -- A card of three: the monsters of all that is open, and a click holds for the whole card.
    local own = tasks
    local function f(idx, x, q, n) return { "durotar-1-12:f", idx, 2, 1411, x, 50, { { "C", q, n } }, "Kill " .. idx .. ".", nil, nil, 1 } end
    tasks = { f(1, 50, 1, 1), f(2, 60, 12, 1), f(3, 45, 1, 2), t("e", { { "A", 3 } }, "Last.") }
    local function log()
        local o = {}
        for k = 1, 2 do o[k] = { text = "Mob " .. k .. " slain", numFulfilled = 0, numRequired = 5, finished = false } end
        return { objectives = o }
    end
    local mob, mob12 = 60, 62
    begin(nil, nil, { level = 1, log = { [1] = log(), [12] = log() } })
    ok(X.L().trip() and #X.L().trip() == 3, "markers: a card of three")
    local ids = 0
    for _ in pairs(NS().Marks.ids) do ids = ids + 1 end
    ok(ids >= 2, "markers: the monsters of all quests of the card (" .. ids .. ")")
    local one
    for id in pairs(NS().Marks.ids) do one = id end
    plate("nameplate1", one)
    ok(marked("nameplate1"), "markers: one of them")
    listed = 0
    local from = X.UI().from
    W().west = -100
    X.L().update()
    X.UI().refresh()
    wait(1)
    ok(X.L().current()[2] == 1 and listed == 0, "markers: the player moves: the place and its markers stay, nothing is drawn again")
    is(X.UI().from, from, "markers: and the card does not jump")
    press("Kill 1.")
    ok(not marked("nameplate1"), "markers: hidden for the card")
    W().log[12].objectives[1].finished, W().log[12].objectives[1].numFulfilled = true, 5
    fire("QUEST_LOG_UPDATE")
    wait(2)
    ok(NS().Marks.muted and not marked("nameplate1"), "markers: still hidden when one of it is done")
    tasks = own

    -- Two kinds of monster for one quest: those of a finished objective lose their marker.
    tasks = { t("g", { { "C", 1 } }, "Kill both.", 2), t("e", { { "A", 3 } }, "Last.") }
    local nameOf = UnitName
    UnitName = function(u)
        if units[u] then return units[u].name end
        return nameOf and nameOf(u)
    end
    begin(nil, nil, { level = 1, log = { [1] = { objectives = {
        { text = "0/5 Mottled Boar slain", type = "monster", numFulfilled = 0, numRequired = 5, finished = false },
        { text = "0/3 Scorpid Worker slain", type = "monster", numFulfilled = 0, numRequired = 3, finished = false },
    } } } })
    plate("nameplate1", 60, { name = "Mottled Boar" })
    plate("nameplate2", 61, { name = "Scorpid Worker" })
    ok(marked("nameplate1") and marked("nameplate2"), "markers: both kinds while both are open")
    local two = W().log[1].objectives
    two[1].finished, two[1].numFulfilled = true, 5
    fire("QUEST_LOG_UPDATE")
    wait(2)
    ok(not marked("nameplate1") and marked("nameplate2"), "markers: not over what is done")
    plate("nameplate3", 60, { name = "Mottled Boar" })
    ok(not marked("nameplate3"), "markers: and no new one over it")
    plate("nameplate4", 61, { name = "Elder Scorpid" })
    ok(marked("nameplate4"), "markers: one that no objective names, while a kill is open")
    UnitName = nameOf
    tasks = own

    X.clean("markers")
    for _, k in ipairs(names) do _G[k] = real[k] end
    X.guide(nil)
    login({ level = 1 }, { tracker = { known = true } })
    ok(NS().Marks == nil, "markers: not loaded without nameplates")
    for _, opts in ipairs({ { all_ = true }, { all_ = true, noCompile = true } }) do
        login(opts, { tracker = { known = true } })
        ok(NS().Marks == nil, "markers: everything at login, no nameplates")
        X.clean("markers: everything at login, no nameplates")
    end
end
