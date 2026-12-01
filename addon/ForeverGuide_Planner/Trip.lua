-- ForeverGuide planner, what is done in one go (plan §7.2): the field tasks of the step that lie together. Kept as text
-- (TripText.lua, generated from this file: npm run addon:data), compiled when the window looks or a button is pressed and
-- let go in the next frame. So nothing here may keep state. It only reads: what is next stays the planner's business.

local NS = ForeverGuideNS
if NS.tripText and loadstring and not NS.compiling then return end

local L, P, Geo, T = NS.Planner, NS.Progress, NS.Geo, NS.Route.T
local I = P.inner
local STEP, IDX, ACTIONS = T.STEP, T.IDX, T.ACTIONS
local questOf, code = I.questOf, I.code

local M = {}
NS.PlannerTrip.Planner = M

local NEAR, WIDE, MOST = 200, 350, 5 -- yards to the next one, yards across, tasks on a card
local ALSO, ROWS = 250, 40           -- yards to what a later step wants here, and how many tasks ahead it may be

local function flagged(G, t, letters)
    local head = G.route.steps[t[STEP]]
    return head and head.flags and head.flags:find(letters)
end

local function nameOf(t) return t[STEP] .. "#" .. t[IDX] end

-- "free"; "tail": wants experience too, so it is the last one; nil: it stands alone. Only what does not change while
-- the player walks and kills.
local function kind(G, t, how)
    local actions, what = t[ACTIONS], nil
    if t[T.KIND] ~= 2 or not Geo.world(t[T.MAP], t[T.X], t[T.Y]) or how == 2 or L.ordered(t[T.TEXT]) then return nil end
    for k = 1, #actions do
        local a = actions[k]
        local c, q = questOf(a)
        if c == "C" then
            if code(q) % 4 == 0 then return nil end
            what = what or "free"
        elseif a[1] == "X" then
            what = "tail"
        elseif a[1] ~= "M" and a[1] ~= "U" then
            return nil
        end
    end
    local text = t[T.TEXT]:lower()
    if text:find("escort") or text:find("protect") then return nil end
    return what
end

-- A task in a cave and one on open ground are two trips.
local function under(t)
    local text = t[T.TEXT]:lower()
    return (text:find("inside") or text:find("%f[%a]caves?%f[%A]") or text:find("tunnel")) ~= nil
end

local function yards(a, b)
    if a[T.MAP] ~= b[T.MAP] then return math.huge end
    local n, w = Geo.world(a[T.MAP], a[T.X], a[T.Y])
    local n2, w2 = Geo.world(b[T.MAP], b[T.X], b[T.Y])
    return n and n2 and (Geo.vector(n, w, n2, w2)) or math.huge
end

-- The tasks around the planned one that nothing separates.
local function between(G, first, last, at, order)
    local out, mine = {}, false
    for i = first, last do
        local t = G.tasks[i]
        -- The other quest of a pair was taken: not there.
        if G.st[i] ~= "na" then
            local what = kind(G, t, order[i - first + 1])
            if not what or (out[1] and under(t) ~= under(G.tasks[out[1]])) then
                if mine then break end
                out = {}
            end
            if what then
                out[#out + 1] = i
                mine = mine or i == at
                if what == "tail" then
                    if mine then break end
                    out = {}
                end
            end
        end
    end
    return mine and out or nil
end

-- Those of them that lie together with the planned one, in route order.
local function together(G, all, at)
    while all[1] do
        local out, rest, mine = { table.remove(all, 1) }, all, false
        local grew = true
        while grew do
            grew = false
            for k = 1, #rest do
                local t, near, far = G.tasks[rest[k]], math.huge, 0
                for j = 1, #out do
                    local d = yards(t, G.tasks[out[j]])
                    near, far = math.min(near, d), math.max(far, d)
                end
                if near <= NEAR and far <= WIDE and #out < MOST then
                    out[#out + 1] = table.remove(rest, k)
                    grew = true
                    break
                end
            end
        end
        for j = 1, #out do mine = mine or out[j] == at end
        if mine then
            table.sort(out)
            return out
        end
    end
end

-- What a later step wants here and can be done on the way: no more than a hint.
local function also(G, rows, t, last)
    local out, on, all = {}, {}, {}
    for _, m in ipairs(rows) do
        for _, a in ipairs(m.t[ACTIONS]) do
            local c, q, n = questOf(a)
            if c then on[q .. "/" .. (n or 0)], on[q], all[q] = true, true, all[q] or not n end
        end
    end
    for i = last + 1, math.min(last + ROWS, #G.tasks) do
        local x = G.tasks[i]
        if x[T.KIND] ~= 2 or flagged(G, x, "[AS]") or #out == 2 then break end
        local open = G.st[i] == "open" and not I.isPassed(i)
        -- It is proven by nothing: done early, what comes after would carry it away.
        if open and G.last[i] then break end
        local good = open and not x[T.DEPS] and not flagged(G, x, "[DEPO]") and not L.ordered(x[T.TEXT]) and not x[T.TEXT]:lower():find("elite")
            and x[T.SIM] and t[T.SIM] and math.abs(x[T.SIM] - t[T.SIM]) <= 1
            and not I.blockedBy(i) and not I.aside(i) and not NS.char.skipped[nameOf(x)] and not L.hard(G, x)
        for _, a in ipairs(good and x[ACTIONS] or {}) do
            local c, q, n = questOf(a)
            if c ~= "C" or code(q) % 4 < 2 or all[q] or on[q .. "/" .. (n or 0)] or (not n and on[q]) then good = false end
        end
        local near = math.huge
        for _, m in ipairs(good and rows or {}) do near = math.min(near, yards(x, m.t)) end
        if good and x[ACTIONS][1] and near <= ALSO then out[#out + 1] = { t = x, i = i } end
    end
    return out
end

-- The card: { [k] = { t = task, i = its index, open = }, id = of the card, key = changes with what is open on it,
-- also = the same of later steps, others = how many more can be done now }. nil: the planned task stands alone.
function M.trip()
    local G, shown, first, last, cand, n, at, order, held = L.at()
    local t, _, why = L.current()
    if not (G and shown and t and at) or held or why == "catchup" or NS.char.reaccept or I.at() ~= G or G.tasks[at] ~= t
        or flagged(G, t, "[ASEDP]") then
        return nil
    end
    local all = between(G, first, last, at, order)
    all = all and together(G, all, at)
    if not all then return nil end
    local c, out, on = math.min(I.cursorIndex(), shown), {}, {}
    for _, i in ipairs(all) do
        local row = G.tasks[i]
        local open = G.st[i] == "open"
        if i == at or G.st[i] == "done" or (open and L.pending(i, c) and L.able(i, c) and not L.hard(G, row)) then
            out[#out + 1] = { t = row, i = i, open = open }
            on[i] = true
        end
    end
    out.also = also(G, out, t, last)
    if #out < 2 and not out.also[1] then return nil end
    out.id = nameOf(#out > 1 and G.tasks[all[1]] or t)
    out.key, out.others = "", 0
    for _, m in ipairs(out) do out.key = out.key .. (m.open and m.i .. " " or "") end
    for _, m in ipairs(out.also) do out.key = out.key .. m.i .. " " end
    for k = 1, n do
        if not on[cand[k]] then out.others = out.others + 1 end
    end
    return out
end
