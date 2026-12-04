-- ForeverGuide window, the list beside the tracker (the guide, menus, choices) and what each of its pages says: kept as
-- text (ListText.lua, generated from this file: npm run addon:data), compiled when it is needed and let go in the next
-- frame. So nothing here may keep state, and nothing outside may keep a function of it.

local NS = ForeverGuideNS
if NS.listText and loadstring and not NS.compiling then return end

local UI, P, State, T = NS.UI, NS.Progress, NS.State, NS.Route.T
local call, num = UI.call, UI.num
local M = {}
NS.UIList.UI = M
local ROWS, WIDTH, TALL = 14, 340, 30
local TITLES = { steps = "The guide", menu = "Menu", guides = "Choose a guide", zones = "Your starting zone", levels = "Start at a level",
    behind = "Behind you", later = "Put off until later", help = "Chat commands", options = "Options", more = "More" }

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

local function percent(v, default) return math.floor(num(v, 0, 2, default) * 100 + 0.5) .. "%" end

local pages = {}

-- Text, word, argument, tooltip of each line, and what stands at its right: on or off (true, false) or a value.
-- The few things that are done. What is set once is under Options, what is rarely needed under More.
function pages.menu()
    return {
        { "What should I play now?", "suggest" },
        { "Choose a guide", "page", "guides" },
        { "Behind you", "page", "behind", "What you skipped." },
        { "Put off until later", "page", "later", "What was too hard, and when it comes back." },
        { "Undo the last change", "undo" },
        { "More", "page", "more", "Where to start, help with this task, chat commands." },
        { "Options", "page", "options", "Arrow, markers and the window. They are in the game's Options too, under AddOns." },
        { "Hide the guide", "hide", nil, "/fg or the minimap button brings it back." },
    }
end

function pages.options()
    local db = NS.db
    local plates, enemies = NS.Marks and NS.Marks.plates(), NS.Marks and NS.Marks.plates("enemies")
    return {
        { "Arrow", "arrow", nil, "The arrow that points to the task.", db.arrow and true or false },
        { "Mark NPCs", "marks", nil, "A small marker over the people and monsters of the step. Where the game draws a nameplate, not in dungeons.", db.marks ~= false },
        plates ~= nil and { "Friendly nameplates", "plates", not plates, "The game's setting. The markers over people need it.", plates and true or false }
            or { "Friendly nameplates: see the game's options", nil, nil, "The markers over people need them." },
        enemies ~= nil and { "Enemy nameplates", "enemyplates", not enemies, "The game's setting (V). The markers over monsters need it.", enemies and true or false }
            or { "Enemy nameplates: see the game's options", nil, nil, "The markers over monsters need them (V)." },
        { "Lock the window", "lock", nil, "Locked, it cannot be moved or resized.", db.lock == true },
        { "Fade in a fight", "fade", nil, "The guide is faint while you fight.", db.fade == true },
        { "Minimap button", "minimap", nil, "/fg shows and hides the window too.", db.minimap.hide ~= true },
        { "Dungeon steps", "dungeons", nil, "Dungeon quests in the guide.", NS.char.dungeons == true },
        { "Route tips", "tips", nil, "Notes of the route under the task, such as what to keep for a later quest.", db.tips == true },
        { "Put new ranks on my action bars", "ranks", nil, "At a trainer, a higher rank takes the place of the old one.", db.ranks ~= false },
        { "Measure speed", "measure", nil, "For /fg perf: what the guide costs.", NS.Perf and NS.Perf.on and true or false },
        { "Window size", "scale", nil, "A click makes it bigger, after 140% it starts at 80% again.", percent(db.scale, 1) },
        { "Background", "opacity", nil, "0%: no window behind the words.", percent(db.opacity, 0) },
        { "Put everything back in its place", "reset", nil, "Place and size of the window, the arrow and the minimap button." },
    }
end

