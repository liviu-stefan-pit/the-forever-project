# westfall-12-16: plan note (Dec 2026 rewrite)

Source of truth: `staging/alliance/plans/westfall-12-16.json`. Research: `human-elwynn-westfall.md`,
`skyborne-zephras-isle.md`, `ROUTE_PLAN.md`. Shared by two starts, like the Horde `barrens-12-20`. Nothing playtested.

## Ways in

| Start | Arrival step | First stop | Level | Hearth | Flight paths | Carried |
|---|---|---|---|---|---|---|
| `elwynn-1-12` | `arrive-elwynn` | Town stop 1, Furlbrow's camp (60.0, 19.4) | 12.0 | Goldshire | Stormwind | 109, Rogue 2206, Warlock 1688 |
| `zephras-isle-alliance` | `arrive-zephras` | Town stop 3, Sentinel Hill (Gryan 56.3, 47.5) | 14.1 (sim) | Valanaar (useless) | Stormwind | 98021 (accepted at Bolvar by the Zephras pack) |

Westfall no longer accepts 98021; it only turns it in (start-filtered). 93963 is not carried (the Zephras pack skips it).

## Start filters

- Elwynn only: town stops 1-2 (Furlbrow, Saldean: 64, 151, 36→38, 22, plus 9 and 92909), T 109, the Saldean-field trip (22, 38, 151),
  the Furlbrow farmhouse stop (64, 151), 38.2, T 22/38, the Rogue/Warlock hand-ins, and the Pillager top-off.
- Zephras only: T 98021, and town stop 3b at Saldean's (A 9, A 92909). At 14 those golem quests are right at their level and
  get them past 16.
- Shared from Sentinel Hill on: 12 → 13 → 14, 102, 153, the whole Alba chain to 92751, 9, 92909, 103, 399, 65.

**Departure from ROUTE_PLAN:** Zephras does not skip the whole 12-14 north part. 12 (People's Militia) opens 13
and 14, and 92742 + 92744 open Alba's chain. Without them a Zephras player leaves at ~15.0 in the walk. They skip
only the lowest farm quests (64, 151, 36/38, 22).

## Order and sim levels (worst case, class-less)

Elwynn start: Furlbrow/Saldean/Sentinel Hill 12.1 → north loop (Saldean fields, Defias camps, Furlbrow farmhouse, north coast,
Harvest Watchers) 13.8 → stop 4/5 14.3 → Gold Coast + Jangolode 14.4 → Dagger Hills + Moonbrook 14.8 → hearth, stop 7
15.0 → Stormwind trip 15.2 → golems/Alexston, Moonbrook 15.5 → lighthouse 15.6 → top-off → stop 9, flight, stop 10
**16.0**.
Zephras start: 14.1 → north loop 14.9 → 15.3 after Moonbrook → **16.35**. All classes walk with 0 order problems.

## What changed and why

- Arrival steps for both starts; one route; `group` town stops and field trips; `@b`/`@s` removed.
- The Killing Fields (Harvest Watchers 14-15) moved from the first loop (+3 spike at 12) to the end of the north loop.
- Treasure hunt 136-140 and Ozwin 92910/92911 cut (drop starts; Murloc Hunters 16-17 at 14). 152 and 104 cut
  (south coast 16-20). The Deadmines run and Alba's dynamite/Deadmines end (92749 → 92819) moved out: Deadmines
  pickups belong to Redridge's Stormwind stop (ROUTE_PLAN). 92749 is listed under `handover.notCarried`.
- City quests 97220/97222 and 97234/97237 are not used here: Redridge's shared Stormwind stop offers them.
- Added: 65 The Defias Brotherhood (carried to Wiley in Lakeshire), optional 79008 sleeping-bag start at Alexston
  (carried into 20-30), the Rogue/Warlock hand-ins carried from Elwynn, and the full Paladin Tome of Divinity chain.
  It starts by walking Paladins from Stormwind to Brother Wilhelm in Goldshire, because 2998 needs 12. Hall of Thanes stays as
  `dungeon` lines on the Stormwind trip.
- Ends per the hand-over contract: Sentinel Hill stop (T 14, A 65) → flight to Stormwind → town stop 10, Stormwind
  (T 399). Both starts have the Stormwind flight path from their first guide; Westfall adds Sentinel Hill.

## Spikes left

- `grind-15` (Elwynn start only): `xp 15 589 3650`, about **37 Defias Pillagers** (14-15) in the Dagger Hills on the
  way back from the lighthouse, so the hand-ins reach 16.0. That is inside the ~40 limit, with no quarter-level buffer.
  Westfall has no safe quest left (see research §2c). Real players overkill objectives and usually skip most of it.
- People's Militia 14: Highwaymen 17-18 at ~15.5 (+2), pull singly. Moonbrook crates at 14.8 near the same Highwaymen
  (the text says to wait for them). Lighthouse road passes the south coast (16-19): the text says stay on the road.

## Hand-over to `redridge-16-20` (top-level `handover`)

Stormwind, Cathedral Square, level 16.0 (Elwynn) / 16.35 (Zephras), hearth Sentinel Hill, flight paths Stormwind +
Sentinel Hill. Carried: 65 (Wiley the Black, Lakeshire), optional 79008 (Barrens, 20-30). Redridge must turn in 65
and should offer 92749 to Westfall players with the Deadmines pickups.

## Unverified

Forever Alba/Ozwin quests (auto-tagged); dynamite item name (Rough vs Coarse); the SoD-looking NPCs near Sentinel
Hill and Alexston (Defias Scout elite, Harvest Reaper Prototype); whether Zephras players really get full XP from the
north quests at 14 (they should: none is more than 5 levels below them).
