-- Detection and suggestion (plan §7.0, §7.6): does the guide know who is playing. Nothing here moves the route.

local _, T = ...
local safe, call = T.safe, T.call

local function horde()
    return safe(UnitFactionGroup, "player") ~= "Alliance"
end

local function suggest()
    local NS = T.guide()
    if not NS or not NS.State or not NS.Suggest then return nil end
    return NS, NS.Suggest
end

T.add({ id = "p5.api", phase = "5", title = "Calls of the detection", auto = true, measure = function()
    local out, missing = {}, {}
    for _, path in ipairs({ "loadstring", "UnitFactionGroup", "UnitExists", "UnitIsDeadOrGhost", "GetNumGroupMembers",
        "UnitQuestTrivialLevelRange", "C_Map.GetBestMapForUnit", "C_Map.GetMapInfo", "C_QuestLog.IsQuestFlaggedCompleted" }) do
        out[path] = type(T.lookup(path))
    end
    for _, e in ipairs({ "GOSSIP_CLOSED", "QUEST_FINISHED", "MERCHANT_CLOSED", "TRAINER_CLOSED", "TAXIMAP_CLOSED", "PLAYER_ALIVE",
        "PLAYER_UNGHOST", "GROUP_ROSTER_UPDATE" }) do
        if not T.eventValid(e) then missing[#missing + 1] = e end
    end
    local chunk = safe(loadstring, "return 7")
    out.compiles = chunk ~= nil and safe(chunk) == 7
    out.faction, out.race = safe(UnitFactionGroup, "player"), select(2, UnitRace("player"))
    out.missingEvents = table.concat(missing, " ")
    return out.compiles and #missing == 0 and out["C_QuestLog.IsQuestFlaggedCompleted"] == "function", out
end })

T.add({
    id = "p5.detect", phase = "5", title = "Which guide fits this character",
    text = "Read the newest chat line of this test: it names the starting zone you played (for a new character: the one " ..
        "you should play) and the guide that fits you. Compare it with what you really did.",
    ask = "Is it right?",
    fit = horde, who = "a Horde character, best one that has done quests", each = true,
    measure = function(env)
        local NS, S = suggest()
        if not NS then return nil, nil, "ForeverGuide is not loaded." end
        if not NS.Progress.ready and not NS.State.off then return nil, nil, "Waiting for the guide." end
        if not S.evidence then return "info", { why = "ForeverGuide_Suggest is not installed" } end
        local ev, n = S.evidence()
        local start, how = S.start(ev)
        local level = NS.State.level()
        local guide, by
        if start and level then guide, by = S.guide(start, level, ev) end
        local data = { start = start, how = how, guide = guide, by = by, level = level, found = n }
        for id, e in pairs(ev) do
            if e.done + e.log > 0 then data[id] = e.done .. " done " .. e.log .. " in log of " .. e.total end
        end
        local route = NS.Progress.route()
        data.playing = route and route.id or tostring(NS.State.off)
        if not env.mem.told then
            env.mem.told = true
            local p = guide and NS.data.packs[guide]
            T.msg(string.format("starting zone: %s (%s). Guide: %s.", start and NS.data.packs[start][1] or "none", tostring(how),
                p and (p[1] .. " " .. p[2] .. "-" .. p[3]) or "on the website, from level " .. tostring(NS.data.top) .. " on"))
        end
        return start ~= nil, data
    end,
})

T.add({
    id = "p5.cost", phase = "5", title = "Cost of a decision",
    text = "Nothing to do. Stand still for about five seconds.",
    fit = horde, who = "a Horde character",
    here = function() return not T.inCombat() end, go = "Finish the fight first.",
    measure = function(env)
        local NS, S = suggest()
        if not NS then return nil, nil, "ForeverGuide is not loaded." end
        if not env.mem.waited then
            -- The code of an earlier decision has to be gone first.
            if rawget(S, "check") and NS.suggestText and loadstring and (env.mem.n or 0) < 12 then
                env.mem.n = (env.mem.n or 0) + 1
                return nil, nil, "Waiting."
            end
            env.mem.waited = true
            safe(collectgarbage, "collect")
            local before = safe(collectgarbage, "count")
            local start = safe(debugprofilestop)
            local there = S.check ~= nil
            local mid = safe(debugprofilestop)
            if there then S.evidence() end
            local stop = safe(debugprofilestop)
            safe(collectgarbage, "collect")
            local now = safe(collectgarbage, "count")
            local out = { there = there, kb = now and before and now - before }
            if T.num(start) and T.num(mid) and T.num(stop) then out.compileMs, out.evidenceMs = mid - start, stop - mid end
            env.mem.out, env.mem.left = out, 0
        end
        env.mem.left = env.mem.left + 1
        if env.mem.left < 8 then return nil, nil, "Measuring." end
        local out = env.mem.out
        out.gone = rawget(S, "check") == nil
        return out.there and (out.compileMs or 0) < 4 and (out.evidenceMs or 0) < 4 and out.gone, out
    end,
})

T.add({
    id = "p5.place", phase = "5", title = "Standing in a starting zone",
    text = "Stand anywhere in Durotar, Mulgore, Tirisfal Glades or on Zephras Isle, also in a cave.",
    here = function()
        local NS = T.guide()
        for _, id in pairs(NS and NS.data and NS.data.maps or {}) do
            if T.onMap(id) then return true end
        end
        return false
    end,
    go = "Go to Durotar, Mulgore, Tirisfal Glades or Zephras Isle, if one is near.",
    measure = function()
        local NS, S = suggest()
        if not NS or not S.standing then return "info", { why = "not installed" } end
        local zone = S.standing()
        return zone ~= nil and T.onMap(NS.data.maps[zone]), { zone = zone, map = (call("C_Map.GetBestMapForUnit", "player")) }
    end,
})

-- A suggestion must wait while the player talks to somebody. A made-up one is used and taken away again.
T.add({
    id = "p5.wait", phase = "5", title = "Suggestions wait while you talk",
    text = "Talk to any innkeeper, vendor or quest giver and keep the window open for about three seconds. " ..
        "Then close it. The guide must not say anything in between.",
    fit = horde, who = "a Horde character",
    here = function() return not T.inCombat() end, go = "Finish the fight first.",
    start = function(env)
        local NS = suggest()
        if not NS then return end
        env.mem.listener = NS.State.listener
        NS.State.listen(function() env.mem.shown = true end)
    end,
    stop = function(env)
        local NS = suggest()
        if not NS then return end
        if env.mem.card and NS.State.pending == env.mem.card then
            NS.State.pending, NS.State.seen = nil, nil
            NS.State.look() -- lets go of the events it waited with
        end
        NS.State.listen(env.mem.listener)
    end,
    measure = function(env)
        local NS, S = suggest()
        if not NS then return nil, nil, "ForeverGuide is not loaded." end
        local State, m = NS.State, env.mem
        local talking = safe(UnitExists, "npc") == true or safe(UnitExists, "questnpc") == true
        if not m.card then
            if State.pending and not State.seen then return nil, nil, "Waiting for the guide." end
            if not talking then return nil, nil, "Waiting for you to talk to somebody." end
            if State.pending then
                return nil, nil, "Answer the red card in the guide's window first, then talk again."
            end
            if not S.check then return "info", { why = "not installed" } end
            m.card, m.shown = { kind = "test", key = "test", rank = 0, text = "a test of the recorder." }, nil
            State.pending, State.seen = m.card, nil
            State.look()
            m.n = 0
            return nil, nil, "Keep the window open."
        end
        m.n = m.n + 1
        if talking then
            if m.shown then return false, { early = true, after = m.n / 2 } end
            m.held = m.n
            return nil, nil, m.n < 6 and "Keep the window open." or "Now close it."
        end
        if m.shown then return m.held ~= nil, { held = (m.held or 0) / 2 } end
        m.closed = (m.closed or 0) + 1
        if m.closed > 10 then return false, { never = true } end
        return nil, nil, "Waiting for the guide to notice."
    end,
})
