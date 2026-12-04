-- ForeverGuide window, what every click does, the game's Options page and the minimap menu (the list is List.lua):
-- kept as text (PanelText.lua, generated from this file: npm run addon:data), compiled when it is needed and let go in the next
-- frame. So nothing here may keep state, and nothing outside may keep a function of it.

local NS = ForeverGuideNS
if NS.panelText and loadstring and not NS.compiling then return end

local UI, P, State, T = NS.UI, NS.Progress, NS.State, NS.Route.T
local call, num = UI.call, UI.num
local function onOff(v) return v and "on" or "off" end
local function planner()
    if not NS.Planner then NS.Loader.part("Planner") end
    return NS.Planner
end
local M = {}
NS.UIPanel.UI = M

-- The page under the game's Options > AddOns: a box for what is on or off, a button for the rest. Made when it is first
-- looked at, written again after every click.
local function control(f, tickable)
    local ok, c = pcall(CreateFrame, tickable and "CheckButton" or "Button", nil, f, tickable and "UICheckButtonTemplate" or "UIPanelButtonTemplate")
    if not ok or not c then
        c = UI.button(f, "")
        c.plain = true
    end
    c:SetSize(tickable and not c.plain and 26 or 300, tickable and not c.plain and 26 or 24)
    if tickable and not c.plain then
        c.label = UI.words(f)
        c.label:SetPoint("LEFT", c, "RIGHT", 4, 0)
        c.label:SetWidth(420)
    end
    c:SetScript("OnClick", UI.clicked)
    c:SetScript("OnEnter", UI.enter)
    c:SetScript("OnLeave", UI.leave)
    return c
end
function M.options()
    local f = UI.canvas
    if not f then return end
    if not f.rows then
        f.rows = {}
        f.title = UI.words(f)
        if GameFontNormalLarge then call(f.title, "SetFontObject", GameFontNormalLarge) end
        f.title:SetPoint("TOPLEFT", 16, -16)
        f.title:SetText("ForeverGuide")
        f.note = UI.words(f)
        f.note:SetPoint("TOPLEFT", 16, -44)
        f.note:SetWidth(520)
        call(f.note, "SetTextColor", 0.7, 0.7, 0.7)
        f.note:SetText("Skip and List are on the guide itself. A right click on its header, or on the minimap button, has the rest.")
    end
    local y = -76
    for k, it in ipairs(UI.lines("options")) do
        local slot = f.rows[k] or {}
        f.rows[k] = slot
        local tick = type(it[5]) == "boolean"
        local kind, other = tick and "check" or "push", tick and "push" or "check"
        local c = slot[kind] or control(f, kind == "check")
        slot[kind] = c
        if slot[other] then
            slot[other]:Hide()
            if slot[other].label then slot[other].label:Hide() end
        end
        c.word, c.arg, c.tip = it[2], it[3], it[4]
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", 16, y)
        local text = it[1] .. (type(it[5]) == "string" and ": " .. it[5] or c.plain and tick and ": " .. onOff(it[5]) or "")
        if c.label then
            call(c, "SetChecked", it[5])
            c.label:SetText(text)
            c.label:Show()
        elseif c.plain then
            c.text:SetText(text)
        else
            call(c, "SetText", text)
        end
        c:Show()
        y = y - 30
    end
end

-- The menu of the header and of the minimap button: the list, so that every menu of the guide looks the same.
function M.menu() return UI.act("page", "menu") end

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
function does.fold() UI.fold() end
-- The options: a page of the list, as every menu. (The game's Options > AddOns has them too.)
function does.options() does.page("options") end
-- A quest of the guide's rows: ticked by hand with Shift, so that no stray click does it.
function does.entry(arg)
    local L = planner()
    if arg and IsShiftKeyDown and IsShiftKeyDown() and ready(L) then L.tick(arg, true) end
end
function does.page(arg)
    open()
    UI.page(arg)
end
does.close = close
function does.scroll(by) UI.offset = UI.offset + by end
function does.menu() M.menu() end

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
function does.tips() NS.db.tips = NS.db.tips ~= true end
function does.mark()
    if NS.Marks then NS.Marks.mute() end
end
function does.plates(on)
    NS.db.platesAsked = true
    if not NS.Marks then return end
    NS.Marks.turn(on)
    if on and State.combat() then UI.toast("The nameplates come when the fight is over.") end
end
function does.enemyplates(on)
    NS.db.enemyPlatesAsked = true
    if not NS.Marks then return end
    NS.Marks.turn(on, "enemies")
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
    if UI.open and word ~= "page" then UI.page() end
    if UI.canvas and call(UI.canvas, "IsVisible") then M.options() end
end
