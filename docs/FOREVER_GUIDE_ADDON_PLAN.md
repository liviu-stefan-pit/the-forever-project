# ForeverGuide: in-game guide addon plan

Status: **plan, not built yet.** Working name `ForeverGuide` (folder `addon/ForeverGuide/`, slash `/fg`).
Scope of the first release: **Horde 1–20 only.** From level 20 the addon hands the player to the live site.

The UI follows the agreed mockups ("Tracker v2" on the design canvas): a tracker on the **left side**,
**resizable**, with **Behind you** (last 3 skipped quests) and **catch-up mode** (works through every skipped
step in route order, then returns to the route). A full **Guidebook** window comes in a later phase.

---

## 1. Goals and non-goals

**Goals**
1. One screen: the route is followed in-game, no alt-tab to the site.
2. **One thing at a time.** The site batches a town visit into one card; the addon breaks it into single NPC
   stops and orders them by distance from the player.
3. **Level-aware suggestions.** Out in the field, suggest the quest that fits the player's level; postpone
   quests that are too hard and bring them back later.
4. **An arrow that is right.** Correct direction and distance on every 1–20 zone, or a clear text fallback
   where the client cannot give a position.
5. **Performance first.** Near-zero CPU when idle, no garbage in per-frame code, small memory footprint
   (budgets in §9).
6. Minimap button to show/hide, like other addons.

**Non-goals (v1)**
- Levels 20–60 in-game (link to the site instead).
- Alliance.
- Live sync with the website (the existing GuideWebExport addon keeps doing that; see §11).
- Editing routes in-game.

---

## 2. What we know about the client (research summary)

Three research passes (existing guide addons, the Forever client API, this repo). The key facts:

| Fact | Consequence | Source |
|---|---|---|
| Forever (Interface 16001, `WOW_PROJECT_ID` 18) uses the **Mainline `C_*` API**, not Classic Era. `GetQuestLogTitle`, `GetQuestsCompleted`, `IsQuestComplete`, `GetQuestLogLeaderBoard`, `SetMinResize` **do not exist**. | Use `C_QuestLog.*`, `SetResizeBounds`, `MenuUtil`. Feature-detect everything. | `addon/AdventureLog/API_REFERENCE.md`; Blizzard UI source, `forever` branch |
| `UnitPosition("player")` → world north, world west, z, instance. `GetPlayerFacing()` → radians CCW from north, nilable. `C_Map.GetWorldPosFromMapPos` and `C_Map.GetMapWorldSize` exist. | Arrow math in world yards (§6). | API docs; `GuideWebExport.lua:82–124` already builds the same map rects as HereBeDragons |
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

**Still to confirm:** `UnitPosition` on Zephras Isle, the Darkspear Islands rect, the minimap radius in yards,
and the §6.3 test with a target 50 yd east (needs the phase 3 arrow).

---

## 3. What we reuse from this repo

| Asset | Use |
|---|---|
| Route packs `research/routes/horde-1-20/*` (durotar-1-12, mulgore-1-12, tirisfal-1-12, silverpine-11-15, barrens-12-20, zephras-isle) | The data. ~677 source steps. |
| Build pipeline `web/scripts/build-data.ts` (+ `routeSource.ts`, `compact-steps.ts`, `xp-sim.ts`, `enrich-complete.ts`) | The addon exporter runs **after** these, so it gets the same visible steps, `mergedIds`, simulated levels (`sim`) and validation as the site. |
| `web/src/lib/routeChains.ts`, `START_ZONES` in build-data | Race → starting pack → chain (Orc/Troll Durotar, Tauren Mulgore, Undead Tirisfal (balanced via Silverpine), Skyborne Zephras) → `barrens-12-20` → hand-off. |
| `web/src/lib/resolveRoute.ts` | Filtering rules (race/class `filter`, `classes`, route style, optional). The exporter keeps the filters in the data; the addon applies them at load for the actual character. |
| `content/questie-db/quests.json` | Per quest: `level`, `reqLevel`, `pre.single/group`, `exclusiveTo`, `breadcrumbFor`, `races`, `classes`. Drives ordering, dependencies and level gating. GPL-3.0, credited. |
| `web/src/state/questProgress.ts` `isStepDone` | The rules for "done from quest state". Ported to Lua so the site and the addon agree. |
| `GuideWebExport.lua` | House style: Lua 5.1, no libraries, `safe()` pcall wrapper, `eventAllowed()`, `C_Timer` coalescing, map-rect code. |
| `addon/tests/mock_client.lua` + CI job "Addons: Lua checks" | Test harness; extend for the new addon. |
| `.github/workflows/release-addons.yml` | Add `ForeverGuide` to the three hard-coded lists. |
| `docs/DESIGN.md` tokens | Colours (bronze `#e0b85a`, done `#3d9a5a`, tip `#7eb3e0`, warn `#e0943a`). |

---

## 4. Architecture

