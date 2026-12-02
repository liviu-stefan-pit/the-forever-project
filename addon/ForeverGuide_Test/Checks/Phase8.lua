-- The window (plan §8): is it there, can all of it be read, does every way to move and change it work. What a check changes
-- (place, size, options, a ticked task) is given back when it is over.

local _, T = ...
local safe, call = T.safe, T.call

local function horde()
    return safe(UnitFactionGroup, "player") ~= "Alliance"
end

-- The guide and its window, opened when it is hidden; nil and why not.
local function window()
    local NS = T.guide()
    if not NS or not NS.openUI then return nil, "ForeverGuide is not loaded. Click Does not work." end
    if not (NS.UI and NS.UI.began) and not T.inCombat() then NS.openUI(true) end
    local UI = NS.UI
    if not UI or not UI.began then return nil, "The guide's window is not loaded. Click Does not work." end
    if not UI.shown then UI.show(true) end
    if not UI.frame then return nil, "Waiting for the guide." end
    return NS, UI
end

local function copy(t)
    local out = {}
    for k, v in pairs(type(t) == "table" and t or {}) do out[k] = type(v) == "table" and copy(v) or v end
    return out
end
local function borrow(env)
    local NS = window()
    if not NS then return end
    env.mem.kept = { tracker = copy(NS.char.tracker), scale = NS.db.scale, opacity = NS.db.opacity, lock = NS.db.lock, fade = NS.db.fade, arrow = NS.db.arrow,
        angle = NS.db.minimap.angle, hide = NS.db.minimap.hide }
end
local function giveBack(env)
    local NS, kept = T.guide(), env.mem.kept
    if not NS or not kept then return end
    local UI, t = NS.UI, NS.char.tracker
    for k in pairs(t) do t[k] = nil end
    for k, v in pairs(kept.tracker) do t[k] = v end
    NS.db.scale, NS.db.opacity, NS.db.lock, NS.db.fade, NS.db.arrow = kept.scale, kept.opacity, kept.lock, kept.fade, kept.arrow
    NS.db.minimap.angle, NS.db.minimap.hide = kept.angle, kept.hide
    UI.apply()
    UI.place()
    UI.show(kept.tracker.hide ~= true)
    if NS.Arrow then NS.Arrow.show() end
end

-- Texts that are higher than their row, and rows that overlap, as the client measures them.
local function cutOff(UI)
    local bad, n, low = nil, 0, nil
    for i, r in ipairs(UI.pool) do
        if safe(r.IsShown, r) then
            n = n + 1
            local high, tall = safe(r.text.GetStringHeight, r.text), safe(r.GetHeight, r)
            local top, bottom = safe(r.GetTop, r), safe(r.GetBottom, r)
            if T.num(high) and T.num(tall) and high > tall + 1 then bad = bad or ("row " .. i .. " text " .. high .. " row " .. tall) end
            if T.num(top) and low and top > low + 1 and top < low + 1000 and safe(r.GetLeft, r) == safe(UI.pool[1].GetLeft, UI.pool[1]) then
                bad = bad or ("row " .. i .. " overlaps")
            end
            low = T.num(bottom) and bottom or low
        end
    end
    return bad, n
end

