# ForeverGuide: in-game guide addon plan

Status: **phases 0–7 built, game tests open; phases 8–10 open (§13).** Plan revised 2026-11-30 after the
routes were rebuilt to 40. Folder `addon/ForeverGuide/`, slash `/fg`.
Scope of the first release: **Horde 1–40**, the 13 rebuilt guides. At 40 the addon hands the player to the live site.

The UI follows the agreed mockups ("Tracker v2" on the design canvas): a tracker on the **left side**,
**resizable**, with **Behind you** (last 3 skipped quests) and **catch-up mode** (works through every skipped
step in route order, then returns to the route). A full **Guidebook** window comes in a later phase.

---

## 1. Goals and non-goals

**Goals**
1. One screen: the route is followed in-game, no alt-tab to the site.
2. **One thing at a time.** The site batches a town visit into one card; the addon breaks it into single NPC
   stops and walks them in the shortest order. In the field it is one *place* at a time: what lies together is one card (§7.2).
3. **Level-aware suggestions.** Out in the field, suggest the quest that fits the player's level; postpone
   quests that are too hard and bring them back later.
4. **An arrow that is right.** Correct direction and distance on every 1–40 zone, or a clear text fallback
   where the client cannot give a position.
5. **Performance first.** Near-zero CPU when idle, no garbage in per-frame code, only the guides in use in memory
   (budgets in §9). A feature that breaks a budget is not done.
6. **It knows who you are.** Race, class, level, zone, quest history, flight paths and hearthstone are read from the
   game. The addon proposes the right guide and the right step in it, and says why (§7.0).
7. Minimap button to show/hide, like other addons.

**Non-goals (v1)**
- Levels 40–60 in-game. Those guides are not rebuilt yet (`NOT_REBUILT` in `web/src/lib/routeBuild.ts`); the
  exporter refuses a guide on that list.
- A second route style. The site has one route now ("speedrun" is gone); the addon drops it too.
- Writing routes in the addon. It picks among the authored ones and the order inside a stop.
- Alliance.
- Live sync with the website (the AdventureLog addon keeps doing that; see §11).
- Editing routes in-game.

---

## 2. What we know about the client (research summary)

Three research passes (existing guide addons, the Forever client API, this repo). The key facts:

| Fact | Consequence | Source |
|---|---|---|
| Forever (Interface 16001, `WOW_PROJECT_ID` 18) uses the **Mainline `C_*` API**, not Classic Era. `GetQuestLogTitle`, `GetQuestsCompleted`, `IsQuestComplete`, `GetQuestLogLeaderBoard`, `SetMinResize` **do not exist**. | Use `C_QuestLog.*`, `SetResizeBounds`, `MenuUtil`. Feature-detect everything. | `addon/AdventureLog/API_REFERENCE.md`; Blizzard UI source, `forever` branch |
| `UnitPosition("player")` → world north, world west, z, instance. `GetPlayerFacing()` → radians CCW from north, nilable. `C_Map.GetWorldPosFromMapPos` and `C_Map.GetMapWorldSize` exist. | Arrow math in world yards (§6). | API docs; `WebExport.lua` (`mapBounds`) already builds the same map rects as HereBeDragons |
| `QUEST_ACCEPTED` has **one** arg (questID). `QUEST_TURNED_IN` can arrive late **or never**. `QUEST_LOG_UPDATE` can fire every second. | Coalesce events; confirm turn-ins via `QUEST_REMOVED` + `C_QuestLog.IsQuestFlaggedCompleted`. | Questie's Forever notes |
| Zephras Isle (2521) is a separate instance (2991) with a **real map rect**, 5562.5 x 3708.3 yd; Questie's notes said all zeros. `UnitPosition` there is untested. Darkspear Islands (zero rect per Questie) is unprobed. | Decide by testing for a zero or missing rect, never by zone name. Before release, check the Zephras arrow with a probe taken there (§6.1 check). | Probe 2026-11-29; Questie Forever notes |
| SavedVariables can fail to restore on a cold start (reproduced by Questie on an earlier build); writes before `ADDON_LOADED` get overwritten. | Initialise in `ADDON_LOADED`; defaults merge; never trust a table to exist. | Questie `docs/saved-variables-investigation.md` |
| `Texture:SetRotation` exists. | One arrow texture rotated, no 108-frame sprite sheet. | API docs |
| Addon Compartment exists on Forever. | Free extra entry point via the TOC. | Blizzard UI source |
| Licences: TomTom, Guidelime "All Rights Reserved"; RXP CC BY-NC-SA; WoW-Pro CC BY-NC-ND; LibDBIcon GPLv2+ (status unclear); HereBeDragons BSD. | **Write everything ourselves**, learn only. No libraries, like our other two addons. Own art (no Blizzard assets, CONTRIBUTING rule). | Licence files of each project |

**Confirmed on a live client** (1.60.1 build 71139, 2026-11-29, `/fg probe`, full output in
`research/client-probes/2026-11-29-durotar-troll-warrior.md`): `GetPlayerFacing` is CCW from north; positive
`SetRotation` is CCW (no sign flip in Geo); the §6.1 map-to-world formula is within 0.01 yd of `UnitPosition`
in the Valley of Trials; rects for 1411/1412/1413/1420/1421/1454/1456/1458 are usable; the minimap frame is
198 x 198 units; `MenuUtil` and `SetResizeBounds` exist, `SetMinResize` does not.

**Still to confirm in the game** (each one is a check `p3.*` of the test recorder, `docs/FOREVER_GUIDE_INGAME_TESTS.md`):
- rects of the 20–40 maps: 1416, 1417, 1424, 1434, 1435, 1437, 1440, 1441, 1442, 1443, 1445, 1450 and **2548
  Riverglades** (new in Forever); `UnitPosition` on Zephras Isle and in the Riverglades; the Darkspear Islands rect;
- `C_AddOns.LoadAddOn` on a load-on-demand addon: loads, `ADDON_LOADED` fires, works in combat (§5.4);
- `UnitRace` for a **Skyborne** (token and id): `Route.character()` relies on it and nobody has read it;
- `C_QuestLog.GetNumQuestLogEntries` / `GetInfo`, `GetProfessions`, `C_SpellBook.IsSpellKnown`, `UNIT_FLAGS` on taxi;
- the minimap radius in yards, and the §6.3 test with a target 50 yd east (`p6.arrow.east`).

---

## 3. What we reuse from this repo

| Asset | Use |
|---|---|
| Route packs `research/routes/horde-1-20/*` and `horde-20-40/*` (§3.1) | The data: 835 built steps, 748 quests. |
| Build pipeline `web/scripts/build-data.ts` (+ `routeSource.ts`, `compact-steps.ts`, `xp-sim.ts`, `enrich-complete.ts`) | The addon exporter runs **after** these, so it gets the same visible steps, `mergedIds`, simulated levels (`sim`) and validation as the site. |
| `web/src/lib/routeChains.ts`, `START_ZONES` in build-data | The chains. **The exporter imports `ROUTE_CHAINS`; it never keeps its own pack list.** Race only gives the default start (§7.0). |
| `web/src/state/visibility.ts` | Filtering rules (race / class / **start** `filter`, on steps, text lines and actions; `classes`; dungeon toggle; optional). The exporter keeps the filters in the data; the addon applies them at load for the actual character. |
| `content/questie-db/quests.json` | Per quest: `level`, `reqLevel`, `pre.single/group`, `exclusiveTo`, `breadcrumbFor`, `races`, `classes`. Drives ordering, dependencies and level gating. GPL-3.0, credited. |
| `web/src/state/questProgress.ts` `isStepDone` | The rules for "done from quest state". Ported to Lua so the site and the addon agree. |
| `web/src/lib/startHere.ts`, `passedSteps.ts`, `arrival.ts` | Guide for a level, steps the character has outgrown, arrival step. Ported to Lua (§7.0, §7.4). |
| `AdventureLog/WebExport.lua` | House style: Lua 5.1, no libraries, `safe()` pcall wrapper, `eventAllowed()`, `C_Timer` coalescing, map-rect code. |
| `addon/tests/mock_client.lua` + CI job "Addons: Lua checks" | Test harness; extend for the new addon. |
| `.github/workflows/release-addons.yml` | Add `ForeverGuide` to the three hard-coded lists. |
| `docs/DESIGN.md` tokens | Colours (bronze `#e0b85a`, done `#3d9a5a`, tip `#7eb3e0`, warn `#e0943a`). |

### 3.1 The guides, and what changed under the addon

