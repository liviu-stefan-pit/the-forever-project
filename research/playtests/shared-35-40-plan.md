# Shared 35–40 route plan (packs 06 and 07)

**Research pass, 2026-11-30. Not play-tested.** `horde-20-40-06-stv-arathi` ("Stranglethorn, Dustwallow & Arathi", 35–38) and
`horde-20-40-07-swamp-riverglades` ("Swamp of Sorrows & Riverglades", 38–40), from Grom'gol to Orgrimmar.

## 1. Outline and levels

Simulated: one character, no optional, class or dungeon step, no rested, no food.

| Pack | Trip | Level |
|---|---|---|
| 06 | Kurzen compound, Lake Nazferiti, Zul'Kunda → Grom'gol, Booty Bay | 35.05 → 35.8 |
| 06 | Boat, Taurajo → Dustwallow, two rounds from Brackenwall → hearth to Grom'gol | → 36.5 |
| 06 | Panthers → zeppelin to Undercity (train) → Arathi, Faldir's Cove → Alterac → Undercity (train) → Grom'gol | → 37.8 |
| 07 | On foot to the Swamp of Sorrows: Harborage, Stonard | → 38.1 |
| 07 | Riverglades from Rog'mar: farm and logging camp, plains, shore, lions, river, Bristle Hills, Sunnyglade | → 40.1 |
| 07 | Hearth to Grom'gol, zeppelin to Orgrimmar: spells, mount | 40.1 |

About 384k XP. Top-offs fill about 182k of it (47%, about 780 kills, 21 stops, 40 at most in one). That is more than 30–35 (32%) and about the same as
20–30 (45%). Most quests here are item drops, which the sim pays one kill per item, so part of those kills happens anyway.

## 2. Why this order

Sources: the supplied PDF ("WoW Forever Horde 35–40 Guide"), our quest data, and the web pages in §7.

Every area is entered when its mobs are at most +2. The whole line uses two hearths, both to Grom'gol, and never walks a road twice for travel only.
Riverglades comes last: its quests all open at 36–38, its mobs are 35–40, and at 38 they can be pulled in a row.

## 3. The PDF, checked against our data

**Adopted:** Dustwallow at 35–36 with the Mudrock Tortoise beach; The Theramore Docks; Arathi and Alterac as one trip; Faldir's Cove without the
escort; the Harborage quests; Riverglades wave 1, its three loops and its skip list; hearth at the end instead of a Riverglades inn; train only on the way through a city.

**Changed, because our data disagrees:**

| PDF | Our data | Here |
|---|---|---|
| Finale in Desolace, Valley of Bones, at 39.3 | its quests hang on 1369/1370 and centaur reputation, which the 30–35 guide does not earn | cut |
| Level 35 starts in Dustwallow or Hammerfall | our 30–35 ends in Grom'gol | Stranglethorn first |
| Riverglades at 37.0 | Scouts, Priests, crocolisks, lions 38–39 | at 38 |
| Walk Riverglades → Badlands, Badlands at 38 | sources disagree on the pass; Badlands quests belong to the next guide | Badlands stays in 40–60 |
| Ferry to Tanaris, Clamlette Surprise | needs Cooking 225; Tanaris mobs 41+ | cut |
| Aliden Perenolde and Taretha's Gift, Baron Vardus, Call to Arms 3 | 41; 40; elites 38–40 | cut |
| The Defense of Grom'gol, Nesingwary tier 2 | done in 30–35 | – |
| A Hunter's Quiver, "Trapclaw ~35" | Trapclaw is 42 | quiver done, Trapclaw left |
| Not mentioned | The Cook in the Cage and Returning to Port (2 × 2,850), To Steal From Thieves (2,800), Call to Arms 1, Guile of the Raptor (3 hand-ins), Biting the Hand, Armory of Sunnyglade, Some Assembly Required | done |
| The Vile Reef not mentioned | Saltscale murlocs are elites 35–37 in our data | cut |

**Left out, can't be checked here:** respawns, hotfix effects, gold per hour, library books, sleeping bag, layering, talents, perks.

## 4. Cut from the old packs

Elite or too high: 193, 196–197, 208, 97386, 598, 679, 680, 673, 518–521, 566, 667, 98192, 98205, 98215, 98231, 1166, 1169–1171, 94533, 95936, 94963, 97821, 97663.
Escorts: 1273 (and 1276 behind it), 665 stays as an optional step. Low drop rate, crafting or purchases: 338–342, 1206/1218/81570, 705/1559, 713–715, 95982, 95384, 635, 92707, 93176.
Far apart: 669/670, 1261/1262/7541 (makrura 39–44). No location known: 93663. Small: 535, 495.

## 5. Spikes

`audit:spikes`: 06: **0** (was 28), 07: **0**. Item drops checked by hand: Sin'Dall and Headhunters 36–37 at 35.4; Kurzen Elites 36–37 at 35.05; Venomspitters 37–38 at 35.9;
panthers 37–38 at 36.5; Jailor Borhuin 37 at 37.7; Noboru 39 at 37.9. Highest is +2. The exiles at the binding stones are 38–39 at 37.3.
Thin buffer: the first two camps (35.05, mobs up to 37).