```
addon/ForeverGuide/
  ForeverGuide.toc         ## Interface: 16001, SavedVariables: ForeverGuideDB,
                           ## SavedVariablesPerCharacter: ForeverGuideCharDB, AddonCompartmentFunc
  Core.lua                 namespace, safe(), events bus, DB init + defaults merge, slash /fg
  Data/Index.lua           generated: packs, chains, quest meta (level, reqLevel, pre) for 1–20 quests
  Data/<pack>.lua          generated, one per pack; each registers a *function* (lazy, see §5)
  Model/Route.lua          builds the task list for the character (filters, chain, route style)
  Model/Progress.lua       quest state cache, done/skipped/postponed, cursor, catch-up queue
  Model/Planner.lua        next-task choice: nearest stop inside a batch, level gating (§7)
  Nav/Geo.lua              map rects cache, map→world, distance/bearing (pure functions, unit tested)
  Nav/Arrow.lua            the arrow frame (20 Hz while shown)
  UI/Tracker.lua           left, resizable tracker: current task, Behind you, catch-up, ☰ list
  UI/StepList.lua          ☰ flyout, fixed pool of row frames
  UI/Minimap.lua           own minimap button (drag, toggle, menu)
  UI/Handoff.lua           level-20 hand-off card with copyable URL
  media/arrow.tga, icon.tga, minimap.tga   own art
  tests/                   Lua tests (mock client), not shipped
```

Rules: Lua 5.1, no external libraries, every client call through `safe()` or feature checks, every event
gated with `C_EventUtils.IsEventValid`, all files `luac5.1 -p` clean.

---

## 5. Data: exporter and format

### 5.1 Exporter
New script `web/scripts/build-addon-data.ts`, run with `npm run addon:data`, and by CI to check the
committed Lua is up to date (same pattern as the GuideWebExport fixture diff).

1. Reuse the site build (`build-data` functions) to get the **built** guides for the six 1–20 packs, for
   both route styles.
2. **Unbatch** every step into **tasks** (§5.2).
3. Attach quest meta from QuestieDB for every quest id used: `level`, `reqLevel`, `pre`, `exclusiveTo`,
   `breadcrumbFor`.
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

Only the active pack and the next one are built; the rest stay as un-called functions. Positional arrays
(not keyed tables) keep memory low. Estimated data size: well under 300 KB of Lua for all six packs.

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
- In-game probe: stand still, face north, set a target 50 yd east; the arrow must point right. Then turn
  90° left; the arrow must point up. Record in the PR.
- Cross-check: target = the player's own position ±0.5% on each axis → distances must match
  `GetMapWorldSize` scale.

---

## 7. Planner: one task at a time, closest first, level-aware

The **route cursor** marks where the player is in the authored route. The planner decides which task inside
the current **group** to show next. A group is: one batched site step, or a run of consecutive single-NPC
steps in the same hub (`mergedIds`).

### 7.1 In town (stops)
1. Candidates = open tasks in the group whose dependencies are done.
2. Pick the **nearest** candidate to the player (squared world distance, no sqrt).
3. Re-evaluate only when the player has moved > 8 yd or a quest event happened (not on a timer while
   standing still). Add hysteresis: switch target only if another candidate is closer by > 15 yd, so the
   arrow doesn't flip between two NPCs standing side by side.
4. When the group is empty, the cursor moves to the next group.

### 7.2 In the field (objectives)
Each `field` task belongs to a quest with a known level. Difficulty per quest:
- if the quest is in the log: `C_PlayerInfo.GetContentDifficultyQuestForPlayer(questID)` (0 trivial … 4 impossible);
- otherwise: `questLevel − playerLevel` with the client's own colour rule (≥ 5 impossible, ≥ 3 very hard).

Rules:
- **Suggest** the nearest field task that is not too hard.
- **Too hard** (impossible, or very hard and not marked as a group quest the route intends): the task is
  **postponed**. It shows in the list as "Later · needs level N" and does **not** count as skipped.
- A postponed task comes back on its own when the player reaches the level (on `PLAYER_LEVEL_UP`), shown as a
  one-line suggestion: "Arnak Grimtotem is now level-appropriate · Go". It joins the catch-up queue.
- The route's authored order still wins between groups; the planner never pulls tasks from a later group.
  This keeps speedrun lines intact.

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
| Trainer, vendor, other "soft" actions | **Never automatic.** When the trainer/vendor window closes at the right NPC, the card shows "Trained? ✓" as a one-click suggestion | — |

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
menu (Route style Balanced/Speedrun, Lock tracker, Arrow on/off, Reset position, Open guidebook later),
tooltip with the current task. Option "Hide minimap button" (then `/fg` or the Addon Compartment brings it
back). Also `## AddonCompartmentFunc` in the TOC.

### 8.4 Level-20 hand-off
When the chain reaches the end of `barrens-12-20`, or the character is level 20+ on first load:
a card "Levels 20–60 are on the website for now" with the exact next guide
(`https://theforeverproject.app/guide/horde-20-40-01-barrens-a`) in a selectable EditBox (WoW can't open a
browser), and a reminder that GuideWebExport sync ticks off what they've done.

