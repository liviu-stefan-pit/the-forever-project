-- ForeverGuide rare code (plan §9): what runs when a guide is chosen, opened or left, or when the player asks for
-- something. The game runs it from ForeverGuide/ColdText.lua (generated from this file: npm run addon:data), which
-- NS.lazy compiles at the first use and lets go in the next frame. So nothing here may keep state, and nothing outside
-- may keep a function of it. On a client that cannot compile text this file runs itself, once.

local NS = ForeverGuideNS
if NS.coldText and loadstring and not NS.compiling then return end

local safe, State, Route, Loader, P = NS.safe, NS.State, NS.Route, NS.Loader, NS.Progress
local floor = math.floor
local T = Route.T

-- The task list (Model/Route.lua) -----------------------------------------------------

local R = {}
NS.Cold.Route = R

-- Client race token -> site race name, where they differ.
local RACES = { Scourge = "Undead" }

-- The starting zone: the player's choice, what the evidence says (ForeverGuide_Suggest), else the
-- race's own.
function R.start(char)
    local D = NS.data or {}
    for _, key in ipairs({ "start", "detected" }) do
        local id = NS.char and NS.char[key]
        if id and D.chains and D.chains[id] then return id end
    end
    return D.starts and char.race and D.starts[char.race] or nil
end

-- { race, class, start } as the site names them.
function R.character()
    local localRace, raceFile = safe(UnitRace, "player")
    local _, classFile = safe(UnitClass, "player")
    local starts = NS.data and NS.data.starts or {}
    local race = RACES[raceFile or ""] or raceFile
    if race and not starts[race] and localRace and starts[localRace] then race = localRace end
    local class = type(classFile) == "string" and (classFile:sub(1, 1):upper() .. classFile:sub(2):lower()) or nil
    local char = { race = race, class = class }
    char.start = R.start(char)
    return char
end

-- "r:Orc", "c:Druid", "s:durotar-1-12", several joined by "+" (all must hold), "!" negates.
-- An unknown start matches every start, as on the site.
local function termMatches(term, char)
    local negate = term:sub(1, 1) == "!"
    if negate then term = term:sub(2) end
    local ok = true
    for kind, value in term:gmatch("(%a):([^+]+)") do
        if kind == "r" then
            if char.race ~= value then ok = false end
        elseif kind == "c" then
            if char.class ~= value then ok = false end
        elseif char.start ~= nil and char.start ~= value then
            ok = false
        end
    end
    if negate then return not ok end
    return ok
end

-- OR of AND-groups, and the class whitelist.
function R.matches(filter, char)
    if not filter then return true end
    if filter.classes and char.class then
        local ok = false
        for _, c in ipairs(filter.classes) do
            if c == char.class then ok = true end
        end
        if not ok then return false end
    end
    if #filter == 0 or not (char.race or char.class or char.start) then return true end
    for _, group in ipairs(filter) do
        local all = true
        for _, term in ipairs(group) do
            if not termMatches(term, char) then all = false end
        end
        if all then return true end
    end
    return false
end
local matches = R.matches

local function headVisible(head, dungeons)
    local flags = head and head.flags
    if not flags then return true end
    if not dungeons and flags:find("D", 1, true) then return false end
    return not (dungeons and flags:find("[OB]"))
end

