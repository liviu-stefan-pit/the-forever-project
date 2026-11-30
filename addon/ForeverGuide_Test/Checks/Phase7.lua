-- Planner (plan §7.1 to §7.3, §7.5): which task next, talking to NPCs. Nothing here ticks, skips or moves anything; what the
-- planner notes down while a check runs (put off, skipped) is given back as it was.

local _, T = ...
local safe, num, call = T.safe, T.num, T.call

local function horde()
    return safe(UnitFactionGroup, "player") ~= "Alliance"
end

-- The guide with its planner, loaded when it is not yet; nil and why not.
local function planner()
    local NS = T.guide()
    if not NS or not NS.Progress or not NS.Loader then return nil, "ForeverGuide is not loaded. Click Does not work." end
    if not NS.Planner and not T.inCombat() then NS.Loader.part("Planner") end
    if not NS.Planner then return nil, "The guide's planner is not loaded. Click Does not work." end
    if not NS.Progress.route() then return nil, "Waiting for the guide." end
    return NS
end

local function copy(t)
    local out = {}
    for k, v in pairs(type(t) == "table" and t or {}) do out[k] = type(v) == "table" and copy(v) or v end
    return out
end

-- Plans while the check is on screen.
local function borrow(env)
    local NS = planner()
    if not NS then return end
    local A, c = NS.Arrow, NS.char
    env.mem.kept = { off = A.off, arrow = NS.db.arrow, started = NS.Planner.started and not NS.Planner.asleep, postponed = copy(c.postponed), skipped = copy(c.skipped),
        catchup = copy(c.catchup) }
    A.off, NS.db.arrow = false, true
    NS.Planner.start()
    A.show()
end
local function giveBack(env)
    local NS, kept = T.guide(), env.mem.kept
    if not NS or not kept then return end
    NS.Arrow.off, NS.db.arrow = kept.off or (not kept.started) or nil, kept.arrow
    NS.char.postponed, NS.char.skipped, NS.char.catchup = kept.postponed, kept.skipped, kept.catchup
    if not kept.started then NS.Planner.asleep, NS.Progress.focus = true, false end
    NS.Arrow.show()
end

