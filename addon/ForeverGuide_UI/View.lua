-- ForeverGuide window, what it says: kept as text (ViewText.lua, generated from this file: npm run addon:data), compiled
-- when something changed and let go in the next frame. So nothing here may keep state, and nothing outside may keep a
-- function of it. Every fact comes from Progress, the planner and the suggestions; here are only the words.

local NS = ForeverGuideNS
if NS.viewText and loadstring and not NS.compiling then return end

local UI, P, State, T = NS.UI, NS.Progress, NS.State, NS.Route.T
local call, floor, max = UI.call, math.floor, math.max
local M = {}
NS.UIView.UI = M

local GOLD, GREEN, BLUE, MUTED, BRONZE = "|cffffd24a", "|cff5dff6a", "|cff7eb3e0", "|cffc4b496", "|cffe0b85a"

-- The text's red, green, blue, and the back's when the row stands out.
local STYLES = {
    title = { 1, 0.91, 0.64 }, text = { 0.95, 0.92, 0.84 }, small = { 0.77, 0.71, 0.59 }, head = { 0.88, 0.72, 0.35 },
    here = { 0.36, 1, 0.42, 0.08, 0.2, 0.1 }, card = { 1, 0.91, 0.64, 0.3, 0.07, 0.07 }, link = { 0.49, 0.7, 0.88 },
    button = { 0.95, 0.92, 0.84, 0.24, 0.16, 0.06 }, row = { 0.95, 0.92, 0.84, 0.15, 0.11, 0.08 },
}

local function colour(t, r, g, b, a) (t.SetColorTexture or t.SetTexture)(t, r, g, b, a) end

-- The line with the website's address: to be selected and copied, not to be changed.
local function link()
    local edit = CreateFrame("EditBox", nil, UI.frame)
    UI.edit = edit
    call(edit, "SetAutoFocus", false)
    UI.font(edit)
    local back = edit:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()
    colour(back, 0.15, 0.2, 0.26, 1)
    local all = function(e) call(e, "HighlightText") end
    edit:SetScript("OnTextChanged", function(e)
        if e:GetText() ~= e.url then e:SetText(e.url) end
    end)
    edit:SetScript("OnEscapePressed", function(e) e:ClearFocus() end)
    edit:SetScript("OnEditFocusGained", all)
    edit:SetScript("OnMouseUp", all)
end

-- How a row looks. word: a click does something.
local function style(r, style, word)
    local s = STYLES[style]
    call(r.text, "SetTextColor", s[1], s[2], s[3])
    call(r.text, "SetJustifyH", style == "button" and "CENTER" or "LEFT")
    call(r, "EnableMouse", word ~= nil or r.tip ~= nil)
    colour(r.back, s[4] or 0, s[5] or 0, s[6] or 0, s[4] and 0.95 or 0)
    if style == "link" then
        if not UI.edit then link() end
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

