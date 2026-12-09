-- ForeverGuide window (plan §8): what stays in memory, which is little. The tracker is a header, rows that scroll and a
-- bar of buttons. A row has only a text, what a click does (a word and an argument) and a tooltip; rows come from a pool.
--
-- The rest is kept as text and compiled when it is used (NS.lazy): View.lua when something changed (what the rows say and
-- where they are), Panel.lua for clicks and the list beside the tracker, Frame.lua to make, place and hide the frames.
-- Nothing here runs while the window is hidden, and nothing on a timer: the planner, the suggestions and Progress say
-- when to look again.

local NS = ForeverGuideNS
if NS.UI then return end
local State = NS.State

NS.UIView = NS.lazy("viewText", "UI", 0)
NS.UIGoals = NS.lazy("goalsText", "UI", 0)
NS.UICard = NS.lazy("cardText", "UI", 0)
NS.UIPanel = NS.lazy("panelText", "UI", 0)
NS.UIList = NS.lazy("listText", "UI", 0)
NS.UIFrame = NS.lazy("frameText", "UI", 0)
local names = { body = "UICard", link = "UICard", left = "UICard" }
for name in ("render plain say"):gmatch("%a+") do names[name] = "UIView" end
for name in ("news toast goal meter meterAll goalsOf gauge ungauge watch"):gmatch("%a+") do names[name] = "UIGoals" end
for name in ("act options"):gmatch("%a+") do names[name] = "UIPanel" end
for name in ("hint page lines"):gmatch("%a+") do names[name] = "UIList" end
for name in ("start show newMeter apply button window font words save put place dragStart dragStop sizeStart sizeStop miniDrag arrowDragStart arrowDragStop row sized fade fold edges panel rim"):gmatch("%a+") do
    names[name] = "UIFrame"
end
local UI = NS.cold("UI", names)
NS.UI = UI

UI.pool = {}                     -- the rows of the tracker
UI.meters = {}                   -- the counters that stand in some of them (Frame.lua)
UI.panels = {}                   -- the backs of the cards the rows are grouped in (Frame.lua)
UI.scroll, UI.far = 0, 0         -- pixels the rows are moved up, and can be
-- frame, list, mini, edit, light: the frames, once they are there. shown: the tracker is. open: the list's page.
-- told: the toast. seen: the change the player was told of. spots: where the yards go: { row, words, map, x, y } each.

-- A method the client may not have.
function UI.call(o, name, ...)
    local fn = o and o[name]
    if fn then return fn(o, ...) end
end
local call = UI.call

-- A number in its range, or the default when it is none.
function UI.num(v, low, high, default)
    if type(v) ~= "number" or v ~= v then return default end
    return v < low and low or v > high and high or v
end

function UI.size()
    local s, num = NS.char.tracker, UI.num
    return num(s.w, 250, 560, 310), num(s.h, 200, 640, 400)
end

-- The part of the rows on screen: so many pixels further down.
function UI.scrollBy(by)
    UI.scroll = UI.num(UI.scroll + by, 0, UI.far, 0)
    UI.frame.body:SetVerticalScroll(UI.scroll)
    UI.frame.more.text:SetText(UI.scroll < UI.far and "More below" or "Back to the top")
end

-- Where the yards are shown: asked by the arrow's own tick every 8 yards.
function UI.moved(north, west, instance)
    local spots = UI.spots
    for k = 1, spots and #spots or 0 do
        local s = spots[k]
        local yards = NS.Geo.distance(north, west, instance, s[3], s[4], s[5])
        if yards then s[1].text:SetFormattedText("%s  %d yd", s[2], yards) end
    end
end

-- Something changed: looked at once, in the next frame.
local queued
local function look()
    queued = nil
    if UI.shown then UI.render() end
end
function UI.refresh()
    if queued or not UI.shown then return end
    queued = true
    State.after(0, look)
end

-- Counters (Goals.lua): UI.goals is what the task on show counts. The numbers are always the game's own, nothing is added up
-- here, so an abandoned quest begins at 0.

-- Something was killed, looted, taken or lost: looked at once, and not more than once a second.
local looking, looked = nil, -9
local function tally()
    looking, looked = nil, State.read(GetTime) or 0
    if UI.shown and UI.goals then UI.meterAll() end
end
function UI.counted(unit)
    if looking or (type(unit) == "string" and unit ~= "player") then return end
    looking = true
    local since = (State.read(GetTime) or 0) - looked
    State.after(since >= 1 and 0.1 or since >= 0 and 1 - since or 1, tally)
end
function UI.unlit()
    if UI.goals then UI.meterAll(true) end
end

-- What the planner tells.
function UI.heard(what, name)
    if not UI.shown then return end
    if name or what == "caughtup" then UI.news(what, name) end
    UI.refresh()
end

-- Every click: a word and what it is about.
function UI.clicked(button)
    if button.word then NS.safe(UI.act, button.word, button.arg) end
end
-- One light for all buttons, and the tooltip.
function UI.enter(button)
    local light, tip = UI.light, button.tip
    if light and button.word then
        light:SetParent(button)
        light:SetAllPoints(button)
        light:Show()
    end
    if not tip or not GameTooltip then return end
    -- On the side with room: next to a list on the right of the screen it would run off the edge.
    local right, wide = call(button, "GetRight"), call(UIParent, "GetWidth")
    local left = type(right) == "number" and type(wide) == "number" and right > wide * 0.6
    call(GameTooltip, "SetOwner", button, left and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
    call(GameTooltip, "SetText", (tip == "mini" or type(tip) == "table") and UI.hint(tip) or tip, 0.95, 0.92, 0.84, 1, true)
    call(GameTooltip, "Show")
end
function UI.leave()
    if UI.light then UI.light:Hide() end
    call(GameTooltip, "Hide")
end

-- A function of the rare code for a script: frames keep the name, not the function.
function UI.run(name)
    return function(...) return UI[name](...) end
end
