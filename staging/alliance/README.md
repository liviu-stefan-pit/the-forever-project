# Alliance 1-20 routes (staging, not on the site)

Alliance leveling routes for WoW Forever, from each starting zone to the point where every start joins one line.
They follow the current Horde model: **one route**, `start` filters in guides several starts share, and an arrival
step for every way into a guide ([docs/ROUTE_CONTINUITY.md](../../docs/ROUTE_CONTINUITY.md),
[docs/ROUTE_STYLE.md](../../docs/ROUTE_STYLE.md)). The first version (Nov 2026) was written as balanced + speedrun;
the builder now drops speedrun-only steps and the plans are being rewritten (see `research/`). This folder is
**not read by the website**. `web/scripts/build-data.ts` only discovers packs under `research/`. To publish a pack
later, move its folder from `staging/alliance/routes/alliance-1-20/` to `research/routes/alliance-1-20/`. You also
need Alliance quest data wired into the build (see "Going live" below).

## Layout

| Path | What |
|---|---|
| `plans/<pack>.json` | **Source of truth for now.** The authored route order, one file per pack (format below). |
| `routes/alliance-1-20/<pack>/` | Built route packs (`pack.json` + segment files) in the exact layout of [docs/ROUTE_FILES.md](../../docs/ROUTE_FILES.md). Generated; do not hand-edit while the plans are the source. |
| `catalogs/<zone>.md` | Per-zone quest catalogs for authors: every Alliance/neutral quest with level, giver/turn-in coordinates, objectives, chain links and XP. Generated. |
| `tools/build_pack.py` | Plan → pack builder, route checker and XP walk. |
| `tools/catalog.py` | Regenerates `catalogs/`. |
| `tools/adb.py` | Shared loader for `content/questie-db-alliance` plus the XP rules (same formulas as `web/src/lib/xp/rules.ts`). |
| `research/` | Notes: the Gemini deep-research report summary and the open questions. |

Quest data comes from `content/questie-db-alliance/` (`python3 -I pipeline/questie_import.py --faction alliance`;
same pinned QuestieDB commit as the Horde snapshot, GPL-3.0).

## Commands

```
python3 -I staging/alliance/tools/catalog.py                      # rebuild catalogs
python3 -I staging/alliance/tools/build_pack.py --check plans/X   # check + XP walk, write nothing
python3 -I staging/alliance/tools/build_pack.py staging/alliance/plans/X.json   # build one pack
python3 -I staging/alliance/tools/build_pack.py --all             # build every pack
python3 -I staging/alliance/tools/build_pack.py -v --classes Hunter,Mage plans/X   # level after each step
```

The checker walks every start the pack serves (a level-1 pack serves itself; later packs list `starts`), with
that start's races (Elwynn: Human; Dun Morogh: Dwarf, Gnome; Teldrassil: Night Elf; Zephras Isle: Skyborne) and the
classes you pass, starting from the packs named in `after`. It reports these problems:

- an accept below the quest's required level
- missing prerequisites (`pre.single`: one of them turned in; `pre.group`: all of them)
- accepting an exclusive quest or the same quest twice
- completing or turning in a quest that is not in the log
- turning in a quest with no complete step
- a quest log above 20
- quests left open at the end (unless they are listed in `carry`)
- a giver, turn-in or objective with no coordinates
- the continuity rules marked [checked] in ROUTE_CONTINUITY.md: first step of every later guide is its arrival
  step, one per start, on the map of the first stop, the four lines with level and hearthstone, no "if you came
  from" text in shared guides, and the guide ends on a travel step or town stop
- a race-, class- or start-limited entry inside a town stop group (give it its own step)

The XP walk is the worst case (no rested XP, no food, dungeons off, one kill per kill objective and about 1.6 kills
per drop). It reports the level on leaving each pack, so the next pack's `enterLevel` can be checked.

## Plan format