T.add({ id = "p7.api", phase = "7", title = "Calls of the planner", auto = true, measure = function()
    local out, missing = {}, {}
    for _, path in ipairs({ "UnitExists", "UnitGUID", "C_PlayerInfo.GetContentDifficultyQuestForPlayer", "C_GossipInfo.GetAvailableQuests",
        "loadstring" }) do
        if type(T.lookup(path)) ~= "function" then missing[#missing + 1] = path end
    end
    for _, e in ipairs({ "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "GOSSIP_CLOSED", "QUEST_FINISHED",
        "MERCHANT_CLOSED", "TRAINER_CLOSED", "TAXIMAP_CLOSED" }) do
        if not T.eventValid(e) then missing[#missing + 1] = e end
    end
    out.missing = table.concat(missing, " ")
    local difficulty = T.lookup("Enum.RelativeContentDifficulty")
    if type(difficulty) == "table" then
        for name, v in pairs(difficulty) do out["difficulty" .. tostring(name)] = v end
    end
    return #missing == 0, out
end })

-- The client's difficulty of every quest in the log against the rule used for the others (§7.2).
T.add({ id = "p7.difficulty", phase = "7", title = "How hard the quests in the log are", auto = true, measure = function()
    local NS = T.guide()
    local level = safe(UnitLevel, "player")
    local route = NS and NS.Progress and NS.Progress.route()
    if not route or not num(level) then return "info", { why = "no guide yet" } end
    local out, n, differ = {}, 0, 0
    for i = 1, 40 do
        local q = call("C_QuestLog.GetQuestIDForLogIndex", i)
        local m = num(q) and route.quests[q]
        if m and m[1] then
            local d = call("C_PlayerInfo.GetContentDifficultyQuestForPlayer", q)
            local rule = m[1] - level >= 5 and 4 or m[1] - level >= 3 and 3 or 0
            n = n + 1
            if num(d) and (d >= 3 or rule >= 3) and d ~= rule then differ = differ + 1 end
            out["q" .. q] = string.format("level %d, you %d: game %s, rule %d", m[1], level, tostring(d), rule)
        end
    end
    out.quests, out.differ = n, differ
    return n == 0 and "info" or differ == 0, out
end })

T.add({
    id = "p7.nearest", phase = "7", title = "The nearest task",
    text = "The arrow at the top of the screen now points at the task of your guide that is the nearest of the current step. " ..
        "Walk or ride about 60 yards in any direction (not on a flight).",
    ask = "Is what the arrow points at a place your guide would send you to now?",
    fit = horde, who = "a Horde character",
    here = function() return not T.inCombat() and safe(UnitOnTaxi, "player") ~= true end, go = "Finish the fight or the flight first.",
    start = borrow, stop = giveBack,
    measure = function(env)
        local NS, why = planner()
        if not NS then return nil, nil, why end
        local L, m = NS.Planner, env.mem
        local row, _, how = L.current()
        if not row then return "info", { why = "nothing to show" } end
        local n, w, i = NS.State.position()
        if not n then return nil, nil, "No position here. Go outside. If it stays like this, click Does not work." end
        m.from = m.from or { n, w }
        m.far = math.max(m.far or 0, math.sqrt((n - m.from[1]) ^ 2 + (w - m.from[2]) ^ 2))
        if m.far < 50 then return nil, nil, string.format("%d of 50 yards.", m.far) end
        local G, _, _, _, cand, count, at = L.at()
        local best, mine
        for k = 1, count do
            local t = G.tasks[cand[k]]
            local yards = NS.Geo.distance(n, w, i, t[4], t[5], t[6])
            if yards and (not best or yards < best) then best = yards end
            if cand[k] == at then mine = yards end
        end
        -- Eight yards between two looks and fifteen before it turns, twice eight for both ends.
        local ok = how == "catchup" or not best or (mine ~= nil and mine - best <= 31)
        return ok, { task = row[1] .. "#" .. row[2], how = how, stops = count, yards = mine, nearest = best, state = (NS.Arrow.text()) }
    end,
})

T.add({
    id = "p7.cost", phase = "7", title = "Cost of planning",
    text = "Stand still for a moment. Nothing else to do.",
    fit = horde, who = "a Horde character", each = true,
    here = function() return not T.inCombat() and safe(UnitOnTaxi, "player") ~= true end, go = "Finish the fight or the flight first.",
    start = borrow, stop = giveBack,
    measure = function(env)
        local NS, why = planner()
        if not NS then return nil, nil, why end
        if not NS.Planner.current() then return "info", { why = "nothing to show" } end
        env.mem.n = (env.mem.n or 0) + 1
        if env.mem.n < 4 then return nil, nil, "Measuring." end
        local plan = T.perf(NS.Planner.update, 200)
        local list = T.perf(function()
            NS.Planner.behind(3)
        end, 20)
        local _, _, _, _, _, count = NS.Planner.at()
        -- The rare code is compiled once in these 20 calls.
        return (plan.ms or 9) < 1 and (list.ms or 9) < 4, { plan = plan, behind = list, stops = count }
    end,
})

-- What the guide knows, to see that it does not change.
local function progress(NS)
    local P = NS.Progress
    local c, t = NS.char.cursor, P.current()
    local out = { tostring(c and c.pack), tostring(c and c.step), tostring(c and c.idx), tostring(t and t[1]), tostring(t and t[2]), tostring(P.touched) }
    for step, list in pairs(NS.char.ticks) do
        local n = 0
        for _ in pairs(list) do n = n + 1 end
        out[#out + 1] = step .. n
    end
    table.sort(out)
    return table.concat(out, " ")
end

T.add({
    id = "p7.window", phase = "7", title = "Looking is not doing",
    text = "Talk to anybody who has a quest for you or takes one, read what they say, and close the window again. " ..
        "Take nothing and hand in nothing.",
    ask = "Did the guide stay as it was (no message, the arrow did not move on)?",
    fit = horde, who = "a Horde character",
    here = function() return not T.inCombat() and safe(UnitOnTaxi, "player") ~= true end, go = "Finish the fight or the flight first.",
    start = borrow, stop = giveBack,
    measure = function(env)
        local NS, why = planner()
        if not NS then return nil, nil, why end
        local m = env.mem
        local talking = NS.State.talking()
        if not m.open then
            if not talking then
                m.before, m.count = progress(NS), NS.Progress.count
                return nil, nil, "Waiting for you to talk to somebody."
            end
            m.open = 0
        end
        if talking then
            m.open = m.open + 1
            local talk = NS.Planner.talk()
            m.talk = talk or m.talk
            return nil, nil, "Now close it."
        end
        m.closed = (m.closed or 0) + 1
        if m.closed < 3 then return nil, nil, "Measuring." end
        local talk = m.talk
        return progress(NS) == m.before, { npc = talk and talk.npc, accept = talk and table.concat(talk.accept, ", "),
            turnin = talk and table.concat(talk.turnin, ", "), other = talk and #talk.other, open = m.open / 2,
            before = progress(NS) ~= m.before and m.before or nil, after = progress(NS) ~= m.before and progress(NS) or nil }
    end,
})

T.add({
    id = "p7.calm", phase = "7", title = "The card waits until you are done talking",
    text = "Follow the arrow to where your guide takes or hands in quests, and do all that the guide asks for there. " ..
        "Keep the window of the NPC open for a second after the last one. Skip it for now if that is far away.",
    ask = "Did the arrow stay until you closed the window, and then move on to the next place?",
    fit = horde, who = "a Horde character",
    here = function() return safe(UnitOnTaxi, "player") ~= true end, go = "Finish the flight first.",
    start = borrow, stop = giveBack,
    measure = function(env)
        local NS, why = planner()
        if not NS then return nil, nil, why end
        local m = env.mem
        local row, held = NS.Planner.current()
        if held then
            m.held = (m.held or 0) + 1
            return nil, nil, "Now close the window."
        end
        if not m.held then
            m.row = row
            return nil, nil, "Waiting for a quest of your guide to be taken or handed in."
        end
        return row ~= m.row, { held = m.held / 2 }
    end,
})

T.add({ id = "p7.plan", phase = "7", title = "What the planner put off", auto = true, measure = function()
    local NS = T.guide()
    if not NS or not NS.Progress or not NS.Progress.route() then return "info", { why = "no guide yet" } end
    local out, n = {}, 0
    for q, level in pairs(NS.char.postponed or {}) do
        n = n + 1
        out["q" .. tostring(q)] = level
    end
    out.n, out.level, out.guide = n, safe(UnitLevel, "player"), NS.Progress.route().id
    return "info", out
end })