## 6. Hand-over notes

- **From 05:** place Grom'gol · 35.05 · hearthstone Grom'gol · paths as in the arrival step · open: 596, 638, and new 577 (accepted at 05's last Booty Bay stop).
- **06 → 07:** place Grom'gol · 37.8 · hearthstone Grom'gol · new path Brackenwall · open: 95141, 95143, 97884 (optional 1116) · bags empty in Undercity.
- **07 → 40–60-01:** place Orgrimmar · 40.1 · hearthstone Grom'gol · new paths Stonard, Rog'mar; **not Kargath** · open: 97884 (Undercity), 1418 (Kargath), optional 1116 · trained.
- **40–60-01** is not rebuilt. It got an arrival step, Undercity (97884) and Kargath (path, 1418), and lost 570. 40–60-02 lost 94672, 94680 and 95121: they are done here, in camps this guide works anyway.
- **Optional chain** behind 1119: 1116 is handed in in 40–60-01, 1117 in 03, 1118 in 08, so nothing there breaks.
- **Free for the next rebuild:** 97663, 705, 713–715, 711, 78823, 6027, 5381, 5581, 507/508, 566, 94963, 1261.
- **Dungeon anchors:** all ids that `integration-plan.json` names in 06 and 07 are kept. `accept-97884` now falls at about 36.8, `to-dustwallow` at 35.8, `complete-1218` (Tarren Mill) at 37.7,
  `turnin-1276`, `forever-extras-dustwallow` and `return-stv` at the end of 06. `turnin-1276` and `forever-extras-dustwallow` no longer stand where their names say: their dungeon lines give the place.

## 7. Web sources

Riverglades can be entered on foot from the Swamp of Sorrows ([games.gg travel guide](https://games.gg/world-of-warcraft/guides/wow-forever-travel-guide-every-boat-zeppelin-and-skyship-route/),
[gamerblurb](https://gamerblurb.com/articles/wow-forever-how-to-get-to-riverglades-as-horde-alliance): along the coast, below Wheeler's Grange). Redridge is the route
[Warcraft Tavern](https://www.warcrafttavern.com/forever/guides/how-to-get-to-the-riverglades/) describes. A Badlands pass is named by gamerblurb and
[magicgameworld](https://www.magicgameworld.com/?p=149379) at different places, and doubted by [games.gg Badlands](https://games.gg/world-of-warcraft/guides/wow-forever-badlands-guide-leveling/).
Deadwind's northern edge: [games.gg Swamp of Sorrows](https://games.gg/world-of-warcraft/guides/wow-forever-swamp-of-sorrows-leveling-guide/). Dustwallow order and skips:
[games.gg Dustwallow](https://games.gg/world-of-warcraft/guides/wow-forever-dustwallow-marsh-guide/).

## 8. Checks

Before → after: integrity errors 252 → 252, warnings 132 → 132, failing XP gates 24 → 24 of 73, spikes 28 → 0, prerequisite check clean, 803 tests pass. The 24 gates are the same
packs as before (40-60-01, 03, 04, 05, 06, 07), not worse; 40-60-01 ends 42.0 instead of 41.7 and needs 42.5.

## 9. Unverified, please check in the playtest

The way from the swamp into Riverglades; Duskwood and Deadwind on foot at 38; where Wendel's crate stands and whether the cave is fair at 35; the footlocker and the Theramore guards; whether Lost One
kills of every kind count for Blood of My Blood; how Fetch 'n' Fletch and Stick 'Em work; whether G45-B4G is one fight; Chogg'Zac's walk near the book; whether Feathers for Fletching needs nothing before
it; every Forever quest; the walk to Kargath through Loch Modan (next guide).

## Gear steps (2026-12-06)

Class-filtered weapon, wand, weapon-skill, reward, ammo and potion steps from `research/gear/horde-gear-plan.md`. All are `verified: false`: check on the next playtest that each vendor sells the item, the price, and that the pick is offered.

- `horde-20-40-06-stv-arathi:potions-brackenwall` (~35.9, everyone)
- `horde-20-40-06-stv-arathi:reward-662-shield` (~37.7, Shaman, Paladin)
- `horde-20-40-06-stv-arathi:reward-666-casters` (~37.7, Mage, Priest, Warlock)
- `horde-20-40-07-swamp-riverglades:reward-96109-hunter` (~39.3, Hunter)
- `horde-40-60-01-riverglades-stv:behind-40-melee` (~40.1, Warrior, Paladin)
- `horde-40-60-01-riverglades-stv:behind-40-staff` (~40.1, Druid, Shaman)
- `horde-40-60-01-riverglades-stv:behind-40-casters` (~40.1, Mage, Priest, Warlock)
- `horde-40-60-01-riverglades-stv:behind-40-hunter` (~40.1, Hunter)
- `horde-40-60-01-riverglades-stv:behind-40-rogue` (~40.1, Rogue)
- `horde-40-60-01-riverglades-stv:weapon-kargath-rogue` (~40.2, Rogue)
