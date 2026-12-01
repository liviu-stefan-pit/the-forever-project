-- ForeverGuide window, the counters under a task's title: kept as text (GoalsText.lua, generated from this file: npm run
-- addon:data), compiled when something is counted and let go a moment later. So nothing here may keep state.
-- A goal: { q =, n = } an objective, { item = id, want = } or { level =, extra = }, and the meter it stands in.

local NS = ForeverGuideNS
if NS.goalsText and loadstring and not NS.compiling then return end

local UI, P, State, T = NS.UI, NS.Progress, NS.State, NS.Route.T
local call, NONE = UI.call, {}
local M = {}
NS.UIGoals.UI = M

local function plainly(v, kind)
    if not NS.isSecret(v) and type(v) == kind then return v end
end

-- Its words, how many there are and how many are wanted, and whether that is enough. nil: the game does not say.
function M.goal(g)
    local got, want, name
    if g.q then
        local list = C_QuestLog and State.read(C_QuestLog.GetQuestObjectives, g.q)
        local o = type(list) == "table" and list[g.n]
        if type(o) ~= "table" then return end
        got, want, name = plainly(o.numFulfilled, "number") or 0, plainly(o.numRequired, "number") or 0, plainly(o.text, "string")
        local done = plainly(o.finished, "boolean") or (want > 0 and got >= want)
        if not name then return end
        name = name:gsub("^%s*%d+%s*/%s*%d+%s*", ""):gsub("%s*:?%s*%d+%s*/%s*%d+%s*$", "")
        if want < 1 then want = 1 end
        if done then got = want end
        return name, got > want and want or got, want, done
    elseif g.item then
        local items = C_Item or NONE
        got = plainly(State.read(items.GetItemCount or GetItemCount, g.item), "number")
        name = plainly(State.read(items.GetItemNameByID or GetItemInfo, g.item), "string") or "Items to collect"
        want = g.want
    else
        local level, xp, most = State.level(), plainly(State.read(UnitXP, "player"), "number"), plainly(State.read(UnitXPMax, "player"), "number")
        if not level or not xp then return end
        if level > g.level then return "Level " .. g.level, 1, 1, true end
        if level == g.level then
            got, want, name = xp, g.extra or 0, "XP into level " .. g.level
            if want == 0 then return "Level " .. g.level, 1, 1, true end
        else
            got, want, name = xp, most, "XP to level " .. level + 1 .. (level + 1 < g.level and " of " .. g.level or "")
        end
    end
    if not got or not want or want < 1 then return end
    return name, got > want and want or got, want, got >= want
end

-- Writes a meter. lit: its number has just gone up, so its bar is bright for a moment.
function M.meter(g)
    local name, got, want, done = M.goal(g)
    local m = g.meter
    if not name or not m then return end
    done = done or g.ticked
    if g.got and got > g.got then
        if not g.lit then State.after(0.6, UI.unlit) end
        g.lit = true
    end
    g.got = got
    local r, gr, b = 0.88, 0.72, 0.35
    if done then r, gr, b = 0.36, 0.75, 0.45 end
    if g.lit then r, gr, b = r * 0.5 + 0.5, gr * 0.5 + 0.5, b * 0.5 + 0.5 end
    if g.name ~= name then
        g.name = name
        g.text:SetText(name)
    end
    m.count:SetText(g.q and want == 1 and (done and "done" or "") or got .. " / " .. want)
    call(m.count, "SetTextColor", r, gr, b)
    call(g.text, "SetTextColor", done and 0.62 or 0.95, done and 0.78 or 0.92, done and 0.64 or 0.84)
    m.box:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\" .. (done and "here" or "box"));
    (m.bar.SetColorTexture or m.bar.SetTexture)(m.bar, r, gr, b, 1)
    m.bar:SetWidth(math.max(1, m.wide * got / want));
    (got > 0 and m.bar.Show or m.bar.Hide)(m.bar)
end

-- dim: the moment of those that were bright is over.
function M.meterAll(dim)
    for _, g in ipairs(UI.goals) do
        if not dim or g.lit then
            if dim then g.lit = nil end
            M.meter(g)
        end
    end
end

-- The words of a row that counts make room for the box, the number and the bar.
function M.gauge(r, g, k, width)
    local m = UI.meters[k] or UI.newMeter(k)
    local _, _, want = M.goal(g)
    local number = want and (want > 1 or not g.q) and #(want .. " / " .. want) * 8 + 4 or 40
    g.meter, g.text, g.name = m, r.text, nil
    m.row = r
    m:SetParent(r)
    m:ClearAllPoints()
    m:SetAllPoints(r)
    m.wide = width - 26
    m.count:SetWidth(number)
    call(r.text, "ClearAllPoints")
    r.text:SetPoint("TOPLEFT", r, "TOPLEFT", 22, -3)
    m:Show()
    return width - 30 - number
