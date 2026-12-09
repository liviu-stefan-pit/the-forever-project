-- ForeverGuide loader (plan §5.4): only the guides this character plays stay in memory.
--
-- Every guide's file is part of the addon and runs at login, which leaves one builder function a guide (NS.packs). Getting
-- a guide takes a frame to build its tables and a frame for Progress to open it. Its builder is dropped as soon as it has
-- run; its tables go when the guide is left. Once the character's chain is known, the builders of every guide that is not
-- ahead on it are dropped too (Loader.settle), so what stays is the guide in play and the builders of what comes after.
--
-- A dropped guide comes back with a /reload: its file runs once per session.

local _, NS = ...

local SMALL = 30 -- tasks: such a guide builds in no time, a bigger one gets a frame of its own

-- The rest of it is rarely used: Cold/Cold.lua.
local Loader = NS.cold("Loader", { begin = 1, settle = 1, list = 1 })
NS.Loader = Loader

local built = {}  -- guide id -> its tables (what the builder returned)
local used = {}   -- guide id -> true: built or dropped, gone until a /reload
local failed = {} -- guide id -> true: its data is not in the addon
local began       -- the first guide was asked for
local job         -- { id, how, stage }: the guide on its way

-- Progress.opened(id, pack) and Progress.arrived(how) are called in a frame of their own.

local State = NS.State
local after = State.after

local function api(name)
    local fn = C_AddOns and C_AddOns[name]
    if type(fn) == "function" then return fn end
    fn = _G[name]
    return type(fn) == "function" and fn or nil
end

local function meta(id)
    return NS.data and NS.data.packs and NS.data.packs[id] or nil
end

Loader.inner = { api = api, meta = meta, built = built, used = used, failed = failed }

local function build(id)
    local pack = NS.packs[id]()
    NS.packs[id] = nil
    built[id], used[id] = pack, true
    return pack
end

-- One stage a frame. Building is no loading: it may happen in a fight.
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
    local id = job.id
    if job.stage == 2 then
        job.stage = 3
        build(id)
    elseif job.stage == 3 then
        job.stage = 4
        NS.Progress.opened(id, built[id])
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
    if not began then
        began = true
        Loader.begin()
    end
    if built[id] and not (job and job.id == id) then return built[id] end
    local m = meta(id)
    if not (job and job.id == id) then
        if failed[id] then return nil, "failed" end
        if used[id] and not NS.packs[id] then return nil, "reload" end
        if not NS.packs[id] and not built[id] then
            failed[id] = true
            NS.msg("the data of " .. (m and m[1] or id) .. " is missing: install ForeverGuide again.")
            return nil, "failed"
        end
        if NS.packs[id] and how ~= "early" and m and (m[5] or 0) <= SMALL then return build(id) end
        if NS.packs[id] and how == "early" then return nil, "wait" end
        -- One guide at a time: what is needed goes before what is only expected.
        if job and (how == "early" or (job.how == "asked" and how ~= "asked")) then return nil, "wait" end
        job = { id = id, how = how, stage = built[id] and 3 or 2 }
        nextFrame()
    elseif job.how == "early" or how == "asked" then
        job.how = how
    end
    return nil, "wait"
end

-- The guide on its way; nil when there is none.
function Loader.pending()
    return job and job.id or nil
end

-- Stage of the guide on its way: 2 tables, 3 opening, 4 first update.
function Loader.stage() return job and job.stage end

NS.on("PLAYER_REGEN_ENABLED", function() State.resume() end)
