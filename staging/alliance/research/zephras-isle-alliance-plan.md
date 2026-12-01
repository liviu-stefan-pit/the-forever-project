# zephras-isle-alliance: plan notes (Dec 2026)

Plan: `staging/alliance/plans/zephras-isle-alliance.json`. Research behind it: `skyborne-zephras-isle.md`.
Contract: `ROUTE_PLAN.md`. Zephras Isle feeds `westfall-12-16` at the Sentinel Hill stop at 14.

## What changed and why

- **Rebuilt on the played Horde route** (`research/routes/horde-1-20/zephras-isle/`, Shaman 1-14, verified).
  The segment split, the order and the town stops are the Horde ones, and the step ids reuse the Horde slugs
  (`001` … `186`, `w2-…`, `hermit-accept`, `confront-lorthuna`, `leave-zephras`) so the two can be compared line by line.
  The old Alliance plan (pre-playtest, one NPC per step, Shadowgale after the shrine) is gone.
- **Alliance swaps** (ids from `content/questie-db-alliance`, see the research file §2):
  - **Thendal Grove:** 92597 Reading the Leylines replaces 92598 The Gift of Skysight. 92481 is the Mage intro. No Shaman.
  - **Shen'dar Village:** 93461, 92596 The High Order and 94413 A Magical Affront replace 92514, 92595 and 94411.
    The Seers sit in the west field, so 94413 is killed in step 082 and handed in at town stop 2. To Valanaar is 92701.
  - **Valanaar:** Elaadrin Evengale gives 92699 and 92709. 92741 Unwelcome Visitors is taken at stop 1.
  - **Missing Scholar loop:** 92727 → 92849 → 92850 → 99260 replaces the Broken Construct and its two part steps.
    Stop 1b sits at the east end, then Catching Wind (92840) at the Overlook Standing Stones on the way to Windfield.
  - **Into the east chain:** 92860 → 93320 at stop 2 replaces A Firm Response and its round trip, and 92834 Avenged Tenfold replaces Blood for Blood.
    The charms come in the Shadowgale camp step, the talons with the feathers.
  - **Finale (optional):** 93835 → 94369 → 93089 → 94946, 725 XP in all.
  - **Exit:** skycutter to Dalaran, 94947 Welcome to Azeroth, the Skyborne portal to Stormwind, Bolvar, 98021 Journey to Sentinel Hill, the Stormwind flight path,
    then the walk to Sentinel Hill.
- **Added:** 92553 Restocking the Larders (data doubt resolved by the Horde log). Class quests:
  - Mage 93791 / 93797 (bough picked up after Windsong Lake).
  - Hunter taming chain 94978 → 94979 → 94013 → 94050, at stop 2.
  - Warrior 94003 and Druid 94006 / 94638 at the same places as on Horde.
  - Rogue has only the level-2 intro.
- **Optional:** Fishing (about 40 XP/min), and the Finale (about 60 XP/min with a level 13 elite).
- **Cut:**
  - Exploring the Alliance 93963 is skipped, not carried. It needs Ironforge and Darnassus, and no guide up to 20 goes there for this start. Any later guide can take it from Bolvar.
  - The hilt chain 93161 / 97029 (no XP data) and the repeatable ears 93459.
  - Hunter 94007, a breadcrumb only; the chain starts at Quel'ana without it.
- **Counts fixed:** 92516 needs 1 Matriarch. 92551, 93949, 94486 and 94487 are 10, 8, 20 and 10 (from the playtest).
- **Corrected tips** from the Horde log:
  - Windsong Crawlers are at the lake, Galestriders at 49-53, 78-82.5.
  - Only Skyhopper 251727 counts for Bugged.
  - Danger lines kept: the Urs'anah den, the ledge south of Valanaar, and two Spiritcallers at the shrine.
- Profession tip at Shen'dar: Camping 101: Herbalism goes to Halassa in Shen'dar, and there is no Engineering Camping 101 for Alliance.

## Sim levels (builder walk, worst case, optional steps left out)

