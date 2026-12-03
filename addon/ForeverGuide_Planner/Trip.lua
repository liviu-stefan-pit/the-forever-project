-- ForeverGuide planner, what is done in one go (plan §7.2): the place of the walk on show, as a card. Kept as text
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

local ALSO, ROWS = 250, 40           -- yards to what a later step wants here, and how many tasks ahead it may be

local function flagged(G, t, letters)
    local head = G.route.steps[t[STEP]]
    return head and head.flags and head.flags:find(letters)
end

local function nameOf(t) return t[STEP] .. "#" .. t[IDX] end

local function yards(a, b)
    if a[T.MAP] ~= b[T.MAP] then return math.huge end
    local n, w = Geo.world(a[T.MAP], a[T.X], a[T.Y])
    local n2, w2 = Geo.world(b[T.MAP], b[T.X], b[T.Y])
    return n and n2 and (Geo.vector(n, w, n2, w2)) or math.huge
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

-- The card: the place of the walk on show (Planner.lua, Plan.lua solve): { [k] = { t = task, i = its index, open = }, id = of
-- the card, key = changes with what is open on it, also = what later steps want here (a hint, not marked) }. nil: the
-- planned task stands alone.
function M.trip()
    local G, shown, first, last, _, _, at, _, held, cur = L.at()
    local t, _, why = L.current()
    if not (G and shown and t and at) or held or why == "catchup" or NS.char.reaccept or I.at() ~= G or G.tasks[at] ~= t
        or flagged(G, t, "[ASEDP]") then
        return nil
    end
    -- What is open at the place, and what of the step was done right there: it stays, ticked, in the route's order.
    local out, on = {}, {}
    for _, i in ipairs(cur or { at }) do on[i] = true end
    for i = first, last do
        local x = G.tasks[i]
        if not on[i] and cur and G.st[i] == "done" and x[T.KIND] == 2 and x[T.X] then
            for j in pairs(on) do
                if j ~= i and G.st[j] == "open" and yards(x, G.tasks[j]) <= 150 then on[i] = true end
            end
        end
        if on[i] and G.st[i] ~= "na" then out[#out + 1] = { t = x, i = i, open = G.st[i] == "open" } end
    end
    out.also = also(G, out, t, last)
    if #out < 2 and not out.also[1] then return nil end
    out.id, out.key = nameOf(out[1].t), ""
    for _, m in ipairs(out) do out.key = out.key .. (m.open and m.i .. " " or "") end
    for _, m in ipairs(out.also) do out.key = out.key .. m.i .. " " end
    return out
end
