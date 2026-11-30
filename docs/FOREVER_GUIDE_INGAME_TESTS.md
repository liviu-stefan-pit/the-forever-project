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
   date AddOns*.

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

## For Claude

After "tests done": `npm run addon:results` in `web/` (`-- --id <check>`, `-- --errors`, `-- --perf` for more). It only reads.
Character names are folder names: do not print or commit them, and commit nothing from the game folder. Write the answers
into the plan (§2, §13). Adding checks: `addon/ForeverGuide_Test/README.md`.
