-- Test only, never shipped: the phase 3 version of this file, frozen. tests/compare.lua plays
-- the addon against it. Do not edit.

-- ForeverGuide events: game changes -> one recompute after the burst settles
-- (plan §7.5, §9), and the progress slash commands.

local _, NS = ...
local P = NS.Progress
local T = NS.Route.T

local SETTLE = 0.2 -- seconds; several changes in a row are one update
local LOG_WAIT = 5 -- start anyway when the client never reports its quest log

local function after(seconds, fn)
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(seconds, fn)
    else
        fn()
    end
end

local dirty = false
local function schedule()
    if dirty then return end
    dirty = true
    after(SETTLE, function()
        dirty = false
        P.recompute()
    end)
end

-- Progress starts once the quest log is loaded: before that every quest looks untaken.
local inWorld = false
local function begin()
    if P.ready or not inWorld or not NS.char then return end
    P.configure()
    P.ready = true
    schedule()
end

NS.on("PLAYER_ENTERING_WORLD", function()
    if not inWorld then
        inWorld = true
        after(LOG_WAIT, begin)
    end
    schedule()
end)
NS.on("QUEST_LOG_UPDATE", function()
    begin()
    schedule()
end)
NS.on("QUEST_ACCEPTED", function(q)
    P.questAccepted(q)
    schedule()
end)
NS.on("QUEST_REMOVED", function(q)
    P.questRemoved(q)
    schedule()
end)
NS.on("QUEST_TURNED_IN", function(q)
    P.questTurnedIn(q)
    schedule()
end)
for _, event in ipairs({ "UNIT_QUEST_LOG_CHANGED", "PLAYER_LEVEL_UP", "PLAYER_XP_UPDATE", "HEARTHSTONE_BOUND" }) do
    NS.on(event, schedule)
end
for _, event in ipairs({ "TAXIMAP_OPENED", "TAXIMAP_CLOSED" }) do
    NS.on(event, function()
        P.readFlights()
        schedule()
    end)
end
-- Not registered on purpose: GOSSIP_SHOW, QUEST_DETAIL, QUEST_PROGRESS, QUEST_COMPLETE.
-- Opening or closing a window proves nothing.

-- Commands -------------------------------------------------------------------

local function showCurrent()
    local route, t = P.route(), P.current()
    if not P.ready then
        NS.msg("waiting for the quest log.")
    elseif not route then
        NS.msg("no route for this character (Horde only). Choose a starting zone with /fg start <zone>.")
    elseif t then
        NS.msg(route.title .. ", " .. t[T.STEP] .. ": " .. t[T.TEXT])
    elseif P.finished() then
        local last = NS.data.packs[route.id]
        NS.msg("the route to level " .. (last and last[3] or "?") .. " is finished. It goes on at " .. P.handoffURL())
    else
        NS.msg("everything left in " .. route.title .. " needs a quest you skipped.")
    end
    local n = route and #P.behind() or 0
    if n > 0 then NS.msg(n .. " skipped behind you.") end
end

local last -- { task, cursor } of the last /fg done

NS.addCommand("status", showCurrent, "the current task")
NS.addCommand("done", function()
    local t = P.current()
    if t then
        last = { task = t, cursor = NS.char.cursor }
        P.tick(t, true)
    end
    showCurrent()
end, "tick the current task by hand")
NS.addCommand("undo", function()
    if not last then return NS.msg("nothing to undo.") end
    P.undo(last.task, last.cursor)
    last = nil
    showCurrent()
end, "take back the last /fg done")
NS.addCommand("skip", function()
    P.skip()
    showCurrent()
end, "leave the current task behind")

local function reconfigure()
    if P.ready then
        P.configure()
        P.recompute(true)
    end
end

-- "durotar" -> "durotar-1-12"; nil when no starting zone begins with it.
local function startNamed(word)
    for id in pairs(NS.data and NS.data.chains or {}) do
        if word ~= "" and id:sub(1, #word) == word then return id end
    end
    return nil
end

NS.addCommand("start", function(rest)
    local word = rest:lower()
    local id = startNamed(word)
    if word == "auto" then
        NS.char.start = nil
    elseif id then
        NS.char.start = id
    else
        local names = {}
        for start in pairs(NS.data and NS.data.chains or {}) do names[#names + 1] = start:match("^%a+") end
        table.sort(names)
        return NS.msg("/fg start " .. table.concat(names, "|") .. "|auto. To start at a level: /fg level 8.")
    end
    reconfigure()
    showCurrent()
end, "your starting zone: durotar, mulgore, tirisfal, zephras or auto")
NS.addCommand("level", function(rest)
    local wanted = tonumber(rest)
    if not wanted then return NS.msg("/fg level <level>, for example /fg level 8.") end
    P.start(wanted)
    showCurrent()
end, "start at a level")
NS.addCommand("dungeons", function(rest)
    local word = rest:lower()
    if word ~= "on" and word ~= "off" then
        return NS.msg("dungeon steps are " .. (NS.char.dungeons and "on" or "off") .. ". /fg dungeons on|off.")
    end
    NS.char.dungeons = word == "on"
    reconfigure()
    showCurrent()
end, "on or off: dungeon quests in the route")
