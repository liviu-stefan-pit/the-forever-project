-- ForeverGuide test recorder (development only, never in a release zip).
-- Walks a tester through the checks of docs/FOREVER_GUIDE_INGAME_TESTS.md and writes the answers to
-- ForeverGuideTestDB; `npm run addon:results` reads the file. How to add a check: README.md here.
--
-- Core: saved data with size caps and no player names, the check list, the error log.
-- A check that breaks is recorded as "error" and the next one runs.

local ADDON_NAME, T = ...

T.name = ADDON_NAME
T.SCHEMA = 1
T.CAP = { string = 300, note = 500, error = 1200, entries = 80, depth = 5, data = 6000, total = 150000, errors = 50, perf = 40 }

function T.msg(text)
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage("|cffe0b85aForeverGuide test:|r " .. tostring(text))
    end
end

-- pcall returning up to 8 results, or nothing on error.
function T.safe(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e, f, g, h = pcall(fn, ...)
    if ok then return a, b, c, d, e, f, g, h end
    return nil
end
local safe = T.safe

function T.isSecret(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, v)
    return ok and secret and true or false
end
local isSecret = T.isSecret

function T.eventValid(name)
    if type(C_EventUtils) ~= "table" or type(C_EventUtils.IsEventValid) ~= "function" then return true end
    return safe(C_EventUtils.IsEventValid, name) and true or false
end

function T.after(seconds, fn)
    if C_Timer and type(C_Timer.After) == "function" then C_Timer.After(seconds, fn) else fn() end
end

function T.now()
    return type(time) == "function" and time() or 0
end

-- The guide addon's namespace, nil when it is missing or broken.
function T.guide()
    return type(ForeverGuideNS) == "table" and ForeverGuideNS or nil
end

-- What may be stored ------------------------------------------------------------

local words -- the parts of this character's name

local function nameWords()
    local out = {}
    local function add(v)
        if type(v) ~= "string" or isSecret(v) or v == UNKNOWNOBJECT then return end
        for w in v:gmatch("[^%s%-]+") do
            if #w >= 2 then out[#out + 1] = w end
        end
    end
    local first, second = safe(UnitName, "player")
    add(first)
    add(second)
    add((safe(GetUnitName, "player", true)))
    table.sort(out, function(a, b) return #a > #b end)
    return out
end

-- Takes the character's name and any player id out of a text.
function T.scrub(s)
    if not words then
        local found = nameWords()
        if #found > 0 then words = found end
    end
    for _, w in ipairs(words or {}) do
        local pattern = w:gsub("%p", "%%%0")
        if w:match("^%a+$") then pattern = "%f[%a]" .. pattern .. "%f[%A]" end
        s = s:gsub(pattern, "<me>")
    end
    return (s:gsub("Player%-%d+%-%x+", "<player>"))
end

local function text(s, cap)
    s = T.scrub(s)
    if #s > cap then s = s:sub(1, cap) .. "..." end
    return s
end

-- A copy of v that can be saved and read back: no secrets, functions, loops, infinities or names.
function T.clean(v, depth)
    depth = depth or 0
    if isSecret(v) then return "SECRET" end
    local kind = type(v)
    if kind == "string" then return text(v, T.CAP.string) end
    if kind == "boolean" or kind == "nil" then return v end
    if kind == "number" then
        if v ~= v or v == math.huge or v == -math.huge then return tostring(v) end
        return math.floor(v * 10000 + 0.5) / 10000
    end
    if kind ~= "table" then return kind end
    if depth >= T.CAP.depth then return "table" end
    local out, n = {}, 0
    for k, item in pairs(v) do
        n = n + 1
        if n > T.CAP.entries then
            out["..."] = true
            break
        end
        if not isSecret(k) then
            out[type(k) == "number" and k or text(tostring(k), 80)] = T.clean(item, depth + 1)
        end
    end
    return out
end

-- Rough size in characters of a cleaned value.
function T.size(v)
    if type(v) ~= "table" then return #tostring(v) end
    local n = 2
    for k, item in pairs(v) do n = n + #tostring(k) + 6 + T.size(item) end
    return n
end

function T.note(id, value)
    value = type(value) == "string" and value:match("^%s*(.-)%s*$") or ""
    local clean = value ~= "" and text(value, T.CAP.note) or nil
    if T.db.notes[id] ~= clean then
        T.db.notes[id] = clean
        T.unsaved = T.unsaved + 1
    end
end

-- Errors -------------------------------------------------------------------------

local early = {} -- errors before the saved data is there

-- One row per different message, with a count.
function T.logError(where, message)
    if isSecret(message) then message = "SECRET" end
    message = text(tostring(message), T.CAP.error)
    if not T.db then
        if #early < 10 then early[#early + 1] = { where, message } end
        return
    end
    local list = T.db.errors
    for _, e in ipairs(list) do
        if e.msg == message then
            e.n = e.n + 1
            e.last = T.now()
            return
        end
    end
    if #list >= T.CAP.errors then
        T.db.errorsDropped = (tonumber(T.db.errorsDropped) or 0) + 1
        return
    end
    list[#list + 1] = {
        msg = message, where = where, n = 1, at = T.now(), last = T.now(),
        check = T.current and T.current.id or nil,
        level = T.clean((safe(UnitLevel, "player"))), zone = T.clean((safe(GetZoneText))),
    }
end

-- Lua errors of our addons, whoever calls them. The client's own handler still runs.
local function hookErrors()
    if type(geterrorhandler) ~= "function" or type(seterrorhandler) ~= "function" then return end
    local old = safe(geterrorhandler)
    safe(seterrorhandler, function(message, ...)
        pcall(function()
            if isSecret(message) then return end
            local stack = type(debugstack) == "function" and debugstack(3) or ""
            local both = tostring(message) .. "\n" .. tostring(stack)
            if both:find("ForeverGuide", 1, true) then T.logError("lua", both) end
        end)
        if type(old) == "function" then return old(message, ...) end
    end)
end

-- The guide runs its event handlers through NS.safe, which swallows errors. Here they are logged too;
-- without this addon nothing in the guide changes.
local function hookGuide()
    local NS = T.guide()
    if not NS or type(NS.safe) ~= "function" then return end
    NS.safe = function(fn, ...)
        if type(fn) ~= "function" then return nil end
        local ok, a, b, c, d, e, f, g, h = pcall(fn, ...)
        if ok then return a, b, c, d, e, f, g, h end
        pcall(T.logError, "guide event", a)
        return nil
    end
end

-- Checks -------------------------------------------------------------------------

T.checks, T.byId = {}, {}

-- See README.md. A wrong definition is logged and left out.
function T.add(check)
    local ok = type(check) == "table" and type(check.id) == "string" and type(check.phase) == "string"
        and type(check.title) == "string" and not T.byId[check.id]
        and (type(check.measure) == "function" or (type(check.ask) == "string" and not check.auto))
        and (check.auto or type(check.text) == "string")
    if not ok then
        T.logError("check", "bad or duplicate check " .. tostring(type(check) == "table" and check.id or check))
        return false
    end
    T.byId[check.id] = check
    T.checks[#T.checks + 1] = check
    return true
end

-- Saved data -----------------------------------------------------------------------

local function need(t, key)
    if type(t[key]) ~= "table" then t[key] = {} end
end

local function initDB()
    if type(ForeverGuideTestDB) ~= "table" then ForeverGuideTestDB = {} end
    if type(ForeverGuideTestAccount) ~= "table" then ForeverGuideTestAccount = {} end
    local db, account = ForeverGuideTestDB, ForeverGuideTestAccount
    for _, key in ipairs({ "results", "notes", "errors", "perf" }) do need(db, key) end
    need(account, "done") -- check id -> true: passed on some character (no names)
    need(account, "tried") -- check id -> true: answered on some character
    db.schema = T.SCHEMA
    db.session = (tonumber(db.session) or 0) + 1
    -- Damaged rows never stop the recorder.
    for id, r in pairs(db.results) do
        if type(r) ~= "table" or type(r.s) ~= "string" then db.results[id] = nil end
    end
    for i = #db.errors, 1, -1 do
        local e = db.errors[i]
        if type(e) ~= "table" or type(e.n) ~= "number" then table.remove(db.errors, i) end
    end
    T.db, T.account, T.unsaved = db, account, 0
    for _, e in ipairs(early) do T.logError(e[1], e[2]) end
end

-- Who and what is being tested, and the list of checks for the reader.
function T.describe()
    local race, raceFile, raceID = safe(UnitRace, "player")
    local class, classFile = safe(UnitClass, "player")
    local version, build, _, toc = safe(GetBuildInfo)
    local meta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    T.db.me = T.clean({
        race = race, raceFile = raceFile, raceID = raceID, class = class, classFile = classFile,
        level = (safe(UnitLevel, "player")), faction = (safe(UnitFactionGroup, "player")),
    })
    T.db.client = T.clean({
        version = version, build = build, toc = toc, project = WOW_PROJECT_ID, locale = (safe(GetLocale)),
        guide = (safe(meta, "ForeverGuide", "Version")), test = (safe(meta, T.name, "Version")),
    })
    T.db.at = T.now()
    T.db.catalog = {}
    for i, c in ipairs(T.checks) do
        T.db.catalog[c.id] = { n = i, phase = c.phase, title = c.title, who = c.who, fits = T.fits(c), auto = c.auto }
    end
end

local frame = CreateFrame("Frame")
T.frame = frame
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT", "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN" }) do
    if T.eventValid(e) then frame:RegisterEvent(e) end
end
frame:SetScript("OnEvent", function(self, event, arg1, arg2)
    if event == "ADDON_LOADED" then
        if arg1 ~= T.name then return end
        self:UnregisterEvent("ADDON_LOADED")
        initDB()
        hookGuide()
    elseif event == "PLAYER_ENTERING_WORLD" then
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
        if T.db then T.after(3, T.begin) end
    elseif event == "PLAYER_LOGOUT" then
        if T.db then
            if T.keepNote then pcall(T.keepNote) end
            T.db.at = T.now()
        end
    elseif not isSecret(arg1) and tostring(arg1):find("ForeverGuide", 1, true) then
        T.logError(event, tostring(arg1) .. ": " .. tostring(isSecret(arg2) and "SECRET" or arg2))
    end
end)
hookErrors()
