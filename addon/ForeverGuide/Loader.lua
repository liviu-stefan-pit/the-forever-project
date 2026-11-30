-- ForeverGuide loader (plan §5.4): only the guides this character plays are in memory.
--
-- A guide is data in a load-on-demand addon (ForeverGuide_<module>). Getting one takes a frame
-- to load its module, a frame to build its tables and a frame for Progress to open it. Its
-- builder is dropped as soon as it has run; its tables go when the guide is left.
--
-- A client that cannot load addons on demand gets the same builders from ForeverGuide_All, one
-- ordinary addon that is off until it is needed. Nothing outside this file knows which it is.
--
-- A dropped guide comes back with a /reload: an addon loads once per session.

local _, NS = ...
local safe = NS.safe

local ALL = "ForeverGuide_All"
local SMALL = 30 -- tasks: such a guide builds in no time, a bigger one gets a frame of its own
local SETTLE = 2 -- seconds after a loading screen or a landing before anything loads ahead

local Loader = {}
NS.Loader = Loader

local built = {}  -- guide id -> its tables (what the builder returned)
local used = {}   -- guide id -> true: built or dropped, gone until a /reload
local failed = {} -- guide id -> true: could not be loaded
local stash       -- builders that ForeverGuide_All registered, until loading on demand has worked
local began       -- the first guide was asked for
local job         -- { id, how, stage, parked }: the guide on its way
local held        -- token of the running SETTLE wait
Loader.loads = {} -- module names loaded by this file, in order

-- Progress.opened(id, pack) and Progress.arrived(how) are called in a frame of their own.

local function after(seconds, fn)
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(seconds, fn)
    else
        fn()
    end
end

local function api(name)
    local fn = C_AddOns and C_AddOns[name]
    if type(fn) == "function" then return fn end
    fn = _G[name]
    return type(fn) == "function" and fn or nil
end

local function meta(id)
    return NS.data and NS.data.packs and NS.data.packs[id] or nil
end

-- "demand" when the module loads on demand, "all" when every builder was there at login.
function Loader.mode()
    if #Loader.loads > 0 then return "demand" end
    return began and "all" or nil
end

-- Where the client says no, the copy of everything is switched on for the next session.
local function fallBack(id)
    if stash then
        for k, fn in pairs(stash.packs) do NS.packs[k] = fn end
        for k, fn in pairs(stash.notes) do NS.notes[k] = fn end
        stash = nil
        if NS.packs[id] then
            NS.db.loader = NS.addonVersion()
            return true
        end
    end
    failed[id] = true
    local enable = api("EnableAddOn")
    local _, title, _, _, reason = safe(api("GetAddOnInfo"), ALL)
    if enable and NS.db.loader ~= NS.addonVersion() and not (title == nil and reason == nil) and reason ~= "MISSING" then
        NS.db.loader = NS.addonVersion()
        safe(enable, ALL)
        Loader.reloadFor = id
        NS.msg("this game cannot load guides one by one. Type /reload once, then everything is loaded at login.")
    else
        NS.msg("the data of " .. (meta(id) and meta(id)[1] or id) .. " could not be loaded. Is ForeverGuide_"
            .. (meta(id) and meta(id)[6] or "?") .. " installed and switched on in the AddOns list?")
    end
    return false
end