| Guide | Levels | Steps | Tasks | Entered from |
|---|---|---|---|---|
| `durotar-1-12` | 1–12 | 94 | 198 | start (Orc, Troll) |
| `mulgore-1-12` | 1–12 | 70 | 146 | start (Tauren) |
| `tirisfal-1-12` | 1–12 | 77 | 189 | start (Undead) |
| `zephras-isle` | 1–14 | 93 | 192 | start (Skyborne); the only play-tested one |
| `silverpine-11-15` | 11–15 | 21 | 56 | Tirisfal |
| `barrens-12-20` | 12–20 | 130 | 225 | Durotar, Mulgore (12); Zephras (14); Silverpine (15): 4 arrival steps |
| `horde-20-40-01-barrens-a` | 20–22 | 48 | 81 | Barrens |
| `horde-20-40-02-barrens-b` | 22–25 | 64 | 113 | 01 |
| `horde-20-40-03-stonetalon-ashenvale-hillsbrad` | 25–27 | 30 | 73 | 02 |
| `horde-20-40-04-needles` | 27–30 | 40 | 102 | 03 |
| `horde-20-40-05-desolace` (30-35: Orgrimmar to Grom'gol) | 30–35 | 64 | 141 | 04 |
| `horde-20-40-06-stv-arathi` | 35–38 | 74 | 116 | 05 |
| `horde-20-40-07-swamp-riverglades` | 38–40 | 30 | 67 | 06 |

Added 2026-12-01: the five guides 40–50 (`horde-40-60-01` … `05`, modules `_40_43`, `_43_45`, `_45_47`, `_47_49`, `_49_50`). Later the same
day the two guides 50–54 (`06`, `07`, modules `_50_52`, `_52_54`). Then the guide 54–57 (`08`, module `_54_57`). Last the guide 57–60 (`09`, module `_57_60`): there is no hand-off any more, the route ends at 60. The counts below are from before that.

13 guides, 835 steps, 1699 tasks. Slugs are kept for old links; show the title, not the slug. A step's id prefix does
not name its guide (`horde-20-40:*` is in all seven), so always look the guide up.

Measured right after the rebase (2026-11-30). **All of these were repaired in phase 3**; kept as the record of what the
tests guard (`build-addon-data.test.ts`, `addon-conformance.test.ts`, `addon/ForeverGuide/tests/`):

| Problem | Effect |
|---|---|
| `encodeFilter` knows only race and class. `{start: …}` becomes `c:undefined` | All 20 start-filtered Barrens steps, its 4 arrival steps included, are hidden for everyone: the route breaks at 12 |
| A term with race **and** class keeps only the race (4 steps: Tauren Druid, Tauren Shaman) | Every Tauren gets class quests |
| Filters on text lines (10 uses) and on actions (12, Zephras) are dropped | Wrong lines; quests of other classes in the task |
| `ADDON_PACKS` is a hand-written six-pack list, hand-off fixed to the end of Barrens | Stops at 20 |
| Arrival flag, `dungeonId` / `dungeonPart` (155 steps), `elite`, tips and profession hooks are not exported | No arrival card, no dungeon suggestions |
| Speedrun in the exporter, `Route.lua`, `Progress.lua`, `/fg route`, tests | `tsc` fails (4 errors), 2 exporter tests fail |
| Committed `Data/*.lua` are from before the rebuild | Freshness check fails for every file |
| `Model/Places.lua` is keyed by hand-written step ids | Covers 13 steps of 1–20: 5 ids are gone and `barrens-12-20:118` is now the Mulgore arrival step; nothing for 20–40. Generate it from `fp.place`, labels and the next `goto` |
| Progress rules predate the site's passed steps | An imported level 22 is sent back to "Train level 14" |
| 234 text warnings over 1–40, 17 of them with generated text | Fix those 17 in the routes first |

---

## 4. Architecture

```
addon/ForeverGuide/
  ForeverGuide.toc         ## Interface: 16001, SavedVariables: ForeverGuideDB,
                           ## SavedVariablesPerCharacter: ForeverGuideCharDB, AddonCompartmentFunc
  Core.lua                 namespace, safe(), events bus, DB init + defaults merge, slash /fg (loads ForeverGuide_Commands)
  Data/Index.lua           generated, small: chains, guide titles / levels / next, module of each guide, start
                           evidence (§7.0). No quest meta, no steps.
  Loader.lua               loads a guide's module on demand, builds it, drops what is not needed (§5.4)
  Game/State.lua           reads the client for everyone but Progress (its own quests: the hot path); the watch that
                           notices when a decision may be due; what outlives one (§7.6)
  Events.lua          events -> what changed -> one update after the burst settles
  Model/Places.lua         does a bind location / taxi node match the place generated with the action
  Model/Route.lua          the task list for the character (filters, chain)
  Model/Progress.lua       done / skipped / postponed, cursor, catch-up queue
  ColdText.lua             generated: the text of ForeverGuide_Cold
  media/arrow.tga, here.tga, minimap.tga, grip.tga, box.tga   own art (web/scripts/forever-guide-arrow.mjs)
  tests/                   Lua tests (mock client), not shipped
addon/ForeverGuide_Suggest/    start, guide, step and reason (§7.0), first positions, /fg suggest and guide. Kept as text
                           (Text.lua, generated from Suggest.lua), compiled when a decision is due, let go 2 s later.
                               Start.lua / StartText.lua (phase 7): the part only a login, an answer or a command needs
addon/ForeverGuide_Cold/       rare code of Route, Loader and Progress (a guide opened, left, jumped to). The core has it as text and compiles it
                               for a frame (`NS.lazy`, Core.lua); the part itself is only for a client that cannot compile text
addon/ForeverGuide_Planner/    the planner (§7): Planner.lua stays; Plan.lua and Rare.lua are text. Loaded by the first
                               `NS.Loader.part("Planner")`, which brings Nav; plans after `NS.Planner.start()`
addon/ForeverGuide_Nav/        loaded by the first `NS.Loader.part("Nav")`: Geo.lua (map rects cache, map→world, distance/bearing; pure
                               functions, unit tested) and Arrow.lua (the arrow frame, 20 Hz while shown). §6.4
addon/ForeverGuide_UI/     the window (§8.6), loaded at login unless the player hides window and minimap button: Window.lua stays; View.lua (what
                               it says), Panel.lua (clicks, the list) and Frame.lua (the frames) are text
addon/ForeverGuide_Commands/, _Perf/   the other commands; /fg perf. Loaded by the first use
addon/ForeverGuide_<Module>/   generated load-on-demand data addons, shipped in the same zip (§5.4)
```

Rules: Lua 5.1, no external libraries, every client call through `safe()` or feature checks, every event
gated with `C_EventUtils.IsEventValid`, all files `luac5.1 -p` clean.

---

## 5. Data: exporter and format

### 5.1 Exporter
New script `web/scripts/build-addon-data.ts`, run with `npm run addon:data`, and by CI to check the
committed Lua is up to date (same pattern as the GuideWebExport fixture diff).

1. Reuse the site build (`build-data` functions) to get the **built** guides: every pack on `ROUTE_CHAINS` that
   is not in `NOT_REBUILT`. A newly rebuilt guide joins the addon with no exporter change; the addon's chain ends at
   the first guide that is not rebuilt, and that one is the hand-off.
2. **Unbatch** every step into **tasks** (§5.2).
3. Attach quest meta from the merged quest DB for every quest id used: `level`, `reqLevel`, `pre`, `exclusiveTo`,
   `breadcrumbFor`, race and class masks, giver and ender ids.
   Written **into the module that uses it**, not the index.
   Filters are encoded whole: every term keeps race, class, start and `not`, on steps, text lines and actions. An
   unknown filter field or a term with nothing in it fails the export; it is never written as a guess.
4. Write `addon/ForeverGuide/Data/*.lua` (deterministic output, sorted keys, no timestamps, so diffs stay
   readable).

### 5.2 Unbatching: from a site step to addon tasks
A batched site step (a "town stop" or "field trip") is an ordinary step with an ordered `actions[]` list where
each `goto` starts a new location followed by the quest actions done there. The exporter cuts at each `goto`:

```
site step tirisfal-1-12:044 (town stop, Brill)
  goto 61.72,52.05  home, turnin 8                  -> task 044.1  "Innkeeper Renee: set hearth, turn in A Rogue's Deal"
  goto 60.59,51.76  turnin 383, accept 427,99134,…  -> task 044.2  "Executor Zygand: turn in …, accept …"
  goto 60.6,52.3    complete 99134                  -> task 044.3  …
```

Each task keeps: the parent step id (progress stays keyed by **site step ids**, so site and addon stay
compatible), its index, one location, its quest actions, and its text. The text line is matched to the task by
order (the first text line is the step heading, then one line per location). If the counts don't match, the
exporter builds the text from the actions ("Turn in X, accept Y") and prints a warning so the route author can
fix the text.

A task is one of three **kinds**:
- `stop` — talk to an NPC/object: accepts, turn-ins, hearth, flight path, trainer, vendor.
- `field` — do objectives in an area (`complete`, `collect`, `xp`), optionally with a `mobArea` pin radius.
- `travel` — only a goto (or fly/hs).

Inside one site step, the exporter also computes **dependencies** between tasks:
- an `accept` of quest Q depends on the task that turns in any quest in `pre.single`/`pre.group` of Q;
- a `turnin` or `complete` of Q depends on the `accept` of Q;
- authored order is kept for anything the data can't prove independent (e.g. text that says "after").

Unbatched packs (Durotar, Silverpine, Barrens) are already one NPC per step; their tasks are 1:1 and the
nearest-stop ordering then works across the consecutive same-hub steps the build already merged
(`mergedIds`, `compact-steps.ts`).

### 5.3 Lua format (performance)
Prebuilt Lua tables, not a text DSL parsed at runtime (DSL parsing is what RXP/Guidelime do; it costs CPU on
every load and switch). To avoid paying memory for packs the character never uses, each pack file registers
a **builder function**:

```lua
-- Data/tirisfal-1-12.lua (generated)
local _, NS = ...
NS.packs["tirisfal-1-12"] = function()
  return {
    title = "Tirisfal Glades 1-12", levels = {1, 12}, next = "silverpine-11-15",
    tasks = {
      -- {stepId, kind, map, x, y, actions, text, deps, route, filter, sim}
      {"tirisfal-1-12:044", 1, 1420, 61.72, 52.05, {{"H"}, {"T", 8}}, "Innkeeper Renee: set your hearthstone, turn in A Rogue's Deal.", nil, 3, nil, 6.0},
      ...
    },
  }
end
```

The lazy function alone is **not enough**: see §5.4.

### 5.4 Loading: only what this character plays

> **Since 0.4 (2026-12-09): one folder.** The game's AddOns list showed 32 lines for the guide, one a module, and players
> found that worse than the memory it saved. Now every guide's file and every part's code is in `addon/ForeverGuide/` and
> listed in `ForeverGuide.toc` (the guides at its end, written by the generator), so all of it runs at login. What is
> kept of the design below: a guide is a builder until it is played (point 3), code is text until it is used, and once
> the character's chain is known the builders of every guide that is not ahead on it are dropped (`Loader.settle`). What
> is gone: load-on-demand addons, loading ahead, `ForeverGuide_All` and the 700 KB budget. Memory is about 1.9 MB at
> login and 1.8 to 1.9 MB in play at level 1, going down to 0.75 to 0.9 MB at 57 (`tests/perf.lua`, 64-bit Lua). The
> profession hooks are not in the addon's data any more (nothing showed them); tips and elites are, under each step.
> A guide that was dropped still needs a `/reload`. Folders of 0.3 left in the AddOns folder are never loaded; the addon
> says once a login that they can be deleted, and `npm run addon:install` removes them. The rest of this section is how
> it was until 0.3.
Measured with the 13 guides exported (Lua 5.1, 32-bit, exporter as it is today):

| What | Memory |
|---|---|
| All 13 files loaded, **no** guide built (a Lua function keeps all its constants) | **853 KB** |
| of which `Index.lua`, mostly meta of 748 quests | 152 KB |
| Barrens: function 92 KB, function + built 192 KB, **built with the function dropped 138 KB**, without texts 111 KB | |
| Durotar: 81 / 167 / **120** / 93 KB | |
| 30-35 guide: 60 / 120 / **85** / 63 KB | |

So at 1–40 the old design spends most of its 1 MB budget on guides the player will never see, and 40–60 would
double it. Design:

1. **Load-on-demand data addons** (`## LoadOnDemand: 1`, `## Dependencies: ForeverGuide`), loaded with
   `C_AddOns.LoadAddOn`: `ForeverGuide_Durotar`, `_Mulgore`, `_Tirisfal` (with Silverpine), `_Zephras`, `_Barrens`,
   and one a guide from 20 on, named by its levels (`_20_22` … `_38_40`). A module loads in one frame that cannot be split, so the planned 20–30 and
   30–40 ones (2.0–2.3 ms on a desktop, close to 4 ms on a slow PC) were cut in two, and in phase 7 once more: a builder in memory is 70–105 KB. TOCs and files are generated;
   `--check` covers them. The slash commands and `/fg perf` are a tenth one, `ForeverGuide_Commands`, written by hand. One zip. `release-addons.yml` ships one folder per addon today, so phase 10 teaches it folder
   groups. A character at level 5 loads one module of 12.
2. **Index under 20 KB.** Only what is needed to choose a guide without loading any. Quest meta is in the guide that uses it.
3. **Build, then forget.** A guide in use is built and its builder set to nil. When the cursor leaves a guide, its
   tables go too; only its open steps stay, as complete rows (text included, the newest 40), so Behind you and catch-up
   can show them (`P.left`). The guide left last stays until the next one loads, so `/fg undo` still works, when it and the new one have at
   most 220 tasks together (since phase 7; else an undo back into it asks for a `/reload`): never more than two are built. Builders stay only for guides still ahead in a loaded module. An addon loads once per session, so
   choosing a guide that was already dropped asks for a `/reload`; after it the Loader builds that guide first.
4. **Preload early, never late.** The next module loads when 5 steps are left in the guide, out of combat, not on a
   taxi and not within 2 s of a landing or loading screen. Module, tables, opening and first update are a frame each; what is
   loaded ahead stops at the module and waits as its builder. It is built and opened when the route gets there, also in a fight: three
   frames of under 1 ms each on a desktop.
   Nothing loads in combat unless the player asks for it: a login in combat waits for the end of the fight.
5. **Fallback**, chosen at runtime. When `LoadAddOn` does not deliver, the Loader switches on `ForeverGuide_All`, an
   ordinary addon with every module's data that is off by default, and asks for one `/reload`; builders off this
   character's chain are dropped after login. `npm run addon:install` makes it from the modules (nothing of it is in
   the repo); the release zip needs it too (phase 10). Nothing outside Loader knows which of the two it is.
   It is over the memory budget, see §9.
6. Interned strings, shared filter and deps tables. Text stays in the task rows: the strings live as long as the builder
   or the row either way, and no guide is built only to read progress from it and then kept.

---

## 6. Navigation: arrow done right

### 6.1 Maths (world yards)
- On first use of a map id, cache its rect: `GetWorldPosFromMapPos(id, (0.5, 0.5))` + `GetMapWorldSize(id)` →
  `{top, left, w, h, instance}`. Never call `C_Map` in the per-frame path (it allocates Vector2D tables).
- Target in world space: `north = top − h·y`, `west = left − w·x` (x, y in 0..1).
- Player: `UnitPosition("player")` → `pNorth, pWest, _, pInstance`.
- `dN = tNorth − pNorth`, `dW = tWest − pWest`, `distance = √(dN² + dW²)`.
- `bearing = atan2(dW, dN)` (radians CCW from north, same convention as facing).
- `rotation = (bearing − GetPlayerFacing()) mod 2π` → `arrow:SetRotation(rotation)` on an up-pointing texture.

**Worked example (from the mockup):** Thousand Needles, player at 53.9, 43.1, target at 46.0, 50.9, facing
north. dW = +347.6 yd, dN = −228.8 yd → **416 yd**, bearing **123°** CCW from north → the arrow points
**down-left (west-south-west)**. This becomes a unit test with the real map size from a GuideWebExport export.

### 6.2 States
| Situation | Shows |
|---|---|
| Normal | Arrow + distance + target name |
| Within 10 yd (leave at 15 yd, 2 samples) | "Here" check mark; the task can auto-complete if it's a travel task |
| Target on another continent | No arrow: "Go to Tirisfal Glades (Eastern Kingdoms) — take the zeppelin" |
| Instance, taxi, no facing, no position, secret value | Arrow hidden, text + coordinates only |
| Zero or missing map rect (Darkspear Islands, per Questie) | Coordinates + "see minimap" |

