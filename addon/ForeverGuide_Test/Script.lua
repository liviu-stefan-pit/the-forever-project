-- The game test script (plan §13.1): which checks, on which character, in which order and in which words. The window shows it, and
-- tests/script.lua writes docs/FOREVER_GUIDE_INGAME_TESTS.md from it, so the two always say the same.
--
-- A step: { checks done one after another, Do = what to do, See = what should happen (a Yes / No question when a check asks one),
-- with = checks that are measured in the background of it }. Words in **bold** are buttons, `so` is typed.

local _, T = ...
local safe = T.safe

local function level()
    local l = safe(UnitLevel, "player")
    return T.num(l) and l or 0
end
local function horde() return safe(UnitFactionGroup, "player") ~= "Alliance" end
local function orc()
    local _, token = safe(UnitRace, "player")
    return token == "Orc"
end

T.sessions = {
    {
        title = "A Horde character you already have, level 12 to 59", short = "a Horde character of level 12 to 59 that you already have", minutes = 40,
        fit = function() return horde() and level() >= 12 and level() < 60 end,
        need = "Use an existing one, best one that knows two flight paths. Do not create one for this. Stand outdoors, near a town, with easy monsters and quest givers around.",
        steps = {
            { { "p3b.window" }, Do = "Read this window. You can drag it. The X closes it, and `/fgtest` opens it again.", See = "Can you read everything in this window?" },
            { { "p3.load.calm", "p4.load.login", "p4.memory", "p4.update", "p4.load.calm", "p5.cost", "p6.cost", "p7.cost", "p8.cost" },
                Do = "Stand still and wait. Do not fight. The game may stop for an instant.", See = "It goes on by itself after about half a minute." },
            { { "p8.window" }, Do = "Look at the window of the guide on the left. Scroll it with the mouse wheel if there is more. If it is not there, type `/fg`.",
                See = "Can you read it, and is it clear what to do next?" },
            { { "p5.detect" }, Do = "Read the last chat line of the test. It names the starting zone you played and the guide that fits you.",
                See = "Are the starting zone and the guide right for this character?" },
            { { "p8.move" }, Do = "Drag the red bar at the top of the guide's window to another place.", See = "Did it go where you put it?" },
            { { "p8.size" }, Do = "Drag the lower right corner of the guide's window: first as small as it gets, then bigger.", See = "Did the text always fit, with no line over another?" },
            { { "p8.scale" }, Do = "Right-click the header of the guide's window, click **Options**, then click Window size a few times.", See = "Did the window change its size, with all text readable?" },
            { { "p8.done" }, Do = "Type /fg done in chat. When the next task is there, type /fg undo.", See = "Is the first task there again?" },
            { { "p8.list" }, Do = "In the guide's window click **List**. Scroll it with the mouse wheel, then click the **x** at its top right.", See = "Could you read the steps, and did it scroll and close?" },
            { { "p8.minimap" }, Do = "Click the round button with the F at the minimap twice. Then right-click it and look at the menu.",
                See = "Did the guide go and come back, and did a menu open?" },
            { { "p6.arrow.east" }, Do = "Stand still outdoors. Turn, without walking, until the small arrow of your character on the minimap points straight up.",
                See = "Does the bronze arrow at the top of the screen point right, with about 50 yd under it?" },
            { { "p6.arrow.turn" }, Do = "Stay there. Turn right, without walking, until the small arrow on the minimap points to the right.",
                See = "Does the bronze arrow point straight up now, and did it turn smoothly?" },
            { { "p6.arrow.arrive" }, Do = "Face about 30 yards of free ground. Walk where the bronze arrow points, stop at the word Here, then walk back 20 yards.",
                See = "Did a check mark and Here appear, and go away when you left?" },
            { { "p6.far" }, Do = "Read the text at the top of the screen, where the arrow was.", See = "Does it send you to a zone on the other continent, without an arrow?" },
            { { "p7.nearest" }, Do = "Walk or ride about 60 yards in any direction.", See = "Does the arrow point at one place your guide would send you to now, the start of the shortest walk from here?" },
            { { "p8.talk" }, Do = "Talk to somebody who has a quest for you or takes one. Look at the guide's window. Then close theirs.",
                See = "Did the guide's window say what to take or hand in there?" },
            { { "p5.wait" }, Do = "Talk to any innkeeper, vendor or quest giver. Keep the window open for three seconds, then close it.", See = "It goes on by itself." },
            { { "p8.fight" }, Do = "Attack an easy monster. During the fight click **List** in the guide's window, then right-click its header for the menu.",
                See = "Did the window work, without a message that something was blocked?" },
            { { "p4.load.combat" }, with = { "p3.load.combat" }, Do = "Attack another easy monster and fight for a few seconds.", See = "Was the fight smooth, without a stutter?" },
            { { "p4.login.combat" }, Do = "Attack an easy monster. During the fight type `/reload`. Then finish the fight and wait ten seconds.",
                See = "Is the guide back, and was there no error message?" },
            { { "p4.frame" }, Do = "Play for about five minutes: take a quest, kill what it asks for, hand one in if you can.", See = "Was the game smooth all the time?" },
            { { "p6.taxi" }, with = { "p3.taxi" }, Do = "Go to a flight master and fly anywhere. The arrow points at a made-up spot, do not follow it. Leave this window open until you have landed.",
                See = "Was the arrow gone in the air, and is it back now?" },
            { { "p11.rank" }, optional = true, Do = "Only if your class trainer has a higher rank of something on your bar: learn it and close the list. Otherwise click **Skip for now**.",
                See = "Did the new rank take the old one's place on the bar?" },
            { { "p6.dungeon" }, optional = true, Do = "Only if a dungeon is near: walk just past its portal, wait two seconds, walk out again. Otherwise click **Skip for now**.", See = "It goes on by itself." },
        },
    },
    {
        title = "Create a new Orc Warrior", short = "a new Orc Warrior (create one)", minutes = 28, new = true,
        fit = function() return horde() and orc() and level() <= 5 end,
        need = "Create a new character: Orc, Warrior, any name. Log in and skip the intro. You can delete it afterwards.",
        steps = {
            { { "p3b.window" }, Do = "Read this window.", See = "Can you read everything in this window?" },
            { { "p9.first" }, Do = "Look at the window of the guide on the left. Do not move yet.", See = "Does it say Durotar 1-12 at the top, and tell you to go to Kaltunk?" },
            { { "p5.detect" }, Do = "Read the last chat line of the test.", See = "Does it name Durotar?" },
            { { "p5.place" }, Do = "Stand where you are.", See = "It goes on by itself." },
            { { "p4.memory", "p4.update", "p6.cost", "p7.cost", "p8.cost" }, Do = "Stand still and wait.", See = "It goes on by itself after a few seconds." },
            { { "p8.window" }, Do = "Read the guide's window again.", See = "Is it clear what to do next, without knowing the addon?" },
            { { "p7.window" }, Do = "Follow the arrow to Kaltunk, right in front of you. Talk to him, read, and close his window. Do not accept anything.",
                See = "Did the guide stay on the same task?" },
            { { "p12.on" }, Do = "Right-click the header of the guide's window and click **Options**. If Friendly nameplates says Off, click that line. Then look at the people around you.",
                See = "Are there names or bars over the people around you?" },
            { { "p12.npc" }, Do = "Go near Kaltunk and look above him. In the guide's window click the paragraph that tells you what to do, then click it again.",
                See = "Was a small gold arrow floating over him, gone with the first click and back with the second?" },
            { { "p9.accept" }, Do = "Talk to Kaltunk again and accept his quest, Your Place In The World. Close his window.", See = "Did the guide go on to the next task by itself?" },
            { { "p9.abandon" }, Do = "Open your quest log with L, select Your Place In The World and abandon it. Wait until this window goes on (up to a minute and a half).",
                See = "Does the guide tell you again to take that quest?" },
            { { "p9.again" }, Do = "Talk to Kaltunk and accept the quest again.", See = "Is the guide on the task after it again?" },
            { { "p7.calm" }, Do = "Follow the arrow to Gornek in the Den and hand the quest in. Do everything the guide names there. Keep his window open for a second after the last one.",
                See = "Did the arrow stay until you closed the window, and then move on?" },
            { { "p11.count" }, Do = "Follow the guide to the first task where you kill something. Look at the guide's window while you kill two of them.",
                See = "Is there a row with a number and a bar, and did both go up with each kill?" },
            { { "p12.mob" }, Do = "Stay at that task. Look above the monsters it is about, and attack one. When the task is done look again.",
                See = "Did they have a small red arrow, also in the fight, and was it gone when the task was done?" },
            { { "p13.card" }, Do = "Go on in the Valley until the guide shows one place with two or more things to kill or collect. Do a little of each.",
                See = "Are they on one card, each with its own number, and does the card stay until every number is full?" },
            { { "p11.train" }, Do = "At level 2 or 3 go back to the Den, to the step Train your abilities. Open your trainer's list, learn a new ability, close the list.",
                See = "Did the step stay until you closed the list, and tick then?" },
            { { "p11.bars" }, Do = "In the guide's window click **Put on bar**. If it offers nothing, click **No**.", See = "Is the new ability on your action bar?" },
            { { "p12.off" }, Do = "Right-click the header of the guide's window, click **Options**, then click the line Friendly nameplates (it says On).", See = "Are the names over people as they were before?" },
            { { "p9.level" }, Do = "Follow the guide until you are level 3. It takes about ten minutes.", See = "Did every step tick by itself, at the right moment?" },
        },
    },
    {
        title = "Create a new character of another Horde race", short = "a new Tauren, Undead or Troll (create one)", minutes = 5, new = true,
        fit = function() return horde() and not orc() and level() <= 5 end,
        need = "Create a new Tauren, Undead or Troll, any class. A Skyborne is fine too. Log in and skip the intro. You can delete it afterwards.",
        steps = {
            { { "p3b.window" }, Do = "Read this window.", See = "Can you read everything in this window?" },
            { { "p9.race" }, Do = "Look at the top of the guide's window. Tauren: Mulgore. Undead: Tirisfal Glades. Troll: Durotar. Skyborne: Zephras Isle.",
                See = "Does it name the right starting zone for your race?" },
            { { "p5.detect" }, Do = "Read the last chat line of the test.", See = "Does it name that starting zone too?" },
            { { "p4.memory", "p4.update", "p6.cost", "p7.cost", "p8.cost" }, Do = "Stand still and wait.", See = "It goes on by itself after a few seconds." },
            { { "p8.window" }, Do = "Read the guide's window.", See = "Is it clear what to do first?" },
        },
    },
    {
        title = "A Skyborne on Zephras Isle", short = "a Skyborne on Zephras Isle", minutes = 5, optional = true,
        fit = function() return T.fits(T.byId["p6.arrow.2521"]) end,
        need = "Use an existing Skyborne on the isle, or the new one of session 3 if you made a Skyborne. Otherwise skip this session.",
        steps = {
            { { "p6.arrow.2521" }, with = { "p3.position.2521" },
                Do = "Stand still outdoors on Zephras Isle. Turn, without walking, until the small arrow of your character on the minimap points straight up.",
                See = "Does the bronze arrow point right, with about 50 yd under it?" },
        },
    },
    {
        title = "A Horde character of level 36 or more in the Riverglades", short = "a Horde character of level 36 or more in the Riverglades", minutes = 5, optional = true,
        fit = function() return T.fits(T.byId["p6.arrow.2548"]) end,
        need = "Use an existing one. If you have none, skip this session.",
        steps = {
            { { "p6.arrow.2548" }, with = { "p3.position.2548" },
                Do = "Stand still outdoors in the Riverglades. Turn, without walking, until the small arrow of your character on the minimap points straight up.",
                See = "Does the bronze arrow point right, with about 50 yd under it?" },
        },
    },
    {
        title = "A Horde character of level 60", short = "a Horde character of level 60", minutes = 2, optional = true,
        fit = function() return horde() and level() >= 60 end,
        need = "Use an existing one. If you have none, skip this session.",
        steps = {
            { { "p8.link" }, Do = "The guide's window shows a web address. Click it, press Ctrl+C, and paste it into your browser.", See = "Did a page of theforeverproject.app open?" },
        },
    },
}

