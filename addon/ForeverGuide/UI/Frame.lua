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

-- A thin border around a frame, made once: four lines of one colour.
local SIDES = { { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }
local function edges(f, r, g, b, a)
    if not f.edges then
        f.edges = {}
        for k, p in ipairs(SIDES) do
            local t = f:CreateTexture(nil, "BORDER")
            t:SetPoint(p[1])
            t:SetPoint(p[2])
            if p[3] then t:SetHeight(1) else t:SetWidth(1) end
            f.edges[k] = t
        end
    end
    for _, t in ipairs(f.edges) do
        colour(t, r, g, b, a or 1)
        t:Show()
    end
end
M.edges = edges

-- The edge of a button or a card: one texture under its back, which lets one pixel of it show round. on: shown.
local function rim(f, on)
    if not f.rim and not on then return end
    if not f.rim then
        f.rim = f:CreateTexture(nil, "BACKGROUND", nil, -8)
        f.rim:SetAllPoints()
        colour(f.rim, 0.55, 0.43, 0.22, 0.9)
        local back = f.back
        if back then
            back:ClearAllPoints()
            back:SetPoint("TOPLEFT", 1, -1)
            back:SetPoint("BOTTOMRIGHT", -1, 1)
        end
    end
    (on and f.rim.Show or f.rim.Hide)(f.rim)
end
M.rim = rim

local function hover(b)
    b:SetScript("OnEnter", UI.enter)
    b:SetScript("OnLeave", UI.leave)
end

-- Its text, its back and what it does. Everything here is in memory, so what is not used later is not kept.
local function button(parent, text, word, tip, arg)
    local b = CreateFrame("Button", nil, parent)
    local back = b:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()
    b.back = back
    if text then
        b.text = words(b, "CENTER")
        b.text:SetPoint("CENTER")
        b.text:SetText(text)
        -- A button that says something looks like one: a dark pill with a bronze edge. Rows (made with "") have none.
        if text ~= "" then
            colour(back, 0.16, 0.11, 0.07, 1)
            rim(b, true)
        end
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
    -- The sign before a quest's name (View.lua shows it).
    r.sign = r:CreateTexture(nil, "ARTWORK")
    r.sign:SetSize(16, 16)
    r.sign:SetPoint("TOPLEFT", 2, -1)
    r.sign:Hide()
    UI.pool[#UI.pool + 1] = r
    return r
end

-- A counter, as the game's own quest tracker writes one: "- 3/8" to the left of the row's words. Made once, like rows.
function M.newMeter(k)
    local m = CreateFrame("Frame", nil, UI.frame.child)
    m.count = words(m, "LEFT")
    m.count:SetPoint("TOPLEFT", 8, -3)
    -- Under the words, how far it is: a thin bar (Goals.lua sets how long).
    m.track = m:CreateTexture(nil, "ARTWORK")
    colour(m.track, 0.24, 0.18, 0.11, 1)
    m.track:SetHeight(3)
    m.fill = m:CreateTexture(nil, "OVERLAY")
    m.fill:SetHeight(3)
    m.fill:SetPoint("TOPLEFT", m.track, "TOPLEFT")
    UI.meters[k] = m
    return m
end

-- The back of a card of rows (View.lua places and colours it): a frame under the rows, a border, and a rail at its left.
function M.panel(k)
    local child = UI.frame.child
    local p = CreateFrame("Frame", nil, child)
    call(p, "SetFrameLevel", call(child, "GetFrameLevel") or 1)
    p.back = p:CreateTexture(nil, "BACKGROUND")
    p.back:SetAllPoints()
    rim(p, true)
    p.rail = p:CreateTexture(nil, "ARTWORK")
    p.rail:SetPoint("TOPLEFT", 1, -1)
    p.rail:SetPoint("BOTTOMLEFT", 1, 1)
    p.rail:SetWidth(3)
    UI.panels[k] = p
    return p
end

function M.window(name)
    local f = CreateFrame("Frame", name, UIParent)
    f:Hide()
    call(f, "SetClampedToScreen", true)
    f.back = f:CreateTexture(nil, "BACKGROUND")
    f.back:SetAllPoints()
    colour(f.back, 0.07, 0.05, 0.04, 0.96)
    edges(f, 0.42, 0.33, 0.18, 1)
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

    -- The header, as the game's own quest tracker has one: a title, a thin line under it, and at its right end Skip, List
    -- and the button that folds the rows away. A click on it folds too, a right click is the menu, dragging moves the window.
    local head = CreateFrame("Button", nil, f)
    head:SetPoint("TOPLEFT")
    head:SetPoint("TOPRIGHT")
    -- The header is a card of its own, with or without the window's background: dark, a bronze edge, a horde rail, and
    -- at its foot a bar of how far into the guide this step is.
    head.back = head:CreateTexture(nil, "BACKGROUND")
    head.back:SetAllPoints()
    colour(head.back, 0.09, 0.065, 0.05, 0.94)
    edges(head, 0.42, 0.33, 0.18, 1)
    local rail = head:CreateTexture(nil, "ARTWORK")
    rail:SetPoint("TOPLEFT", 1, -1)
    rail:SetPoint("BOTTOMLEFT", 1, 1)
    rail:SetWidth(3)
    colour(rail, 0.77, 0.24, 0.2, 1)
    head.rail = rail
    f.track = head:CreateTexture(nil, "ARTWORK")
    f.track:SetPoint("BOTTOMLEFT", 12, 6)
    f.track:SetPoint("BOTTOMRIGHT", -10, 6)
    f.track:SetHeight(3)
    colour(f.track, 0.24, 0.18, 0.11, 1)
    f.done = head:CreateTexture(nil, "OVERLAY")
    f.done:SetPoint("TOPLEFT", f.track, "TOPLEFT")
    f.done:SetHeight(3)
    colour(f.done, 0.88, 0.72, 0.35, 1)
    call(head, "RegisterForClicks", "LeftButtonUp", "RightButtonUp")
    head:SetScript("OnClick", function(_, which) NS.safe(UI.act, which == "RightButton" and "menu" or "fold") end)
    head.tip = "Drag: move the guide\nRight click: menu and options"
    hover(head)
    call(head, "RegisterForDrag", "LeftButton")
    head:SetScript("OnDragStart", run("dragStart"))
    head:SetScript("OnDragStop", run("dragStop"))
    f.head = head
    f.title = words(head)
    f.title:SetPoint("TOPLEFT", 12, -7)
    call(f.title, "SetTextColor", 1, 0.82, 0)
    f.step = words(head)
    f.step:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -2)
    call(f.step, "SetTextColor", 0.77, 0.71, 0.59)
    local fold, under = button(head, "-", "fold", "Fold the guide away, or open it again.")
    fold:SetSize(16, 18)
    fold:SetPoint("TOPRIGHT", -8, -4)
    fold.back, f.fold = under, fold
    -- The two things done all the time. Everything else is in the menu (a right click on the header) and its options.
    local bar = {}
    for k, b in ipairs({ { "Skip", "skip", "Leaves this task for later. It waits under Behind you.", nil, 34, -64 },
        { "List", "page", "The whole guide, step by step.", "steps", 32, -28 } }) do
        local one, back = button(head, b[1], b[2], b[3], b[4])
        one:SetSize(b[5], 18)
        one:SetPoint("TOPRIGHT", b[6], -4)
        one.back, bar[k] = back, one
    end
    f.bar = bar

    local body = CreateFrame("ScrollFrame", nil, f)
    f.body, f.child = body, CreateFrame("Frame", nil, body)
    body:SetScrollChild(f.child)
    call(body, "EnableMouseWheel", true)
    body:SetScript("OnMouseWheel", function(_, delta) UI.scrollBy(-40 * delta) end)
    local more = button(f, "", nil, "The mouse wheel scrolls too.")
    more:SetPoint("BOTTOMLEFT", 10, 6)
    more:SetPoint("BOTTOMRIGHT", -10, 6)
    more:SetHeight(18)
    more:SetScript("OnClick", function() UI.scrollBy(UI.scroll < UI.far and 150 or -UI.far) end)
    more:Hide()
    f.more = more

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
    b:SetSize(24, 24) -- as much as is seen of the other addons' buttons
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
-- The window is as high as its words, so its height is kept while only its width is drawn: nothing jumps.
function M.sizeStart()
    local f = UI.frame
    UI.sizing = floor(f:GetHeight() + 0.5)
    f:SetScript("OnSizeChanged", run("sized"))
    call(f, "StartSizing", "BOTTOMRIGHT")
end
-- While it is drawn bigger or smaller, and at the end.
function M.sized()
    local s, f = NS.char.tracker, UI.frame
    local h = floor(f:GetHeight() + 0.5)
    s.w = floor(f:GetWidth() + 0.5)
    -- How high it may be is what the player drew, once the height was drawn at all.
    if UI.sizing == true or (UI.sizing and math.abs(h - UI.sizing) > 2) then s.h, UI.sizing = h, true end
    s.w, s.h = UI.size()
    UI.refresh()
end
function M.sizeStop()
    local f = UI.frame
    call(f, "StopMovingOrSizing")
    f:SetScript("OnSizeChanged", nil)
    M.sized()
    UI.sizing = nil
    M.save(f, "at")
    f:SetWidth((UI.size()))
end

-- The arrow is dragged whenever the player wants, unless it is locked (Options): then clicks go through it.
function M.arrowDragStart(f) call(f, "StartMoving") end
function M.arrowDragStop(f)
    call(f, "StopMovingOrSizing")
    M.save(f, "arrow")
end
local function arrow()
    local f = NS.Arrow and NS.Arrow.frame
    if not f then return end
    if not f.dragged then
        f.dragged = true
        call(f, "SetMovable", true)
        call(f, "SetClampedToScreen", true)
        call(f, "SetDontSavePosition", true)
        call(f, "RegisterForDrag", "LeftButton")
        f:SetScript("OnDragStart", run("arrowDragStart"))
        f:SetScript("OnDragStop", run("arrowDragStop"))
    end
    call(f, "EnableMouse", NS.db.arrowLock ~= true)
end

-- A click on the header or its last button: only the header stays, or everything is back.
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
    arrow()
    if not frame then return end
    frame:SetScale(db.scale)
    frame:SetSize(UI.size())
    if not M.put(frame, "at") then
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 20, -150)
    end
    -- Without a background it is no window: its cards on the screen, and what is between them belongs to the game (a
    -- click there goes through).
    local opacity = num(db.opacity, 0, 1, 0)
    call(frame.back, "SetAlpha", opacity)
    for _, e in ipairs(frame.edges) do call(e, "SetAlpha", opacity) end
    -- The header too: without a background only its words and the line of how far, as the game's tracker.
    local head = frame.head
    call(head.back, "SetAlpha", opacity > 0 and 1 or 0)
    call(head.rail, "SetAlpha", opacity > 0 and 1 or 0)
    for _, e in ipairs(head.edges) do call(e, "SetAlpha", opacity > 0 and 1 or 0) end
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

-- The page under the game's Options > AddOns, where the client has them: empty until it is looked at (Panel.lua fills it).
local function settings()
    local S = Settings
    if type(S) ~= "table" or type(S.RegisterCanvasLayoutCategory) ~= "function" or type(S.RegisterAddOnCategory) ~= "function" then return end
    local f = CreateFrame("Frame")
    f:Hide()
    f:SetScript("OnShow", function() NS.safe(UI.options) end)
    local ok, category = pcall(S.RegisterCanvasLayoutCategory, f, "ForeverGuide")
    if ok and category then
        pcall(S.RegisterAddOnCategory, category)
        UI.canvas, UI.category = f, category
    end
end

-- At login (Events.lua), or by the player.
function M.start()
    if UI.began then return end
    UI.began = true
    settings()
    NS.Progress.onChange(UI.refresh)
    mini()
    M.apply()
    M.place()
    if NS.char.tracker.hide ~= true then M.show(true) end
end
