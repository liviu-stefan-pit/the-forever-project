-- ForeverGuide suggestions (plan §7.0): who is playing, what should they play next, and why.
--
-- The game runs this from Text.lua (generated from this file: npm run addon:data), which State compiles when a
-- decision is due and lets go again. So nothing here may keep state, and nothing outside may keep a function of it:
-- what stays is data in NS.State and NS.char. On a client that cannot compile text this file runs itself, once.
--
-- For the UI: NS.State.listen(fn), NS.State.suggestion(), and here accept(), decline(), options(), choose(guide),
-- check(true). A suggestion is { kind, key, rank, text, lines, act = what Yes does or nil, choose = offer the list,
-- guide, start }.

local NS = ForeverGuideNS
if NS.suggestText and loadstring and not NS.compiling then return end

local State, P, Route = NS.State, NS.Progress, NS.Route
local T = Route.T
local M = NS.Suggest
local floor = math.floor

local FEW = 2       -- done markers of a later guide that say the player is already there
local LOST = 5      -- names listed
local STRANGE = 2   -- quests of another starting zone accepted in it
local RECHECK = { 3, 10, 30 } -- seconds after a login without any evidence: flags and log may be late

-- Reads --------------------------------------------------------------------------

-- The quest was done or is in the log: "done", "log" or nil.
local function quest(q)
    local Q = C_QuestLog
    if type(Q) ~= "table" then return nil end
    if State.read(Q.IsQuestFlaggedCompleted, q) == true then return "done" end
    local i = State.read(Q.GetLogIndexForQuestID, q)
    return type(i) == "number" and i > 0 and "log" or nil
end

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

M.standing = standing

-- On the table -------------------------------------------------------------------

local WAIT = { "GOSSIP_CLOSED", "QUEST_FINISHED", "MERCHANT_CLOSED", "TRAINER_CLOSED", "TAXIMAP_CLOSED",
    "PLAYER_ALIVE", "PLAYER_UNGHOST" }

-- Not in a fight, while dead or while talking to somebody.
local function busy()
    return State.combat() or State.read(UnitIsDeadOrGhost, "player") == true
        or State.read(UnitExists, "npc") == true or State.read(UnitExists, "questnpc") == true
end

-- The events that end such a moment are registered only while a suggestion waits (State.watching).
local function watch(on)
    if State.watching == on then return end
    State.watching = on
    for _, event in ipairs(WAIT) do (on and NS.on or NS.off)(event, State.look) end
end

-- In chat, until the card is there (phase 8).
function M.say(s)
    NS.msg(s.text)
    for _, line in ipairs(s.lines or {}) do NS.msg("  " .. line) end
    if s.act then NS.msg("/fg suggest yes or /fg suggest no." .. (s.choose and " /fg guide to choose another." or "")) end
end

local fill
local function present()
    local s, wait = State.pending, false
    if s and not State.seen then
        wait = busy()
        if wait and State.combat() then State.want = true end
        if not wait and not P.loading() then
            State.seen = true
            fill(s)
            if State.listener then NS.safe(State.listener, s) else M.say(s) end
        end
    end
    watch(wait)
end

local function withdraw()
    local seen = State.seen
    if not State.pending then return end
    State.pending, State.seen = nil, nil
    watch(false)
    if seen and State.listener then NS.safe(State.listener, nil) end
end

-- One the player declined stays away until its key changes; a more important one (lower rank) is not replaced.
local function offer(s)
    local now = State.pending
    if NS.char.declined[s.key] or (now and (now.rank < s.rank or now.key == s.key)) then return end
    withdraw()
    State.pending = s
    present()
end

-- Evidence ---------------------------------------------------------------------

local function chains() return NS.data.chains end
local function pack(id) return NS.data.packs[id] end
local function label(id) return string.format("%s %d-%d", pack(id)[1], pack(id)[2], pack(id)[3]) end

local function indexOf(chain, id)
    for i, x in ipairs(chain or {}) do
        if x == id then return i end
    end
end

-- Guide id -> { done, log, total } of its marker quests, and how many there are in all.
function M.evidence()
    local out, n = {}, 0
    for id in pairs(NS.data.packs) do
        local e = { done = 0, log = 0, total = 0 }
        for q in (NS.data.markers and NS.data.markers[id] or ""):gmatch("%d+") do
            local is = quest(tonumber(q))
            e.total = e.total + 1
            if is then e[is], n = e[is] + 1, n + 1 end
        end
        out[id] = e
    end
    return out, n
end

