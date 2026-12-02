-- ForeverGuide window, what every click does, and the list beside the tracker (the guide, menus, choices): kept as text
-- (PanelText.lua, generated from this file: npm run addon:data), compiled when it is needed and let go in the next
-- frame. So nothing here may keep state, and nothing outside may keep a function of it.

local NS = ForeverGuideNS
if NS.panelText and loadstring and not NS.compiling then return end

local UI, P, State, T = NS.UI, NS.Progress, NS.State, NS.Route.T
local call, num = UI.call, UI.num
local M = {}
NS.UIPanel.UI = M

local ROWS, WIDTH, TALL = 14, 350, 32
local TITLES = { steps = "The guide", menu = "Menu", guides = "Choose a guide", zones = "Your starting zone", levels = "Start at a level",
    behind = "Behind you", later = "Put off until later", help = "Chat commands" }

local function planner()
    if not NS.Planner then NS.Loader.part("Planner") end
    return NS.Planner
end

-- What fits on two lines, shortened at a word; the tooltip has all of it.
local function short(s, n)
    s = UI.plain(s):gsub("\n", " ")
    local shown = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    if #shown <= n then return s end
    s = shown:sub(1, n - 3)
    s = s:match("^(.+)%s%S*$") or s
    return s:gsub("[\128-\255]+$", "") .. "..."
end

local function onOff(v) return v and "on" or "off" end
local function percent(v, default) return math.floor(num(v, 0, 2, default) * 100 + 0.5) .. "%" end

-- Text, word, argument, tooltip of each line.
local pages = {}

function pages.menu()
    local db = NS.db
    return {
        { "What should I play now?", "suggest" },
        { "Choose a guide", "page", "guides" },
        { "Choose a starting zone", "page", "zones" },
        { "Start at a level", "page", "levels" },
        { "Dungeon steps: " .. onOff(NS.char.dungeons), "dungeons", nil, "Dungeon quests in the guide." },
        { "Behind you", "page", "behind", "What you skipped." },
        { "Put off until later", "page", "later", "What was too hard, and when it comes back." },
        { "What to do at this person?", "here", nil, "Talk to somebody first." },
        { "Show the nearest task", "next", nil, "Of all that can be done now in this step." },
        { "Why this task? (chat)", "command", "why" },
        { "Arrow: " .. onOff(db.arrow), "arrow" },
        { "Mark NPCs: " .. onOff(db.marks ~= false), "marks", nil, "A small marker over the people and monsters of the step. Where the game draws a nameplate, not in dungeons." },
        NS.Marks and NS.Marks.plates() ~= nil and { "Friendly nameplates: " .. onOff(NS.Marks.plates()), "plates", not NS.Marks.plates(), "The game's setting. The markers over people need it." }
            or { "Friendly nameplates: see the game's options", nil, nil, "The markers over people need them." },
        { UI.arrowFree and "Drag the arrow, then click here" or "Move the arrow", "movearrow" },
        { "Lock the window: " .. (db.lock and "yes" or "no"), "lock", nil, "Locked, it cannot be moved or resized." },
        { "Window size: " .. percent(db.scale, 1), "scale" },
        { "Background: " .. percent(db.opacity, 0), "opacity", nil, "0%: no window behind the words." },
        { "Fade in a fight: " .. onOff(db.fade == true), "fade" },
        { "Put new ranks on my action bars: " .. onOff(db.ranks ~= false), "ranks", nil, "At a trainer, a higher rank takes the place of the old one." },
        { "Minimap button: " .. (db.minimap.hide == true and "hidden" or "shown"), "minimap", nil, "/fg shows and hides the window too." },
        { "Put everything back in its place", "reset", nil, "Place and size of the window, the arrow and the minimap button." },
        { "Undo the last change", "undo" },
        { "Say the current task in chat", "command", "status" },
        { "Say memory and speed in chat", "command", "perf" },
        { "Measure speed: " .. onOff(NS.Perf and NS.Perf.on), "measure" },
        { "Chat commands", "page", "help" },
        { "Hide the guide", "hide" },
    }
end

function pages.guides()
    local out = {}
    for k, o in ipairs(State.ask("options") or {}) do
        out[k] = { o.title .. "  " .. o.levels[1] .. "-" .. o.levels[2] .. (o.current and "  (you are here)" or o.best and "  (fits you)" or ""),
            "guide", o.guide }
    end
    return out
end

