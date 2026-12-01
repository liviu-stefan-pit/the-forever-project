-- The game test script (plan §13.1): its rules, a dry run of every session, and the document made from it.
--
--   lua5.1 addon/ForeverGuide_Test/tests/script.lua            checks everything, the document included
--   lua5.1 addon/ForeverGuide_Test/tests/script.lua --write    writes docs/FOREVER_GUIDE_INGAME_TESTS.md

local here = (arg and arg[0] or ""):match("^(.*)[/\\]") or "."
local ROOT = here .. "/.."
local DOC = ROOT .. "/../../docs/FOREVER_GUIDE_INGAME_TESTS.md"
local failures = 0
local function check(cond, name)
    if not cond then
        failures = failures + 1
        io.write("FAIL ", name, "\n")
    end
end
local function read(path)
    local f = assert(io.open(path, "rb"), path)
    local s = f:read("*a"):gsub("\r\n", "\n")
    f:close()
    return s
end

-- A client just big enough: frames that do nothing, timers that run at once when asked.
local char, timers
local function widget()
    local w = { shown = true, text = "", scripts = {} }
    local m = {
        CreateTexture = widget, CreateFontString = widget,
        SetText = function(s, t) s.text = t end, GetText = function(s) return s.text end,
        SetScript = function(s, n, fn) s.scripts[n] = fn end, IsShown = function(s) return s.shown end,
        Show = function(s) local was = s.shown s.shown = true if not was and s.scripts.OnShow then s.scripts.OnShow(s) end end,
        Hide = function(s) local was = s.shown s.shown = false if was and s.scripts.OnHide then s.scripts.OnHide(s) end end,
    }
    return setmetatable(w, { __index = function(_, k) return m[k] or (type(k) == "string" and k:match("^%u") and function() end) or nil end })
end
CreateFrame = function(_, name)
    local f = widget()
    if name then _G[name] = f end
    return f
end
UIParent = widget()
UnitName = function() return "Tester" end
UnitLevel = function() return char.level end
UnitRace = function() return char.race, char.race, 2 end
UnitClass = function() return "Warrior", "WARRIOR", 1 end
UnitFactionGroup = function() return char.faction or "Horde" end
GetZoneText = function() return "Somewhere" end
InCombatLockdown = function() return false end
C_Map = { GetBestMapForUnit = function() return char.map end }
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
ReloadUI = function() end
SlashCmdList = {}
time = function() return 1796000000 end

