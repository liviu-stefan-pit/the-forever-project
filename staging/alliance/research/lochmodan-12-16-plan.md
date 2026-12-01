# lochmodan-12-16: plan notes (Dec 2026 rewrite)

The Dwarf/Gnome corridor from the South Gate to Stormwind, levels 12-16, written to the hand-over contract in
`ROUTE_PLAN.md`. Research is in `dwarf-gnome-dunmorogh-lochmodan.md`. Nothing is play-tested.

## What changed and why

- **Arrival step** `arrive-dunmorogh` at Algaz Station. The plan has `starts: ["dunmorogh-1-12"]` and `after` keyed
  by that start.
- **Hubs reordered** so each one is reached when its mobs fit the player's level:
  1. Algaz/Thelsamar
  2. the southern guard tower (troggs 11-14)
  3. the north and the Silver Stream Mine
  4. Ironband's camp: only 298 and the 436 breadcrumb
  5. hearth, then the Honor Students flight to Ironforge
  6. the excavation escort
  7. the Farstrider Lodge and Bingles at ~14.5-15
  8. Stonesplinter Valley at ~15
  9. the dig site at ~15.7
  10. the dam, at 16
  11. Ironforge, and the tram.
  The old order had the Farstrider Lodge at 13 and the dig site at 14.
- **Added:** 2039 Find Bingles (Gnoarn, Ironforge), turned in before 2038. Data Hoarders (95041) and the Mage and
  Rogue class turn-ins moved here from Dun Morogh. The Stormwind flight path is taken in the last town stop.
- **A Hunter's Challenge (258) is optional**: Elder Mountain Boars are 16-17 at about 14.5. A Hunter's Boast (257)
  stays.
- **217 Grawmug** comes after 263 is turned in, because of the pre.group in the data. The tip covers the three-mob
  pull.
- **Hall of Thanes** is an optional dungeon block in Ironforge before the tram. The pickups are Thom Filch (96403)
  and Afadra (96394), both at Thom's position with a text note, because the data has Afadra in Dun Morogh. The run
  covers 96394, 96403, 96395, 96393 (if carried) and 98423. The turn-ins are Thom, Afadra and Magni. The walk does
  not count it: our data has no XP for these quests.
- **The last step is a town stop group:** the Deeprun Tram into the Stormwind Dwarven District. It turns in 1338
  (Furen Longbeard) and 2041 (Shoni), and takes the Stormwind flight path (Dungar Longdrink, `fp 352`).
- **Shamans** walk the Algaz tunnel to Bruegs (94468) and on to Ironforge instead of flying. Paladins walk back from
  Narm Faulk after the Honor Students trip; the Redemption chain ends at the last Ironforge stop.
- **Cut:**

  | Quest | Reason |
  |---|---|
  | 255 Mercenaries | ogres 18-20 |
  | 256 WANTED: Chok'sul | elite 22 |
  | 271/531 Vyrin's Revenge | Ol' Sooty is elite 20 |
  | 161 onward, A Dark Threat Looms | needs a trip to Dun Modr in the Wetlands, level 18 |
  | 86776 Ingredients for the Forge | 10 Bronze Bars |

## Sim levels (worst case, dungeons off, optional steps left out)

| Hub | Level |
|---|---|
| Arrive | 12.29 |
| Southern tower | leave ~13 |
| North + mine | leave ~13.9 |
| Ironforge trip | ~14.1 |
| Escort | ~14.2 |
| Farstrider + Bingles | leave ~14.8 |
| Stonesplinter + Grawmug | leave ~15.4 |
| Dig site | leave ~15.8 |
| Buzzard top-off to 16.0 | about 36 kills |
| Dam | 16.2 |
| **Exit in Stormwind** | **16.20** (classes with class-quest XP a little higher) |

Top-offs:

| Where | Kills (worst case) | Note |
|---|---|---|
| Dun Morogh Backbreakers | ~30 | |
| Mountain Buzzards (15-16, east of the dig site) | ~36 | Top-off to 16.0 only. With a 16.25 target it was ~48 kills (the builder flags over ~40), so the quarter-level buffer comes from the dam quests and the Stormwind turn-ins instead: 16.0 → 16.2. Rested XP or the Hall of Thanes removes the grind. |

## Spikes left

- **Mountain Buzzards (15-16) for 257 at ~14.5:** +1.5, fine.
- **The dig site at ~15.7:** Geomancers 17-18 (+2), Diggers 18-19 (+3). The tip says to pull Geomancers at the edge
  and avoid the Berserk Troggs (19-20). This is the one real spike, kept because the zone has no other 1,350 + 1,350
  XP at that level. If a playtest says it is too hard, make it optional; the top-off then grows to about 70 kills.
  That is over the rule-4 limit, so it would need another quest source.
- **Grawmug (17) + two guards (16) at ~15.2:** not elite. The tip says pull a guard first.

## Hand-over (see the `handover` object)

| Item | Value |
|---|---|
| Place | Stormwind Dwarven District, off the Deeprun Tram |
| Level | 16.2 |
| Hearthstone | Thelsamar |
| Flight paths | Ironforge, Thelsamar, Stormwind |

Carried, class quests only:

| Quest | Who | Hand in |
|---|---|---|
| 5639 Desperate Prayer | Dwarf Priest | Laurena, Cathedral |
| 1715 The Slaughtered Lamb | Warlock | Gakin, Mage Quarter; then Surena Caledon (1688) in Elwynn |

`redridge-16-20`'s arrival step for this start must name both carried quests and say the hearthstone is still in
Thelsamar.

## Unverified

- Fire Tar source (Tunnel Rat Geomancers, reported).
- Afadra's position.
- Hall of Thanes quest XP and entrance path.
- Silver of the Waves toolbox position.
- Daggerfang's roaming area.
- Dig-site difficulty at 15.7.
