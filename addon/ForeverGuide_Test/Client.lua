-- Helpers for checks: reads of the client that never raise an error.

local _, T = ...
local safe, isSecret = T.safe, T.isSecret

function T.num(v)
    return type(v) == "number" and not isSecret(v) and v == v and v ~= math.huge and v ~= -math.huge
end
local num = T.num

-- "C_Map.GetMapInfo" -> the value, nil when any part is missing.
function T.lookup(path)
    local v = _G
    for part in path:gmatch("[^%.]+") do
        if type(v) ~= "table" then return nil end
        v = v[part]
    end
    return v
end

-- Calls a client function by its path: nothing when it does not exist.
function T.call(path, ...)
    return safe(T.lookup(path), ...)
end

function T.inCombat()
    return safe(InCombatLockdown) == true
end

local function xy(pos)
    if type(pos) ~= "table" then return nil end
    if type(pos.GetXY) == "function" then return safe(pos.GetXY, pos) end
    return pos.x, pos.y
end

local function vec(x, y)
    return safe(CreateVector2D, x, y) or { x = x, y = y }
end

local function worldPos(id, nx, ny)
    local instance, pos = T.call("C_Map.GetWorldPosFromMapPos", id, vec(nx, ny))
    local x, y = xy(pos)
    return instance, x, y
end

-- A map's rect as plan §6.1 caches it: centre plus GetMapWorldSize. `ok` false: missing or zero.
function T.mapRect(id)
    local r = { id = id }
    local info = T.call("C_Map.GetMapInfo", id)
    if type(info) == "table" then r.name, r.parent = info.name, info.parentMapID end
    r.inst, r.cx, r.cy = worldPos(id, 0.5, 0.5)
    local _
    _, r.x00, r.y00 = worldPos(id, 0, 0)
    _, r.x11, r.y11 = worldPos(id, 1, 1)
    r.w, r.h = T.call("C_Map.GetMapWorldSize", id)
    r.ok = num(r.cx) and num(r.cy) and num(r.w) and num(r.h) and r.w > 0 and r.h > 0
    if r.ok then
        r.top, r.left = r.cx + r.h / 2, r.cy + r.w / 2
    end
    return r
end

-- Where the player is: best map, map position, world position, and how far the two are apart (yards).
function T.position()
    local p = {}
    p.map = T.call("C_Map.GetBestMapForUnit", "player")
    if num(p.map) then p.mx, p.my = xy((T.call("C_Map.GetPlayerMapPosition", p.map, "player"))) end
    p.x, p.y, p.z, p.inst = safe(UnitPosition, "player")
    p.facing = safe(GetPlayerFacing)
    if num(p.map) and num(p.mx) and num(p.my) and num(p.x) and num(p.y) then
        local r = T.mapRect(p.map)
        if r.ok then
            p.off = math.sqrt((r.top - r.h * p.my - p.x) ^ 2 + (r.left - r.w * p.mx - p.y) ^ 2)
        end
        p.rect = r
    end
    return p
end

-- True when the player is on this map or on a map inside it.
function T.onMap(id)
    local map = T.call("C_Map.GetBestMapForUnit", "player")
    for _ = 1, 8 do
        if not num(map) then return false end
        if map == id then return true end
        local info = T.call("C_Map.GetMapInfo", map)
        map = type(info) == "table" and info.parentMapID or nil
    end
    return false
end

-- Calls fn(event, ...) for the events the client knows, until the check is left.
function T.listen(env, events, fn)
    local f = CreateFrame("Frame")
    for _, e in ipairs(events) do
        if T.eventValid(e) then f:RegisterEvent(e) end
    end
    f:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(fn, event, ...)
        if not ok then T.logError("listener", err) end
    end)
    env.listeners[#env.listeners + 1] = f
    return f
end

-- Average milliseconds and KB of garbage of one call, over n calls.
function T.perf(fn, n)
    n = n or 100
    safe(collectgarbage, "collect")
    safe(collectgarbage, "stop")
    local kb = safe(collectgarbage, "count")
    local start = safe(debugprofilestop)
    local ok, err = pcall(function() for _ = 1, n do fn() end end)
    local stop = safe(debugprofilestop)
    local after = safe(collectgarbage, "count")
    safe(collectgarbage, "restart")
    if not ok then error(err, 0) end
    return {
        n = n,
        ms = num(start) and num(stop) and (stop - start) / n or nil,
        kb = num(kb) and num(after) and (after - kb) / n or nil,
    }
end

local function api(name)
    return (C_AddOns and C_AddOns[name]) or _G[name]
end

function T.loaded(addon)
    return safe(api("IsAddOnLoaded"), addon) and true or false
end

-- Memory in KB of every loaded ForeverGuide addon; the total leaves the test addons out.
function T.memory()
    safe(api("UpdateAddOnMemoryUsage"))
    local out, total = {}, 0
    local count = safe(api("GetNumAddOns"))
    for i = 1, num(count) and count or 0 do
        local name = safe(api("GetAddOnInfo"), i)
        if type(name) == "string" and not isSecret(name) and name:find("^ForeverGuide") and T.loaded(name) then
            local kb = safe(api("GetAddOnMemoryUsage"), name)
            if num(kb) then
                out[name] = kb
                if not name:find("^ForeverGuide_Test") then total = total + kb end
            end
        end
    end
    return total, out
end

-- One line of the performance log (§9): kept even when no check looks at it.
function T.samplePerf(tag)
    local row = {
        at = T.now(), tag = tag, level = (safe(UnitLevel, "player")), zone = (safe(GetZoneText)), fps = (safe(GetFramerate)),
        kb = (T.memory()), combat = T.inCombat(),
    }
    local metrics = Enum and Enum.AddOnProfilerMetric
    if type(metrics) == "table" then
        for _, key in ipairs({ "SessionAverageTime", "RecentAverageTime", "PeakTime", "CountTimeOver5Ms" }) do
            if metrics[key] then row[key] = T.call("C_AddOnProfiler.GetAddOnMetric", "ForeverGuide", metrics[key]) end
        end
    end
    local list = T.db.perf
    list[#list + 1] = T.clean(row)
    while #list > T.CAP.perf do table.remove(list, 1) end
end

-- A new worst frame of the guide is logged with the check that was on screen. The first look only learns the old one.
local peak
function T.watchPeak(id)
    local metric = Enum and Enum.AddOnProfilerMetric and Enum.AddOnProfilerMetric.PeakTime
    local now = metric and T.call("C_AddOnProfiler.GetAddOnMetric", "ForeverGuide", metric)
    if not num(now) then return end
    if peak and now > peak + 1 then T.samplePerf("peak " .. tostring(id)) end
    peak = now
end

-- Loads a load-on-demand addon and reports everything the Loader (§5.4) relies on.
function T.loadAddon(name)
    local load = api("LoadAddOn")
    local out = { combat = T.inCombat(), exists = type(load) == "function", events = 0 }
    local listener = CreateFrame("Frame")
    listener:RegisterEvent("ADDON_LOADED")
    listener:SetScript("OnEvent", function(_, _, which)
        if which == name then out.events = out.events + 1 end
    end)
    local start = safe(debugprofilestop)
    local ok, returned, reason = pcall(load, name)
    local stop = safe(debugprofilestop)
    listener:UnregisterEvent("ADDON_LOADED")
    out.ok, out.returned, out.reason, out.loaded = ok, returned, reason, T.loaded(name)
    out.ms = num(start) and num(stop) and stop - start or nil
    return out
end