end
function M.ungauge()
    for _, m in ipairs(UI.meters) do
        local r = m.row
        m:Hide()
        if r then
            m.row = nil
            r.text:ClearAllPoints()
            r.text:SetPoint("CENTER")
        end
    end
end

-- What the rows ({ t = task, open = }) count, one row an objective, a quest's together: into out. seen: what is there already.
-- named: each quest's name stands over it, also when there is only one.
function M.goalsOf(rows, quests, add, out, seen, named)
    local list, of = {}, {}
    local function goal(g, key, m)
        if seen[key] or not M.goal(g) then return end
        seen[key] = true
        g.ticked = not m.open and P.status(m.t) == "done" or nil
        out[#out + 1] = g
        add((M.goal(g)), "goal", nil, nil, nil, nil, g)
    end
    for _, m in ipairs(rows) do
        for _, a in ipairs(m.t[T.ACTIONS]) do
            local k, q, n = P.inner.questOf(a)
            if k == "C" then
                if not of[q] then
                    of[q] = {}
                    list[#list + 1] = q
                end
                table.insert(of[q], { m, n })
            end
        end
    end
    for _, q in ipairs(list) do
        local c = P.inner.code(q)
        local name = quests[q] and quests[q][3] or "the quest"
        if c % 4 >= 2 then
            if named or #list > 1 then add(name, "head") end
            local count = math.floor(c / 8) % 32
            for _, e in ipairs(of[q]) do
                -- The number in the route is the game's, unless the quest has fewer objectives.
                local from, to = e[2], e[2]
                if not from or from < 1 or from > count then from, to = 1, count end
                for i = from, to do goal({ q = q, n = i }, q .. "/" .. i, e[1]) end
            end
        elseif c % 2 == 0 and not P.inner.excluded(q) then
            add("Not in your quest log: take " .. name .. " first.", "small")
        end
    end
    for _, m in ipairs(rows) do
        for _, a in ipairs(m.t[T.ACTIONS]) do
            if a[1] == "I" and not a[4] and type(a[3]) == "number" then
                goal({ item = a[2], want = a[3] }, "i" .. a[2], m)
            elseif a[1] == "X" then
                goal({ level = a[2], extra = a[3] }, "x" .. a[2] .. "/" .. (a[3] or 0), m)
            end
        end
    end
end

-- The goals on show now, or nil: written, and listened to what can change them and to nothing else.
local EVENTS = { "QUEST_LOG_UPDATE", "UNIT_QUEST_LOG_CHANGED", "BAG_UPDATE_DELAYED", "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP" }
function M.watch(goals)
    local old = UI.goals
    UI.goals = goals
    local bits = { false, false, false, false, false }
    for _, g in ipairs(goals or NONE) do
        -- The same counter again: what it showed, so that a number that went up is seen.
        for _, o in ipairs(old or NONE) do
            if o.q == g.q and o.n == g.n and o.item == g.item and o.level == g.level then g.got, g.lit = o.got, o.lit end
        end
        if g.q then
            bits[1], bits[2] = true, true
        elseif g.item then
            bits[3] = true
        else
            bits[4], bits[5] = true, true
        end
        M.meter(g)
    end
    UI.hears = UI.hears or {}
    for k, event in ipairs(EVENTS) do
        if bits[k] ~= (UI.hears[k] or false) then
            UI.hears[k] = bits[k];
            (bits[k] and NS.on or NS.off)(event, UI.counted)
        end
    end
end

-- A line at the top for a moment.
function M.toast(text, undo)
    local toast = { text, undo }
    UI.told = toast
    UI.refresh()
    State.after(undo and 5 or 8, function()
        if UI.told ~= toast then return end
        UI.told = nil
        UI.refresh()
    end)
end

local WORDS = { skip = "Skipped. It waits under Behind you.", go = "Moved there.", catchup = "Catching up.", skipquest = "Left for later." }
-- What the planner told, when it is worth a line.
function M.news(what, name)
    local change = NS.Planner.change
    if change ~= UI.seen then
        UI.seen = change
        local first = change and change.kind == "auto" and change.tasks[1]
        local a = first and first[T.ACTIONS][1]
        if change then M.toast(a and a[1] == "L" and "Trainer visited." or change.travel and "Skipped." or WORDS[change.kind] or "Done.", true) end
    end
    if what == "later" then
        M.toast(name .. " is too hard for you now. It comes back later.")
    elseif what == "back" then
        M.toast(name .. " fits your level now. It waits under Behind you.")
    elseif what == "caughtup" then
        M.toast("All caught up. Back on the route.")
    end
end
