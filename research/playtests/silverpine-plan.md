# Silverpine Forest route rework: plan (research pass, 2026-11-30)

**Status: not play-tested.** Locations, levels, prerequisites and XP come from `content/` (QuestieDB; tpf-db has nothing for this zone). The outside research text was used for order and skip lists only.

## 1. What changed

- **105 one-NPC steps became 18 steps**, in two segments: `01-sepulcher-and-the-ivar-patch` and `02-south-ambermill-and-exit`. The "balanced" file and the two other old segments are gone. Merged steps keep one old id; the only new id is `undead-6323`.
- **Five loops by mob level:** (1) north-east, 10-13; (2) north and west, 11-14; (3) north, 11-14; (4) ferry, mine and crate, 11-16; (5) Ambermill's north-west side, 14-16.
- Quinn Yorick needs three visits (429, 430 → 91920, 91921 → 425), and so does Arugal's Folly (421, 422, 423), so they share three loops.
- **Murloc Eyes are looted on loop 1**, next to the Whitescalps. They are an ordinary item, so Wild Eyes (91920) costs no extra shore trip.
- **The ferry moved to loop 4**, just north of Grimson's mine, when the player is 14 (its mobs are 14-16).
- **One visit to the Undercity, at the end.** Ride to the Undercity (6323) and Michael Garrett (6322) are new, Undead only (race-locked in the data).
- The Engraved Ring (440) is turned in at Brill, just north of the zeppelin tower: 580 XP for about a minute.
- **Escorting Erland (435) stays.** It is short, in the worg field, and opens 449 → 3221 → 1359 → 1358. The step says what to do if the escort breaks.
- **Race filters:** Sample for Helbrim (1358) is no longer Undead-only: the data does not lock it. Supplying the Sepulcher and the two bat quests are the only race-locked quests, and the only filtered steps.

## 2. Quests cut

| Quest | Why |
|---|---|
| Arugal's Folly 5 (99), 6 (98298), Stop the Spread (98299) | 99 needs six shackles from Pyrewood elites (13-15) and opens the other two. Stop the Spread's refugees are 18-20 |
| Watching the Roads (95981) | Watchers and Wizards 18-20 at level ~14.5: spike |
| A Recipe For Death 2 and 3 (450, 451) | the journal is inside Pyrewood; 451 is at the far lake, up to 19 |
| Pyrewood Ambush (452) | elite escort |
| Rot Hide Ichor (443), Resting in Pieces chain (460, 461, 491) | Fenris Isle, 16-19 |
| Raleigh and the Undercity (441), A Husband's Revenge (530) | back into the Undercity; Valdred is 21 |
| Return to Podrig (6324) | 1,050 XP, but a flight back to the Sepulcher |
| Beren's Peril, The Weaver, The Offering Stone | 19-23 |

## 3. Sim levels

| Stop | Level on leaving |
|---|---|
| 1 Sepulcher | 12.8 |
| 2 Sepulcher | 13.2 |
| 3 Sepulcher | 13.5 |
| Loop 3, after the top-off to 14 | 14.0 |
| 4 Sepulcher | 14.1 |
| 5 Sepulcher | 14.5 |
| Ambermill, after the top-off | 14.85 |
| 6 Sepulcher | 14.9 |
| Undercity | 15.1 |
| **Exit (Undead)** | **15.2** (other races about 15.1) |

**It does not reach 16.** Safe quests give about 2.4 levels. The sim counts one kill per drop and no mobs on the way, so a real character should be a bit higher. Reaching 16 in the sim would take roughly 100 more kills, which is the filler the rules forbid. Two top-offs, both inside the 40-kill limit: about 30 kills in the shackle camp (to 14) and about 35 Protectors (to 1,900 XP short of 15). Kills made while waiting for drops count towards both.

**Buffer:** the route does not leave a quarter level above 16. It does leave about that much above every loop's ordinary mobs (+2 at most), except loop 4, which starts at 14.1 and has 15-16 mobs (+2).

## 4. Checks

- `audit:spikes`: **0** (was 4: Watching the Roads and Stop the Spread, both cut). The audit only reads kill objectives, so item drops were checked by hand against the NPC levels; nothing is over +2.
- `npm test`, `tsc`, `xp:gate` pass.
- **Integrity is 311 errors on this branch alone, 308 before.** The three are `accept-without-turnin` for 1358, because the Barrens turn-in is still Undead-only. With that filter removed (tried locally, not committed) it is 308. See §6.
- `check_coords.py` flags seven places. They are loop waypoints or hand-picked camp centres compared with one NPC's position or the median of a zone-wide spawn, and are intended.

## 5. Research text: what was adopted

- Adopted, confirmed in our data: skip Pyrewood, Fenris Isle, 450 and Beren's Peril; Ambermill as the last camp; carry the first hub's quests.
- Rejected: Watching the Roads and Stop the Spread (18-20), a mid-route Undercity trip (nothing unique to turn in), Hillsbrad at 19 (off the merge line), skipping the escort (it gates the Crossroads hand-over).
- Not checkable, left out: bear-grind rates, Wool rates, Ambermill XP per hour.

## 6. Hand-over notes

- **Carried into `barrens-12-20`: Sample for Helbrim (1358)**, to Apothecary Helbrim at the Crossroads. The Barrens pack must drop the Undead filter on `barrens-12-20:helbrim-1358`.
- **Barrens entry C should expect about 15.2, not 16**, arriving by zeppelin.
- **From Tirisfal:** expects Delivery to Silverpine Forest (445) and 12.5 or more. The old Tirisfal pack leaves at 12.8; step 001 says what to do below that.
- **`levels` stays `[11, 15]`**, although play starts at 12.8. With `[12, 15]` the build put this pack after `barrens-12-20` (also 12) and the prerequisite guard then walked them in the wrong order. Change it once that sort follows `next`.
- **Dungeon plan:** all three anchors (`016`, `accept-1358`, `w2-451-3`) survive. `016` is now the hearth back to the Sepulcher at about 14.85. The New Plague (95216) is dropped by the guard because 451 is cut.

## 7. Please check in the playtest

- Real level at each stop, above all at Ambermill and at the exit.
- Does Erland's escort work, and how many worgs attack?
- Do Murloc Eyes drop from Shredders before Wild Eyes is accepted?
- Grimson, and how crowded the mine is, at 14.1.
- Drop rates of Darksoul Shackles and Dalaran Pendants.
- Are the Pyrewood villagers really elite in Forever? If not, 99 and 98298 (2,500 XP plus kills) belong in the route and would bring the exit near 15.5.
- Sons of Arugal: where they roam now.

## Gear steps (2026-12-06)

Class-filtered weapon, wand, weapon-skill, reward, ammo and potion steps from `research/gear/horde-gear-plan.md`. All are `verified: false`: check on the next playtest that each vendor sells the item, the price, and that the pick is offered.

- `silverpine-11-15:weapon-sepulcher-hunter` (~14.5, Hunter)
- `silverpine-11-15:wand-uc-casters` (~15.1, Mage, Priest, Warlock)
- `silverpine-11-15:weapon-uc15-warrior` (~15.1, Warrior)
- `silverpine-11-15:weapon-uc15-staff` (~15.1, Druid, Shaman)
- `silverpine-11-15:weapon-uc15-rogue` (~15.1, Rogue)
