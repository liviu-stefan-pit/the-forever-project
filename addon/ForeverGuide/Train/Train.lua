-- ForeverGuide at a class trainer: the visit that proves a training stop, and what was learned goes on the action bars.
-- Kept as text (TrainText.lua, generated from this file: npm run addon:data), compiled when a training list opens and let
-- go a moment later. So nothing here may keep state: NS.visit is the open list, NS.learned what the window offers.
--
-- The visit: the training list was shown and closed. What the player buys is the player's business, and what was left is
-- not kept. Never a talk, never another kind of trainer.
--
-- The bars: only outside a fight, with nothing on the cursor, only spells learned in this visit, and only a slot that has
-- the highest rank the player had before. Every call may be missing, and every placing is looked at afterwards.

local NS = ForeverGuideNS
if NS.trainText and loadstring and not NS.compiling then return end

local State, T = NS.State, NS.Route.T
local read, safe = State.read, NS.safe
local M = NS.Trainer

local function plain(v, kind)
    if not NS.isSecret(v) and type(v) == kind then return v end
end
local function api(space, name)
    local fn = type(space) == "table" and space[name]
    return type(fn) == "function" and fn or nil
end

-- Spells ------------------------------------------------------------------------------------------

local function rankOf(text) return tonumber((plain(text, "string") or ""):match("%d+")) end

-- Every spell of the book: id -> { name, rank, passive }. nil: the client does not tell.
local function book()
    local B = C_SpellBook
    local lines, line, item = api(B, "GetNumSpellBookSkillLines"), api(B, "GetSpellBookSkillLineInfo"), api(B, "GetSpellBookItemInfo")
    if not (lines and line and item) then return nil end
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    local out, any = {}, false
    for k = 1, plain(safe(lines), "number") or 0 do
        local l = read(line, k)
        local from = type(l) == "table" and plain(l.itemIndexOffset, "number")
        for i = from and from + 1 or 1, from and from + (plain(l.numSpellBookItems, "number") or 0) or 0 do
            local s = read(item, i, bank)
            local id = type(s) == "table" and (plain(s.spellID, "number") or plain(s.actionID, "number"))
            local name = id and plain(s.name, "string")
            if name and not plain(s.isOffSpec, "boolean") then
                out[id] = { name, rankOf(s.subName) or rankOf(read(api(C_Spell, "GetSpellSubtext"), id)), plain(s.isPassive, "boolean") }
                any = true
            end
        end
    end
    return any and out or nil
end

-- Name -> the highest rank of it in the book, as { id, rank, passive }.
local function highest(all)
    local out = {}
    for id, s in pairs(all) do
        local o = out[s[1]]
        if not o or (s[2] or 0) > (o[2] or 0) then out[s[1]] = { id, s[2], s[3] } end
    end
    return out
end

-- The bars ----------------------------------------------------------------------------------------

-- The spell in a slot; false when it holds something else, nil when it is empty or not known.
local function spellIn(slot)
    local kind, id = safe(GetActionInfo, slot)
    if NS.isSecret(kind) or NS.isSecret(id) then return false end
    if kind == nil then return nil end
    return kind == "spell" and type(id) == "number" and id or false
end

local function canPlace()
    return type(GetActionInfo) == "function" and type(PlaceAction) == "function" and type(ClearCursor) == "function"
        and (api(C_Spell, "PickupSpell") or type(PickupSpell) == "function") and not State.combat()
        and (type(GetCursorInfo) ~= "function" or safe(GetCursorInfo) == nil)
end

-- Puts a spell in a slot; true when it is there afterwards.
local function put(slot, id)
    safe(api(C_Spell, "PickupSpell") or PickupSpell, id)
    if type(GetCursorInfo) == "function" and safe(GetCursorInfo) == nil then return false end
    safe(PlaceAction, slot)
    safe(ClearCursor)
    return spellIn(slot) == id
end