local files = {}
for line in io.lines(ROOT .. "/ForeverGuide_Test.toc") do
    local f = line:gsub("%s+$", "")
    if f:match("%.lua$") then files[#files + 1] = (f:gsub("\\", "/")) end
end
local saved
local function load(who, account, db)
    char, timers = who, {}
    ForeverGuideTestFrame = nil
    local T = {}
    for _, f in ipairs(files) do assert(loadfile(ROOT .. "/" .. f))("ForeverGuide_Test", T) end
    T.account = account
    T.db = db or { results = {}, notes = {}, errors = {}, perf = {}, session = 1 }
    T.unsaved, T.ready = 0, true
    return T
end

-- Rules --------------------------------------------------------------------------------------

local T = load({ level = 20, race = "Orc", map = 1411 }, { done = {}, tried = {} })
check(#T.sessions <= 6, "six sessions at most")
local where, minutes, must, new = {}, 0, 0, 0
for n, s in ipairs(T.sessions) do
    minutes = minutes + s.minutes
    if not s.optional then must = must + s.minutes end
    if s.new then new = new + 1 end
    for k, step in ipairs(s.steps) do
        local name = "session " .. n .. " step " .. k
        check(step.Do and step.See and #T.plain(step.Do) <= 260 and #T.plain(step.See) <= 110, name .. ": short texts")
        local asks = false
        for _, list in ipairs({ step[1], step.with or {} }) do
            for _, id in ipairs(list) do
                local c = T.byId[id]
                check(c ~= nil, name .. ": " .. id .. " exists")
                if c then
                    check(not where[id] or c.each or (T.sessions[where[id]].new and s.new), id .. " is in one session only")
                    where[id] = n
                    if list == step[1] and c.ask then asks = true end
                    if list ~= step[1] then check(c.measure and not c.ask, id .. " can be measured in the background") end
                end
            end
        end
        check(asks == (step.See:sub(-1) == "?"), name .. ": a question when, and only when, Yes and No are asked")
        for _, bad in ipairs({ "p%d+%.", "phase", "budget", "KB", "module", "combat", "API", "nil" }) do
            check(not (step.Do .. step.See):find(bad), name .. ": no developer word " .. bad)
        end
    end
end
for _, c in ipairs(T.checks) do
    check(c.auto or where[c.id], c.id .. " is in a session")
end
check(must <= 90, "under 90 minutes without the optional sessions (" .. must .. ")")

-- Every button and command in the script exists.
local code, commands = "", read(ROOT .. "/Window.lua") .. read(ROOT .. "/../ForeverGuide/Core.lua")
for _, f in ipairs({ "/Window.lua", "/../ForeverGuide_UI/Frame.lua", "/../ForeverGuide_UI/Panel.lua", "/../ForeverGuide_UI/View.lua" }) do code = code .. read(ROOT .. f) end
for n, s in ipairs(T.sessions) do
    for k, step in ipairs(s.steps) do
        local both = step.Do .. step.See
        for b in both:gmatch("%*%*(.-)%*%*") do check(code:find('"' .. b .. '"', 1, true), "button " .. b .. " exists (session " .. n .. " step " .. k .. ")") end
        for c in both:gmatch("`(.-)`") do check(c == "/reload" or commands:find('"' .. c .. '"', 1, true), "command " .. c .. " exists") end
    end
end
check(code:find('"Window size: "', 1, true), "the menu has Window size")

-- Dry run: every session as a character that fits, every check answered -------------------------

local function play(who, want, account)
    local T = load(who, account)
    local done, steps = {}, 0
    for _, c in ipairs(T.checks) do
        -- The client is not there: a check sees what it waits for at its second look.
        if c.measure then
            c.measure = function(env)
                env.mem.look = (env.mem.look or 0) + 1
                if env.mem.look < 2 then return nil, nil, "Waiting." end
                return true, { ok = true }
            end
        end
        c.here, c.start, c.stop = nil, nil, nil
    end
    T.showWindow()
    local win = ForeverGuideTestFrame
    if not T.current then T.advance() end
    while T.current and steps < 200 do
        steps = steps + 1
        local n, k = T.session, T.stepNo
        local name = "session " .. tostring(n) .. " step " .. tostring(k)
        done[n or 0] = true
        local s = n and T.sessions[n]
        check(s, name .. ": " .. T.current.id .. " comes from the script")
        check(s and win.progress.text == "Session " .. n .. ", step " .. k .. " of " .. #s.steps, name .. ": the window counts as the document does")
        check(s and win.body.text == T.plain(s.steps[k].Do) and win.ask.text == T.plain(s.steps[k].See), name .. ": the window says what the document says")
        local id = T.current.id
        if steps == 3 then -- a reload in the middle: it goes on at the same step
            T.leaveCurrent()
            T.advance()
            check(T.current and T.current.id == id, name .. ": goes on where it stopped")
        end
        for _ = 1, 4 do
            if T.current and T.current.id == id then T.tick() end
        end
        if T.current and T.current.id == id then
            check(T.current.ask ~= nil and T.canSayYes(), name .. ": can be answered")
            T.yes()
        end
        check(T.db.results[id] and T.db.results[id].s == "pass", name .. ": " .. id .. " is recorded")
    end
    check(steps < 200 and not T.current, "it ends")
    for _, n in ipairs(want) do check(done[n], "a " .. who.race .. " of level " .. who.level .. " plays session " .. n) end
    check(win.title.text == "Finished", "and it says so")
    for n in pairs(done) do
        for _, step in ipairs(T.sessions[n] and T.sessions[n].steps or {}) do
            for _, id in ipairs(step.with or {}) do check(account.done[id], id .. " is measured in the background") end
        end
    end
    return T, win.body.text
end
local account = { done = {}, tried = {} }
local _, last = play({ level = 20, race = "Tauren", map = 1413 }, { 1 }, account)
check(last:find("session 2, a new Orc Warrior", 1, true) and last:find("session 3", 1, true), "it says who comes next: " .. last)
play({ level = 1, race = "Orc", map = 1411 }, { 2 }, account)
play({ level = 1, race = "Skyborne", map = 2521 }, { 3, 4 }, account)
play({ level = 37, race = "Troll", map = 2548 }, { 5 }, account)
local _, final = play({ level = 45, race = "Undead", map = 1420 }, { 6 }, account)
check(final:find("tests done", 1, true) and not final:find("Next: ", 1, true), "nothing is left at the end: " .. final)

-- The document -------------------------------------------------------------------------------

local L = {}
local function add(s) L[#L + 1] = s end
add("# ForeverGuide: the game tests")
add("")
add("<!-- Made from addon/ForeverGuide_Test/Script.lua: lua5.1 addon/ForeverGuide_Test/tests/script.lua --write -->")
add("")
add(("**%d sessions, about %d minutes** (%d more if you have the optional characters). You create **%d new characters**. Nothing has to be copied or"):format(
    #T.sessions, must, minutes - must, new))
add("photographed: a small window in the game shows these same steps, one at a time, and writes your answers to a file that Claude reads.")
add("")
add("## Before you start")
add("")
add("1. Close the game.")
add("2. If Claude has not linked the addon to the game yet, run this in the project's `web` folder: `npm run addon:link`")
add("3. Start the game. On the character screen click **AddOns** and tick every line that starts with **ForeverGuide**.")
add("   If they are marked as out of date, also tick *Load out of date AddOns*.")
add("4. Switch off other leveling guides for the test, so that only one arrow is on the screen.")
add("")
add("## How it works")
add("")
add("- Log in with the character of the session. After a few seconds a window opens on the right: *Session 1, step 1 of " .. #T.sessions[1].steps .. "*.")
add("  Not there? Type `/fgtest` and press Enter.")
add("- **Do** what it says. A question: click **Yes** or **No**. No question: it goes on by itself.")
add("- Nothing happens although you did it? Click **Does not work**. Cannot do it now? Click **Skip for now**. Neither stops the rest.")
add("- Something looks odd? Write a few words in the note line and press Enter.")
add("- At the end of a session click **Save** (the screen reloads), then log out. You can stop at any step and go on later.")
add("")
for n, s in ipairs(T.sessions) do
    add(("## Session %d%s: %s"):format(n, s.optional and " (optional)" or "", s.title))
    add("")
    add(("> About %d minutes. %s"):format(s.minutes, s.need))
    add("")
    add("| Step | Do | You should see |")
    add("|---|---|---|")
    for k, step in ipairs(s.steps) do
        add(("| %d | %s | %s |"):format(k, step.Do, step.See:sub(-1) == "?" and step.See .. " **Yes** / **No**" or step.See))
    end
    add(("| End | Click **Save**, then log out. | The window said *Finished*%s |"):format(n == 1 and " and which session comes next." or "."))
    add("")
end
add("## Last: the two addons")
add("")
add("GuideWebExport is part of AdventureLog now. Claude puts the new AdventureLog into the game first; the game must be closed for that.")
add("")
add("1. On the character screen click **AddOns** and tick **AdventureLog** and **GuideWebExport**. ForeverGuide should show the round icon with the F.")
add("2. Log in with any character. The chat says that GuideWebExport is now part of this addon. Log out, then close the game.")
add("3. Delete the folder `GuideWebExport` in `Interface\\AddOns`.")
add("4. Start the game and log in with the same character. Type `/gwe`, then `/adv`, then `/reload`. Log out.")
add("")
add("## When you are done")
add("")
add("1. Click **Save** on the last character and log out of the game normally.")
add("2. Tell Claude: **tests done**. Nothing else is needed.")
add("3. You may delete the new characters. To get rid of the test window, untick **ForeverGuide test recorder** in the AddOns list.")
add("")
add("**If something goes wrong.** An error window of the game: close it and go on, it is recorded. The test window is missing: type `/fgtest`. Still missing:")
add("check the AddOns list. The game crashed: log in again, it goes on where you last saved. The guide's window is missing: type `/fg`.")
add("")
add("## For Claude")
add("")
add("After \"tests done\": `npm run addon:results` in `web/` (`-- --id <check>`, `-- --errors`, `-- --perf`). It only reads. Character names are folder names:")
add("do not print or commit them, and commit nothing from the game folder. Write the answers into the plan (§2, §9, §13). Checks without a step run by themselves.")
add("New checks: `addon/ForeverGuide_Test/README.md`, then a step in `Script.lua`, then `--write`.")
add("")
for n, s in ipairs(T.sessions) do
    local parts = {}
    for k, step in ipairs(s.steps) do
        local ids = { unpack(step[1]) }
        for _, id in ipairs(step.with or {}) do ids[#ids + 1] = id end
        parts[#parts + 1] = k .. ": " .. table.concat(ids, " ")
    end
    add(("- Session %d: %s"):format(n, table.concat(parts, "; ")))
end
local auto = {}
for _, c in ipairs(T.checks) do if c.auto then auto[#auto + 1] = c.id end end
add("- By itself: " .. table.concat(auto, " "))
local text = table.concat(L, "\n") .. "\n"
if arg[1] == "--write" then
    local f = assert(io.open(DOC, "wb"))
    f:write(text)
    f:close()
else
    check(read(DOC) == text, "docs/FOREVER_GUIDE_INGAME_TESTS.md is out of date: lua5.1 addon/ForeverGuide_Test/tests/script.lua --write")
end
io.write(failures == 0 and "OK\n" or ("FAILED " .. failures .. "\n"))
os.exit(failures == 0 and 0 or 1)
