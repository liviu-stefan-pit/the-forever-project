-- ForeverGuide window, what it says: kept as text (ViewText.lua, generated from this file: npm run addon:data), compiled
-- when something changed and let go in the next frame. So nothing here may keep state, and nothing outside may keep a
-- function of it. Every fact comes from Progress, the planner and the suggestions; here are only the words.

local NS = ForeverGuideNS
if NS.viewText and loadstring and not NS.compiling then return end

local UI, P, State, T = NS.UI, NS.Progress, NS.State, NS.Route.T
local call, floor, max = UI.call, math.floor, math.max
local M = {}
NS.UIView.UI = M

-- The text's red, green, blue, and the back's when the row stands out. The colours are the website's (docs/DESIGN.md):
-- parchment ink, muted, bronze, gold for names, tip blue.
local STYLES = {
    title = { 1, 0.82, 0 }, quest = { 1, 0.82, 0 }, line = { 0.77, 0.71, 0.59 }, text = { 0.95, 0.92, 0.84 }, small = { 0.77, 0.71, 0.59 },
    head = { 1, 0.82, 0 }, here = { 0.36, 1, 0.42 }, card = { 1, 0.91, 0.64 }, link = { 0.49, 0.7, 0.88 }, lead = { 0.49, 0.7, 0.88 },
    goal = { 0.95, 0.92, 0.84 }, button = { 0.95, 0.92, 0.84, 0.16, 0.11, 0.07 }, row = { 0.95, 0.92, 0.84 }, where = { 0.49, 0.7, 0.88 },
}

-- The cards rows are grouped in: back, edge and rail. now: the step, a row a task. step: unused now. tip: a note
-- of the route. alert: what the guide says or asks. here: what this person wants. side: behind you, later.
local CARDS = {
    now = { { 0.09, 0.065, 0.05, 0.94 }, { 0.42, 0.33, 0.18 }, { 0.77, 0.24, 0.2 } },
    step = { { 0.07, 0.055, 0.045, 0.88 }, { 0.3, 0.24, 0.14 }, { 0.42, 0.33, 0.18 } },
    tip = { { 0.05, 0.08, 0.11, 0.92 }, { 0.2, 0.32, 0.42 }, { 0.49, 0.7, 0.88 } },
    alert = { { 0.2, 0.06, 0.05, 0.94 }, { 0.6, 0.22, 0.18 }, { 0.88, 0.72, 0.35 } },
    here = { { 0.05, 0.12, 0.07, 0.92 }, { 0.2, 0.42, 0.26 }, { 0.36, 0.75, 0.45 } },
    side = { { 0.07, 0.055, 0.045, 0.88 }, { 0.3, 0.24, 0.14 }, { 0.88, 0.58, 0.23 } },
}
-- The pages of the list that change with the guide (List.lua).
local LIVE = { steps = true, behind = true, later = true, guides = true }
local PAD, INSET = 6, 12 -- air at the top and foot of a card, and how far in its rows begin

local function colour(t, r, g, b, a) (t.SetColorTexture or t.SetTexture)(t, r, g, b, a) end

-- How a row looks. word: a click does something.
local function style(r, style, word)
    local s = STYLES[style]
    call(r.text, "SetTextColor", s[1], s[2], s[3])
    call(r.text, "SetJustifyH", style == "button" and "CENTER" or "LEFT")
    call(r, "EnableMouse", word ~= nil or r.tip ~= nil)
    colour(r.back, s[4] or 0, s[5] or 0, s[6] or 0, s[4] and 0.95 or 0)
    -- Only a button has an edge; a row was one before, perhaps.
    UI.rim(r, style == "button")
    -- A heading as the game's objective tracker writes one: gold, a thin line under it.
    if style == "head" then
        if not r.rule then
            r.rule = r:CreateTexture(nil, "ARTWORK")
            r.rule:SetPoint("BOTTOMLEFT", 0, 0)
            r.rule:SetPoint("BOTTOMRIGHT", 0, 0)
            r.rule:SetHeight(1)
        end
        colour(r.rule, 0.88, 0.72, 0.35, 0.55)
        r.rule:Show()
    elseif r.rule then
        r.rule:Hide()
    end
    if style == "link" then
        if not UI.edit then UI.link() end
        local edit = UI.edit
        edit.url = P.handoffURL()
        edit:SetParent(r)
        edit:SetAllPoints(r)
        edit:SetText(edit.url)
        call(edit, "SetCursorPosition", 0)
        edit:Show()
        r.link = true
    elseif r.link then
        r.link = nil
        UI.edit:Hide()
    end
