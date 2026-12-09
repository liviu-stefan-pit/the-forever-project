-- Performance core (plan §5.4, §9): loading, memory and update cost on the real client.

local _, T = ...
local safe, num, call = T.safe, T.num, T.call

local function horde()
    return safe(UnitFactionGroup, "player") ~= "Alliance"
end

-- The guide with a route on screen, or nil and why not yet.
local function playing()
    local NS = T.guide()
    if not NS or not NS.Progress then return nil, "ForeverGuide is not loaded." end
    if not NS.Progress.ready or not NS.Progress.route() then return nil, "Waiting for the guide. Give it a few seconds." end
    return NS
end

-- Which of the calls the fast paths use the client has. All missing ones have a slower way.
T.add({ id = "p4.api", phase = "4", title = "Calls of the fast paths", auto = true, measure = function()
    local out = {}
    for _, path in ipairs({ "C_QuestLog.GetQuestIDForLogIndex", "C_QuestLog.GetNumQuestLogEntries", "C_AddOns.LoadAddOn",
        "C_AddOns.EnableAddOn", "C_AddOns.GetAddOnInfo", "GetTime", "debugprofilestop" }) do
        out[path] = type(T.lookup(path))
    end
    local entries, quests = call("C_QuestLog.GetNumQuestLogEntries")
    local found = 0
    for i = 1, num(entries) and entries or 0 do
        local q = call("C_QuestLog.GetQuestIDForLogIndex", i)
        if num(q) and q > 0 then found = found + 1 end
    end
    out.entries, out.quests, out.found = entries, quests, found
    return out["C_QuestLog.GetQuestIDForLogIndex"] == "function" and out["C_AddOns.LoadAddOn"] == "function", out
end })

T.add({ id = "p4.memory.core", phase = "4", title = "Memory of the guide's addons", auto = true, measure = function()
    safe(collectgarbage, "collect")
    local total, each = T.memory()
    return "info", { kb = total, addons = each }
end })

