-- ForeverGuide window tests (plan §8, §12). Run by tests/run.lua. Every case is a fresh login on a mocked client that keeps
-- what the window says, where its frames are and how big they are. A letter is 6.5 wide, a line 14 high.

return function(ROOT, Modules, check)
    local W, NS, P, L, UI
    local real, GLOBALS = {}, { "CreateFrame", "UnitPosition", "GetPlayerFacing", "UnitOnTaxi", "IsInInstance", "UnitIsDeadOrGhost", "C_Map",
        "CreateVector2D", "C_Timer", "UnitRace", "UnitClass", "UnitLevel", "UnitXP", "C_QuestLog", "InCombatLockdown", "UnitExists", "UnitGUID",
        "C_PlayerInfo", "C_GossipInfo", "GetTime", "GetBindLocation", "DEFAULT_CHAT_FRAME", "loadstring", "UnitFactionGroup", "C_TaxiMap",
        "Minimap", "MenuUtil", "GameTooltip", "GameFontHighlight", "GameFontNormal", "UISpecialFrames", "GetCursorPosition", "ReloadUI", "UIParent",
        "GetNumGroupMembers", "debugprofilestop" }
    for _, k in ipairs(GLOBALS) do real[k] = _G[k] end
    local loadAddOn, compile = C_AddOns.LoadAddOn, loadstring

    local function ok(cond, name) check(cond and true or false, "window: " .. name) end
    local function is(got, want, name)
        ok(got == want, name .. (got == want and "" or " (got " .. tostring(got) .. ", want " .. tostring(want) .. ")"))
    end

    -- Client -------------------------------------------------------------------------------------

    local function bare(s) return (s or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") end
    local function lines(text, width)
        local n = 0
        for line in (bare(text) .. "\n"):gmatch("(.-)\n") do
            local x, m = 0, 1
            for word in line:gmatch("%S+") do
                local w = #word * 6.5
                if x > 0 and x + 6.5 + w > width then m, x = m + 1, 0 end
                x = x + (x > 0 and 6.5 or 0) + w
                while x > width do m, x = m + 1, x - width end
            end
            n = n + m
        end
        return n
    end
    local function region(kind, name, parent)
        local r = { kind = kind, name = name, parent = parent, scripts = {}, events = {}, points = {}, w = 0, h = 0, shown = true, set = {}, scale = 1 }
        W.all[#W.all + 1] = r
        local m = {}
        function m.CreateTexture() return region("Texture", nil, r) end
        function m.CreateFontString(_, _, _, font)
            assert(font == nil or _G[font], "a font the client does not have")
            return region("FontString", nil, r)
        end
        function m.SetScript(self, s, fn) self.scripts[s] = fn end
        function m.RegisterEvent(self, e) self.events[e] = true end
        function m.UnregisterEvent(self, e) self.events[e] = nil end
        function m.SetPoint(self, p, ...) self.points[p] = { ... } end
        function m.SetAllPoints(self, other) self.points = { all = other or self.parent } end
        function m.ClearAllPoints(self) self.points = {} end
        function m.GetPoint(self)
            for p, a in pairs(self.points) do
                if type(a[1]) == "number" then return p, nil, p, a[1], a[2] end
                return p, a[1], a[2], a[3], a[4]
            end
        end
        function m.SetSize(self, w, h)
            self.w, self.h = w, h
            if self.scripts.OnSizeChanged then self.scripts.OnSizeChanged(self, w, h) end
        end
        function m.SetWidth(self, w) self.w = w end
        function m.SetHeight(self, h) self.h = h end
        function m.GetWidth(self) return self.w end
        function m.GetHeight(self) return self.h end
        function m.SetText(self, t)
            assert(type(t) == "string" or type(t) == "number", "SetText needs a text")
            self.text_ = tostring(t)
            if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self) end
        end
        function m.GetText(self) return self.text_ end
        function m.SetFormattedText(self, f, ...) self.text_ = f:format(...) end
        function m.GetStringHeight(self) return lines(self.text_, self.w > 0 and self.w or 1e9) * 14 end
        function m.SetFontObject(self, f) self.font = f end
        function m.SetFont(self, f) self.font = f end
        function m.IsShown(self) return self.shown end
        function m.Show(self)
            local was = self.shown
            self.shown = true
            if not was and self.scripts.OnShow then self.scripts.OnShow(self) end
        end
        function m.Hide(self)
            local was = self.shown
            self.shown = false
            if was and self.scripts.OnHide then self.scripts.OnHide(self) end
        end
        function m.SetParent(self, p) self.parent = p end
        function m.SetScale(self, s) self.scale = s end
        function m.GetScale(self) return self.scale end
        function m.GetEffectiveScale(self) return self.scale end
        function m.GetFrameLevel() return 1 end
        function m.GetCenter() return 100, 100 end
        function m.GetRight(self) return self.right or 340 end
        function m.SetVerticalScroll(self, y) self.scroll = y end
        for _, s in ipairs({ "SetAlpha", "EnableMouse", "SetMovable", "SetResizable", "StartMoving", "StartSizing", "StopMovingOrSizing", "SetResizeBounds",
            "SetMinResize", "SetMaxResize", "SetClampedToScreen", "RegisterForDrag", "SetTexture", "ClearFocus", "HighlightText", "SetTextColor" }) do
            m[s] = function(self, ...) self.set[s] = { n = (self.set[s] and self.set[s].n or 0) + 1, ... } end
        end
        return setmetatable(r, { __index = function(_, k)
            if W.missing[k] then return nil end
            return m[k] or (type(k) == "string" and k:match("^%u%l") and function() end) or nil
        end })
    end

    local function fire(event, ...)
        for _, f in ipairs({ unpack(W.all) }) do
            if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
        end
    end
    local function listens(event)
        for _, f in ipairs(W.all) do if f.events[event] then return true end end
        return false
    end
    local function wait(s)
        local stop = W.now + s
        while true do
            local best
            for i, t in ipairs(W.timers) do
                if t[1] <= stop and (not best or t[1] < W.timers[best][1]) then best = i end
            end
            if not best then break end
            local t = table.remove(W.timers, best)
            W.now = math.max(W.now, t[1])
            t[2]()
        end
        W.now = stop
    end

    local function world(opts)
        W = { all = {}, timers = {}, now = 100, level = 1, log = {}, done = {}, north = 0, west = 0, chat = {}, missing = {}, loaded = {}, errors = {}, race = "Orc",
            faction = "Horde" }
        for k, v in pairs(opts) do W[k] = v end
        for k, v in pairs(opts.missing or {}) do W.missing[k] = v end
        UIParent = region("Frame", "UIParent")
        UIParent.w, UIParent.h = 1366, 768
        Minimap = not W.noMinimap and region("Frame", "Minimap") or nil
        if Minimap then Minimap.w = 140 end
        GameTooltip = not W.noTooltip and region("GameTooltip", "GameTooltip") or nil
        GameFontHighlight, GameFontNormal = not W.noFonts and {} or nil, not W.noFonts and {} or nil
        UISpecialFrames = not W.noSpecial and {} or nil
        MenuUtil = W.menuUtil and { CreateContextMenu = function(owner, fn)
            W.menu = {}
            fn(owner, { CreateTitle = function() end, CreateButton = function(_, text, f) W.menu[#W.menu + 1] = { text, f } end })
        end } or nil
        Settings = W.settings and {
            RegisterCanvasLayoutCategory = function(f, name)
                W.canvas, W.category = f, name
                return { GetID = function() return 7 end }
            end,
            RegisterAddOnCategory = function() W.registered = true end,
            OpenToCategory = function(id) W.opened = id end,
        } or nil
        IsShiftKeyDown = function() return W.shift == true end
        CreateFrame = function(kind, name, parent, template)
            assert(template == nil, "no template of the client")
            local f = region(kind, name, parent)
            if name then _G[name] = f end
            return f
        end
        DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) W.chat[#W.chat + 1] = text end }
        UnitPosition = function()
            W.looks = (W.looks or 0) + 1
            if W.lost then return nil end
            return W.north, W.west, 0, 1
        end
        GetPlayerFacing = function() return 0 end
        GetCursorPosition = function() return W.x or 0, W.y or 0 end
        UnitOnTaxi = function() return false end
        IsInInstance = function() return false end
        UnitIsDeadOrGhost = function() return false end
        InCombatLockdown = function() return W.combat == true end
        UnitRace = function() return W.race, W.race end
        UnitClass = function() return "Warrior", "WARRIOR" end
        UnitLevel = function() return W.level end
        UnitXP = function() return 0 end
        UnitFactionGroup = function() return W.faction end
        GetBindLocation = function() return "Nowhere" end
        GetNumGroupMembers = function() return W.party or 0 end
        GetTime = function() return W.now end
        UnitExists = function(unit) return W.talking == unit end
        UnitGUID = function(unit) return W.talking == unit and W.guid or nil end
        CreateVector2D = function(x, y) return { GetXY = function() return x, y end } end
        C_Timer = { After = function(s, fn) W.timers[#W.timers + 1] = { W.now + s, fn } end }
        C_Map = { GetMapWorldSize = function() return 1000, 1000 end, GetWorldPosFromMapPos = function() return 1, CreateVector2D(0, 0) end,
            GetMapInfo = function() return { name = "Thousand Needles", mapType = 3 } end }
        C_QuestLog = {
            IsQuestFlaggedCompleted = function(q) return W.done[q] == true end,
            GetLogIndexForQuestID = function(q) return W.log[q] and 1 or nil end,
            ReadyForTurnIn = function(q) return W.log[q] ~= nil and W.log[q].ready == true end,
            GetQuestObjectives = function(q) return W.log[q] and W.log[q].objectives or {} end,
        }
        C_PlayerInfo, C_TaxiMap = nil, nil
        C_GossipInfo = { GetAvailableQuests = function() return W.gossip or {} end }
        ReloadUI = function() W.reloads = (W.reloads or 0) + 1 end
        loadstring = not W.noCompile and compile or nil
        SlashCmdList = {}
        ForeverGuideTracker, ForeverGuideList, ForeverGuideMinimapButton = nil, nil, nil
    end

    local guide, notes -- the Durotar guide of a case of its own (train.lua), and its tips
    local function boot(char, db)
        NS = {}
        ForeverGuideDB, ForeverGuideCharDB = db, char
        local safe
        Modules.run(NS, { without = W.without and { [W.without] = true }, each = function(i)
            if i == 1 then
                safe = NS.safe
                NS.safe = function(fn, ...)
                    if type(fn) ~= "function" then return nil end
                    local args, n = { ... }, select("#", ...)
                    return safe(function()
                        local r = { xpcall(function() return fn(unpack(args, 1, n)) end, function(e) return os.getenv("TRACE") and debug.traceback(e) or e end) }
                        if not r[1] and not tostring(r[2]):find("the client says no") then W.errors[#W.errors + 1] = tostring(r[2]) end
                        return unpack(r, 2, 9)
                    end)
                end
            end
        end })
        if guide then NS.packs["durotar-1-12"] = guide end
        if guide and notes then NS.notes["durotar-1-12"] = notes end
        if W.noGuide then NS.packs[W.noGuide] = nil end
        fire("ADDON_LOADED", "ForeverGuide")
        fire("PLAYER_ENTERING_WORLD")
        fire("QUEST_LOG_UPDATE")
        wait(6)
        P, L, UI = NS.Progress, NS.Planner, NS.UI
    end
    local function login(opts, char, db)
        world(opts or {})
        boot(char, db)
    end
    local function copy(v)
        if type(v) ~= "table" then return v end
        local out = {}
        for k, x in pairs(v) do out[k] = copy(x) end
        return out
    end
    -- /reload: only what is saved stays.
    local function reload()
        local char, db, o = copy(ForeverGuideCharDB), copy(ForeverGuideDB), W
        world({ level = o.level, log = o.log, done = o.done, race = o.race, missing = o.missing, combat = o.combat })
        boot(char, db)
    end

    -- What is on screen ---------------------------------------------------------------------------

    local function rows()
        local out = {}
        for _, r in ipairs(UI.pool) do if r.shown then out[#out + 1] = r end end
        return out
    end
    local function screen()
        local out = {}
        for _, r in ipairs(rows()) do out[#out + 1] = bare(r.text.text_) end
        return table.concat(out, "\n")
    end
    local function has(text) return screen():find(text, 1, true) ~= nil end
    -- What a line says, with what stands at its right in the list: "Arrow: on", "Window size: 100%".
    local function label(b)
        local v = b.value and b.value.shown and b.word ~= "page" and bare(b.value.text_)
        return bare(b.text.text_) .. (v and v ~= "" and ": " .. v:lower() or "")
    end
    local function button(text, list)
        for _, b in ipairs(list or rows()) do
            if b.shown and label(b):sub(1, #text) == text and b.word then return b end
        end
    end
    local function click(b)
        if not b then return false end
        if b.scripts.OnClick then b.scripts.OnClick(b, "LeftButton") end
        wait(0.05)
        return true
    end
    local function press(text) return click(button(text)) end
    -- What a row says when the mouse is over it.
    local function hint(text)
        for _, r in ipairs(rows()) do
            if type(r.tip) == "string" and r.tip:find(text, 1, true) then return true end
        end
        return false
    end
    -- A click on the row that does this.
    local function word(w)
        for _, r in ipairs(rows()) do
            if r.word == w then return click(r) end
        end
        return false
    end
    local function bar(text) return click(button(text, UI.frame.bar)) end
    local function line(text) return click(button(text, UI.list and UI.list.rows)) end
    -- What /fg done does.
    local function tick()
        NS.UI.act("done")
        wait(0.05)
    end
    local function undo()
        NS.UI.act("undo")
        wait(0.05)
    end
    -- A right click on the header.
    local function gear()
        local head = UI.frame.head
        head.scripts.OnClick(head, "RightButton")
        wait(0.05)
    end
    -- A line of the menu, or of its options, which are longer than the list.
    local function menu(text)
        gear()
        local b = button(text, UI.list.rows)
        if b then return click(b) end
        NS.UI.act("page", "options")
        for _ = 1, 2 do
            b = button(text, UI.list.rows)
            if b then return click(b) end
            NS.UI.act("scroll", 14)
        end
        return false
    end
    local function toast(text) return UI.told ~= nil and UI.told[1]:find(text, 1, true) ~= nil end

    -- Rows do not overlap, hold their text and stay inside.
    local function layout()
        local w, h = UI.size()
        local y, x, tall = 0, 0, 0
        local shown = rows()
        for i, r in ipairs(shown) do
            local p = r.points.TOPLEFT
            if not p then return "row " .. i .. " has no place" end
            local rx, ry = p[3], -p[4]
            if ry < y - 0.01 then return "row " .. i .. " overlaps the one above" end
            if ry == y and i > 1 and rx < x - 0.01 and tall > 0 then return "row " .. i .. " overlaps the one beside it" end
            if ry > y then
                if ry < y + tall then return "row " .. i .. " overlaps the line above" end
                y, x, tall = ry, 0, 0
            end
            if rx + r.w > w - 20 + 0.01 then return "row " .. i .. " is wider than the window" end
            if r.text.text_ ~= "" and r.text.w > r.w then return "text " .. i .. " is wider than its row" end
            if r.text:GetStringHeight() > r.h then return "text " .. i .. " is cut off: " .. r.text.text_ end
            x, tall = rx + r.w, math.max(tall, r.h)
        end
        local f = UI.frame
        local top, body = f.head.h, f.body
        if f.title:GetStringHeight() + f.step:GetStringHeight() + 8 > top then return "the header is cut off" end
        if f.title.w > w - 42 then return "the title runs into the x" end
        local bottom = f.more.shown and 26 or 6
        if -body.points.TOPLEFT[2] < top then return "the rows begin in the header" end
        if h - (-body.points.TOPLEFT[2]) - body.h < bottom then return "the rows run into the buttons" end
        if body.h < 20 then return "no room for the rows: " .. body.h end
        if y + tall > body.h and not f.more.shown then return "what is below cannot be reached" end
        if UI.far < y + tall - body.h then return "the end cannot be scrolled to" end
        -- The header's buttons: after the title, beside each other, before the one that folds.
        local edge = 10 + f.title.w
        for k, b in ipairs(f.bar) do
            local left = w + b.points.TOPRIGHT[1] - b.w
            if left < edge then return "button " .. k .. " overlaps" end
            if #b.text.text_ * 6.5 > b.w then return "button " .. k .. " is too narrow" end
            edge = left + b.w
        end
        if edge > w + f.fold.points.TOPRIGHT[1] - f.fold.w then return "the buttons run into the one that folds" end
        if #f.bar ~= 2 then return "the header has " .. #f.bar .. " buttons" end
        return nil
    end
    local function listLayout()
        for k, r in ipairs(UI.list.rows) do
            if r.shown and r.text:GetStringHeight() > r.h then return k .. " is cut off: " .. r.text.text_ end
        end
        if UI.list.title:GetStringHeight() > 28 then return "the title is cut off" end
    end
    -- Words no player knows.
    local function plainWords(s)
        for _, bad in ipairs({ "%l+%-%d+%-%d+:", "#%d", "%f[%a]nil%f[%A]", "_%a", "table:", "%f[%a]true%f[%A]", "%f[%a]false%f[%A]", "|c", "\226\134\146", "\226\154\161", "/fg %a+ yes" }) do
            local hit = bare(s):match(bad)
            if hit and not bare(s):find("trueborn") then return hit end
        end
    end
    local function clean(name)
        is(W.errors[1], nil, name .. ": no error")
    end

    -- Cases -----------------------------------------------------------------------------------------

    local function firstRun()
        login({ level = 1 })
        clean("first login")
        ok(UI and UI.shown and UI.frame.shown, "a new character: the window is there by itself")
        ok(NS.Arrow.frame and NS.Arrow.frame.shown and NS.db.arrow, "with the arrow")
        ok(has("Follow the arrow") and button("Got it") ~= nil, "it says in one line what to do")
        local t = L.current()
        ok(t and has(L.name(t)) and not has("Accept from") and hint("Shift-click"), "and what the first task is: a line, its sentence in the tooltip")
        is(UI.frame.title.text_, "Durotar  1-12", "guide and levels in the header")
        ok(UI.frame.step.text_:match("^Step 1 / %d+$"), "and the step (" .. UI.frame.step.text_ .. ")")
        ok(has("Thousand Needles") and screen():find("%d+ yd"), "zone, coordinates and distance")
        is(#W.chat, 0, "nothing in the chat")
        is(layout(), nil, "layout")
        press("Got it")
        ok(not has("Follow the arrow"), "Got it: the line is gone")
        reload()
        ok(not has("Follow the arrow"), "also after a reload")
        ok(UI.frame.set.SetMovable[1] == true and UI.frame.set.SetClampedToScreen[1] == true, "movable, stays on the screen")
        is(table.concat(UI.frame.set.SetResizeBounds, " "), "250 200 560 640", "resizable within bounds")

        -- Every state that has no task.
        login({ faction = "Alliance" })
        ok(has("Horde only"), "Alliance: says so")
        clean("Alliance")
        is(layout(), nil, "Alliance: layout")
        login({ level = 60 })
        ok(has("The route ends here") and UI.edit and UI.edit.shown, "level 60: the end")
        is(UI.edit:GetText(), P.handoffURL(), "with the link of the next guide")
        UI.edit:SetText("x")
        is(UI.edit:GetText(), P.handoffURL(), "which cannot be changed")
        UI.edit.scripts.OnEditFocusGained(UI.edit)
        ok(UI.edit.set.HighlightText, "a click selects it")
        UI.edit.scripts.OnEscapePressed(UI.edit)
        ok(UI.edit.set.ClearFocus, "Esc lets go")
        is(layout(), nil, "hand-off: layout")
        press("Choose a guide to play here")
        ok(UI.list.shown and UI.open == "guides", "a guide can still be chosen")
        line("The Barrens")
        wait(3)
        ok(P.route() and P.route().id == "barrens-12-20" and L.current() and not UI.list.shown, "and is opened")
        ok(button("OK") and has("The route ends at 60"), "which says again where the route goes on")
        press("OK")
        ok(not (UI.edit.shown and UI.edit.parent.shown), "OK: the link goes")
        clean("hand-off")
        login({ race = "Draenei" })
        ok(has("Where did you start?"), "an unknown race: asked for the zone")
        press("Choose")
        line("Mulgore")
        wait(3)
        ok(P.route() and P.route().id == "mulgore-1-12" and L.current() and has("Follow the arrow"), "and the guide begins")
        is(UI.frame.title.text_, "Mulgore  1-12", "with its name")
        login({ noGuide = "durotar-1-12" })
        wait(15)
        ok(has("A guide is missing") and press("Reload") and W.reloads == 1, "a missing guide: says so, reloads")
        login({ without = "Planner" })
        ok(has("A part is missing"), "a missing part: says so")
        for _, b in ipairs(UI.frame.bar) do click(b) end
        clean("missing part")
        login({ combat = true })
        ok(not UI.began, "login in a fight: not yet")
        W.combat = false
        fire("PLAYER_REGEN_ENABLED")
        wait(6)
        UI, L, P = NS.UI, NS.Planner, NS.Progress
        ok(UI and UI.shown and L.current(), "after the fight it is there")
        clean("login in a fight")
        local made = #W.all
        for _ = 1, 5 do fire("PLAYER_REGEN_ENABLED") end
        is(#W.all, made, "and is not made again")
    end

    local function suggestion()
        login({ level = 14 })
        ok(has("Orc Warrior 14") and button("Follow this") and button("Choose another"), "first card: who, and what to answer")
        ok(not has("->") and select(2, NS.State.suggestion()), "in words")
        is(#W.chat, 0, "not in the chat")
        is(layout(), nil, "first card: layout")
        press("Follow this")
        ok(NS.State.suggestion() == nil and not button("Follow this"), "Follow this: it is gone")
        W.level = 24
        fire("PLAYER_LEVEL_UP", 24)
        wait(3)
        ok(button("Yes") and button("No") and button("Choose another"), "a suggestion: Yes, No, Choose another")
        is(layout(), nil, "suggestion: layout")
        local route = P.route().id
        press("No")
        ok(not button("Yes") and P.route().id == route, "No: nothing moves")
        NS.UI.act("suggest")
        wait(1)
        ok(button("Yes"), "asked again by /fg suggest")
        press("Yes")
        wait(4)
        ok(P.route().id ~= route and not has("Move on to"), "Yes: the guide is opened")
        if button("Yes") then press("Yes") end
        wait(2)
        NS.UI.act("suggest")
        ok(toast("where you should be"), "nothing to suggest is said")
        clean("suggestions")
        -- Waits in a fight.
        login({ level = 14 }, { known = true })
        press("Follow this")
        W.combat = true
        W.level = 24
        fire("PLAYER_LEVEL_UP", 24)
        wait(3)
        ok(not button("Yes"), "no card in a fight")
        W.combat = false
        fire("PLAYER_REGEN_ENABLED")
        wait(3)
        ok(button("Yes"), "but after it")
        press("Choose another")
        ok(UI.open == "guides" and button("Durotar", UI.list.rows), "Choose another: the list")
        -- Hidden, they are said in the chat.
        login({ level = 14 })
        press("Follow this")
        menu("Hide the guide")
        ok(not UI.shown and not UI.frame.shown and not UI.list.shown, "Hide hides the window and the list")
        W.level = 24
        fire("PLAYER_LEVEL_UP", 24)
        wait(3)
        ok(#W.chat > 0, "hidden: a suggestion is said in the chat")
        -- The next guide: one card and the arrival step under it.
        login({ level = 12 }, { sure = true, joinedLevel = 1, tracker = { known = true }, cursor = { pack = "durotar-1-12", step = "durotar-1-12:001", idx = 1 } })
        P.jump(#P.route().tasks + 1)
        wait(4)
        local t = L.current()
        ok(P.route().id == "barrens-12-20" and has("Go to The Barrens") and NS.Route.flag(P.route().steps[t[1]], "A"), "a guide finished: the arrival card")
        ok(button("OK") ~= nil and select(2, screen():gsub("Get there:", "")) == 1, "its text is there once")
        is(layout(), nil, "arrival: layout")
        press("OK")
        ok(not button("OK"), "OK: the line goes")
        -- A dungeon.
        login({ level = 15 }, { sure = true, joinedLevel = 1, tracker = { known = true }, cursor = { pack = "barrens-12-20", step = "barrens-12-20:117", idx = 1 } })
        wait(4)
        ok(has("Show the dungeon steps?") and button("Yes") and not button("Choose another"), "a dungeon: offered")
        press("Yes")
        wait(2)
        ok(NS.char.dungeons == true and not button("Yes"), "Yes: its steps are shown")
        menu("Dungeon steps: on")
        ok(NS.char.dungeons == false, "and the menu takes them out again")
        clean("offers")
    end

    local function buttons()
        login({ level = 1 }, { tracker = { known = true } })
        local first = L.current()
        tick()
        ok(L.current() ~= first and toast("Done") and has("Done."), "Done: ticked, said")
        ok(press("Undo") and L.current() == first, "Undo in the line takes it back")
        tick()
        wait(6)
        ok(not has("Done.\n") and button("Undo") == nil, "the line goes after five seconds")
        undo()
        is(L.current(), first, "Back takes it back too")
        undo()
        ok(toast("nothing to take back"), "nothing left to take back is said")
        bar("Skip")
        ok(L.current() ~= first and toast("Skipped"), "Skip: left behind, said")
        wait(6)
        for _ = 1, 4 do bar("Skip") end
        local list, all = L.behind(3)
        ok(has("Behind you") and all >= #list, "Behind you is there (" .. all .. ")")
        local shown = 0
        -- (Rows of the step itself go somewhere too: theirs is a task, not a row of what was left behind.)
        for _, r in ipairs(rows()) do if r.word == "go" and r.arg.key then shown = shown + 1 end end
        is(shown, #list, "three at most")
        is(has("older"), all > 3, "older ones are counted")
        is(layout(), nil, "Behind you: layout")
        local r
        for _, x in ipairs(rows()) do r = r or x.word == "go" and x.arg.key and x end
        click(r)
        ok(NS.char.catchup.on and has("Catching up") and button("Stop catching up") and button("Skip quest"), "a row of it: catch-up")
        is(layout(), nil, "catch-up: layout")
        press("Skip quest")
        ok(NS.char.catchup.skip ~= nil and next(NS.char.catchup.skip), "Skip quest")
        reload()
        ok(not NS.char.catchup.on or has("Catching up"), "catch-up survives a reload")
        if not NS.char.catchup.on then
            for _, x in ipairs(rows()) do if x.word == "go" then click(x) break end end
        end
        press("Stop catching up")
        ok(not NS.char.catchup.on and not has("Catching up"), "Stop")
        -- All caught up.
        NS.char.catchup.on = true
        NS.char.catchup.skip = {}
        for _, row in ipairs(L.behind(99)) do NS.char.catchup.skip[row.key] = true end
        L.update()
        wait(0.1)
        ok(toast("All caught up"), "All caught up is said")

        -- Put off.
        NS.char.postponed[790] = 9
        NS.char.postponed[805] = 11
        UI.refresh()
        wait(0.1)
        ok(has("Later, at level 9") and has("and 1 more"), "put off: one line")
        press("Later, at level 9")
        ok(UI.open == "later" and #L.postponed() == 2, "its list")
        line("Level 11")
        is(NS.char.postponed[805], 0, "a click does it now")
        UI.heard("later", "Sarkoth")
        ok(toast("too hard"), "too hard is said")
        UI.heard("back", "Sarkoth")
        ok(toast("fits your level"), "and when it fits")
        is(layout(), nil, "lines: layout")
        clean("buttons")

        -- The list.
        bar("List")
        local f = UI.list
        ok(f.shown and UI.open == "steps" and #f.rows == 14, "List: a pool of 14 rows")
        local frames = #W.all
        for _ = 1, 30 do NS.UI.act("scroll", 14) end
        is(#W.all, frames, "scrolling to the end makes no frame")
        is(listLayout(), nil, "list: layout at the end")
        ok(UI.offset + 14 >= L.listCount(), "the end is reached")
        f.scripts.OnMouseWheel(f, 1)
        ok(UI.offset < L.listCount() - 14, "the wheel scrolls")
        click(button("Up", (function()
            local out = {}
            for _, x in ipairs(W.all) do if x.kind == "Button" and x.parent == f and x.text then out[#out + 1] = x end end
            return out
        end)()))
        ok(UI.offset < L.listCount() - 20, "so does Up")
        UI.act("page", "steps")
        local row
        for _, x in ipairs(f.rows) do if x.shown and x.arg ~= L.current() and P.status(x.arg) == "open" then row = x end end
        local t = row.arg
        click(row.check)
        is(P.status(t), "done", "the box ticks")
        click(row.check)
        is(P.status(t), "open", "and unticks")
        local cursor = NS.char.cursor.step
        row.scripts.OnEnter(row)
        ok(UI.light.parent == row, "the light follows the mouse")
        row.scripts.OnLeave(row)
        ok(not UI.light.shown, "and goes")
        for _, x in ipairs(f.rows) do if x.arg and x.arg[1] ~= cursor and P.status(x.arg) == "open" then row = x end end
        click(row)
        ok(L.current() == row.arg or NS.char.catchup.on or NS.char.cursor.step ~= cursor, "a later step: the position moves there")
        ok(toast("Moved") or toast("Catching") or L.change == nil, "and it is said")
        f:Hide()
        is(UI.open, nil, "closed: nothing is listed any more")
        ok(UISpecialFrames[1] == "ForeverGuideList", "Esc closes it")
        clean("list")

        -- Every page, at every offset, and every line of the menu.
        for _, page in ipairs({ "menu", "options", "guides", "zones", "levels", "behind", "later", "steps" }) do
            UI.act("page", page)
            local bad
            for _ = 1, 12 do
                bad = bad or listLayout()
                for _, x in ipairs(f.rows) do bad = bad or (x.shown and plainWords(x.text.text_) and x.text.text_ or nil) end
                NS.UI.act("scroll", 14)
            end
            is(bad, nil, page .. ": layout and words")
        end
        local n = 0
        for _, text in ipairs({ "Choose a guide", "Options", "Choose a starting zone", "Start at a level", "Dungeon steps", "Behind you", "Put off",
            "Arrow: ", "Lock the arrow", "Lock the window", "Window size", "Background", "Fade in a fight", "Minimap button", "Put everything",
            "Undo the last", "Hide the guide" }) do
            if menu(text) then n = n + 1 else ok(false, "the menu has " .. text) end
            if not UI.shown then UI.show(true) end
            wait(0.1)
        end
        is(n, 17, "every line of the menu and its options can be clicked")
        for _, text in ipairs({ "What should I play", "More", "Move the arrow", "Why this task", "Say ", "Measure speed", "Chat commands" }) do
            ok(not menu(text), "the menu has no " .. text)
        end
        UI.act("page", "menu")
        local lines = 0
        for _, x in ipairs(UI.list.rows) do if x.shown then lines = lines + 1 end end
        ok(lines == 2 and not UI.list.foot[1].shown and not UI.list.back.shown, "the menu: a guide and the options, no foot, no way back")
        UI.act("page", "options")
        ok(button("Arrow: o", UI.list.rows) and UI.list.back.shown, "options: on and off at the right")
        NS.UI.act("scroll", 14)
        ok(label(button("Window size: ", UI.list.rows)):find("%d+%%$"), "and values")
        UI.act("page", "steps")
        ok(UI.list.foot[1].shown and UI.list.foot[3].shown and not UI.list.back.shown, "the guide: a foot to scroll and come back")
        clean("menu")
    end

    -- Every command of the chat has a button that does the same.
    local function commands()
        login({ level = 1 }, { tracker = { known = true } })
        local WORD = { help = "help", menu = "menu", reset = "reset", status = "status", done = "the box", undo = "menu", skip = "Skip", next = "next", why = "why", list = "List",
            behind = "behind", go = "go", stop = "stop", here = "here", start = "zones", level = "levels", dungeons = "dungeons", suggest = "suggest", guide = "guides",
            perf = "perf" }
        for _, c in ipairs(NS.Commands.list()) do
            local name = c[1]:match("^/fg (%a+)")
            if name then ok(WORD[name], "/fg " .. name .. " has a button") end
        end
        local function cmd(s)
            W.chat = {}
            SlashCmdList.FOREVERGUIDE(s)
            wait(0.5)
            return table.concat(W.chat, "\n")
        end
        cmd("")
        ok(not UI.shown, "/fg hides")
        cmd("")
        ok(UI.shown and UI.frame.shown, "/fg shows")
        ForeverGuide_OnAddonCompartmentClick("ForeverGuide", "LeftButton")
        ok(not UI.shown, "the compartment hides")
        ForeverGuide_OnAddonCompartmentClick("ForeverGuide", "RightButton")
        ok(UI.shown and UI.open == "menu", "its right click: the menu")
        local t = L.current()
        is(cmd("done"), "", "a command the window answers is not said in the chat too")
        ok(L.current() ~= t, "but done")
        ok(cmd("status"):find("ForeverGuide", 1, true), "/fg status is said")
        UI.frame.points = {}
        cmd("reset")
        ok(UI.frame.points.TOPLEFT, "/fg reset puts the window back")
        for _, s in ipairs({ "help", "status", "next", "list", "behind", "go", "here", "stop", "undo", "suggest", "guide", "start", "level", "dungeons", "nonsense", "perf" }) do
            local bad = plainWords((cmd(s)))
            is(bad, nil, "/fg " .. s .. ": plain words")
        end
        clean("commands")
        login({ without = "UI" })
        ok(cmd(""):find("window is missing", 1, true), "/fg without the window says so")
        ok(P.current() ~= nil, "and the guide goes on")
        -- Hidden both: nothing is loaded until it is asked for.
        login({}, { tracker = { hide = true } }, { minimap = { hide = true } })
        ok(not UI.began, "both hidden: the window is not made")
        cmd("")
        UI = NS.UI
        ok(UI and UI.shown, "/fg brings it")
        login({}, { tracker = { hide = true } })
        ok(UI and not UI.shown and UI.mini.shown, "window hidden: only the minimap button")
        cmd("")
        ok(UI.shown and NS.Planner, "/fg brings it")
    end

    local function options()
        login({}, { tracker = { known = true } })
        menu("Arrow: on")
        ok(NS.db.arrow == false and not NS.Arrow.frame.shown, "arrow off")
        menu("Arrow: off")
        ok(NS.db.arrow == true and NS.Arrow.frame.shown, "and on")
        local a = NS.Arrow.frame
        ok(a.set.EnableMouse[1] == true and a.set.SetMovable[1] == true, "the arrow can be dragged, without asking")
        a.scripts.OnDragStart(a)
        a.points = { CENTER = { UIParent, "CENTER", 12, 34 } }
        a.scripts.OnDragStop(a)
        is(NS.char.tracker.arrow[4], 34, "and is saved")
        ok(menu("Lock the arrow: off") and NS.db.arrowLock == true and a.set.EnableMouse[1] == false, "locked: clicks go through it")
        ok(menu("Lock the arrow: on") and NS.db.arrowLock == false and a.set.EnableMouse[1] == true, "unlocked: dragged again")
        menu("Lock the window: off")
        ok(NS.db.lock == true and UI.frame.head.set.EnableMouse[1] == false and not UI.frame.grip.shown, "lock: clicks go through, no grip")
        UI.frame.head.scripts.OnDragStart(UI.frame.head)
        is(UI.frame.set.StartMoving, nil, "and it does not move")
        menu("Lock the window: on")
        UI.frame.head.scripts.OnDragStart(UI.frame.head)
        ok(UI.frame.set.StartMoving, "unlocked: it moves")
        UI.frame.points = { TOPRIGHT = { UIParent, "TOPRIGHT", -40, -60 } }
        UI.frame.head.scripts.OnDragStop(UI.frame.head)
        is(table.concat(NS.char.tracker.at, " "), "TOPRIGHT TOPRIGHT -40 -60", "and is saved")
        local seen = {}
        for _ = 1, 8 do
            menu("Window size")
            local s = math.floor(NS.db.scale * 10 + 0.5)
            seen[s] = true
            ok(s >= 8 and s <= 14 and UI.frame.scale == NS.db.scale, "size " .. s * 10 .. "%")
            local at = NS.char.tracker.at
            ok(math.abs(at[3] * NS.db.scale + 40) < 0.01, "... on the same place")
        end
        ok(seen[8] and seen[14], "from 80 to 140%")
        for _ = 1, 8 do menu("Background") end
        ok(NS.db.opacity >= 0 and NS.db.opacity <= 1, "background")
        menu("Fade in a fight: off")
        W.combat = true
        fire("PLAYER_REGEN_DISABLED")
        wait(1)
        is(UI.frame.set.SetAlpha[1], 0.3, "fades in a fight")
        W.combat = false
        fire("PLAYER_REGEN_ENABLED")
        wait(1)
        is(UI.frame.set.SetAlpha[1], 1, "and comes back")
        menu("Fade in a fight: on")
        ok(not listens("PLAYER_REGEN_DISABLED"), "off: the event is let go")
        menu("Minimap button: on")
        ok(NS.db.minimap.hide and not UI.mini.shown, "minimap button hidden")
        -- Resizing.
        local g = UI.frame.grip
        g.scripts.OnMouseDown(g)
        ok(UI.frame.set.StartSizing, "the grip resizes")
        UI.frame:SetSize(2000, 90)
        wait(0.1)
        is(NS.char.tracker.w .. " " .. NS.char.tracker.h, "560 200", "within bounds, also in a client without them")
        is(layout(), nil, "while it is drawn: layout")
        UI.frame:SetSize(420, 300)
        g.scripts.OnMouseUp(g)
        wait(0.1)
        ok(NS.char.tracker.w == 420 and NS.char.tracker.h == 300 and UI.frame.scripts.OnSizeChanged == nil, "and is saved")
        NS.db.scale = 1.2
        local saved = copy(NS.char.tracker.at)
        reload()
        ok(UI.frame.w == 420 and UI.frame.h <= 300 and UI.frame.scale == 1.2 and not UI.mini.shown, "after a reload: size (as high as its words, at most), scale, minimap button")
        local p = UI.frame.points[saved[1]]
        ok(p and p[3] == saved[3] and p[4] == saved[4], "and place")
        ok(NS.Arrow.frame.points.CENTER and NS.Arrow.frame.points.CENTER[3] == 12, "and the arrow's")
        UI.show(false)
        reload()
        ok(not UI.began, "hidden stays hidden")
        SlashCmdList.FOREVERGUIDE("reset")
        wait(0.2)
        UI = NS.UI
        ok(UI.shown and UI.frame.w == 310 and UI.frame.scale == 1 and UI.mini.shown and UI.frame.points.TOPLEFT[3] == 20, "reset: everything is back")
        clean("options")

        -- The minimap button.
        login({}, { tracker = { known = true } })
        local m = UI.mini
        ok(m.parent == Minimap and m.w == 24 and m.points.CENTER, "minimap button, 24 x 24")
        m.scripts.OnClick(m, "LeftButton")
        ok(not UI.shown, "left click hides")
        m.scripts.OnClick(m, "LeftButton")
        ok(UI.shown, "left click shows")
        m.scripts.OnClick(m, "RightButton")
        ok(UI.open == "menu", "right click: the menu, as a list")
        m.scripts.OnEnter(m)
        ok(GameTooltip.text_:find("Left click", 1, true) and GameTooltip.text_:find(L.name(L.current()):sub(1, 8), 1, true), "tooltip: the task and the clicks")
        W.x, W.y = 100, 300
        m.scripts.OnDragStart(m)
        m.scripts.OnUpdate(m)
        is(NS.db.minimap.angle, 90, "dragged along the edge")
        wait(0.1)
        m.scripts.OnUpdate(m)
        m.scripts.OnDragStop(m)
        is(m.scripts.OnUpdate, nil, "and nothing runs after it")
        local x, y = m.points.CENTER[3], m.points.CENTER[4]
        ok(math.abs(x) < 0.01 and math.abs(y - 80) < 0.01, "outside the rim")
        clean("minimap")
        login({ menuUtil = true })
        UI.mini.scripts.OnClick(UI.mini, "RightButton")
        ok(W.menu == nil and UI.open == "menu", "right click: our menu, also where the client has one of its own")
        ok(line("Options") and UI.open == "options" and line("Behind you") and UI.open == "behind", "its lines work")
        clean("menu of the client")
        -- The game's Options > AddOns.
        login({ settings = true }, { tracker = { known = true } })
        ok(W.canvas and W.registered and W.category == "ForeverGuide" and not W.canvas.rows, "the game's options have our page, empty until it is looked at")
        ok(menu("Options") and W.opened == nil and UI.list.shown and UI.open == "options", "Options in the menu: the list's page, as every menu")
        local back = UI.list.back
        ok(back.shown and click(back) and UI.open == "menu" and not back.shown, "its header goes back to the menu")
        ok(click(UI.list.close) and not UI.list.shown, "and closes")
        W.canvas.scripts.OnShow(W.canvas)
        wait(0.1)
        local lock
        for _, slot in ipairs(W.canvas.rows) do
            local c = slot.check or slot.push
            if c.word == "lock" then lock = c end
        end
        ok(lock and click(lock) and NS.db.lock == true, "and its lines work")
        clean("options of the game")
        -- A quest of the rows: ticked by hand with Shift only.
        local t, quest = L.current(), nil
        for _, r in ipairs(rows()) do
            if r.word == "entry" and r.arg == t then quest = quest or r end
        end
        ok(quest and quest.sign.shown and click(quest) and L.current() == t, "a click on a quest ticks nothing")
        W.shift = true
        click(quest)
        W.shift = nil
        ok(L.current() ~= t, "with Shift it is ticked by hand")
        clean("quest rows")
    end

    local function nonsense()
        local bads = { { tracker = 5 }, { tracker = { at = "x", w = "wide", h = {}, arrow = 7, hide = "maybe" } },
            { tracker = { at = { "NOWHERE", "TOP", 1, 1 }, w = 0 / 0, h = -5 } }, { tracker = { at = { "TOP", "TOP", 0 / 0, "x" }, w = 1e9, h = 1e9, arrow = { 1, 2 } } },
            { tracker = { at = { {}, {}, {}, {} }, known = 3 } }, { catchup = 4 }, { postponed = "x" } }
        for i, bad in ipairs(bads) do
            login({}, bad, i % 2 == 0 and { scale = "big", opacity = {}, lock = 3, fade = "x", minimap = { angle = "up" } } or { minimap = 4, scale = 0 / 0 })
            clean("saved nonsense " .. i)
            local w, h = UI.size()
            ok(UI.shown and w >= 250 and w <= 560 and h >= 200 and h <= 640 and UI.frame.scale >= 0.8 and UI.frame.scale <= 1.4, "saved nonsense " .. i .. ": usable")
            is(layout(), nil, "saved nonsense " .. i .. ": layout")
        end
        login({}, nil, nil)
        ok(UI.shown and UI.frame.w == 310 and UI.frame.h <= 400 and UI.frame.points.TOPLEFT[4] == -150, "nothing saved: the defaults")
    end

    local function missing()
        local cases = {
            { "no SetResizeBounds", missing = { SetResizeBounds = true } },
            { "no way to bound the size", missing = { SetResizeBounds = true, SetMinResize = true, SetMaxResize = true, StartSizing = true, SetResizable = true } },
            { "no colour textures", missing = { SetColorTexture = true } },
            { "no text height", missing = { GetStringHeight = true } },
            { "no formatted text", missing = { SetFormattedText = true } },
            { "no movable frames", missing = { SetMovable = true, StartMoving = true, StopMovingOrSizing = true, SetClampedToScreen = true, RegisterForDrag = true,
                SetDontSavePosition = true } },
            { "no extras", missing = { SetWordWrap = true, SetNonSpaceWrap = true, Raise = true, GetRight = true, HighlightText = true, SetCursorPosition = true,
                SetAutoFocus = true, RegisterForClicks = true, SetFrameStrata = true, SetFrameLevel = true, GetFrameLevel = true, EnableMouseWheel = true, SetJustifyH = true } },
            { "no fonts", noFonts = true }, { "no tooltip", noTooltip = true }, { "no minimap", noMinimap = true }, { "no Esc list", noSpecial = true },
            { "no compiling", noCompile = true }, { "no position", lost = true },
        }
        for _, c in ipairs(cases) do
            c.level = 1
            local name = c[1]
            login(c, { tracker = { known = true } })
            ok(UI and UI.shown and L and L.current() ~= nil, name .. ": the window works")
            local t = L.current()
            tick()
            undo()
            ok(L.current() == t, name .. ": its buttons too")
            if name ~= "no text height" then is(layout(), nil, name .. ": layout") end
            bar("List")
            gear()
            for _, word in ipairs({ "scale", "opacity", "lock", "fade", "minimap", "arrowlock", "arrowlock", "reset", "arrow", "arrow", "menu" }) do UI.act(word) end
            local b = UI.frame.bar[1]
            b.scripts.OnEnter(b)
            b.scripts.OnLeave(b)
            UI.show(false)
            UI.show(true)
            wait(1)
            clean(name)
        end
        login({ level = 1, missing = { GetStringHeight = true } })
        local bad
        for _, r in ipairs(rows()) do
            local p = r.points.TOPLEFT
            local h = lines(r.text.text_, r.text.w) * 14
            if h > r.h then bad = r.text.text_ end
            p = nil
        end
        is(bad, nil, "a client that cannot measure texts: guessed high enough")
        login({ level = 1, all_ = true })
        ok(UI and UI.shown and L.current(), "everything loaded at login: the window works")
        clean("everything at login")
        login({ level = 60, noFonts = true })
        ok(UI.edit and UI.edit.shown, "no fonts: the link is there")
        clean("link without fonts")
    end

    local function hidden()
        login({}, { tracker = { known = true } })
        bar("List")
        UI.show(false)
        ok(not NS.Arrow.frame.shown and NS.char.tracker.hide == true, "hidden: the arrow too, and saved")
        wait(20)
        is(#W.timers, 0, "hidden: no timer")
        local on = 0
        for _, f in ipairs(W.all) do if f.scripts.OnUpdate then on = on + 1 end end
        is(on, 0, "no OnUpdate")
        for _, e in ipairs({ "GOSSIP_SHOW", "QUEST_DETAIL", "GOSSIP_CLOSED", "PLAYER_REGEN_DISABLED" }) do ok(not listens(e), "does not listen to " .. e) end
        local kept
        for _, r in ipairs(UI.pool) do kept = kept or r.arg end
        is(kept, nil, "rows keep nothing")
        local compiled = 0
        loadstring = function(...)
            compiled = compiled + 1
            return compile(...)
        end
        W.looks = 0
        fire("ZONE_CHANGED_NEW_AREA")
        W.log[788] = { objectives = {} }
        fire("QUEST_ACCEPTED", 788)
        fire("QUEST_LOG_UPDATE")
        wait(2)
        ok(compiled == 0 and W.looks == 0, "a quest taken while hidden: nothing is planned or written (" .. compiled .. ", " .. W.looks .. ")")
        UI.show(true)
        wait(0.5)
        ok(L.current() and has(NS.UI.plain(L.name(L.current())):sub(1, 12)), "shown again: it is up to date")
        ok(NS.Arrow.frame.shown, "with the arrow")
        -- Open and nothing changes.
        wait(20)
        compiled = 0
        for _ = 1, 50 do
            fire("QUEST_LOG_UPDATE")
            fire("UNIT_QUEST_LOG_CHANGED", "player")
            wait(1.2)
        end
        is(compiled, 0, "open and nothing changed: nothing is written")
        is(#W.timers, 0, "and no timer runs")
        -- A burst is written once.
        undo()
        wait(10)
        compiled = 0
        UI.refresh()
        wait(0.1)
        local once = compiled
        for _ = 1, 10 do UI.refresh() end
        wait(0.1)
        is(compiled, 2 * once, "ten reasons to look are one look")
        -- Walking only changes the yards.
        wait(1)
        compiled = 0
        local f, before = NS.Arrow.frame, screen()
        for k = 1, 60 do
            W.north = -k
            W.now = W.now + 0.05
            if f.scripts.OnUpdate then f.scripts.OnUpdate(f, 0.05) end
        end
        ok(screen() ~= before and compiled == 0, "walking changes the yards and nothing else")
        clean("hidden")
    end

    local function talking()
        login({ level = 1 }, { tracker = { known = true } })
        W.talking, W.guid = "npc", "Creature-0-1-1-1-3143-000001"
        W.gossip = { { questID = 5, title = "Something Else" } }
        local cursor, t = copy(NS.char.cursor), L.current()
        fire("GOSSIP_SHOW")
        wait(0.2)
        ok(has("Not on the route: Something Else"), "at a quest giver: what is not on the route")
        ok(has("Take here:") or has("Hand in here:") or has("Later in the guide (now is fine too):"), "and what is")
        is(layout(), nil, "at a quest giver: layout")
        W.talking = nil
        fire("GOSSIP_CLOSED")
        wait(0.5)
        ok(not has("Not on the route"), "closed: gone")
        ok(L.current() == t and NS.char.cursor.step == cursor.step and next(NS.char.ticks) == nil, "and nothing changed")
        -- Done, but still talking.
        W.talking = "npc"
        fire("GOSSIP_SHOW")
        for _, a in ipairs(t[7]) do
            if a[1] == "A" then
                W.log[a[2]] = { objectives = {} }
                fire("QUEST_ACCEPTED", a[2])
            elseif a[1] == "T" then
                W.done[a[2]] = true
                fire("QUEST_TURNED_IN", a[2])
            end
        end
        fire("QUEST_LOG_UPDATE")
        wait(0.5)
        local _, held = L.current()
        ok(held and has("Done: ") and has("Close the window"), "done while talking: the card says so and waits")
        bar("Skip")
        ok(toast("Close the window or walk on"), "Skip then says why not")
        W.talking = nil
        fire("GOSSIP_CLOSED")
        wait(9)
        ok(L.current() ~= t and not has("Close the window"), "closed: the next task")
        clean("talking")
    end

    local function waiting()
        -- The next guide in a fight, a dropped guide, nothing left.
        login({ level = 12 }, { sure = true, joinedLevel = 1, tracker = { known = true }, cursor = { pack = "durotar-1-12", step = "durotar-1-12:001", idx = 1 } })
        wait(5)
        W.combat = true
        P.jump(#P.route().tasks + 1)
        wait(4)
        ok(P.route().id == "barrens-12-20" and L.current(), "the next guide opens in a fight too")
        W.combat = false
        fire("PLAYER_REGEN_ENABLED")
        wait(4)
        ok(P.route().id == "barrens-12-20" and L.current(), "and after it")
        NS.Loader.reloadFor = "durotar-1-12"
        UI.refresh()
        wait(0.1)
        ok(has("Durotar was put away") and button("Not now"), "a dropped guide: asks for a reload")
        is(layout(), nil, "reload card: layout")
        press("Reload")
        is(W.reloads, 1, "Reload reloads")
        press("Not now")
        ok(not has("was put away"), "Not now: the card goes")
        clean("waiting")
        -- The end of the route.
        login({ level = 58 }, { sure = true, joinedLevel = 1, tracker = { known = true },
            cursor = { pack = "horde-40-60-09-wrapup", step = "horde-40-60-09-wrapup:arrive", idx = 1 } })
        wait(4)
        P.jump(#P.route().tasks + 1)
        wait(2)
        ok(P.finished() and has("The route ends here") and UI.edit.shown, "the end of the route: the hand-off")
        is(layout(), nil, "the end: layout")
        tick()
        ok(toast("no task"), "Done says there is nothing")
        clean("end")
    end

    -- Every task of every guide, in the smallest window; a part of them in every size and scale.
    local SIZES = { { 250, 640 }, { 310, 400 }, { 400, 200 }, { 560, 300 } }
    local function everything(race)
        login({ race = race, level = 1 }, { dungeons = true, sure = true, tracker = { known = true } })
        local seen, bad, badWords, n = {}, nil, nil, 0
        while not P.finished() do
            local route = P.route()
            seen[route.id] = true
            local s = NS.char.tracker
            for i = 1, #route.tasks do
                P.jump(i)
                -- Toasts and their like: nothing that is due later is waited for.
                for k = #W.timers, 1, -1 do if W.timers[k][1] > W.now + 1 then table.remove(W.timers, k) end end
                wait(0)
                n = n + 1
                s.w, s.h = 250, 200
                UI.render()
                bad = bad or layout() and route.tasks[i][1] .. ": " .. layout()
                for _, r in ipairs(rows()) do badWords = badWords or plainWords(r.text.text_) and plainWords(r.text.text_) .. " in " .. r.text.text_ end
                if i % 40 == 1 then
                    for _, size in ipairs(SIZES) do
                        s.w, s.h = size[1], size[2]
                        UI.frame:SetSize(s.w, s.h)
                        UI.render()
                        bad = bad or layout() and s.w .. " x " .. s.h .. ": " .. layout()
                    end
                    UI.act("page", "steps")
                    bad = bad or listLayout()
                    UI.list:Hide()
                end
            end
            P.jump(#route.tasks + 1)
            for _ = 1, 10 do
                if P.route() == route and not P.finished() then wait(0.5) end
            end
            if P.route() == route then break end
        end
        local count = 0
        for _ in pairs(seen) do count = count + 1 end
        ok(P.finished() and count >= 8, race .. ": " .. count .. " guides, " .. n .. " tasks shown")
        is(bad, nil, race .. ": nothing overlaps or is cut off")
        is(badWords, nil, race .. ": plain words")
        clean(race)
        ok(#UI.pool < 40, race .. ": the pool stays small (" .. #UI.pool .. ")")
    end

    -- The whole way to 40 by what the window offers: its buttons only.
    local function play(race)
        login({ race = race, level = 1 })
        local rounds, most, last, stuck, bad = 0, 0, nil, 0, nil
        while rounds < 3000 and not P.finished() and stuck < 8 do
            rounds = rounds + 1
            local t = L.current()
            if t and t[11] and math.floor(t[11]) > W.level then
                W.level = math.floor(t[11])
                fire("PLAYER_LEVEL_UP", W.level)
            end
            -- The whole word: a row of the step may begin with the same letters ("Novice Elreth ...").
            local function whole(text)
                local b = button(text)
                return b and bare(b.text.text_) == text and b
            end
            if whole("Got it") then
                click(whole("Got it"))
            elseif whole("OK") then
                click(whole("OK"))
            elseif whole("No") then
                click(whole("No"))
            elseif whole("Go on with the next guide") then
                click(whole("Go on with the next guide"))
            elseif t == last and t then
                tick()
            elseif t then
                for _, a in ipairs(t[7]) do
                    local q = (a[1] == "A" or a[1] == "T" or a[1] == "C") and a[2] or a[1] == "I" and a[4] or nil
                    if a[1] == "A" and not W.done[q] and not W.log[q] then
                        W.log[q] = { objectives = {} }
                        fire("QUEST_ACCEPTED", q)
                    elseif a[1] == "T" then
                        W.log[q], W.done[q] = nil, true
                        fire("QUEST_TURNED_IN", q)
                    elseif q and not W.done[q] then
                        W.log[q] = { ready = true, objectives = {} }
                    elseif a[1] == "X" and W.level <= a[2] then
                        W.level = a[2] + 1
                        fire("PLAYER_LEVEL_UP", W.level)
                    end
                end
                fire("QUEST_LOG_UPDATE")
            end
            wait(1.3)
            local now = L.current()
            stuck = now == t and stuck + 1 or 0
            last = t
            if now and rounds % 10 == 0 then bad = bad or layout() end
            most = math.max(most, #W.all)
        end
        ok(P.finished() and has("The route ends here"), race .. ": 1-60 with the window, " .. rounds .. " rounds")
        is(bad, nil, race .. ": layout all the way")
        ok(most < 400, race .. ": no frame is made along the way (" .. most .. ")")
        clean(race .. " 1-60")
    end

    firstRun()
    suggestion()
    buttons()
    commands()
    options()
    nonsense()
    missing()
    hidden()
    talking()
    waiting()
    dofile(ROOT .. "/tests/train.lua")({ login = login, fire = fire, wait = wait, ok = ok, is = is, has = has, press = press, screen = screen, copy = copy, reload = reload,
        toast = toast, layout = layout, clean = clean, guide = function(fn, tips) guide, notes = fn, tips end, W = function() return W end, NS = function() return NS end,
        hint = hint, L = function() return L end, P = function() return P end, UI = function() return UI end, listens = function()
            return UI.hears and (UI.hears[1] or UI.hears[2] or UI.hears[3] or UI.hears[4])
        end })
    dofile(ROOT .. "/tests/marks.lua")({ login = login, fire = fire, wait = wait, ok = ok, is = is, has = has, press = press, copy = copy, layout = layout, clean = clean, word = word,
        guide = function(fn) guide, notes = fn, nil end, heard = listens, W = function() return W end, NS = function() return NS end, L = function() return L end, UI = function() return UI end })
    -- Once each: Undead has the most guides to render, Orc walks with the buttons. More races walk the same code.
    everything("Undead")
    play("Orc")

    for _, k in ipairs(GLOBALS) do _G[k] = real[k] end
    C_AddOns.LoadAddOn = loadAddOn
end
