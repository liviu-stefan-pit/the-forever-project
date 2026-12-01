-- ForeverGuide suggestions, the part a decision in play does not need: the first login, positions, what the player
-- answers, and the commands. Kept as text like Suggest.lua (StartText.lua, generated from this file), under the same
-- rules, and reached through NS.Suggest as well.

local NS = ForeverGuideNS
if NS.startText and loadstring and not NS.compiling then return end

local State, P, Route = NS.State, NS.Progress, NS.Route
local T = Route.T
local S = NS.Suggest -- evidence, start, guide, check, ...
local M = NS.SuggestStart
local floor = math.floor

local STRANGE = 2   -- quests of another starting zone accepted in it
local RECHECK = { 3, 10, 30 } -- seconds after a login without any evidence: flags and log may be late

local function chains() return NS.data.chains end
local function pack(id) return NS.data.packs[id] end

-- The starting zone the player stands in (a cave or town in it counts), or nil.
local function standing()
    local maps = NS.data.maps
    if not maps or type(C_Map) ~= "table" then return nil end
    local map = State.read(C_Map.GetBestMapForUnit, "player")
    for _ = 1, 8 do
        if type(map) ~= "number" then return nil end
        for start, id in pairs(maps) do
            if id == map then return start end
        end
        local info = State.read(C_Map.GetMapInfo, map)
        map = type(info) == "table" and not NS.isSecret(info.parentMapID) and info.parentMapID or nil
    end
end

M.standing = standing

-- In chat, when the window is hidden.
function M.say(s)
    NS.msg(s.text)
    for _, line in ipairs(s.lines or {}) do NS.msg("  " .. line) end
    if s.act then NS.msg("/fg suggest yes or /fg suggest no." .. (s.choose and " /fg guide to choose another." or "")) end
end

-- Rule 1 to 4 of §7.0: the player's choice, quests, place (up to level 5), race. Returns the start and which rule.
function M.start(ev)
    local c, char = NS.char, Route.character()
    if c.start and chains()[c.start] then return c.start, "choice" end
    local best, most, tie = nil, 0, false
    for start in pairs(chains()) do
        local _, _, any = S.played(start, ev)
        if any > most then
            best, most, tie = start, any, false
        elseif any == most and any > 0 then
            tie = true
        end
    end
    if best and not tie then return best, "quests" end
    local home = char.race and NS.data.starts[char.race] or nil
    local level, zone = State.level() or 1, standing()
    if level <= 5 and zone and chains()[zone] and home and zone ~= home then return zone, "place" end
    return home, "race"
end

-- First cards ---------------------------------------------------------------------

-- The text of a first card, with the step once the guide is there.
function M.fill(s)
    if not s.who then return end
    local route, t = P.route(), P.current()
    local step
    if not s.act.guide and route and t then
        local head = route.steps[t[T.STEP]]
        step = head and Route.text(head.heading, Route.character()) or t[T.TEXT]
        step = step:match("^[^\n]*"):gsub(":$", "")
        s.task, s.guide = t, route.id
    end
    s.text = s.who .. " -> " .. S.label(s.guide) .. (step and ", " .. step or "") .. "."
end

-- Flight paths are only readable while the flight map is open: remember them. True when there were any.
function M.flights()
    if type(C_TaxiMap) ~= "table" then return false end
    local map = State.read(GetTaxiMapID)
    local nodes = map and State.read(C_TaxiMap.GetAllTaxiNodes, map)
    if type(nodes) ~= "table" then return false end
    local unreachable, any = Enum and Enum.FlightPathState and Enum.FlightPathState.Unreachable or 2, false
    for _, node in ipairs(nodes) do
        local name, st = node.name, node.state
        if not NS.isSecret(name) and not NS.isSecret(st) and type(name) == "string"
            and type(st) == "number" and st ~= unreachable then
            NS.char.flights[name], any = true, true
        end
    end
    return any
end

