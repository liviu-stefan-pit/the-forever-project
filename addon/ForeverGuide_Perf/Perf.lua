-- ForeverGuide performance readings: /fg perf on, play, /fg perf (plan §9).
--
-- Off by default and free when off: turning it on puts a timer around the functions that do
-- the work, turning it off puts the functions themselves back.

local NS = ForeverGuideNS
local safe = NS.safe

local Perf = { on = false }
NS.Perf = Perf

local STAGES = { "load module", "build guide", "open guide", "first update" }

local wrapped = {}  -- { table, name, function }
local sections, order
local frameAt, frameMs, worst, worstIn
local depth = 0
local now, clock

local function reset()
    sections, order = {}, {}
    frameAt, frameMs, worst, worstIn = nil, 0, 0, nil
    depth = 0
end
reset()

local function record(name, ms)
    local s = sections[name]
    if not s then
        s = { n = 0, total = 0, max = 0 }
        sections[name] = s
        order[#order + 1] = name
    end
    s.n, s.total = s.n + 1, s.total + ms
    if ms > s.max then s.max = ms end
    -- Everything in one frame has the same GetTime.
    local t = clock and clock() or s.n
    if t ~= frameAt then frameAt, frameMs = t, 0 end
    frameMs = frameMs + ms
    if frameMs > worst then worst, worstIn = frameMs, name end
end

-- What runs inside another timed function is part of that one's time.
local function timed(name, fn)
    return function(...)
        if depth > 0 then return fn(...) end
        depth = 1
        local label = type(name) == "function" and name() or name
        local start = now()
        local ok, a, b = pcall(fn, ...)
        record(label, now() - start)
        depth = 0
        if not ok then error(a, 0) end
        return a, b
    end
end

local function put(owner, name, label)
    local fn = rawget(owner, name)
    if not fn then return end -- rare code (NS.lazy): it goes again, and must not be kept here
    wrapped[#wrapped + 1] = { owner, name, fn }
    owner[name] = timed(label, fn)
end

function Perf.start()
    if Perf.on then return true end
    if type(debugprofilestop) ~= "function" then return false end
    now = debugprofilestop
    clock = type(GetTime) == "function" and GetTime or nil
    reset()
    put(NS.Progress, "recompute", "update")
    for _, name in ipairs({ "questAccepted", "questRemoved", "questTurnedIn", "tick", "undo", "skip", "start", "place" }) do
        put(NS.Progress, name, name)
    end
    put(NS.Loader, "step", function() return STAGES[NS.Loader.stage()] or "loader" end)
    Perf.on = true
    return true
end

function Perf.stop()
    for _, w in ipairs(wrapped) do w[1][w[2]] = w[3] end
    wrapped = {}
    Perf.on = false
end

-- KB of the guide's addons, as the client counts them; nil when it does not say.
function Perf.memory()
    local update = C_AddOns and C_AddOns.UpdateAddOnMemoryUsage or UpdateAddOnMemoryUsage
    local get = C_AddOns and C_AddOns.GetAddOnMemoryUsage or GetAddOnMemoryUsage
    safe(update)
    local total = safe(get, NS.name)
    if type(total) ~= "number" then return nil end
    local names = { "All", "Suggest", "Nav", "Planner", "Train", "Marks", "UI", "Commands", "Perf" }
    for _, name in ipairs(NS.Loader.loads) do names[#names + 1] = name end
    for _, name in ipairs(names) do
        local kb = safe(get, "ForeverGuide_" .. name)
        if type(kb) == "number" then total = total + kb end
    end
    return total
end

-- What the client's own profiler (the numbers of the AddOn list) says of each of our addons and of AdventureLog:
-- { { name, peak, average, slow }, ... } in ms, the slowest frame first; slow = frames over 5 ms. Empty when it does not say.
function Perf.addons()
    local metric = Enum and Enum.AddOnProfilerMetric
    local get = C_AddOnProfiler and C_AddOnProfiler.GetAddOnMetric
    local out = {}
    if type(metric) ~= "table" or type(get) ~= "function" then return out end
    local names = { NS.name, "AdventureLog" }
    for _, name in ipairs({ "Cold", "All", "Suggest", "Nav", "Planner", "Train", "Marks", "UI", "Commands", "Perf" }) do
        names[#names + 1] = "ForeverGuide_" .. name
    end
    for _, name in ipairs(NS.Loader.loads) do names[#names + 1] = "ForeverGuide_" .. name end
    local function value(name, key)
        local v = metric[key] and safe(get, name, metric[key])
        return type(v) == "number" and not NS.isSecret(v) and v or nil
    end
    for _, name in ipairs(names) do
        local peak = value(name, "PeakTime")
        if peak and peak > 0 then
            out[#out + 1] = { name = name, peak = peak, average = value(name, "SessionAverageTime"), slow = value(name, "CountTimeOver5Ms") }
        end
    end
    table.sort(out, function(a, b) return a.peak > b.peak end)
    return out
end

-- { worst, worstIn, sections = name -> { n, avg, max }, order, memory, mode, modules, built, ahead }
function Perf.report()
    local out = { worst = worst, worstIn = worstIn, sections = {}, order = order, memory = Perf.memory(),
        mode = NS.Loader.mode(), modules = NS.Loader.loads }
    for name, s in pairs(sections) do out.sections[name] = { n = s.n, avg = s.total / s.n, max = s.max } end
    out.built, out.ahead = NS.Loader.list()
    return out
end

function Perf.command(word)
    if word == "on" then
        if not Perf.start() then return NS.msg("this game has no profiling timer.") end
        return NS.msg("performance readings on. Play, then /fg perf. /fg perf off ends it.")
    elseif word == "off" then
        Perf.stop()
        return NS.msg("performance readings off.")
    end
    local r = Perf.report()
    NS.msg(string.format("memory %s, loading: %s, modules: %s", r.memory and string.format("%.0f KB", r.memory) or "?",
        r.mode or "nothing yet", #r.modules > 0 and table.concat(r.modules, ", ") or "none"))
    NS.msg("guides built: " .. table.concat(r.built, ", ") .. (#r.ahead > 0 and "; still ahead: " .. table.concat(r.ahead, ", ") or ""))
    local rows = Perf.addons()
    if rows[1] then NS.msg("slowest frame of each addon since login, by the game's profiler:") end
    for _, row in ipairs(rows) do
        NS.msg(string.format("  %s: %.1f ms at most, %s on average%s", row.name, row.peak,
            row.average and string.format("%.3f ms", row.average) or "?",
            row.slow and row.slow > 0 and string.format(", %d frames over 5 ms", row.slow) or ""))
    end
    if not Perf.on then return NS.msg("times are off: /fg perf on.") end
    NS.msg(string.format("worst frame %.2f ms%s", r.worst, r.worstIn and " (" .. r.worstIn .. ")" or ""))
    for _, name in ipairs(r.order) do
        local s = r.sections[name]
        NS.msg(string.format("  %s: %d times, %.3f ms on average, %.3f ms at most", name, s.n, s.avg, s.max))
    end
end
