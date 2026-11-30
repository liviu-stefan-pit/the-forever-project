-- ForeverGuide: the slash commands. Loaded by the first /fg of the session (Core.lua), so that
-- they take no memory before.

local NS = ForeverGuideNS
local P = NS.Progress
local T = NS.Route.T

local showWhenReady = false
local function showCurrent()
    local route, t = P.route(), P.current()
    local id, why = P.loading()
    if not P.ready then
        NS.msg("waiting for the quest log.")
    elseif id then
        showWhenReady = true
        NS.msg("loading " .. NS.data.packs[id][1] .. (why and " when the fight is over." or "."))
        return
    elseif P.isWaiting() then
        NS.msg(route.title .. " is finished, but the next guide is not loaded. Type /reload.")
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

P.onChange(function()
    if not showWhenReady or P.loading() then return end
    showWhenReady = false
    showCurrent()
end)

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
