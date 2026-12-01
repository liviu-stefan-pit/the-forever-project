# AdventureLog

<img src="branding/icon-128.png" alt="AdventureLog icon: an open journal with a quill tracing a route, and a red recording light" width="96" height="96">

AdventureLog is a World of Warcraft Forever addon. It keeps a diary of each character while you play, and saves your progress so the guide site can tick off what you have done (`/gwe`). A friend can install this folder by itself; the rest of the guide project is not required.

It is part of [The Forever Project](https://github.com/liviu-stefan-pit/the-forever-project).

> **Experimental.** Please report problems at
> https://github.com/liviu-stefan-pit/the-forever-project/issues.

## What it does

While you are logged in, the addon records:

- where you go
- quests
- experience
- loot
- kills
- deaths
- time

On logout (or `/reload`), WoW saves that diary into the addon's SavedVariables file. The addon cannot write the adventure folder on disk by itself. A small script on your computer does that after you leave the game.

## Install

This addon is for **WoW Forever 1.60.1** only.

1. Download [AdventureLog.zip](https://github.com/liviu-stefan-pit/the-forever-project/releases/download/adventurelog-latest/AdventureLog.zip) and unzip it, or copy the `AdventureLog` folder, into:

   `World of Warcraft\_forever_\Interface\AddOns\`

   You should end up with `Interface\AddOns\AdventureLog\AdventureLog.toc`.

2. Type `/reload` in game, or restart the client.

## Slash commands

| Command | What it does |
| --- | --- |
| `/adv status` | Shows whether logging is on |
| `/adv pause` | Stops recording |
| `/adv resume` | Starts recording again |
| `/adv probe` | Prints how many API checks passed |
| `/gwe` (or `/guidewebexport`) | Saves your progress for the guide site; then `/reload` |

## Export

Close the game first. If you leave it open, the script still writes the adventure files, but it will not clear the in-game diary.

1. In the addon folder, double-click **Export Adventure.bat**.
2. The script writes a folder named after your character:

   `World of Warcraft\_forever_\Adventures\<Character> - adventure\`

   That folder holds:

   - one `.jsonl` file per play session
   - a summary `.json`
   - a README
   - a raw copy of the SavedVariables file the game wrote

3. It also makes a zip with the same name, next to that folder, so you can email it to
   contact@theforeverproject.app if you want to help improve the guides (see [Privacy](#privacy)).

The in-game data is cleared only after the backup, the session files, and the zip all check out, and only if `Wow.exe` is not running. If the game is open, the data is left as it is.

Running the exporter twice does not duplicate sessions.

## Optional: play, then export

**Play with AdventureLog.bat**, in the same addon folder, starts the game. After the game closes, it runs the same export.

## Sync with the guide site

1. Log in with your character. The addon exports once by itself shortly after login, and refreshes the
   snapshot when you accept or turn in a quest, level up, gain skill, gain or spend gold, change gear, open
   the flight map, and on logout.
2. To export right now, type **`/gwe`** (or `/guidewebexport`). Chat confirms what was exported.
3. Type **`/reload`** or log out. **WoW only writes the file on `/reload` or logout**, never while you play.

The file is written to:

```
World of Warcraft\_forever_\WTF\Account\<account>\SavedVariables\AdventureLog.lua
```

It holds the character you exported most recently.

After login the addon also checks every quest id one by one (a few seconds, spread over frames so the
game doesn't stutter) and adds any completed quest the game's quest list left out. Completed quests from
earlier exports are kept, so the list never shrinks.

### Copy the file to Documents

WoW is usually installed under Program Files, and Chrome and Edge refuse to open files there for a website
("contains system files"). Double-click **`Copy to Documents.bat`** in the addon folder and leave its
window open while you play. It copies the export to

```
Documents\TheForeverProject\GuideWebExport.lua
```

and copies it again after every `/reload` or logout. Close the window to stop. It only reads
that file and only writes that one folder in Documents.

The first time, Windows may warn about a file from the internet: choose **More info**, then **Run anyway**.
Or, before unzipping, right-click `AdventureLog.zip`, open **Properties** and tick **Unblock**.

If the addon is not inside the WoW folder, pass the folder that holds `WTF`:
`"Copy to Documents.bat" -WowRoot "D:\Games\World of Warcraft\_forever_"`.

### Upload on the site

Open the guide site's **Profile** page and upload or import `GuideWebExport.lua` (the copy in
`Documents\TheForeverProject`). The site reads the file in
your browser and marks your completed quests on the matching profile. It also shows your level, skills,
gold, gear and current quest log. Uploading never unticks a step.

In desktop Chrome or Edge you can choose the file once under **Game sync** on the Profile page; after that
the **Sync** button re-reads it with one click. See
[docs/GAME_EXPORT.md](https://github.com/liviu-stefan-pit/the-forever-project/blob/main/docs/GAME_EXPORT.md).

### What the sync holds (privacy)

The addon only reads game information and writes it to its own SavedVariables file. It sends nothing
anywhere; nothing leaves your PC unless you upload the file yourself.

For the character you are playing, the file contains:

- name, realm, character GUID, race, class, faction and level
- XP, rested XP and whether you are dead or a ghost
- completed quest ids and your current quest log with objective progress
- skills and professions with their ranks
- gold (in copper)
- equipped gear, bag contents (item ids and counts) and gear durability
- reputations
- known flight points, your hearthstone location and your current position
- known spell ids, riding skill and mount
- your pet's family, level and name, if you have one

It also stores the game version and the map bounds of each zone, which the project uses to check
coordinates.

### Coming from GuideWebExport

GuideWebExport is part of AdventureLog since 1.3.0. Install AdventureLog, log in and out once with both addons on (this
carries your data over), then delete the folder `AddOns\GuideWebExport`. Start `Copy to Documents.bat` from the
AdventureLog folder from now on; the copy has the same name, so the site still finds it. If you chose the game's own file on the site, choose the new one once. Older data stays in
`SavedVariables\GuideWebExport.lua` until you delete it.

## Timestamps

Each event can carry these time fields:

- `ts` is real clock time.
- `t` is seconds since you logged in this session.
- `pt` is your total `/played` time. That is the speedrun clock. Time spent logged out is not counted.
- `afk` is idle time.

The session header's `playedAnchor` is the first `/played` answer of the session, and `playedAnchorT` is the `t` it arrived at. Every event's `pt` equals `playedAnchor + (t - playedAnchorT)`. Later answers (each level up, logout) are logged as `played` events with their `drift` and kept in the header as `playedAnchorLast`; they do not move `pt`.

## Changes in 1.2.0

Nothing was renamed or removed: old fields keep their names and meaning, new ones are added.

- **Idle and AFK no longer count as active time.** An idle or AFK span still open when you log out is now closed (`idle_end` / `afk_end` with `closedBy: "logout"`). Each end event carries `credited`, the seconds it added after overlap with the other kind. The summary takes that time out of `sessionActive`, out of each zone's `activeSec` (into `idleSec`) and out of each level's `activeSec`, and adds `totals.awaySec`.
- **No false abandons.** Item-collection quests leave the log just before `QUEST_TURNED_IN`. A removal now waits 1.5 seconds and is logged as `quest_abandon` only if no turn-in follows.
- **Header and `pt` agree** (see Timestamps). Before, the header kept the last `/played` answer while events used the first.
- **`level_up`** has `from` and `to`. `level` is unchanged (the level you left). Summary level rows now use `from`; before, they were one level too low.
- **`xp`** has `source` (`kill`, `quest`, `explore`, `other`), `npcId` and `mob` for kills, `questId` for quests, `area` for exploration, `restedBonus` and `groupBonus` from the kill line, `restedUsed` from the rested pool, and `gained` (correct across a level, where `delta` goes negative). An XP update that arrives before its turn-in waits up to 1 second for it.
- **Objective names.** Objectives logged before their names load are marked `textIncomplete` and the event `namesPending`. When the names load, `quest_progress` is logged again with `namesResolved: true`.
- **Quest giver and ender.** `quest_accept` has `giverNpcId` (or `giverObjectId`), `giverName`, `giverType`, `giverX` / `giverY` / `giverMap` (your position at the dialog), `giverFrame`, and `giverItemId` for item-started quests. `quest_turnin` has the same fields with the `ender` prefix. Without a dialog: `giverErr`.
- **Quest rewards.** `quest_turnin` has `rewardChoices`, `rewardItems`, `rewardMoney`, `rewardXp`, and the pick as `chosenIndex`, `chosenItemId`, `chosenName`.
- **Trainers.** `trainer` has `npcId`, `trainerType` and `numServices`. Each purchase logs `trainer_learn` (name, rank text, cost, skill line, reagents when the client exposes them; Forever does not, so `reagentsErr`). `trainer_close` has `spent` and `learned`.
- **Object use.** `object_use` logs a quest pickup, a searched object or a note: `objectId`, `name`, `via` (`loot`, `spell`, `gossip`, `detail`, `complete`, `text`) and your position. Loot slots from an object have `sourceType: "GameObject"` and `objectId` (`npcId` stays for old readers); the summary keeps them out of mob drop tables.
- **Group credit.** `mob_kill` has `via` (`xp_chat` or `unit_dead`), `tracked`, `inFight`, `grouped`, `groupSize`, `groupCredit` (grouped and not in your fight), `groupBonus` / `restedBonus`, and `killSecShort` when the mob was first seen less than a second before it died.
- `/adv probe` also checks the APIs these use.

## Before a serious run

Do this once on a throwaway level-1 character, not on the character you care about:

1. Accept a quest.
2. Kill something and loot it.
3. Die once.
4. Take a flight if you can.
5. Ding if you can.
6. Type `/reload`.
7. Run **Export Adventure.bat**.
8. Open the session `.jsonl` and look through it.

A missing value must have an `Err`, `Secret` or `textOther` field next to it. If you see a bare empty value, do not start the real character. Send the file back.

`/adv probe` prints how many API checks passed. Run that in game if you want a quick count before you export.

## Privacy

AdventureLog writes only to WoW's SavedVariables and, through the export script, to a local folder and zip on
your PC. Nothing is uploaded anywhere; sharing the zip is your choice.

**What a log contains:** your character's name, realm, race, class and faction; where you went and when
(real clock time and `/played`); quests, experience, loot, gold, kills, deaths, flights and group size. Loot and
money messages about other players are not kept: the log records only that one happened, never their name.

**If you email it** to contact@theforeverproject.app: the zip is used only to check and improve the guide routes. It is not
published, and your character name and realm do not appear in anything that goes into the project. The zip is
deleted when that work is done, and at the latest 12 months after it arrives. Ask at the same address and it is
deleted sooner. See [PRIVACY.md](https://github.com/liviu-stefan-pit/the-forever-project/blob/main/PRIVACY.md).

## Icon and store images

The icon shows an open journal with a quill tracing a route, and a red recording light, on the guide site's Horde/Alliance disc. The master is
[`branding/icon.svg`](branding/icon.svg) (animated with CSS, still under *reduce motion*); everything else is
rendered from it with `node web/scripts/render-addon-icons.mjs AdventureLog` (needs Chrome or Edge and ffmpeg).

| File | Use it for |
| --- | --- |
| `media/icon.tga` | In game: the AddOns list shows it next to the name (`## IconTexture:` in the `.toc`). Ships in the zip. |
| `branding/icon-400.png` | **CurseForge** project avatar (square, 400 x 400). Also the **Wago** project icon. |
| `branding/icon-256.png` | Wago or anywhere that asks for a smaller square logo. |
| `branding/icon.gif` | **WoWInterface**: no project avatar there, so add it as the first screenshot. Also forums and Discord (256 px, animated). |
| `branding/icon.webp` | Animated, 400 px, transparent corners, for pages that take WebP. |
| `branding/icon-128.png`, `icon-64.png` | Small still versions (READMEs, link previews). |
| `branding/icon.svg` | The guide site's Addons page (a copy lives in `web/public/addons/`). |

Store sites change their size rules, so check the upload form; the 400 px PNG is the safe default.
`branding/` is left out of the release zip; only `media/` ships.

## Licence

GPL-3.0-or-later. See [LICENSE](LICENSE) and
[NOTICE.md](https://github.com/liviu-stefan-pit/the-forever-project/blob/main/NOTICE.md).