-- Slots the player can see now. A stance or form has a bar of its own in place of the first: that one is left alone.
local BARS = { { 61, 72 }, { 49, 60 }, { 25, 36 }, { 37, 48 } }
local function emptySlot()
    local function look(from, to)
        for slot = from, to do
            local kind = safe(GetActionInfo, slot)
            if kind == nil then return slot end
        end
    end
    local page, bonus = plain(safe(GetActionBarPage), "number") or 1, plain(safe(GetBonusBarOffset), "number") or 0
    local slot = bonus == 0 and page == 1 and look(1, 12) or nil
    if not slot and type(GetActionBarToggles) == "function" then
        local shown = { safe(GetActionBarToggles) }
        for k, bar in ipairs(BARS) do
            if not slot and (plain(shown[k], "boolean") or shown[k] == 1) then slot = look(bar[1], bar[2]) end
        end
    end
    return slot
end

local function refresh()
    if NS.UI and NS.UI.shown then
        NS.UI.refresh()
    end
end

-- NS.learned = { done = { { slot, old, new } } what was put on the bars, names = its words, ranks = { { new, old, name } }
-- still to do, spells = { { id, name } } new ones that are on no bar, waits = until the fight is over }.
-- The new ranks in the slots of the old ones. force: the player asked for it.
function M.bars(force)
    local N = NS.learned
    if not N then return end
    if State.combat() then
        if not N.waits then
            N.waits = function()
                NS.off("PLAYER_REGEN_ENABLED", N.waits)
                N.waits = nil
                State.after(0.2, function() if NS.Trainer.bars then NS.Trainer.bars(force) end end)
            end
            NS.on("PLAYER_REGEN_ENABLED", N.waits)
        end
        return refresh()
    end
    if force or NS.db.ranks ~= false then
        local left = {}
        for _, r in ipairs(N.ranks) do
            local open = false
            for slot = 1, 180 do
                if spellIn(slot) == r[2] then
                    if canPlace() and put(slot, r[1]) then
                        N.done[#N.done + 1] = { slot, r[2], r[1] }
                        N.names[r[3]] = true
                    else
                        open = true
                    end
                end
            end
            if open then left[#left + 1] = r end
        end
        N.ranks = left
    end
    refresh()
end

-- Compares the book with what it was when the list opened.
local function learned(before)
    local now = book()
    if not now or not before then return end
    local best, old = highest(now), before.best
    local N = NS.learned or { done = {}, names = {}, ranks = {}, spells = {} }
    local on = {}
    for slot = 1, 180 do
        local id = type(GetActionInfo) == "function" and spellIn(slot)
        if id then on[id] = true end
    end
    local any = false
    for name, s in pairs(best) do
        local o = old[name]
        if not s[3] and not before.all[s[1]] then
            if o and s[2] and o[2] and s[2] > o[2] then
                local words = name .. " (rank " .. s[2] .. ")"
                -- Where the client moved the slot by itself there is nothing to do.
                if on[o[1]] then N.ranks[#N.ranks + 1], any = { s[1], o[1], words }, true end
            elseif not o and not on[s[1]] then
                N.spells[#N.spells + 1], any = { s[1], name }, true
            end
        end
    end
    if not any then return end
    table.sort(N.spells, function(a, b) return a[2] < b[2] end)
    table.sort(N.ranks, function(a, b) return a[3] < b[3] end)
    NS.learned = N
    M.bars()
end

-- Back to the ranks of before, where our own are still there.
function M.undo()
    local N = NS.learned
    if not N then return false end
    if not canPlace() then return false end
    local ok = true
    for k = #N.done, 1, -1 do
        local d = N.done[k]
        if spellIn(d[1]) == d[3] and not put(d[1], d[2]) then ok = false end
        if ok then N.done[k] = nil end
    end
    if ok then N.names = {} end
    return ok
end

-- A new spell on the first free slot. Returns what is in the way, or nil when it is there.
function M.place(spell)
    local N = NS.learned
    if not canPlace() then return "Not now: finish the fight and let go of what is on the cursor. Or drag it from the spellbook." end
    local slot = emptySlot()
    if not slot then return "There is no free place on the bars you see." end
    if not put(slot, spell[1]) then return "The game does not allow it. Drag it from the spellbook." end
    return M.drop(spell)
end
-- Not now, or it is done.
function M.drop(spell)
    local N = NS.learned
    for k = N and #N.spells or 0, 1, -1 do
        if N.spells[k] == spell then table.remove(N.spells, k) end
    end
end

-- The visit ---------------------------------------------------------------------------------------

local function npc()
    local id = plain(read(UnitGUID, "npc"), "string")
    return id and tonumber((id:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)")))
end

-- The trainer of a training stop of this guide.
local function known(id)
    local route = NS.Progress.route()
    for _, t in ipairs(id and route and route.tasks or {}) do
        local a = t[T.ACTIONS][1]
        if a and a[1] == "L" and a[2] == id then return true end
    end
    return false
end

-- What the list says now. A profession, weapon or riding trainer teaches nothing that has a rank number; the player's
-- own trainer may have nothing left to show, and is known by the route.
local function look(v)
    if not v then return end
    local count, kind = plain(read(GetNumTrainerServices), "number") or 0, plain(read(api(C_Trainer, "GetTrainerType")), "number")
    if (kind and kind ~= 0) or read(IsTradeskillTrainer) == true then
        v.class = false
        return
    end
    if known(v.npc) then v.class = true end
    local level, nextLevel, cheap = State.level() or 0, nil, nil
    for i = 1, count do
        local name, what, _, need, sub = safe(GetTrainerServiceInfo, i)
        if plain(name, "string") and plain(what, "string") and what ~= "header" then
            if rankOf(sub) and v.class == nil then v.class = true end
            need = plain(need, "number")
            if need and need > level and (not nextLevel or need < nextLevel) then nextLevel = need end
            -- What can be learned now, and what the cheapest of it costs.
            local cost = what == "available" and plain(safe(GetTrainerServiceCost, i), "number")
            if cost and cost > 0 and (not cheap or cost < cheap) then cheap = cost end
        end
    end
    -- The list may be empty already when it closes: what was seen stays. A list that hides what cannot be learned yet knows no next.
    if count > 0 then v.next, v.cheap = nextLevel, cheap end
    if read(GetTrainerServiceTypeFilter, "unavailable") == false then v.next = nil end
end

-- The list is open.
function M.show()
    local all = book()
    local v = { npc = npc(), before = all and { all = all, best = highest(all) } or nil, money = plain(read(GetMoney), "number") }
    NS.visit = v
    look(v)
    v.closed = function()
        NS.off("TRAINER_CLOSED", v.closed)
        if NS.visit == v and NS.Trainer.closed() then
            NS.Progress.markEnv()
            State.after(0.2, NS.Progress.recompute)
        end
    end
    if not NS.on("TRAINER_CLOSED", v.closed) then
        -- A client without the event: is the player still there?
        local function there()
            if NS.visit ~= v then return end
            if read(UnitExists, "npc") == true then return State.after(1, there) end
            v.closed()
        end
        State.after(1, there)
    end
    State.after(0.3, function() if NS.visit == v then NS.Trainer.look() end end)
end
function M.look() look(NS.visit) end

-- It was closed. True: a training stop may be done.
function M.closed()
    local v = NS.visit
    NS.visit = nil
    if not v then return false end -- the client says it twice
    look(v)
    if not v.class then return false end
    -- New abilities, not one of them can be paid for, and nothing was bought: that was no training. The stop stays open,
    -- and the window says what is missing (M.card).
    local money = plain(read(GetMoney), "number")
    if v.cheap and money and money == v.money and money < v.cheap then
        NS.short = v.cheap
        if NS.UI then NS.UI.refresh() end
        return false
    end
    NS.short = nil
    local P, char = NS.Progress, NS.char
    local old = type(char.trained) == "table" and char.trained or {}
    local stop = old.stop
    local now = NS.Planner and not NS.Planner.asleep and NS.Planner.current() or P.current()
    local route = P.route()
    -- The training stops of the step the player is at are what this visit was for, also a level early.
    for _, t in ipairs(now and route and route.tasks or {}) do
        local a = t[T.ACTIONS][1]
        if a and a[1] == "L" and t[T.STEP] == now[T.STEP] then stop = math.max(stop or 0, math.floor(t[T.SIM] or 0)) end
    end
    char.trained = { level = State.level(), stop = stop, next = v.next, n = (old.n or 0) + 1 }
    if v.before then State.after(0.4, function() if NS.Trainer.learned then NS.Trainer.learned(v.before) end end) end
    return true
end
M.learned = learned

-- The window ----------------------------------------------------------------------------------------

-- Copper as the game writes money: "1g 20s 5c".
local function coins(c)
    local g, s = math.floor(c / 10000), math.floor(c / 100) % 100
    return (g > 0 and g .. "g " or "") .. ((g > 0 or s > 0) and s .. "s " or "") .. c % 100 .. "c"
end

-- What was learned at the trainer: what is on the bars now, and what could be.
function M.card(add, t)
    local N = NS.learned
    if NS.short then
        local have = plain(read(GetMoney), "number") or 0
        if have >= NS.short then
            add("You can pay for new abilities now: back to your trainer.", "here")
        else
            add("Your trainer has new abilities, but the cheapest costs " .. coins(NS.short) .. " and you have " .. coins(have)
                .. ". Sell what you do not need at a merchant, then come back.", "card")
        end
    end
    if N then
        local names = {}
        for name in pairs(N.names) do names[#names + 1] = name end
        table.sort(names)
        if names[1] then
            add("On your action bars now: " .. table.concat(names, ", "), "here")
            add("Put the old ranks back", "button", "bars", "ranksback", 2)
            add("OK", "button", "bars", "ranksok", 2)
        end
        for _, r in ipairs(N.ranks) do
            add(r[3] .. (N.waits and " goes on your bars after the fight." or " is new. Your bars still have the old one."), "card")
        end
        if N.ranks[1] and not N.waits then
            add("Update my bars", "button", "bars", "ranksup", 2)
            add("Not now", "button", "bars", "ranksno", 2)
        end
        for k = 1, math.min(3, #N.spells) do
            add("New: " .. N.spells[k][2], "title")
            add("Put on bar", "button", "bars", { N.spells[k], true }, 2, "On the first free place of the bars you see.")
            add("Not now", "button", "bars", { N.spells[k] }, 2)
        end
        if #N.spells > 3 then add("+" .. #N.spells - 3 .. " more new abilities", "small") end
    end
    local v, level = NS.char.trained, State.level()
    local due = NS.Progress.inner.trainingDue -- the same as the training rows: with money only
    if v and v.next and level and level >= v.next and due(level) and v.hid ~= level and t and not (t[T.ACTIONS][1] and t[T.ACTIONS][1][1] == "L") then
        add("Your trainer has abilities that are new since your last visit.", "small")
        add("Not now", "button", "notrain")
    end
end

-- A click on one of its buttons.
function M.does(what)
    local N, say = NS.learned, nil
    if not N then return end
    if type(what) == "table" then
        if what[2] then say = M.place(what[1]) else M.drop(what[1]) end
    elseif what == "ranksback" then
        if not M.undo() then say = "Not now: finish the fight and let go of what is on the cursor." end
    elseif what == "ranksok" then
        N.names, N.done = {}, {}
    elseif what == "ranksup" then
        M.bars(true)
        if N.ranks[1] and not N.waits then say = "The game does not allow it now. You can drag them from the spellbook." end
    else
        N.ranks = {}
    end
    if say then NS.UI.toast(say) end
    if not N.ranks[1] and not N.spells[1] and not next(N.names) then NS.learned = nil end
end
