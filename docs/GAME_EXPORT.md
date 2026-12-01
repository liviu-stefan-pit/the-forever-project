# In-game export (AdventureLog addon)

The website sync of the **AdventureLog** addon (`WebExport.lua`; until 1.2.0 a separate addon, GuideWebExport) lets the web app fill in your progress automatically. With the
addon installed, pressing **Sync** in the app (or just opening it) copies from the game:

- completed quests (marked done on the profile, never unmarked),
- level, and XP for the readout,
- professions and secondary skills with current/max skill (Mining 112/150, Cooking 87/150, ...),
- gold (stored in copper),
- equipped gear (item id per slot),
- the current quest log with objective progress (shown on the Profile page).

It also exports the game's own map bounds (uiMap world bounds). Route coordinates are already zone
percent (QuestieDB and research packs), so the site does not need them; they are kept for checking
world positions (`pipeline/maps/savedvars.py`).

The sync only reads game APIs. It writes nothing except its own SavedVariables file and sends
nothing anywhere.

## 1. Install the addon (once)

Copy the folder

```
<this repo>\addon\AdventureLog
```

into

```
C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\
```

so that `...\AddOns\AdventureLog\AdventureLog.toc` exists. Do this yourself; the pipeline never
writes into the WoW folder.

## 2. Run it in game

1. Start WoW Forever. On the character screen, open **AddOns** and make sure *AdventureLog* is
   ticked. If it is listed as out of date, tick *Load out of date AddOns*.
2. Log in with the character you want to sync. The first full export runs after the first
   quest-log update (a short debounce). If that event never arrives, a fallback runs after about
   8 seconds.
3. Play. The character snapshot refreshes by itself when you turn in or accept a quest, level up,
   gain skill, gain or spend gold, change gear, or open the flight map, and once more on logout.
   You can force a full export any time with **`/gwe`**. Chat then shows something like
   `AdventureLog: exported 1234 maps (…), 87 completed quests, 8 skills and 12 gear slots for Name-Realm (/gwe).`
4. Type **`/reload`**, or log out. **WoW writes the SavedVariables file only on `/reload` or
   logout**, never while you play, so the app cannot see anything newer until you do this.

The file now exists at
`_forever_\WTF\Account\<account>\SavedVariables\AdventureLog.lua`.
The file holds only the character you exported last. To sync another character, log in with it,
repeat steps 2–4, and import again.

## 3. Check the export (optional)

`pipeline/maps/savedvars.py` reads the file (`read_export`, `find_saved_variables`), and
`pipeline/tests/test_addon_export.py` runs the addon under Lua 5.1 and checks the bounds and the
in-game probe. The web app reads the character snapshot directly (section 4).

## 4. Automatic progress sync

The addon still only writes SavedVariables. WoW flushes that file on `/reload` or logout, not
continuously while playing. Type `/gwe` (it also runs shortly after login) and then `/reload` or
log out before the app can see new quests.

In desktop Chrome or Edge (File System Access API), choose the sync file once under
**Game sync → Choose file** on the Profile page. The browser keeps a handle to that file in the
site's IndexedDB and reads it locally; nothing is uploaded. On startup, and when you press **Sync**
in the top bar or **Sync now** on the Profile page, the app applies the export to the active
profile. While the tab is visible it notices a newer file about every 8 seconds. After a browser
restart Chrome may ask again: the status says "Click Sync…", and one click allows it. **Forget**
drops the handle.

**WoW under Program Files: Copy to Documents.bat.** Chrome's file picker refuses anything under
Program Files, AppData or Windows ("can't open files in this folder because it contains system
files"), and resolves symlinks and junctions before that check, so a link in Documents does not
help. WoW installs under Program Files by default, and an addon can only write its own
SavedVariables file. So the addon folder ships `Copy to Documents.bat` (runs
`copy-to-documents.ps1`, Windows PowerShell 5.1, nothing to install):

- it walks up from the addon folder to the folder holding `WTF\Account` (or takes `-WowRoot`), and
  falls back to `Program Files (x86)\World of Warcraft\_forever_`;
- it copies the newest `WTF\Account\*\SavedVariables\AdventureLog.lua` to
  `Documents\TheForeverProject\GuideWebExport.lua` (the real Documents folder, OneDrive included),
  through a temp file so the site never reads half a file;
- it keeps running and copies again whenever the game writes a new export (checks every 2 s;
  `-Once` copies once and exits). Close the window to stop.

Pick the copy once under **Game sync** (the picker opens in Documents); Sync re-reads it. Dragging
the game's own `AdventureLog.lua` (the account's) from File Explorer onto the **Game sync** box also works and
gives the same remembered handle. **Open once** reads a file one time without remembering it.

