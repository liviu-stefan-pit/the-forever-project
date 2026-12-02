-- ForeverGuide: the slash commands. The game runs this from Text.lua (generated from this file: npm run addon:data),
-- compiled by the first /fg (Core.lua) and let go two seconds later. So nothing here may keep state: what must live
-- longer is NS.State.lastDone and NS.State.showTask (Keep.lua).

local NS = ForeverGuideNS
if NS.commandsText and loadstring and not NS.compiling then return end

local P, State = NS.Progress, NS.State
local T = NS.Route.T

local commands, order = {}, {}
-- name: first word after /fg; fn(rest); help: one line for /fg help.
local function add(name, fn, help)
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
add("help", showHelp, "this list")

-- { what to type, what it does }, for the window.
function NS.Commands.list()
    local out = { { "/fg", "shows and hides the window" } }
    for _, name in ipairs(order) do
        local c = commands[name]
        if c.help then out[#out + 1] = { "/fg " .. name, c.help } end
    end
    return out
end

-- A word of the window (Panel.lua); says so when it is not installed.
local function window(word)
    local there = NS.UI and NS.UI.began
    NS.openUI(true)
    if not NS.UI then return NS.msg("the window is missing: install ForeverGuide again, or tick ForeverGuide window in the AddOns list.") end
    -- The first /fg of a hidden window has already opened it, when it was not hidden before.
    if there or not NS.UI.shown or word ~= "toggle" then NS.UI.act(word) end
end

function NS.Commands.run(input)
    local text = type(input) == "string" and input or ""
    local name, rest = text:match("^%s*(%S*)%s*(.-)%s*$")
    name = (name or ""):lower()
    local c = commands[name]
    if name == "" then return window("toggle") end
    if not c then
        NS.msg("unknown command '" .. name .. "'.")
        return showHelp()
    end
    c.fn(rest or "")
end

-- always: also when the window shows it.
local function showCurrent(always)
    if NS.UI and NS.UI.shown and always ~= true then return end
    local route, t = P.route(), P.current()
    local id, why = P.loading()
    local s = NS.State.suggestion()
    if NS.State.off and s then
        NS.msg(s.text)
        return
    elseif NS.State.off then
        NS.msg(NS.State.off == "none" and "there is no route for the Alliance yet."
            or "the route ends at level " .. NS.data.top .. ". The website: " .. P.handoffURL() .. ". /fg guide to choose one of the guides here.")
        return
    elseif not P.ready then
        NS.msg("waiting for the quest log.")
    elseif id then
        State.showTask = true
        NS.msg("loading " .. NS.data.packs[id][1] .. (why and " when the fight is over." or "."))
        return
    elseif P.isWaiting() then
        NS.msg(route.title .. " is finished, but the next guide is not loaded. Type /reload.")
    elseif not route then
        NS.msg("no route for this character (Horde only). Choose a starting zone with /fg start <zone>.")
    elseif t then
        NS.msg(route.title .. ": " .. t[T.TEXT])
    elseif P.finished() then
        local last = NS.data.packs[route.id]
        NS.msg("the route to level " .. (last and last[3] or "?") .. " is finished. The website: " .. P.handoffURL())
    else
        NS.msg("everything left in " .. route.title .. " needs a quest you skipped.")
    end
    local n = route and #P.behind() or 0
    if n > 0 then NS.msg(n .. " skipped behind you.") end
    if s then NS.msg("there is a suggestion: /fg suggest.") end
end

NS.Commands.status = showCurrent

-- The planner answers these, once something has loaded it (the tracker, or one of the commands below).
local function planned(name, rest)
    local L = NS.Planner
    if not L or not L.started or not P.ready or (name == "undo" and not L.change) then return false end
    L.command(name, rest)
    return true
end

add("menu", function() window("menu") end, "guides and options")
add("reset", function() window("reset") end, "window, arrow and minimap button back in their places")
add("status", function() showCurrent(true) end, "the current task")
add("done", function()
    if planned("done") then return end
    local t = P.current()
    if t then
        State.lastDone = { task = t, cursor = NS.char.cursor }
        P.tick(t, true)
    end
    showCurrent()
end, "tick the current task by hand")
add("undo", function()
    if planned("undo") then return end
    local last = State.lastDone
    if not last then return NS.msg("nothing to undo.") end
    P.undo(last.task, last.cursor)
    State.lastDone = nil
    showCurrent()
end, "take back the last /fg done")
add("skip", function()
    if planned("skip") then return end
    P.skip()
    showCurrent()
end, "leave the current task behind")

for _, c in ipairs({ { "next", "the nearest task that can be done now, and the arrow to it" }, { "list", "the stops of this step" }, { "why", "why the guide shows this task: every task of the step, its order and distance" },
    { "behind", "what you skipped or put off" }, { "go", "<number of /fg behind>: catch up, starting there" },
    { "stop", "end the catch-up" }, { "here", "what to do at whoever you talk to" } }) do
    add(c[1], function(rest)
        if not P.ready then return showCurrent() end
        if not NS.Planner then NS.Loader.part("Planner") end
        if NS.Planner then NS.Planner.start() end
        if not planned(c[1], rest) then NS.msg("a part is missing (ForeverGuide planner): install ForeverGuide again, or tick it in the AddOns list.") end
    end, c[2])
end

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

add("start", function(rest)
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
add("level", function(rest)
    local wanted = tonumber(rest)
    if not wanted then return NS.msg("/fg level <level>, for example /fg level 8.") end
    P.start(wanted)
    showCurrent()
end, "start at a level")
add("dungeons", function(rest)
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
    add(name, function(rest)
        if not NS.Suggest.command then return NS.msg("a part is missing (ForeverGuide suggestions): install ForeverGuide again, or tick it in the AddOns list.") end
        if NS.State.ask("command", name, rest:lower()) then showCurrent() end
    end, help)
end
add("perf", function(rest)
    if not NS.Perf then NS.Loader.part("Perf") end
    if NS.Perf then NS.Perf.command(rest:lower()) end
end, "memory and loaded guides; on or off: also times")