function pages.zones()
    local out = { { "Let ForeverGuide find out", "command", "start auto" } }
    for _, id in ipairs(NS.data.order) do
        if NS.data.chains[id] then out[#out + 1] = { NS.data.packs[id][1], "command", "start " .. id:match("^%a+") } end
    end
    return out
end

function pages.levels()
    local out = {}
    for level = 1, (NS.data.top or 40) - 1 do out[level] = { "Level " .. level, "command", "level " .. level } end
    return out
end

function pages.behind()
    local L, out = planner(), {}
    for k, row in ipairs(L and L.behind(40) or {}) do
        out[k] = { UI.left(row), "go", row, "Go back for it, then for the rest you skipped." }
    end
    out[1] = out[1] or { "Nothing is behind you." }
    return out
end

function pages.later()
    local L, out = planner(), {}
    for k, p in ipairs(L and L.postponed() or {}) do
        out[k] = { "Level " .. p.level .. ": " .. p.name, "go", p.quest, "It comes back by itself. Click to do it now anyway." }
    end
    out[1] = out[1] or { "Nothing is put off." }
    return out
end

function pages.help()
    local out = {}
    for k, c in ipairs(NS.Commands.list and NS.Commands.list() or {}) do
        out[k] = { c[1] .. "  |cffc4b496" .. c[2] .. "|r", nil, nil, c[1] .. "\n" .. c[2] }
    end
    return out
end

local STATES = { now = "now", can = "can be done now", done = "done", na = "not needed", passed = "no longer needed", skipped = "skipped",
    blocked = "needs a quest first", open = "" }
local COLOURS = { now = { 1, 0.91, 0.64 }, can = { 0.95, 0.92, 0.84 }, done = { 0.36, 0.75, 0.45 }, skipped = { 0.88, 0.58, 0.23 },
    later = { 0.49, 0.7, 0.88 } }

-- The frame, once.
local function make()
    local f = UI.window("ForeverGuideList")
    call(f, "SetFrameStrata", "HIGH")
    call(f, "EnableMouse", true)
    call(f, "EnableMouseWheel", true)
    f:SetSize(WIDTH, ROWS * TALL + 74)
    f:SetScale(NS.db.scale)
    f:SetScript("OnMouseWheel", function(_, delta) NS.safe(UI.act, "scroll", -3 * delta) end)
    f:SetScript("OnHide", function() UI.open = nil end)
    f.title = UI.words(f)
    f.title:SetPoint("TOPLEFT", 10, -10)
    f.title:SetWidth(WIDTH - 20)
    f.rows = {}
    for k = 1, ROWS do
        local y = -38 - (k - 1) * TALL
        local r = UI.button(f, "")
        r:SetPoint("TOPLEFT", 36, y)
        r:SetSize(WIDTH - 46, TALL - 2)
        r.text:SetWidth(WIDTH - 56)
        call(r.text, "SetJustifyH", "LEFT")
        local c, mark = UI.button(f, nil, "tick")
        c:SetPoint("TOPLEFT", 10, y - 4)
        c:SetSize(22, 22)
        r.check, r.mark, f.rows[k] = c, mark, r
    end
    local x = 10
    for _, b in ipairs({ { "Up", "scroll", -ROWS, 48 }, { "Down", "scroll", ROWS, 52 }, { "Where I am", "page", "steps", 94 }, { "Menu", "page", "menu", 56 },
        { "Close", "close", nil, 60 } }) do
        local e = UI.button(f, b[1], b[2], nil, b[3])
        e:SetSize(b[4], 24)
        e:SetPoint("BOTTOMLEFT", x, 8)
        x = x + b[4] + 5
    end
    -- Esc closes it.
    if type(UISpecialFrames) == "table" then UISpecialFrames[#UISpecialFrames + 1] = "ForeverGuideList" end
    UI.list = f
    return f
end

-- Beside the tracker, where there is room.
local function anchor(f)
    f:ClearAllPoints()
    local right, wide = call(UI.frame, "GetRight"), call(UIParent, "GetWidth")
    if type(right) == "number" and type(wide) == "number" and wide / NS.db.scale - right < WIDTH + 10 then
        f:SetPoint("TOPRIGHT", UI.frame, "TOPLEFT", -6, 0)
    else
        f:SetPoint("TOPLEFT", UI.frame, "TOPRIGHT", 6, 0)
    end
end

-- Shows a page; without a name the open one again.
function M.page(name)
    local f, L = UI.list or make(), planner()
    local steps = (name or UI.open) == "steps"
    if name then
        UI.open, UI.offset = name, 0
        if steps and L then
            local _, shown = L.at()
            UI.offset = (shown or 1) - 4
        end
        anchor(f)
        f:Show()
        call(f, "Raise")
    end
    name = UI.open
    local list = not steps and pages[name]() or nil
    local n = list and #list or L and L.count() or 0
    UI.offset = math.max(0, math.min(UI.offset, n - ROWS))
    local to = math.min(ROWS, n - UI.offset)
    local got = steps and to > 0 and L.rows(UI.offset + 1, UI.offset + to, {})
    if got and not got[to * 3 - 2] then to = 0 end -- the guide is being changed: drawn again when it is there
    f.title:SetText( (steps and P.route() and P.route().title or TITLES[name])
        .. (n > ROWS and ("  %d-%d of %d"):format(UI.offset + 1, UI.offset + to, n) or ""))
    for k = 1, ROWS do
        local r, colour = f.rows[k], COLOURS.can
        local c = r.check
        r.word, r.arg, r.tip, c.arg = nil, nil, nil, nil;
        (k <= to and r.Show or r.Hide)(r);
        (k <= to and steps and c.Show or c.Hide)(c)
        if k <= to and steps then
            local t, st, x = got[k * 3 - 2], got[k * 3 - 1], got[k * 3]
            local word = st == "later" and "level " .. x or STATES[st]
            local m = st == "blocked" and P.inner.meta(x)
            if m and m[3] then word = "needs " .. m[3] end
            r.text:SetText( short(t[T.TEXT], 72 - #word) .. "  |cffc4b496" .. word .. "|r")
            r.word, r.arg, r.tip = "go", t, t
            c.arg = t
            r.mark:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\" .. (st == "done" and "here" or "box"))
            colour = COLOURS[st] or colour
        elseif k <= to then
            local it = list[UI.offset + k]
            r.text:SetText( short(it[1], 76))
            r.word, r.arg, r.tip = it[2], it[3], it[4]
        end
        call(r.text, "SetTextColor", colour[1], colour[2], colour[3])
    end
end

-- The minimap button's menu: the client's own, else the list.
function M.menu(owner)
    if type(MenuUtil) ~= "table" or type(MenuUtil.CreateContextMenu) ~= "function" then return UI.act("page", "menu") end
    local lines, act = pages.menu(), UI.clicked
    MenuUtil.CreateContextMenu(owner or UIParent, function(_, root)
        call(root, "CreateTitle", "ForeverGuide")
        for _, it in ipairs(lines) do
            local what = { word = it[2], arg = it[3] }
            call(root, "CreateButton", it[1], function() act(what) end)
        end
    end)
end

-- The tooltip of the minimap button, or of a task in the list.
function M.hint(t)
    if type(t) == "table" then return UI.plain(t[T.TEXT]) .. "\nClick: go there. The box: tick or untick it by hand." end
    local L = NS.Planner
    local t = L and UI.shown and L.current()
    return "ForeverGuide" .. (t and "\n" .. UI.plain(L.name(t)) or "") .. "\nLeft click: show or hide the guide\nRight click: menu\nDrag: move this button"
end

-- What a click does ---------------------------------------------------------------------------------

local does = {}
local function ready(L) return L and P.ready and P.route() end
local function open()
    if not UI.shown then UI.show(true) end
end
local function close()
    if UI.list then UI.list:Hide() end
end

function does.toggle() UI.show(not UI.shown) end
function does.hide() UI.show(false) end
function does.page(arg)
    open()
    M.page(arg)
end
does.close = close
function does.scroll(by) UI.offset = UI.offset + by end
function does.menu() M.menu(UI.mini) end

function does.done()
    local L = planner()
    if not (ready(L) and L.tick()) then UI.toast("There is no task to tick.") end
end
function does.skip()
    local L = planner()
    if ready(L) and L.skip() then return end
    local held = L and select(2, L.current())
    UI.toast(held and "This one is done. Close the window or walk on." or "There is nothing to skip.")
end
function does.undo()
    local L = planner()
    UI.told = nil
    if not (ready(L) and L.undo()) then UI.toast("There is nothing to take back.") end
end
function does.stop()
    local L = planner()
    if L then L.stop() end
end
-- A row of Behind you, a put-off quest, or a task of the list.
function does.go(arg)
    local L = planner()
    if not (ready(L) and L.go(arg)) then UI.toast("That one is done already.") end
end
function does.tick(arg)
    local L = planner()
    if arg and ready(L) then L.tick(arg, P.status(arg) ~= "done") end
end
function does.next()
    open()
    NS.db.arrow = true
    if NS.Planner then NS.Planner.start() end
    if ready(NS.Planner) then NS.Planner.nearest() end
    if NS.Arrow then NS.Arrow.show() end
    close()
end
function does.here()
    local L = planner()
    open()
    UI.toast(ready(L) and L.talk() and "It is written in the window." or "Talk to somebody first.")
end

function does.yes() State.ask("accept") end
function does.no() State.ask("decline") end
function does.suggest()
    open()
    if State.off then return end
    local s = State.ask("check", true)
    if not s then return UI.toast("You are where you should be.") end
    State.seen = true
    State.ask("fill", s)
    close()
end
function does.guide(id)
    if State.ask("choose", id) then close() else UI.toast("This character cannot follow that guide.") end
end
function does.command(line)
    NS.runCommand(line)
    close()
end
function does.dungeons() NS.runCommand("dungeons " .. (NS.char.dungeons and "off" or "on")) end
function does.measure() NS.runCommand("perf " .. (NS.Perf and NS.Perf.on and "off" or "on")) end
function does.known() NS.char.tracker.known = true end
function does.reload()
    if ReloadUI then ReloadUI() end
end
function does.noreload() NS.Loader.reloadFor = nil end

function does.ranks() NS.db.ranks = NS.db.ranks == false end
function does.notrain() NS.char.trained.hid = State.level() end

function does.arrow()
    NS.db.arrow = not NS.db.arrow
    if NS.Arrow then NS.Arrow.show() end
end
function does.movearrow()
    open()
    local A = NS.Arrow
    if A then A.show() end
    local f = A and NS.db.arrow and A.frame
    if not f then return UI.toast("There is no arrow on the screen now.") end
    UI.arrowFree = not UI.arrowFree
    call(f, "SetMovable", true)
    call(f, "SetClampedToScreen", true)
    call(f, "SetDontSavePosition", true)
    call(f, "EnableMouse", UI.arrowFree)
    call(f, "RegisterForDrag", "LeftButton")
    f:SetScript("OnDragStart", function(self) call(self, "StartMoving") end)
    f:SetScript("OnDragStop", function(self)
        call(self, "StopMovingOrSizing")
        UI.save(self, "arrow")
    end)
end
function does.lock()
    NS.db.lock = NS.db.lock ~= true
    UI.apply()
end
function does.scale()
    local was, at = num(NS.db.scale, 0.8, 1.4, 1), NS.char.tracker.at
    local to = math.floor(was * 10 + 1.5) / 10
    if to > 1.4 then to = 0.8 end
    NS.db.scale = to
    -- The place on the screen stays the same.
    if type(at) == "table" and num(at[3], 0, 0) and num(at[4], 0, 0) then at[3], at[4] = at[3] * was / to, at[4] * was / to end
    UI.apply()
end
function does.opacity()
    local to = math.floor(num(NS.db.opacity, 0, 1, 0) * 10 + 0.5) + 2
    NS.db.opacity = to > 10 and 0 or to / 10
    UI.apply()
end
function does.fade()
    NS.db.fade = NS.db.fade ~= true
    UI.apply()
end
function does.marks() NS.db.marks = NS.db.marks == false end
function does.mark()
    if NS.Marks then NS.Marks.mute() end
end
function does.plates(on)
    NS.db.platesAsked = true
    if not NS.Marks then return end
    NS.Marks.turn(on)
    if on and State.combat() then UI.toast("The nameplates come when the fight is over.") end
end
function does.minimap()
    NS.db.minimap.hide = NS.db.minimap.hide ~= true
    UI.place()
end
function does.reset()
    local s, db = NS.char.tracker, NS.db
    s.at, s.w, s.h, s.arrow = nil, nil, nil, nil
    db.scale, db.opacity, db.minimap.angle, db.minimap.hide, UI.arrowFree = 1, nil, 200, false, nil
    open()
    UI.apply()
    UI.place()
    if NS.Arrow and NS.Arrow.frame then
        NS.Arrow.anchor("TOP", 0, -120)
        call(NS.Arrow.frame, "EnableMouse", false)
    end
end

function M.act(word, arg)
    if word == "bars" then
        NS.Trainer.does(arg)
    elseif does[word] then
        does[word](arg)
    else
        return
    end
    UI.refresh()
    if UI.open and word ~= "page" then M.page() end
end
