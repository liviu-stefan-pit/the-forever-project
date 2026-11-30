# ForeverGuide: the in-game tests

One round, after the last phase is built. You need no technical knowledge and nothing has to be copied, typed over or
photographed: a small window in the game asks one thing at a time and writes the answers to a file. Claude reads the file.

## 1. Install (once)

1. Close the game.
2. Ask Claude to "install the test addon", or run this in the project's `web` folder:

   ```powershell
   npm run addon:install
   ```

   It copies the ForeverGuide folders into the game and changes nothing else.
3. Start the game. On the character screen click **AddOns** and make sure **ForeverGuide**, **ForeverGuide test recorder**
   and the two **ForeverGuide test load** entries are ticked. If they are marked as out of date, also tick *Load out of
   date AddOns*. Leave **ForeverGuide data: all guides** unticked; the other *ForeverGuide* lines stay ticked.

## 2. Which characters

Any one of them is useful. The window leaves out what a character cannot do and says who else is needed.

| Character | Why |
|---|---|
| **Any Horde character of level 6 or more** that knows two flight paths | Most checks. Start with this one |
| **A Skyborne**, any level, best on Zephras Isle | How the game names the race, and positions on the island |
| **A Horde character of level 36 or more** that can reach the Riverglades | Positions in the new zone |

You do not have to make or level a character for this. A check without its character is reported as "not run".

## 3. Do the checks

1. Log in. After a few seconds the window **Check 1 of ...** opens on the right side. (Not there? Type `/fgtest` and
   press Enter.) You can drag it.
2. Do what it says. Then one of these happens:
   - it asks a question: click **Yes** or **No**;
   - it says "The addon sees by itself when it is done": just do it, the next check comes by itself. If you did it and
     nothing happens, click **Does not work**.
3. Cannot or do not want to do it now? **Skip for now**. Clicked wrong? **Previous check**. Something looks odd? Write it
   in the **Note** line and press Enter.
4. A check that fails never stops the rest. Go on with the next one.
5. Stop whenever you like. Next time it goes on where you stopped.

**Saving.** The game writes answers to disk only when the screen reloads or you log out. Click **Save** now and then (the
screen reloads for a moment, not while fighting, please) and log out normally at the end. If the game crashes, only the
answers since the last Save are lost; the window asks them again.

## 4. Finish

1. When the window says **Finished**, click **Save**. *Do those again* repeats what you skipped or what did not work.
2. If it names another character that you have, log in with that one and go on.
3. Log out of the game normally.
4. Tell Claude: **tests done**. Nothing else is needed.

## 5. What each check asks

By phase; later phases add theirs here. Everything in "by itself" needs no click: it runs a few seconds after login.

### Phases 0-3: the game client

| # | Check | Who | You do | Should happen |
|---|---|---|---|---|
| 1 | `p3b.window` This window | Everyone | Read the text | All of it is readable |
| 2 | `p3.load.calm` Loading a piece of the guide | Any | Stand somewhere safe | Done by itself at once |
| 3 | `p3.load.combat` Loading during a fight | Any | Fight an easy monster for a second or two | Done by itself, no stutter (write a note if there is one) |
| 4 | `p3.taxi` Flying | Level 6+ | Take any flight, leave the window open | Done by itself when you land |
| 5 | `p3.position.2521` Position on Zephras Isle | A Skyborne, or anyone there | Stand still outdoors on the isle | Done by itself |
| 6 | `p3.position.2548` Position in the Riverglades | Horde level 36+, or anyone there | Stand still outdoors in the Riverglades | Done by itself |

By itself: client build (`p3.client`), guide and character (`p3.guide`), race tokens (`p3.races`, `p3.skyborne`), map sizes
(`p3.rects.1-20`, `p3.rects.20-40`, `p3.rect.2548`, `p3.rect.2521`, `p3.rect.darkspear`), position (`p3.position.here`),
client calls (`p3.api.*`), events (`p3.events`), minimap radius (`p3.minimap`), memory (`p3.memory`). Lua errors of the
guide are collected the whole time. For the minimap reading the zoom jumps for an instant and goes back.