-- The guides only this start plays: its own, Silverpine included.
local function ownGuides(start)
    local out = {}
    for _, id in ipairs(chains()[start]) do
        local shared = false
        for other, chain in pairs(chains()) do
            if other ~= start and indexOf(chain, id) then shared = true end
        end
        if not shared then out[#out + 1] = id end
    end
    return out
end

local function played(start, ev)
    local done, total, any = 0, 0, 0
    for _, id in ipairs(ownGuides(start)) do
        done, total, any = done + ev[id].done, total + ev[id].total, any + ev[id].done + ev[id].log
    end
    return done, total, any
end

-- Rule 1 to 4 of §7.0: the player's choice, quests, place (up to level 5), race. Returns the start and which rule.
function M.start(ev)
    local c, char = NS.char, Route.character()
    if c.start and chains()[c.start] then return c.start, "choice" end
    local best, most, tie = nil, 0, false
    for start in pairs(chains()) do
        local _, _, any = played(start, ev)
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

-- Port of guideForLevel (web/src/lib/startHere.ts), checked by web/scripts/addon-conformance.test.ts. Above the
-- addon's levels: the first guide it does not have.
function M.guideForLevel(chain, level)
    if NS.data.top and level >= NS.data.top and NS.data.handoff then return NS.data.handoff end
    local whole = true
    for _, id in ipairs(chain) do
        if not pack(id)[8] then whole = false end
    end
    if not whole then
        for _, id in ipairs(chain) do
            if level < pack(id)[3] then return id end
        end
        return chain[#chain]
    end
    local pick = chain[1]
    for i, id in ipairs(chain) do
        if floor(pack(id)[8]) > level then break end
        -- Where starts join, the start level is the earliest one's: your own guide first.
        local joins, own = false, i > 1 and chain[i - 1] or nil
        for _, other in pairs(chains()) do
            local at = indexOf(other, id)
            if at and other[at - 1] ~= own then joins = true end
        end
        if not (joins and own and level < pack(own)[3]) then pick = id end
    end
    return pick
end

-- The guide for this level on the start's line, corrected by what was done: and which rule.
function M.guide(start, level, ev)
    local chain = chains()[start]
    local id = M.guideForLevel(chain, level)
    local at = indexOf(chain, id)
    if not at then return id, "level" end
    for i = #chain, at + 1, -1 do
        if ev[chain[i]].done >= FEW then return chain[i], "quests" end
    end
    local e, before = ev[id], chain[at - 1]
    if e.total > 0 and e.done == e.total and chain[at + 1] then return chain[at + 1], "quests" end
    local any = 0
    for _, x in ipairs(chain) do any = any + ev[x].done + ev[x].log end
    local b = before and ev[before]
    if b and any > 0 and e.done < FEW and b.done * 2 < b.total and level <= pack(before)[3] then
        return before, "open"
    end
    return id, "level"
end

-- "Orc Warrior 14, 8 of 12 key Durotar quests done"
local function who(start, how, ev)
    local char, parts = Route.character(), {}
    parts[1] = (char.race or "?") .. " " .. (char.class or "?") .. " " .. (State.level() or "?")
    local done, total = played(start, ev)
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
    withdraw()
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
    withdraw()
    State.look()
    return true
end

-- Every guide: { guide, start, title, levels, mine, current, best }, this character's line first.
function M.options()
    local out, seen = {}, {}
    local ev = M.evidence()
    local start = Route.start(Route.character()) or M.start(ev)
    local best = start and M.guide(start, State.level() or 1, ev)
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
            withdraw()
            return go(o.start, id, "level", "asked", not o.mine)
        end
    end
    return false
end

-- Rows of the change table ---------------------------------------------------------

local function names(list)
    local out = {}
    for i = 1, math.min(#list, LOST) do out[i] = list[i] end
    return table.concat(out, ", ") .. (#list > LOST and " and " .. #list - LOST .. " more" or "")
end

-- Vanilla's rule, where the client has no range to ask for.
local function greyAt(level)
    local range = State.read(UnitQuestTrivialLevelRange, "player")
    if type(range) == "number" then return level - range - 1 end
    if level <= 5 then return 0 end
    return level - 5 - floor(level / 10)
end

-- Quests left in this guide from the cursor on: their names, and how many are grey.
local function rest(route, level)
    local list, seen, grey, limit = {}, {}, 0, greyAt(level)
    local c = NS.char.cursor
    local from = c and not c.finished and Route.locate(route, c.step, c.idx) or #route.tasks + 1
    for i = from, #route.tasks do
        local t = route.tasks[i]
        for _, a in ipairs(t[T.ACTIONS]) do
            local q, meta = a[1] == "T" and a[2], a[1] == "T" and route.quests[a[2]]
            if q and not seen[q] and meta and P.status(t) == "open" and quest(q) ~= "done" then
                seen[q] = true
                list[#list + 1] = meta[3] or ("quest " .. q)
                if meta[1] and meta[1] <= limit then grey = grey + 1 end
            end
        end
    end
    return list, grey
end

local function ahead(route, level, start, ev)
    local list, grey = rest(route, level)
    local far = level >= pack(route.id)[3] + 2
    if not far and not (#list >= 3 and grey * 2 > #list) then return nil end
    local chain = chains()[start]
    local id = M.guideForLevel(chain, level)
    local lines = #list > 0 and { "You would leave behind: " .. names(list) .. "." } or nil
    local why = far and string.format("you are %d, %s ends at %d", level, route.title, pack(route.id)[3])
        or string.format("%d of the %d quests left in %s are grey", grey, #list, route.title)
    if id == NS.data.handoff then
        return { kind = "end", key = "end", rank = 0, url = P.handoffURL(), lines = lines,
            text = why .. ". From " .. NS.data.top .. " on the route is on the website: " .. P.handoffURL() }
    end
    local at, now = indexOf(chain, id), indexOf(chain, route.id)
    if not at or not now or at < now then return nil end
    if at == now then
        return { kind = "ahead", key = "ahead:" .. id .. ":" .. level, rank = 3, guide = id, start = start, lines = lines, choose = true,
            text = why .. ". Go on at the steps for level " .. level .. "?", act = { guide = id } }
    end
    return { kind = "ahead", key = "ahead:" .. route.id .. ">" .. id, rank = 3, guide = id, start = start, lines = lines, choose = true,
        text = why .. ". Move on to " .. label(id) .. "?", act = { guide = id } }
end

local function below(route, level, start)
    local need = pack(route.id)[2]
    local chain = chains()[start]
    local before = chain[(indexOf(chain, route.id) or 1) - 1]
    if level >= need or not before then return nil end
    local list, grind, seen = {}, nil, {}
    for _, l in ipairs(P.left()) do
        if l.pack == before then
            for q, m in pairs(l.quests) do
                if not seen[q] and quest(q) ~= "done" then
                    seen[q] = true
                    list[#list + 1] = m[3] or ("quest " .. q)
                end
            end
            for _, a in ipairs(l.task[T.ACTIONS]) do
                if a[1] == "X" then grind = grind or l.task[T.TEXT] end
            end
        end
    end
    table.sort(list)
    local lines = {}
    if #list > 0 then lines[1] = "Open in " .. pack(before)[1] .. ": " .. names(list) .. "." end
    lines[#lines + 1] = grind or ("Or grind to level " .. need .. " where you are.")
    return { kind = "below", key = "below:" .. route.id, rank = 3, guide = before, start = start, lines = lines, choose = true,
        text = string.format("%s is for level %d, you are %d. Finish %s first?", route.title, need, level, pack(before)[1]),
        act = { guide = before, how = "open" } }
end

-- Quests of another starting zone: accepted in it this session, or its markers in the log.
local function zone(route, level, start, ev)
    if #ownGuides(start) == 0 or pack(route.id)[2] >= 12 then return nil end
    if not indexOf(ownGuides(start), route.id) then return nil end
    for other in pairs(chains()) do
        if other ~= start and not NS.char.declined["zone:" .. other] then
            local logged = 0
            for _, id in ipairs(ownGuides(other)) do logged = logged + ev[id].log end
            local strange = State.others and State.others[other] or 0
            if strange >= STRANGE or logged >= STRANGE then
                local id = M.guide(other, level, ev)
                if id == NS.data.handoff then return nil end
                return { kind = "zone", key = "zone:" .. other, rank = 2, guide = id, start = other, choose = true,
                    text = string.format("you take quests in %s. Follow %s instead of %s?", pack(other)[1], label(id), route.title),
                    act = { guide = id } }
            end
        end
    end
end

-- A dungeon of this guide whose steps are off: one in level range, else any when the player has a party for it.
local function dungeonSteps(route, level)
    local id, fits
    if not NS.char.dungeons then
        for _, head in pairs(route.steps) do
            local x = head.dungeon
            local d = x and NS.data.dungeons[x]
            if d and d[2] and Route.flag(head, "D") then
                local here = level >= d[2] and level <= d[3]
                if not id or (here and not fits) or (here == fits and x < id) then id, fits = x, here end
            end
        end
    end
    -- Who joins matters only while there is something to offer.
    local want = id ~= nil
    if want ~= (State.roster == true) then
        State.roster = want;
        (want and NS.on or NS.off)("GROUP_ROSTER_UPDATE", State.group)
    end
    if not id then return nil end
    local n = State.read(GetNumGroupMembers)
    local party = type(n) == "number" and n >= 3
    if not party and not fits then return nil end
    local d = NS.data.dungeons[id]
    return { kind = "dungeon", key = (party and "party:" or "dungeon:") .. id, rank = 4, dungeon = id, act = { dungeons = true },
        text = (party and "you are in a party. " or "") .. string.format("%s (%d-%d) is in this guide. Show the dungeon steps?", d[1], d[2], d[3]) }
end

-- A guide was finished: what the arrival step says. The route is already there.
local function arrived(route)
    local t = P.current()
    if not State.before or Route.next(State.before) ~= route.id or not t or not Route.flag(route.steps[t[T.STEP]], "A") then return nil end
    return { kind = "next", key = "next:" .. route.id, rank = 5, guide = route.id, task = t,
        text = "next: " .. label(route.id) .. ".", lines = { t[T.TEXT] } }
end

local OWN = { zone = true, ahead = true, below = true, dungeon = true }

-- Looks whether something changed. asked: the player wants to know (declined suggestions count again).
function M.check(asked)
    if asked then NS.char.declined = {} end
    local route, level = P.route(), State.level()
    local now, seen = State.suggestion()
    if not route or not level or P.isWaiting() or P.loading() then return now end
    -- Nobody answered, and the player went on.
    if now and seen and (now.kind == "first" or now.kind == "guess") and now.guide ~= route.id and not now.act.guide then
        withdraw()
        now = nil
    end
    local start, ev = Route.start(Route.character()), (M.evidence())
    local found
    for _, row in ipairs({ zone, below, ahead, dungeonSteps, arrived }) do
        local s = start and row(route, level, start, ev)
        if s and not found and not NS.char.declined[s.key] then found = s end
    end
    State.before = nil
    if now and OWN[now.kind] and (not found or found.key ~= now.key) then withdraw() end
    if found then offer(found) end
    return (State.suggestion())
end

function M.look()
    M.check()
    present()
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
    if not State.off then now = M.check(true) end
    if now then
        State.seen = true
        fill(now)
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
        if (G.acceptAt[k] or G.turninAt[k]) and I.isTaken(G.code[k]) then fresh = false end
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

-- The text of a first card, with the step once the guide is there.
function fill(s)
    if not s.who then return end
    local route, t = P.route(), P.current()
    local step
    if not s.act.guide and route and t then
        local head = route.steps[t[T.STEP]]
        step = head and Route.text(head.heading, Route.character()) or t[T.TEXT]
        step = step:match("^[^\n]*"):gsub(":$", "")
        s.task, s.guide = t, route.id
    end
    s.text = s.who .. " -> " .. label(s.guide) .. (step and ", " .. step or "") .. "."
end
M.fill = fill

-- (The timer keeps only a number: the code itself may be gone by then.)
local function later(step)
    local ask = State.ask
    if RECHECK[step] then State.after(RECHECK[step], function() ask("recheck", step + 1) end) end
end

-- Evidence came in after all: what it says, when that is not where the player is. The position stays.
function M.recheck(step)
    local ev, n = M.evidence()
    local level = State.level()
    if n == 0 or not level then
        later(step)
        return
    end
    if NS.char.start then return end
    local start, how = M.start(ev)
    if how ~= "quests" then return end
    local route = P.route()
    local id = M.guide(start, level, ev)
    local now = State.suggestion()
    if now and now.kind == "guess" or now and now.kind == "first" then withdraw() end
    if id ~= NS.data.handoff and (start ~= Route.start(Route.character()) or (route and route.id ~= id)) then
        offer(firstCard(start, how, id, ev, n, true))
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
        offer({ kind = "none", key = "none", rank = 0, text = "there is no route for the Alliance yet." })
        return false
    elseif level >= NS.data.top and not placed then
        State.off = "end"
        offer({ kind = "end", key = "end", rank = 0, url = P.handoffURL(),
            text = "levels " .. NS.data.top .. " and up are on the website for now: " .. P.handoffURL() })
        return false
    end
    local ev, n = M.evidence()
    local start, how = M.start(ev)
    if not start then return end
    local id, by = M.guide(start, level, ev)
    if how == "quests" or how == "choice" then c.sure = true end
    if n == 0 and level > 1 then later(1) end
    if placed then
        local cursor = type(c.cursor) == "table" and c.cursor.pack
        -- Only evidence says that a saved position is on the wrong line.
        if how == "quests" and start ~= Route.start(Route.character()) and id ~= NS.data.handoff
            and not (cursor and indexOf(chains()[start], cursor)) then
            c.sure = nil -- until the player answers
            offer(firstCard(start, how, id, ev, n, true))
        elseif how == "quests" and not c.start and (not cursor or indexOf(chains()[start], cursor)) then
            c.detected = start
        end
        return
    end
    if how ~= "choice" then c.detected = start end
    if level == 1 then return end -- a clear answer: it starts directly, on its zone's first step
    if id == NS.data.handoff or not pack(id) then return end
    if not pack(id)[8] then return end
    c.place = { id, "level", "need" }
    offer(firstCard(start, how, id, ev, n, false))
end