local function loadModule(id)
    local name = meta(id) and meta(id)[6]
    local load = api("LoadAddOn")
    if name and load then
        local addon = "ForeverGuide_" .. name
        local _, reason = safe(load, addon)
        if not NS.packs[id] and reason == "DISABLED" then
            safe(api("EnableAddOn"), addon)
            safe(load, addon)
        end
        if NS.packs[id] then
            Loader.loads[#Loader.loads + 1] = name
            stash = nil
            return true
        end
    end
    return fallBack(id)
end

-- The copy of everything is switched on although loading on demand may work (a player who
-- ticks every addon): keep it aside until the first module has loaded.
local function begin()
    began = true
    if next(NS.packs) and api("LoadAddOn") and NS.db.loader ~= NS.addonVersion()
        and safe(api("IsAddOnLoaded"), ALL) then
        stash = { packs = NS.packs, notes = NS.notes }
        NS.packs, NS.notes = {}, {}
    end
end

local function build(id)
    local pack = NS.packs[id]()
    NS.packs[id] = nil
    built[id], used[id] = pack, true
    return pack
end

local function inCombat()
    return type(InCombatLockdown) == "function" and safe(InCombatLockdown) == true
end

-- May a guide nobody is waiting for load now?
local function calm()
    return not held and not inCombat() and not (type(UnitOnTaxi) == "function" and safe(UnitOnTaxi, "player") == true)
end

local function mayRun()
    if job.how == "asked" then return true end
    if job.how == "early" then return calm() end
    return not inCombat()
end

-- One stage a frame.
local queued = false
local function tick()
    queued = false
    if job then Loader.step() end
end
local function nextFrame()
    if queued then return end
    queued = true
    after(0, tick)
end

function Loader.step()
    if not mayRun() then
        job.parked = true
        return
    end
    job.parked = nil
    local id = job.id
    if job.stage == 1 then
        job.stage = 2
        if not NS.packs[id] and not loadModule(id) then
            local how = job.how
            job = nil
            if how ~= "early" then NS.Progress.arrived(how) end
            return
        end
    elseif job.stage == 2 then
        job.stage = 3
        build(id)
    elseif job.stage == 3 then
        job.stage = 4
        if job.how ~= "early" then NS.Progress.opened(id, built[id]) end
    else
        local how = job.how
        job = nil
        NS.Progress.arrived(how)
        return
    end
    nextFrame()
end

-- The tables of a guide, or nil and why not: "wait" (Progress.arrived is called when they are
-- there), "reload" (dropped) or "failed".
-- how: "asked" the player, "need" the route goes on there, "early" nobody is waiting yet.
function Loader.get(id, how)
    if not began then begin() end
    if built[id] and not (job and job.id == id) then return built[id] end
    local m = meta(id)
    if not (job and job.id == id) then
        if failed[id] then return nil, "failed" end
        if used[id] and not NS.packs[id] then return nil, "reload" end
        if NS.packs[id] and how ~= "early" and m and (m[5] or 0) <= SMALL then return build(id) end
        -- One guide at a time: what is needed goes before what is only expected.
        if job and (how == "early" or (job.how == "asked" and how ~= "asked")) then return nil, "wait" end
        job = { id = id, how = how, stage = built[id] and 3 or NS.packs[id] and 2 or 1 }
        nextFrame()
    elseif job.how == "early" or how == "asked" then
        job.how = how
    end
    if job.parked then nextFrame() end
    return nil, "wait"
end

-- A part of the addon that is rarely used and not in memory until then.
function Loader.part(name)
    local addon = "ForeverGuide_" .. name
    local load = api("LoadAddOn")
    if not load then return end
    local _, reason = safe(load, addon)
    if reason == "DISABLED" then
        safe(api("EnableAddOn"), addon)
        safe(load, addon)
    end
end

-- For tests: everything at once.
function Loader.now(id)
    if not began then begin() end
    if not built[id] and (NS.packs[id] or (not used[id] and loadModule(id))) then build(id) end
    return built[id]
end

-- The guide on its way and why it is not here yet ("combat" or nil); nil when there is none.
function Loader.pending()
    if not job then return nil end
    return job.id, job.parked and "combat" or nil
end

-- Only these guides stay built. Builders stay only for what is still ahead on the chain.
function Loader.settle(chain, at, keep)
    for id in pairs(built) do
        if not keep[id] and not (job and job.id == id) then
            built[id] = nil
            NS.notes[id] = nil
        end
    end
    if not chain then return end
    local ahead, found = {}, false
    for _, id in ipairs(chain) do
        if found then ahead[id] = true end
        if id == at then found = true end
    end
    if not found then return end
    for id in pairs(NS.packs) do
        if not ahead[id] and not keep[id] then
            NS.packs[id] = nil
            used[id] = true
        end
    end
    for id in pairs(NS.notes) do
        if not ahead[id] and not keep[id] then NS.notes[id] = nil end
    end
end

function Loader.resume()
    if job and job.parked then nextFrame() end
end

-- After a loading screen or a landing the client is busy enough.
function Loader.hold()
    local token = {}
    held = token
    after(SETTLE, function()
        if held ~= token then return end
        held = nil
        Loader.resume()
    end)
end

-- Stage of the guide on its way: 1 module, 2 tables, 3 opening, 4 first update.
function Loader.stage() return job and job.stage end

-- What is in memory, for /fg perf and the tests.
function Loader.list()
    local inUse, waiting = {}, {}
    for id in pairs(built) do inUse[#inUse + 1] = id end
    for id in pairs(NS.packs) do waiting[#waiting + 1] = id end
    table.sort(inUse)
    table.sort(waiting)
    return inUse, waiting
end

NS.on("PLAYER_REGEN_ENABLED", function() Loader.resume() end)
NS.on("PLAYER_CONTROL_GAINED", function() Loader.hold() end)
NS.on("PLAYER_ENTERING_WORLD", function() Loader.hold() end)
