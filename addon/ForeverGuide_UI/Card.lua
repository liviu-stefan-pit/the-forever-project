-- ForeverGuide window, the card of what is to be done: kept as text (CardText.lua, generated from this file: npm run
-- addon:data), compiled with View.lua and let go in the next frame. So nothing here may keep state.

local NS = ForeverGuideNS
if NS.cardText and loadstring and not NS.compiling then return end

local UI, P, T = NS.UI, NS.Progress, NS.Route.T
local plain = UI.plain
local M = {}
NS.UICard.UI = M

local GOLD, GREEN, BLUE, BRONZE = "|cffffd24a", "|cff5dff6a", "|cff7eb3e0", "|cffe0b85a"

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

-- A heading short enough for a title, and whether something of it is missing.
local function short(heading)
    local s = heading:gsub("%s*%b()", ""):gsub("[%s:%.]+$", "")
    if #s > 48 then
        local cut = s:sub(1, 49)
        s = cut:match("^(.+), ") or cut:match("^(.+) ") or s
    end
    return s, #s < #(heading:gsub("[%s:%.]+$", ""))
end

-- What a heading says of the place: "Town stop 3, Deathknell (level ~3.4). Hand in, then take the quests for the next
-- trip:" is "Town stop 3, Deathknell (level ~3.4)". What to hand in and take is said by name, at each of its people.
local function place(heading)
    if not heading:find("^Town stop") then return heading end
    return heading:match("^(.-%))[%.:]") or heading:match("^(.-)[%.:]%s") or heading
end

-- The quests a task hands in and takes that its words do not name ("accept the next part"): by name.
local function unnamed(t, quests, add)
    local text = t[T.TEXT]:lower()
    for _, verb in ipairs({ "T", "A" }) do
        local names = {}
        for _, a in ipairs(t[T.ACTIONS]) do
            local m = a[1] == verb and quests[a[2]]
            if m and m[3] and not text:find(m[3]:lower(), 1, true) then names[#names + 1] = GOLD .. m[3] .. "|r" end
        end
        if names[1] then add((verb == "T" and "Turn in: " or "Accept: ") .. table.concat(names, ", ")) end
    end
end

-- trip: what else is done in one go (the planner's). mark: what a click on the text does. stops: how many tasks can
-- be done now.
function M.body(items, add, t, held, trip, route, mark, stops)
    local head = route and route.steps[t[T.STEP]]
    local quests = route and route.quests or {}
    local arrival = NS.Route.flag(head, "A")
    local many = trip and #trip > 1
    items.from = trip and trip.id or t[T.STEP] .. "#" .. t[T.IDX]
    -- Kept while the card is shown: both are in code that would have to be compiled.
    local card = UI.card
    if not card or card.id ~= items.from or card.route ~= route or (not many and card.task ~= t) then
        card = { id = items.from, route = route, task = t, name = UI.plain(NS.Planner.name(t)) }
        UI.card = card
    end
    local function say(v)
        if type(v) == "table" then v = NS.Route.text(v, NS.Route.character()) end
        return v and plain(v)
    end
    local function small(v, cut)
        v = not arrival and say(v)
        if v and cut then v = place(v) end
        if v then add(v, "small") end
    end
    local learn = t[T.ACTIONS][1] and t[T.ACTIONS][1][1] == "L"
    local heading, title, cut = head and head.heading, nil, true
    if many then
        local words = say(heading)
        if words and words ~= "" then title, cut = short(words) else title = #trip .. " things to do here" end
    else
        title = (held and "Done: " or "") .. (learn and "Train your abilities" or arrival and "Go to " .. route.title or card.name)
    end
    add(title, "title")
    if held then add("Close the window or walk on, and the next task comes.", "here") end
    local rows = trip or { { t = t, open = true } }
    local goals, seen = {}, {}
    if not held and not arrival then UI.goalsOf(rows, quests, add, goals, seen) end
    local counted = goals[1]
    if trip and trip.also[1] then
        add("Also here, for later", "head")
        UI.goalsOf(trip.also, quests, add, goals, seen, true)
    end
    items.goals = goals[1] and goals or nil
    if cut then small(heading, true) end
    items.places = {}
    local said = {}
    for _, m in ipairs(rows) do
        local x = m.t
        if m.open then
            -- Where it counts, the paragraph says how and where: it steps back behind the numbers.
            local words = coloured(x, quests, arrival)
            if not said[words] then
                add(words, counted and "small" or nil, mark, nil, nil, mark and NS.Marks.tip)
                unnamed(x, quests, add)
            end
            said[words] = true
            if learn then add("Open the training list and buy what you want to use. Looking is enough: this ticks when you close it.") end
            if x[T.MAP] and x[T.X] then
                card[x] = card[x] or NS.Arrow.place({ x[T.MAP], x[T.X], x[T.Y] })
                local place = (many and x == t and GOLD .. "Arrow: |r" or "") .. BLUE .. card[x] .. "|r"
                -- Measured with the yards that come after it.
                add(place .. "  00000 yd", "small")
                items.places[#items.places + 1] = { #items, place, x[T.MAP], x[T.X], x[T.Y] }
            end
        end
    end
    small(head and head.notes)
    -- What else the step asks for, in its order: the site shows a step as one card, and so does this.
    local G, shown, first, last = NS.Planner.at()
    if G and shown and not held and not arrival and G.tasks[shown][T.STEP] == t[T.STEP] then
        local on, more = {}, 0
        for _, m in ipairs(rows) do on[m.t] = true end
        for i = first, last do
            local x, st = NS.Planner.row(i)
            if x and not on[x] and (st == "can" or st == "open" or st == "blocked" or st == "later") and x[T.ACTIONS][1] then
                more = more + 1
                if more == 1 then add("Then, in this step", "head") end
                if more <= 5 then
                    local line = x[T.ACTIONS][1][1] == "L" and "Train your abilities" or plain(x[T.TEXT]):match("^[^\n]*")
                    if #line > 96 then line = line:sub(1, 96):match("^(.+) ") .. " ..." end
                    add(line, "row", "go", x, nil, "Do this one now.")
                end
            end
        end
        if more > 5 then add("+" .. more - 5 .. " more", "row", "page", "steps") end
    end
    if many then
        if trip.others > 0 then
            add(trip.others .. (trip.others == 1 and " more place" or " more places") .. " can be done now.", "small", "page", "steps")
        end
    elseif stops > 1 and not held then
        add(stops .. " places can be done now, this is the nearest.", "small", "page", "steps")
    end
end