-- A task's text with the colours of quests, people and coordinates.
local function coloured(t, quests, arrival)
    local s, names = plain(t[T.TEXT]), {}
    local first = t[T.ACTIONS][1]
    if arrival then
        s = ("\n" .. s):gsub("\n(%u[%a ]+:)", "\n" .. BRONZE .. "%1|r"):sub(2)
    elseif first and (first[1] == "A" or first[1] == "T") then
        s = s:gsub("^([^%(:\n]+)", GREEN .. "%1|r", 1)
    end
    for _, a in ipairs(t[T.ACTIONS]) do
        local m = quests[a[1] == "I" and a[4] or a[1]:find("[ATC]") and a[2] or 0]
        if m and m[3] then names[#names + 1] = m[3] end
    end
    table.sort(names, function(a, b) return #a > #b end)
    local used = "|"
    for _, name in ipairs(names) do
        if not used:find(name, 1, true) then
            used = used .. name .. "|"
            -- Not in the name of the NPC, which has its colour.
            local head, rest = s:match("^(|c.-|r)(.*)$")
            s = (head or "") .. (rest or s):gsub(name:gsub("%p", "%%%0"), GOLD .. "%0|r")
        end
    end
    return (s:gsub("%(%d+%.?%d*, ?%d+%.?%d*%)", BLUE .. "%0|r"))
end

-- A row of what was left behind.
function M.left(row)
    return plain(row.name) .. (row.abandoned and " (abandoned)" or row.back and " (fits you now)" or "") .. MUTED .. "  " .. row.steps
        .. (row.steps == 1 and " step" or " steps") .. (row.yards and ("  %d yd"):format(row.yards) or "")
        .. (row.minutes and ("  about %d min"):format(row.minutes) or "") .. (row.guide and "  in " .. row.guide or "") .. "|r"
end

local HERE = { "turnin", "Hand in here: ", "here", "accept", "Take here: ", "here", "later", "Later in the guide (now is fine too): ", "small",
    "other", "Not on the route: ", "small" }

-- The window's rows (see fill). title, step: the two lines of the header. place: { row, words, map, x, y }, where the
-- yards go. from: another task starts at the top again.
local function view()
    local L = NS.Planner
    local items = { title = "ForeverGuide", step = "Horde 1-" .. (NS.data and NS.data.top or 50) }
    local function add(text, style, word, arg, n, tip) items[#items + 1] = { text, style or "text", word, arg, n, tip } end
    local route, s = P.route(), State.suggestion()
    local t, held, why
    if L then t, held, why = L.current() end
    local coming, fight = P.loading()
    if fight then t = nil end -- what is shown belongs to the guide before
    local meta = NS.data.packs

    if UI.told then
        add(UI.told[1], "card")
        if UI.told[2] and L and L.change then add("Undo", "button", "undo") end
    end
    local away = NS.Loader.reloadFor
    if away then
        add((meta[away] and meta[away][1] or "That guide") .. " was put away to save memory. Reload the screen to open it.", "card")
        add("Reload", "button", "reload", nil, 2)
        add("Not now", "button", "noreload", nil, 2)
    end

    local function handoff()
        add("Levels " .. NS.data.top .. " and up", "title")
        add("The route from level " .. NS.data.top .. " on is on the website for now. Click the line below, press Ctrl+C and paste it into your browser:")
        add("", "link")
        add("On the website, Sync (with the addon AdventureLog) ticks off what you have already done.", "small")
        add("Choose a guide to play here", "button", "page", "guides")
    end

    -- The suggestion: what it says, and what can be answered.
    if s and State.seen and not State.off then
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
    end

    if State.off == "none" then
        add("No route yet", "title")
        add("ForeverGuide has a route for the Horde only. There is none for the Alliance yet.")
        return items
    elseif State.off then
        handoff()
        return items
    elseif not L then
        add("A part is missing", "title")
        add("ForeverGuide is not installed completely. Install it again, or tick every ForeverGuide line in the AddOns list of the character screen.")
        return items
    end
    if not NS.char.tracker.known then
        add("Follow the arrow and do what is written here. It moves on by itself.", "card")
        add("Got it", "button", "known")
    end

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
        items.step = here and ("Step %d / %d"):format(here, steps) or steps .. " steps"
    end

    if not t then
        if coming then
            add("One moment", "title")
            add(fight and meta[coming][1] .. " opens when the fight is over." or "Opening " .. meta[coming][1] .. ".")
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
            add("Its part of ForeverGuide could not be opened. Reload the screen once. If that does not help, install ForeverGuide again.")
            add("Reload", "button", "reload")
        else
            add("Where did you start?", "title")
            add("Choose your starting zone, and the guide begins.")
            add("Choose", "button", "page", "zones")
        end
    else
        local head = route and route.steps[t[T.STEP]]
        local arrival = NS.Route.flag(head, "A")
        items.from = t[T.STEP] .. t[T.IDX]
        -- Kept while the task is shown: both are in code that would have to be compiled.
        local card = UI.card
        if not card or card[1] ~= t then
            card = { t, L.name(t), t[T.MAP] and t[T.X] and NS.Arrow.place({ t[T.MAP], t[T.X], t[T.Y] }) }
            UI.card = card
        end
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
        add((held and "Done: " or "") .. (arrival and "Go to " .. route.title or plain(card[2])), "title")
        if held then add("Close the window or walk on, and the next task comes.", "here") end
        local function headText(v)
            if type(v) == "table" then v = NS.Route.text(v, NS.Route.character()) end
            if v and not arrival then add(plain(v), "small") end
        end
        headText(head and head.heading)
        add(coloured(t, route and route.quests or {}, arrival))
        if t[T.MAP] and t[T.X] then
            local words = BLUE .. card[3] .. "|r"
            -- Measured with the yards that come after it.
            add(words .. "  00000 yd", "small")
            items.place = { #items, words, t[T.MAP], t[T.X], t[T.Y] }
        end
        headText(head and head.notes)
        if stops > 1 and not held then add(stops .. " places can be done now, this is the nearest.", "small", "page", "steps") end
    end

    local cu = L.catchup()
    if cu then
        add("Catching up", "head")
        for k = 1, math.min(4, #cu) do add(M.left(cu[k]), "row", "go", cu[k], nil, "Go there now.") end
        if #cu > 4 then add("+" .. #cu - 4 .. " more", "row", "page", "behind") end
        if t then add("Skip quest", "button", "skip", nil, 2) end
        add("Stop catching up", "button", "stop", nil, t and 2 or 1)
    elseif route then
        local rows, all = L.behind(3)
        if all > 0 then add("Behind you", "head") end
        for _, row in ipairs(rows) do add(M.left(row), "row", "go", row, nil, "Go back for it, then for the rest you skipped.") end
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

-- Under each other; those with the same n share a line of n. Returns the height. A row: text, style, word, argument, n, tooltip.
local function fill(items, width)
    local pool, child = UI.pool, UI.frame.child
    local y, column, tall = 0, 0, 0
    for i = 1, #items do
        local it = items[i]
        local r, n, word = pool[i] or UI.row(), it[5] or 1, it[3]
        local x, w = share(column, n, width)
        local inner = w - (word and 16 or 4)
        r.word, r.arg, r.tip = word, it[4], it[6]
        style(r, it[2], word)
        r.text:SetWidth(inner)
        say(r.text, it[1])
        local h = it[2] == "link" and 26 or height(r.text, inner) + (word and 10 or 4)
        tall = column == 0 and h or max(tall, h)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", child, "TOPLEFT", x, -y)
        r:SetSize(w, tall)
        for k = i - column, i - 1 do pool[k]:SetHeight(tall) end
        r:Show()
        column = column + 1
        if column == n or not items[i + 1] or (items[i + 1][5] or 1) ~= n then
            y, column = y + tall + 4, 0
        end
    end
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
    f.title:SetWidth(w - 50)
    f.step:SetWidth(w - 50)
    local top = height(f.title, w - 50) + height(f.step, w - 50) + 14
    f.head:SetHeight(top)
    for k, b in ipairs(f.bar) do
        local x, wide = share(k - 1, 5, w - 20)
        b:SetPoint("BOTTOMLEFT", 10 + x, 8)
        b:SetSize(wide, 24)
    end
    local content, room = fill(items, w - 20), h - top - 44
    local much = content > room
    if much then room = room - 20 end
    f.child:SetSize(w - 20, max(1, content))
    f.body:SetPoint("TOPLEFT", 10, -top - 4)
    f.body:SetSize(w - 20, room);
    (much and f.more.Show or f.more.Hide)(f.more)
    if items.from ~= UI.from then UI.scroll, UI.from = 0, items.from end
    UI.far = max(0, content - room)
    UI.scrollBy(0)
    local spot = items.place
    UI.spot = spot
    if spot then
        spot[1] = pool[spot[1]]
        say(spot[1].text, spot[2])
        -- (A client that cannot format shows no yards here; the arrow has them.)
        if spot[1].text.SetFormattedText then UI.moved(State.position()) else UI.spot = nil end
    end
    if UI.open then UI.page() end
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
        if change then M.toast(change.travel and "Skipped." or WORDS[change.kind] or "Done.", true) end
    end
    if what == "later" then
        M.toast(name .. " is too hard for you now. It comes back later.")
    elseif what == "back" then
        M.toast(name .. " fits your level now. It waits under Behind you.")
    elseif what == "caughtup" then
        M.toast("All caught up. Back on the route.")
    end
end
