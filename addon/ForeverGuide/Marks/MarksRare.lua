-- ForeverGuide markers, what is needed once a task or less often: kept as text (MarksText.lua, generated from this file: npm
-- run addon:data), compiled when used and let go in the next frame. So nothing here may keep state.

local NS = ForeverGuideNS
if not NS.Marks or NS.marksText and loadstring and not NS.compiling then return end

local Marks, State, P, T = NS.Marks, NS.State, NS.Progress, NS.Route.T
local call = function(o, name, ...)
    local fn = o and o[name]
    if fn then return fn(o, ...) end
end
local M = {}
NS.MarksRare.M = M

-- A quest's monsters in the route's text, "killed;dropping" (ids packed, see mobsOf in web/scripts/build-addon-data.ts).
local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"
local function mobsOf(route, q)
    local key = ""
    repeat
        local d = q % 36
        key, q = DIGITS:sub(d + 1, d + 1) .. key, (q - d) / 36
    until q == 0
    return (route and route.mobs or ""):match(" " .. key .. ":([%w,;]+)") or ""
end

-- NPC id -> true: who gives or takes the task's quests and its trainer; or { quest, 1 killed for it or 2 drops for it,
-- ... }: the monsters of what it completes, marked while that is not done (Marks.wanted). quests: quest -> true, those.
local function look(task, route, out, quests)
    for _, a in ipairs(task[T.ACTIONS]) do
        local k, q = P.inner.questOf(a)
        if a[1] == "L" then
            if type(a[2]) == "number" then out[a[2]] = true end
        elseif k == "C" then
            local kills, drops = mobsOf(route, q):match("^([^;]*);?(.*)$")
            for what, ids in ipairs({ kills, drops }) do
                local id = 0
                for more in ids:gmatch("%w+") do
                    id = id + tonumber(more, 36)
                    local of = out[id]
                    if of == nil then
                        of = {}
                        out[id] = of
                    end
                    if of ~= true then of[#of + 1], of[#of + 2] = q, what end
                end
            end
            quests[q] = true
        elseif k == "A" or k == "T" then
            for id, what in (route and route.npcs or ""):gmatch(" n(%d+)([at%d]+)") do
                if (what .. "."):find(k:lower() .. q .. "%D") then out[tonumber(id)] = true end
            end
        end
    end
end

-- Draws again what is on screen now.
function M.redraw()
    for unit in pairs(Marks.shown) do Marks.remove(unit) end
    if not Marks.hears then return end
    local list = State.read(C_NamePlate.GetNamePlates)
    for _, plate in ipairs(type(list) == "table" and list or {}) do
        if NS.isSecret(plate) or type(plate) ~= "table" then return end
        Marks.add(plate.namePlateUnitToken)
    end
end

-- What is left of a quest in the log: { kill = a kill is, item = something else is, all = the words of every kill
-- objective, [k] = those of one that is left }, in small letters. nil when the client does not say: then all are marked.
local function leftOf(q)
    local list = C_QuestLog and State.read(C_QuestLog.GetQuestObjectives, q)
    if type(list) ~= "table" or not list[1] then return nil end
    local left = { kill = false, item = false, all = "" }
    for _, o in ipairs(list) do
        if type(o) ~= "table" or NS.isSecret(o.finished) or NS.isSecret(o.text) or NS.isSecret(o.type) then return nil end
        local got, want = o.numFulfilled, o.numRequired
        if NS.isSecret(got) or NS.isSecret(want) then return nil end
        local done = o.finished == true or (type(want) == "number" and want > 0 and type(got) == "number" and got >= want)
        local words = type(o.text) == "string" and o.text:lower() or ""
        if o.type == "item" or o.type == "object" then
            left.item = left.item or not done
        else
            left.all = left.all .. "\n" .. words
            if not done then
                left.kill = true
                left[#left + 1] = words
            end
        end
    end
    return left
end

-- Another card, or none, or something on it is done.
function M.change(task, route, trip, id, key)
    if id ~= Marks.id or route ~= Marks.route then Marks.muted = nil end
    local quests = {}
    Marks.id, Marks.key, Marks.route, Marks.ids, Marks.left = id, key, task and route, {}, {}
    for _, m in ipairs(trip or (task and { { t = task, open = true } }) or {}) do
        if m.open then look(m.t, route, Marks.ids, quests) end
    end
    Marks.mobs = nil
    for _, of in pairs(Marks.ids) do
        if of ~= true then Marks.mobs = true end
    end
    Marks.quests = {}
    for q in pairs(quests) do
        Marks.quests[#Marks.quests + 1] = q
        Marks.left[q] = leftOf(q)
    end
    Marks.bits = Marks.state()
    Marks.tip = "Click to hide or show the markers over the people and monsters of this step."
    local hear = next(Marks.ids) and true or nil
    if hear ~= Marks.hears then
        Marks.hears = hear
        local turn = hear and NS.on or NS.off
        turn("NAME_PLATE_UNIT_ADDED", Marks.add)
        turn("NAME_PLATE_UNIT_REMOVED", Marks.remove)
    end
    NS.safe(M.redraw)
end

-- Hides and shows them, for this task.
function M.mute()
    Marks.muted = not Marks.muted
    M.redraw()
end

-- Asks once about the friendly nameplates, and once about the enemy ones when the step has monsters. One at a time.
function M.card(add)
    if not NS.db.platesAsked and M.plates() == false then
        add("ForeverGuide can put a small marker over the people a step is about. The game draws it only with friendly nameplates, and they are off.", "card")
        add("Turn on", "button", "plates", true, 2)
        add("Not now", "button", "plates", false, 2)
    elseif Marks.mobs and not NS.db.enemyPlatesAsked and M.plates("enemies") == false then
        add("ForeverGuide can put a small marker over the monsters this step needs. The game draws it only with enemy nameplates (V), and they are off.", "card")
        add("Turn on", "button", "enemyplates", true, 2)
        add("Not now", "button", "enemyplates", false, 2)
    end
end

-- A marker. It fades in and floats up and down by the client's own animations. nil: there are enough.
function M.frame()
    if Marks.made >= 40 then return end
    Marks.made = Marks.made + 1
    local f = CreateFrame("Frame", nil, UIParent)
    f:Hide()
    f:SetSize(20, 20)
    call(f, "EnableMouse", false)
    f.icon = f:CreateTexture(nil, "OVERLAY")
    f.icon:SetAllPoints()
    f.icon:SetTexture("Interface\\AddOns\\ForeverGuide\\media\\mark")
    local fade, float = call(f, "CreateAnimationGroup"), call(f, "CreateAnimationGroup")
    local a, b = call(fade, "CreateAnimation", "Alpha"), call(float, "CreateAnimation", "Translation")
    call(a, "SetFromAlpha", 0)
    call(a, "SetToAlpha", 1)
    call(a, "SetDuration", 0.3)
    call(b, "SetOffset", 0, 5)
    call(b, "SetDuration", 0.7)
    call(b, "SetSmoothing", "IN_OUT")
    call(float, "SetLooping", "BOUNCE")
    f:SetScript("OnShow", function()
        call(fade, "Play")
        call(float, "Play")
    end)
    f:SetScript("OnHide", function()
        call(fade, "Stop")
        call(float, "Stop")
    end)
    return f
end

-- The game's setting for friendly nameplates, or with "enemies" for enemy ones: its name and what it is. The first this client has.
local NAMES = { friends = { "nameplateShowFriendlyNpcs", "nameplateShowFriendlyNPCs", "nameplateShowFriends" }, enemies = { "nameplateShowEnemies" } }
local function setting(kind)
    local get = C_CVar and C_CVar.GetCVar or GetCVar
    for _, name in ipairs(NAMES[kind or "friends"]) do
        local v = State.read(get, name)
        if type(v) == "string" then return name, v end
    end
end

-- Whether it is on; nil when this client has none we know. kind: nil (friendly) or "enemies".
function M.plates(kind)
    local name, v = setting(kind)
    if name then return v ~= "0" end
end

-- Switches it. Not in a fight, where the client does not allow it: then afterwards. Off puts back what was there before.
function M.turn(on, kind)
    local name, v = setting(kind)
    if not name then return end
    if State.combat() then
        Marks.want = Marks.want or {}
        Marks.want[kind or "friends"] = on
        if not Marks.waits then
            Marks.waits = function()
                NS.off("PLAYER_REGEN_ENABLED", Marks.waits)
                Marks.waits = nil
                State.after(0, function()
                    local want = Marks.want or {}
                    Marks.want = nil
                    for k, to in pairs(want) do Marks.turn(to, k ~= "friends" and k or nil) end
                end)
            end
            NS.on("PLAYER_REGEN_ENABLED", Marks.waits)
        end
        return
    end
    local db, to, was = NS.db, "1", kind == "enemies" and "enemyPlateWas" or "plateWas"
    if not on then
        if v == "0" then return end
        to = db[was] or "0"
        db[was] = nil
    elseif v == "0" then
        db[was] = v
    else
        return
    end
    NS.safe(C_CVar and C_CVar.SetCVar or SetCVar, name, to)
    if NS.UI then NS.UI.refresh() end
end