end

local function upper(s) return (s:gsub("^%l", string.upper)) end
-- Without the signs the game's font does not have, and the few words of the route that are notes of its makers.
local function plain(s)
    return (s:gsub("\226\134\146", ">"):gsub("\226\154\161%s*", "")
        :gsub(" and catalog verified:false", ""):gsub("Catalog has no role tips%. ", ""))
end
M.plain = plain

-- The step's number as the website has it, and how many steps the guide has there. nil: the route does not say.
local function numbered(route, id)
    if type(route.order) ~= "string" then return end
    local c = UI.numbered
    if not c or c.route ~= route or c.id ~= id then
        -- Without the guide's name before it, as the list has it; a step of another guide's name is there whole.
        local key, total, at = id, 0, nil
        if id:sub(1, #route.id + 1) == route.id .. ":" then key = id:sub(#route.id + 2) end
        for word in route.order:gmatch("[^,]+") do
            total = total + 1
            if word == key or word == id then at = total end
        end
        c = { route = route, id = id, n = at, total = total }
        UI.numbered = c
    end
    return c.n, c.total
end

local HERE = { "turnin", "Hand in here: ", "here", "accept", "Take here: ", "here", "later", "Later in the guide (now is fine too): ", "small",
    "other", "Not on the route: ", "small" }

-- The window's rows (see fill). title, step: the two lines of the header. places: { row, words, map, x, y } each, where
-- the yards go. from: another card starts at the top again.
local function view()
    local L = NS.Planner
    local items = { title = "ForeverGuide", step = "Horde 1-" .. (NS.data and NS.data.top or 50) }
    -- items.group: the card the rows added now go in (CARDS).
    local function add(text, style, word, arg, n, tip, g, sign) items[#items + 1] = { text, style or "text", word, arg, n, tip, g, sign, items.group } end
    local route, s = P.route(), State.suggestion()
    local t, held, why
    if L then t, held, why = L.current() end
    local coming = P.loading()
    local meta = NS.data.packs
    local trip = t and not State.off and L.trip() or nil
    items.group = "alert"
    local mark = NS.Marks and NS.Marks.set(not State.off and not held and t, route, add, trip)
    items.group = nil

    if UI.told then
        items.group = "alert"
        add(UI.told[1], "card")
        if UI.told[2] and L and L.change then add("Undo", "button", "undo") end
        items.group = nil
    end
    local away = NS.Loader.reloadFor
    if away then
        items.group = "alert"
        add((meta[away] and meta[away][1] or "That guide") .. " was put away to save memory. Reload the screen to open it.", "card")
        add("Reload", "button", "reload", nil, 2)
        add("Not now", "button", "noreload", nil, 2)
        items.group = nil
    end

    local function handoff()
        items.group = "now"
        add("Level " .. NS.data.top, "title")
        add("The route ends here. The website: click the line below, press Ctrl+C and paste it into your browser:")
        add("", "link")
        add("On the website, Sync (with the addon AdventureLog) ticks off what you have already done.", "small")
        add("Choose a guide to play here", "button", "page", "guides")
        items.group = nil
    end

    -- The suggestion: what it says, and what can be answered.
    if s and State.seen and not State.off then
        items.group = "alert"
        add(upper(plain(s.text):gsub(" %-> ", ": ")), "card")
        -- The arrival step itself is the card below.
        for _, line in ipairs(not (s.kind == "next" and t and s.task == t) and s.lines or {}) do add(plain(line)) end
        if s.url then add("", "link") end
        local moves = s.act and s.act.guide
        if s.kind == "first" or s.kind == "guess" then
            add("Follow this", "button", "yes", nil, moves and 3 or 2)
            if moves then add("Not now", "button", "no", nil, 3) end
            add("Choose another", "button", "page", "guides", moves and 3 or 2)
        elseif s.act then
            add("Yes", "button", "yes", nil, s.choose and 3 or 2)
            add("No", "button", "no", nil, s.choose and 3 or 2)
            if s.choose then add("Choose another", "button", "page", "guides", 3) end
        else
            add("OK", "button", "yes")
        end
        items.group = nil
    end
    items.group = "now"

    if State.off == "none" then
        add("No route yet", "title")
        add("ForeverGuide has a route for the Horde only. There is none for the Alliance yet.")
        return items
    elseif State.off then
        handoff()
        return items
    elseif not L then
        add("A part is missing", "title")
        add("ForeverGuide is not installed completely. Install it again.")
        return items
    end
    items.group = nil
    if not NS.char.tracker.known then
        items.group = "tip"
        add("Follow the arrow and do what is written here. It moves on by itself.", "card")
        add("Got it", "button", "known")
    end

    items.group = "alert"
    if NS.learned or NS.short or (NS.char.trained and NS.char.trained.next) then NS.Trainer.card(add, t) end
    items.group = nil

    local stops = 0
    if route then
        local G, shown, _, _, _, n = L.at()
        if G and shown and why ~= "catchup" then stops = n end
        items.title = route.title .. "  " .. meta[route.id][2] .. "-" .. meta[route.id][3]
        local steps, here, last = 0, nil, nil
        for _, row in ipairs(route.tasks) do
            if row[T.STEP] ~= last then steps, last = steps + 1, row[T.STEP] end
            if t and last == t[T.STEP] then here = steps end
        end
        -- The same number as on the website, so that the player finds the step there.
        local n, total = nil, nil
        if t then n, total = numbered(route, t[T.STEP]) end
        if n then here, steps = n, total end
        items.step = here and ("Step %d / %d"):format(here, steps) or steps .. " steps"
        items.done = here and steps > 0 and (here - 1) / steps or nil
    end

    items.group = "now"
    if not t then
        if coming then
            add("One moment", "title")
            add("Opening " .. meta[coming][1] .. ".")
        elseif not P.ready then
            add("One moment", "title")
            add("Reading your quests.")
        elseif P.isWaiting() then
            add(route.title .. " is done", "title")
            add("Reload the screen to open the next guide.")
            add("Reload", "button", "reload")
        elseif P.finished() then
            handoff()
        elseif route then
            add("Nothing left to do here", "title")
            add("What is left in " .. route.title .. " needs a quest you skipped. Catch up below, or go on.")
            add("Go on with the next guide", "button", "skip")
        elseif next(NS.Loader.inner.failed) then
            add("A guide is missing", "title")
            add("Its data is not in the addon. Reload the screen once. If that does not help, install ForeverGuide again.")
            add("Reload", "button", "reload")
        else
            add("Where did you start?", "title")
            add("Choose your starting zone, and the guide begins.")
            add("Choose", "button", "page", "zones")
        end
    else
        items.group = "here"
        local talk = L.talk()
        local any = not talk
        local said = {}
        for k = 1, talk and #HERE or 0, 3 do
            local list = {}
            -- Quests of the same name are said once.
            for _, name in ipairs(talk[HERE[k]]) do
                if not said[name] then list[#list + 1], said[name] = name, true end
            end
            if #list > 0 then
                any = true
                add(HERE[k + 1] .. table.concat(list, ", "), HERE[k + 2])
            end
        end
        if not any then add("The guide wants nothing here.", "small") end
        items.group = nil
        UI.body(items, add, t, held, trip, route, mark, stops)
    end

    items.group = "side"
    local cu = L.catchup()
    if cu then
        add("Catching up", "head")
        for k = 1, math.min(4, #cu) do add(UI.left(cu[k]), "row", "go", cu[k], nil, "Go there now.") end
        if #cu > 4 then add("+" .. #cu - 4 .. " more", "row", "page", "behind") end
        if t then add("Skip quest", "button", "skip", nil, 2) end
        add("Stop catching up", "button", "stop", nil, t and 2 or 1)
    elseif route then
        local rows, all = L.behind(3)
        if all > 0 then add("Behind you", "head") end
        for _, row in ipairs(rows) do add(UI.left(row), "row", "go", row, nil, "Go back for it, then for the rest you skipped.") end
        if all > #rows then add("+" .. all - #rows .. " older", "row", "page", "behind") end
    end
    local later = L.postponed()
    if later[1] then
        add("Later, at level " .. later[1].level .. ": " .. later[1].name .. (later[2] and " and " .. #later - 1 .. " more" or ""),
            "row", "page", "later", nil, "Too hard for you now. It comes back by itself. Click to see them, or to do one now.")
    end
    return items
end

-- Geometry ------------------------------------------------------------------------------------

-- Height of a text. A client that cannot tell: guessed, rather too high.
local function height(text, width)
    local h = NS.safe(text.GetStringHeight, text)
    if type(h) == "number" and h > 0 then return floor(h) + 1 end
    local lines = 0
    for line in ((text.said or "") .. "\n"):gmatch("(.-)\n") do
        line = line:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        lines = lines + max(1, floor((#line * 8 + width - 1) / width))
    end
    return lines * 16
end

local function say(text, words)
    text.said = words
    text:SetText(words)
end
M.say = say

-- The k-th (from 0) of n beside each other with 4 between them: where it starts and how wide it is. The last one ends
-- exactly at the width.
local function share(k, n, width)
    local x = floor(k * (width + 4) / n)
    return x, floor((k + 1) * (width + 4) / n) - 4 - x
end

-- Under each other; those with the same n share a line of n. Returns the height. A row: text, style, word, argument, n, tooltip,
-- counter, sign (the picture before a quest's name, or "in": only as far in as a name is).
local function fill(items, width)
    local pool, child, panels = UI.pool, UI.frame.child, UI.panels
    local y, column, tall, meters, used, gap = 0, 0, 0, 0, 0, 4
    local card, top
    -- Background 0% (the default): no backs at all, words on the screen as the game's own tracker. The cards still
    -- keep their rows together.
    local clear = UI.num(NS.db.opacity, 0, 1, 0) == 0
    if UI.meters[1] then UI.ungauge() end
    -- A card ends: its back goes under its rows, and there is air before the next.
    local function shut()
        if not card then return end
        if clear then
            y, card, gap = y - gap + PAD + 6, nil, 4
            return
        end
        used = used + 1
        local p, c = panels[used] or UI.panel(used), CARDS[card]
        y = y - gap + PAD
        p:ClearAllPoints()
        p:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -top)
        p:SetSize(width, y - top)
        colour(p.back, c[1][1], c[1][2], c[1][3], c[1][4])
        colour(p.rim, c[2][1], c[2][2], c[2][3], 1)
        colour(p.rail, c[3][1], c[3][2], c[3][3], 1)
        p:Show()
        y, card, gap = y + 6, nil, 4
    end
    for i = 1, #items do
        local it = items[i]
        local r, n, word = pool[i] or UI.row(), it[5] or 1, it[3]
        if column == 0 and it[9] ~= card then
            shut()
            if it[9] and CARDS[it[9]] then card, top, gap = it[9], y, 2 end
            if card then y = y + PAD end
        end
        local x, w = share(column, n, card and width - INSET - 6 or width)
        if card then x = x + INSET end
        local inner, sign = w - (word and 16 or 4), it[8]
        local tight = it[2] == "row" or it[2] == "quest" or it[2] == "small"
        r.word, r.arg, r.tip = word, it[4], it[6]
        style(r, it[2], word)
        if it[7] then
            meters = meters + 1
            inner = UI.gauge(r, it[7], meters, w, sign and 14 or 0)
        elseif sign then
            inner = w - 26
            r.text:ClearAllPoints()
            r.text:SetPoint("TOPLEFT", r, "TOPLEFT", 22, -2)
            r.inset = true
        elseif r.inset then
            r.inset = nil
            r.text:ClearAllPoints()
            r.text:SetPoint("CENTER")
        end
        if sign and sign ~= "in" then
            r.sign:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\" .. sign)
            r.sign:Show()
        else
            r.sign:Hide()
        end
        -- A little air over each quest, but not at the top of its card.
        if it[2] == "quest" and column == 0 and y > (card and top + PAD or 0) then y = y + 4 end
        r.text:SetWidth(inner)
        say(r.text, it[1])
        local h = it[2] == "link" and 26 or height(r.text, inner) + (it[7] and 10 or (it[2] == "button" or it[2] == "head") and 10 or word and not tight and 10 or 4)
        if it[2] == "quest" and h < 18 then h = 18 end
        tall = column == 0 and h or max(tall, h)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", child, "TOPLEFT", x, -y)
        r:SetSize(w, tall)
        for k = i - column, i - 1 do pool[k]:SetHeight(tall) end
        r:Show()
        column = column + 1
        if column == n or not items[i + 1] or (items[i + 1][5] or 1) ~= n then
            y, column = y + tall + gap, 0
        end
    end
    shut()
    for i = used + 1, #panels do panels[i]:Hide() end
    for i = #items + 1, #pool do
        local r = pool[i]
        r.word, r.arg, r.tip = nil, nil, nil
        r:Hide()
    end
    return y
end


function M.render()
    -- The change is there only after the planner has told.
    if NS.Planner and NS.Planner.change ~= UI.seen then UI.news() end
    local items, f, pool = view(), UI.frame, UI.pool
    local w, h = UI.size()
    say(f.title, items.title)
    say(f.step, items.step)
    -- How far into the guide: the bar at the header's foot.
    local done = items.done or 0
    f.done:SetWidth(math.max(1, floor((w - 22) * done + 0.5)));
    (done > 0 and f.done.Show or f.done.Hide)(f.done)
    -- Beside the title: Skip, List and the fold button.
    f.title:SetWidth(w - 112)
    f.step:SetWidth(w - 112)
    local top = height(f.title, w - 112) + height(f.step, w - 112) + 22
    f.head:SetHeight(top)
    -- Folded: the header alone. Else as high as what it says, and not higher than the player made it.
    local fold = NS.char.tracker.fold == true
    if fold then items, items.goals, items.places, items.from = { from = items.from }, nil, nil, items.from end
    say(f.fold.text, fold and "+" or "-")
    local content, most = fill(items, w - 20), h - top - 12
    if items.goals or UI.goals then UI.watch(items.goals) end
    local much = content > most
    local room = much and most - 20 or UI.sizing and most or max(20, content)
    f.child:SetSize(w - 20, max(1, content))
    f.body:SetPoint("TOPLEFT", 10, -top - 4)
    f.body:SetSize(w - 20, room)
    if not UI.sizing then f:SetHeight(fold and top + 2 or top + 12 + room + (much and 20 or 0)) end
    for _, b in ipairs(f.bar) do (fold and b.Hide or b.Show)(b) end;
    (fold and f.body.Hide or f.body.Show)(f.body);
    (much and not fold and f.more.Show or f.more.Hide)(f.more)
    if items.from ~= UI.from then UI.scroll, UI.from = 0, items.from end
    UI.far = max(0, content - room)
    UI.scrollBy(0)
    local spots = items.places
    for _, spot in ipairs(spots or {}) do
        spot[1] = pool[spot[1]]
        say(spot[1].text, spot[2])
    end
    -- (A client that cannot format shows no yards here; the arrow has them.)
    UI.spots = spots and spots[1] and spots[1][1].text.SetFormattedText and spots or nil
    if UI.spots then UI.moved(State.position()) end
    -- The list again only where it follows the guide: a menu stays as it is, and its code is not compiled for nothing.
    if LIVE[UI.open] then UI.page() end
end