### 6.3 Verification
- Unit tests for Geo (pure functions) with fixed rects, including all four quadrants and the worked example.
- In-game: stand still, face north, set a target 50 yd east; the arrow must point right. Then turn 90° **right**, to the
  target; the arrow must point up (this said "left", which turns the arrow down). Checks `p6.arrow.east` / `.turn`.
- **Client answers phase 3 asks for** are checks of the test recorder (`addon/ForeverGuide_Test`, phase 3b), which replaced
  `/fg probe` and `ForeverGuide_LoadTest`: `p3.load.calm` / `p3.load.combat` (LoadAddOn), `p3.rect*` (2548, 2521 and the Darkspear
  Islands included), `p3.races` / `p3.skyborne`, `p3.position.2521` / `.2548` (§6.1 formula, off by < 1 yd), `p3.taxi`,
  `p3.minimap`, `p3.api.*`, `p3.events`, `p3.memory`. The test with a target 50 yd east is `p6.arrow.east`.
- Cross-check: target = the player's own position ±0.5% on each axis → distances must match
  `GetMapWorldSize` scale.

### 6.4 As built (phase 6)
`NS.Loader.part("Nav")` brings `NS.Geo` and `NS.Arrow`; nothing in the core loads it. Load it out of combat. Nothing points anywhere until
somebody calls `Arrow.point`: phase 7 decides at what, phase 8 shows it.

| For | Call | |
|---|---|---|
| Planner | `State.position()` → north, west, instance; `State.facing()` | nil when missing or secret |
| | `Geo.distance(north, west, instance, map, x, y)` → yards or nil | no garbage, any number of targets. `Geo.world`, `Geo.vector`, `Geo.rotation`, `Geo.rect` below it |
| | `Arrow.onMove(key, yards, fn)`; without fn: let go | fn(north, west, instance) after that many yards, first at once; only while the arrow is on screen and has a position. Do not add keys inside fn |
| | `Arrow.point(map, x, y, name, row)`, `Arrow.clear()` | the same place again only changes the name. Without coordinates: name only |
| | `Arrow.onArrive = fn(row, cursor)` | cursor (for `P.undo`) only when the row was ticked |
| UI | `Arrow.anchor(...)` as SetPoint, `Arrow.frame`, `Arrow.show(on)`, `Arrow.show()` after `db.arrow` changed | |
| | `Arrow.text()` → state, text, yards, name, target; `Arrow.onChange = fn(state, text)` | not called for yards |

- A map that has no rect is remembered; the arrow asks again when it is pointed at it and at every event, never in a tick.
- Instance ids decide, not names: the same id has an arrow, another one is "another continent", or a dungeon when the client says so.
  The zeppelin is only named between instances 0 and 1. `UnitPosition` without an instance id counts as no position.
- Taxi: `PLAYER_CONTROL_LOST` / `_GAINED`, looked at again a second later, and 20 yd a second without either. No position or
  facing: asked again every 2 s while the arrow is on screen, so it comes back without an event.
- Arrival: two samples 0.5 s apart within 10 yd, and not faster than 10 yd a second between them: two samples alone would tick what
  a mounted player only rides through. A ghost does not arrive.
- **Travel tasks are only the rows of arrival steps** (flag A, kind 3, no action). Of the 117 kind-3 rows without an action that
  have or lack a place, most are kills, errands and hand-ins in prose ("kill 8 Enchanted Skyhoppers"): being near proves nothing, so
  they stay a click. More can tick by themselves when the route data marks them as travel. A tick by arrival is made once a session for a
  row, and never against a tick or untick by hand, so Undo is not fought.
- The "Here" check mark is own art too (`media/here.tga`, `web/scripts/forever-guide-arrow.mjs`).

---

## 7. Planner: one task at a time, closest first, level-aware

### 7.0 Who is playing, and what should they play next

Read at login, on `PLAYER_LEVEL_UP`, and on `/fg suggest`: race, class, level, zone, completed flags, quest log,
hearthstone, known flight paths. Result: a **start**, a **guide**, a **step** and a one-line **reason**.

**Start zone.** Race does not say where someone levels: any race may play any zone (ROUTE_CONTINUITY.md rule 6). First
rule that answers wins:
1. The player's own choice (saved per character; `/fg start durotar|mulgore|tirisfal|zephras|auto`).
2. **Evidence:** completed or logged quests. Every turn-in in the five start-side guides belongs to exactly one of them
   (92 Durotar, 66 Mulgore, 93 Tirisfal, 104 Zephras, 29 Silverpine), so counting them names the start. Silverpine
   counts for Tirisfal. The index ships about 12 marker quests per start, spread over its levels, not all 384; a tie
   goes on to rule 3. A quest limited to one class or race is never a marker.
3. **Place**, up to level 5: standing in another race's start zone.
4. **Race:** Orc and Troll Durotar, Tauren Mulgore, Undead Tirisfal, Skyborne Zephras Isle.

