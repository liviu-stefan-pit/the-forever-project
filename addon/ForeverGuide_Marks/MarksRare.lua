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

-- NPC id -> true: who gives or takes the task's quests, its trainer, and the monsters of what it completes.
local function look(task, route, out)
    local mobs = {}
    for quest, ids in (route and route.mobs or ""):gmatch("(%w+):([%w,]+)") do mobs[tonumber(quest, 36)] = ids end
    for _, a in ipairs(task[T.ACTIONS]) do
        local k, q = P.inner.questOf(a)
        if a[1] == "L" then
            if type(a[2]) == "number" then out[a[2]] = true end
        elseif k == "C" then
            local id = 0
            for more in (mobs[q] or ""):gmatch("%w+") do
                id = id + tonumber(more, 36)
                out[id] = true
            end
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

-- Another card, or none, or something on it is done.
function M.change(task, route, trip, id, key)
    if id ~= Marks.id or route ~= Marks.route then Marks.muted = nil end
    Marks.id, Marks.key, Marks.route, Marks.ids = id, key, task and route, {}
    for _, m in ipairs(trip or (task and { { t = task, open = true } }) or {}) do
        if m.open then look(m.t, route, Marks.ids) end
    end
    for _, m in ipairs(trip and trip.also or {}) do look(m.t, route, Marks.ids) end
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

-- Asks once about the nameplates.
function M.card(add)
    if M.plates() ~= false then return end
    add("ForeverGuide can put a small marker over the people a step is about. The game draws it only with friendly nameplates, and they are off.", "card")
    add("Turn on", "button", "plates", true, 2)
    add("Not now", "button", "plates", false, 2)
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

-- The game's setting for friendly nameplates: its name and what it is. The first this client has.
local function setting()
    local get = C_CVar and C_CVar.GetCVar or GetCVar
    for _, name in ipairs({ "nameplateShowFriendlyNpcs", "nameplateShowFriendlyNPCs", "nameplateShowFriends" }) do
        local v = State.read(get, name)
        if type(v) == "string" then return name, v end
    end
end

-- Whether it is on; nil when this client has none we know.
function M.plates()
    local name, v = setting()
    if name then return v ~= "0" end
end

-- Switches it. Not in a fight, where the client does not allow it: then afterwards. Off puts back what was there before.
function M.turn(on)
    local name, v = setting()
    if not name then return end
    if State.combat() then
        Marks.want = on
        if not Marks.waits then
            Marks.waits = function()
                NS.off("PLAYER_REGEN_ENABLED", Marks.waits)
                Marks.waits = nil
                State.after(0, function() Marks.turn(Marks.want) end)
            end
            NS.on("PLAYER_REGEN_ENABLED", Marks.waits)
        end
        return
    end
    local db, to = NS.db, "1"
    if not on then
        if v == "0" then return end
        to = db.plateWas or "0"
        db.plateWas = nil
    elseif v == "0" then
        db.plateWas = v
    else
        return
    end
    NS.safe(C_CVar and C_CVar.SetCVar or SetCVar, name, to)
    if NS.UI then NS.UI.refresh() end
end