| Hub | Druid | Hunter | Mage | Rogue | Warrior |
|---|---|---|---|---|---|
| Thendal stop 4 (048) | 5.65 | 5.65 | 5.65 | 5.65 | 5.65 |
| Shen'dar stop 1 (056) / 4 (086) / 5 (098) | 6.26 / 8.88 / 9.57 | same | same | same | same |
| Valanaar stop 1b | 10.11 | 10.11 | 10.11 | 10.11 | 10.11 |
| After Windfield (136) | 10.84 | 10.84 | 10.84 | 10.84 | 10.84 |
| Stop 3 (142) | 13.32 | 13.40 | 13.20 | 13.16 | 13.18 |
| Stop 5 (174) | 13.95 | 14.03 | 13.91 | 13.80 | 13.89 |
| Sanctum (186) | 14.23 | 14.30 | 14.20 | 14.11 | 14.18 |
| **Stormwind (exit)** | **14.28** | **14.35** | **14.25** | **14.16** | **14.23** |

`--check` with all five classes: 0 problems. With the Finale counted, add about 0.06.

**Caveat, reported for the builder:** the walk gives kill XP for "kill" objectives that are really talks with friendly NPCs
(Rathiril L20, Elaadrin L9999, Talaanis L13 and others). On this pack that is about 0.6 of a level. Without it, every class reaches the Sanctum at
13.4-13.6, and the `xp 14` top-off there (Al'Aketh Skypriests, 252764, 59-75 XP each) would need up to about 90 kills (Rogue).
The Horde playtest ran about 0.3 level above its sim from extra drop kills. So the realistic top-off is roughly 0-30 kills: none for a Hunter or Druid,
and most for a Rogue. That is still inside the "kill until 14" rule only if the talk credit is partly real. Test it with a Rogue.

## Spikes

None expected. All island mobs are at most player + 1 on the route, as the Horde log showed. The only elite is Duke Anvillaxx (13) in the optional Finale.
`npm run audit:spikes` can't run on staging packs. The friendly quest givers it would flag on the Horde pack (Rathiril, Elaadrin, Ayessa) are false hits here too.

## Hand-over (the `handover` object in the plan)

| | |
|---|---|
| Place | Stormwind: Bolvar (Keep, 80.2, 38.4), then the flight master (71.3, 72.2), then on foot to Sentinel Hill, Westfall (Gryan Stoutmantle, 56.3, 47.5) |
| Level | 14.0 or better (sim 14.16-14.35 by class) |
| Hearthstone | Valanaar, Zephras Isle: useless; set it at Sentinel Hill |
| Flight paths | Stormwind only |
| Carried | 98021 Journey to Sentinel Hill → Gryan Stoutmantle, Sentinel Hill (Westfall hands it in on its first Sentinel Hill stop) |
| Not carried | 93963 Exploring the Alliance (skipped) |
| Path | Keep → Trade District flight master → main gate → Elwynn road west through Goldshire → Westfall bridge → road south-west past the Furlbrow and Saldean farms → Sentinel Hill. About 8-10 min, all grey |

For `westfall-12-16`: the Skyborne arrival step is on the Westfall map at Sentinel Hill. Its "With you" line names 98021 and the
Valanaar hearth. Westfall's old first step `A 98021` at Bolvar must go: this pack now accepts 98021. The Skyborne skip the 12-14 north part.

## Unverified (needs an Alliance Skyborne in game)

1. Whether 94947 is offered without the Finale (our data has no prerequisite).
2. The Valanaar skycutter dock (reported: eastern dock), its timetable, and where the Skyborne portal lands in Stormwind.
3. Where the 94413 Novice Seers stand (data says 39, 47).
4. The 92834 charm drop rate from the Shadowgale Stormchasers and Footsoldiers.
5. The Mage chain NPCs: Anathamaas and Belann. Is the bough really at 49, 68?
6. Hunter tame spots near Quel'ana. The data puts Crawlers, Galestriders and Alphas right outside the west side.
7. Camping 101: Herbalism hand-in at Halassa.
8. The real Rogue level at the Sanctum (see the caveat above).
9. Every Alliance-only step: none of them has been played. The shared steps are verified on Horde.
