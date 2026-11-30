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

## For Claude

After "tests done": `npm run addon:results` in `web/` (`-- --id <check>`, `-- --errors`, `-- --perf` for more). It only reads.
Character names are folder names: do not print or commit them, and commit nothing from the game folder. Write the answers
into the plan (§2, §13). Adding checks: `addon/ForeverGuide_Test/README.md`.
