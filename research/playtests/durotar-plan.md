# Durotar route: plan

**Status: play-tested 2026-12-06, Orc Warrior 1 → 12 (Jiji Crazy), then reworked for solo play (§8, §9).** The pack is frozen (`"status": "play-tested"`). 33 steps the Warrior played as written are `verified: true`; steps added, moved or reworded in the solo pass, and other classes' steps, are not. First pass 2026-11-29, one-route pass 2026-11-30. Places and levels come from `content/questie-db` (tpf-db has no Durotar quests yet) and the XP sim.

## 1. Why the order looks the way it does

Durotar is not linear. Every hub hands out quests for two or three level bands at once, and some objectives for one hub's quests sit next to another hub's:

| Hub | Quests you can take at once | Level of the mobs they send you to |
|---|---|---|
| Sen'jin (arrive ~5.4) | Solvent Spirit, Kolkar Crag, Legging It | 5-8 |
| | Minshina's Skull, Zalazane, Loa Idols, Matriarch, Practical Prey | 8-10 (Echo Isles, south coast) |
| Razor Hill (arrive ~6.7) | Tiragarde, For Honor, Carry Your Weight | 5-8 |
| | Break a Few Eggs | eggs on the Echo Isles coast, 6-8 |
| | Encroachment, This Fruit Could Bite Back | 6-10 (Battleguards 9-10) |
| | Dark Storms | Fizzle Darkstorm, 12, Thunder Ridge |

So the route takes everything at each stop, does only the part that fits the level now, and **carries** the rest to a later trip that goes past the same place anyway. Each town-stop step says which quests to carry and why.

## 2. Order

- **Valley of Trials: 4 town stops, 3 fields.** Boars + training weapons → (2.2) scorpids, apples, Sarkoth, Vile Familiars → (4) Lazy Peons around the Den, which unlocks Thazz'ril's Pick before the cave → cave → out at 5.3. Class letters for every Orc and Troll class.
- **Sen'jin (5.4):** take everything; east coast → **level 6 gate** → Kolkar Crag → Ridgeshade spiders on the road north.
- **Razor Hill, 3 stops before the Echo Isles:** Tiragarde with a **level 8 gate** → stop 2 (A Missing Hand needs 8) → east coast → stop 3, then south past Brakk (First Aid).
- **Echo Isles (8.3 → 9.3):** Matriarch and eggs → tigers → isles → Sen'jin → hearth.
- **North, trip 1 (9.4 → 11.1):** Razormane Grounds → Rezlak → Drygulch + naga → Thunder Ridge (Misha, lizards) → river crocolisks → Fizzle → Misha → Rezlak → Razor Hill stop 5.
- **North, trip 2 (11.1 → 12.2):** Margoz → Orgrimmar 1 (city quests) → Skull Rock + top-off → Margoz → Orgrimmar 2.
- **Exit (12.25):** Rhinag → south along the river → bridge → Far Watch.

## 3. What changed in the one-route pass (2026-11-30)

The combined sim that the site shows adds up **every class's** quests, so it runs about 0.4 of a level high. Walked as one class without optional steps, the old route missed the level 8 requirement of A Missing Hand (7.85), sent the player to level 7-8 Kolkar at 5.5, and needed about 40 Skull Rock kills plus three elites to reach 12.2. Step levels in the text now use the single-class walk.

