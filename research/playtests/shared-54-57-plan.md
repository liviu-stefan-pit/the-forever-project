# Shared 54–57 route plan (40–60 pack 08)

**Research pass, 2026-12-01. Not play-tested.** From Everlook at 54.2 to the Curious Crow in Mount Hyjal at 57.2. Solo: elites, groups and escorts are optional.
The folder name `08-hyjal-to-60` is old: it is Winterspring, the Plaguelands and the south of Hyjal. What it had from 57 on moved to the front of `09`.

## 1. Level by level

Simulated: one character, no optional, class or dungeon step, no rested, no food, one kill per item drop.

| Level | Where | What |
|---|---|---|
| 54.2 → 54.7 | Winterspring and northern Felwood | owlbeasts, yetis, Donova's furbolg chain (53–56) |
| → 54.8 | Western Plaguelands, east | Plague Lurkers, the Writhing Haunt cauldron (54–56) |
| → 55.2 | Eastern Plaguelands, south | bats, runts, grubs, Darrowshire, Light's Hope (53–56) |
| → 55.7 | northern fields, Plaguewood, Tirion | 56–58 at the end of the hounds and bats, ghouls 54–55, Undercroft |
| → 56.3 | Western Plaguelands | Northridge, Gahrron's Withering, Andorhal, 18,050 XP at the last Bulwark stop |
| → 56.5 | Everlook | yeti horns, Shroud of the Winter Wilds, the gorge |
| → 56.8 | Tainted Foothills | Ketharas, Kaylaena, Hyacinth (55–57) |
| → 57.2 | Felblood Scar | Curious Crow, Felflick (56–58) |

About 559,000 XP: quests 251k (45%), their kills 71k (13%), top-offs 237k (42%, 40 kills at most in one stop).

## 2. Why this order

- **Hyjal at 56.5.** Its first hubs are 55–57 and the crow's and Felflick's mobs 56–58. At 54 it was three levels too high.
- **The Plaguelands once, as one loop.** Letters from Everlook (6029, 6030), the Writhing Haunt cauldron, termites and the Darrowshire and Tirion quests all lie on it.
  Coming back through the Bulwark collects 5234, 5901, and later 5236, 5238, 6390.
- **Hearthstone stays at Everlook**: used twice (after Donova, after the last Bulwark stop).
- Little Pamela (5142, 2,800 XP) instead of Sister Pamela (5601, 560): they exclude each other.

## 3. The documents and the web, checked against our data

The XP table (54→57 = 542,600) agrees with the client.