T.add({ id = "p8.api", phase = "8", title = "Calls of the window", auto = true, measure = function()
    local missing, f = {}, T.frame
    for _, path in ipairs({ "MenuUtil.CreateContextMenu", "GameTooltip.SetOwner", "GetCursorPosition", "ReloadUI" }) do
        if type(T.lookup(path)) ~= "function" then missing[#missing + 1] = path end
    end
    for _, path in ipairs({ "GameFontHighlight", "UISpecialFrames", "Minimap", "STANDARD_TEXT_FONT" }) do
        if T.lookup(path) == nil then missing[#missing + 1] = path end
    end
    local tex, str = f:CreateTexture(), f:CreateFontString()
    for _, want in ipairs({ { f, "SetResizeBounds SetMinResize StartSizing StartMoving SetMovable SetResizable SetClampedToScreen SetDontSavePosition" },
        { f, "RegisterForDrag EnableMouseWheel Raise GetRight" }, { tex, "SetColorTexture SetParent" },
        { str, "GetStringHeight SetFormattedText SetWordWrap SetNonSpaceWrap SetFontObject" } }) do
        for name in want[2]:gmatch("%a+") do
            if type(want[1][name]) ~= "function" then missing[#missing + 1] = name end
        end
    end
    -- The window does without any of these: the answer is what counts.
    return "info", { missing = table.concat(missing, " "), width = call("UIParent.GetWidth", UIParent), scale = safe(UIParent.GetEffectiveScale, UIParent) }
end })

T.add({ id = "p8.saved", phase = "8", title = "The window is as it was left", auto = true, measure = function()
    local NS = T.guide()
    local UI = NS and NS.UI
    if not UI or not UI.frame then return "info", { why = "no window", hidden = NS and NS.char and NS.char.tracker.hide } end
    local w, h = UI.size()
    local gotW, gotH = safe(UI.frame.GetWidth, UI.frame), safe(UI.frame.GetHeight, UI.frame)
    local point, _, to, x, y = safe(UI.frame.GetPoint, UI.frame, 1)
    local at = NS.char.tracker.at
    local same = T.num(gotW) and math.abs(gotW - w) < 1 and math.abs(gotH - h) < 1 and (not at or (T.num(x) and math.abs(x - at[3]) < 2 and math.abs(y - at[4]) < 2))
    return same or false, { w = w, h = h, gotW = gotW, gotH = gotH, point = point, to = to, x = x, y = y, scale = NS.db.scale, shown = UI.shown }
end })

-- fields: what differs from the usual check.
local function add(id, title, text, ask, measure, fields)
    local c = { id = id, phase = "8", title = title, text = text, ask = ask, fit = horde, who = "a Horde character", start = borrow, stop = giveBack,
        here = function() return not T.inCombat() end, go = "Finish the fight first." }
    c.measure = function(env)
        local NS, UI = window()
        if not NS then return nil, nil, UI end
        return measure(NS, UI, env.mem)
    end
    for k, v in pairs(fields or {}) do c[k] = v end
    T.add(c)
end

add("p8.window", "The guide's window", "On the left there is a window of the guide. It says what to do next. Read it; scroll it with the mouse wheel if there is more.",
    "Can you read all of it, and is it clear what to do next?", function(_, UI, m)
        m.n = (m.n or 0) + 1
        if m.n < 3 then return nil, nil, "Measuring." end
        local bad, n = cutOff(UI)
        return n > 0 and not bad, { rows = n, bad = bad, title = safe(UI.frame.title.GetText, UI.frame.title), step = safe(UI.frame.step.GetText, UI.frame.step) }
    end, { each = true })

add("p8.move", "Moving the window", "Drag the red bar at the top of the guide's window somewhere else.", "Did it go where you put it?", function(NS, _, m)
    local at = NS.char.tracker.at
    m.from = m.from or (at and at[3] .. " " .. at[4] or "none")
    local now = at and at[3] .. " " .. at[4] or "none"
    if now == m.from then return nil, nil, "Waiting for you to drag it." end
    return true, { from = m.from, to = now, point = at[1] }
end)

add("p8.size", "Resizing the window", "Drag the lower right corner of the guide's window: first as small as it gets, then bigger.",
    "Did the text always fit, with no line over another?", function(_, UI, m)
        local w, h = UI.size()
        m.w, m.h = m.w or w, m.h or h
        if w ~= m.w or h ~= m.h then m.moved = true end
        local bad = cutOff(UI)
        m.bad = m.bad or bad
        if not m.moved then return nil, nil, "Waiting for you to drag the corner." end
        return not m.bad, { w = w, h = h, bad = m.bad }
    end)

add("p8.scale", "Bigger and smaller letters", "Right-click the header of the guide's window, click Options, then click Window size a few times.",
    "Did the window get bigger and smaller, with all text readable?", function(NS, UI, m)
        m.scale = m.scale or NS.db.scale
        m.bad = m.bad or cutOff(UI)
        if NS.db.scale == m.scale and not m.seen then return nil, nil, "Waiting for a click on Window size." end
        m.seen = true
        return not m.bad, { scale = NS.db.scale, bad = m.bad }
    end)

add("p8.done", "Done and Back", "Type /fg done. The next task comes. Then type /fg undo.", "Was the first task there again?", function(NS, _, m)
    local L = NS.Planner
    local t = L and L.current()
    if not t and not m.first then return "info", { why = "no task now" } end
    m.first = m.first or t
    if not m.ticked then
        if NS.Progress.status(m.first) == "done" then m.ticked = true end
        return nil, nil, m.ticked and "Now click Back." or "Waiting for a click on Done."
    end
    if NS.Progress.status(m.first) == "done" then return nil, nil, "Now click Back." end
    return t == m.first, {}
end, { stop = function(env)
    local NS = T.guide()
    if NS and env.mem.ticked and NS.Progress.status(env.mem.first) == "done" and NS.Planner.change then NS.Planner.undo() end
    giveBack(env)
end })

add("p8.list", "The list", "In the guide's window click List. Scroll it with the mouse wheel and with Up and Down. Close it with the x at its top right, or Esc.",
    "Could you read the steps, and did it scroll and close?", function(_, UI, m)
        if UI.open == "steps" then
            m.at = m.at or UI.offset
            m.scrolled = m.scrolled or UI.offset ~= m.at
            return nil, nil, m.scrolled and "Now close it." or "Now scroll it."
        end
        if not m.scrolled then return nil, nil, "Waiting for a click on List." end
        return true, {}
    end)

add("p8.minimap", "The minimap button", "There is a round button with the F at the minimap. Click it: the guide goes. Click it again: it comes back. " ..
    "Then right-click it and look at the menu. You can drag the button along the edge.", "Did all of that work?", nil, { measure = function(env)
        local NS, m = T.guide(), env.mem
        local UI = NS and NS.UI
        if not UI or not UI.frame then return nil, nil, "The guide's window is not loaded. Click Does not work." end
        if not UI.mini then return false, { why = "no minimap button" } end
        -- (Not through window(): that would open it again.)
        if not UI.shown then m.hidden = true end
        if not m.hidden then return nil, nil, "Waiting for the first click." end
        if not UI.shown then return nil, nil, "Now click it again." end
        return true, { angle = NS.db.minimap.angle, menu = UI.open }
    end })

add("p8.talk", "The window at a quest giver", "Talk to somebody who has a quest for you or takes one. Look at the guide's window, then close theirs.",
    "Did the guide's window say what to take or hand in there?", function(NS, UI, m)
        local L = NS.Planner
        if NS.State.talking and NS.State.talking() then
            m.talk = L and L.talk() or m.talk
            m.rows = UI.pool[1] and safe(UI.pool[1].text.GetText, UI.pool[1].text)
            return nil, nil, "Now close it."
        end
        if not m.talk then return nil, nil, "Waiting for you to talk to somebody." end
        return true, { npc = m.talk.npc, accept = #m.talk.accept, turnin = #m.talk.turnin, later = #m.talk.later, other = #m.talk.other, first = m.rows }
    end)

add("p8.fight", "The window in a fight", "Fight an easy monster. During the fight click List in the guide's window, then right-click its header for the menu.",
    "Did the window keep working, without a message that something was blocked?", function(_, UI, m)
        if T.inCombat() then
            m.fought = true
            m.open = m.open or UI.open
            return nil, nil, m.open and "Now finish the fight." or "Click List, or right-click the header, now."
        end
        if not m.fought then return nil, nil, "Waiting for a fight." end
        return true, { open = m.open }
    end, { here = function() return true end })

add("p8.cost", "Cost of the window", "Stand still for a moment. Nothing else to do.", nil, function(NS, UI, m)
    m.n = (m.n or 0) + 1
    if m.n < 6 then return nil, nil, "Measuring." end
    -- One look compiles its code; the next ones in the same frame do not.
    local first = T.perf(function() UI.render() end, 1)
    local more = T.perf(function() UI.render() end, 20)
    UI.act("page", "steps")
    local list = T.perf(function() UI.page() end, 10)
    if UI.list then UI.list:Hide() end
    local none = T.perf(NS.Progress.recompute, 200)
    return (first.ms or 9) < 4 and (list.ms or 9) < 4, { first = first, more = more, list = list, unchanged = none, rows = #UI.pool }
end, { each = true, here = function() return not T.inCombat() and safe(UnitOnTaxi, "player") ~= true end, go = "Finish the fight or the flight first." })

add("p8.link", "The website's address", "The guide's window shows the address of the website. Click the line, press Ctrl+C, and paste it into your browser.",
    "Did the right page of theforeverproject.app open?", function(_, UI)
        if not UI.edit or not safe(UI.edit.IsShown, UI.edit) then return nil, nil, "There is no such line now: the guide goes on. Click Skip for now." end
        return true, { url = safe(UI.edit.GetText, UI.edit) }
    end, { fit = function()
        local level = safe(UnitLevel, "player")
        return horde() and T.num(level) and level >= 60
    end, who = "a Horde character of level 60" })
