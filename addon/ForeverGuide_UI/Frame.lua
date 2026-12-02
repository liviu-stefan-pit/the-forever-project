-- ForeverGuide window, its frames: made, placed, shown and hidden here. Kept as text (FrameText.lua, generated from this
-- file: npm run addon:data), compiled when it is needed and let go in the next frame. So nothing here may keep state, and
-- nothing outside may keep a function of it. Own art and plain colours (docs/DESIGN.md), no template of the client; the
-- font is the client's own, or its standard font file. What the client may not have goes through call().

local NS = ForeverGuideNS
if NS.frameText and loadstring and not NS.compiling then return end

local UI, State = NS.UI, NS.State
local call, num, run, after, floor = UI.call, UI.num, UI.run, State.after, math.floor
local M = {}
NS.UIFrame.UI = M

local function colour(t, r, g, b, a) (t.SetColorTexture or t.SetTexture)(t, r, g, b, a) end

local function font(o)
    if GameFontHighlight and o.SetFontObject then
        o:SetFontObject(GameFontHighlight)
    else
        call(o, "SetFont", STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 12, "")
    end
end
M.font = font

local function words(parent, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    font(fs)
    call(fs, "SetJustifyH", justify or "LEFT")
    call(fs, "SetWordWrap", true)
    call(fs, "SetNonSpaceWrap", true)
    call(fs, "SetTextColor", 0.95, 0.92, 0.84)
    return fs
end
M.words = words

local function hover(b)
    b:SetScript("OnEnter", UI.enter)
    b:SetScript("OnLeave", UI.leave)
end

-- Its text, its back and what it does. Everything here is in memory, so what is not used later is not kept.
local function button(parent, text, word, tip, arg)
    local b = CreateFrame("Button", nil, parent)
    local back = b:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()
    if text then
        colour(back, 0.24, 0.16, 0.06, 0.95)
        b.text = words(b, "CENTER")
        b.text:SetPoint("CENTER")
        b.text:SetText(text)
    end
    b.word, b.tip, b.arg = word, tip, arg
    b:SetScript("OnClick", UI.clicked)
    hover(b)
    return b, back
end
M.button = button

-- A row of the tracker. Rows are made when they are needed, and never thrown away.
function M.row()
    local r, back = button(UI.frame.child, "")
    r.back = back
    UI.pool[#UI.pool + 1] = r
    return r
end

-- A counter, as the game's own quest tracker writes one: "- 3/8" to the left of the row's words. Made once, like rows.
function M.newMeter(k)
    local m = CreateFrame("Frame", nil, UI.frame.child)
    m.count = words(m, "LEFT")
    m.count:SetPoint("TOPLEFT", 8, -3)
    UI.meters[k] = m
    return m
end

local function edge(f, at, to, wide)
    local t = f:CreateTexture(nil, "BORDER")
    f.edges[#f.edges + 1] = t
    colour(t, 0.42, 0.33, 0.18, 1)
    t:SetPoint(at)
    t:SetPoint(to)
    if wide then t:SetHeight(1) else t:SetWidth(1) end
end
function M.window(name)
    local f = CreateFrame("Frame", name, UIParent)
    f:Hide()
    call(f, "SetClampedToScreen", true)
    f.back = f:CreateTexture(nil, "BACKGROUND")
    f.back:SetAllPoints()
    colour(f.back, 0.07, 0.05, 0.04, 1)
    f.edges = {}
    edge(f, "TOPLEFT", "TOPRIGHT", true)
    edge(f, "BOTTOMLEFT", "BOTTOMRIGHT", true)
    edge(f, "TOPLEFT", "BOTTOMLEFT")
    edge(f, "TOPRIGHT", "BOTTOMRIGHT")
    return f
end

local function tracker()
    local f = M.window("ForeverGuideTracker")
    call(f, "SetMovable", true)
    call(f, "SetResizable", true)
    if f.SetResizeBounds then
        f:SetResizeBounds(250, 200, 560, 640)
    else
        call(f, "SetMinResize", 250, 200)
        call(f, "SetMaxResize", 560, 640)
    end
    -- Saved by us: the client's own memory of moved frames would fight it.
    call(f, "SetDontSavePosition", true)

    -- The header, as the game's own quest tracker has one: a title, a thin line under it, and a button at its right end,
    -- which is the menu here. A click on it folds the rows away, dragging moves the window.
    local head = CreateFrame("Button", nil, f)
    head:SetPoint("TOPLEFT")
    head:SetPoint("TOPRIGHT")
    local line = head:CreateTexture(nil, "ARTWORK")
    line:SetPoint("BOTTOMLEFT", 8, 0)
    line:SetPoint("BOTTOMRIGHT", -8, 0)
    line:SetHeight(1)
    colour(line, 0.62, 0.5, 0.2, 0.7)
    head:SetScript("OnClick", run("fold"))
    call(head, "RegisterForDrag", "LeftButton")
    head:SetScript("OnDragStart", run("dragStart"))
    head:SetScript("OnDragStop", run("dragStop"))
    f.head = head
    f.title = words(head)
    f.title:SetPoint("TOPLEFT", 10, -6)
    call(f.title, "SetTextColor", 1, 0.82, 0)
    f.step = words(head)
    f.step:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -2)
    call(f.step, "SetTextColor", 0.7, 0.7, 0.7)
    local gear = button(head, nil, "page", "Menu: guides, options and help.", "menu")
    gear:SetSize(18, 18)
    gear:SetPoint("TOPRIGHT", -8, -5)
    f.gear = gear
    local cog = gear:CreateTexture(nil, "ARTWORK")
    cog:SetAllPoints()
    cog:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\gear")
    call(cog, "SetVertexColor", 1, 0.82, 0)

    local body = CreateFrame("ScrollFrame", nil, f)
    f.body, f.child = body, CreateFrame("Frame", nil, body)
    body:SetScrollChild(f.child)
    call(body, "EnableMouseWheel", true)
    body:SetScript("OnMouseWheel", function(_, delta) UI.scrollBy(-40 * delta) end)
    local more = button(f, "", nil, "The mouse wheel scrolls too.")
    more:SetPoint("BOTTOMLEFT", 10, 36)
    more:SetPoint("BOTTOMRIGHT", -10, 36)
    more:SetHeight(18)
    more:SetScript("OnClick", function() UI.scrollBy(UI.scroll < UI.far and 150 or -UI.far) end)
    more:Hide()
    f.more = more

    -- Five words over the whole width, whatever it is. They have a back only when the window has one.
    local bar = {}
    for k, b in ipairs({ { "Back", "undo", "Takes the last change back." }, { "Done", "done", "Ticks this task by hand." },
        { "Skip", "skip", "Leaves this task for later. It waits under Behind you." }, { "List", "page", "The whole guide, step by step.", "steps" },
        { "Hide", "hide", "Hide the guide. /fg or the minimap button brings it back." } }) do
        local one, back = button(f, b[1], b[2], b[3], b[4])
        one.back, bar[k] = back, one
    end
    f.bar = bar

    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(10, 10)
    grip:SetPoint("BOTTOMRIGHT")
    call(grip, "SetFrameLevel", (call(f, "GetFrameLevel") or 1) + 10)
    local corner = grip:CreateTexture(nil, "OVERLAY")
    corner:SetAllPoints()
    corner:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\grip")
    grip.tip = "Drag to make the window bigger or smaller."
    grip:SetScript("OnMouseDown", run("sizeStart"))
    grip:SetScript("OnMouseUp", run("sizeStop"))
    hover(grip)
    f.grip = grip
    UI.frame = f
    UI.light = f:CreateTexture(nil, "OVERLAY")
    colour(UI.light, 0.88, 0.72, 0.35, 0.25)
    UI.light:Hide()
end

local function mini()
    if not Minimap then return end
    local b = CreateFrame("Button", "ForeverGuideMinimapButton", Minimap)
    b:SetSize(31, 31)
    call(b, "SetFrameStrata", "MEDIUM")
    call(b, "SetFrameLevel", 8)
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    icon:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\icon")
    call(b, "RegisterForClicks", "LeftButtonUp", "RightButtonUp")
    call(b, "RegisterForDrag", "LeftButton")
    b:SetScript("OnClick", function(_, which) NS.safe(UI.act, which == "RightButton" and "menu" or "toggle") end)
    b:SetScript("OnDragStart", run("miniDrag"))
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    hover(b)
    b.tip = "mini"
    UI.mini = b
end

-- A frame's place, saved as the client has it.
function M.save(f, key)
    local point, _, to, x, y = f:GetPoint(1)
    if type(point) == "string" and num(x, 0, 0) and num(y, 0, 0) then
        NS.char.tracker[key] = { point, type(to) == "string" and to or point, x, y }
    end
end
local POINTS = " TOPLEFT TOP TOPRIGHT LEFT CENTER RIGHT BOTTOMLEFT BOTTOM BOTTOMRIGHT "
local function isPoint(p) return type(p) == "string" and POINTS:find(" " .. p .. " ", 1, true) end
-- Puts it there; false when nothing (or nonsense) was saved.
function M.put(f, key)
    local p = NS.char.tracker[key]
    if type(p) ~= "table" or not isPoint(p[1]) or not isPoint(p[2]) then return false end
    local x, y = num(p[3], -9000, 9000), num(p[4], -9000, 9000)
    if not x or not y then return false end
    f:ClearAllPoints()
    f:SetPoint(p[1], UIParent, p[2], x, y)
    return true
end

function M.dragStart()
    if NS.db.lock ~= true then call(UI.frame, "StartMoving") end
end
function M.dragStop()
    call(UI.frame, "StopMovingOrSizing")
    M.save(UI.frame, "at")
end
function M.sizeStart()
    local f = UI.frame
    UI.sizing = true
    f:SetSize(UI.size())
    f:SetScript("OnSizeChanged", run("sized"))
    call(f, "StartSizing", "BOTTOMRIGHT")
end
-- While it is drawn bigger or smaller, and at the end.
function M.sized()
    local s, f = NS.char.tracker, UI.frame
    s.w, s.h = floor(f:GetWidth() + 0.5), floor(f:GetHeight() + 0.5)
    s.w, s.h = UI.size()
    UI.refresh()
end
function M.sizeStop()
    local f = UI.frame
    UI.sizing = nil
    call(f, "StopMovingOrSizing")
    f:SetScript("OnSizeChanged", nil)
    M.sized()
    M.save(f, "at")
    f:SetSize(UI.size())
end

-- A click on the header: only the header stays, or everything is back.
function M.fold()
    NS.char.tracker.fold = not NS.char.tracker.fold or nil
    UI.refresh()
end

-- Fades in a fight, when the player wants that. The client may say a moment after the event that this is one.
function M.fade(now)
    UI.frame:SetAlpha(UI.fought and State.combat() and 0.3 or 1)
    if not now and UI.fought then after(0.1, function() UI.fade(true) end) end
end
local function fading(on)
    if on and not UI.fought then
        UI.fought = run("fade")
        NS.on("PLAYER_REGEN_DISABLED", UI.fought)
        NS.on("PLAYER_REGEN_ENABLED", UI.fought)
    elseif not on and UI.fought then
        NS.off("PLAYER_REGEN_DISABLED", UI.fought)
        NS.off("PLAYER_REGEN_ENABLED", UI.fought)
        UI.fought = nil
    end
    M.fade(true)
end

-- Reads the options: place, size, lock, scale, background, fade.
function M.apply()
    local db = NS.db
    db.scale = num(db.scale, 0.8, 1.4, 1)
    local free, frame = db.lock ~= true, UI.frame
    if not frame then return end
    frame:SetScale(db.scale)
    frame:SetSize(UI.size())
    if not M.put(frame, "at") then
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 20, -150)
    end
    -- Without a background it is no window: words on the screen, as the game's quest tracker, and what is between
    -- them belongs to the game (a click there goes through).
    local opacity = num(db.opacity, 0, 1, 0)
    call(frame.back, "SetAlpha", opacity)
    for _, e in ipairs(frame.edges) do call(e, "SetAlpha", opacity) end
    for _, b in ipairs(frame.bar) do
        call(b.back, "SetAlpha", opacity > 0 and 1 or 0)
        call(b.text, "SetTextColor", opacity > 0 and 0.95 or 0.7, opacity > 0 and 0.92 or 0.7, opacity > 0 and 0.84 or 0.7)
    end
    call(frame, "EnableMouse", free and opacity > 0)
    call(frame.head, "EnableMouse", free);
    (free and frame.grip.Show or frame.grip.Hide)(frame.grip)
    fading(db.fade == true and UI.shown == true)
    if UI.list then UI.list:SetScale(db.scale) end
end

-- The minimap button's place on the edge.
function M.place()
    local b, map = UI.mini, Minimap
    if not b then return end
    local a = num(NS.db.minimap.angle, -720, 720, 200) * math.pi / 180
    local r = num(map:GetWidth(), 50, 500, 140) / 2 + 10
    b:ClearAllPoints()
    b:SetPoint("CENTER", map, "CENTER", r * math.cos(a), r * math.sin(a));
    (NS.db.minimap.hide == true and b.Hide or b.Show)(b)
end
-- While it is dragged.
local function miniMoved()
    local x, y = GetCursorPosition()
    local s, cx, cy = Minimap:GetEffectiveScale(), Minimap:GetCenter()
    if not x or not cx or not s or s <= 0 then return end
    NS.db.minimap.angle = floor(math.atan2(y / s - cy, x / s - cx) * 180 / math.pi + 0.5) % 360
    M.place()
end

-- The code stays as long as the button is dragged.
function M.miniDrag(b) b:SetScript("OnUpdate", miniMoved) end

-- The window on and off. Off: no events, no planner, no arrow, and suggestions go to chat.
function M.show(on)
    local frame = UI.frame
    NS.char.tracker.hide = not on
    if not on then
        if not UI.shown then return end
        UI.shown, UI.told, UI.spots, UI.card = nil, nil, nil, nil
        if UI.goals then UI.watch(nil) end
        if NS.Marks then NS.Marks.set(nil) end
        State.listen(nil)
        if NS.Planner then
            NS.Planner.sleep()
            NS.Arrow.onMove("tracker")
            NS.Arrow.show(false)
        end
        if UI.list then UI.list:Hide() end
        for _, r in ipairs(UI.pool) do r.word, r.arg, r.tip = nil, nil, nil end
        fading(false)
        frame:Hide()
        return
    end
    if not frame then
        tracker()
        frame = UI.frame
    end
    UI.shown = true
    if not NS.Planner then NS.Loader.part("Planner") end
    if C_NamePlate and not NS.Marks then NS.Loader.part("Marks") end
    local L = NS.Planner
    if L then
        if not UI.listens then
            UI.listens = true
            L.listen(UI.heard)
        end
        UI.seen = L.change
        NS.Arrow.show(true)
        NS.Arrow.onMove("tracker", 8, UI.moved)
        if type(NS.char.tracker.arrow) == "table" then
            NS.Arrow.anchor("TOP", 0, -120)
            M.put(NS.Arrow.frame, "arrow")
        end
        L.start()
    end
    State.listen(UI.refresh)
    frame:Show()
    M.apply()
    UI.refresh()
    -- Before the route is there nothing tells that it will not come.
    if not NS.Progress.current() then
        after(3, UI.refresh)
        after(12, UI.refresh)
    end
end

-- At login (Events.lua), or by the player.
function M.start()
    if UI.began then return end
    UI.began = true
    NS.Progress.onChange(UI.refresh)
    mini()
    M.apply()
    M.place()
    if NS.char.tracker.hide ~= true then M.show(true) end
end