### 8.5 Slash commands
`/fg` toggle · `/fg list` · `/fg reset` (position) · `/fg route balanced|speedrun` · `/fg probe` (client check
for bug reports) · `/fg perf` (memory + timing) · `/fg start <level>` (start at your level).

---

## 9. Performance plan

**Budgets** (measured with `/fg perf`, `debugprofilestop`, `GetAddOnMemoryUsage`):

| Metric | Budget |
|---|---|
| Load (ADDON_LOADED → ready) | < 15 ms |
| Memory after load, one active pack | < 1 MB |
| CPU idle, tracker hidden | 0 (no OnUpdate, no tickers) |
| Arrow update | ≤ 20 Hz, < 0.02 ms per tick, 0 allocations |
| Quest event burst (e.g. 10 accepts) | one recompute, < 2 ms |
| Garbage per minute while running | ~0 KB from our code |

**Memory readings** (live client, Troll Warrior, Durotar): 1519.7 KB on 2026-11-29 in the phase 0 probe
(window open, no garbage collection); **956 KB** with phase 2 after `/reload` and `collectgarbage("collect")`,
probe window closed. Inside the budget, with 68 KB left for phases 3 to 5: measure again after each phase.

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
6. **Lazy data.** Only the active and next pack are built (§5.3). Quest meta is a flat array lookup.
7. **No table churn.** Reuse scratch tables in the planner; rows from a fixed pool; locals for globals
   (`local atan2, sqrt = math.atan2, math.sqrt`).
8. **Bounded work.** The completed-quest check uses only the quest ids the route needs (a few hundred), via
   `C_QuestLog.IsQuestFlaggedCompleted`, not `GetAllCompletedQuestIDs` over every quest in the game;
   spread over frames if ever larger.
9. **Combat.** No protected calls; the UI keeps working in combat but skips layout recomputes until
   `PLAYER_REGEN_ENABLED` if any frame size would change.

A perf test runs in CI on the mock client: simulate 10 000 arrow ticks and 500 quest events and assert no
growth in `collectgarbage("count")` beyond a small bound.

---

## 10. Saved data

- `ForeverGuideDB` (account): minimap angle/hide, arrow on/off, default route style, scale, lock.
- `ForeverGuideCharDB` (per character): `ticks[stepId]`, `skipped`, `postponed`, cursor (step id + task
  index), catch-up queue, tracker point/size, chosen chain/route style, schema `version` for migrations.
- Initialise in `ADDON_LOADED`, merge defaults, tolerate a missing or partial table (Forever restore bug).
- Step ids are the site's ids; never renumbered (ROUTE_FILES.md rule), so progress survives data updates.

---

## 11. Relationship to the website and GuideWebExport

- Same route data, same step ids, same done rules → the addon and site agree.
- GuideWebExport stays the way to sync **to** the site. Later option (not v1): ForeverGuide writes its manual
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
3. **Perf test** (§9) in CI.
4. **CI:** add the addon to "Addons: Lua checks" (luac, TOC check, tests) and a "data is up to date" check.
5. **In-game checklist per release:** fresh Orc, Tauren, Undead and Skyborne to level 6; arrow direction
   test (§6.3); `/fg perf` numbers in the PR; reload and relog keep position, size and progress.

---

## 13. Phases

| Phase | Content | Done when |
|---|---|---|
| **0. Probe** | `/fg probe` skeleton addon: facing sign, `SetRotation` direction, map sizes for 1411/1412/1413/1420/1421/1454/1456/1458, `MenuUtil`, `SetResizeBounds`, minimap size. | A tester's probe output is in `research/` and confirms §2 assumptions. |
| **1. Data** | `build-addon-data.ts`, unbatching, dependencies, quest meta, generated Lua, CI freshness check. | All six packs export; tests green. |
| **2. Core + progress** | TOC, Core, DB, events, derived done-ness, cursor, slash commands. | Mock-client tests: accept/turn-in tick the right tasks. |
| **3. Navigation** | Geo, Arrow, states, arrival. | Geo tests + in-game direction check pass. |
| **4. Planner** | Nearest stop, hysteresis, field level gating, postpone/return. | Planner tests; Brill town stop plays in distance order in-game. |
| **5. UI** | Tracker (left, resizable, saved), Behind you, catch-up, ☰ list with row pool, minimap button, hand-off card. | Matches Tracker v2 mockup; reload keeps layout. |
| **6. Perf + polish** | Budgets, perf test, combat behaviour, options menu, README, icon/art. | `/fg perf` within budgets on a real client. |
| **7. Release** | Add to `release-addons.yml` lists, README table, site download link, CREDITS. | `foreverguide-v0.1.0` release. |
| Later | Guidebook window, site sync of ticks, 20–60 packs, Alliance. | — |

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
| Licence | Everything written by us; QuestieDB-derived data stays GPL-3.0 and is credited; addon GPL-3.0-or-later like the others. |
