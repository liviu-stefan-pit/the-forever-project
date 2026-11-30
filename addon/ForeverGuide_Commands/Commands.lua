-- ForeverGuide: the slash commands. Loaded by the first /fg of the session (Core.lua), so that
-- they take no memory before.

local NS = ForeverGuideNS
local P = NS.Progress
local T = NS.Route.T

local commands, order = {}, {}
-- name: first word after /fg; fn(rest); help: one line for /fg help.
function NS.addCommand(name, fn, help)
    if not commands[name] then order[#order + 1] = name end
    commands[name] = { fn = fn, help = help }
end

local function showHelp()
    NS.msg("version " .. NS.addonVersion() .. ". Commands:")
    for _, name in ipairs(order) do
        local c = commands[name]
        if c.help then NS.msg("  /fg " .. name .. " - " .. c.help) end
    end
end
NS.addCommand("help", showHelp, "this list")

function NS.runCommand(input)
    local text = type(input) == "string" and input or ""
    local name, rest = text:match("^%s*(%S*)%s*(.-)%s*$")
    name = (name or ""):lower()
    local c = commands[name]
    if name == "" or not c then
        if name ~= "" then NS.msg("unknown command '" .. name .. "'.") end
        showHelp()
        return
    end
    c.fn(rest or "")
end

local showWhenReady = false
local function showCurrent()
    local route, t = P.route(), P.current()
    local id, why = P.loading()
    local s = NS.State.suggestion()
    if NS.State.off and s then
        NS.msg(s.text)
        return
    elseif NS.State.off then
        NS.msg(NS.State.off == "none" and "there is no route for the Alliance yet."
            or "the route goes on at " .. P.handoffURL() .. ". /fg guide to choose one of the guides here.")
        return
    elseif not P.ready then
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
    if s then NS.msg("there is a suggestion: /fg suggest.") end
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
        NS.State.guide, NS.State.before, NS.State.others = nil, nil, nil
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
        NS.char.start, NS.char.detected, NS.char.sure = nil, nil, nil
        local S = NS.Suggest
        if P.ready and NS.data.markers and S.start then NS.char.detected = (S.start((S.evidence()))) end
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

-- What these do is decision code: ForeverGuide_Suggest.
for name, help in pairs({ suggest = "what to play next; yes or no answers", guide = "choose a guide by name or number" }) do
    NS.addCommand(name, function(rest)
        if not NS.Suggest.command then return NS.msg("ForeverGuide_Suggest is not installed or switched off in the AddOns list.") end
        if NS.State.ask("command", name, rest:lower()) then showCurrent() end
    end, help)
end
NS.addCommand("perf", function(rest)
    if not NS.Perf then NS.Loader.part("Perf") end
    if NS.Perf then NS.Perf.command(rest:lower()) end
end, "memory and loaded guides; on or off: also times")
