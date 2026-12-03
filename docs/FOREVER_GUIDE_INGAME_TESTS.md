# ForeverGuide: the game tests

<!-- Made from addon/ForeverGuide_Test/Script.lua: lua5.1 addon/ForeverGuide_Test/tests/script.lua --write -->

**6 sessions, about 73 minutes** (12 more if you have the optional characters). You create **2 new characters**. Nothing has to be copied or
photographed: a small window in the game shows these same steps, one at a time, and writes your answers to a file that Claude reads.

## Before you start

1. Close the game.
2. If Claude has not linked the addon to the game yet, run this in the project's `web` folder: `npm run addon:link`
3. Start the game. On the character screen click **AddOns** and tick every line that starts with **ForeverGuide**.
   If they are marked as out of date, also tick *Load out of date AddOns*.
4. Switch off other leveling guides for the test, so that only one arrow is on the screen.

## How it works

- Log in with the character of the session. After a few seconds a window opens on the right: *Session 1, step 1 of 24*.
  Not there? Type `/fgtest` and press Enter.
- **Do** what it says. A question: click **Yes** or **No**. No question: it goes on by itself.
- Nothing happens although you did it? Click **Does not work**. Cannot do it now? Click **Skip for now**. Neither stops the rest.
- Something looks odd? Write a few words in the note line and press Enter.
- At the end of a session click **Save** (the screen reloads), then log out. You can stop at any step and go on later.

## Session 1: A Horde character you already have, level 12 to 59

> About 40 minutes. Use an existing one, best one that knows two flight paths. Do not create one for this. Stand outdoors, near a town, with easy monsters and quest givers around.

| Step | Do | You should see |
|---|---|---|
| 1 | Read this window. You can drag it. The X closes it, and `/fgtest` opens it again. | Can you read everything in this window? **Yes** / **No** |
| 2 | Stand still and wait. Do not fight. The game may stop for an instant. | It goes on by itself after about half a minute. |
| 3 | Look at the window of the guide on the left. Scroll it with the mouse wheel if there is more. If it is not there, type `/fg`. | Can you read it, and is it clear what to do next? **Yes** / **No** |
| 4 | Read the last chat line of the test. It names the starting zone you played and the guide that fits you. | Are the starting zone and the guide right for this character? **Yes** / **No** |
| 5 | Drag the red bar at the top of the guide's window to another place. | Did it go where you put it? **Yes** / **No** |
| 6 | Drag the lower right corner of the guide's window: first as small as it gets, then bigger. | Did the text always fit, with no line over another? **Yes** / **No** |
| 7 | Right-click the header of the guide's window, click **Options**, then click Window size a few times. | Did the window change its size, with all text readable? **Yes** / **No** |
| 8 | Type /fg done in chat. When the next task is there, type /fg undo. | Is the first task there again? **Yes** / **No** |
| 9 | In the guide's window click **List**. Scroll it with the mouse wheel, then click the **x** at its top right. | Could you read the steps, and did it scroll and close? **Yes** / **No** |
| 10 | Click the round button with the F at the minimap twice. Then right-click it and look at the menu. | Did the guide go and come back, and did a menu open? **Yes** / **No** |
| 11 | Stand still outdoors. Turn, without walking, until the small arrow of your character on the minimap points straight up. | Does the bronze arrow at the top of the screen point right, with about 50 yd under it? **Yes** / **No** |
| 12 | Stay there. Turn right, without walking, until the small arrow on the minimap points to the right. | Does the bronze arrow point straight up now, and did it turn smoothly? **Yes** / **No** |
| 13 | Face about 30 yards of free ground. Walk where the bronze arrow points, stop at the word Here, then walk back 20 yards. | Did a check mark and Here appear, and go away when you left? **Yes** / **No** |
| 14 | Read the text at the top of the screen, where the arrow was. | Does it send you to a zone on the other continent, without an arrow? **Yes** / **No** |
| 15 | Walk or ride about 60 yards in any direction. | Does the arrow point at one place your guide would send you to now, the start of the shortest walk from here? **Yes** / **No** |
| 16 | Talk to somebody who has a quest for you or takes one. Look at the guide's window. Then close theirs. | Did the guide's window say what to take or hand in there? **Yes** / **No** |
| 17 | Talk to any innkeeper, vendor or quest giver. Keep the window open for three seconds, then close it. | It goes on by itself. |
| 18 | Attack an easy monster. During the fight click **List** in the guide's window, then right-click its header for the menu. | Did the window work, without a message that something was blocked? **Yes** / **No** |
| 19 | Attack another easy monster and fight for a few seconds. | Was the fight smooth, without a stutter? **Yes** / **No** |
| 20 | Attack an easy monster. During the fight type `/reload`. Then finish the fight and wait ten seconds. | Is the guide back, and was there no error message? **Yes** / **No** |
| 21 | Play for about five minutes: take a quest, kill what it asks for, hand one in if you can. | Was the game smooth all the time? **Yes** / **No** |
| 22 | Go to a flight master and fly anywhere. The arrow points at a made-up spot, do not follow it. Leave this window open until you have landed. | Was the arrow gone in the air, and is it back now? **Yes** / **No** |
| 23 | Only if your class trainer has a higher rank of something on your bar: learn it and close the list. Otherwise click **Skip for now**. | Did the new rank take the old one's place on the bar? **Yes** / **No** |
| 24 | Only if a dungeon is near: walk just past its portal, wait two seconds, walk out again. Otherwise click **Skip for now**. | It goes on by itself. |
| End | Click **Save**, then log out. | The window said *Finished* and which session comes next. |