| Change | Why |
|---|---|
| **Added** Meal Appeal → Favorite Food → Rocks to Rests (97246, 97249, 97326: 750 XP) and Yelmak's Medley → Whuut's the Rush (97242, 97275: 905 XP) | Orgrimmar city quests, no fights, on the walk the route already does. Neither guide knows them. They need level 5 and 9 |
| **Added** Need for a Cure / Finding the Antidote (812, 813: 980 XP) | The guide confirms it and our data removes the cost: 813 has no prerequisite, Kor'ghan stands next to Neeru, the scorpids stand outside Skull Rock and Rhinag is on the way to the bridge. 812 is accepted last, with the antidote already in the bags, so a timer can't matter |
| **Added** Lost But Not Forgotten (816: 880 XP) | Both guides list it. Misha is on Thunder Ridge, the crocolisks one camp west; stop after 15 kills |
| **Added** Camping 101: First Aid (97903: 270 XP) | Costs learning First Aid at Rawrk; Brakk and Rawrk are both passed anyway |
| **Added** Hunter taming chain (6062, 6083, 6082, 6081: 2,940 XP, Orc/Troll) | It gives the pet. All three beasts live near Razor Hill (90, 650, 210 yards) |
| **Added** Orc Warlock Voidwalker (1501, 1504) | The tablet is inside Skull Rock. Gan'rul and Therzok moved to Orgrimmar visit 1 |
| **Optional now:** Ukor's Lost Pack (Ukorsbane is a level 8 elite), Halikor (12 elite), Aggor (11 elite), Gazz'uz (14), Lost in the Shadows (escort), A Pain in the Neck (enchanters) | Rules 2 and 6. They sat inside required steps; the audit can't see them because they are item objectives. Both guides skip most of them |
| **Gates** (kill targets, absolute): 600 XP short of 6 on the beach, 2,100 short of 8 at Tiragarde, 1,500 short of 12 at Skull Rock, 2,500 into 12 at the river | Buffer against spikes; 0 kills if you're ahead |
| Orgrimmar 2 goes Thrall → Neeru → Thrall | One crossing less |

Kept against the guides: Hidden Enemies (both parts finish in Orgrimmar, no dungeon needed), Threat from Below 1-3, Legging It, Wayward Weapons, Lazy Peons, Stormy Potential and Dark Storms: each shares its ground with another quest.

**Not taken:** This Is Spinal Axe and Beasts of Thunder Ridge (96874 needs Blacksmithing, 96875 Leatherworking; both start in Orgrimmar but the beasts are on Thunder Ridge, two stops before the first Orgrimmar visit); Exploring the Horde (93739, Skyborne lead-in and visits to Thunder Bluff and Undercity); Ju-Ju Heaps (1884, mage, needs 10 on the Echo Isles); Shaman Call of Fire (see hand-over). Well Fed, campsite and skip-the-bag claims in the guides can't be checked here.

## 4. Sim levels

| Place | One class, no optional steps | Site sim (all classes + optional) |
|---|---|---|
| Den, stops 2 / 3 / 4 (after hand-ins) | 2.6 / 4.6 / 5.3 | 2.6 / 5.0 / 5.8 |
| Sen'jin 1 / 2 | 5.4 / 6.2 | 6.2 / 6.7 |
| Razor Hill 1 / 2 / 3 | 7.0 / 8.05 / 8.3 | 7.55 / 8.4 / 8.6 |
| Echo Isles done / Sen'jin 3 | 8.6 / 9.3 | 9.1 / 9.7 |
| Razor Hill 4 / 5 | 9.4 / 11.1 (Hunter 11.4) | 9.9 / 11.45 |
| Orgrimmar 1 done | 11.35 (Hunter 11.7) | 12.0 |
| Skull Rock after the top-off | 11.8 | 12.3 |
| Orgrimmar 2 done | 12.1 | 12.55 |
| Rhinag | 12.2 | 12.9 |
| **Exit to the Barrens** | **12.25** (Orc Warlock 12.4) | **13.0** |

- Single-class walks: Orc Warrior, Shaman, Warlock; Troll Hunter, Mage, Priest; Undead Mage. No quest is accepted below its required level in any of them.
- The walk counts **one kill per quest item**, so the real level should be higher: about 15 extra cultists and 10-15 crocolisks alone are 2,000 XP.
- Skull Rock: the gap is about 3,600 XP, **about 40 kills at most, including the ones the collars need**. Durotar has no more solo quests to close it with; 13 would take about 100 kills more, at level 9-11 mobs that pay less every level, so the route stops at 12.25 (Far Watch and the Crossroads conscription add 1,820 XP at once).

## 5. Spikes left

`npm run audit:spikes -- durotar-1-12` prints one line: `142`, **Neeru Fireblade 37**. False hit: he's the NPC you talk to for Hidden Enemies.

Checked by hand with the single-class levels, because the audit skips item objectives: the worst required fights are +2 (Kolkar Outrunner 8 at 6, Zalazane 10 at 8.4, Storm Witch 11 at 9.7, Fizzle 12 at 10.4). Everything at +3 or elite is in an optional step or named as "walk around".