**Local app (`npm run dev`, `run-app.bat`, `vite preview`).** The local server reads the file itself,
so nothing needs choosing, Program Files included. It answers `GET /api/game-sync/status` and
`GET /api/game-sync` on localhost only and picks the newest
`WTF\Account\*\SavedVariables\AdventureLog.lua` under
`C:\Program Files (x86)\World of Warcraft\_forever_`. Override with `wow_root` or
`gwe_saved_variables` in `config.local.json`, or the `WOW_FOREVER_ROOT` environment variable. There is no
file to choose on localhost (Chrome's picker would refuse Program Files anyway); use those settings to
read another account.

**Incomplete snapshots.** While the world is loading, or already tearing down at logout, the client
can report an empty player (level 1, 0/0 XP, no money, no completed quests). The addon never stores
such a snapshot over a saved one for the same character: no XP data, a lower level, or zero completed
quests where the last export had some, and it keeps the previous export (`/gwe` says so). The site
also skips an export with no XP data whose level is below the profile's, and says to `/reload`.

Firefox, Safari and mobile browsers have no File System Access API: the Sync button is hidden there
and **Import sync file** on the Profile page does the same one-off.

**Which character.** A profile follows one in-game character, identified by **name and realm**
(`Profile.character`).

- The first sync links the profile to the one exported character whose name matches the profile
  name (case-insensitive). From then on only that name on that realm is used.
- If the same name exists on several realms, nothing is applied until you pick the character.
- On the Profile page, **Game sync → In-game character** lets you pick any exported character
  (the profile name doesn't have to match), or go back to matching by profile name.
- If the linked character isn't in the file, nothing changes and the status says so.

**What changes.**

- Quests: completed quests are added (a union). Sync never unchecks a step. Steps with no quest
  id stay manual.
- Level, profession skills (`Profile.skills`), gold (`Profile.money`, copper) and gear
  (`Profile.gear`, slot id → item id) are **replaced** with the game's values on every sync.
- `Profile.professions` follows the synced skills: every profession the game reports is listed,
  one the game reported before but no longer does (unlearned) is removed, and professions you
  picked that the game hasn't reported yet stay while there is room (two primary at most).
- Race and class are left alone.
- An export from the older addon version (completed quests and level only) still works. It just
  doesn't touch skills, gold or gear.

The Profile page shows a plain readout of the synced fields and the current quest log.

## Saved data format (schema 4)

`GuideWebExportDB.schemaVersion = 4`; `version` stays `1` because the map format is unchanged.
The addon is WoW Forever 1.60.1 only. Each `characters["Name-Realm"]` entry uses the full
character name in both `name` and the key (on Forever that is `"First Surname"`, so the key
looks like `"First Surname-"` when the realm is empty). A previous key built from the first
name only is removed on the next export.

Per character: `name`, `firstName`, `surname` (absent when the second `UnitName` return is empty
or matches the realm), `guid`, `realm`, `race`, `raceName`, `class`, `className`, `level`,
`faction`, `completed`, `completedCount`, `completedSource`, `completedKept`, `questScan`,
`exportedAt`, `schemaVersion`, `xp`, `xpMax`,
`xpRested`, `xpPercent`, `restState`, `money` (copper), `deadOrGhost`.

`position` is `{ mapId, zone, subzone, x, y }` with `x`/`y` normalized 0–1. `questLog` entries
are `{ id, title, level, complete, objectives }`. `complete` is `1` (ready), `-1` (failed) or
absent. Objectives are `{ text, type, finished, numFulfilled, numRequired }`. `skills` entries
are `{ skillID, name, kind, rank, max, modifier, temp, categoryID }` with `kind` one of
`primary`, `secondary`, `riding`, `weapon`, `other`. `professions` entries are
`{ skillLine, name, rank, max, modifier, specIndex }`. `gear` is `{ slot, slotName, itemId, name }`.

Also: `taxi` (`[nodeID] = { name, mapId }`, merged across sessions), `bind`, `bags`
(`[itemId] = count`), `reputation` (`factionID`, `name`, `reaction`, `current`, `min`, `max`,
`isHeader`, `atWar`), `spells` (`riding` 0/75/150, `mount` only when a watched mount spell is
known, `known` spell ids), `durability` (`pct`, `lowestSlot`), `pet` (`family`, `level`, `name`,
or absent when you have no pet).

**Completed quests.** `completed` is the union of:

- `C_QuestLog.GetAllCompletedQuestIDs()`, or `GetQuestsCompleted()` when a client build lacks it
  (`completedSource` names the one used);
- quests turned in this session (`QUEST_TURNED_IN` fires before the list includes them);
- a once-per-session check of `C_QuestLog.IsQuestFlaggedCompleted` for every id from 1 to
  max(120000, highest completed id + 20000). It runs 2,500 ids per frame, starts 3 s after the
  first export, pauses in combat, and refreshes the snapshot when it ends. `questScan` is
  `{ state, max, added, at }` (`added` = ids only the scan found);
- ids saved by earlier exports of the same character (matched by GUID; `completedKept` counts
  them), so the list never shrinks.

**Skills.** Forever's `C_SkillInfo.GetSkillLineInfo` returns a table (`skillID`, `rank`, `maxRank`,
`tempPoints`, `isCollapsed`, `skillLineCategoryID`); the Classic positional form is also read. `kind`
comes from the skill line category (6 weapon, 9 secondary, 11 profession) before the header name,
so it works in every client language. Collapsed headers are opened for the read and closed again;
the `SKILL_LINES_CHANGED` events that causes are ignored for a second so they don't start another
export.

Each collector sets its own flag: `questLogOk`, `skillsOk`, `positionOk`, `bindOk`, `bagsOk`,
`reputationOk`, `spellsOk`, `durabilityOk`, `petOk`. `taxiOk` is set only after a flight map
has been read; until then the flag is absent. `petOk` is true even when `pet` is absent.

`contracts/fixtures/GuideWebExport.sample.lua` is generated by running the real addon against
the WoW Forever mock:

`lua5.1 addon/tests/mock_client.lua > contracts/fixtures/GuideWebExport.sample.lua`

The harness checks event refreshes, the turned-in-quest fix-up, header expand/restore (with the
client's `SKILL_LINES_CHANGED` on each toggle, and that timers settle), the quest scan, the
`GetQuestsCompleted` fallback and that saved completed quests are kept.

## Troubleshooting

- *The app shows old data*: you haven't typed `/reload` or logged out since playing. WoW writes
  SavedVariables only at those moments.
- *"exists on several realms"*: pick the character under **Profile → Game sync**.
- *"Linked character … is not in the export"*: log in with that character once (so the addon
  exports it), or pick another character on the Profile page.

- *No chat message after `/gwe`*: the addon isn't loaded. Check the AddOns list and the folder name.
- *The app does not find the file*: you didn't `/reload` or log out after `/gwe`, or the WTF
  account folder differs.
- *Map position looks wrong*: report the `position` block. The HereBeDragons axis convention
  would then differ on this client, and `convert` in `pipeline/maps/savedvars.py` needs a look.

## The diary, and the old addon

**AdventureLog** also keeps a diary of each character, in the *character's* `SavedVariables\AdventureLog.lua`
(`AdventureLogDB`). The sync is in the *account's* file of the same name (`GuideWebExportDB`). `export.ps1` reads and
empties only the characters' files; everything that looks for the sync reads only the accounts' files, and also takes
`GuideWebExport.lua`, which the old addon wrote. The copy in Documents keeps that old name, so browsers that remember
it go on working.

While the old addon is still on, it does the export and AdventureLog's own sync waits; that logout saves the data in both
files. Delete `AddOns\GuideWebExport` after that. See `addon/AdventureLog/README.md`.