## Session 2: Create a new Orc Warrior

> About 28 minutes. Create a new character: Orc, Warrior, any name. Log in and skip the intro. You can delete it afterwards.

| Step | Do | You should see |
|---|---|---|
| 1 | Read this window. | Can you read everything in this window? **Yes** / **No** |
| 2 | Look at the window of the guide on the left. Do not move yet. | Does it say Durotar 1-12 at the top, and tell you to go to Kaltunk? **Yes** / **No** |
| 3 | Read the last chat line of the test. | Does it name Durotar? **Yes** / **No** |
| 4 | Stand where you are. | It goes on by itself. |
| 5 | Stand still and wait. | It goes on by itself after a few seconds. |
| 6 | Read the guide's window again. | Is it clear what to do next, without knowing the addon? **Yes** / **No** |
| 7 | Follow the arrow to Kaltunk, right in front of you. Talk to him, read, and close his window. Do not accept anything. | Did the guide stay on the same task? **Yes** / **No** |
| 8 | Right-click the header of the guide's window and click **Options**. If Friendly nameplates says Off, click that line. Then look at the people around you. | Are there names or bars over the people around you? **Yes** / **No** |
| 9 | Go near Kaltunk and look above him. In the guide's window click the paragraph that tells you what to do, then click it again. | Was a small gold arrow floating over him, gone with the first click and back with the second? **Yes** / **No** |
| 10 | Talk to Kaltunk again and accept his quest, Your Place In The World. Close his window. | Did the guide go on to the next task by itself? **Yes** / **No** |
| 11 | Open your quest log with L, select Your Place In The World and abandon it. Wait until this window goes on (up to a minute and a half). | Does the guide tell you again to take that quest? **Yes** / **No** |
| 12 | Talk to Kaltunk and accept the quest again. | Is the guide on the task after it again? **Yes** / **No** |
| 13 | Follow the arrow to Gornek in the Den and hand the quest in. Do everything the guide names there. Keep his window open for a second after the last one. | Did the arrow stay until you closed the window, and then move on? **Yes** / **No** |
| 14 | Follow the guide to the first task where you kill something. Look at the guide's window while you kill two of them. | Is there a row with a number and a bar, and did both go up with each kill? **Yes** / **No** |
| 15 | Stay at that task. Look above the monsters it is about, and attack one. When the task is done look again. | Did they have a small red arrow, also in the fight, and was it gone when the task was done? **Yes** / **No** |
| 16 | Go on in the Valley until the guide shows one place with two or more things to kill or collect. Do a little of each. | Are they on one card, each with its own number, and does the card stay until every number is full? **Yes** / **No** |
| 17 | At level 2 or 3 go back to the Den, to the step Train your abilities. Open your trainer's list, learn a new ability, close the list. | Did the step stay until you closed the list, and tick then? **Yes** / **No** |
| 18 | In the guide's window click **Put on bar**. If it offers nothing, click **No**. | Is the new ability on your action bar? **Yes** / **No** |
| 19 | Right-click the header of the guide's window, click **Options**, then click the line Friendly nameplates (it says On). | Are the names over people as they were before? **Yes** / **No** |
| 20 | Follow the guide until you are level 3. It takes about ten minutes. | Did every step tick by itself, at the right moment? **Yes** / **No** |
| End | Click **Save**, then log out. | The window said *Finished*. |

## Session 3: Create a new character of another Horde race

> About 5 minutes. Create a new Tauren, Undead or Troll, any class. A Skyborne is fine too. Log in and skip the intro. You can delete it afterwards.

