# Shared 20–30 route plan (packs 01–04)

**Research pass, 2026-11-30. Not play-tested.** One Kalimdor line from Camp Taurajo at 20 to the Shimmering Flats at 30.

> **The last route commit does not build alone.** It leaves ten quests to `barrens-12-20`, which turns them in. Merge it
> with `claude/route-barrens-bdbafd`. The commit before it ("rewrite horde-20-40-04-needles…") builds on its own and
> still turns them in.

## 1. Outline and levels

"Strict" = one character, no optional, class or dungeon step, no rested or food, one kill per drop. "Site" also counts
every class, optional escorts and the open chains in §6. Targets in the packs come from the strict walk.

| Pack | Hubs and trips | Strict | Site |
|---|---|---|---|
| 01 Stonetalon, first visit | Taurajo → Thunder Bluff → Crossroads → Ratchet, Northwatch → border, Grimtotem → Malaka'jin → Windshear (two camps) → Sun Rock, Mirkfallon (two sides) → Boulderslide → border | 20 → 22.3 | 22.3 |
| 02 Ashenvale | Ratchet → Splintertree → southern woods → western woods → Zoram, Thistlefur → Splintertree, Mystral Lake → Orgrimmar, Thunder Bluff (train) | 22.3 → 24.6 | 24.6 |
| 03 Stonetalon, second visit, and Southern Barrens | Sun Rock → Charred Vale N, S → Peak → Windshear bosses → Malaka'jin, border → Taurajo → silithids, Blackthorn Ridge, Bael Modan → Taurajo → Ratchet, Crossroads | 24.6 → 27.2 | 27.4 |
| 04 Thousand Needles + Shimmering Flats | Great Lift → Freewind → Galak canyon → Whitereach, Highperch → Darkcloud → Roguefeather → Mirage Raceway, two circuits → Taurajo, Thunder Bluff, Orgrimmar | 27.2 → 30.4 | 31.0 |

About 780 steps became 139. Zone changes on the main line: **103 → 14** (01: 22 → 7, 02: 20 → 3, 03: 23 → 1, 04: 38 → 3;
class, dungeon and optional steps not counted). What is left is Barrens ↔ Stonetalon at the border camp, two city stops
for training, and the flight home.

## 2. The XP gap does not close with quests

- The Kalimdor zones hold about 160k XP of quests and their kills; 20 → 30.4 needs 349k. **Top-offs fill 188k (about
  1,090 kills), 54% of the line.** Each is capped at 50 kills in a camp the trip already visits, with the target level
  and the camp's spawn count in the text. That is above the style's 40, and 24 of them is a lot: the route lacks quests
  here, and the user's line excludes Hillsbrad, which is where they are.
- What softens it: the sim pays one kill per drop (real kills for tusks, heads, sunstones, courser eyes, shells and
  bones are part of these counts), and nothing for rested, food or aggro on the road. Every target says skip it if
  you are already there.
- Optional escorts marked in the packs (Kaya, Torek, Ruul, Muglash, Kanati, Lakota, Gilthares: 16k XP) replace about 100 kills.
- **Cost of leaving ten quests to barrens-12-20** (15,250 quest XP, plus about 11k of kills they brought): top-offs went
  from 172k to 188k. Two old stops went (13.9k) and four new ones came in (Thunderheads, Windshear camps, Pridewing cliffs,
  Elder Cloud Serpents: 29.5k). The end fell from 30.5 to 30.4 strict. Without that extra 16k, 04 would end at about 30.0 strict
  and about 30.6 on the site sim. Delete the four stops if a lower end is preferred.
- **XP gate:** 01–04 reach their floors (04: 30.95 on the site sim, 30.5 needed; the strict walk ends at 30.4). Later packs no longer do,
  because 04 used to end at 33.9 with Hillsbrad, Arathi and Stranglethorn quests taken below their level:

  | Pack | Ends | Needs |
  |---|---|---|
  | 05 Desolace | 33.0 | 33.5 |
  | 40-60-01 Riverglades/STV | 42.0 | 42.5 |
  | 40-60-04 Hinterlands/Azshara | 47.47 | 47.5 |
  | 40-60-05 Un'Goro/Felwood | 49.1 | 49.5 |
  | 40-60-06 Plaguelands | 51.43 | 51.5 |

  All pass if 04 ended at 32.5, about 75k XP (400 kills) more. Not hidden in a grind here. Packs 05+ need a pass
  instead: the Hillsbrad, Arathi and Goblin Sponsorship quests freed below are worth more than the gap.