### Phase 4: speed, memory and loading

| # | Check | Who | You do | Should happen |
|---|---|---|---|---|
| 1 | `p4.load.login` Loading the guide at login | Horde | Wait a few seconds, out of combat | Done by itself: no step over 4 ms, 15 ms together |
| 2 | `p4.memory` Memory with a guide in use | Horde, every character | Nothing | Done by itself: under 700 KB |
| 3 | `p4.update` Update when nothing changed | Horde, every character | Stand still, quests in the log | Done by itself: under 0.02 ms |
| 4 | `p4.frame` Worst frame while playing | Horde | Take, do and hand in quests, with a fight among them | No stutter; no frame over 4 ms |
| 5 | `p4.load.calm` Loading a real guide | Horde | Stand somewhere safe | Done by itself: module and tables under 4 ms each |
| 6 | `p4.load.combat` The same during a fight | Horde | Fight an easy monster | No stutter |
| 7 | `p4.login.combat` Reload during a fight | Horde | Type `/reload` in a fight, then finish the fight | The guide loads only after the fight |

By itself: the calls the fast ways need (`p4.api`; the slower ways are used when one is missing) and memory at login
(`p4.memory.core`). Best on characters of about level 5, 15, 25 and 35: memory and update cost are asked on each.

### Phase 5: who is playing and what to play next

| # | Check | Who | You do | Should happen |
|---|---|---|---|---|
| 1 | `p5.detect` Which guide fits this character | Horde, every character you log in with | Read the chat line of the test | It names the starting zone this character really played and a guide that fits; click Yes or No |
| 2 | `p5.cost` Cost of a decision | Horde | Stand still for five seconds | Done by itself: under 4 ms, and the memory comes back |
| 3 | `p5.place` Standing in a starting zone | Anyone in Durotar, Mulgore, Tirisfal Glades or on Zephras Isle | Stand there, a cave is fine | Done by itself |
| 4 | `p5.wait` Suggestions wait while you talk | Horde | Talk to somebody, keep the window open three seconds, close it | Nothing is said before you close it |

By itself: the calls and events the detection needs (`p5.api`). Use the characters you have: the more different ones
(another race, another starting zone, level 40 or more) log in, the better. None has to be leveled or moved. While you play you may see
real suggestions in chat ("/fg suggest yes or /fg suggest no"): answer them or leave them, nothing moves without a yes.

### Phase 6: the arrow

| # | Check | Who | You do | Should happen |
|---|---|---|---|---|
| 1 | `p6.arrow.east` The arrow points right | Any | Stand still outdoors, turn without walking until your own small arrow on the minimap points straight up (north) | The bronze arrow at the top of the screen points right, "50 yd" under it |
| 2 | `p6.arrow.turn` The arrow turns with you | Any | Stay there, turn right until you face east | It points straight up and turned smoothly |
| 3 | `p6.arrow.arrive` Arriving | Any | Follow the arrow 30 yards straight ahead, stop at "Here", walk back 20 yards or more | A check mark and "Here" come and go |
| 4 | `p6.cost` Cost of the arrow | Horde, every character | Stand still | Done by itself: under 0.02 ms, no memory |
| 5 | `p6.far` A target on another continent | Any | Read the text at the top of the screen | "Go to" a zone of the other continent, no arrow |
| 6 | `p6.taxi` The arrow during a flight | Level 6+ | Take any flight, leave the window open | No arrow in the air, back after the landing |
| 7 | `p6.dungeon` Inside a dungeon | Any, only if one is near | Step just past the portal, wait two seconds | Done by itself |
| 8 | `p6.arrow.2521` The arrow on Zephras Isle | A Skyborne, or anyone there | As 1, on the isle | As 1; the position is measured too |
| 9 | `p6.arrow.2548` The arrow in the Riverglades | Horde level 36+, or anyone there | As 1, in the Riverglades | As 1; the position is measured too |

