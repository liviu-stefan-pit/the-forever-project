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

-- What a task's words say beyond whom to talk to and which quests (only the person is used now): "Novice Elreth (next to Sarvis, 30.9, 66.1): accept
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

-- Does the line name it, as a whole: "Cactus" is not named by "Cactus Apples".
local function names(line, name)
    local a, b = line:find(name, 1, true)
    return a and not line:sub(a - 1, a - 1):find("%a") and not line:sub(b + 1, b + 1):find("%a")
end

-- Does the sentence say only which quests to take or hand in? The rows say that already.
local function bare(s, own)
    local low = s:lower()
    if not (low:find("accept", 1, true) or low:find("turn in", 1, true)) then return false end
    for _, name in ipairs(own) do s = s:gsub(name:gsub("%p", "%%%0"), "") end
    return s:lower():gsub("turn in", ""):gsub("%f[%a]accept%f[%A]", ""):gsub("%f[%a]and%f[%A]", ""):gsub("%f[%a]then%f[%A]", "")
        :gsub("[%p%s]", "") == ""
end

-- What a task's words say beyond its rows, a line of the website a line: where to stay, what to pick up on the way for a
-- later quest, when to leave. "Novice Elreth (next to Sarvis, 30.9, 66.1): accept The Damned. Come back at level 2." is
-- "Come back at level 2.". ids: the quests the lines name, the task's own first. others: those that are not the task's.
local function more(x, quests)
    local text = plain(x[T.TEXT])
    local who, at, rest = text:match("^([^%(:\n]+) (%b()):%s*(.*)$")
    if who and at:find("%d+%.?%d*, ?%d+%.?%d*%)$") then text = rest end
    local ids, own, mine = idsOf(x), {}, {}
    for _, id in ipairs(ids) do
        mine[id] = true
        if quests[id] and quests[id][3] then own[#own + 1] = quests[id][3] end
    end
    table.sort(own, function(a, b) return #a > #b end)
    local out = { ids = ids, others = {} }
    for line in (text .. "\n"):gmatch("(.-)\n") do
        local kept, from = {}, 1
        while from <= #line do
            local a, b = line:find("[%.!?]%s+", from)
            local s = line:sub(from, a or #line)
            if not bare(s, own) then kept[#kept + 1] = s end
            from = (b or #line) + 1
        end
        if kept[1] then out[#out + 1] = table.concat(kept, " "):gsub("^%l", string.upper) end
    end
    local all = table.concat(out, "\n")
    for id, q in pairs(all ~= "" and quests or {}) do
        if not mine[id] and type(q[3]) == "string" and #q[3] > 3 and names(all, q[3]) then
            out.others[#out.others + 1] = id
            ids[#ids + 1] = id
        end
    end
    table.sort(out.others)
    return out
end

-- What is done without a quest, in two or three words as the website's check boxes.
local CHORES = { L = "Train spells", H = "Set your hearthstone", S = "Use your hearthstone", F = "Get the flight path" }

-- The tips and elites of the route's steps, without what the window does not show: { [step] = { tips, elite } }.
local function told(route)
    if route.told == nil then
        local build, out = NS.notes[route.id], false
        if build then
            out = {}
            for id, n in pairs(build()) do
                if n.tips or n.elite then out[id] = { n.tips or {}, n.elite or {} } end
            end
        end
        route.told = out
    end
    return route.told or nil
end

-- Is the tip for this character? Those for a role or for dungeon runs are the website's.
local function mine(tip, class)
    if tip.roles or tip.dungeons or tip.kind == "profession" then return false end
    if not tip.classes then return true end
    for _, c in ipairs(tip.classes) do
        if c == class then return true end
    end
    return false
end

-- trip: what else is done in one go (the planner's). mark: what a click on the place does. stops: how many tasks can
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
    local goals, seen, hints = {}, {}, {}
    items.places = {}
    -- Where it is, and how far: the yards are written when the player moves.
    local function where(x, lead, inset, word)
        if not (x[T.MAP] and x[T.X]) then return end
        card[x] = card[x] or NS.Arrow.place({ x[T.MAP], x[T.X], x[T.Y] })
        local place = lead .. card[x] .. (lead == BLUE and "|r" or "")
        -- Measured with the yards that come after it.
        add(place .. "  00000 yd", "where", word, nil, nil, word and NS.Marks.tip, nil, inset)
        items.places[#items.places + 1] = { #items, place, x[T.MAP], x[T.X], x[T.Y] }
    end
    items.group = "now"
    if held or arrival then
        -- A way to go, or what is done and waits: said in its words.
        add((held and "Done: " or "") .. (learn and CHORES.L or arrival and "Go to " .. route.title or card.name), "title")
        if held then add("Close the window or walk on, and the next task comes.", "here") end
        small(heading, true)
        add(coloured(t, quests, arrival), nil, mark, nil, nil, mark and NS.Marks.tip)
        where(t, BLUE)
    else
        -- The website's step, much shorter: a line an action, with its sign, the quest's name and, small, who has it.
        -- Under them what the route says beyond that, so that nothing of the website's step is missing. The route's
        -- whole sentence is what the row says when the mouse is over it.
        small(heading, true, "lead")
        local function sub(text, style, word, arg, n, tip, g) add(text, style, word, arg, n, tip, g, "in") end
        -- Every task of the step, in the route's order: what is done stays, darker.
        local list, on, all = card.list, {}, {}
        if not list or card.step ~= t[T.STEP] then
            list = {}
            for _, x in ipairs(route and route.tasks or {}) do
                if x[T.STEP] == t[T.STEP] then list[#list + 1] = x end
            end
            card.list, card.step = list, t[T.STEP]
        end
        for _, m in ipairs(rows) do on[m.t] = m end
        for _, x in ipairs(list) do
            local m = on[x]
            if m then
                on[x] = nil
            else
                local st = P.status(x)
                m = st ~= "na" and { t = x, open = st == "open" }
            end
            if m then all[#all + 1] = m end
        end
        -- What the walk does of another step.
        for _, m in ipairs(rows) do
            if on[m.t] then all[#all + 1] = m end
        end
        local named, said = {}, {}
        card.more = card.more or {}
        for _, m in ipairs(all) do
            local x, open = m.t, m.open
            local text = plain(x[T.TEXT])
            local _, who = beyond(text)
            local tip = open and (text ~= "" and text .. "\n" or "")
                .. (x[T.ACTIONS][1] and x[T.ACTIONS][1][1] == "L" and "Open the training list: this ticks when you close it.\n" or "") .. "Shift-click: tick it by hand." or nil
            local from = #items
            local function row(name, sign)
                if not open then name = MUTED .. name:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") .. "|r  " .. GREEN .. "Done|r" end
                add(name, "quest", open and "entry" or nil, open and x or nil, nil, tip, nil, sign)
            end
            local chore
            for _, a in ipairs(x[T.ACTIONS]) do
                local q = (a[1] == "T" or a[1] == "A") and quests[a[2]]
                if q and q[3] then
                    row(label(q) .. (who and MUTED .. "  " .. who .. "|r" or ""), a[1] == "T" and "q-turnin" or "q-accept")
                end
                chore = chore or CHORES[a[1]]
            end
            if chore then row(chore .. (who and from == #items and MUTED .. "  " .. who .. "|r" or ""), "box") end
            -- What is counted: the quest's name, under it its numbers. A quest named before, with nothing new to count,
            -- is not said twice.
            local at
            UI.goalsOf({ m }, quests, sub, goals, seen, function(q)
                at = #items + 1
                row(label(quests[q] or { nil, nil, tostring(q) }), "q-todo")
                if named[q] then at = -at end
                named[q] = true
            end)
            if at and at < 0 and #items == -at then items[#items] = nil end
            -- What has no quest to be called after (a way, things to buy): its own first words are its name.
            if #items == from then
                local first = x[T.ACTIONS][1]
                row(UI.plain(NS.Planner.name(x)), first and first[1]:find("[IX]") and "q-todo" or "q-go")
            end
            if x == t then where(x, "", "in", mark) end
            for _, id in ipairs(idsOf(x)) do named[id] = true end
            -- "Train your level 2 spells." is the row itself.
            if open and not (x[T.ACTIONS][1] and x[T.ACTIONS][1][1] == "L") then
                local lines = card.more[x] or more(x, quests)
                card.more[x] = lines
                for _, line in ipairs(lines) do
                    -- Tasks of one sentence say it once.
                    if not said[line] then
                        said[line] = true
                        sub(paint(line, quests, lines.ids), "text")
                        for _, q in ipairs(lines.others) do
                            if names(line, quests[q][3]) then hints[#hints + 1] = q end
                        end
                    end
                end
            end
        end
        -- The quests those lines name that wait in the log for a later step: their numbers, so that what is picked
        -- up on the way is counted here.
        local later = {}
        for _, m in ipairs(trip and trip.also or {}) do
            for _, id in ipairs(idsOf(m.t)) do named[id] = true end
        end
        for _, q in ipairs(hints) do
            local c = P.inner.code(q)
            if not named[q] and #later < 3 and c % 4 >= 2 and c % 8 < 4 and math.floor(c / 8) % 32 > 0 then
                named[q] = true
                later[#later + 1] = { t = { [T.ACTIONS] = { { "C", q } } }, open = true }
            end
        end
        hints = later
    end
    items.group = "tip"
    if (trip and trip.also[1]) or hints[1] then
        add("Also here, for later", "head")
        if trip then UI.goalsOf(trip.also, quests, add, goals, seen, true) end
        UI.goalsOf(hints, quests, add, goals, seen, true)
    end
    items.goals = goals[1] and goals or nil
    -- The route's tips for this step and this character, unless the player does not want them (Options: Route tips).
    if NS.db.tips ~= false and not arrival and route then
        local n = 0
        local function tip(text, c, word)
            n = n + 1
            if n <= 4 then add(c .. word .. "|r" .. paint(plain(text), quests), "text") end
        end
        -- "Train your level 2 spells." is a row of the step already.
        for line in ((say(head and head.notes) or "") .. "\n"):gmatch("(.-)\n") do
            if line ~= "" and not line:find("^Train your [%w ]+ spells%.?$") then tip(line, BLUE, "Tip: ") end
        end
        local notes = told(route)
        notes = notes and notes[t[T.STEP]]
        local class = NS.Route.character().class
        for _, e in ipairs(notes and notes[1] or {}) do
            if mine(e, class) then tip(e.text, e.kind == "elite" and RED or BLUE, e.kind == "elite" and "Elite: " or "Tip: ") end
        end
        for _, e in ipairs(notes and notes[2] or {}) do
            local name = "Elite, " .. (e.name or "a strong one") .. (e.group and " (group of " .. e.group .. ")" or "") .. ": "
            local any = false
            for _, x in ipairs(e.tips or {}) do
                if mine(x, class) then
                    any = true
                    tip(x.text, RED, name)
                end
            end
            if not any then tip("bring help.", RED, name) end
        end
    end
    items.group = nil
end