```jsonc
{
  "id": "elwynn-1-12",                     // pack id = folder name; step ids are "<id>:<action>-<questId>"
  "title": "Elwynn Forest 1-12 (Alliance)",
  "levels": [1, 12],
  "next": "westfall-12-17",                // the guide after this one
  "races": ["Human"],                      // races this pack serves: Human, Dwarf, Gnome, NightElf, Skyborne
  "starts": ["elwynn-1-12"],               // later packs only: the starts that play it (start filter values)
  "maps": [1429, 1453],                    // preferred UiMap ids, first = main zone (picks spawns / clusters)
  "enterLevel": 1,                         // level on entering when there is no "after" chain
  "after": {"elwynn-1-12": ["elwynn-1-12"]},   // per start (or race, or "*"): packs done before this one
  "carry": [123],                          // quests deliberately left open for the next pack
  "segments": [
    {"file": "01-northshire-valley.json", "title": "Northshire Valley", "routes": null, "steps": [ ... ]}
  ]
}
```

A segment is a hub or zone visit (Northshire Valley, Goldshire, Eastvale), not a level. It should hold about 15-60
steps.

### Steps

Each entry in `steps` is a string or an object with `"do"`.

| `do` | Meaning |
|---|---|
| `A 783` | accept quest 783 (goes to the giver; an item-start quest goes to the drop's mob camp) |
| `T 783` | turn in 783 at the ender |
| `C 7` | complete every objective (goes to the densest spawn cluster of the objective mobs/objects, adds a mob-area pin) |
| `C 7.2` / `C 7.1,3` | only those objectives (1-based: creatures, then items, then objects, the web build's order) |
| `T 783; A 7; A 5261` | several actions in one step at the first action's place (same NPC or same spot) |
| `home <npcId>` | set hearthstone at an innkeeper |
| `fp <npcId>` | learn a flight path; `fly <npcId> <Destination>` takes a flight |
| `hs <Place>` | use the hearthstone |
| `trainer` / `trainer <npcId>` | visit your class trainer (optionally go to a trainer NPC) |
| `vendor <npcId>` / `npc <npcId>` | visit / talk to an NPC (vendor action / just a goto) |
| `xp <level> <mobId> [extra]` | grind to `level` on that mob (camp chosen from spawns); `extra` = XP past the level |
| `goto` | free step: needs `"at": [x, y]` (and `"map"` if not the previous map) and `"text"` |

Two more entry kinds:

- **Town stop / field trip** (one step, several NPCs or objectives, as ROUTE_STYLE asks):
  `{"title": "Town stop 3, Goldshire (level ~6).", "group": ["T 783; A 7", "A 5261", "home 295"], "lines": ["…"]}`.
  The title is the first line; each entry adds its own line and goto, in order. An id is optional (default: the
  first entry's). Race-, class- or start-locked quests can't sit inside a group with a different filter.
- **Arrival step**, first in a later guide, one per start:
  `{"do": "arrive", "id": "arrive-elwynn", "starts": ["elwynn-1-12"], "from": "…level 12 or better.", "get": "…",
  "with": "…Hearthstone…", "first": "…", "at": [x, y], "map": 1436, "extra": ["…"]}`.

Accept/turn-in steps get the line `Name (Zone, x, y): turn in A. Accept B.` unless `text` says otherwise; `text`
may be a list of lines. The old `@s` suffix (speedrun only) drops the step; `@b` is ignored. Object options:

| Key | Effect |
|---|---|
| `starts` | start slugs the step is for (`start` filter; later packs only) |
| `text` | replaces the generated step text (write your own words; never copy guide prose) |
| `at`, `map` | override the location (`[x, y]` zone %, `map` = UiMap id) |
| `tip` / `elite` / `prof` | string or list: general / elite tactic / profession tip (`speed` is read as a general tip) |
| `tipSources` | `[{url,label}]` for the tips (default: the step's own sources) |
| `races`, `classes` | restrict the step (quests with race/class masks get these automatically) |
| `optional` | `true`: marked optional |
| `dungeon` | `{"name": "Hall of Thanes", "levels": [13, 18]}`: shown only with dungeons on; `dungeonPart` = pickup/prep/run/turnin |
| `dungeonsOff` | `true`: open-world alternative shown only with dungeons off |
| `minutes` | expected minutes |
| `id` | custom step id slug (rarely needed) |
| `noPin` | do not add the mob-area pin |

## Authoring rules

1. **Every quest id must come from the catalog / `content/questie-db-alliance`.** Never invent ids, NPCs or
   coordinates. The builder fills names and coordinates from the data, so if a step needs `at` that is a sign to
   double-check.
2. **One route**, fastest safe leveling (ROUTE_STYLE "What to keep"): keep a quest when its XP per extra minute
   beats killing the mobs around you, it opens a chain that does, gives a class spell, or costs no extra time.
   Escorts, elites, long detours and low drop rates are cut or `optional` with one line on what they cost.
   Dungeons are `dungeon` lines. Town stops and field trips are `group` steps, not one NPC per step.
3. Follow the level-spike rules of ROUTE_STYLE: arrive at a zone's first objective at its mob level minus 1 at
   most, end every hub a quarter level above what the next needs, close gaps with short `xp` top-offs at a camp the
   route is already at ("kill until 12.5"). Don't accept quests below their required level (the checker fails it).
4. Keep the quest log ≤ 20. Abandon nothing silently: quests you don't finish are simply never accepted.
5. Race/class quests get filters automatically from their masks; add every class's class quest at the right
   trainer (the site hides other classes' steps).
6. Tips are short, in your own words, and practical (where to pull, what to skip, what is new in Forever). Mark
   Forever-specific claims that are not in the data with `tipSources` pointing at a real source.
7. Steps for Forever-new quests are auto-tagged "New in Forever" and `verified: false`. Classic quests are
   `verified: true` like the Horde packs (the quest exists in Forever's QuestieDB baseline). Nothing here was
   playtested yet.

## Pack chain

The route decision and the hand-over contract are in [research/ROUTE_PLAN.md](research/ROUTE_PLAN.md); each pack
has a plan note `research/<pack>-plan.md`.

| Start (races) | 1-12/14 | 12-16 | Meets |
|---|---|---|---|
| `elwynn-1-12` (Human) | Elwynn → bridge into Westfall | `westfall-12-16` from Furlbrow's camp | Stormwind, flight from Sentinel Hill |
| `zephras-isle-alliance` (Skyborne) | Zephras Isle (Horde route + Alliance swaps), skycutter → Dalaran → portal → Stormwind | `westfall-12-16` from Sentinel Hill at 14 | Stormwind, flight from Sentinel Hill |
| `dunmorogh-1-12` (Dwarf, Gnome) | Dun Morogh → Ironforge | `lochmodan-12-16`, Hall of Thanes optional | Stormwind, Deeprun Tram |
| `teldrassil-1-12` (Night Elf) | Teldrassil → Rut'theran | `darkshore-12-16` | Stormwind, Auberdine ship |

Everyone meets at **Town stop 1 in Stormwind at level 16** and plays `redridge-16-20` (Redridge, a short Darkshire
visit at 19-20, Deadmines as dungeon lines), which ends at a Lakeshire town stop at 20, hearth in Lakeshire.

## Going live (later, not done)

The site build reads `content/questie-db` (Horde) for quest names, XP, pins and the prereq/turn-in checks. Before
the packs can move to `research/routes/`, that build (and `web/scripts/xp-sim.ts`) needs to read
`content/questie-db-alliance` as well. The UI also needs Alliance races and starts. Until then the packs are
validated with the real site build in a scratch worktree, with the Alliance data swapped in:
`bash staging/alliance/tools/validate.sh`.

## Status (last validation, 1 Dec 2026)

`python3 -I staging/alliance/tools/build_pack.py --all`: 0 problems except one, explained in
`research/elwynn-1-12-plan.md` (Elwynn's last top-off is ~43 kills, the limit is ~40).
`bash staging/alliance/tools/validate.sh` builds each start's line with the real site build: all four pass
(schema, prerequisites, one turn-in per quest per line). The site's XP sim (worst case, optional steps out) gives:

| Pack | Builder walk | Site sim (enters at the pack's first level) |
|---|---|---|
| elwynn-1-12 | 12.0 | 12.19 |
| dunmorogh-1-12 | 12.29 | 12.59 |
| teldrassil-1-12 | 12.28 | 13.03 |
| zephras-isle-alliance | 14.0-14.1 | 14.44 |
| westfall-12-16 | 16.0 (Elwynn), 16.35 (Zephras) | 15.82 (entered at 12.0) |
| lochmodan-12-16 | 16.20 | 16.40 |
| darkshore-12-16 | 16.52 | 16.82 |
| redridge-16-20 | 20.0 every start | 20.00 |

Nothing has been playtested. Forever-new quests are `verified: false`. Open questions for an in-game test are at
the end of every plan note and research file; data doubts are in `research/data-doubts.md`.
