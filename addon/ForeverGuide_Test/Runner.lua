-- Which check is next, running it, keeping the answer. No widgets here: Window.lua shows it.
--
-- Statuses: pass, fail, info (a fact without right or wrong), error (the check itself broke), skip.

local _, T = ...
local safe = T.safe

local MEASURED = { pass = true, fail = true, info = true }
local AGAIN = { skip = true, fail = true, error = true }

-- Can this character do the check at all? A fit function that breaks does not hide its check.
function T.fits(c)
    if type(c.fit) ~= "function" then return true end
    local ok, fits = pcall(c.fit)
    if not ok then
        T.logError("fit " .. c.id, fits)
        return true
    end
    return fits and true or false
end

function T.isHere(c)
    if type(c.here) ~= "function" then return true end
    local ok, here = pcall(c.here)
    return not ok or (here and true or false)
end

-- Still to do on this character?
function T.isOpen(c)
    local r = T.db.results[c.id]
    if r then return r.redo == true end
    return c.each or not T.account.done[c.id]
end

-- done, total of the checks that need the player, on this character.
function T.progress()
    local done, total = 0, 0
    for _, c in ipairs(T.checks) do
        if not c.auto and T.fits(c) then
            total = total + 1
            if not T.isOpen(c) then done = done + 1 end
        end
    end
    return done, total
end

-- Results ------------------------------------------------------------------------

local function storedData()
    local n = 0
    for _, r in pairs(T.db.results) do n = n + (tonumber(r.size) or 0) end
    return n
end

function T.record(c, status, data, by)
    local old = T.db.results[c.id]
    local r = {
        s = status, by = by, at = T.now(), n = (old and tonumber(old.n) or 0) + 1, session = T.db.session,
        level = T.clean((safe(UnitLevel, "player"))), zone = T.clean((safe(GetZoneText))),
        map = T.clean((T.call("C_Map.GetBestMapForUnit", "player"))), build = T.db.client and T.db.client.build or nil,
        combat = T.inCombat() or nil,
    }
    T.db.results[c.id] = nil
    if data ~= nil then
        local ok, clean = pcall(T.clean, data)
        local size = ok and T.size(clean) or 0
        if not ok then
            r.data = "not storable"
        elseif size > T.CAP.data or storedData() + size > T.CAP.total then
            r.data = "dropped: " .. size .. " characters, over the size cap"
        else
            r.data, r.size = clean, size
        end
    end
    T.db.results[c.id] = r
    if status ~= "skip" then
        T.account.tried[c.id] = true
        T.account.done[c.id] = (status == "pass" or status == "info") and true or nil
    end
    if not c.auto then T.unsaved = T.unsaved + 1 end
    return r
end

-- Runs measure safely: nil = not yet (with a hint), else a status and its data.
function T.runMeasure(c, env)
    local ok, status, data, hint = pcall(c.measure, env)
    if not ok then
        T.logError("check " .. c.id, status)
        return "error", { error = status }
    end
    if status == nil then return nil, nil, hint end
    if status == true then status = "pass" elseif status == false then status = "fail" end
    if not MEASURED[status] then return "error", { error = "status " .. tostring(status) } end
    return status, data
end

local function newEnv()
    return { mem = {}, listeners = {} }
end

local function leave(c, env)
    if type(c.stop) == "function" then
        local ok, err = pcall(c.stop, env)
        if not ok then T.logError("stop " .. c.id, err) end
    end
    for _, f in ipairs(env.listeners) do safe(f.UnregisterAllEvents, f) end
    env.listeners = {}
end