-- The first step of a session with an open check, its number and that check.
local function openStep(s)
    for k, step in ipairs(s.steps) do
        for _, id in ipairs(step[1]) do
            local c = T.byId[id]
            if c and T.isOpen(c) and T.fits(c) then return k, step, c end
        end
    end
end

-- Sessions that some character has played to the end (no names).
local function finished()
    if type(T.account.sessions) ~= "table" then T.account.sessions = {} end
    return T.account.sessions
end

-- The session of this character that comes next: its number, the step's number, the step and its check; nil when none is left.
function T.nextStep()
    for n, s in ipairs(T.sessions) do
        local ok, fits = pcall(s.fit)
        if ok and fits then
            local k, step, c = openStep(s)
            if k then return n, k, step, c end
            finished()[n] = true
        end
    end
end

-- Sessions nobody has finished and this character cannot do, in words.
function T.otherSessions()
    local out = {}
    for n, s in ipairs(T.sessions) do
        local ok, fits = pcall(s.fit)
        if ok and not fits and not finished()[n] then out[#out + 1] = "session " .. n .. ", " .. s.short .. (s.optional and " (only if you have one)" or "") end
    end
    return out
end

-- The words of the window: without the marks of the document.
function T.plain(s) return (s:gsub("%*%*", ""):gsub("`", "")) end