## 3. What changed and why

- **Cut as too high or elite:** Satyr Horns (28–30), Shadumbra 28, Sharptalon 31 and so The Hunt Completed, Ordanus and
  The Den, Horde Presence, Test of Strength, Tear of the Moons, Goggeroc, Hypercapacitor Gizmo (optional), A Bump in the
  Road (Gazers 34–35, optional), The Swarm Grows 1146–1148 (32–35), Tideress 27 → Je'neu (optional, if 25).
- **Cut as off the line:** everything in Hillsbrad, Undercity, Silverpine, Arathi, Stranglethorn, Badlands, Tanaris,
  Feralas, Desolace and Riverglades; Orgrimmar armorsmith errands (32–40); Test of Lore; Elder Crone chain; Kadrak's
  reports (end back at the rampart); Warsong Supplies (Booty Bay item); The Lost Pages (random drops).
- **Cut as Season of Discovery leftovers without XP in our data:** Undercity library books, Dragonslayer set, Goblin
  Lockpicks, sleeping bag chain, Merchant's Favor step.
- **Moved:** Cenarius' Legacy, Elemental War and the harpies from 20 to 25; Needles quests from 23 to 27+; Egg Hunt and
  Dig Rat Stew into the southern sweep; Stonetalon Standstill (needs 23) after Zoram.
- **New:** The Ashenvale Hunt from Thunder Bluff (742, no prerequisite, so Skyborne can take it too), optional escorts.
- **Shaman:** Call of Water stays as class-only steps. Tarren Mill and Silverpine are the only trips off Kalimdor.
- **Class and race filters:** 874/873 keep the Skyborne filter, because their prerequisite 913 has it.

### Research texts

Adopted, checked in our data: the Track B order, two Stonetalon visits, Pigments for Paints in visit 1, Bloodfury
Trinkets with the harpies, the Bael Modan chain, Highperch/Darkcloud/Roguefeather as one set, skip lists above.
Rejected: reaching 22.5 / 24.5 / 26.5 on those quests alone (the sim says it needs half of it from kills); Tideress and
Satyr Horns at 24; skipping New Life's Ashenvale partner The Sacred Flame (1195–1197 is 5,490 XP on the road).

## 4. Spikes

`audit:spikes`: 01, 02, 03: **0**. 04: **1**, Big Will 33 in the Warrior class quest The Affray; the step says to wait
until 31 if needed. Item drops were checked by hand at strict levels (the audit skips them). Worst on the line: +2
(Ursangous 25 at 23.2, Steelsnap 30 at 28.5, Grenka 31 at 29.2, Burning Destroyers 26–27 at 25.05, reavers 31–32 at 29.75+).
Higher ones that share a drop are named as "leave" in the text (Scorpid Terrors, Snappers, Vultures 33+).
No accept is below its required level.

Thin buffers: Ashenvale starts at 22.4 against 23–24 outrunners; Northern flats start at 29.5 against 30–31.

## 5. Unverified, please check in the playtest