## 6. Hand-over notes

- **Barrens, entry A:** arrives at 12.25, 12.4 with elites, from the Durotar bridge (34.5, 42.5) at Far Watch Post.
- **Quests carried:** Conscript of the Horde (840), Ak'Zeloth (809). Warriors: Veteran Uzzek (1505) is turned in by this pack's last step. `barrens-12-20:001`/`003` hand in 840 and 809, but behind an Orc/Troll race filter: any race can now start in Durotar, so that filter hides them from others.
- Nothing else is open. Hearthstone is at Razor Hill; the Orgrimmar flight path is known, the Crossroads one isn't.
- **Shaman, for the Barrens pack to decide:** Call of Fire 1522 (Searn Firewarder, Orgrimmar 38.0, 37.7) goes to Kranal Fiss (Barrens 56.0, 19.9), but 1525 sends you back to Telf Joolam in Durotar (38.6, 59.0). Not taken here.
- `142` keeps its id and place (Ragefire Chasm pickup), and `126` is still Orgrimmar visit 1.
- **Solo pass (2026-12-06):** Hidden Enemies (5726/5727) is no longer carried. With dungeons on, the Ragefire Chasm
  pickups after `142` now hand it out to Orcs and Trolls too. `barrens-12-20` gets a class weapon check at Nargal
  Deatheye on Crossroads stop 1 for anyone who arrives without the upgrade. The end (bridge, 12.25, Conscript and
  Ak'Zeloth carried) did not move, so the Barrens arrival step is unchanged.

## 7. Please check in the playtest

- Real level at each stop against the table above, and how often the gates ask for kills.
- **812/813:** does Kor'ghan give the antidote before you have Need for a Cure, and does Rhinag then take it straight away? (The exit gate covers the 980 XP if not.)
- Kron's Amulet and Naga Spinefin drop rates; how many Searing Collars Skull Rock wants.
- The Orgrimmar city quests: can the cattails, speargrass and boulders all be picked up as listed, and how long is the walk?
- Skull Rock respawn speed (the guide calls it a hyperspawn).
- Where the Orgrimmar west gate comes out, and whether Rhinag can be reached from it.
- Where The Binding's summoning circle is (the data has no place).
- The surf crawlers at 58.9, 28.3: tameable without fighting through the naga?
- Five Lazy Peons close enough to the Den? Enough Makrura and Pygmy Surf Crawlers north of y 78? Matriarch at the egg nests (68.8, 71.8)?
- Fizzle at ~10.4: fine for every class?

Answered by playtest 1 (§8): 812/813, the city quests, Fizzle (done at 11-12, fine). Still open for the next run: the
rest of this list.

## 8. Playtest 1: Jiji Crazy, Orc Warrior 1 → 12 (2026-12-04 to 12-06)

Source: AdventureLog SavedVariables of Jiji Crazy, 12 sessions, about 5 h 10 min active from the first quest to the
Crossroads. The player left the route at Razor Hill stop 5: they took Conscript of the Horde to the Barrens at 11, did
Orgrimmar from there, and came back for Skull Rock. They are now at the Crossroads at 12. Their verdict: "a nightmare".
Quests above their level, elites or missing objectives they skipped, and no idea where to buy a weapon.

| Finding | Evidence (played minutes) |
|---|---|
| **No weapon upgrade at any point.** One-hander and shield (Swords 57, Defense 55) until the Skull Rock reward at 12. Uhgar was never visited. At 12 the player spent 16 min around the Valley of Honor weapon vendors and trainers | 75-344, 344-360 |
| Slow fights: 14-20 s per single mob at 7-12, 56-117 s for pulls of 3 or more | `fight_end` |
| Yarrog's cave at 4-5: grouped up (one 56 s fight with 9 mobs) | 61-67 |
| Echo Isles from 8.0: 35 minutes, troll packs, Zalazane +2 | 160-195 |
| Drygulch harpies at 10: 25 minutes, grouped up | 225-250 |
| Thunder Ridge: 6 lizards in one pull | 288 |
| Halikor (elite 12): grouped, 1,150 XP. **Aggor (elite 11): soloed at 12 in 42 s**, 1,100 XP | 278, 324 |
| **Hidden Enemies:** no Lieutenant's Insignia in 7 cultist kills; abandoned. The dungeons plan already treats the chain as a Ragefire Chasm quest | 307-373 |
| **Kor'ghan:** the player stood on his spot (0.4 % away) and Finding the Antidote was never accepted | 363 |
| **Migi:** never reached his spot behind Grommash Hold (closest 8 % away); Favorite Food abandoned | 305-373 |
| **Yelmak's Medley:** 11 minutes waiting at one cattail spawn (71.5, 31.0) for the second cattail; 110 XP. Whuut's the Rush was never offered after | 349-361 |
| City quests pay their flat QuestieDB value: Meal Appeal 105, Yelmak's Medley 105 (seen as 110) | `quest_turnin` |
| Admiral's Orders (830): Benedict killed, the orders never looted or accepted | 99-114 |
| Brakk offers Camping 101: Mining and Blacksmithing; both taken and abandoned | 84, 151, 210 |

Real levels: Sen'jin 1 at 5.x, Razor Hill 1 at 6.x, Echo Isles from 8.0, Drygulch at 10, 12 at Misha (with Halikor,
Aggor and the Barrens conscription done early). Close to the sim, but each hard spot cost 20-35 minutes alone.