By itself: the calls the arrow needs (`p6.api`), the size of all 22 maps of the guides (`p6.rects`) and the position of every character
that logs in (`p6.position`). The flights of `p3.taxi` and `p6.taxi` are two flights. Tests 1 to 3 need about 50 yards of open
ground; "Stand still" matters in 1, 2, 8 and 9: after two steps the target is set again. The arrow of the test goes away by itself.

### Phase 7: which task next

| # | Check | Who | You do | Should happen |
|---|---|---|---|---|
| 1 | `p7.nearest` The nearest task | Horde | Walk or ride about 60 yards anywhere, outdoors | The arrow at the top of the screen points at a place your guide would send you to now; click Yes or No |
| 2 | `p7.cost` Cost of planning | Horde, every character | Stand still | Done by itself: under 1 ms |
| 3 | `p7.window` Looking is not doing | Horde | Talk to anybody with a quest, read it, close the window. Take nothing, hand in nothing | The guide stays as it was: no message, the arrow does not move on |
| 4 | `p7.calm` The card waits until you are done talking | Horde | Follow the arrow to where your guide takes or hands in quests, do all it asks there, keep the window open a second longer | The arrow stays until you close the window, then it moves on |

By itself: the calls and events the planner needs (`p7.api`), how hard the game finds the quests in your log against the guide's
own rule (`p7.difficulty`), and what was put off (`p7.plan`). Any character works, wherever it is in its guide: nothing has to be
leveled, moved or started over. Best are two or three of different levels. Test 4 is the only one that does something in the game: do it when
you take or hand in a quest anyway, else skip it. The arrow of the tests goes away by itself. `p4.memory` now has arrow and planner in it.

### Phase 8: the guide's window

| # | Check | Who | You do | Should happen |
|---|---|---|---|---|
| 1 | `p8.window` The guide's window | Horde, every character | Read the window on the left, scroll it if there is more | All of it can be read, and it is clear what to do next; click Yes or No |
| 2 | `p8.move` Moving the window | Horde | Drag its red bar somewhere else | It stays where you put it |
| 3 | `p8.size` Resizing the window | Horde | Drag its lower right corner: as small as it gets, then bigger | The text always fits, no line over another |
| 4 | `p8.scale` Bigger and smaller letters | Horde | Click **Menu**, then **Window size** a few times | The window grows and shrinks, all text readable |
| 5 | `p8.done` Done and Back | Horde | Click **Done**, then **Back** | The next task comes, then the first one again |
| 6 | `p8.list` The list | Horde | Click **List**, scroll with the wheel and with Up and Down, close it with Close or Esc | The steps can be read, it scrolls and closes |
| 7 | `p8.minimap` The minimap button | Horde | Click the round bronze button at the minimap, click it again, then right-click it | The guide goes, comes back, and a menu opens |
| 8 | `p8.talk` At a quest giver | Horde | Talk to somebody who gives or takes a quest, look at the guide's window, close theirs | It says what to take or hand in there |
| 9 | `p8.fight` In a fight | Horde | Fight an easy monster, click **List** or **Menu** meanwhile | The window keeps working, no "blocked" message |
| 10 | `p8.cost` Cost of the window | Horde, every character | Stand still | Done by itself: under 4 ms |
| 11 | `p8.link` The website's address | Horde level 40+ | Click the line, Ctrl+C, paste it into the browser | The right page opens |

By itself: the calls the window would like to have (`p8.api`, it does without any of them) and whether place and size are as they were left (`p8.saved`, best after the
**Save** that reloads the screen). Place, size and options are put back after each test. Since this phase `/fg` alone shows and hides the window, suggestions are
in the window instead of the chat, and `p4.memory` has the window in it.

## For Claude

After "tests done": `npm run addon:results` in `web/` (`-- --id <check>`, `-- --errors`, `-- --perf` for more). It only reads.
Character names are folder names: do not print or commit them, and commit nothing from the game folder. Write the answers
into the plan (§2, §13). Adding checks: `addon/ForeverGuide_Test/README.md`.