**Guide.** The site's `guideForLevel` on that start's chain (last guide whose simulated start level is not above the
player's; a shared guide never starts before your own start guide ends), corrected by evidence: if quests of a later
guide are done, use that one; if the guide before is mostly open **and not outlevelled**, stay there.
**Step.** The current frontier rule (fewest open quest actions before it, finished ones after it), never before the
first step the simulator puts at the player's level − 1. A fresh start in a guide opens on its arrival step.

**Suggest, don't seize.** On the first login the addon shows one card: "Orc Warrior 14, 31 Durotar quests done →
The Barrens 12–20, Town stop 5. Follow / Choose another". A level 1 character with a clear answer starts directly.
Later the card comes back only when something really changed:

| Change | Suggestion |
|---|---|
| Guide finished | The next guide, with the arrival step's *Get there* / *With you* / *First* lines |
| 2+ levels above the guide's end, or most of what is left is grey | Move on to the guide for this level; lists what would be lost |
| Below the guide's level | Finish open quests of the guide before, else the grind the route names |
| Accepted quests in another start zone | "Follow Mulgore instead?" |
| Level 20+ with no evidence at all (new install, flags unreadable) | Guide by level, and says it is a guess |
| Alliance, or level 40+ | No route / hand-off card (§8.4). Nothing is loaded |
| Dungeon of the guide in level range, or the player joins a party of 3+ | Offers the dungeon steps (off by default, per character) |

A suggestion never moves the cursor by itself, is never shown in combat or while an NPC window is open, and a
declined one stays away until the reason changes. "Best" is only among our authored guides: the addon does not
invent routes. Class matters through `classes` / filters and class quests, race through race-locked quests.

**As built (phase 5).** Markers are text in the index: 12 a start-side guide, 8 a shared one, so that "quests of a later
guide are done" (2 markers) and "the guide before is mostly open" (under half) need no module. The card counts markers
("4 of 12 key Durotar quests done"), not all quests. A character without a saved position is put at the suggested one and
asked; who has a position keeps it until a yes. A finished guide still goes on by itself (the authored route, phases 2-4); its card only
says what the arrival step says. Evidence is looked at again 3, 13 and 43 s after a login without any. "Place" is read at
login only, so no zone event is registered; quests accepted in another start zone count from the second one on. A
declined suggestion is remembered by key (kind, guide, target); `/fg suggest` forgets all of them. Dungeon offers have a key for
the level and one for the party.
API for the card: `NS.State.listen(fn)` (then nothing goes to chat), `NS.State.suggestion()` -> suggestion, seen;
`NS.Suggest.accept() / decline() / options() / choose(guide) / check(true)`. Keep no function of `NS.Suggest`: its code goes
away. A suggestion is plain data: `kind` (first, guess, next, ahead, below, zone, dungeon, end, none), `text`, `lines`, `guide`,
`start`, `task`, `act` (Yes does something), `choose`, `url`.

#### Filters in the addon
`race`, `cls`, `start`, `not`, AND inside a group, OR between groups, exactly `matchesFilter`. Undead is also
"Scourge". Action and line filters apply when the task row is built for the character. Step done-ness follows the
site (a step counts as done from all its quest actions, whatever their filters say), but a task never *shows* an
action filtered out; `web/scripts/addon-conformance.test.ts` runs every start × race × class × dungeons setting through the TypeScript and
the Lua code. A filter in the data is a list of groups of terms: `"r:Tauren+c:Druid"`, `"!r:Orc"`, `"s:durotar-1-12"`.
An action carries its own (`{"A", 1, f = F[2]}`), a text with filters is a list of `{line, filter, what others read}`.
A start the addon does not know matches every start, as on the site. A dependency may point at a task that was
filtered out for this character: the planner (phase 7) must treat it as done.

#### Cursor and groups
The **route cursor** marks where the player is in the authored route. The planner decides which task inside
the current **group** to show next. A group is: one batched site step, or a run of consecutive single-NPC
steps in the same hub (`mergedIds`).

### 7.1 In town (stops)
As built (2026-12-03): **the shortest walk, one person at a time** (`Planner.lua` gather/choose, `Plan.lua` solve, text).
1. Candidates = open tasks of the group that can be done now (dependencies done, required level reached, not too hard). Tasks that
   wait only for one of them (a dependency, "after the task before it") join the walk after it.
2. **Places:** a stop is a place of its own. The walk goes through all of them and ends where the route goes on: the first later
   task that hands in one of their quests, else the next task with a place. It is exact (Held–Karp, backwards from that end) for up
   to 7 places; with more, or a place that cannot be measured (no map rect, another world), it is the nearest one, as before.
3. **What comes first:** dependencies; a task whose line repeats the one before (order 2); a breadcrumb's hand-in before the quest it
   leads to; and at one person (< 5 yd) the hand-in before the accept. Anchored tasks (order 1: an arrival, a strict step, an order
   word, no place) keep their place and end the walk.
4. **Which place now:** of the places that may be first, the one with the least `yards to it × 1.05 + rest of the walk from it`
   (of two as long, the nearer). Looked at again only when the player moved 8 yd (the arrow's tick) or Progress changed, never on
   a timer. The one on show stays until another is better by 15 yd. The walk itself is made again (text compiled) only when the
   set changed: a task done, opened, or its quest taken; not at every look.
5. The card says what to do at this person, and below it "Then" the rest of the walk, numbered. `/fg why` prints the walk.
   "Show the nearest" (`L.nearest`, `/fg next`) and a click on a row (`L.go`) still free the order until that task is done.
6. When the group is empty, the cursor moves to the next group. The planner never pulls tasks from a later group.

### 7.2 In the field (objectives)
Each `field` task belongs to a quest with a known level. Difficulty per quest:
- if the quest is in the log: `C_PlayerInfo.GetContentDifficultyQuestForPlayer(questID)` (0 trivial … 4 impossible);
- otherwise: `questLevel − playerLevel` with the client's own colour rule (≥ 5 impossible, ≥ 3 very hard).

Rules:
- **Suggest** the place where the shortest walk starts (§7.1): field tasks are places of the same walk as the stops of the group.
- **Too hard** (as built: red, unless the step is a dungeon or elite step; orange when alone, so a party of 2+ may do orange;
  in both the route's own sim level wins): the task is **postponed**. Any task with a quest objective two levels above the player is
  looked at, not only field tasks. It shows in the list as "Later · needs level N" and does **not** count as skipped.
- A postponed task comes back on its own when the player reaches the level (on `PLAYER_LEVEL_UP`), shown as a
  one-line suggestion: "Arnak Grimtotem is now level-appropriate · Go". It joins the catch-up queue.
- The route's authored order still wins between groups; the planner never pulls tasks from a later group.

**One place, one loop** (`Plan.lua` solve, `Trip.lua` the card; built 2026-12-03, before: one card per trip of a step).
- **A place** is one task, or field tasks whose monsters overlap: only objectives (and what is used or killed for them), their
  quests taken, the same side (cave or open ground), within 250 yd of each other, five at most, and reach(a) + reach(b) ≥ their
  distance. Reach is 75 yd around the goto, or how far the guide's **areas** go.
- **Areas** (`areas = " quest.0:x,y,r; … "` in each guide, tenths of a map percent; `build-addon-data.ts` `areasOf`): the
  step's own `mobArea` pin for one of the quest's monsters, else the QuestieDB spawns of its monsters, droppers (eight) and objects
  within 10 % of the goto: their centre and the radius that holds four in five, 2–15 %. Objective 0 only: QuestieDB's order of
  objectives is not the game's. Only steps with two field tasks or more on a map, and only areas that reach past 3 % of the goto,
  are written: about 7 KB for the 22 guides.
- **The loop** is the walk of §7.1 over the places of the step and ends at the hand-in town. One place is on show at a time; it is
  done when its counters are done (every task of it), not when the player walks past. A task is never split.
- **The card** shows the place: its tasks, what is done stays ticked; "Also here" (at most two objectives of later steps) is a hint
  on the card only. Done and Skip mean the open tasks of the place, one Back takes it back.
- **One target:** arrow, markers and card read the same place (`L.at()`'s 10th value); markers no longer mark "also here".
  **Game test open:** `p7.nearest`, `p13.card`.

### 7.3 Behind you and catch-up (agreed in the mockups)
- **Skipped** = not done, not postponed, and before the cursor.
- **Behind you** shows the **3 most recent** skipped quests (grouped by quest, with step count, distance,
  minutes). "+N older" opens the ☰ list.
- **Go** (or clicking an open earlier step in ☰) starts **catch-up**: the picked quest first, then every other
  skipped step in route order. It does not return to the route after one quest. Then list, "Skip quest",
  "Stop". When nothing is left: back on route at the cursor, toast "All caught up".
- Clicking a later step moves the cursor (skip ahead). Checkboxes only tick/untick.

### 7.4 Done-ness (same rules as the site)
Ported from `isStepDone`: `turnin` done when the quest is flagged completed; `accept` done when in the log,
completed, or excluded by `exclusiveTo`/breadcrumb; `complete` done when the objective is finished
(`GetQuestObjectives`), the quest is ready for turn-in, or completed. Plus manual ticks. Done-ness is
**derived**, so a player who did things out of order sees them ticked without doing anything.
Steps without quests (training, shopping, travel, `xp`) follow the site's `isPassedStep`: outgrown ones are passed, but
never a grind not reached, a flight path still missing, or an arrival step with nothing done after it. `joinedLevel`
is saved the first time the addon sees the character.
How the addon reacts to what the player does in-game is in §7.5.

### 7.5 Reacting to game actions: proof, not guesses
Many guide addons tick a step the moment you **open** an NPC (`GOSSIP_SHOW`, `QUEST_DETAIL`). That is wrong:
the player may only be looking at what the NPC offers. ForeverGuide ticks something **only when the game state
proves it happened**. Opening, reading or closing a window never changes progress.

**What counts as proof**

| Action | Ticked only when | Never ticked by |
|---|---|---|
| Accept quest Q | Q **is in the quest log** (`C_QuestLog.GetLogIndexForQuestID(Q)`), checked after `QUEST_ACCEPTED` / log change settles | Opening the NPC, reading the quest text (`QUEST_DETAIL`), declining |
| Turn in Q | `C_QuestLog.IsQuestFlaggedCompleted(Q)` is true | `QUEST_PROGRESS`/`QUEST_COMPLETE` windows (the reward screen can still be closed) |
| Objective of Q | `GetQuestObjectives(Q)[n].finished`, or Q is ready for turn-in | Killing one mob, looting one item |
| Travel / arrive | Within the radius for 2 position samples in a row | Passing through at speed on a mount (needs 2 samples ~0.5 s apart) |
| Hearthstone set | Bind location now equals the step's inn (`GetBindLocation()`), checked after the innkeeper interaction | Talking to the innkeeper |
| Flight path | The taxi node is now known (checked when the flight map opens or closes) | Talking to the flight master |
| Class training (phase 11) | A class trainer's **training list was opened and closed** (`TRAINER_SHOW`, then `TRAINER_CLOSED` or the player left). What was bought is the player's choice. The one exception to "closing a window changes nothing" | Talking, a quest hand-in at the trainer, profession / pet / weapon trainers, levels, the stop's quests |
| Profession trainer, vendor, other "soft" actions | **Never automatic** | — |

**Undo by the game.** Proof is re-checked, so a tick also goes away when the game says so:
- Accept Q, then abandon it (or it fails / times out) → the accept step is **unticked**, and so are the
  objective steps of Q (the game resets their progress). Steps that depend on Q (its turn-in, its follow-up
  quests) go back to "not available yet". The quest then **counts as skipped by choice**: it shows in
  *Behind you* labelled "abandoned", so the player can go back for it with one click, but the cursor does not
  jump back. The toast says "Abandoned Discipline — step 12 reopened · Undo" (Undo here only restores the
  tick in our UI; it cannot re-accept the quest). Accepting it again later ticks it again by proof.
- If the route had already moved past Q, nothing else moves; the abandoned quest just joins the skipped list.
  If Q was the current step, the card shows it again ("Accept Discipline again from Executor Zygand").
- `QUEST_REMOVED` without the completed flag → it was abandoned, not turned in. Because Forever's
  `QUEST_TURNED_IN` can be late or missing, the addon re-checks `IsQuestFlaggedCompleted` for up to 60 s
  (1 s, then backing off) before deciding.
- Took the alternative quest of an `exclusiveTo` pair, or the breadcrumb target directly → the other quest
  is marked "not needed", not skipped.

**Manual ticks vs. proof.** Two separate layers:
1. *Game proof* (derived, always up to date).
2. *Player override*: ✓ or untick by hand. It wins until the game state of that quest changes again.
   Example: the player unticks a turn-in that the game says is done → it stays unticked until they act on it.
   This prevents the addon "fighting" the player.

**Helpful while talking, without ticking.** When an NPC window opens and the NPC is the current stop (or any
stop in the current group, matched by NPC id from the quest data), the tracker **highlights what to do here**:
"Accept: Discipline, Patience · Turn in: Vital Intelligence", and quests the route does *not* want from this
NPC are marked "not on the route" so the player can skip them. Closing the window changes nothing.

**Calm advancing.**
- When the last action of a stop is proven, the card shows the check mark, but the arrow and the card switch
  to the next stop only after the NPC window closes or the player moves 5 yd away. The step is not yanked away
  mid-conversation.
- Several changes at once (accepting 4 quests in a row) produce **one** update after the burst settles
  (0.2 s), not four card flickers.
- Each automatic change can be undone from the toast ("Undo") for 5 s, and always from the ☰ list.

**Other sources of change.**
- Quests shared by a party member count only once they are in the player's log.
- Quests done before installing the addon (or on another computer) are read from the completed-quest flags at
  login, so the guide starts in the right place without any clicking.
- Never: combat log, other players' actions, target selection, or mouse-over.

**As built (phase 7).** `NS.Loader.part("Planner")` (out of combat; it brings Nav), then `NS.Planner.start()`. Nothing in the core loads it: until the UI
exists `/fg next`, `list`, `behind`, `go`, `stop` or `here` does. Progress stays the one that knows what is done; the planner shows one task of the group of
`P.current()`. `P.current()` is still the next one of the route, and not always the one on show.

| For | Call (`L = NS.Planner`) | |
|---|---|---|
| Card | `L.current()` → row, done, why | done: proven, but the player still talks. why: "route", "group" (another one of the step), "catchup". nil: see `P.loading()`, `P.finished()`; else everything left needs a skipped quest and `L.skip()` goes on with the next guide |
| List | `L.count()`, `L.row(i)`, `L.rows(from, to, out)` | row, state, what it waits for: now, can, done, na, passed, skipped, later (level), blocked (quest), open. `rows` fills `out`, three values a row: for a list that scrolls |
| Behind you | `L.behind(3)` → rows, how many in all | { key, name, steps, task, guide, yards, minutes, abandoned, back } |
| Catch-up | `L.catchup()` → rows or nil | the picked one first |
| Later | `L.postponed()` | { quest, name, level } |
| At an NPC | `L.talk()` | { accept, turnin, later, other } as names, or nil |
| Player | `L.go(x)`, `L.skip()`, `L.stop()`, `L.tick(row, done)`, `L.undo()` | go: a row of behind(), a quest id (a put-off one: "I want it now"), or a task. `L.change` = { kind, tasks, cursor, at }: what undo takes back, automatic or not |
| Hear | `L.listen(fn)` | fn(what, name): "task", "list", "talk", "later", "back", "caughtup" |

- **A group** is one site step of the built data: that is where `compact-steps.ts` already merged the stops of a hub.
- **The shortest walk** (2026-12-03, replaces "town stops in written order" of 0.3): stops and field places of a group are walked in
  the shortest order (§7.1, §7.2), with hysteresis, so the arrow no longer jumps between people by distance alone. "Show the nearest
  task" (`L.nearest()`, `/fg next`) and a click on a row of the step (`L.go`) free the order until that task is done. `/fg why` says
  for every task what it waits for, how its order is decided, how far it is, and the walk. In 1–60 runs 293–309 of about 2100 rounds
  come out of authored order (written order: 32–39), which is the point: the route's lines are not always the shortest walk.
- **Free order** only where it is proven: a task with a place whose actions are all quests, hearthstone, flight path, trainer or vendor, whose line
  has none of *after, then, before, last, first, once, until*, not an arrival step and not `tags.ordered` (exported as flag S). Anything else keeps its place:
  what is before it comes first, what is after it waits. Of tasks that share one line the later waits for the earlier. A quest whose required level
  the player does not have is not offered while something else is. In 1–40 runs 128–146 of about 800 tasks come out of authored order.
- **Too hard** also asks the route: a task it simulates for the player's level or one above is never put off, whatever the quest's level says (some quests of
  the route are 5 and more levels above its own level on purpose: "Hides for the Forsaken" 11 at 6.4). So a character on the route's levels is never sent
  away; one that is behind is. Elite steps (flag E) allow very hard, dungeon steps anything. `postponed[quest]` = level, 0 = the player wants it. The quest's turn-in and what
  follows from it wait with it (`I.deferred`); the cursor passes them, a guide can finish without them, and they come along in `P.left()`.
- **Skip** is a mark on the task (`skipped["step#idx"]`) until the cursor is past it, so that skipping the nearest stop does not skip those before it.
- **Catch-up** is only `{ on, pick, skip }`; its list is derived every time. Rows of guides that are gone are in it, with those that need a skipped
  quest (marked `blocked` in `P.left`'s list, not returned by it).
- **Calm:** held while `UnitExists("npc")` or `"questnpc"`; let go 0.3 s after a window closes without another one following, after 5 yards, or at a look every
  2 s where the client tells neither. A tick, skip or go by hand never waits.
- **NPC ids:** one text a guide (`npcs = " n1938a421t421 o55a7 "`, n NPC, o object), 1–2 KB, looked at when the player talks to somebody. Windows are
  listened to only while the group has quests to take or hand in and somebody listens.
- `UnitExists` / `UnitGUID` are read by `State.talking()` and `Rare.lua`; they and the window events live in the part, not in the core.

**Wishes for the route data** (not done here):
1. `tags.ordered` on steps whose order matters although the text does not say so; the exporter and the planner already know it.
2. A travel mark on steps that only say "go there" (`to-riverglades`, `to-arathi`, `return-stv`, `handoff-to-40-60`, …), so that they tick by arrival (§6.4).
3. A line of its own for each stop that shares one now (Devrak and Innkeeper Boorand in `barrens-12-20:005`, the Sarkoth line, Foreman Thazz'ril): only then
   their order is free.
4. The words above only where order is meant. "then" inside one NPC's line holds the whole rest of a town stop in order.
5. `sim` levels on dungeon steps (they have none), and the level meant where a quest's own level is far above its mobs.

### 7.6 What the addon is aware of
One module (`Game/State.lua`) reads the client; the rest reads State. Each signal has one owner event, one cost and one
use. A signal without a use in the route is not collected.

| Signal | Event (never polled) | Read | Used for |
|---|---|---|---|
| Level, XP | `PLAYER_LEVEL_UP`; `PLAYER_XP_UPDATE` only while an `xp` step is shown | 1–2 calls | Level gates, grinds, suggestions |
| Quest accepted / removed / turned in | `QUEST_ACCEPTED`, `QUEST_REMOVED`, `QUEST_TURNED_IN` | that quest only | Progress |
| Objectives | `UNIT_QUEST_LOG_CHANGED` (player), `QUEST_LOG_UPDATE` | quests **in the log** that the active guide uses | Progress, counts on the card |
| Zone | `ZONE_CHANGED_NEW_AREA` | `GetBestMapForUnit` | Arrival, start evidence, "you are in the wrong zone" |
| Position, facing | arrow tick only (§9) | 2 calls | Arrow, nearest stop, arrival |
| Taxi | `PLAYER_CONTROL_LOST` / `_GAINED` | `UnitOnTaxi` | Hide arrow, hold arrival, planner asleep |
| Flight paths, hearthstone | `TAXIMAP_OPENED`, `HEARTHSTONE_BOUND` | once each | `fp`, `home`, "fly to X" only if known |
| NPC window | `GOSSIP_SHOW`, `QUEST_GREETING`, `QUEST_DETAIL`, `*_CLOSED` | NPC id | Highlight what to do here; **never progress** (§7.5) |
| Bags | `BAG_UPDATE_DELAYED`, registered only while the shown step collects an item with no quest | item ids of that step | `collect`, profession "keep N" hooks |
| Class trainer | `TRAINER_SHOW`; `TRAINER_CLOSED` while the list is open | list, spellbook, action slots | Training stops, new ranks on the bars |
| Counters | `UNIT_QUEST_LOG_CHANGED`, `QUEST_LOG_UPDATE` (`BAG_UPDATE_DELAYED`, XP events), only while the card counts | the card's objectives, once a second at most | Numbers and bars on the card |
| Group, instance | `GROUP_ROSTER_UPDATE`, `PLAYER_ENTERING_WORLD` | size, instance type | Dungeon and elite suggestions |
| Death | `PLAYER_DEAD`, `PLAYER_UNGHOST` | flag | Corpse run: hold arrival and suggestions |
| Combat | `PLAYER_REGEN_DISABLED` / `_ENABLED` | flag | Defer loads, builds, layout and cards |

Never: the combat log, name plates, other players' data, chat. Secret values count as "unknown", and unknown never
ticks or moves anything.

---

## 8. UI

### 8.1 Tracker (left side, resizable)
- Default anchor: left, under the player frame. Movable (drag the header), resizable (bottom-right grip with
  `SetResizeBounds(250, 200, 560, 640)`), clamped to screen, position and size saved per character.
- Sections: header (guide name, progress `17 / 25`), current task (title, NPC or area, zone · coords ·
  distance), buttons ‹ ✓ › ☰, Behind you (max 3), or the Catch-up block.
- Rich text colours from DESIGN.md (quest names `#ffd24a`, NPCs friendly green, coordinates tip blue).
- Lock option (no drag, click-through header), scale slider (0.8–1.4), opacity.
- Hidden in combat? **No by default** (players want the step), but an option "fade in combat".

### 8.2 ☰ list
A flyout next to the tracker with the whole current pack. **Fixed pool of ~14 row frames**, re-used while
scrolling (only visible rows exist), so a 177-step pack costs the same as a 25-step one.

### 8.3 Minimap button
Own code, no libraries: a 31×31 button parented to `Minimap`, placed at `radius = Minimap:GetWidth()/2 + 10`
at a saved angle; drag to move along the edge; **left-click = show/hide tracker**, right-click = `MenuUtil`
menu (Guide for me, Dungeons on/off, Lock tracker, Arrow on/off, Reset position, Open guidebook later),
tooltip with the current task. Option "Hide minimap button" (then `/fg` or the Addon Compartment brings it
back). Also `## AddonCompartmentFunc` in the TOC.

### 8.4 Level-40 hand-off
When the chain ends, or the character is level 40+ on first load: a card "Levels 40–60 are on the website for now"
with the exact next guide (`https://theforeverproject.app/guide/horde-40-60-01-riverglades-stv`, from the generated
hand-off, not hard-coded) in a selectable EditBox (WoW can't open a browser), and a reminder that AdventureLog sync
ticks off what they've done. Below 40 nothing is ever handed off.

### 8.5 Slash commands
`/fg` toggle · `/fg list` · `/fg reset` (position) · `/fg suggest` · `/fg guide <name>` · `/fg dungeons on|off` ·
`/fg perf` (memory + timing) · `/fg start <zone>|auto` · `/fg level <level>` (start at your level).

### 8.5a The tracker's look since 0.3
Drawn as the game's own quest tracker, not as a window: no background and no edges unless the player sets one (Background in the
options, 0% by default), a yellow title with a thin line under it, and at its right end Skip, List and the button that folds the rows
away (`tracker.fold`, a click on the header does it too). A right click on the header is the menu: seven things that are done, of
which Options is the page with everything that is set once (arrow, markers, window, where to start, help). Counters are written as the game writes them, `- 3/8 Name`, light grey, darker when
done. The header's buttons have a back only when the window has one. Done is the box before the task's title, Back is "Undo" in the line
that says what changed and in the menu, Hide is in the menu (and `/fg`, and the minimap button). The window is as high as
its words, at most the height the player gave it; without a background clicks between the words go through to the game. Under the
task on show, "Then, in this step" lists what else the step asks for, in its order; a click on a line does that one now. A stop's
heading is cut to its place ("Town stop 3, Deathknell (level ~3.4)"), and quests a line does not name are named under it
("Accept: …", "Turn in: …"). Markers leave the monsters of an objective that is finished (`Marks.left`). A trainer visit where nothing
on the list can be paid for is no visit: the stop stays open and the window says what is missing.

### 8.6 As built (phase 8)
**The "Tracker v2" mockup is not in the repo.** §7.3, §8.1 to §8.5 and the colours of `docs/DESIGN.md` were the spec; nothing here claims to match the mockup.

- **Parts.** `ForeverGuide_UI` is load-on-demand. `Events.lua` loads it at the first `PLAYER_ENTERING_WORLD` out of combat (else after the fight); not at all when
  the player hides both window and minimap button: then `/fg` or the Addon Compartment brings it. `NS.openUI(true)` from code. The window starts the planner
  (`L.start()`), hiding it puts it to sleep (`L.sleep()`, new): no OnUpdate, timer, event, position or compiled text while hidden, and suggestions go to chat.
- **Nothing is decided in it.** View.lua asks `P`, `L` and `State` and only has the words. Every click is a word and an argument (`UI.act(word, arg)`), which is what the tests
  and the recorder use as well. `NS.UI` is the table; keep no function of it except those of Window.lua.
- **Tracker:** red header (guide, levels, "Step 17 / 62", x), rows that scroll, five buttons *Back · Done · Skip · List · Menu* (words, because the game's font has no ‹ ✓ › ☰).
  Back takes the last change back (tick, skip, jump, catch-up, automatic tick). Rows, top to bottom: toast with Undo (5 s), reload card, suggestion, first-run line, what to do at the
  NPC, the task (who, step, text with colours, place and yards, note of the step, how many places can be done now), catch-up block or Behind you (3, "+N older"), postponed line.
- **Layout:** the window has the size the player gave it (250–560 × 200–640, default 310 × 400); rows are measured, put under each other and scroll when they are more
  ("More below"). Two or three buttons share a line; their words wrap. Texts of the list are shortened at a word, the tooltip has all of them.
- **First run:** no setup. The task is there, the arrow points at it, one line says what to do, with *Got it* (`tracker.known`). A level 1 character is asked nothing.
- **☰ list** (*List*): 14 rows from one pool, `L.rows` once a scroll, box = tick or untick, click = `L.go`. The same frame shows every choice: menu, guides, starting zones, levels,
  Behind you, put off, chat commands. Every chat command has a line or a button; the test compares them. Esc closes it.
- **Minimap button:** own art, saved angle, left click shows and hides, right click is `MenuUtil`'s menu or, without it, the same lines in the list. Compartment: the same two clicks.
- **Options:** lock, size 80–140 %, background 100–0 %, fade in a fight, arrow on/off, *Move the arrow*, minimap button, everything back in its place.
- **Hand-off:** the link of `P.handoffURL()` in an edit box that selects itself and cannot be changed; *Choose a guide to play here*.
- **Yards** in the card change every 8 yards, in the arrow's own tick; with the arrow off there are none.
- **In a fight** it keeps working: no frame of it is protected, and the window's own size never changes by itself.
- **Missing in the client:** every call that may be missing goes through `UI.call` or a check (size bounds, moving, fonts, heights of texts, `MenuUtil`, tooltip, minimap, Esc list).
- **Chat:** what the window shows is not said in chat as well (`/fg status` and `/fg next` still are). Step ids and folder names left the messages.
- **Defaults taken** (nobody to ask): ‹ is *Back* = undo; `/fg` alone toggles instead of printing the help; tips, elites and profession hooks are not on the card (they were not in
  §8, and dropping them pays for the window: `NS.wantNotes` in `Cold.lua` keeps them).
- **Wish for the route data:** the two notes "Catalog has no role tips" and "catalog verified:false" in `the-drowned-city` steps are cut out by the window.

---

### 8.7 As built (phase 11): counters, training, action bars
- **Counters** (`ForeverGuide_UI/Goals.lua`, text). Title, one row an objective (box, name, count in a column of its own, thin bar), then the paragraph as smaller text. Done is a check
  mark and a colour. A number that goes up lights its bar for 0.6 s. The numbers are the game's own and never saved, so abandon, re-accept, relog and lost items need no rule.
- **Training.** The exporter makes class training a task of its own (action `L`), right after its stop (before its flight): `splitTraining`. It carries the nearest trainer of each class
  (QuestieDB, same map, 15 % around; a city: anywhere), resolved to one when the guide is opened; a town without the class has no such task. Not carried away by later quests, only by the
  stop for the next training; passed for a character that joined above it. `trained` = `level`, `stop` (the level of the stop it was for, so a level early counts), `next` (the next level
  that brings something), `n` visits (a tick's signature, so Undo holds until the next visit). Professions stay `R`.
- **Action bars** (`ForeverGuide_Train`, text, loaded by the first trainer). Out of combat, empty cursor, only spells learned in the visit, only slots with the highest rank known before; looked
  at afterwards. New spells are offered (*Put on bar*, first free slot of a visible bar), never placed unasked; a stance's bar is left alone. Option *Put new ranks on my action bars*.
- **Memory.** A guide drops what another race or class would see when it is opened (`slim` in `Cold.lua`): 10–30 KB, which pays for most of this. 64-bit: in play with the window, counters and
  trainer 692 of 700 KB. **Not met:** core 169 KB (165 before, with 40–50), a decision on the worst moment 721 KB for 2 s (702 before); gates 171 and 730, fallback 1260 / 1335 (1315 / 1400 with the guide 54–57, 1445 / 1510 with 57–60, 1450 / 1520 with the card of §7.2: only the mode that loads every guide at once).
- **Game test open:** `p11.*`. Nothing here has run in the client yet.

### 8.8 As built (phase 12): markers over people and monsters
- **Nameplates only.** Own art on a frame of our own, parented to the plate (`ForeverGuide_Marks`). No raid icon: on Forever only a click on a secure button may set one, nothing may clear it
  by itself, and the window would become protected.
- **Who.** Givers and takers from `npcs`, the trainer from the `L` action, monsters from `mobs` (exporter `mobsOf`, packed in base 36: creatures to kill, and 8 at most that drop each item). All monsters of a
  quest: our objective numbers and the game's need not agree. Objects have no nameplate.
- **When.** `Marks.set` is told the task at every look of the window and works only when it changed. The two nameplate events are registered only while somebody is to be marked.
  By unit, not GUID: who it was may be unreadable when the plate goes. Not in dungeons, not the dead, 40 markers at most. Motion is the client's animations: no OnUpdate.
- **Friendly nameplates** are the game's setting: never touched unasked, not in a fight, put back by the same line of the menu. Its name on this client is not known: three are tried (`p12.api`).
- **Game test open:** `p12.*`. Nothing here has run in the client yet.

## 9. Performance plan

**Budgets** (measured with `/fg perf`, `debugprofilestop`, `GetAddOnMemoryUsage`):

| Metric | Budget |
|---|---|
| Core load at login, index only | < 5 ms, < 150 KB |
| Data module load + build of the active guide | < 15 ms together, split so no frame spends > 4 ms |
| Memory in play: core + active guide + next guide + UI, after GC | **< 700 KB**, same at level 5 and at level 39 |
| Memory growth per guide finished | 0 (± 20 KB) over the whole 1–40 chain |
| CPU idle, tracker hidden | 0 (no OnUpdate, no tickers) |
| Arrow update | ≤ 20 Hz, < 0.02 ms per tick, 0 allocations |
| `QUEST_LOG_UPDATE` with nothing changed | < 0.02 ms, 0 bytes from our code, calls only for quests in the log |
| Objective progress (a kill) | < 0.1 ms, touches only that quest's tasks |
| Quest event burst (e.g. 10 accepts) | one recompute, < 1 ms |
| Login frontier over the chain | < 10 ms, split over frames |
| Worst single frame, any action, combat included | < 4 ms |

**After phase 3** (`lua addon/ForeverGuide/tests/measure.lua`, desktop Lua 5.1 32-bit, mock client; the game is slower):

| What | Reading |
|---|---|
| Whole addon loaded, no guide built | **1106 KB**, 975 KB of it data (`Index.lua` 158 KB). On disk 630 KB of Lua |
| A guide: built / its builder function | Barrens 102 / 51 KB, Durotar 82 / 44, 30–35 58 / 32, smallest (Silverpine) 23 / 13 |
| Tips, elites and profession hooks, only if built | 0–19 KB a guide, 98 KB for all 13 |
| Core + index + the 30–35 guide, every other guide dropped | **453 KB** (budget 700) |
| Building a guide | 0.05–0.15 ms |

| Recompute | Time | Garbage | Client calls |
|---|---|---|---|
| Unchanged, Durotar (143 visible tasks) | 0.16 ms | 25.4 KB | 186 |
| Changed, Durotar | 0.48 ms | 42.4 KB | 186 |
| Unchanged, Barrens (124) | 0.10 ms | 14.7 KB | 112 |
| Changed, Barrens | 0.35 ms | 28.1 KB | 112 |
| Unchanged, 30–35 (134) | 0.15 ms | 20.8 KB | 142 |
| Changed, 30–35 | 0.42 ms | 36.1 KB | 142 |

That is where phase 4 started (1052 KB after phase 3b took the probe out).

**After phase 4** (`lua5.1 addon/ForeverGuide/tests/perf.lua --times`, mock client). Found on the way: the Lua on the
development PC is **32-bit**, so every memory figure above this line and in §5.4 is too low for the game and for CI. "Before" and
"after" here are both 64-bit Lua 5.1.5.

| What | Before | After | Budget |
|---|---|---|---|
| Loaded at login, no guide | 1181 KB | **165 KB** (index 7.1), **over** | 150 (index 20) |
| In play, worst moment of 1–40, 4 starts × dungeons on/off | over 1181 KB | **681 KB** (Barrens and the guide before or after it built) | 700 |
| Growth a finished guide | – | 8–9 KB (the rows left open) | 20 |
| Modules loaded at level 5 / 39 | all 13 guides | 1 / 1 | – |
| Unchanged update: garbage (Barrens, 30–35) | 20.9, 29.1 KB | **0 bytes** | 0 |
| Unchanged update: client calls | 112, 142, whatever the log | 61 with 20 quests in the log (3 each + 1), none for others | logged only |
| Unchanged update: time | 0.10 ms, empty log | **0.0008 ms** empty, 0.010–0.013 ms with 20 quests | 0.02 ms |
| One quest changed | 0.21–0.26 ms, every task | 0.02–0.04 ms, that quest's 3–4 tasks of about 130 | 0.1 ms |
| Everything read again (click, loading screen) | – | 0.16–0.24 ms | 4 ms |
| Module load | – | 0.6–1.0 ms | 4 ms a frame |
| 500 events without news | – | 0 bytes | 0 |

Not met, with numbers:
- **Core at login: 165 KB of 150** (64-bit). 158 KB is our own code, 88 of it Progress. It was 185 before the slash
  commands and `/fg perf` became a load-on-demand part (`ForeverGuide_Commands`). What is left is needed as soon as there is a
  route; moving it into another addon would change the number, not the memory. The gate stops it at 170.
- **Fallback memory: 1031–1119 KB of 700** in play at the start of the chain. A client without load-on-demand has to hold the builders
  of every guide ahead: a file cannot be read later. Only if `LoadAddOn` does not work on Forever (`p4.api`, `p4.load.*`).
  The gate stops it at 1150.
- **The UI has 19 KB left** of the 700 at the worst moment (about 80 in the usual one). Phase 8 has to look at this again.

To know:
- Without `GetQuestIDForLogIndex` the update asks `GetLogIndexForQuestID` for every quest of the guide (one call each, no
  garbage). A quest that left the log without a completed flag is asked again in the next 60 updates.
- `GetQuestObjectives` at most once a second a quest: a second objective finished within the same second shows up to a
  second later. The throttle needs `GetTime`; the old progress tests have none, `tests/perf.lua` tests it.
- Level, hearthstone and XP are read when their event says so (with every update where the client lacks the event).
- Real milliseconds, frames and memory are not measured yet: checks `p4.*`.

Same rules, other speed: `tests/compare.lua` plays the new Progress next to the frozen old one (`tests/reference/`).
(Removed 2026-12-04 with `chaos.lua`, `detection.lua` and `ForeverGuide_Test/tests/`: the Lua tests are now `run.lua`,
`perf.lua` and AdventureLog's `mock_events.lua`, about three minutes together, each playthrough once per start at most.)

**After phase 5** (`tests/perf.lua --times`, 64-bit Lua 5.1.5, mock client; before = after phase 4, measured again):

| What | Before | After | Budget |
|---|---|---|---|
| Loaded at login, no guide | 165 KB (index 7.1) | **169 KB** (index 8.5), **over** | 150 (index 20) |
| In play, worst moment, no decision running | 681 KB | **677 KB** (22 of them the decision text) | 700 |
| The same by start: Durotar / Mulgore / Tirisfal / Zephras | 681 / 617 / 615 / 674 | 665 / 621 / 609 / 677 | 700 |
| While a decision is made | – | **+61 KB for 2 s**, 0.2 KB left after | 700 |
| Fallback (`ForeverGuide_All`), worst moment | 1119 KB | 1126 KB, **over** | 700 |
| Unchanged update | 0 bytes, 61 calls with 20 quests | the same | 0 |
| Unchanged update, time, 20 quests | 0.010–0.013 ms | 0.013–0.014 ms (noise) | 0.02 ms |
| Compiling the decision code, desktop | – | 0.75 ms, a frame of its own | 4 ms |

- Written as an ordinary load-on-demand addon the decision code took 61 KB for the rest of the session (core 183, worst 707): it broke the gates.
  So it is text (22 KB) that `loadstring` compiles and that is let go; a client without `loadstring` keeps the code.
- Paid for by: first positions and `/fg level`, flight paths, the slash command table and saved-data setup out of the core; `/fg perf` in an
  addon of its own; tips and elites of the guide just left (so after `/fg undo` back into it they are missing until a
  `/reload`); the two index lists of `Route`.
- **Not met:** core at login 169 of 150 (gate 170: 1 KB left). A decision that falls on the worst moment reaches **738 KB for two seconds** (677 + 61, added up).
  Without `loadstring` the core and the decision code together would be 61 KB more for the session. Fallback as in phase 4.
- Tests changed on purpose: `compare.lua` runs the addon without markers (the frozen reference knows no evidence) and gives the
  reference its own command table; the recorder's level 12 without history now opens the Barrens, as on the site.
- Room for the UI at the worst moment: 23 KB, about 38 when no `/fg` command was typed (the gate types one).

**After phase 6** (`tests/perf.lua --times`, 64-bit Lua 5.1.5, mock client; before = after phase 5, measured again). The gate now
plays 1-40 **with** the arrow loaded, on screen and pointed at every task.

| What | Before | After | Budget |
|---|---|---|---|
| Loaded at login, no guide | 168.8 KB (169.3 in today's gate) | **169.2 KB**, **over** (gate 170) | 150 |
| The arrow (Geo and Arrow), loaded | – | 24 KB, with its frame 26 | – |
| In play, worst moment, without the arrow | 677 KB | **665 KB** | 700 |
| In play, worst moment, with the arrow | – | **691 KB** | 700 |
| The same by start: Durotar / Mulgore / Tirisfal / Zephras | 665 / 621 / 609 / 677 | 683 / 639 / 634 / 691 | 700 |
| Fallback (`ForeverGuide_All`), worst moment | 1126 KB | 1140 KB, **over** (gate 1150) | 700 |
| Growth a finished guide | 8 KB | 8–9 KB | 20 |
| Arrow tick, running and turning | – | 0.0016 ms, **0 bytes**, 2 client calls (`UnitPosition`, `GetPlayerFacing`), no `C_Map` | 0.02 ms, 0 |
| 10 000 ticks; 10 000 frames at 250 a second | – | 0 bytes; 20 looks a second | 0; 20 |
| Distances to a whole guide (119 tasks) | – | 0.035 ms, 0 bytes | – |
| A new target | – | 0.003 ms | – |
| Unchanged update; one quest changed | 0 bytes; 0.034–0.040 ms | the same | 0; 0.1 ms |

- The first version of the arrow took 38 KB. It is written small (numbers in place, one look for every state), and Progress keeps two lists
  a guide less (the task lists of the quests are one number an entry): 12 KB back, which pays for half of it.
- `Loader.now` (tests only) left the core and pays for `State.position` / `facing`. The gate empties unused registers before it weighs.
- **Not met:** core 169 of 150, fallback, and a decision on the worst moment: 691 + 61 = **752 KB for 2 s**. **The UI has 9 KB left** at
  the worst moment (about 24 when no `/fg` command was typed). It will not fit without this: the next guide, loaded ahead, waits as
  its builder instead of its tables (`Loader`, stage 2 only when it is needed). Estimated at 20–30 KB at that moment; the guide
  then has to be built at the change, also in a fight. Phase 9, or phase 8 if it needs it sooner.
- Real milliseconds and memory are checks `p6.cost` and `p4.memory` (which now has the arrow in it).

**After phase 7** (`tests/perf.lua --times`, 64-bit Lua 5.1.5, mock client; before = after phase 6, measured again). The gate plays 1–40 with arrow **and**
planner started, weighs also while the next guide waits and every 60 rounds, and leaves out the test's own list of modules (6 KB).

| What | Before | After | Budget |
|---|---|---|---|
| Loaded at login, no guide | 169 KB | **159 KB**, **over** (gate 170 → 165) | 150 |
| In play, worst moment, arrow (after: and planner) | 691 KB | **639 KB** (gate 700 → 645) | 700 |
| The same by start: Durotar / Mulgore / Tirisfal / Zephras | 683 / 639 / 634 / 691 | 636 / 605 / 598 / 639 | 700 |
| **Free for the UI at the worst moment** | 9 KB | **61 KB** (a target of 60) | – |
| A decision at that moment | 752 KB for 2 s | **673 KB for 2 s** (decision code 61 → 34 KB), in the gate now | 700 |
| Fallback (`ForeverGuide_All`), worst moment | 1140 KB | 1103 KB, **over** (gate 1150) | 700 |
| Growth a finished guide | 8–9 KB | 8 KB | 20 |
| The planner | – | 42 KB: 28 code in use, 14 text | – |
| The arrow | 24.4 KB | 24.1 KB | – |
| Unchanged update, planner started; a kill that finishes nothing | 0 bytes | 0 bytes, nothing planned | 0 |
| 10 000 ticks while walking among 5 stops and more | – | 0 bytes, no `C_Map` call | 0 |
| Plan of a group, nothing new to show | – | 0.01 ms | 1 ms |
| Jump to another group: all read again, planned, shown, text compiled | – | 0.34–0.41 ms | 4 ms a frame |
| `L.behind(3)`, text compiled each time | – | 0.39–0.47 ms | 4 ms a frame |
| Guide change, also in a fight: tables / opened | – | 0.3 / 0.3–0.9 ms, a frame each | 4 ms a frame |
| Unchanged update, 20 quests; one quest changed | 0.016–0.017; 0.031–0.041 ms | 0.012–0.019; 0.031–0.047 ms | 0.02; 0.1 |

Where it came from (worst moment): the next guide waits as its builder (about 85 KB for the Barrens; §9 "After phase 6" guessed 20–30), one module a guide from 20 on,
the guide left last only when both are small, rare code as text (core, arrow, commands, planner), shared action lists, three lists a quest of Progress in one number and three kept
only for quests in the log.

- **Text code costs a moment of memory:** 15 KB (Plan, a new group or task), about 35 (Rare: lists and what the player does) or 40 (Cold: a guide opened or left) for one
  frame, then it is garbage. Phase 8 should ask for lists when something changed, not every frame, and `L.rows` once a scroll.
- **Not met:** core 159 of 150 at login in the gate, which also weighs Lua's growing string table (149.8 measured with the table already grown); fallback.
- Undo back into a big guide that was just left (Durotar, Barrens …), and "finish the guide before first", ask for a `/reload`; before it was immediate.
- A client with neither `loadstring` nor on-demand loading gets a message and no guide until `ForeverGuide_All` is switched on by hand.
- Tests changed on purpose: module names (perf gate, exporter tests), `passed.lua` and `conformance.lua` load the cold text, `detection.lua` does not count the
  Cold and Planner parts as modules. No result of Progress changed: `compare.lua` is as it was.

**After phase 8** (`tests/perf.lua --times`, 64-bit Lua 5.1.5, mock client; before = after phase 7, measured again). The gate plays 1–40 a third and a
fourth time with the whole window open: tracker, list, every page, options, arrow, planner.

| What | Before | After | Budget |
|---|---|---|---|
| Loaded at login, no guide | 159 KB | **158 KB**, **over** (gate 165 → 162) | 150 |
| In play, worst moment, without the window | 639 KB | **607 KB** (gate 645 → 620) | – |
| **In play, worst moment, whole window open** | – | **666 KB** | 700 |
| The same by start: Durotar / Mulgore / Tirisfal / Zephras | – | 658 / 632 / 626 / 666 | 700 |
| A decision at that moment, whole window open | 673 (no window) | **695 KB for 2 s** (decision code 34 → 29 KB) | 700 |
| Fallback (`ForeverGuide_All`), worst moment | 1103 KB | 998 KB, with the window 1056 KB, **over** (gates 1010, 1080; with 1–50 since 2026-12-01: 1115, window 1165, gates 1130, 1180) | 700 |
| The window | – | 59 KB: 11 code in use, 24 text, the rest frames and rows | – |
| Unchanged update, window and list open | – | 0 bytes, nothing written, one OnUpdate (the arrow's), no timer | 0 |
| 10 000 ticks while walking, yards in the window | – | 0 bytes | 0 |
| Hidden | – | no OnUpdate, timer, event of its own, position; a quest taken writes nothing | 0 |
| The window written again, code compiled each time | – | 1.4 ms | 4 ms a frame |
| The list scrolled, code compiled each time | – | 1.6 ms | 4 ms a frame |
| `L.behind(3)`; a jump to another group | 0.47; 0.34–0.41 ms | 0.47; 0.38–0.44 ms | 4 ms a frame |

Where the room came from:
- **Code kept as text is packed** (`packText` in `build-addon-data.ts`, `unpacked` in `Core.lua`): the 93 most useful words of a text stand at its head, the code has two
  characters for each. About 90 → 65 KB over all texts, the window's included, plain ASCII, one `gsub` to unpack, 0.05–0.1 ms.
- **Tips, elites and professions** (`NS.notes`) are dropped when their module has loaded: 3–21 KB a guide that nothing showed.
- What only a login or a chat line needs left `Suggest.lua` for `Start.lua`.
- The first version of the window took 116 KB. Now frames keep no field they do not need, one light serves all buttons, everything but 4 KB of source is text.

To know:
- The gate weighs the tables the addon has (a table with a user value for every frame, texture and text), not what the client keeps about a frame on its side (scripts,
  events): that is the mock's bookkeeping and is taken off, for the window runs only. One timer slot that the mock kept too long is emptied.
- **Not met:** core 158 of 150 at login, fallback (as before). A window look costs about three times the 0.5 ms of a plan because View and Rare are compiled for it; real
  milliseconds are `p8.cost`.
- Tests changed on purpose: `/fg` alone (run.lua), the words of a missing part (detection.lua), `nav`, `planner` and `detection` run without the window, `build-addon-data.test.ts` unpacks
  the texts. No result of Progress changed: `compare.lua` is as it was.

**After phase 9.** No budget moved: core 158 of 150 KB at login, window open 658 (Durotar) of 700, a decision on top 688, 64-bit. What is
left of the core is needed as soon as there is a route; the saved-data check added here is dropped after login.

**With the guides to 60 (2026-12-01, `tests/perf.lua --times`, 64-bit Lua 5.1.5, mock client).** The gate had been tuned on the 32-bit Lua
of the development PC again and failed 41 checks in CI. Measured on 64-bit, all four starts, dungeons on and off:

| What | Reading | Budget | Gate ceiling |
|---|---|---|---|
| Core at login | 171 KB (index 13.5) | 150 | 175 |
| In play, arrow and planner, no window | **691 KB** | – | 700 |
| In play with the window | **798 KB**, **over** | 700 | 810 |
| The same during a decision | **828 KB**, **over** | 700 | 840 |
| Fallback (`ForeverGuide_All`) | 1629 KB, 1710 with the window, **over** | 700 | 1645 / 1725 |
| Growth a finished guide | 7.4–7.7 KB | 20 | 20 |
| The window written again | 1.66 ms (1.88 before) | 4 ms a frame | – |
| The list scrolled | 1.32 ms | 4 ms a frame | – |

Every peak is the end of 54–57 (138 tasks, 127 KB built) with 57–60 waiting as its builder (234 tasks, 116 KB; 200 KB built). Nothing
leaks and no row is held twice: a session that played 1–60 holds 94 KB more than a fresh login, which is the parts loaded on the way
(commands, training) and the per-guide rows above. Up to 50 the worst moment is 597 KB without the window. The budget is met again
only by splitting the two guides into ones of about 100 tasks; until then the ceilings above only stop it from getting worse, and
`perf.lua` says so when it runs on a 32-bit Lua, where its memory limits prove nothing. The build names every guide of more than
210 tasks.

`tests/chaos.lua` (in CI) attacks the addon: every saved field with every wrong kind of value, every client function failing, returning nothing,
nonsense or a secret value, and random storms of quests, fights, flights, deaths, clicks, commands and reloads for all races and classes, with and without
text code, menus, fonts, minimap, tooltips and on-demand loading. 900 storms ran clean. It found and this phase fixed:
- saved data of the wrong kind (`joinedLevel`, `startLevel`, `postponed`, `ticks` …) raised errors at every update: checked once at login now (`clean`);
- a quest that left the log just before the guide was changed, and XP gained while no guide was open: an error from a timer or event;
- Back after a quest was skipped in a catch-up that had ended; the step list while a guide is being changed;
- an update that fails no longer stops those after it; a facing, group size, gossip list or saved position that is no such thing is "unknown".

Not covered by any mock: real milliseconds, taint, how the client draws it. Those are the game tests. On a client that is not in English, hearthstone and
flight path steps do not tick by themselves.

**Where phase 2 stood** (old routes, mock client, Lua 5.1 on a desktop; the game is slower and its API calls cost more):

| Case | Time | Garbage | Client calls |
|---|---|---|---|
| Unchanged `QUEST_LOG_UPDATE`, Barrens (91 visible tasks) | 0.08 ms | **12.6 KB** | **102** |
| Unchanged `QUEST_LOG_UPDATE`, Durotar (143 visible tasks) | 0.18 ms | **24.5 KB** | **198** |
| Changed state, Durotar | 0.42 ms | 36.1 KB | 198 |

The event can fire every second, so Durotar alone makes about 1.4 MB of garbage a minute while nothing happens. The
cause: `snapshot()` rebuilds a state string for **every** quest of the guide, sorts and joins it, then compares. A
cleaner string is not the fix; phase 4 replaces it:
- per-quest state is a **number** (bits: logged, ready, done, objectives), kept between updates;
- events mark quest ids dirty; only those are read again. `IsQuestFlaggedCompleted` is asked for all ids once per
  guide build and afterwards only for a quest that left the log;
- a quest → task-index list, so a change re-evaluates that quest's tasks (and those it excludes or opens);
- `passed`, `blocked` and step-done are kept incrementally, not recomputed over all tasks;
- `GetQuestObjectives` (returns fresh tables) only for dirty, logged quests; at most once per second per quest;
- the safe() wrapper stays at load and event edges; hot paths call client functions checked once at load.
- `Progress.lua` behaviour is frozen by its tests first: phase 4 changes speed, never results.

**Memory readings** (live client, Troll Warrior, Durotar, old 1–20 data): 1519.7 KB in the phase 0 probe (window open,
no GC); 956 KB with phase 2 after `collectgarbage("collect")`. The same readings on the new data are taken in phases 3
and 4. Every later phase records its own in its PR.

**Techniques**
1. **No OnUpdate unless needed.** The arrow frame sets `OnUpdate` in `OnShow` and clears it in `OnHide`; hidden
   when there's no target or the tracker is hidden.
2. **Throttle + skip unchanged.** 0.05 s accumulator; call `SetRotation` only when the angle changed by
   > 0.01 rad, `SetText` only when the whole-yard distance changed (pre-formatted string cache for 0–2000 yd
   is not needed; `string.format` only on change).
3. **No C_Map per frame.** Map rects cached; per tick only `UnitPosition` + `GetPlayerFacing`.
4. **Coalesce events.** `QUEST_LOG_UPDATE`, `QUEST_ACCEPTED`, `QUEST_REMOVED`, `QUEST_TURNED_IN`,
   `UNIT_QUEST_LOG_CHANGED`, `PLAYER_LEVEL_UP` set a dirty flag; one `C_Timer.After(0.2)` recompute.
   The quest-log snapshot is diffed; if nothing changed we stop there.
5. **Planner by movement, not by time.** Nearest-stop re-check only after > 8 yd moved (checked inside the
   arrow tick, which already has the position) or on a quest change.
6. **Load-on-demand data** (§5.4). Never parse text at runtime; never build a guide to answer a question the index can.
7. **No table churn.** Reuse scratch tables in the planner; rows from a fixed pool; locals for globals
   (`local atan2, sqrt = math.atan2, math.sqrt`).
8. **Bounded work.** The completed-quest check uses only the quest ids of the active guide (max ~150) plus markers, via
   `C_QuestLog.IsQuestFlaggedCompleted`, not `GetAllCompletedQuestIDs` over every quest in the game;
   spread over frames if ever larger.
9. **Combat.** No protected calls; the UI keeps working in combat but skips layout recomputes until
   `PLAYER_REGEN_ENABLED` if any frame size would change.

**Readings of the walk (2026-12-03).** The planner is 48 KB when loaded (was 44; gate 46 → 50): the walk is about 3 KB
of text (`PlanText` 3.2 → 6.4 KB) and 1 KB of code in use. Guide data on disk 1104 KB with the areas (was 1098; gate 1100 → 1110). An unchanged update and 10 000 arrow ticks still make no garbage; a kill that finishes nothing plans
nothing.

**Perf gate in CI** (`tests/perf.lua`, mock client, counts not clocks, so it cannot flake): allocations per unchanged update, client
calls per update, tasks touched per quest change, modules loaded per character, memory after GC for each of the 13
guides, and growth over a full simulated 1–40 run of all four starts. 10 000 arrow ticks and 500 quest events must not
grow `collectgarbage("count")`. Real milliseconds are checked in the game with `/fg perf` (per-section
`debugprofilestop`, worst frame, memory, loaded modules); off by default, no cost when off.

---

## 10. Saved data

- `ForeverGuideDB` (account): minimap angle/hide, arrow on/off, scale, lock, `opacity`, `fade`.
- `ForeverGuideCharDB` (per character): `ticks[stepId]`, `skipped["step#idx"]`, `postponed[quest]` (level, 0 = wanted), cursor (step id + task
  index), `catchup` (`on`, `pick`, `skip`, `back`), `tracker` (`at` = point, relative point, x, y; `w`, `h`, `hide`, `known`, `arrow` = place; checked when read), chosen start, `detected` start and `sure` (there was evidence), `place` (a guide that still has to
  load), `trained` (§8.7), `joinedLevel`, dungeons on/off, declined suggestions, schema `version` for migrations.
- Initialise in `ADDON_LOADED`, merge defaults, tolerate a missing or partial table (Forever restore bug).
- Schema **version 2**: drops `routeStyle`, moves dungeons to the character; `/fg` data of version 1 keeps ticks and
  cursor (its `joinedLevel` is 1: nobody knows at what level it joined). A cursor whose step id is
  gone falls back to the frontier, never to step 1.
- Step ids are the site's ids; never renumbered (ROUTE_FILES.md rule), so progress survives data updates.

---

## 11. Relationship to the website and AdventureLog

- Same route data, same step ids, same done rules → the addon and site agree.
- AdventureLog is the way to sync **to** the site. Later option (not v1): ForeverGuide writes its manual
  ticks into its SavedVariables in the same `steps` shape the site's profile import already reads, so
  "Import" on the Profile page can pick them up.

---

## 12. Testing

1. **Exporter tests (Vitest):** unbatching of a town stop and a field trip (Tirisfal fixtures), dependency
   edges from `pre`, text/action matching warnings, deterministic output.
2. **Lua unit tests (lua5.1, mock client):** Geo maths (worked example, quadrants, other continent, nil
   position), planner (nearest, hysteresis, dependencies, postpone and return), progress (derived done,
   catch-up queue order, last-3 grouping), event coalescing (QUEST_TURNED_IN missing → QUEST_REMOVED path).
   **"No false ticks" suite (§7.5):** open/close a quest giver, read quest text, open the reward screen and
   close it, talk to the innkeeper/flight master without acting → assert nothing changed. Then abandon a quest
   → its accept and objective steps untick, it appears in Behind you as "abandoned", the cursor stays;
   re-accepting ticks it again; manual untick survives a `QUEST_LOG_UPDATE`.
   **Detection suite (§7.0):** each race × each start by evidence, by place and by race; tie; Orc leveling in Mulgore;
   Undead past Silverpine; level 14 Skyborne opens Town stop 5; level 22 import; level 30 with no flags; Alliance; 40+.
   **Conformance:** for 4 starts × races × classes × dungeons on/off the visible step list equals the site's.
   **Full run:** all four starts play 1–40 on the mock client with no stuck task and no guide left loaded behind.
3. **Perf gate** (§9) in CI.
4. **CI:** add the addon to "Addons: Lua checks" (luac, TOC check, tests) and a "data is up to date" check.
5. **In-game checklist per release:** fresh Orc, Tauren, Undead and Skyborne to level 6, plus one existing character of 20+ and one of 30+; arrow direction
   test (§6.3); `/fg perf` numbers in the PR; reload and relog keep position, size and progress.

---

## 13. Phases

Each open phase is **its own session** on its own branch off `feature/foreverguide-addon`, merged back before the next
one starts (each edits files the one before it made). A phase is done when its row is met, CI is green, and `/fg perf`
numbers are in its commit or PR. It ends by updating this table.

**In-game testing happens once, after phase 10, from the script of §13.1** (decided 2026-11-30). Until then every "in the game" condition in
the table is *deferred*, never claimed: a phase is marked "built, game test open", and every check that needs the
client becomes a check in the recorder (phase 3b) plus a step in `docs/FOREVER_GUIDE_INGAME_TESTS.md`, in plain
words: which character, where to stand, what to do, what should happen. Code must not depend on an unanswered probe: where the
client's answer is unknown, build both paths, pick at runtime, and test both on the mock client.
Nothing is copied, pasted or photographed. The recorder writes results to SavedVariables; Claude reads the file.

| Phase | Content | Done when | Session |
|---|---|---|---|
| **0. Probe** ✅ | `/fg probe`, facing, rotation, map sizes | Done 2026-11-29 (1–20 maps) | |
| **1. Data** ✅ | Exporter, unbatching, quest meta, freshness check | Done for the old 1–20 routes | |
| **2. Core + progress** ✅ | TOC, DB, events, derived done-ness, cursor, commands | Done for the old 1–20 routes; its tests pass | |
| **3. Data to 40** ✅ | Everything in the §3.1 repair table: chains from `ROUTE_CHAINS`, whole filters, line and action filters, arrival and dungeon fields, generated places, no speedrun (save version 2), passed steps, the 17 text fixes, probe extended to 20–40 maps, Skyborne and `LoadAddOn` | Done 2026-11-30: 13 guides, 570 characters conform, 1–40 mock runs for all starts with dungeons on and off. Client answers open: game test (§6.3) | |
| **3b. Test recorder** ✅ | `addon/ForeverGuide_Test/`, a development-only addon (never in the release zip, no cost to the main addon): a small window that walks the tester through the checks one by one, measures what it can by itself, asks Yes / No / note for what only eyes can judge, and logs errors, perf numbers, client build, race, class, level, zone and time. Writes its own per-character SavedVariables, resumes after `/reload`, relog and crash (answers since the last save are asked again), caps its size, stores no player names. Each check has an id and the phase it belongs to; other phases register theirs (`addon/ForeverGuide_Test/README.md`). `npm run addon:results` finds the WTF files, prints a short pass / fail / not run summary by check id, full detail of one id on request. Replaced `/fg probe` copy-paste (`Probe.lua` is gone from the main addon) and absorbed `ForeverGuide_LoadTest` (now `ForeverGuide_TestLoadA` / `B`). `npm run addon:install` copies the addon folders to the game | Built 2026-11-30, game test open: mock-client tests of recorder, reader and installer pass; every open probe of §2 is a check; `FOREVER_GUIDE_INGAME_TESTS.md` started. Never run in a client: the window's look, `ReloadUI` from its Save button and the error hook included | |
| **4. Performance core** ✅ | §5.4 loader and load-on-demand modules, slim index, §9 incremental progress, `/fg perf`, perf gate in CI | Built 2026-11-30, game test open (`p4.*`). Met: every §9 budget the mock client can measure, except core at login (165 of 150 KB on 64-bit) and, on the fallback path only, memory in play (§9). Existing tests unchanged (setup only) and run on both paths; new and old Progress agree on 1–40 for all starts, dungeons on and off, both paths, and on random sequences | **Opus 5.5, high** |
| **5. Detection and suggestion** ✅ | `Game/State.lua`, `ForeverGuide_Suggest`, markers in the index, commands (§7.0, §7.6) | Built 2026-11-30, game test open (`p5.*`): chat-only suggestion right for a fresh and an existing character. Detection suite green on four client kinds (modules on demand or not, text compiled or not): every race x start by evidence, log, place, race and choice; `guideForLevel` equals the site's for 4 starts x 60 levels. Not met: core 169 of 150 KB, 738 KB for 2 s when a decision falls on the worst moment (§9) | Opus 5.5 |
| **6. Navigation** ✅ | Geo, Arrow, states, arrival (§6.4) | Built 2026-11-30, game test open (`p6.*`: the direction check, positions on 2521 and 2548, every map's rect). Geo, state and arrival tests green; 10 000 ticks with 0 bytes; memory in play with the arrow 691 of 700 KB. Not met: core 169 of 150 KB, 752 KB for 2 s when a decision falls on the worst moment, 9 KB left for the UI there (§9) | Opus 5.5 |
| **7. Planner** ✅ | `ForeverGuide_Planner`: nearest stop, hysteresis, level gating, postpone / return, Behind you, catch-up, calm advancing, NPC highlight, undo; memory first (§7.5 "As built", §9) | Built 2026-11-30, game test open (`p7.*`; "Brill and Crossroads play in distance order" is part of `p7.nearest`, on any character). Planner and no-false-ticks tests green with and without compiled text; 1–40 with the planner for all starts, dungeons on and off, and two levels below the route, without a stuck task. Not met: core 159 of 150 KB, fallback | Opus 5.5 |
| **8. UI** ✅ | `ForeverGuide_UI`: tracker, suggestion and arrival cards, Behind you, catch-up, ☰ list with row pool, minimap button, menu, hand-off (§8.6) | Built 2026-11-30, game test open (`p8.*`). The Tracker v2 mockup is not in the repo: built from §7.3, §8 and DESIGN.md, no match claimed. Window tests green (every button, state and page, 1–40 for all starts by its buttons, every task of every guide in the smallest window and in others, missing client calls, reload, nonsense in saved data); 666 of 700 KB with everything open. Not met: core 158 of 150 KB, fallback | Opus 5.5 |
| **9. Perf pass + polish** ✅ | Adversarial review and stress test (`tests/chaos.lua`), fixes, README | Built 2026-11-30 in the coordinating session, game test open. Core 158 of 150 KB and the fallback stay over budget; the profile on a real client at 5, 15, 25 and 35 is part of the game tests | Opus 5.5 |
| **9b. Game test script** ✅ | `ForeverGuide_Test/Script.lua` drives the window and makes `FOREVER_GUIDE_INGAME_TESTS.md` (`tests/script.lua --write`) | Built 2026-11-30: 6 sessions, about 70 minutes, 2 new characters; rules, buttons, commands, dry run of every session and the document are checked in CI (in Lua, not Vitest) | Opus 5.5 |
| **9c. Live link** ✅ | `npm run addon:link` / `addon:unlink` (`web/scripts/addon-link.ts`) | Built 2026-11-30, tested on a temporary folder. With the link there is no `ForeverGuide_All`: if `LoadAddOn` fails in the game, unlink and use `addon:install` | Opus 5.5 |
| **10. Release** ✅ | `release-addons.yml`: ForeverGuide as a group of folders with `ForeverGuide_All`, never the test addons, refused while the version is 0.0.x, and an error when the data changed since the last release and the version did not. README row | Prepared 2026-11-30. 0.1.0 is the first public test build (decided 2026-12-01, before the game tests were finished): session 1 was played on a Troll Hunter 30 without Lua errors; new characters, Skyborne, Riverglades (36+) and the level-40 hand-off were not tried in the game. Later releases: raise `## Version:` in every `ForeverGuide*.toc` (the exporter copies it into the modules) | Opus 5.5 |
| **11. Counters, training, bars** ✅ | Live counters, training proven by a visit, new ranks on the action bars (§8.7) | Built 2026-12-01, game test open (`p11.*`). Mock tests green on both client kinds | Opus 5.5 |
| Later | Guidebook window, site sync of ticks, 40–60 guides as they are rebuilt, Alliance | — | |

### 13.1 The game test script (phase 9b, its own session, after phase 9 and before phase 10)

`docs/FOREVER_GUIDE_INGAME_TESTS.md` grows by phase while the addon is built. That is a reference, not something to play
from. Phase 9b turns it into a script for one tester who just wants to be told what to do. Decided by the user 2026-11-30.

**Shape.** Sessions, each on one character, in the order that needs the least work. Every session starts with a box:

> **Session 2 · Create a new Orc Warrior** · about 15 minutes · start: the game's first step · finishes with **Save**, then log out

and is then a numbered list. One line is one action, with three fixed parts:
**Do** (one action, the exact text to type or the exact button) → **You should see** (one observable thing) →
**Then** (nothing, "by itself", or which button: Yes / No / Does not work / Skip).

**Sessions, at most six:** 1 an existing character of 6+ (install check, commands, arrow, flight, suggestion);
2 a **new** character, level 1 to about 4 (first login, start detection, accept / abandon / turn in, tracker, "opening a
window ticks nothing"); 3 a **new** character of another race in the same or another start zone (start detection by place
and by choice), only as far as its checks need; 4 an existing character of about 12–20; 5 one of 20–40; 6 Skyborne or
Zephras Isle. Each says **use an existing one if you have it, otherwise: create / skip**. New characters are welcome when
they cost minutes; nothing ever asks to level one for hours, and whatever only a rare character can show is marked optional.

**Rules**
- Every check is in exactly one session, and no action is asked twice: checks that share an action (one flight, one fight,
  one quest) share its line. Checks by themselves are not listed as actions.
- No developer words, check ids, phase numbers or budgets in the script. Those go to an appendix "For Claude" with the map
  line → check id. Exact places: town, NPC name, coordinates.
- Every command appears exactly as typed. Every command, button and label named in the script exists in the code: a
  Vitest test reads the script and compares it with the registered commands, buttons and checks, both ways.
- The recorder window shows the **same sessions, order, wording and numbers** ("Session 2, step 4 of 18") from one shared
  source, so the window alone is enough and the document is the overview. At login it says which session fits this
  character, and at the end which character to play next and whether to create one.
- A total at the top: sessions, minutes, new characters. Target: under 90 minutes; say so if it cannot be reached.
- A dry run on the mock client walks every session as each character and proves that each step can be reached, finishes,
  saves, resumes after a reload, and that the reader reports every check.
- The last lines: what to do when the game shows an error or the window is missing, how to remove the test addon, and
  "tell Claude: tests done".

---

## 14. Risks

| Risk | Mitigation |
|---|---|
| A client API behaves differently from the docs (facing sign, rotation direction) | Phase 0 probe before UI work; single place to flip a sign in Geo. |
| Batched text lines don't line up with locations | Exporter warning + generated fallback text; fix data at the source. |
| Nearest-first order breaks a deliberate authored order (e.g. an NPC must be visited after another) | Dependencies from quest data + keep authored order when not provably independent; per-step `tags.ordered` opt-out the route author can set. |
| Postponing removes a quest the route relies on later | Postponed quests come back on level-up and are always listed; the route cursor never skips past a dependency of the current group. |
| SavedVariables restore failure | Defaults merge; derived done-ness from the quest log means progress largely rebuilds itself. |
| Data drift between site and addon | Same exporter run in CI; CI fails when generated Lua is stale. |
| `LoadAddOn` missing or different on Forever | Probe in phase 3, fallback in Loader (§5.4), same tests run both ways. The fallback costs about 1 MB. |
| Wrong start or guide detected | Player's choice always wins, the reason is shown, nothing moves without a yes. |
| Routes are edited while the addon is built | Generated data plus the freshness check; a guide is picked up from the chain, not a list. |
| Phase 4 changes behaviour while chasing speed | Tests are frozen first; old and new progress run side by side on the full 1–40 simulation and must agree. |
| Licence | Everything written by us; QuestieDB-derived data stays GPL-3.0 and is credited; addon GPL-3.0-or-later like the others. |
