# Darkshore 12-16: plan notes (rewrite, Dec 2026)

**Status: not play-tested.** Source: `content/questie-db-alliance` and the checker's XP walk. Research behind it:
`nightelf-teldrassil-darkshore.md`; route decision: `ROUTE_PLAN.md` (everyone meets in Stormwind at 16).
`--check` shows 0 problems (classless and Warrior, Hunter, Rogue, Priest, Druid).

## 1. What changed

- **Renamed and re-scoped** from `darkshore-12-17` to `darkshore-12-16`, `starts: ["teldrassil-1-12"]`,
  `next: redridge-16-20`. It now ends in Stormwind, not in Ashenvale.
- **Arrival step** `arrive-teldrassil` (Auberdine pier, level 12, hearth Dolanaar, carried 6342 / 952 / 6001 / 1686).
- **One route, grouped steps**: 145 steps became 53 entries (33 shown to a classless character), 8 town stops and
  9 field trips.
- **Cut, all for mob level or direction** (north coast and Mathystra are 18-21; Maestra's Post is Ashenvale):
  951 Mathystra Relics, 98013 Swelling Forces, 986/993 A Lost Master, 2139 Tharnariun's Hope (Den Mother 18-19),
  4740 Murkdeep (19), 4727 north turtle, 5321 The Sleeper Has Awakened (escort to Ashenvale), 5713 One Shot. One
  Kill., 967/970 Tower of Althalaxx Ashenvale steps, 945 Therylune's Escape; 4763 The
  Blackwood Corrupted is not offered. 87760 Holy Diver and 98028 Baron Marinous were never in the plan.
  Also removed: both speedrun grinds (`xp 15 2336 @s`, `xp 17 2181 @s`).
- **Optional:** 963 For Love Eternal (Anaya 16), 731 The Absent Minded Prospector (escort, golems 18-19), the rogue
  hop for 2260 Erion's Behest (fly to Rut'theran at 16, A 2260, fly back; T 2260 to Renzik in Stormwind).
- **Added:** 97914 Expanding Horizons (Forever, Thundris, req 13), taken at Town stop 2 and handed in to Baros
  Alexston in Stormwind as the pack's last town stop. 730 Trouble in Darkshore? (Greywhisker, on the Darnassus
  trip) → 729 at Hollee. 4725 kept (edge of the north, with a warning).
- **Class extras before the last Auberdine stop**: druid Cure Poison chain ends there (6123 → 6124 → 6125) and the
  rogue hop sits before Town stop 7. The warrior weapon (1686 → 1692 → 1693) and Bear Form (6001) are done on the
  level-14 Darnassus trip, as before.
- **Two top-offs**, both at camps the route is already in: `xp 15 2336` (Dark Strand Fanatics at the tower; only if
  below 15, because 729 and 1138 need 15 at Town stop 5) and `xp 16 2165` (Grizzled Thistle Bears at the Grove).
- **Exit**: Town stop 7 in Auberdine, the ship (`boat-stormwind`, id kept), Town stop 8 in Stormwind (T 97914).

## 2. Sim levels

Arrival is 12.57 with Teldrassil's optional steps, 12.04 without.

| Point | Darkshore optionals on | off |
|---|---|---|
| Town stop 1, Auberdine | 12.6 | 12.6 |
| Bashal'Aran done | 13.3 | 13.3 |
| Town stop 2 | 13.5 | 13.5 |
| Ameth'Aran, hearth | 14.1 | 14.05 |
| Darnassus trip (after 6343) | 14.6 | 14.55 |
| North-east loop, hearth | 15.0 | 14.9 → top-off to 15 |
| Town stop 5 | 15.3 | 15.25 |
| Grove (Town stop 6) | 15.6 | 15.55 |
| Master's Glaive done / Onu | 16.06 | 15.99 → top-off to 16 |
| Ship (Town stop 7 done) | 16.6 | 16.42 |
| **Exit, Stormwind (T 97914)** | **16.64** | **16.46** |

Worst case of all (no optional quests in either pack): Teldrassil hands over 12.04, about 4,700 XP less. The two
top-offs absorb it: about 10 Fanatic kills to 15 and about 35 bear kills (126 XP each at 15) to 16. Exit then is
about 16.45. That is inside the contract (16.0+, ≤40 kills), but the 16 top-off is close to the 40-kill line.

## 3. Spikes left

| Where | Mob | Player | Note |
|---|---|---|---|
| Cliffspring cave (947) | Stormscale Wave Rider / Siren 15-17, Lady Sedorax elite 18 | ~14.5 | stay at the mouth; text says so |
| Tower of Althalaxx (966) | Dark Strand Fanatic 16-17 | ~14.7 | +2, ordinary fights |
| Master's Glaive (944/949/98042) | Twilight Disciple 16-17, Thug 17-18 | ~15.8 | Thugs are +2..+2.5 |
| Grizzled bears (1003) | 16-17 | ~15.7 | +1 |
| Anaya (963, optional) | 16 | ~13.8 | optional |
| Remtravel escort (731, optional) | golems 18-19 | ~15.9 | optional |

## 4. Hand-over (top-level `handover` in the plan)

| Fact | Value |
|---|---|
| Place | Stormwind City, Dungar Longdrink (71.3, 72.2), after the ship to Stormwind Harbor and Baros Alexston |
| Level | 16.5 sim (16.0 floor after the top-off) |
| Hearthstone | Auberdine |
| Flight paths | Rut'theran Village, Auberdine, Stormwind (fp 352 Dungar Longdrink, taken in Town stop 8) |
| Carried | none. 97914 is handed in here. Rogues who did the hop handed 2260 to Renzik; 2281 Redridge Rendezvous is left for redridge-16-20's Stormwind stop |
| Never accepted | 97926 Making Do, 951, 98013, 967, 4763, 986, 5321 |

`redridge-16-20` must add an arrival step for `teldrassil-1-12` on the Stormwind map with these facts. Its
`after` already lists `NightElf: [teldrassil-1-12, darkshore-12-16]`; it should key that by start.

Druid Aquatic Form (26 → 29 → 272 → 5061, level 16) is not in this pack: one pendant half is on Darkshore's naga
coast (19-20), the other on the Westfall coast (data, `data-doubts.md`). Candidate optional druid block for
redridge-16-20 or later.

## 5. Unverified

- The Auberdine → Stormwind Harbor ship is certain (two Forever quests in the data mention it; several fan
  sites), but the Auberdine pier position (32.4, 43.8) is a guess near the "west pier" one guide names.
- Moonkin Stone position for 6001 (43.4, 45.8) is set by hand.
- Where the ship lands in Stormwind Harbor and the walk to Baros Alexston.
- Every Forever quest (98025, 98042, 97914) is auto-tagged unverified.

## 6. Update after the builder change (optional steps out of the walk, no kill XP for "friendly" objective NPCs)

- 97914 Expanding Horizons (req 13) moved from Town stop 2 (level 12.x in the new walk) to Town stop 3 (~14).
- Town stop 8 in Stormwind now also takes the Stormwind flight path (fp 352), so everyone reaches redridge-16-20
  with it; `handover.flightPaths` and `place` updated.
- New walk (optional steps out): arrive 12.26, top-off to 15 at the tower about 4,500 XP (~36 Fanatic kills; the
  walk no longer credits the crawler kills of Buzzbox 827, see the Teldrassil note), top-off to 16 at the Grove
  ~440 XP (4 kills), **exit 16.46** in Stormwind. With `--optional`: 16.60.