-- A text as this character reads it: plain, or a list of { line, filter, what the others read }.
function R.text(text, char)
    if type(text) ~= "table" then return text end
    local lines = {}
    for _, l in ipairs(text) do
        lines[#lines + 1] = matches(l[2], char) and l[1] or l[3]
    end
    return #lines > 0 and table.concat(lines, "\n") or nil
end

-- The task row for this character: the row itself when no action, text or goto has a
-- filter, else a copy without what the character does not see. nil = nothing left of it.
local function rowFor(t, char, dropped, before)
    local actions, filtered = t[T.ACTIONS], false
    for _, a in ipairs(actions) do
        if a.f and not matches(a.f, char) then filtered = true end
    end
    local placed = matches(t[T.GOTO_FILTER], char)
    if not filtered and placed and type(t[T.TEXT]) ~= "table" then return t end
    local row, kept = {}, {}
    for k, v in pairs(t) do row[k] = v end
    for _, a in ipairs(actions) do
        if matches(a.f, char) then
            kept[#kept + 1] = a
        else
            local list = dropped[t[T.STEP]]
            if not list then
                list = {}
                dropped[t[T.STEP]] = list
            end
            list[#list + 1] = a
        end
    end
    if #kept == 0 and (#actions > 0 or not placed) then return nil end
    if not placed then
        row[T.MAP], row[T.X], row[T.Y] = nil, nil, nil
        if before and before[T.STEP] == t[T.STEP] then
            row[T.MAP], row[T.X], row[T.Y] = before[T.MAP], before[T.X], before[T.Y]
        end
    end
    row[T.ACTIONS] = kept
    row[T.TEXT] = R.text(t[T.TEXT], char) or ""
    return row
end

-- A training task (L) as this character has it: the trainer of its class there, and its own words when it was split off
-- another stop. nil: the town has none of that class. Written into the row: what the other classes need is let go.
local function training(t, char)
    local a = t[T.ACTIONS][1]
    if not a or a[1] ~= "L" or not (a[2] or a[3]) then return t end
    local id, name, map, x, y
    if type(a[2]) == "string" and char.class then
        id, name, map, x, y = (";" .. a[2]):match(";" .. char.class .. ":(%d+):([^:]+):(%d+):([%d%.]+):([%d%.]+)")
        if not id and a[3] then return nil end
        t[T.ACTIONS] = { { "L", tonumber(id), a[3] } }
    end
    if id then
        t[T.MAP], t[T.X], t[T.Y] = tonumber(map), tonumber(x), tonumber(y)
    elseif a[3] and t[T.TEXT] == "" then
        t[T.MAP], t[T.X], t[T.Y] = nil, nil, nil
    end
    if a[3] and t[T.TEXT] == "" then
        t[T.TEXT] = (name and name .. " (" .. x .. ", " .. y .. ")" or "Your class trainer") .. ": train your abilities."
    end
    return t
end

-- What another race or class sees goes for good: a character has one of each. Not what depends on the start, which can be chosen.
local function slim(pack, char)
    if not (char.race and char.class) then return end
    local who, kept, never = { race = char.race, class = char.class }, {}, {}
    local function mine(f)
        if never[f] == nil then
            never[f] = false
            for _, group in ipairs(f) do
                for _, term in ipairs(group) do
                    if term:find("s:", 1, true) then return true end
                end
            end
            never[f] = not matches(f, who)
        end
        return not never[f]
    end
    for _, t in ipairs(pack.tasks) do
        if not t[T.FILTER] or mine(t[T.FILTER]) then kept[#kept + 1] = t end
    end
    local seen = {}
    for _, t in ipairs(kept) do seen[t[T.STEP]] = true end
    for id, head in pairs(pack.steps) do
        if not seen[id] and not head.merged then pack.steps[id] = nil end
    end
    -- The meta of quests that are only theirs.
    local used, M = {}, pack.quests or {}
    local function need(q)
        if q and M[q] and not used[q] then
            used[q] = M[q]
            for field = 4, 6 do
                for _, other in ipairs(M[q][field] or {}) do need(other) end
            end
            need(M[q][7])
        end
    end
    for _, t in ipairs(kept) do
        for _, a in ipairs(t[T.ACTIONS]) do need(a[1] == "I" and a[4] or a[1]:find("[ATC]") and a[2]) end
    end
    pack.tasks, pack.quests = kept, used
end

-- pack: the guide's tables (Loader), by default built here. Returns
-- { id, title, steps, quests, tasks = visible rows in order,
--   first = step id -> 256 * its first position in the whole pack + its number of tasks,
--   dropped = step id -> its actions this character does not see (a step's done-ness still
--   counts them) }
function R.build(packId, char, dungeons, pack)
    if not pack then
        local builder = NS.packs[packId]
        if not builder then return nil end
        pack = builder()
    end
    slim(pack, char)
    local route = {
        id = packId, title = pack.title, steps = pack.steps, quests = pack.quests or {}, npcs = pack.npcs, mobs = pack.mobs, areas = pack.areas,
        tasks = {}, first = {}, dropped = {},
    }
    local tasks, first = route.tasks, route.first
    local step, visible = nil, false
    for i, t in ipairs(pack.tasks) do
        local id = t[T.STEP]
        if id ~= step then
            step = id
            first[id] = i * 256
            visible = matches(t[T.FILTER], char) and headVisible(pack.steps[id], dungeons)
        end
        first[id] = first[id] - first[id] % 256 + t[T.IDX]
        local row = visible and rowFor(t, char, route.dropped, tasks[#tasks])
        row = row and training(row, char)
        if row then tasks[#tasks + 1] = row end
    end
    return route
end

-- The guides in memory (Loader.lua) ------------------------------------------------------

if not P then return end -- tests/conformance.lua: only the task list

local C = {}
NS.Cold.Loader = C
local W = Loader.inner -- nothing of it is kept here
local api, meta, built, used, failed = W.api, W.meta, W.built, W.used, W.failed
local ALL = "ForeverGuide_All"

-- Where the client says no, the copy of everything is switched on for the next session.
local function fallBack(id)
    if W.stash then
        for k, fn in pairs(W.stash.packs) do NS.packs[k] = fn end
        for k, fn in pairs(W.stash.notes) do NS.notes[k] = fn end
        W.stash = nil
        if NS.packs[id] then
            NS.db.loader = NS.addonVersion()
            return true
        end
    end
    failed[id] = true
    local enable = api("EnableAddOn")
    local _, title, _, _, reason = safe(api("GetAddOnInfo"), ALL)
    if enable and NS.db.loader ~= NS.addonVersion() and not (title == nil and reason == nil) and reason ~= "MISSING" then
        NS.db.loader = NS.addonVersion()
        safe(enable, ALL)
        Loader.reloadFor = id
        NS.msg("this game cannot load guides one by one. Type /reload once, then everything is loaded at login.")
    else
        NS.msg("the data of " .. (meta(id) and meta(id)[1] or id) .. " could not be loaded. Is ForeverGuide_"
            .. (meta(id) and meta(id)[6] or "?") .. " installed and switched on in the AddOns list?")
    end
    return false
end

-- Nothing shows tips, elites and professions yet: 10 to 20 KB a guide that nobody needs.
function C.untold()
    if not NS.wantNotes then NS.notes = {} end
end

function C.loadModule(id)
    local name = meta(id) and meta(id)[6]
    local load = api("LoadAddOn")
    if name and load then
        local addon = "ForeverGuide_" .. name
        local _, reason = safe(load, addon)
        if not NS.packs[id] and reason == "DISABLED" then
            safe(api("EnableAddOn"), addon)
            safe(load, addon)
        end
        if NS.packs[id] then
            Loader.loads[#Loader.loads + 1] = name
            W.stash = nil
            C.untold()
            return true
        end
    end
    return fallBack(id)
end

-- The copy of everything is switched on although loading on demand may work (a player who
-- ticks every addon): keep it aside until the first module has loaded.
function C.begin()
    if next(NS.packs) and api("LoadAddOn") and NS.db.loader ~= NS.addonVersion()
        and safe(api("IsAddOnLoaded"), ALL) then
        W.stash = { packs = NS.packs, notes = NS.notes }
        NS.packs, NS.notes = {}, {}
    end
    C.untold()
end

-- Only these guides stay built. Builders stay only for what is still ahead on the chain.
function C.settle(chain, at, keep)
    for id in pairs(built) do
        if not keep[id] and Loader.pending() ~= id then
            built[id] = nil
            NS.notes[id] = nil
        elseif keep[id] == "left" then
            NS.notes[id] = nil
        end
    end
    if not chain then return end
    local ahead, found = {}, false
    for _, id in ipairs(chain) do
        if found then ahead[id] = true end
        if id == at then found = true end
    end
    if not found then return end
    for id in pairs(NS.packs) do
        if not ahead[id] and not keep[id] then
            NS.packs[id] = nil
            used[id] = true
        end
    end
    for id in pairs(NS.notes) do
        if not ahead[id] and not keep[id] then NS.notes[id] = nil end
    end
end

-- What is in memory, for /fg perf and the tests.
function C.list()
    local inUse, waiting = {}, {}
    for id in pairs(built) do inUse[#inUse + 1] = id end
    for id in pairs(NS.packs) do waiting[#waiting + 1] = id end
    table.sort(inUse)
    table.sort(waiting)
    return inUse, waiting
end

-- Progress (Model/Progress.lua) ------------------------------------------------------------

local M = {}
NS.Cold.Progress = M
local I = P.inner
local STEP, ACTIONS = T.STEP, T.ACTIONS
local questOf, satisfied, metaOf, status, code = I.questOf, I.satisfied, I.meta, I.status, I.code
local isPassed, blockedBy = I.isPassed, I.blockedBy
local PRELOAD = 5   -- steps left in the guide when the next one starts to load
local LEFT_MAX = 40 -- open tasks of finished guides that are kept

-- The place of a quest in the guide's lists; a new one when it has none.
local function track(g, q)
    local k = g.slot[q]
    if not k then
        k = #g.quests + 1
        g.slot[q], g.quests[k], g.info[k] = k, q, 0
    end
    return k
end

local function link(g, q, i)
    local k = track(g, q)
    local x = g.info[k]
    local e = floor(x / 1048576)
    if e > 0 and g.link[e] % 1024 == i then return end
    local n = #g.link + 1
    g.link[n], g.info[k] = e * 1024 + i, n * 1048576 + x % 1048576
end

-- Filters the guide for this character and indexes it. Reads nothing from the client.
function M.open(id, pack, char, dungeons)
    local route = R.build(id, char, dungeons, pack)
    local tasks = route.tasks
    local g = {
        id = id, route = route, tasks = tasks,
        quests = {}, slot = {},       -- quest ids that decide something in this guide; id -> k, its place there
        code = {},                    -- k -> state number
        log = {}, logN = 0, at = {},  -- the k of those in the log; k -> position there
        seen = {}, read = {},         -- k of those in the log -> the update that saw it last; when its objectives were read
        -- k -> 1048576 * its first entry in link + 1024 * its first accept task + its first turn-in task
        info = {}, link = {},         -- the tasks a quest decides: entries of 1024 * the next entry + task
        -- task index -> false: it has a quest; else the last task of its step, negative when the step has quest
        -- actions, seen by this character or not
        last = {},
        train = {},                   -- index of a training task -> that of the next one (or a big number)
        st = {}, old = {},            -- task index -> status; NEVER / ALWAYS / LATER
        lastDone = 0,                 -- last quest task that is done
        stamp = 0, hidden = 0, pendingSum = 0, preloadAt = 1, hasXP = false,
    }
    local questStep = {}
    for stepId, actions in pairs(route.dropped) do
        for _, a in ipairs(actions) do
            local k, q = questOf(a)
            if k then
                questStep[stepId] = true
                track(g, q)
            end
        end
    end
    for i, t in ipairs(tasks) do
        local backed = false
        for _, a in ipairs(t[ACTIONS]) do
            local k, q = questOf(a)
            if k then
                backed = true
                questStep[t[STEP]] = true
                link(g, q, i)
                local s = g.slot[q]
                local x = g.info[s]
                if k == "A" and floor(x / 1024) % 1024 == 0 then g.info[s] = x + i * 1024 end
                if k == "T" and x % 1024 == 0 then g.info[s] = x + i end
                local m = route.quests[q]
                if m then
                    for field = 4, 6 do
                        if m[field] then
                            for _, other in ipairs(m[field]) do
                                track(g, other)
                                if field == 6 then link(g, other, i) end
                            end
                        end
                    end
                    if m[7] then link(g, m[7], i) end
                end
            elseif a[1] == "X" then
                g.hasXP = true
            end
        end
        g.last[i], g.st[i] = not backed, "open" -- (in order, so that Lua makes it a list)
    end
    local steps, last, train = 0, 0, 9999
    for i = #tasks, 1, -1 do
        local same = tasks[i + 1] and tasks[i + 1][STEP] == tasks[i][STEP]
        if not same then steps, last = steps + 1, i end
        if g.last[i] then g.last[i] = questStep[tasks[i][STEP]] and -last or last end
        local a = tasks[i][ACTIONS][1]
        if a and a[1] == "L" then g.train[i], train = train, i end
        if steps == PRELOAD + 1 then g.preloadAt = i end
    end
    return g
end

-- The open tasks of a guide that was finished stay, as whole rows (plan §5.4): its tables go. blocked: they need a
-- quest that was skipped, so they come after it.
function M.keepLeft(G, left)
    for i, t in ipairs(G.tasks) do
        if G.st[i] == "open" and not isPassed(i) then
            local metas = {}
            for _, a in ipairs(t[ACTIONS]) do
                local k, q = questOf(a)
                if k then metas[q] = metaOf(q) or {} end
            end
            left[#left + 1] = { pack = G.id, title = G.route.title, task = t, quests = metas, blocked = blockedBy(i) and true or nil,
                travel = I.isTravel(G, i) or nil }
            if #left > LEFT_MAX then table.remove(left, 1) end
        end
    end
end

-- Site step: done when all of its quest tasks are. Other tasks only count when the step has
-- no quest task, as in isStepDone, and then a passed one counts as done. Quest actions this
-- character does not see count too, as on the site.
function M.stepDone(stepId)
    local G = I.at()
    if not G then return false end
    I.readEnv()
    for _, a in ipairs(G.route.dropped[stepId] or {}) do
        local k, q, n = questOf(a)
        if k and not satisfied(k, q, n) then return false end
    end
    local quests, questsDone, others, othersDone = 0, 0, 0, 0
    for i, t in ipairs(G.tasks) do
        if t[STEP] == stepId then
            local s = status(t)
            if G.last[i] then
                others, othersDone = others + 1, othersDone + ((s == "done" or isPassed(i)) and 1 or 0)
            elseif s ~= "na" then
                quests, questsDone = quests + 1, questsDone + (s == "done" and 1 or 0)
            end
        end
    end
    if quests > 0 then return quests == questsDone end
    return others > 0 and others == othersDone
end

-- Open tasks behind the cursor (not the one shown), newest first: { task, abandoned = quest id or nil }.
function M.behind()
    local out = {}
    local G, _, _, shown = I.at()
    if not G then return out end
    I.readEnv()
    for i = math.min(I.cursorIndex() - 1, #G.tasks), 1, -1 do
        local t = G.tasks[i]
        if i ~= shown and status(t) == "open" and not isPassed(i) and not blockedBy(i) then
            local gone
            for _, a in ipairs(t[ACTIONS]) do
                if a[1] == "A" and NS.char.abandoned[a[2]] then gone = a[2] end
            end
            out[#out + 1] = { task = t, abandoned = gone }
        end
    end
    return out
end

-- Tasks left open in guides finished this session, newest first: { pack, title, task, quests =
-- quest id -> meta }. One whose quests are all done by now is gone from it.
function M.left()
    local out, left = {}, I.left
    for n = #left, 1, -1 do
        local quests, undone = 0, 0
        for q in pairs(left[n].quests) do
            quests = quests + 1
            if I.fresh(q) % 2 == 0 then undone = undone + 1 end
        end
        if quests > 0 and undone == 0 then
            table.remove(left, n)
        elseif not left[n].blocked then
            out[#out + 1] = left[n]
        end
    end
    return out
end

function M.abandon(q)
    local G = I.at()
    local m = metaOf(q)
    local wasCurrent = false
    local t = P.current()
    for _, a in ipairs(t and t[ACTIONS] or {}) do
        local k, id = questOf(a)
        if k and k ~= "A" and id == q then wasCurrent = true end
    end
    NS.char.abandoned[q] = true
    if wasCurrent and G.slot[q] and I.acceptAt(q) then NS.char.reaccept = q end
    NS.msg("abandoned " .. (m and m[3] or ("quest " .. q)) .. ", its step is open again.")
    P.recompute(true)
end

-- A quest's state as text, for saved ticks: "D" completed, "R" ready, "L" in the log, plus the
-- finished objectives.
local function codeText(q)
    local c = code(q)
    local s = q .. (c % 2 == 1 and "D" or "") .. (c % 8 >= 4 and "R" or (c % 4 >= 2 and "L" or ""))
    local bits = floor(c / 256)
    for _ = 1, floor(c / 8) % 32 do
        s = s .. (bits % 2 == 1 and "1" or "0")
        bits = floor(bits / 2)
    end
    return s
end

-- ... of all quests of a task.
function M.signature(t)
    local parts = {}
    for _, a in ipairs(t[ACTIONS]) do
        local k, q = questOf(a)
        if k then parts[#parts + 1] = codeText(q) end
        -- A training stop: until the next visit.
        if a[1] == "L" then parts[#parts + 1] = "L" .. I.visits() end
    end
    return table.concat(parts, ",")
end

function M.tellReload(id)
    Loader.reloadFor = id
    if P.told == id then return end
    P.told = id
    local m = NS.data.packs[id]
    NS.msg("type /reload to go to " .. (m and m[1] or id) .. ": it was dropped to save memory.")
end

-- Makes a guide the active one. False when none is here (yet).
function M.openCursor()
    local c = NS.char.cursor
    local _, CHAR = I.at()
    if type(c) == "table" and c.pack and NS.data.packs[c.pack] then
        local g, why = I.need(c.pack, "need")
        if not g then
            if why == "reload" then M.tellReload(c.pack) end
            return false
        end
        I.activate(g)
        if I.cursorIndex() then return true end
    end
    local ok, why, id = I.ask("position")
    if ok == nil and CHAR.start then -- no decision code: at least say why there is no guide either
        local g
        g, why = I.need(CHAR.start, "need")
        ok, id = g ~= nil, CHAR.start
        if g then
            I.activate(g)
            I.saveCursor(1)
        end
    end
    if ok then return true end
    if why == "reload" then M.tellReload(id) end
    return false
end

-- Cursor to the first task the route reaches at this level.
function M.start(wanted)
    if not P.ready or not select(2, I.at()).start then return false end
    NS.char.reaccept = nil
    NS.char.startLevel, NS.char.place = wanted, nil
    P.recompute(true)
    return true
end

-- Cursor into that guide. how: see spot(). when: "need" waits for the end of a fight, "asked" does not.
function M.place(id, how, when)
    if not P.ready then return false end
    NS.char.reaccept, NS.char.startLevel = nil, nil
    NS.char.place = { id, how or "level", when }
    P.recompute(true)
    return true
end