-- "Orc Warrior 14, 8 of 12 key Durotar quests done"
local function who(start, how, ev)
    local char, parts = Route.character(), {}
    parts[1] = (char.race or "?") .. " " .. (char.class or "?") .. " " .. (State.level() or "?")
    local done, total = S.played(start, ev)
    local zone = pack(start)[1]
    if how == "choice" then
        parts[2] = "your choice: " .. zone
    elseif how == "quests" then
        parts[2] = done > 0 and string.format("%d of %d key %s quests done", done, total, zone)
            or "quests of " .. zone .. " in your log"
    elseif how == "place" then
        parts[2] = "you are in " .. zone
    end
    return table.concat(parts, ", ")
end

-- What the player does about it ------------------------------------------------

-- Moves to a guide of a start. how, when: see Progress.place.
local function go(start, id, how, when, chosen)
    local c = NS.char
    if start ~= Route.start(Route.character()) then
        c[chosen and "start" or "detected"] = start
        if not chosen then c.start = nil end
    end
    if State.off then
        State.off = nil
        c.place = { id, how or "level", when }
        NS.beginRoute()
        return true
    end
    P.configure()
    State.guide, State.before = nil, nil
    return P.place(id, how, when)
end

-- True when there was something to say yes to.
function M.accept()
    local s = State.suggestion()
    if not s then return false end
    S.withdraw()
    local act = s.act
    if not act then return true end
    if act.dungeons then
        NS.char.dungeons = true
        P.configure()
        State.guide, State.before = nil, nil
        return P.recompute(true) or true
    end
    if act.guide then
        if s.kind == "zone" then NS.char.start = nil end
        if s.who then NS.char.sure = true end
        return go(s.start, act.guide, act.how)
    end
    return true
end

-- It stays away until its reason changes.
function M.decline()
    local s = State.suggestion()
    if not s then return false end
    NS.char.declined[s.key] = true
    if s.who then NS.char.sure = true end
    S.withdraw()
    State.look()
    return true
end

-- Every guide: { guide, start, title, levels, mine, current, best }, this character's line first.
function M.options()
    local out, seen = {}, {}
    local ev = S.evidence()
    local start = Route.start(Route.character()) or M.start(ev)
    local best = start and S.guide(start, State.level() or 1, ev)
    local route = P.route()
    local function add(from)
        for _, id in ipairs(chains()[from] or {}) do
            if not seen[id] then
                seen[id] = true
                local p = pack(id)
                out[#out + 1] = { guide = id, start = from, title = p[1], levels = { p[2], p[3] }, mine = from == start,
                    current = route ~= nil and route.id == id, best = id == best }
            end
        end
    end
    if start then add(start) end
    for _, id in ipairs(NS.data.order) do add(id) end
    return out
end

-- The player picks a guide; one of another start's own guides is a choice of that start too.
function M.choose(id)
    if State.off == "none" then return false end
    for _, o in ipairs(M.options()) do
        if o.guide == id then
            S.withdraw()
            return go(o.start, id, "level", "asked", not o.mine)
        end
    end
    return false
end

-- A quest of another starting zone was accepted, if the player stands in one. Counted until a decision.
function M.strange()
    local at = standing()
    if not at or at == Route.start(Route.character()) then return end
    State.others = State.others or {}
    State.others[at] = (State.others[at] or 0) + 1
    if State.others[at] >= STRANGE then State.look() end
end

-- Commands ------------------------------------------------------------------------
-- True when the current task should be shown after it.

local commands = {}

-- /fg suggest: what the guide would suggest now; yes / no answer it.
function commands.suggest(word)
    local now = State.suggestion()
    if word == "yes" or word == "no" then
        if not now then return NS.msg("there is no suggestion.") end
        if word == "yes" then M.accept() else M.decline() end
        return true
    end
    if not State.off then now = S.check(true) end
    if now then
        State.seen = true
        M.fill(now)
        return M.say(now)
    end
    NS.msg("nothing to suggest: you are where you should be.")
    return true
end