### What changed (solo pass)

| Change | Why |
|---|---|
| **Weapon steps, one per class** (`weapon-*`): Warrior Large Axe (Uhgar, Razor Hill stop 1) then **Tabar** (Urtharo, Orgrimmar quick stop, sim 9.85); Rogue Stiletto then Jambiya; Shaman Mace; Hunter Hornwood Recurve Bow (Trayexir, Sen'jin) then Laminated Recurve Bow (Zendo'jian). Casters get none | §9. Warrior damage is almost all weapon; the Tabar (8.3 DPS) roughly doubles starter gear |
| **Orgrimmar visit 1 (`126`) moved** to the start of the northern trip (after the Razormane Grounds, before Rezlak): flight path, Admiral's Orders if you have them, weapon | The upgrade is in hand before the harpies and lizards, where the run was slowest |
| Level-10 class turn-ins (Hunter 6081, Orc Rogue 1859, Troll Priest 5654) and Kamari (96877) moved after visit 2 (`142`). Warlock 1506/1501 stay before Skull Rock, with the Orgrimmar walk in the text | They are accepted at Razor Hill stop 5, after the new visit 1 |
| **Cut:** Meal Appeal → Favorite Food → Rocks to Rests (750 XP), Yelmak's Medley → Whuut's the Rush (905 XP), Finding the Antidote / Need for a Cure (980 XP, step `turnin-812` removed), Hidden Enemies 1-2 (1,365 XP) | Log above. The city chains also lose to grinding at 9-11 once the walk and the respawn wait are counted |
| Gates and pull lines: Yarrog at 5 and Yarrog before his pet; **Echo Isles 8.5 gate** (xp action on `100`, sim 8.5 → isles at 8.78); trolls in threes; Witches at 10; lizards one at a time; Fizzle at 10.5 with his guards pulled first | Each was a 20-35 minute stall or a group in the log |
| Halikor "group only", Aggor "level 12 with a two-hander, solo is fine" | Playtest |
| "Leave it" lines: Camping 101 Mining/Blacksmithing (Brakk), Slaying the Beast (Neeru), the city quests (`126`) | Taken and abandoned in the log |
| Skull Rock reward note (`reward-827`): the Steady Bastard Sword is a two-handed sword (7.6 DPS) that Orcs and Trolls can't use untrained | §9 |
| Skull Rock top-off target: 1,300 XP short of 12 (was 1,500), followed by Margoz + Neeru 1,365 XP | The cut quests paid 2,345 XP after the cave |

New sim levels (site sim, single pack): Razor Hill 1 7.02, Echo Isles 8.78, Sen'jin 3 9.42, Orgrimmar quick stop 9.85,
Drygulch 10.35, Fizzle 10.79, Razor Hill 5 11.25, Skull Rock 11.27 → 11.85 after the top-off, visit 2 12.01, bridge
12.25 (every class, `audit:classes`). `audit:spikes` 0 (the old Neeru false hit is gone with 5727).