| Step | Do | You should see |
|---|---|---|
| 1 | Read this window. | Can you read everything in this window? **Yes** / **No** |
| 2 | Look at the top of the guide's window. Tauren: Mulgore. Undead: Tirisfal Glades. Troll: Durotar. Skyborne: Zephras Isle. | Does it name the right starting zone for your race? **Yes** / **No** |
| 3 | Read the last chat line of the test. | Does it name that starting zone too? **Yes** / **No** |
| 4 | Stand still and wait. | It goes on by itself after a few seconds. |
| 5 | Read the guide's window. | Is it clear what to do first? **Yes** / **No** |
| End | Click **Save**, then log out. | The window said *Finished*. |

## Session 4 (optional): A Skyborne on Zephras Isle

> About 5 minutes. Use an existing Skyborne on the isle, or the new one of session 3 if you made a Skyborne. Otherwise skip this session.

| Step | Do | You should see |
|---|---|---|
| 1 | Stand still outdoors on Zephras Isle. Turn, without walking, until the small arrow of your character on the minimap points straight up. | Does the bronze arrow point right, with about 50 yd under it? **Yes** / **No** |
| End | Click **Save**, then log out. | The window said *Finished*. |

## Session 5 (optional): A Horde character of level 36 or more in the Riverglades

> About 5 minutes. Use an existing one. If you have none, skip this session.

| Step | Do | You should see |
|---|---|---|
| 1 | Stand still outdoors in the Riverglades. Turn, without walking, until the small arrow of your character on the minimap points straight up. | Does the bronze arrow point right, with about 50 yd under it? **Yes** / **No** |
| End | Click **Save**, then log out. | The window said *Finished*. |

## Session 6 (optional): A Horde character of level 60

> About 2 minutes. Use an existing one. If you have none, skip this session.

| Step | Do | You should see |
|---|---|---|
| 1 | The guide's window shows a web address. Click it, press Ctrl+C, and paste it into your browser. | Did a page of theforeverproject.app open? **Yes** / **No** |
| End | Click **Save**, then log out. | The window said *Finished*. |

## When you are done

1. Click **Save** on the last character and log out of the game normally.
2. Tell Claude: **tests done**. Nothing else is needed.
3. You may delete the new characters. To get rid of the test window, untick **ForeverGuide test recorder** in the AddOns list.

**If something goes wrong.** An error window of the game: close it and go on, it is recorded. The test window is missing: type `/fgtest`. Still missing:
check the AddOns list. The game crashed: log in again, it goes on where you last saved. The guide's window is missing: type `/fg`.

## For Claude

After "tests done": `npm run addon:results` in `web/` (`-- --id <check>`, `-- --errors`, `-- --perf`). It only reads. Character names are folder names:
do not print or commit them, and commit nothing from the game folder. Write the answers into the plan (§2, §9, §13). Checks without a step run by themselves.
New checks: `addon/ForeverGuide_Test/README.md`, then a step in `Script.lua`, then `--write`.

- Session 1: 1: p3b.window; 2: p3.load.calm p4.load.login p4.memory p4.update p4.load.calm p5.cost p6.cost p7.cost p8.cost; 3: p8.window; 4: p5.detect; 5: p8.move; 6: p8.size; 7: p8.scale; 8: p8.done; 9: p8.list; 10: p8.minimap; 11: p6.arrow.east; 12: p6.arrow.turn; 13: p6.arrow.arrive; 14: p6.far; 15: p7.nearest; 16: p8.talk; 17: p5.wait; 18: p8.fight; 19: p4.load.combat p3.load.combat; 20: p4.login.combat; 21: p4.frame; 22: p6.taxi p3.taxi; 23: p11.rank; 24: p6.dungeon
- Session 2: 1: p3b.window; 2: p9.first; 3: p5.detect; 4: p5.place; 5: p4.memory p4.update p6.cost p7.cost p8.cost; 6: p8.window; 7: p7.window; 8: p12.on; 9: p12.npc; 10: p9.accept; 11: p9.abandon; 12: p9.again; 13: p7.calm; 14: p11.count; 15: p12.mob; 16: p13.card; 17: p11.train; 18: p11.bars; 19: p12.off; 20: p9.level
- Session 3: 1: p3b.window; 2: p9.race; 3: p5.detect; 4: p4.memory p4.update p6.cost p7.cost p8.cost; 5: p8.window
- Session 4: 1: p6.arrow.2521 p3.position.2521
- Session 5: 1: p6.arrow.2548 p3.position.2548
- Session 6: 1: p8.link
- By itself: p3.client p3.guide p3.races p3.skyborne p3.rects.1-20 p3.rects.20-40 p3.rect.2548 p3.rect.2521 p3.rect.darkspear p3.position.here p3.api.questlog p3.api.professions p3.api.spells p3.api.addons p3.api.map p3.api.ui p3.events p3.minimap p3.memory p4.api p4.memory.core p5.api p6.api p6.rects p6.position p7.api p7.difficulty p7.plan p8.api p8.saved p11.api p12.api