-- /fg guide <name or number>: names match anywhere; the list shows this character's line first.
function commands.guide(word)
    local all, found = M.options(), {}
    if all[tonumber(word)] then
        found[1] = all[tonumber(word)]
    elseif word ~= "" then
        for _, o in ipairs(all) do
            if o.title:lower():find(word, 1, true) or o.guide == word then found[#found + 1] = o end
        end
    end
    if #found == 1 then
        if M.choose(found[1].guide) then return true end
        return NS.msg("that guide cannot be followed by this character.")
    end
    if word ~= "" then NS.msg(#found == 0 and "no guide is called that." or "more than one guide is called that:") end
    for i, o in ipairs(all) do
        local hit = #found == 0
        for _, f in ipairs(found) do hit = hit or f == o end
        if hit then
            NS.msg(string.format("  %d. %s %d-%d%s%s", i, o.title, o.levels[1], o.levels[2], o.current and " (here)" or "",
                o.best and " (fits you)" or ""))
        end
    end
    NS.msg("/fg guide <name or number>")
end

function M.command(name, word) return commands[name](word) end

-- Positions ---------------------------------------------------------------------
-- Progress asks for these. "wait" / "reload" / "failed": the guide is not here (Loader.get).

local I = P.inner
local STEP, ACTIONS, SIM = T.STEP, T.ACTIONS, T.SIM
local need, activate, saveCursor, questOf, excluded, satisfied = I.need, I.activate, I.saveCursor, I.questOf, I.excluded, I.satisfied

-- Finished and open quest actions of a task (a stop with one missed quest is mostly done).
local function tally(t)
    local done, open = 0, 0
    for _, a in ipairs(t[ACTIONS]) do
        local k, q, n = questOf(a)
        if k and not excluded(q) then
            if satisfied(k, q, n) then done = done + 1 else open = open + 1 end
        end
    end
    return done, open
end

-- First position for a character that already played: the split of the route with
-- the fewest open quest actions before it and finished ones after it.
local function frontier(G)
    local after, before = 0, 0
    for _, t in ipairs(G.tasks) do after = after + tally(t) end
    local best, bestCost = 1, after
    for i, t in ipairs(G.tasks) do
        local done, open = tally(t)
        after, before = after - done, before + open
        if before + after < bestCost then best, bestCost = i + 1, before + after end
    end
    return best
end

-- First position on the chain. A guide whose levels are behind the character is not opened.
function M.position()
    local _, char, passedOver = I.at()
    local id = char.start
    while id do
        local nextId = Route.next(id)
        if not (nextId and (passedOver[id] or I.level() > NS.data.packs[id][3])) then
            local g, why = need(id, "need")
            if not g then return false, why, id end
            activate(g)
            local i = frontier(g)
            if not nextId or i <= #g.tasks then
                saveCursor(i)
                return true
            end
            passedOver[id] = true
        end
        id = nextId
    end
    return false
end

-- Where a suggestion or /fg guide goes in this guide: NS.char.place = { guide, how }. how "open": its first open
-- task. Else the frontier, but no earlier than the first task the route reaches at the player's level - 1; with
-- nothing of the guide done, its arrival step when that suits the level.
local function spot(how)
    local G = I.at()
    if how == "open" then
        local c, i = I.scan(1)
        return i or c
    end
    local lvl, fresh, low, first = I.level(), true, nil, G.tasks[1]
    for k = 1, #G.quests do
        if G.info[k] % 1048576 > 0 and I.isTaken(G.code[k]) then fresh = false end
    end
    for i, t in ipairs(G.tasks) do
        if t[SIM] and floor(t[SIM]) >= lvl - 1 then
            low = i
            break
        end
    end
    if fresh and first and Route.flag(G.route.steps[first[STEP]], "A") and (low == 1
        or lvl <= floor(NS.data.packs[G.id][8] or first[SIM] or 0) + 1) then return 1 end
    return math.max(frontier(G), low or 1)
end

local function seekPlace()
    local to = NS.char.place
    local id = type(to) == "table" and to[1]
    if not id or not NS.data.packs[id] then return false end
    local g, why = need(id, to[3] or "need")
    if not g then return false, why, id end
    if I.at() ~= g then activate(g) end
    saveCursor(spot(to[2]))
    return true
end

-- /fg level: the cursor goes to the first task the route reaches at this level. The index
-- knows the highest level in a guide, so guides below it stay closed.
function M.seek()
    if NS.char.place then return seekPlace() end
    local G, char = I.at()
    local wanted, id = NS.char.startLevel, char.start
    while id do
        local nextId, top = Route.next(id), NS.data.packs[id][7]
        if not nextId or not top or top >= wanted then
            local g, why = need(id, "asked")
            if not g then return false, why, id end
            local found = not nextId and #g.tasks + 1 or nil
            for i, t in ipairs(g.tasks) do
                if t[SIM] and t[SIM] >= wanted then
                    found = i
                    break
                end
            end
            if found then
                if G ~= g then activate(g) end
                saveCursor(found)
                return true
            end
        end
        id = nextId
    end
    return false
end

-- Login ---------------------------------------------------------------------------

-- The card of the first login. moves: accepting it goes to the guide; else the route is already there.
local function firstCard(start, how, id, ev, n, moves)
    local guess = (State.level() or 1) >= 20 and n == 0
    return { kind = guess and "guess" or "first", key = "first:" .. start .. ":" .. id, rank = 1, guide = id, start = start,
        choose = true, act = moves and { guide = id } or {}, who = who(start, how, ev), text = "",
        lines = guess and { "This is a guess from your level: none of your finished quests could be found." } or nil }
end

-- (The timer keeps only a number: the code itself may be gone by then.)
local function later(step)
    local ask = State.ask
    if RECHECK[step] then State.after(RECHECK[step], function() ask("recheck", step + 1) end) end
end

-- Evidence came in after all: what it says, when that is not where the player is. The position stays.
function M.recheck(step)
    local ev, n = S.evidence()
    local level = State.level()
    if n == 0 or not level then
        later(step)
        return
    end
    if NS.char.start then return end
    local start, how = M.start(ev)
    if how ~= "quests" then return end
    local route = P.route()
    local id = S.guide(start, level, ev)
    local now = State.suggestion()
    if now and now.kind == "guess" or now and now.kind == "first" then S.withdraw() end
    if id ~= NS.data.handoff and (start ~= Route.start(Route.character()) or (route and route.id ~= id)) then
        S.offer(firstCard(start, how, id, ev, n, true))
    else
        NS.char.sure = true
    end
end

-- Before the route starts (State.decide): no answer of false, and it does. A saved position is never moved here.
function M.login()
    local c, level = NS.char, State.level() or 1
    local placed = type(c.cursor) == "table" or c.place ~= nil or c.startLevel ~= nil
    if State.read(UnitFactionGroup, "player") == "Alliance" then
        State.off = "none"
        S.offer({ kind = "none", key = "none", rank = 0, text = "there is no route for the Alliance yet." })
        return false
    elseif level >= NS.data.top and not placed then
        State.off = "end"
        S.offer({ kind = "end", key = "end", rank = 0, url = P.handoffURL(),
            text = "you are level " .. NS.data.top .. ", the route ends here. The website: " .. P.handoffURL() })
        return false
    end
    local ev, n = S.evidence()
    local start, how = M.start(ev)
    if not start then return end
    local id, by = S.guide(start, level, ev)
    if how == "quests" or how == "choice" then c.sure = true end
    if n == 0 and level > 1 then later(1) end
    if placed then
        local cursor = type(c.cursor) == "table" and c.cursor.pack
        -- Only evidence says that a saved position is on the wrong line.
        if how == "quests" and start ~= Route.start(Route.character()) and id ~= NS.data.handoff
            and not (cursor and S.indexOf(chains()[start], cursor)) then
            c.sure = nil -- until the player answers
            S.offer(firstCard(start, how, id, ev, n, true))
        elseif how == "quests" and not c.start and (not cursor or S.indexOf(chains()[start], cursor)) then
            c.detected = start
        end
        return
    end
    if how ~= "choice" then c.detected = start end
    if level == 1 then return end -- a clear answer: it starts directly, on its zone's first step
    if id == NS.data.handoff or not pack(id) then return end
    if not pack(id)[8] then return end
    c.place = { id, "level", "need" }
    S.offer(firstCard(start, how, id, ev, n, false))
end