| Source says | Checked | Here |
|---|---|---|
| `54-57wow.txt`: Eastern Plaguelands first, start with Redemption | Redemption (580 XP) comes after the three kill quests | right order |
| `54-57wow.txt`: 30 Plaguebats, Plaguehounds, each ~4,500 XP | Blood Tinged Skies, Demon Dogs, 5,800 each | real values |
| `54-57wow.txt`: Augustus' Receipt Book ~4,000, Sister Pamela ~4,000 | 1,400 and 560 | real values |
| `54-57wow.txt`: Hyjal at 55 | hubs 55–57, gorge elites to 60 | at 56.5 |
| `54-57wow.txt`: Amalgamated Marrow, A Revenge Now Bitter solo | Awakened Fel Ash Slime is elite 58 | left for 09 |
| `54-57wow.txt`: Windswept Wards, Barkskin hub at 57 | needs the Barkskin chain | 09 |
| PDF: Un'Goro first | done at 49–50 in pack 05; what is left pays less than Winterspring on the spot | cut |
| PDF: Hyjal at 56 | agrees | done |
| PDF: Plaguelands, then Winterspring | hearth and flights make Winterspring → Plaguelands → Everlook shorter | done |
| PDF: Shroud of the Winter Wilds at 55 | agrees with [Method](https://www.method.gg/wow-forever/get-a-free-18-slot-bag-and-running-speed-trinket-in-wow-forever-hyjal-quest-chain); our data has no level | second Everlook visit |
| PDF: Mending Communications, 18-slot bag | the Summit, mobs 58–60 on the way | 09 |
| PDF: library books | no coordinates in our data for most | cut |
| PDF: Silithus, Deadwind Pass, Burning Steppes as filler | not needed | cut |

**Own research**

- [Polestar's Hyjal guide](https://polestar.guide/guides/50-60/mount-hyjal) gives the same hub order (Ketharas, Kaylaena, Hyacinth, crow, Felflick), and names what is elite: Sunderbark (56),
  Celastrus (57), Awakened Fel Ash Slimes (58), Ghansurok (61), the demons of the gorge. Those are optional here.
- Hyjal has two neutral flight masters, Bluebell and Fayran Elthas ([games.gg](https://games.gg/world-of-warcraft/guides/wow-forever-mount-hyjal-guide-level-quests-rewards-and-raids/), and our data for Bluebell). games.gg advises 57–58 for the gorge, Polestar 56.
- Solo or group in the Eastern Plaguelands ([games.gg](https://games.gg/world-of-warcraft/guides/wow-forever-eastern-plaguelands/)), cauldron lords 56 and 58, Unfinished Business part two at 57, not 55
  ([games.gg](https://games.gg/world-of-warcraft/guides/wow-forever-western-plaguelands-leveling-guide/)); here Radley (56) and Durgen (57) are met at 55.8.
- Darrowshire spirits rise from Cannibal Ghouls, Gibbering Ghouls and Diseased Flayers (quest text, [classicdb](https://classicdb.ch/?quest=5211)).
- Winterfall Runners walk in a group ([classicdb](https://classicdb.ch/?quest=5087)): optional.
- Could not be read: Icy Veins and Epiccarry (they refuse automated reading).

## 4. Moved and cut

- **From 07 to 08:** 4971, 4972, 5142, 5543, 5544, 6004, 6022 and the Light's Hope flight path (all were optional there). 5098 and 5060 stay in 07.
- **Into 07:** accept 4521 (Bloodvenom Post) and 5084 (Donova), carried to 08.
- **Cut:** 5601, 4741 (57–58, another trip to Bloodvenom), 5163 (Tanaris and Un'Goro), 5210 and the rest of the Darrowshire chain, 5845.

## 5. Spikes

`audit:spikes`: 1, a false hit (Fraxinus is the friendly ancient Bark Bite heals). By hand, just over +2 and named in the step "one at a time" or last:
Monstrous Plaguebats and Frenzied Plaguehounds 56–58 at 55.3, Cauldron Lord Soulwrath 58 at 56.0.

## 6. Hand-over notes

| From → to | Place · level | Hearthstone | New paths | Open quests |
|---|---|---|---|---|
| 07 → 08 | Everlook 54.2 | Everlook | Bloodvenom Post, Everlook | 4521, 5084 |
| 08 → 09 | Curious Crow 57.2 | Everlook | Light's Hope Chapel, Tainted Foothills | 94782, 96830 |

- **09** has its arrival step (Elderwild). It is not rebuilt: the old steps of 08 from 57 on, then its own.
- **Dungeon anchors:** every id `integration-plan.json` names is kept. `a5098`, `a6022` and `t6030` moved to 08.
- **Saved progress:** `web/src/data/routeRebuild5457.ts`. `a5098` and `t5142` stay under the 50–54 rebuild, which already reopens them.

## 7. Unverified, please check in the playtest

Every Forever quest; whether the shrouding potion gets you through the gorge at 56; the crate's timer and whether the flight breaks it; whether Nathanos gives 6042 without 5961; the three wrecks and the
workstations (no coordinates in our data); the shrubbery counting for both quests; the right Musty Tome in Andorhal; drop rates of Toxic Horror Droplets, the yeti horns and the chimaera fur; Radley's and Durgen's guards.

## Gear steps (2026-12-06)

Class-filtered weapon, wand, weapon-skill, reward, ammo and potion steps from `research/gear/horde-gear-plan.md`. All are `verified: false`: check on the next playtest that each vendor sells the item, the price, and that the pick is offered.

- `horde-40-60-08-hyjal-to-60:reward-5238-rogue` (~56.3, Rogue, Warrior)
