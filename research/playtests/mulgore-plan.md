# Mulgore route: plan (research pass, 2026-11-30)

**Status: not play-tested yet.** Second pass over the 2026-11-27 re-batch: same trips and hubs, plus the hand-over at
12, race-locked quests in their own steps, and no advice built on two routes. Style and gates are in
`docs/ROUTE_STYLE.md`. Steps that were `verified: true` and still do the same job are unchanged.

## 1. The exit gap was bigger than the sim said

The sim walks **every** step of a pack: all four class notes, the Shaman chain, the skinners' quests, every optional
quest. The old "11.8 at the exit" was that sum. A plain Tauren (one class note, no skinning, no elite, no Traditions,
no Stalk chain) left at **11.1**, an Undead at **10.5**, an Orc or Troll at **10.1**.

Levels below are for one character at a time (class, race and optional steps filtered out, same sim code and tables).

| Point | Tauren | Undead | Orc / Troll / Skyborne | Pack sim |
|---|---|---|---|---|
| Camp Narache, last stop | 4.8 | 4.8 | 4.6 | 4.9 |
| Bloodhoof stop 1 | 5.4 | 5.4 | 5.3 | 5.8 |
| South trip done | 6.5 | 6.5 | 6.5 | 6.9 |
| Bloodhoof stop 2 | 7.3 | 7.3 | 7.3 | 7.6 |
| Bloodhoof stop 3 | 8.7 | 8.6 | 8.6 | 8.9 |
| Venture Co. outside done | 9.2 | 9.2 | 9.2 | 9.3 |
| Before Fizsprocket (level check) | 10.0 | 10.0 | 10.0 | 10.0 |
| Bloodhoof stop 5 (hearth) | 10.4 | 10.4 | 10.4 | 10.4 |
| Thunder Bluff, first stop | 10.8 | 10.7 | 10.7 | 10.8 |
| Thunder Bluff, last stop | 11.7 | 12.0 | 12.0 | 12.0 |
| **Exit (Morin)** | **12.2** | **12.2** | **12.2** | 12.5 |
| Crossroads, last step | 12.3 | 12.3 | 12.3 | 12.7 |

The sim is on the low side for real play: it assumes one kill per quest item, no kills for the Bael'dun picks, the
Longwalkers escort or anything pulled on a walk, no discovery XP and no rested XP. Expect a little more than 12.3.

## 2. What closes the gap

Quests first:

- **Wildmane Cleansing (760, 1,050 XP) is in.** The hearth moved from the end to the middle: Red Rocks → hearth →
  Bloodhoof stop 5 → Thunder Bluff. That walk is as long as Red Rocks → Thunder Bluff. Mull gets Wildmane Totem there,
  the well is between the harpy camps and Arra'chea, and Cleansing is handed in on the way out.
  **Thunderhorn's Report (98435) stays out:** 85 XP for going back up to Thunder Bluff.
- **Stalk With The Earthmother (76156, 76160, 76240; 2,170 XP) is free after a 4-minute Thunder Bluff hop** from the
  Thunderhorn well: charges in the mine, cones in the north harpy camp, the rest at stops we make anyway.
- **The Barrens Oases (886)** from Hamuul, handed in at the Crossroads; opens The Forgotten Pools (870).
- **The Demon Scarred Cloak (770):** Ghost Howl is a rare with three spawn points, so it is a tip, not a step.
- **Traditions of the Bluff, skinners' leather, Ceasing Operations (elite 12):** optional, with the cost in the step.
- Left out: Camping 101: Fishing and the other profession ones, Investigate the Scourge (event NPC).

Then kills, spread over camps the route already clears, each with a target ("1,300 XP into 9"). Extra kills in the sim:

| Camp | Target | Tauren | Undead | Others |
|---|---|---|---|---|
| South Palemane / Hirelings | 6.5 | 2 | 13 | 18 |
| Bael'dun | 8.0 | 0 | 14 | 15 |
| Venture Co., outside | 9.2 | 8 | 23 | 23 |
| Venture Co., before Fizsprocket | 10.0 | 28 | 36 | 59 |
| Red Rocks Interlopers | 10.4 | 9 | 16 | 16 |
| North harpy camp | 11.2 | 17 | 31 | 32 |
| East harpy camp (Arra'chea) | 11.5 | 26 | 26 | 26 |
| East harpy camp, non-Tauren step | 11.8 | – | 27 | 27 |
| **Total** | | **~90** | **~185** | **~215** |

**Shortfall, stated plainly:** non-Tauren go past the 40-kill limit in the mine (Orc 82 in a row) and at the harpies
(about 85 over two camps). The data has no more solo quests for them in Mulgore or Thunder Bluff. They still exit
at 12.2. An Orc, Troll or Undead without a reason to be here is better off in their own zone.

## 3. Race-locked quests (by the race mask)

- Tauren (32): 748, 754, 756, 758, 759, 760 (wells, 4,210 XP in hand-ins), 76156, 76160, 76240, class notes 3091-3094.
- Tauren + Undead (48): 95805 (bag), 99101. **99080 and 99082 are open to all by mask but need 99101**, so they are
  in Tauren + Undead steps too. The 48 mask is odd; check with an Orc whether Brave Wildrunner offers 99101.
- Level-10 class quests are short text steps without quest actions, because the sim would add every class's XP to
  everyone. Hunter taming (6061, 6087, 6088, 2,520 XP + 420 for 6089) is the one worth doing on the spot.
- `topoff-others` and stop 4 (`095`) are race steps without a quest lock of their own: the first replaces the locked
  XP, and the second is only needed for the locked hand-ins (others go mine → mine without walking back).

## 4. Spikes

- `audit:spikes`: one line, **false hit.** `054` Kyle the Frenzied (12): you feed the puppy, you don't fight it.
- **The audit can't see item drops.** It missed Supervisor Fizsprocket (12), done at 8.3–9.1 before. He is now after a
  level-10 check, and the Galak (Herak, 11) need the 9.2 check first. Arra'chea (11) is met at 11.2.
- Poachers (7–8) are last in the Palemane camp, at about 6.2.
- **Exit road:** our spawn data has Hecklefang, Bristleback and Razormane at 15–19 beside the road from Camp Taurajo
  to the Barrens midpoint. At 12 that is a walk, not a fight. The step says so.

## 5. Compared with the research text

| Claim | Verdict |
|---|---|
| Fizsprocket and the cave only at 10+ | **taken** (he is 12, data agrees) |
| Leave at 11–13; non-Tauren grind first | **taken**, but 12 is the floor; target XP given instead of "until 11–12" |
| The Barrens Oases from Hamuul | **taken** (886 → Tonga Runetotem) |
| Thunder Bluff before the exit, hearth to Bloodhoof after Red Rocks | **taken** |
| Non-Tauren lose the water chain | **taken** (race mask 32) |
| Drop Mazzranache if a part won't come | **taken** as a tip |
| Skip The Longwalkers | not taken: about 2 minutes for 700 XP, Cairne is on the path; a skip line is in the step |
| Sharing the Land at Bael'dun | wrong: Palemane gnolls (2949–2951) |
| Sharing the Land needs 6; Wildmane Totem goes to Morin; Morin at 50.3, 62.9 | wrong: req 1; ends at Mull (2948); Morin is at 54.8, 64.3 |

## 6. Ids

Kept, same place or same job: all but `088` and `089` (Ceasing Operations is one optional step, `087`). `113` is back
(Elder Rise, Thunder Bluff): `integration-plan.json` anchors the Tauren Ragefire Chasm pickups (5722, 5723) after it and
the earlier re-batch had dropped it. It adds two Tauren RFC steps to this pack, and two integrity warnings (missing goto
on 5724 / 5722) in `barrens-12-20`; errors stay at 308. `084` (Morin) moved to the way out. New ids follow
`<action>-<questId>`, plus `topoff-others`, `class-train-tb` and `class10-<questId>`.

## 7. Please check in the playtest

- Real level at each stop against the table in §1, and whether 12.2 leaves a buffer or too many kills.
- Does the 4-minute Thunder Bluff hop hold, and who sells a Raw Brilliant Smallfish?
- Are the Windfury Cones in the north camp (37–40, 20–24), and is Sister Hatelash (elite 11) easy to avoid?
- South-east Palemane camp: enough for 10/8/5? Do Winterhoof Well Stones count for Rite of Vision?
- Does the hearth in the middle beat the old one at the end? Is it ready again at the exit?
- Galak camp respawns; Herak at 9.3. Does 99101 show for an Orc or Troll?
- Is the mine entrance really workable from outside, and are there 60 goblins' worth of respawns?
- Which of Rogue, Warlock and Paladin have a trainer anywhere in Mulgore or Thunder Bluff.

## 8. Hand-over notes (Barrens entry A)

- **Arrive at 12.3 at the Crossroads** with Sergra Darkthorn (860) and The Barrens Oases (886) already handed in, the
  Camp Taurajo and Thunder Bluff flight paths known, hearth still at Bloodhoof. 870 can be taken at once; 844 is open.
- **The pack sim arrives at 12.7**, because it counts every class and optional step. Plan entry A for 12.2–12.3.
- **Don't take 854** (Kirge): it excludes 844.
- **Offer for the Barrens pack, Tauren only:** 6361 A Bundle of Hides (Jahan Hawkwing, Crossroads 51.2, 29.1) → 6362 →
  6363 → 6364: 1,890 XP for one flight to Thunder Bluff and back. Nobody uses it. Needs 10.
- Carried by class: Shaman Call of Fire (2984 → Kranal Fiss), Warrior Veteran Uzzek (1505 → Uzzek at Far Watch; today
  only `durotar-1-12` turns it in), Druid Body and Heart (6002, Moonkin Stone on the way into the Barrens).
- Nothing else is open. Ceasing Operations is optional and starts and ends with Morin.

## Gear steps (2026-12-06)

Class-filtered weapon, wand, weapon-skill, reward, ammo and potion steps from `research/gear/horde-gear-plan.md`. All are `verified: false`: check on the next playtest that each vendor sells the item, the price, and that the pick is offered.

- `mulgore-1-12:reward-757-melee` (~4.2, Warrior, Paladin)
- `mulgore-1-12:reward-757-staff` (~4.2, Druid, Shaman, Hunter, Mage, Priest, Warlock)
- `mulgore-1-12:reward-757-rogue` (~4.2, Rogue)
- `mulgore-1-12:weapon-bh-warrior` (~5.4, Warrior, Paladin)
- `mulgore-1-12:weapon-bh-staff` (~5.4, Druid, Shaman, Mage, Priest, Warlock)
- `mulgore-1-12:weapon-bh-rogue` (~5.4, Rogue)
- `mulgore-1-12:weapon-bh-hunter` (~5.4, Hunter)
- `mulgore-1-12:weapon-tb-melee` (~10.8, Warrior, Paladin)
- `mulgore-1-12:wskill-tb` (~10.8, Warrior, Paladin, Shaman, Druid, Hunter)
- `mulgore-1-12:weapon-tb-hunter` (~10.8, Hunter)
- `mulgore-1-12:weapon-tb2-staff` (~11.7, Druid, Shaman, Mage, Priest, Warlock)
- `mulgore-1-12:weapon-tb2-rogue` (~11.7, Rogue)
- `mulgore-1-12:reward-765-rogue` (~12.3, Rogue)
- `mulgore-1-12:reward-765-melee` (~12.3, Warrior, Paladin, Shaman, Druid)
