-- ForeverGuide window, the card of what is to be done: kept as text (CardText.lua, generated from this file: npm run
-- addon:data), compiled with View.lua and let go in the next frame. So nothing here may keep state.

local NS = ForeverGuideNS
if NS.cardText and loadstring and not NS.compiling then return end

local UI, P, T, State = NS.UI, NS.Progress, NS.Route.T, NS.State
local plain, call = UI.plain, UI.call
local M = {}
NS.UICard.UI = M

local GOLD, GREEN, BLUE, BRONZE, RED, MUTED = "|cffffd24a", "|cff5dff6a", "|cff7eb3e0", "|cffe0b85a", "|cfff2604f", "|cffc4b496"
-- The quest log's colours, brightened for a dark card as the website has them.
local HUES = { grey = "|cffa89d90", green = "|cff74d86e", yellow = "|cfff7d84e", orange = "|cfff7a05c", red = "|cfff2604f" }

-- Below this level a quest is grey for the character (the website's rule).
local function greyAt(level)
    if level <= 5 then return 0 end
    if level <= 39 then return level - math.floor(level / 10) - 5 end
    return level - math.floor(level / 5) - 1
end
-- A quest's colour for this character: red, orange, yellow, green or grey, as in the game's log.
local function hue(q)
    local level, me = type(q) == "table" and q[1], State.level()
    if type(level) ~= "number" or type(me) ~= "number" then return GOLD end
    local d = level - me
    return d >= 5 and HUES.red or d >= 3 and HUES.orange or d >= -2 and HUES.yellow or level > greyAt(me) and HUES.green or HUES.grey
end

-- Words before a monster's name that are not of it: "Kill Rotting Dead (5-6)".
local VERBS = { Kill = true, Slay = true, Loot = true, Fight = true, Avoid = true, Find = true, Collect = true, Gather = true, Hunt = true }

-- Words with the colours of the website: monsters with their levels red, quest names in their difficulty's colour,
-- coordinates blue. quests: the route's, names: the ids of the quests the words may name.
local function paint(s, quests, ids)
    s = s:gsub("([%a'%- ]+) (%(%d+%-?%d*%))", function(words, levels)
        local pre, name = "", words
        local cut = words:match("^.*%f[%a]%l[%a'%-]*%s+()")
        if cut then pre, name = words:sub(1, cut - 1), words:sub(cut) end
        local space, rest = name:match("^(%s*)(.*)$")
        pre, name = pre .. space, rest
        local first = name:match("^(%a+) ")
        if first and VERBS[first] then pre, name = pre .. first .. " ", name:sub(#first + 2) end
        if not name:find("^%u") then return nil end
        return pre .. RED .. name .. " " .. levels .. "|r"
    end)
    local names = {}
    for _, id in ipairs(ids or {}) do
        local q = quests[id]
        if q and q[3] then names[#names + 1] = q end
    end
    table.sort(names, function(a, b) return #a[3] > #b[3] end)
    local used = "|"
    for _, q in ipairs(names) do
        if not used:find("|" .. q[3] .. "|", 1, true) then
            used = used .. q[3] .. "|"
            -- Not in the name of the NPC, which has its colour.
            local head, rest = s:match("^(|c.-|r)(.*)$")
            s = (head or "") .. (rest or s):gsub(q[3]:gsub("%p", "%%%0"), hue(q) .. "%0|r", 1)
        end
    end
    return (s:gsub("%(%d[%d%.%-]*, ?%d[%d%.%-]*%)", BLUE .. "%0|r"))
end

-- The quests a task's actions are about.
local function idsOf(t)
    local out = {}
    for _, a in ipairs(t[T.ACTIONS]) do
        local id = a[1] == "I" and a[4] or a[1]:find("[ATC]") and a[2]
        if id then out[#out + 1] = id end
    end
    return out
end

-- A task's text with the colours of quests, people and coordinates.
local function coloured(t, quests, arrival)
    local s = plain(t[T.TEXT])
    local first = t[T.ACTIONS][1]
    if arrival then
        s = ("\n" .. s):gsub("\n(%u[%a ]+:)", "\n" .. BRONZE .. "%1|r"):sub(2)
    elseif first and (first[1] == "A" or first[1] == "T") then
        s = s:gsub("^([^%(:\n]+)", GREEN .. "%1|r", 1)
    end
    return paint(s, quests, idsOf(t))
end

-- "East hop, about 3 minutes (level ~6): Decrepit Darkhounds roam ..." is the way there and what to do. nil: no way.
local function lead(text)
    local head, rest = text:match("^([^:\n]+):%s+(.+)$")
    if head and #head <= 70 and not head:find("[%.!?] ") then return head, rest end
    return nil, text
end

-- Words cut in sentences, one a line: at most most of them, the rest with the last.
local function sentences(s, most)
    local out, from = {}, 1
    while #out < most - 1 do
        local stop = s:find("[%.!?] +%u", from)
        if not stop then break end
        out[#out + 1] = s:sub(from, stop)
        from = s:find("%u", stop + 1)
    end
    out[#out + 1] = s:sub(from)
    return out
end

-- What a heading says of the place: "Town stop 3, Deathknell (level ~3.4). Hand in, then take the quests for the next
-- trip:" is "Town stop 3, Deathknell (level ~3.4)". What to hand in and take is said by name, at each of its people.
local function place(heading)
    if not heading:find("^Town stop") then return heading end
    return heading:match("^(.-%))[%.:]") or heading:match("^(.-)[%.:]%s") or heading
end

-- The line with the website's address: to be selected and copied, not to be changed.
function M.link()
    local edit = CreateFrame("EditBox", nil, UI.frame)
    UI.edit = edit
    call(edit, "SetAutoFocus", false)
    UI.font(edit)
    local back = edit:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints();
    (back.SetColorTexture or back.SetTexture)(back, 0.15, 0.2, 0.26, 1)
    local all = function(e) call(e, "HighlightText") end
    edit:SetScript("OnTextChanged", function(e)
        if e:GetText() ~= e.url then e:SetText(e.url) end
    end)
    edit:SetScript("OnEscapePressed", function(e) e:ClearFocus() end)
    edit:SetScript("OnEditFocusGained", all)
    edit:SetScript("OnMouseUp", all)
end

-- A row of what was left behind.
function M.left(row)
    return plain(row.name) .. (row.abandoned and " (abandoned)" or row.back and " (fits you now)" or "") .. MUTED .. "  " .. row.steps
        .. (row.steps == 1 and " step" or " steps") .. (row.yards and ("  %d yd"):format(row.yards) or "")
        .. (row.minutes and ("  about %d min"):format(row.minutes) or "") .. (row.guide and "  in " .. row.guide or "") .. "|r"
end

-- A quest as the game's log writes it: "[5] Gordo's Task", in its difficulty's colour.
local function label(q)
    return hue(q) .. (type(q[1]) == "number" and "[" .. q[1] .. "] " or "") .. q[3] .. "|r"
end

-- What a task's words say beyond whom to talk to and which quests: "Novice Elreth (next to Sarvis, 30.9, 66.1): accept
-- The Damned. Come back at level 2." is "Next to Sarvis. Come back at level 2.", and its person. Words that do not
-- begin with a person stay whole.
local function beyond(text)
    local who, at, rest = text:match("^([^%(:\n]+) (%b()):%s*(.*)$")
    -- A person stands somewhere: "(next to Sarvis, 30.9, 66.1)". "East hop, about 3 minutes (level ~6):" is none.
    if not who or not at:find("%d+%.?%d*, ?%d+%.?%d*%)$") then return text end
    at = at:sub(2, -2):gsub(",?%s*%d+%.?%d*, ?%d+%.?%d*$", "")
    rest = rest:match("^[^\n]-%.%s+(.+)$") or rest:match("^[^\n]*\n(.+)$") or ""
    if at ~= "" then at = at:gsub("^%l", string.upper) .. (at:find("[%.!?]$") and "" or ".") end
    return at .. (at ~= "" and rest ~= "" and " " or "") .. rest, who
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
    local function small(v, cut, style)
        v = not arrival and say(v)
        if v and cut then v = place(v) end
        if v then add(v, style or "small") end
    end
    local learn = t[T.ACTIONS][1] and t[T.ACTIONS][1][1] == "L"
    local heading = head and head.heading
    local rows = trip or { { t = t, open = true } }
    local goals, seen = {}, {}
    items.places = {}
    -- Where it is, and how far: the yards are written when the player moves.
    local function where(x, lead, inset)
        if not (x[T.MAP] and x[T.X]) then return end
        card[x] = card[x] or NS.Arrow.place({ x[T.MAP], x[T.X], x[T.Y] })
        local place = lead .. card[x] .. (lead == BLUE and "|r" or "")
        -- Measured with the yards that come after it.
        add(place .. "  00000 yd", "where", nil, nil, nil, nil, nil, inset)
        items.places[#items.places + 1] = { #items, place, x[T.MAP], x[T.X], x[T.Y] }
    end
    items.group = "now"
    if held or arrival then
        -- A way to go, or what is done and waits: said in its words.
        add((held and "Done: " or "") .. (learn and "Train your abilities" or arrival and "Go to " .. route.title or card.name), "title")
        if held then add("Close the window or walk on, and the next task comes.", "here") end
        small(heading, true)
        add(coloured(t, quests, arrival), nil, mark, nil, nil, mark and NS.Marks.tip)
        where(t, BLUE)
    else
        -- As the game's quest log: a sign and the quest's name, under it what to do, one thing a line.
        small(heading, true, "lead")
        local function sub(text, style, word, arg, n, tip, g) add(text, style, word, arg, n, tip, g, "in") end
        local said, counted = {}, {}
        local function tipOf(x)
            local text = plain(x[T.TEXT])
            return (text ~= "" and text .. "\n" or "") .. "Shift-click: tick it by hand."
        end
        -- What is counted first, a quest's numbers together under its name; what is done on this trip stays, darker.
        UI.goalsOf(rows, quests, sub, goals, seen, function(q, m)
            counted[m.t] = true
            add(label(quests[q]), "quest", m.open and "entry" or nil, m.open and m.t or nil, nil, m.open and tipOf(m.t) or nil, nil, "q-todo")
        end)
        for _, m in ipairs(rows) do
            local x = m.t
            if m.open then
                local text = plain(x[T.TEXT])
                local more, who = beyond(text)
                local tip, from = tipOf(x), #items
                local function entry(name, sign) add(name, "quest", "entry", x, nil, tip, nil, sign) end
                for _, a in ipairs(x[T.ACTIONS]) do
                    local q = (a[1] == "T" or a[1] == "A") and quests[a[2]]
                    if q and q[3] then
                        entry(label(q), a[1] == "T" and "q-turnin" or "q-accept")
                        if who then sub((a[1] == "T" and "Turn in to " or "Accept from ") .. who, "line") end
                    end
                end
                local talks = #items > from
                -- What has no quest to be called after (a way, a trainer, things to buy): its own words are its name.
                if not talks and not counted[x] then
                    local first = x[T.ACTIONS][1]
                    entry(learn and x == t and "Train your abilities" or UI.plain(NS.Planner.name(x)), first and first[1]:find("[IX]") and "q-todo" or "q-go")
                end
                if not (talks and who) then more = text end
                if more ~= "" and not said[more] then
                    said[more] = true
                    -- The way there on a line of its own, then what to do, a sentence a line: no paragraph.
                    local way, rest = lead(more)
                    if way and not talks then sub(way, "lead") else rest = more end
                    for _, line in ipairs(sentences((rest:gsub("\n", " ")), 3)) do
                        sub(paint(line, quests, idsOf(x)), talks and "small" or "text", mark, nil, nil, mark and NS.Marks.tip)
                    end
                end
                if learn and x == t then sub("Open the training list and buy what you want to use. Looking is enough: this ticks when you close it.", "small") end
                where(x, many and x == t and GOLD .. "Arrow: |r" or "", "in")
            end
        end
    end
    items.group = "tip"
    if trip and trip.also[1] then
        add("Also here, for later", "head")
        UI.goalsOf(trip.also, quests, add, goals, seen, true)
    end
    items.goals = goals[1] and goals or nil
    -- The route's notes ("from now on keep every ...") only when the player wants them (Options: Route tips).
    if NS.db.tips == true then small(head and head.notes, nil, "text") end
    items.group = "step"
    -- What else the step asks for, in its order: the site shows a step as one card, and so does this.
    local G, shown, first, last = NS.Planner.at()
    if G and shown and not held and not arrival and G.tasks[shown][T.STEP] == t[T.STEP] then
        local on, more = {}, 0
        for _, m in ipairs(rows) do on[m.t] = true end
        for i = first, last do
            local x, st = NS.Planner.row(i)
            if x and not on[x] and (st == "can" or st == "open" or st == "blocked" or st == "later") and x[T.ACTIONS][1] then
                more = more + 1
                if more == 1 then add("Next in this step", "head") end
                if more <= 5 then
                    local line, sign = M.brief(x, quests, st)
                    add(more .. ". " .. line, "row", "go", x, nil, plain(x[T.TEXT]) .. "\nClick: do this one now.", nil, sign)
                end
            end
        end
        if more > 5 then add("+" .. more - 5 .. " more", "row", "page", "steps") end
    end
    if many then
        if trip.others > 0 then
            add(trip.others .. (trip.others == 1 and " more place" or " more places") .. " in this step can be done now.", "small", "page", "steps")
        end
    elseif stops > 1 and not held then
        add("Nearest first: " .. stops .. " places in this step are open now.", "small", "page", "steps")
    end
    items.group = nil
end

local VERB = { A = "Take ", T = "Hand in ", C = "" }
-- A task of the step in a line: what it is about (its quests by name and colour, or its own first words), and where.
-- st: the planner's word for it. Returns the line and the sign before it.
function M.brief(x, quests, st)
    local acts = x[T.ACTIONS]
    local text = plain(x[T.TEXT]):match("^[^\n]*")
    local note = st == "blocked" and MUTED .. "  needs a quest first|r" or st == "later" and MUTED .. "  later|r" or ""
    if acts[1][1] == "L" then return "Train your abilities" .. note, "q-go" end
    local names, sign, verb, seen = {}, nil, nil, {}
    for _, a in ipairs(acts) do
        local id = a[1] == "I" and a[4] or a[1]:find("[ATC]") and a[2]
        local q = id and quests[id]
        if q and q[3] and not seen[id] then
            seen[id] = true
            names[#names + 1] = hue(q) .. q[3] .. "|r"
            sign = sign or (a[1] == "T" and "q-turnin" or a[1] == "A" and "q-accept" or "q-todo")
            verb = verb or VERB[a[1]] or ""
        end
    end
    local _, who = beyond(text)
    local where = who or lead(text)
    if names[1] then
        return verb .. table.concat(names, ", ") .. (where and MUTED .. "  " .. where .. "|r" or "") .. note, sign
    end
    local _, body = lead(text)
    local line = sentences(body, 2)[1]
    if #line > 70 then line = (line:sub(1, 70):match("^(.+) ") or line:sub(1, 70)) .. "..." end
    return paint(line, quests, idsOf(x)) .. note, acts[1][1]:find("[IX]") and "q-todo" or "q-go"
end