**Left over:** the Skull Rock top-off now asks for about 46 kills at most (rule 4 says ~40). Durotar has no solo quest
left to close it. The optional Aggor (1,100 XP, soloed in the playtest) takes it to about 36. In the log the player
was ahead of the sim by then, so the real number should be lower.

## 9. Weapons for each class (WoW Forever data)

Vendor stock from outof.games (Forever realm data); buy prices are not published there, so the steps say "after
training". Starting weapon skills of the Orc Warrior (from the log): Two-Handed Axes, Axes, Swords.

| Where | Vendor | Weapons that matter (needs, DPS) |
|---|---|---|
| Razor Hill | Uhgar, weaponsmith (52.0, 40.5) | Large Axe 2H axe (3, 4.3), Wooden Mallet 2H mace (4, 5.0), Stiletto dagger (3), Gladius sword (4), Tomahawk axe (4), Two-handed Sword (2, 3.6), Cudgel, Walking Stick |
| Sen'jin | Trayexir (56.5, 73.1) | Uhgar's list plus Hornwood Recurve Bow (3), Laminated Recurve Bow (11) |
| Orgrimmar | Urtharo (47.6, 68.4) | Tabar 2H axe (9, 8.3), Claymore 2H sword (10, 9.1), Giant Mace 2H mace (10, 9.0), Mace (9), Cutlass (10), Hatchet (11), Jambiya dagger (11) |
| Orgrimmar | Zendo'jian (81.2, 18.7) | Tabar (9), Laminated Recurve Bow (11), Bearded Axe and Cleaver (15) |
| Crossroads | Nargal Deatheye (51.2, 29.2) | Tabar (9), Claymore (10), Giant Mace (10), Feral Blade (8), Enamelled Broadsword (9), Cutlass (10), Mace (9), Jambiya (11) |
| Quest rewards | Vile Familiars 792 (Primitive Hatchet/Club/Hand Blade/Walking Stick), Securing the Lines 835 (Harpy Wing Clipper, Hickory Shortbow, staff), Stormy Potential 97282, Skull Rock 827 (Steady Bastard Sword 2H sword 7.6 DPS, Jagged Dagger, Stinging Mace) | |
| Crafting | Copper Battle Axe (Blacksmithing, needs 8, 9.0 DPS) | Not in the route: few Durotar players have Blacksmithing that high by 8 |

Sources: [Uhgar](https://outof.games/realms/forever/npc/3163-uhgar/), [Trayexir](https://outof.games/realms/forever/npc/10369-trayexir/),
[Urtharo](https://outof.games/realms/forever/npc/3314-urtharo/), [Zendo'jian](https://outof.games/realms/forever/npc/3409-zendojian/),
[Nargal Deatheye](https://outof.games/realms/forever/npc/3479-nargal-deatheye/), [Tabar](https://outof.games/realms/forever/item/1196-tabar/),
[Steady Bastard Sword](https://outof.games/realms/forever/item/4939-steady-bastard-sword/), quest rewards from
[Wowhead Forever](https://www.wowhead.com/forever/quest=827/skull-rock), warrior damage from
[Method](https://www.method.gg/wow-forever/wow-forever-warrior-leveling-guide-and-talents). Unchecked: weapon skills of
Troll warriors and of the other classes at level 1, and buy prices.

## Gear steps (2026-12-06)

Class-filtered weapon, wand, weapon-skill, reward, ammo and potion steps from `research/gear/horde-gear-plan.md`. All are `verified: false`: check on the next playtest that each vendor sells the item, the price, and that the pick is offered.

- `durotar-1-12:weapon-rh-paladin` (~7.0, Paladin)
- `durotar-1-12:weapon-rh-staff` (~7.0, Druid, Shaman, Mage, Priest, Warlock)
- `durotar-1-12:reward-835-staff` (~10.6, Druid, Shaman, Mage, Priest, Warlock)
- `durotar-1-12:reward-835-hunter` (~10.6, Hunter)
- `durotar-1-12:reward-835-melee` (~10.6, Warrior, Paladin, Rogue)
- `durotar-1-12:weapon-org2-staff` (~12.0, Druid, Shaman, Mage, Priest, Warlock)
- `durotar-1-12:weapon-org2-paladin` (~12.0, Paladin)