-- The checks that a step of the script measures in the background (Script.lua: with).
local beside = {}
local function besideStart(step)
    for _, id in ipairs(step and step.with or {}) do
        local c = T.byId[id]
        if c and c.measure and T.isOpen(c) and T.fits(c) then
            local env = newEnv()
            if type(c.start) ~= "function" or pcall(c.start, env) then beside[#beside + 1] = { c, env } end
        end
    end
end
local function besideTick()
    for i = #beside, 1, -1 do
        local c, env = beside[i][1], beside[i][2]
        local status, data
        if T.isHere(c) then status, data = T.runMeasure(c, env) end
        if status then
            table.remove(beside, i)
            leave(c, env)
            T.record(c, status, data, "auto")
        end
    end
end
local function besideStop()
    for _, b in ipairs(beside) do leave(b[1], b[2]) end
    beside = {}
end

-- Checks that need nothing from the player: one at a time so that no frame is long, never in combat,
-- again in every session.
function T.runAuto(finished)
    local i = 0
    local function step()
        if T.inCombat() then return T.after(5, step) end
        local c
        repeat
            i = i + 1
            c = T.checks[i]
        until not c or (c.auto and T.fits(c))
        if not c then return finished() end
        local env = newEnv()
        local status, data = T.runMeasure(c, env)
        leave(c, env)
        T.record(c, status or "info", data, "auto")
        T.after(0.1, step)
    end
    step()
end

-- The check on screen -----------------------------------------------------------------

T.history = {} -- checks answered in this session, for "Previous"

-- False when its start function broke: recorded, and the caller goes on.
local function activate(c)
    T.current, T.env, T.hint, T.measured = c, newEnv(), nil, nil
    besideStart(T.step)
    if type(c.start) ~= "function" then return true end
    local ok, err = pcall(c.start, T.env)
    if ok then return true end
    T.logError("start " .. c.id, err)
    T.leaveCurrent()
    T.record(c, "error", { error = err }, "auto")
    return false
end

function T.leaveCurrent()
    local c, env = T.current, T.env
    T.current, T.env, T.hint, T.measured = nil, nil, nil, nil
    besideStop()
    if c then leave(c, env) end
end

-- The first open check that can be done here, else the first open one anywhere.
local function nextCheck()
    T.session, T.stepNo, T.step = nil, nil, nil
    if T.nextStep then -- the script decides
        local c
        T.session, T.stepNo, T.step, c = T.nextStep()
        return c
    end
    local far
    for _, c in ipairs(T.checks) do
        if not c.auto and T.isOpen(c) and T.fits(c) then
            if T.isHere(c) then return c end
            far = far or c
        end
    end
    return far
end

function T.advance()
    T.leaveCurrent()
    local c = nextCheck()
    while c and not activate(c) do c = nextCheck() end
    if T.refresh then T.refresh() end
end

function T.finish(status, data, by)
    local c = T.current
    if not c then return end
    T.record(c, status, data, by)
    T.history[#T.history + 1] = c
    T.last = c
    T.advance()
end

-- Every half second while the window is open.
function T.tick()
    local c = T.current
    if not c then return end
    besideTick()
    pcall(T.watchPeak, c.id)
    if not T.isHere(c) then
        T.hint = c.go or "You are not in the right place yet."
    elseif c.measure and not T.measured then
        local status, data, hint = T.runMeasure(c, T.env)
        T.hint = hint
        if status and c.ask and (status == "pass" or status == "info") then
            T.measured, T.hint = { status, data }, nil
        elseif status then
            return T.finish(status, data, "auto")
        end
    else
        T.hint = nil
    end
    if T.refresh then T.refresh() end
end

-- Yes is only for what eyes must judge; a measured check answers for itself.
function T.canSayYes()
    local c = T.current
    return c ~= nil and c.ask ~= nil and T.isHere(c) and (not c.measure or T.measured ~= nil)
end

function T.yes()
    if T.canSayYes() then T.finish("pass", T.measured and T.measured[2], "player") end
end

function T.no()
    local c = T.current
    if not c or not T.isHere(c) then return end
    T.finish("fail", T.measured and T.measured[2] or { waiting = T.hint, mem = T.env.mem }, "player")
end

function T.skip()
    local c = T.current
    if not c then return end
    local old = T.db.results[c.id]
    if old and old.s ~= "skip" then
        old.redo = nil -- an earlier answer stays
        T.unsaved = T.unsaved + 1
    else
        T.record(c, "skip", nil, "player")
    end
    T.history[#T.history + 1] = c
    T.last = c
    T.advance()
end

-- Back to the last answered check, to answer it again.
function T.previous()
    local c = table.remove(T.history)
    if not c then return end
    T.leaveCurrent()
    T.session, T.stepNo, T.step = nil, nil, nil
    if T.db.results[c.id] then T.db.results[c.id].redo = true end
    for n, s in ipairs(T.sessions or {}) do
        local ok, fits = pcall(s.fit)
        for k, step in ipairs(ok and fits and not T.session and s.steps or {}) do
            for _, id in ipairs(step[1]) do
                if id == c.id then T.session, T.stepNo, T.step = n, k, step end
            end
        end
    end
    if not activate(c) then T.advance() end
    if T.refresh then T.refresh() end
end

-- Skipped, failed and broken checks of this character, to do again.
function T.repeatable()
    local list = {}
    for _, c in ipairs(T.checks) do
        local r = T.db.results[c.id]
        if not c.auto and r and AGAIN[r.s] and T.fits(c) then list[#list + 1] = c end
    end
    return list
end

function T.repeatAll()
    for _, c in ipairs(T.repeatable()) do T.db.results[c.id].redo = true end
    T.advance()
end

-- Who else is needed: the checks no character answered yet and this one cannot do.
function T.otherCharacters()
    local out, seen = {}, {}
    for _, c in ipairs(T.checks) do
        local who = c.who or "another character"
        if not T.account.tried[c.id] and not T.fits(c) and not seen[who] then
            seen[who] = true
            out[#out + 1] = who
        end
    end
    return out
end

-- The client writes saved data only on /reload or logout.
function T.save()
    pcall(T.describe)
    pcall(T.samplePerf, "save")
    if not pcall(T.lookup("C_UI.Reload") or ReloadUI) then T.msg("type /reload and press Enter to save.") end
end

-- Three seconds after the world is there.
function T.begin()
    T.describe()
    T.runAuto(function()
        pcall(T.samplePerf, "login")
        T.ready = true
        if not T.db.closed then T.showWindow() end
        T.msg("ready. /fgtest opens the window.")
    end)
end