function pages.more()
    return {
        { "Choose a starting zone", "page", "zones" },
        { "Start at a level", "page", "levels" },
        { UI.arrowFree and "Drag the arrow, then click here" or "Move the arrow", "movearrow" },
        { "What to do at this person?", "here", nil, "Talk to somebody first." },
        { "Show the nearest task", "next", nil, "Of all that can be done now in this step." },
        { "Why this task? (chat)", "command", "why" },
        { "Say the current task in chat", "command", "status" },
        { "Say memory and speed in chat", "command", "perf" },
        { "Chat commands", "page", "help" },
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
-- The colours of the website: the words of a line, and of the word after them that says how it stands.
local COLOURS = { now = { 1, 0.91, 0.64 }, can = { 0.95, 0.92, 0.84 }, open = { 0.95, 0.92, 0.84 }, done = { 0.55, 0.62, 0.5 },
    skipped = { 0.62, 0.57, 0.48 }, blocked = { 0.62, 0.57, 0.48 }, later = { 0.62, 0.57, 0.48 }, na = { 0.5, 0.46, 0.4 }, passed = { 0.5, 0.46, 0.4 } }
local WORDS = { now = "|cfff2604f", can = "|cffe0b85a", done = "|cff5dbf73", skipped = "|cffe0943a", blocked = "|cffe0943a", later = "|cff7eb3e0" }
-- Where a page comes from: its header has a button back there.
local PARENT = { options = "menu", more = "menu", guides = "menu", behind = "menu", later = "menu", zones = "more", levels = "more", help = "more" }
local HEAD, FOOT, VALUE = 34, 34, 74 -- the header, the foot when the page scrolls, the column of a line's value
local function colour(t, r, g, b, a) (t.SetColorTexture or t.SetTexture)(t, r, g, b, a) end
local function shown(o, on) (on and o.Show or o.Hide)(o) end

-- A small square button of the header, as the tracker's fold button.
local function corner(f, text, word, tip)
    local b = UI.button(f, text, word, tip)
    b:SetSize(20, 20)
    return b
end

-- The frame, once. Every page of it looks the same: a header with the title (and a way back, and out), lines of one
-- height with what is on or off at their right, and a foot only when there is more than fits.
local function make()
    local f = UI.window("ForeverGuideList")
    call(f, "SetFrameStrata", "HIGH")
    call(f, "EnableMouse", true)
    call(f, "EnableMouseWheel", true)
    f:SetSize(WIDTH, HEAD + ROWS * TALL + FOOT)
    f:SetScale(NS.db.scale)
    f:SetScript("OnMouseWheel", function(_, delta) NS.safe(UI.act, "scroll", -3 * delta) end)
    f:SetScript("OnHide", function() UI.open = nil end)
    -- The header as the tracker's: a darker band, a horde rail, the title gold and where in the list one is muted.
    local band = f:CreateTexture(nil, "BORDER")
    band:SetPoint("TOPLEFT", 1, -1)
    band:SetPoint("TOPRIGHT", -1, -1)
    band:SetHeight(HEAD - 2)
    colour(band, 0.11, 0.08, 0.06, 1)
    local rail = f:CreateTexture(nil, "ARTWORK")
    rail:SetPoint("TOPLEFT", 1, -1)
    rail:SetSize(3, HEAD - 2)
    colour(rail, 0.77, 0.24, 0.2, 1)
    local under = f:CreateTexture(nil, "ARTWORK")
    under:SetPoint("TOPLEFT", 1, 1 - HEAD)
    under:SetPoint("TOPRIGHT", -1, 1 - HEAD)
    under:SetHeight(1)
    colour(under, 0.42, 0.33, 0.18, 1)
    f.back = corner(f, "<", "page", "Back")
    f.back:SetPoint("TOPLEFT", 9, -7)
    f.close = corner(f, "x", "close", "Close (Esc)")
    f.close:SetPoint("TOPRIGHT", -8, -7)
    f.title = UI.words(f)
    call(f.title, "SetWordWrap", false)
    call(f.title, "SetTextColor", 1, 0.82, 0)
    f.count = UI.words(f, "RIGHT")
    f.count:SetPoint("TOPRIGHT", -34, -11)
    f.count:SetWidth(84)
    call(f.count, "SetTextColor", 0.77, 0.71, 0.59)
    f.rows = {}
    for k = 1, ROWS do
        local y = -HEAD - 2 - (k - 1) * TALL
        -- A line: no back of its own but a thin rule under it and the shared light under the mouse; the one of now has a
        -- rail and a red back.
        local r, back = UI.button(f, "")
        r:SetPoint("TOPLEFT", 4, y)
        r:SetSize(WIDTH - 8, TALL - 1)
        r.back = back
        call(r.text, "SetJustifyH", "LEFT")
        r.value = UI.words(r, "RIGHT")
        r.value:SetPoint("RIGHT", -8, 0)
        r.value:SetWidth(VALUE)
        call(r.value, "SetWordWrap", false)
        r.rail = r:CreateTexture(nil, "ARTWORK")
        r.rail:SetPoint("TOPLEFT")
        r.rail:SetPoint("BOTTOMLEFT")
        r.rail:SetWidth(3)
        colour(r.rail, 0.77, 0.24, 0.2, 1)
        r.rule = r:CreateTexture(nil, "BORDER")
        r.rule:SetPoint("BOTTOMLEFT", 8, -1)
        r.rule:SetPoint("BOTTOMRIGHT", -8, -1)
        r.rule:SetHeight(1)
        colour(r.rule, 0.18, 0.14, 0.09, 1)
        -- The box: dark, a bronze edge, the tick in it when it is done.
        local c, box = UI.button(f, nil, "tick")
        c:SetPoint("TOPLEFT", 14, y - 7)
        c:SetSize(16, 16)
        call(c, "SetFrameLevel", (call(r, "GetFrameLevel") or 1) + 2)
        colour(box, 0.05, 0.04, 0.03, 1)
        UI.rim(c, true)
        local mark = c:CreateTexture(nil, "OVERLAY")
        mark:SetPoint("TOPLEFT", -2, 2)
        mark:SetPoint("BOTTOMRIGHT", 2, -2)
        mark:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\here")
        r.check, r.mark, f.rows[k] = c, mark, r
    end
    -- The foot: only there when a page is longer than the list. The wheel scrolls too.
    f.foot = {}
    local x = 10
    for _, b in ipairs({ { "Up", "scroll", -ROWS, 52, "The mouse wheel scrolls too." }, { "Down", "scroll", ROWS, 60, "The mouse wheel scrolls too." },
        { "Where I am", "page", "steps", 96, "Back to the task you are on." } }) do
        local e = UI.button(f, b[1], b[2], b[5], b[3])
        e:SetSize(b[4], 22)
        e:SetPoint("BOTTOMLEFT", x, 7)
        x = x + b[4] + 6
        f.foot[#f.foot + 1] = e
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

-- What stands at a line's right: on or off, a value, or that it opens a page.
local function value(it)
    local v = it[5]
    if v == true then return "|cff5dbf73On|r" end
    if v == false then return "|cffc4b496Off|r" end
    if type(v) == "string" then return "|cffe0b85a" .. v .. "|r" end
    if it[2] == "page" then return "|cffc4b496>|r" end
    return ""
end

-- Shows a page; without a name the open one again.
function M.page(name)
    local f, L = UI.list or make(), planner()
    local steps = (name or UI.open) == "steps"
    if name then
        UI.open, UI.offset = name, 0
        if steps and L then
            local _, at = L.at()
            UI.offset = (L.listPlace(at) or 1) - 4
        end
        anchor(f)
        f:Show()
        call(f, "Raise")
    end
    name = UI.open
    local list = not steps and pages[name]() or nil
    local n = list and #list or L and L.listCount() or 0
    UI.offset = math.max(0, math.min(UI.offset, n - ROWS))
    local to = math.min(ROWS, n - UI.offset)
    local got = steps and to > 0 and L.listRows(UI.offset + 1, UI.offset + to, {})
    if got and not got[to * 3 - 2] then to = 0 end -- the guide is being changed: drawn again when it is there
    -- The header: back to where the page came from, the title, how far down, and out.
    local up = PARENT[name]
    f.back.arg = up
    shown(f.back, up ~= nil)
    f.title:ClearAllPoints()
    f.title:SetPoint("TOPLEFT", up and 36 or 14, -11)
    f.title:SetWidth(WIDTH - (up and 36 or 14) - 122)
    f.title:SetText(steps and P.route() and P.route().title or TITLES[name])
    local scrolls = n > ROWS
    f.count:SetText(scrolls and ("%d-%d of %d"):format(UI.offset + 1, UI.offset + to, n) or "")
    for k = 1, ROWS do
        local r, tint = f.rows[k], COLOURS.can
        local c, st, right = r.check, nil, ""
        r.word, r.arg, r.tip, c.arg = nil, nil, nil, nil
        shown(r, k <= to)
        shown(c, k <= to and steps)
        if k <= to and steps then
            local t, x
            t, st, x = got[k * 3 - 2], got[k * 3 - 1], got[k * 3]
            local word = st == "later" and "level " .. x or STATES[st]
            local m = st == "blocked" and P.inner.meta(x)
            if m and m[3] then word = "needs " .. m[3] end
            r.text:SetText(short(t[T.TEXT], 72 - #word) .. (word ~= "" and "  " .. (WORDS[st] or "|cffc4b496") .. word .. "|r" or ""))
            r.word, r.arg, r.tip = "go", t, t
            c.arg = t
            shown(r.mark, st == "done")
            tint = COLOURS[st] or tint
        elseif k <= to then
            local it = list[UI.offset + k]
            right = value(it)
            r.text:SetText(short(it[1], right ~= "" and 60 or 76))
            r.word, r.arg, r.tip = it[2], it[3], it[4]
            -- A line that only says something (an empty page) is muted.
            if not (it[2] or it[4]) then tint = COLOURS.skipped end
        end
        r.value:SetText(right)
        local left = steps and 38 or 14
        r.text:ClearAllPoints()
        r.text:SetPoint("LEFT", left, 0)
        r.text:SetWidth(WIDTH - 8 - left - (right ~= "" and VALUE + 12 or 10))
        call(r.text, "SetTextColor", tint[1], tint[2], tint[3])
        colour(r.back, 0.3, 0.08, 0.07, st == "now" and 0.6 or 0)
        shown(r.rail, st == "now")
        shown(r.rule, k < to)
    end
    -- As high as what it lists: a short menu is a short window.
    for k, b in ipairs(f.foot) do shown(b, scrolls and (k < 3 or steps)) end
    f:SetHeight(HEAD + 2 + math.max(1, to) * TALL + (scrolls and FOOT or 6))
end

-- The lines of a page: { text, word, argument, tooltip, on or off or a value } each (Panel.lua writes the options and the menu with them).
function M.lines(name) return pages[name]() end

-- The tooltip of the minimap button, or of a task in the list.
function M.hint(t)
    if type(t) == "table" then return UI.plain(t[T.TEXT]) .. "\nClick: go there. The box: tick or untick it by hand." end
    local L = NS.Planner
    local t = L and UI.shown and L.current()
    return "ForeverGuide" .. (t and "\n" .. UI.plain(L.name(t)) or "") .. "\nLeft click: show or hide the guide\nRight click: menu\nDrag: move this button"
end