-- Times every stage of the Loader from login on.
local stages = {}
do
    local NS = T.guide()
    local step = NS and NS.Loader and NS.Loader.step
    if type(step) == "function" and type(debugprofilestop) == "function" then
        local NAMES = { "module", "tables", "open", "update" }
        local function timed()
            local before, id = NS.Loader.stage(), NS.Loader.pending()
            local name = NAMES[before or 0] or "other"
            local start = debugprofilestop()
            step()
            local ms = debugprofilestop() - start
            if #stages < 40 and NS.Loader.stage() ~= before then -- a parked stage did nothing
                stages[#stages + 1] = { stage = name, guide = tostring(id), ms = ms, combat = T.inCombat() or nil }
            end
        end
        NS.Loader.step = timed
    end
end

local function stageData()
    local out, worst, total = {}, 0, 0
    for i, s in ipairs(stages) do
        out[i] = string.format("%s %s %.2f ms%s", s.guide, s.stage, s.ms, s.combat and " in combat" or "")
        worst, total = math.max(worst, s.ms), total + s.ms
    end
    return out, worst, total
end

T.add({
    id = "p4.load.login", phase = "4", title = "Loading the guide at login",
    text = "Nothing to do. Wait here, out of combat, for a few seconds.",
    fit = horde, who = "a Horde character",
    measure = function()
        local NS, why = playing()
        if not NS then return nil, nil, why end
        local list, worst, total = stageData()
        if #list == 0 then return "info", { why = "no stage was timed" } end
        return worst < 4 and total < 15, { stages = list, worst = worst, total = total }
    end,
})

T.add({
    id = "p4.memory", phase = "4", title = "Memory with a guide in use",
    text = "Nothing to do. The game may freeze for an instant while it counts.",
    fit = horde, who = "a Horde character", each = true,
    measure = function()
        local NS, why = playing()
        if not NS then return nil, nil, why end
        safe(collectgarbage, "collect")
        local total, each = T.memory()
        local built, ahead = NS.Loader.list()
        -- 2200: every guide still ahead waits in memory as its builder (tests/perf.lua: 1830 with the window at level 1).
        return total < 2200, { kb = total, addons = each, built = table.concat(built, " "), ahead = table.concat(ahead, " ") }
    end,
})

T.add({
    id = "p4.update", phase = "4", title = "Cost of an update when nothing changed",
    text = "Stand still and do nothing for a moment. Have at least three quests in your log if you can.",
    fit = horde, who = "a Horde character", each = true,
    here = function() return not T.inCombat() end, go = "Finish the fight first.",
    measure = function(env)
        local NS, why = playing()
        if not NS then return nil, nil, why end
        -- Two looks, so that the second finds nothing new.
        env.mem.n = (env.mem.n or 0) + 1
        if env.mem.n < 4 then
            NS.Progress.recompute()
            return nil, nil, "Measuring."
        end
        local count = NS.Progress.count
        local r = T.perf(NS.Progress.recompute, 200)
        if NS.Progress.count ~= count then
            env.mem.n = 0
            return nil, nil, "Something changed. Measuring again."
        end
        -- kb has what the client itself allocates; the garbage of our code is measured offline. Objectives
        -- are read once a second at most, so most of the 200 calls do without. The budget is for 20 quests; a
        -- fuller log has more to read.
        r.quests = select(2, call("C_QuestLog.GetNumQuestLogEntries"))
        r.limit = 0.02 * math.max(1, (num(r.quests) and r.quests or 0) / 20)
        return r.ms ~= nil and r.ms < r.limit, r
    end,
})

T.add({
    id = "p4.frame", phase = "4", title = "Worst frame while playing",
    text = "Play for a while: accept a quest, kill a monster or two, hand a quest in if you can. " ..
        "Leave this window open. It is done after ten updates of the guide, a fight among them.",
    ask = "Was the game smooth all the time, without a stutter?",
    fit = horde, who = "a Horde character",
    start = function(env)
        local NS = T.guide()
        if not NS or not NS.Loader then return end
        if not NS.Perf then return end
        env.mem.mine = not NS.Perf.on
        env.mem.ok = NS.Perf.start()
    end,
    stop = function(env)
        local NS = T.guide()
        if NS and NS.Perf and env.mem.mine then NS.Perf.stop() end
    end,
    measure = function(env)
        local NS = T.guide()
        if not NS or not env.mem.ok then return "info", { why = "no timer on this client" } end
        if T.inCombat() then env.mem.fought = true end
        local r = NS.Perf.report()
        local n = r.sections.update and r.sections.update.n or 0
        if n < 10 or not env.mem.fought then
            return nil, nil, n .. " of 10 updates" .. (env.mem.fought and "." or ", and no fight yet.")
        end
        local rows = {}
        for _, name in ipairs(r.order) do
            local s = r.sections[name]
            rows[name] = string.format("n %d avg %.3f max %.3f", s.n, s.avg, s.max)
        end
        return r.worst < 4, { worst = r.worst, worstIn = r.worstIn, sections = rows, kb = r.memory }
    end,
})

T.add({
    id = "p4.login.combat", phase = "4", title = "Reload during a fight",
    text = "Attack an easy monster. While you fight, type /reload and press Enter. Then finish the fight. " ..
        "The guide must load only after the fight.",
    ask = "Did everything work, without an error message?",
    fit = horde, who = "a Horde character",
    measure = function(env)
        if T.inCombat() then env.mem.combat = true end
        local early
        for _, s in ipairs(stages) do early = early or s.combat end
        if early then return false, { stages = (stageData()) } end
        if T.startedInCombat and not T.inCombat() then
            local NS, why = playing()
            if not NS then return nil, nil, why end
            return true, { stages = (stageData()) }
        end
        return nil, nil, "Waiting for a /reload in a fight."
    end,
})

-- Was this session started in a fight? Known before the window is there. After a /reload the client says so only with
-- PLAYER_REGEN_DISABLED, right after PLAYER_ENTERING_WORLD (or before it), so that is listened to for a moment.
do
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:RegisterEvent("PLAYER_REGEN_DISABLED")
    f:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_REGEN_DISABLED" or T.inCombat() then T.startedInCombat = true end
        if event == "PLAYER_ENTERING_WORLD" then
            self:UnregisterEvent(event)
            T.after(1, function()
                if T.inCombat() then T.startedInCombat = true end
                self:UnregisterAllEvents()
            end)
        end
    end)
end