Gazebo credit of Stonetalon Standstill; Galak Messenger's walk; whether one Alien Egg nest is up at a time; Isha Awak's
depth; escorts (attackers' numbers); all Forever quests (97538, 86576, 98069, 98070, 98093, 98251); walking time to
Thunder Bluff for races without its flight path; drop rates everywhere.

## 6. Hand-over notes

- **Barrens 12–20:** turns in 851, 852, 876, 878, 5052, 899, 4921, 95774, 907, 913 and owns the step ids `complete-852`,
  `complete-878`, `turnin-899`, `complete-876`, `turnin-913`. Needed by 01 and 03: 876 (for 1060), 5052 (879), 913 (874).
  Pack 01 starts in Camp Taurajo at 20 with an empty log. It can also take 6548, 6629 and 1062 (mobs 14–19) and 6543:
  tell this pack, so it drops them. The combined tree was built and tested here with that branch and its
  `isDungeonPack` fix: tests pass, integrity 262 (308 before; none in 01–04), 3 of them 1358, which the Silverpine branch fixes.
- **Open chains:** the build requires four prerequisites of later packs that are off this line: 549 (for 566), 1111–1115
  (1116), 629 (598), 97329 (97331), plus 95748/95770/95773 for the Drowned City dungeon quests. They are optional
  "not now" steps in `04/06-open-chains-for-later.json`, worth about 0.2 level in the site sim. Move them to packs 06/07
  when those are rewritten and delete that file.
- **For packs 05–07:** nobody turns these in any more: Hillsbrad (496, 501, 502, 509, 513, 515, 517, 524, 527–550, 498, 546,
  547, 552/553, 556/557, 567, 676, 7321), Arathi (639–646), Stranglethorn (575, 577, 628, 638, 97047/97048),
  Goblin Sponsorship 1178–1190, 1106/1108/1137, 1107, 5762 (accept at Mirage Raceway), 5361, 1146–1148, 1136, 1151 → Test of Lore,
  Alterac 503–508, The Elder Crone chain 1063–1067 and 1086.
- **Carried out of 04:** nothing is left open. 5088 (pack 05) needs 5062, turned in at the last Thunder Bluff stop.
- **Dungeon anchors:** all ids of `integration-plan.json` in these packs survive. On the same hub: `handoff-from-1-20` (now
  Camp Taurajo), `to-stonetalon`, `turnin-6562`, `turnin-824` (Zoram), `turnin-1063`, `forever-extras-needles` (Thunder Bluff),
  `accept-1061` (Orgrimmar, now at ~24.5), `accept-25` (moved from Splintertree to the Zoram Strand, beside the dungeon).
  Hub gone, so now dungeon-only steps in one trip at the end of 04: `to-hillsbrad`, `fp-3310`, `fp-4551`, `fp-2226`,
  `turnin-1065`, `accept-98094`, `turnin-513`, `forever-extras-hillsbrad`, `turnin-1067`. Their `estLevel` (27–29) is now ~30.
- **Shared code:** `routeChains.ts` and `route-timeline.json` still describe the old packs.

## 7. Hillsbrad: simulated comparison (2026-11-30)

Same walk as the site sim (one Warrior, no optional steps), every variant topped off to about 30.5, so the totals compare.
(a) and (c) are measured on real steps; (b), (c1) and (c2) on a model of the block.

| Variant | Top-off XP | Top-off kills | Share | All kills | Block levels | Spikes |
|---|---|---|---|---|---|---|
| (a) today | 195k (188k ends at 30.4) | 1,120 | 55% | 1,618 | – | 0 |
| (b) after Ashenvale | 156–159k | 930–955 | 44–45% | 1,416–1,433 | 24.6 → 26.3 | 0 with 496, 498, 501/502, 509/513, 527–529, 546, 549, 1063–1067 |
| (c1) after Stonetalon 2 | 150–153k | 900–925 | 42–43% | 1,400–1,414 | 26.2 → 27.7 | Miner Hackett 29 and Burnside 30 (+3) |
| (c2) after the Southern Barrens | 151k | 905–925 | 42% | 1,401 | 27.3 → 28.6 | 0, but Ashenvale to the Barrens gain nothing from it |
| **(c) after Stonetalon 1, written and checked** | **161k** | **957** | **45%** | **1,444** | 22.2 → 24.3 | 0; no 509/513 (gnolls 27–28), 532/539/567 (29–30) |

Hillsbrad brings about 125 quest kills in (c), counted in "All kills". Levels at the hubs in (c): border 20.4, Sun Rock 21.3,
Thunder Bluff 22.1, Tarren Mill 22.2, Durnholde 22.6, fields 23.2–23.9, smithy 24.3, Splintertree 24.4, Zoram 25.0, Sun Rock 25.9,
Southern Barrens 27.1, Great Lift 27.9, Freewind 28.1, Flats 29.7, end 30.56. Top-offs: 26 stops, 42 kills before Ashenvale
and 38 after it (43 at most), instead of 24 stops up to 50.

**Extra time of the block (estimate, (c)): 73 minutes.** Running between its objectives and towns 32 (map distance × 1.3 at
7 yards/s), Undercity → Tarren Mill on foot 15, two zeppelins 10, Tarren Mill → Undercity 4, short flights via Thunder Bluff
and Orgrimmar 6, town handling 6. Undead save about 4 with the Sepulcher flight. (b) is about 75, (c2) with its two extra trips about 85.
Players run: nothing in our data gives a mount before 40.

Assumption: one kill costs the same in both lines, looting, rest and walking to the next mob included. Nothing in our data gives this number, so three values:

| Per kill | (a) kills | (c) kills + 73 min | (c) is |
|---|---|---|---|
| 30 s | 809 min | 795 min | 14 min faster |
| 40 s | 1,079 min | 1,036 min | 43 min faster (about 3% of the whole line) |
| 50 s | 1,348 min | 1,276 min | 72 min faster |

Break-even is 25 s per kill. The other variants land within 10–15 minutes of (c), inside the error of the estimate; (c) has
the flattest top-offs and lifts Ashenvale, Stonetalon 2 and Needles by a level, which also removes the spikes' thin buffers.

**Verdict: (c) is better on grind (55% → 45%, 34k XP, about 160 top-off kills less) and buffers, but only modestly faster, not
clearly.** Hillsbrad's quests without elites and level 29–30 targets are 27k XP, not the 54k the old packs got out of it. The gap stays a lack of
quests at 20–30. The block is on the side branch `claude/route-20-30-hillsbrad`, one commit on top of this one, so
taking it is one merge: integrity 339 (359 before), 766 tests, 0 spikes, 04 ends at 30.56, no new gate failure in 1–30.

## Gear steps (2026-12-06)

Class-filtered weapon, wand, weapon-skill, reward, ammo and potion steps from `research/gear/horde-gear-plan.md`. All are `verified: false`: check on the next playtest that each vendor sells the item, the price, and that the pick is offered.

- `horde-20-40-01-barrens-a:behind-20-melee` (~20.2, Warrior, Paladin)
- `horde-20-40-01-barrens-a:behind-20-staff` (~20.2, Druid, Shaman)
- `horde-20-40-01-barrens-a:behind-20-rogue` (~20.2, Rogue)
- `horde-20-40-01-barrens-a:behind-20-hunter` (~20.2, Hunter)
- `horde-20-40-01-barrens-a:behind-20-casters` (~20.2, Mage, Priest, Warlock)
- `horde-20-40-02-barrens-b:wand-org-casters` (~22.2, Mage, Priest, Warlock)
- `horde-20-40-02-barrens-b:wskill-uc-swords` (~22.2, Warrior, Paladin, Rogue)
- `horde-20-40-02-barrens-b:weapon-tm-melee` (~22.8, Warrior, Paladin)
- `horde-20-40-02-barrens-b:weapon-tm-staff` (~22.8, Druid, Shaman)
- `horde-20-40-02-barrens-b:weapon-tm-rogue` (~22.8, Rogue)
- `horde-20-40-02-barrens-b:reward-98095-rogue` (~24.3, Rogue)
- `horde-20-40-02-barrens-b:reward-98095-casters` (~24.3, Mage, Priest, Warlock)
- `horde-20-40-02-barrens-b:reward-6544-staff` (~24.7, Mage, Priest, Warlock, Druid, Shaman)
- `horde-20-40-02-barrens-b:reward-6544-rogue` (~24.7, Rogue, Warrior, Hunter)
- `horde-20-40-01-barrens-a:reward-891-hunter` (~20.4, Hunter)
- `horde-20-40-03-stonetalon-ashenvale-hillsbrad:reward-893-melee` (~27.6, Warrior, Paladin, Shaman, Druid)
- `horde-20-40-03-stonetalon-ashenvale-hillsbrad:reward-873-casters` (~27.7, Mage, Priest, Warlock)
- `horde-20-40-03-stonetalon-ashenvale-hillsbrad:reward-873-shaman` (~27.7, Shaman)
- `horde-20-40-04-needles:reward-1197-hunter` (~28.7, Hunter)
- `horde-20-40-04-needles:ammo-freewind-hunter` (~28.1, Hunter)
