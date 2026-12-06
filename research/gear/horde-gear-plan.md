# Horde solo gear plan, levels 1-60 (WoW: Forever)

Checked 2026-12-06. Open world only: no dungeon, group quest or elite in any step. A quest reward is only used if the
whole chain can be done alone.

## Why

In the Durotar playtest (`research/playtests/durotar-plan.md` §8-§9) the Orc Warrior never upgraded the weapon.
Fights took 14-20 seconds, and the player stalled and died. A warrior's damage is almost all weapon damage, and a
druid's form damage scales with weapon DPS too (Method). Before this change only Durotar and the Crossroads had weapon
steps. This plan covers every class and every pack, and the routes now carry it as short, class-filtered steps.

## How it is built into the routes

- **Step files.** The steps are written in `research/gear/steps-1-20.json`, `steps-20-40.json` and `steps-40-60.json`.
  `research/tools/gear_steps.py` puts each step right after its anchor step. Running the tool again replaces steps in
  place, so a rerun changes nothing.
- **Step ids** follow `docs/ROUTE_FILES.md`, `<pack>:<slug>`:
  - `weapon-<stop>-<group>`, `wand-<stop>-<group>`, `ammo-<stop>-hunter` and `potions-<stop>` for vendor steps;
  - `wskill-<city>[-<skill>]` for weapon-skill trainers;
  - `reward-<questId>-<group>` for quest reward picks;
  - `behind-<level>-<group>` for the "you are behind" checks.
  No existing step id was renamed.
- **Where steps go.** Every step sits right after a town stop or turn-in the player already makes. They are never
  part of the stop itself, because a town stop with `classes` would be skipped when tasks are built
  (`build-addon-data.ts`).
- **Weapon-skill steps** carry a `trainer` action labelled "Weapon skill: ...". The addon turns that into a manual tick
  (`R`), not class training (`L`), so it never blocks the money gate. Their text says to train only with silver left
  over after your spells.
- **Text.** One line per step, in this order: class, vendor (x, y), item (type, needs N, DPS), why, and the next upgrade.
  Where an item depends on a weapon skill, the line says who trains it.
- **Detours** are used once: casters at the Crossroads at 16 can fly to Orgrimmar for a wand. The step gives the cost
  (two flights, about 8 minutes) and the gain (about three times the staff between casts).
- **Every step is `verified: false`** until a playtest walks it.

## Class groups used by the steps

| Group | Classes | Weapon line |
|---|---|---|
| melee | Warrior, Paladin | Two-hander: axe, mace or sword, whichever the vendor has and your skills allow. |
| staff | Druid, Shaman (and casters at the start) | Staff, or a two-handed mace when one is better. Shamans may keep a one-hander and shield; the Barrens Mace step stays. |
| rogue | Rogue | Daggers for the main hand. Swords and fist weapons come from rewards. |
| hunter | Hunter | Bow or gun first. Melee stays whatever the route gives. |
| casters | Mage, Priest, Warlock | Staff for the stats. Wand from 15. |

## Weapon-skill trainer plan

The weapon masters are below. Their coordinates were checked on outof.games and questie-db. Which skills each one
teaches is taken from Warcraft Tavern, and the prices are Classic values; **both need a check in game**.

| Trainer | Where | Teaches (check in game) | Route steps |
|---|---|---|---|
| Ansekhwa 11869 | Thunder Bluff 40.9, 62.7 | Guns, Maces, Two-Handed Maces, Staves | `mulgore-1-12:wskill-tb` (10.8) |
| Archibald 11870 | Undercity 57.3, 32.8 | Crossbows, Daggers, Swords, Two-Handed Swords, Polearms (1g at 20) | `horde-20-40-02-barrens-b:wskill-uc-swords` (22.2); named in `reward-92646-melee` and `reward-92533-polearm` |
| Hanashi 2704 | Orgrimmar 81.5, 19.6 | Bows, Axes, Two-Handed Axes, Staves, Thrown | named in `reward-876-axe` and `durotar-1-12:weapon-org-warrior` |
| Sayoc 11868 | Orgrimmar 81.7, 19.6 | Bows, Daggers, Fist Weapons, Axes, Two-Handed Axes, Staves, Thrown | named in `reward-93615-fist` |

What is known:

- Orc Warrior at level 1 has Two-Handed Axes, Axes and Swords (AdventureLog, durotar-plan §9). The starting kit for
  every other race and class is Classic data only: check in game.
- Racial weapon-skill bonuses are removed in Forever (Method itemization).
- Rogues can learn Axes and Druids Polearms in Forever. This comes from a third-party source and is unverified, so no
  step depends on it.

## Caster wand plan

Only **Katis** (Orgrimmar 44.2, 48.4) and **Zane Bradford** (Undercity 69.6, 26.9) sell wands to the Horde, and the
cheapest one needs level 15. Thunder Bluff has no wand vendor (the report said it does).

| Level | Wand | DPS | Where | Step |
|---|---|---|---|---|
| 15 | Smoldering Wand 5208 | 13.4 | Zane Bradford | `silverpine-11-15:wand-uc-casters` |
| 16 | Gloom Wand 5209 | 14.4 | Katis (optional detour from the Crossroads) | `barrens-12-20:wand-detour-casters` |
| 20 | Burning 5210 / Dusk 5211 | 17.5 / 17.6 | Katis at the Orgrimmar stop at 22 | `horde-20-40-02-barrens-b:wand-org-casters` |
| ~27 | Branding Rod 5356 (reward, 873 Isha Awak) | 21.6 | quest | `reward-873-casters` |
| 29/30 | Combustible 5236 / Pestilent 5347 | 25.9 / 27.0 | Katis, Zane | `behind-30-casters` |
| ~33 | Captain Rackmore's Tiller 16789 (reward, 6161) | 29.7 | quest | `reward-6161-casters` |
| ~37 | Gnomish Zapper 4547 (optional, 666) | 32.7 | quest | `reward-666-casters` |
| 40/41 | Pitchwood 5238 / Blackbone 5239 | 34.7 / 35.3 | Katis, Zane | `behind-40-casters`, `behind-50-ranged` |
| ~43 | Goblin Igniter 5253 (reward, 600) | 32.8 | quest | `reward-600-casters` |

Enchanting wands, for a caster who levels Enchanting anyway (not added to the routes, because Enchanting is not on
the route's profession plan):

- Lesser Magic Wand 11287 needs Enchanting **75** and level 5, 11.3 DPS. The report said 10; that is wrong.
- Greater Magic Wand 11288 needs Enchanting 110 and level 13, 17.5 DPS.
- Lesser Mystic Wand 11289 needs Enchanting 175 and level 26, 25.4 DPS.
- Greater Mystic Wand 217287 needs Enchanting 195 and level 30, 29.0 DPS.
- Novice's Practice Wand 247789 is new in Forever: Enchanting 1, 4.0 DPS, made from Simple Wood, a Mote of Magic and a
  Runed Copper Rod. Its required level is unverified.
- Supplies: Kithas (Orgrimmar 53.9, 38.0), Thaddeus Webb (Undercity 62.4, 61.0), Nata Dawnstrider (Thunder Bluff
  45.0, 38.8), Vance Undergloom (Brill 61.8, 51.6).
- Trainers: Godan (Orgrimmar 53.9, 38.7), Teg Dawnstrider (Thunder Bluff 44.9, 37.5), Malcomb Wynn and Lavinia Crowe
  (Undercity).

## Consumables by bracket

Steps only name a consumable where that stop's vendor sells it.

| Bracket | Item | Where | Step |
|---|---|---|---|
| 3+ | Lesser Healing Potion 858 | Selina Weston (Brill 61.8, 50.0), Lizzarik (Ratchet), Edwin Harly (Sepulcher) | `tirisfal-1-12:potions-brill`, `barrens-12-20:potions-ratchet` |
| 12+ | Healing Potion 929 | Balai Lok'Wein (Brackenwall 36.5, 30.4), Wallace the Blind (south Silverpine), Jeeda (Stonetalon), Montarr (Needles) | `horde-20-40-06-stv-arathi:potions-brackenwall` |
| 30+ | Heavy Silk and Mageweave bandage manuals | Balai Lok'Wein | same step |
| ammo 10 | Sharp Arrow 2515 / Heavy Shot 2519 | Barg (Crossroads), Uthrok, Kaja, Hogor | `behind-12-hunter` |
| ammo 25 | Razor Arrow 3030 / Solid Shot 3033 | Jawn Highmesa (Freewind), Uthok (Grom'gol), Graud (Hammerfall), Tukk (Shadowprey), Maka (Rog'mar) | `ammo-freewind-hunter`, `ammo-gromgol-hunter` |
| ammo 40 | Jagged Arrow 11285 / Accurate Slugs 11284 | the same general goods vendors, Renn'az (Revantusk, arrows only) | `behind-40-hunter` |
| quiver 35 | Matriarch Quiver 274926 (14 slots, +13% ranged speed) | reward of 96109 A Hunter's Quiver, Rog'mar | `reward-96109-hunter` |

- Sharpening and weight stones are Blacksmithing only in Forever; no vendor sells them.
- Healing potions are First Aid recipes in Forever. The vendor potions above are the only bought ones.
- Rogue poisons unlock at 20 (Method). Where they are sold in Forever is unverified, so no step names a vendor.

## "You are behind" checks

The checks happen at the 12, 20, 30, 40 and 50 city stops, one step per weapon group. The numbers follow the vendor
curve: under them, the weapon on sale in that town is clearly better.

| Level | Stop | Two-hander | Staff | Dagger | Bow/gun | Wand |
|---|---|---|---|---|---|---|
| 12 | Crossroads `barrens-12-20:005` | under 8 → Tabar/Giant Mace/Claymore | under 8 → Quarter Staff | under 6 → Jambiya | under 5 → Laminated Recurve | (none sold on this route before 16) |
| 20 | Thunder Bluff `horde-20-40:accept-1195` | under 12 → Battle Axe/Rock Hammer | under 12 → Long Staff | under 9 → Kris | under 7.5 → Heavy Recurve | under 13 → Katis at 22 |
| 30 | Orgrimmar `horde-20-40:accept-1431` | under 18 → War Hammer/Bullova/Flamberge | under 18 → Battle Staff | under 14 → Main Gauche (Grom'gol) | under 11 → BKP 42 | under 20 → Combustible/Pestilent |
| 40 | Orgrimmar `horde-40-60-01-riverglades-stv:orgrimmar` | under 27 → War Maul/Great Axe/Zweihander | under 27 → War Staff | under 20 → Rondel (Kargath) | under 13 → ammo tier, Massive Longbow | under 29 → Pitchwood |
| 50 | Orgrimmar `h4060:azshara:a3504` | under 30 → Zweihander/War Maul/War Staff; Rageroar's Club next | same | under 22 → Rondel | under 18 → Berdun's Rifle next | under 30 → Blackbone |

## Per-class timeline

Columns: level is the route's simulated level at the step. Cost: outof.games shows sell prices only, and no Forever
source gives buy prices, so every buy price is **unverified**. Status: the item, its stats and the vendor's sell list (or
the quest's reward list) were checked on outof.games Forever pages; nothing has been checked in game yet. Shields,
off-hands and optional rewards are in the routes but only listed here where they replace the main weapon.

### Warrior

| Level | Slot | Item | Source | Cost | Step | Status |
|---|---|---|---|---|---|---|
| 4.2 | main hand | Brave's Axe | quest 757 Rite of Strength | unverified | `mulgore-1-12:reward-757-melee` | outof.games verified; game unverified |
| 5.4 | main hand | Wooden Mallet | Mahnott Roughwound, Bloodhoof | unverified | `mulgore-1-12:weapon-bh-warrior` | outof.games verified; game unverified |
| 6 | main hand | Wooden Mallet | Oliver Dwor, Brill | unverified | `tirisfal-1-12:weapon-brill-melee` | outof.games verified; game unverified |
| 9 | main hand | Zephrali Smasher | Falfaan Halfwind, Valanaar | unverified | `zephras-isle:weapon-valanaar-melee` | outof.games verified; game unverified |
| 10.4 | main hand | Planting Shovel | quest 92703 Deliver the News | unverified | `zephras-isle:reward-92703-melee` | outof.games verified; game unverified |
| 10.8 | main hand | Giant Mace | Jyn Stonehoof, Thunder Bluff | unverified | `mulgore-1-12:weapon-tb-melee` | outof.games verified; game unverified |
| 10.8 | skill | weapon skill if needed | Ansekhwa, Thunder Bluff | unverified | `mulgore-1-12:wskill-tb` | outof.games verified; game unverified |
| 12.5 | main hand | Bonecracker | quest 408 The Family Crypt | unverified | `tirisfal-1-12:reward-408-melee` | outof.games verified; game unverified |
| 12.7 | main hand | Claymore | Louis Warren, Undercity | unverified | `tirisfal-1-12:weapon-uc-warrior` | outof.games verified; game unverified |
| 13 | main hand | Honed Greathammer | quest 92880 Return to Valanaar | unverified | `zephras-isle:reward-92880-melee` | outof.games verified; game unverified |
| 13.4 | main hand | Heavy Spiked Mace | Lizzarik, Ratchet | unverified | `barrens-12-20:weapon-ratchet-melee` | outof.games verified; game unverified |
| 13.8 | main hand | Empyrean Greatsword | quest 92646 Confront Lorthuna | unverified | `zephras-isle:reward-92646-melee` | outof.games verified; game unverified |
| 15.1 | main hand | Bearded Axe | Louis Warren, Undercity | unverified | `silverpine-11-15:weapon-uc15-warrior` | outof.games verified; game unverified |
| 16.3 | main hand | Rock Hammer / Espadon | Ironzar, Ratchet | unverified | `barrens-12-20:weapon-ratchet16-melee` | outof.games verified; game unverified |
| 19.4 | main hand | Zhovur Axe | quest 876 Serena Bloodfeather | unverified | `barrens-12-20:reward-876-axe` | outof.games verified; game unverified |
| 20.3 | main hand | Battle Axe | Delgo Ragetotem, Thunder Bluff | unverified | `horde-20-40-01-barrens-a:behind-20-melee` | outof.games verified; game unverified |
| 22.2 | skill | Two-Handed Swords / Swords skill | Archibald, Undercity | unverified | `horde-20-40-02-barrens-b:wskill-uc-swords` | outof.games verified; game unverified |
| 22.8 | main hand | Executioner's Sword / Maul | Ott, Tarren Mill | unverified | `horde-20-40-02-barrens-b:weapon-tm-melee` | outof.games verified; game unverified |
| 26 | main hand | Demolition Hammer | quest 893 Weapons of Choice | unverified | `horde-20-40-03-stonetalon-ashenvale-hillsbrad:reward-893-melee` | outof.games verified; game unverified |
| 30.6 | main hand | War Hammer / Bullova / Flamberge | Galthuk, Orgrimmar | unverified | `horde-20-40-05-desolace:behind-30-melee` | outof.games verified; game unverified |
| 40.1 | main hand | War Maul / Great Axe / Zweihander | Galthuk, Orgrimmar | unverified | `horde-40-60-01-riverglades-stv:behind-40-melee` | outof.games verified; game unverified |
| 42.6 | main hand | Tok'kar's Murloc Chopper | quest 1427 Threat From the Sea | unverified | `horde-40-60-01-riverglades-stv:reward-1427-warrior` | outof.games verified; game unverified |
| 50 | main hand | Beastslayer (optional) | quest 4301 The Mighty U'cha | unverified | `horde-40-60-05-ungoro-felwood:reward-4301-melee` | outof.games verified; game unverified |
| 51.5 | main hand | Rageroar's Best Club | quest 86777 Master Feardred | unverified | `horde-40-60-06-plaguelands:reward-86777-melee` | outof.games verified; game unverified |
| 59 | main hand | Reforged Spear | quest 92533 Twisted Tools | unverified | `horde-40-60-09-wrapup:reward-92533-polearm` | outof.games verified; game unverified |

### Paladin

| Level | Slot | Item | Source | Cost | Step | Status |
|---|---|---|---|---|---|---|
| 5.4 | main hand | Wooden Mallet | Mahnott Roughwound, Bloodhoof | unverified | `mulgore-1-12:weapon-bh-warrior` | outof.games verified; game unverified |
| 6 | main hand | Wooden Mallet | Oliver Dwor, Brill | unverified | `tirisfal-1-12:weapon-brill-melee` | outof.games verified; game unverified |
| 7 | main hand | Wooden Mallet | Uhgar, Razor Hill | unverified | `durotar-1-12:weapon-rh-paladin` | outof.games verified; game unverified |
| 9 | main hand | Zephrali Smasher | Falfaan Halfwind, Valanaar | unverified | `zephras-isle:weapon-valanaar-melee` | outof.games verified; game unverified |
| 10.4 | main hand | Planting Shovel | quest 92703 Deliver the News | unverified | `zephras-isle:reward-92703-melee` | outof.games verified; game unverified |
| 10.8 | main hand | Giant Mace | Jyn Stonehoof, Thunder Bluff | unverified | `mulgore-1-12:weapon-tb-melee` | outof.games verified; game unverified |
| 10.8 | skill | weapon skill if needed | Ansekhwa, Thunder Bluff | unverified | `mulgore-1-12:wskill-tb` | outof.games verified; game unverified |
| 12 | main hand | Giant Mace | Urtharo, Orgrimmar | unverified | `durotar-1-12:weapon-org2-paladin` | outof.games verified; game unverified |
| 12.2 | main hand | Giant Mace | Angus Hammerhand, Tirisfal | unverified | `tirisfal-1-12:weapon-angus-paladin` | outof.games verified; game unverified |
| 12.5 | main hand | Bonecracker | quest 408 The Family Crypt | unverified | `tirisfal-1-12:reward-408-melee` | outof.games verified; game unverified |
| 13 | main hand | Honed Greathammer | quest 92880 Return to Valanaar | unverified | `zephras-isle:reward-92880-melee` | outof.games verified; game unverified |
| 13.4 | main hand | Heavy Spiked Mace | Lizzarik, Ratchet | unverified | `barrens-12-20:weapon-ratchet-melee` | outof.games verified; game unverified |
| 13.8 | main hand | Empyrean Greatsword | quest 92646 Confront Lorthuna | unverified | `zephras-isle:reward-92646-melee` | outof.games verified; game unverified |
| 16.3 | main hand | Rock Hammer / Espadon | Ironzar, Ratchet | unverified | `barrens-12-20:weapon-ratchet16-melee` | outof.games verified; game unverified |
| 22.2 | skill | Two-Handed Swords / Swords skill | Archibald, Undercity | unverified | `horde-20-40-02-barrens-b:wskill-uc-swords` | outof.games verified; game unverified |
| 22.8 | main hand | Executioner's Sword / Maul | Ott, Tarren Mill | unverified | `horde-20-40-02-barrens-b:weapon-tm-melee` | outof.games verified; game unverified |
| 26 | main hand | Demolition Hammer | quest 893 Weapons of Choice | unverified | `horde-20-40-03-stonetalon-ashenvale-hillsbrad:reward-893-melee` | outof.games verified; game unverified |
| 30.6 | main hand | War Hammer / Bullova / Flamberge | Galthuk, Orgrimmar | unverified | `horde-20-40-05-desolace:behind-30-melee` | outof.games verified; game unverified |
| 40.1 | main hand | War Maul / Great Axe / Zweihander | Galthuk, Orgrimmar | unverified | `horde-40-60-01-riverglades-stv:behind-40-melee` | outof.games verified; game unverified |
| 42.6 | main hand | Tok'kar's Murloc Basher | quest 1427 Threat From the Sea | unverified | `horde-40-60-01-riverglades-stv:reward-1427-mace` | outof.games verified; game unverified |
| 51.5 | main hand | Rageroar's Best Club | quest 86777 Master Feardred | unverified | `horde-40-60-06-plaguelands:reward-86777-melee` | outof.games verified; game unverified |
| 59 | main hand | Reforged Spear | quest 92533 Twisted Tools | unverified | `horde-40-60-09-wrapup:reward-92533-polearm` | outof.games verified; game unverified |

### Hunter

| Level | Slot | Item | Source | Cost | Step | Status |
|---|---|---|---|---|---|---|
| 5.4 | ranged | Ornate Blunderbuss | Kennah Hawkseye, Bloodhoof | unverified | `mulgore-1-12:weapon-bh-hunter` | outof.games verified; game unverified |
| 10.6 | ranged | Hickory Shortbow | quest 835 Securing the Lines | unverified | `durotar-1-12:reward-835-hunter` | outof.games verified; game unverified |
| 10.8 | skill | weapon skill if needed | Ansekhwa, Thunder Bluff | unverified | `mulgore-1-12:wskill-tb` | outof.games verified; game unverified |
| 10.8 | ranged | Hunter's Boomstick | Hogor Thunderhoof, Thunder Bluff | unverified | `mulgore-1-12:weapon-tb-hunter` | outof.games verified; game unverified |
| 12.3 | ranged | Laminated Recurve Bow / Fine Longbow | Uthrok, the Crossroads | unverified | `barrens-12-20:behind-12-hunter` | outof.games verified; game unverified |
| 12.5 | ranged | Fine Shortbow | Railee Thriceforged, Valanaar | unverified | `zephras-isle:weapon-valanaar-hunter` | outof.games verified; game unverified |
| 12.7 | ranged | Misplaced Shooter | quest 98545 Leonid's Letter | unverified | `tirisfal-1-12:reward-98545-hunter` | outof.games verified; game unverified |
| 12.7 | ranged | Fine Shortbow | Abigail Sawyer, Undercity | unverified | `tirisfal-1-12:weapon-uc-hunter` | outof.games verified; game unverified |
| 13 | main hand | Balanced Quarterstaff | quest 92880 Return to Valanaar | unverified | `zephras-isle:reward-92880-staff` | outof.games verified; game unverified |
| 14.5 | ranged | Fine Longbow | Nadia Vernon, the Sepulcher | unverified | `silverpine-11-15:weapon-sepulcher-hunter` | outof.games verified; game unverified |
| 16.2 | ranged | Reinforced Bow | Uthrok, the Crossroads | unverified | `barrens-12-20:weapon-xr16-hunter` | outof.games verified; game unverified |
| 20.3 | ranged | Heavy Recurve Bow | Kuna Thunderhorn, Thunder Bluff | unverified | `horde-20-40-01-barrens-a:behind-20-hunter` | outof.games verified; game unverified |
| 28.1 | ammo | Razor Arrow / Solid Shot | Jawn Highmesa, Freewind Post | unverified | `horde-20-40-04-needles:ammo-freewind-hunter` | outof.games verified; game unverified |
| 28.7 | ranged | Cliffrunner's Aim | quest 1197 The Sacred Flame | unverified | `horde-20-40-04-needles:reward-1197-hunter` | outof.games verified; game unverified |
| 30.6 | ranged | BKP 42 "Ultra" | Kaja, Orgrimmar | unverified | `horde-20-40-05-desolace:behind-30-hunter` | outof.games verified; game unverified |
| 39.3 | quiver | Matriarch Quiver | quest 96109 A Hunter's Quiver | unverified | `horde-20-40-07-swamp-riverglades:reward-96109-hunter` | outof.games verified; game unverified |
| 40.1 | ammo | Jagged Arrow / Accurate Slugs | general goods vendors | unverified | `horde-40-60-01-riverglades-stv:behind-40-hunter` | outof.games verified; game unverified |
| 48.1 | ranged | Massive Longbow | Abigail Sawyer, Undercity | unverified | `horde-40-60-04-hinterlands-azshara:weapon-uc48-hunter` | outof.games verified; game unverified |
| 51 | ranged | Berdun's Trusty Rifle | quest 91608 Gettin' Buzzed | unverified | `horde-40-60-06-plaguelands:reward-91608-hunter` | outof.games verified; game unverified |
| 57 | ranged | Cremation Longbow | quest 92609 Feathers in Flight | unverified | `horde-40-60-09-wrapup:reward-92609-hunter` | outof.games verified; game unverified |
| 58 | ranged | Deadwood Boomstick | quest 95107 Deeproar Down | unverified | `horde-40-60-09-wrapup:reward-95107-hunter` | outof.games verified; game unverified |

### Rogue

| Level | Slot | Item | Source | Cost | Step | Status |
|---|---|---|---|---|---|---|
| 4.2 | main hand | Whittling Knife | quest 757 Rite of Strength | unverified | `mulgore-1-12:reward-757-rogue` | outof.games verified; game unverified |
| 5.4 | main hand | Stiletto | Mahnott Roughwound, Bloodhoof | unverified | `mulgore-1-12:weapon-bh-rogue` | outof.games verified; game unverified |
| 6 | main hand | Stiletto | Oliver Dwor, Brill | unverified | `tirisfal-1-12:weapon-brill-rogue` | outof.games verified; game unverified |
| 9 | main hand | Zephrali Knife | Falfaan Halfwind, Valanaar | unverified | `zephras-isle:weapon-valanaar-rogue` | outof.games verified; game unverified |
| 10.6 | main hand | Harpy Wing Clipper | quest 835 Securing the Lines | unverified | `durotar-1-12:reward-835-melee` | outof.games verified; game unverified |
| 11.7 | main hand | Jambiya | Jyn Stonehoof, Thunder Bluff | unverified | `mulgore-1-12:weapon-tb2-rogue` | outof.games verified; game unverified |
| 12.3 | off hand | Compact Fighting Knife | quest 765 Supervisor Fizsprocket | unverified | `mulgore-1-12:reward-765-rogue` | outof.games verified; game unverified |
| 12.5 | off hand | Ceremonial Knife | quest 372 At War With The Scarlet Crusade | unverified | `tirisfal-1-12:reward-372-rogue` | outof.games verified; game unverified |
| 12.7 | main hand | Tim's Lost Rib | quest 98545 Leonid's Letter | unverified | `tirisfal-1-12:reward-98545-rogue` | outof.games verified; game unverified |
| 15.1 | main hand | Poniard | Louis Warren, Undercity | unverified | `silverpine-11-15:weapon-uc15-rogue` | outof.games verified; game unverified |
| 16.3 | main hand | Poniard | Ironzar, Ratchet | unverified | `barrens-12-20:weapon-ratchet16-rogue` | outof.games verified; game unverified |
| 19.4 | main hand | Harpy Skinner | quest 876 Serena Bloodfeather | unverified | `barrens-12-20:reward-876-rogue` | outof.games verified; game unverified |
| 20.3 | main hand | Kris | Kard Ragetotem, Thunder Bluff | unverified | `horde-20-40-01-barrens-a:behind-20-rogue` | outof.games verified; game unverified |
| 22.2 | skill | Two-Handed Swords / Swords skill | Archibald, Undercity | unverified | `horde-20-40-02-barrens-b:wskill-uc-swords` | outof.games verified; game unverified |
| 24.3 | main hand | Weathered Deathstalker's Blade (optional) | quest 98095 Valuable Vantages | unverified | `horde-20-40-02-barrens-b:reward-98095-rogue` | outof.games verified; game unverified |
| 32.6 | main hand | Dagger of Deals | quest 97265 Hate the Hatefury | unverified | `horde-20-40-05-desolace:reward-97265-rogue` | outof.games verified; game unverified |
| 34.9 | main hand | Daring Dirk | Vharr, Grom'gol | unverified | `horde-20-40-05-desolace:weapon-gromgol-rogue` | outof.games verified; game unverified |
| 40.2 | main hand | Rondel | Sranda, Kargath | unverified | `horde-40-60-01-riverglades-stv:weapon-kargath-rogue` | outof.games verified; game unverified |
| 42.6 | main hand | Tok'kar's Murloc Shanker | quest 1427 Threat From the Sea | unverified | `horde-40-60-01-riverglades-stv:reward-1427-rogue` | outof.games verified; game unverified |
| 56 | main hand | Intrepid Shortsword | quest 5238 Mission Accomplished! | unverified | `horde-40-60-08-hyjal-to-60:reward-5238-rogue` | outof.games verified; game unverified |

### Shaman

| Level | Slot | Item | Source | Cost | Step | Status |
|---|---|---|---|---|---|---|
| 4.2 | main hand | Elder's Cane | quest 757 Rite of Strength | unverified | `mulgore-1-12:reward-757-staff` | outof.games verified; game unverified |
| 5.4 | main hand | Walking Stick | Mahnott Roughwound, Bloodhoof | unverified | `mulgore-1-12:weapon-bh-staff` | outof.games verified; game unverified |
| 6 | main hand | Walking Stick | Oliver Dwor, Brill | unverified | `tirisfal-1-12:weapon-brill-staff` | outof.games verified; game unverified |
| 7 | main hand | Walking Stick | Uhgar, Razor Hill | unverified | `durotar-1-12:weapon-rh-staff` | outof.games verified; game unverified |
| 9 | main hand | Zephrali Greatstaff | Falfaan Halfwind, Valanaar | unverified | `zephras-isle:weapon-valanaar-staff` | outof.games verified; game unverified |
| 10.4 | main hand | Planting Shovel | quest 92703 Deliver the News | unverified | `zephras-isle:reward-92703-melee` | outof.games verified; game unverified |
| 10.6 | main hand | Blemished Wooden Staff | quest 835 Securing the Lines | unverified | `durotar-1-12:reward-835-staff` | outof.games verified; game unverified |
| 10.8 | skill | weapon skill if needed | Ansekhwa, Thunder Bluff | unverified | `mulgore-1-12:wskill-tb` | outof.games verified; game unverified |
| 11.7 | main hand | Quarter Staff | Jyn Stonehoof, Thunder Bluff | unverified | `mulgore-1-12:weapon-tb2-staff` | outof.games verified; game unverified |
| 12 | main hand | Quarter Staff | Urtharo, Orgrimmar | unverified | `durotar-1-12:weapon-org2-staff` | outof.games verified; game unverified |
| 12.5 | main hand | Bonecracker | quest 408 The Family Crypt | unverified | `tirisfal-1-12:reward-408-melee` | outof.games verified; game unverified |
| 12.7 | main hand | Quarter Staff | Louis Warren, Undercity | unverified | `tirisfal-1-12:weapon-uc-staff` | outof.games verified; game unverified |
| 13 | main hand | Balanced Quarterstaff | quest 92880 Return to Valanaar | unverified | `zephras-isle:reward-92880-staff` | outof.games verified; game unverified |
| 15.1 | main hand | Gnarled Staff | Louis Warren, Undercity | unverified | `silverpine-11-15:weapon-uc15-staff` | outof.games verified; game unverified |
| 16.3 | main hand | Gnarled Staff | Ironzar, Ratchet | unverified | `barrens-12-20:weapon-ratchet16-staff` | outof.games verified; game unverified |
| 19.4 | main hand | Zhovur Axe | quest 876 Serena Bloodfeather | unverified | `barrens-12-20:reward-876-axe` | outof.games verified; game unverified |
| 20.3 | main hand | Long Staff | Etu Ragetotem, Thunder Bluff | unverified | `horde-20-40-01-barrens-a:behind-20-staff` | outof.games verified; game unverified |
| 26 | main hand | Demolition Hammer | quest 893 Weapons of Choice | unverified | `horde-20-40-03-stonetalon-ashenvale-hillsbrad:reward-893-melee` | outof.games verified; game unverified |
| 30.6 | main hand | Battle Staff | Muragus, Orgrimmar | unverified | `horde-20-40-05-desolace:behind-30-staff` | outof.games verified; game unverified |
| 40.1 | main hand | War Staff | Muragus, Orgrimmar | unverified | `horde-40-60-01-riverglades-stv:behind-40-staff` | outof.games verified; game unverified |
| 42.6 | main hand | Tok'kar's Murloc Basher | quest 1427 Threat From the Sea | unverified | `horde-40-60-01-riverglades-stv:reward-1427-mace` | outof.games verified; game unverified |
| 51.5 | main hand | Rageroar's Best Club | quest 86777 Master Feardred | unverified | `horde-40-60-06-plaguelands:reward-86777-melee` | outof.games verified; game unverified |
| 58 | main hand | Staff of the Deeproar | quest 95107 Deeproar Down | unverified | `horde-40-60-09-wrapup:reward-95107-staff` | outof.games verified; game unverified |

### Druid

| Level | Slot | Item | Source | Cost | Step | Status |
|---|---|---|---|---|---|---|
| 4.2 | main hand | Elder's Cane | quest 757 Rite of Strength | unverified | `mulgore-1-12:reward-757-staff` | outof.games verified; game unverified |
| 5.4 | main hand | Walking Stick | Mahnott Roughwound, Bloodhoof | unverified | `mulgore-1-12:weapon-bh-staff` | outof.games verified; game unverified |
| 6 | main hand | Walking Stick | Oliver Dwor, Brill | unverified | `tirisfal-1-12:weapon-brill-staff` | outof.games verified; game unverified |
| 7 | main hand | Walking Stick | Uhgar, Razor Hill | unverified | `durotar-1-12:weapon-rh-staff` | outof.games verified; game unverified |
| 9 | main hand | Zephrali Greatstaff | Falfaan Halfwind, Valanaar | unverified | `zephras-isle:weapon-valanaar-staff` | outof.games verified; game unverified |
| 10.4 | main hand | Planting Shovel | quest 92703 Deliver the News | unverified | `zephras-isle:reward-92703-melee` | outof.games verified; game unverified |
| 10.6 | main hand | Blemished Wooden Staff | quest 835 Securing the Lines | unverified | `durotar-1-12:reward-835-staff` | outof.games verified; game unverified |
| 10.8 | skill | weapon skill if needed | Ansekhwa, Thunder Bluff | unverified | `mulgore-1-12:wskill-tb` | outof.games verified; game unverified |
| 11.7 | main hand | Quarter Staff | Jyn Stonehoof, Thunder Bluff | unverified | `mulgore-1-12:weapon-tb2-staff` | outof.games verified; game unverified |
| 12 | main hand | Quarter Staff | Urtharo, Orgrimmar | unverified | `durotar-1-12:weapon-org2-staff` | outof.games verified; game unverified |
| 12.5 | main hand | Darkwood Staff | quest 408 The Family Crypt | unverified | `tirisfal-1-12:reward-408-staff` | outof.games verified; game unverified |
| 12.7 | main hand | Quarter Staff | Louis Warren, Undercity | unverified | `tirisfal-1-12:weapon-uc-staff` | outof.games verified; game unverified |
| 13 | main hand | Balanced Quarterstaff | quest 92880 Return to Valanaar | unverified | `zephras-isle:reward-92880-staff` | outof.games verified; game unverified |
| 15.1 | main hand | Gnarled Staff | Louis Warren, Undercity | unverified | `silverpine-11-15:weapon-uc15-staff` | outof.games verified; game unverified |
| 16.3 | main hand | Gnarled Staff | Ironzar, Ratchet | unverified | `barrens-12-20:weapon-ratchet16-staff` | outof.games verified; game unverified |
| 19.5 | main hand | Wind Rider Staff | quest 913 Cry of the Thunderhawk | unverified | `barrens-12-20:reward-913-staff` | outof.games verified; game unverified |
| 20.3 | main hand | Long Staff | Etu Ragetotem, Thunder Bluff | unverified | `horde-20-40-01-barrens-a:behind-20-staff` | outof.games verified; game unverified |
| 24.7 | main hand | Polished Walking Staff (optional) | quest 6544 Torek's Assault | unverified | `horde-20-40-02-barrens-b:reward-6544-staff` | outof.games verified; game unverified |
| 26 | main hand | Demolition Hammer | quest 893 Weapons of Choice | unverified | `horde-20-40-03-stonetalon-ashenvale-hillsbrad:reward-893-melee` | outof.games verified; game unverified |
| 30.6 | main hand | Battle Staff | Muragus, Orgrimmar | unverified | `horde-20-40-05-desolace:behind-30-staff` | outof.games verified; game unverified |
| 40.1 | main hand | War Staff | Muragus, Orgrimmar | unverified | `horde-40-60-01-riverglades-stv:behind-40-staff` | outof.games verified; game unverified |
| 42.6 | main hand | Tok'kar's Murloc Basher | quest 1427 Threat From the Sea | unverified | `horde-40-60-01-riverglades-stv:reward-1427-mace` | outof.games verified; game unverified |
| 51.5 | main hand | Rageroar's Best Club | quest 86777 Master Feardred | unverified | `horde-40-60-06-plaguelands:reward-86777-melee` | outof.games verified; game unverified |
| 58 | main hand | Staff of the Deeproar | quest 95107 Deeproar Down | unverified | `horde-40-60-09-wrapup:reward-95107-staff` | outof.games verified; game unverified |

### Mage

| Level | Slot | Item | Source | Cost | Step | Status |
|---|---|---|---|---|---|---|
| 4.2 | main hand | Elder's Cane | quest 757 Rite of Strength | unverified | `mulgore-1-12:reward-757-staff` | outof.games verified; game unverified |
| 5.4 | main hand | Walking Stick | Mahnott Roughwound, Bloodhoof | unverified | `mulgore-1-12:weapon-bh-staff` | outof.games verified; game unverified |
| 6 | main hand | Walking Stick | Oliver Dwor, Brill | unverified | `tirisfal-1-12:weapon-brill-staff` | outof.games verified; game unverified |
| 7 | main hand | Walking Stick | Uhgar, Razor Hill | unverified | `durotar-1-12:weapon-rh-staff` | outof.games verified; game unverified |
| 9 | main hand | Zephrali Greatstaff | Falfaan Halfwind, Valanaar | unverified | `zephras-isle:weapon-valanaar-staff` | outof.games verified; game unverified |
| 10.6 | main hand | Blemished Wooden Staff | quest 835 Securing the Lines | unverified | `durotar-1-12:reward-835-staff` | outof.games verified; game unverified |
| 11.7 | main hand | Quarter Staff | Jyn Stonehoof, Thunder Bluff | unverified | `mulgore-1-12:weapon-tb2-staff` | outof.games verified; game unverified |
| 12 | main hand | Quarter Staff | Urtharo, Orgrimmar | unverified | `durotar-1-12:weapon-org2-staff` | outof.games verified; game unverified |
| 12.5 | main hand | Darkwood Staff | quest 408 The Family Crypt | unverified | `tirisfal-1-12:reward-408-staff` | outof.games verified; game unverified |
| 13 | main hand | Balanced Quarterstaff | quest 92880 Return to Valanaar | unverified | `zephras-isle:reward-92880-staff` | outof.games verified; game unverified |
| 15.1 | wand | Smoldering Wand | Zane Bradford, Undercity | unverified | `silverpine-11-15:wand-uc-casters` | outof.games verified; game unverified |
| 16.2 | wand | Gloom Wand (detour) | Katis, Orgrimmar | unverified | `barrens-12-20:wand-detour-casters` | outof.games verified; game unverified |
| 19.5 | main hand | Wind Rider Staff | quest 913 Cry of the Thunderhawk | unverified | `barrens-12-20:reward-913-staff` | outof.games verified; game unverified |
| 22.2 | wand | Burning or Dusk Wand | Katis, Orgrimmar | unverified | `horde-20-40-02-barrens-b:wand-org-casters` | outof.games verified; game unverified |
| 24.7 | main hand | Polished Walking Staff (optional) | quest 6544 Torek's Assault | unverified | `horde-20-40-02-barrens-b:reward-6544-staff` | outof.games verified; game unverified |
| 27 | wand | Branding Rod | quest 873 Isha Awak | unverified | `horde-20-40-03-stonetalon-ashenvale-hillsbrad:reward-873-casters` | outof.games verified; game unverified |
| 30.6 | wand | Combustible or Pestilent Wand | Katis, Orgrimmar | unverified | `horde-20-40-05-desolace:behind-30-casters` | outof.games verified; game unverified |
| 32.9 | wand | Captain Rackmore's Tiller | quest 6161 Claim Rackmore's Treasure! | unverified | `horde-20-40-05-desolace:reward-6161-casters` | outof.games verified; game unverified |
| 37.7 | wand | Gnomish Zapper (optional) | quest 666 Sunken Treasure | unverified | `horde-20-40-06-stv-arathi:reward-666-casters` | outof.games verified; game unverified |
| 40.1 | wand | Pitchwood Wand | Katis, Orgrimmar | unverified | `horde-40-60-01-riverglades-stv:behind-40-casters` | outof.games verified; game unverified |
| 58 | main hand | Staff of the Deeproar | quest 95107 Deeproar Down | unverified | `horde-40-60-09-wrapup:reward-95107-staff` | outof.games verified; game unverified |

### Priest

| Level | Slot | Item | Source | Cost | Step | Status |
|---|---|---|---|---|---|---|
| 4.2 | main hand | Elder's Cane | quest 757 Rite of Strength | unverified | `mulgore-1-12:reward-757-staff` | outof.games verified; game unverified |
| 5.4 | main hand | Walking Stick | Mahnott Roughwound, Bloodhoof | unverified | `mulgore-1-12:weapon-bh-staff` | outof.games verified; game unverified |
| 6 | main hand | Walking Stick | Oliver Dwor, Brill | unverified | `tirisfal-1-12:weapon-brill-staff` | outof.games verified; game unverified |
| 7 | main hand | Walking Stick | Uhgar, Razor Hill | unverified | `durotar-1-12:weapon-rh-staff` | outof.games verified; game unverified |
| 9 | main hand | Zephrali Greatstaff | Falfaan Halfwind, Valanaar | unverified | `zephras-isle:weapon-valanaar-staff` | outof.games verified; game unverified |
| 10.6 | main hand | Blemished Wooden Staff | quest 835 Securing the Lines | unverified | `durotar-1-12:reward-835-staff` | outof.games verified; game unverified |
| 11.7 | main hand | Quarter Staff | Jyn Stonehoof, Thunder Bluff | unverified | `mulgore-1-12:weapon-tb2-staff` | outof.games verified; game unverified |
| 12 | main hand | Quarter Staff | Urtharo, Orgrimmar | unverified | `durotar-1-12:weapon-org2-staff` | outof.games verified; game unverified |
| 12.5 | main hand | Darkwood Staff | quest 408 The Family Crypt | unverified | `tirisfal-1-12:reward-408-staff` | outof.games verified; game unverified |
| 13 | main hand | Balanced Quarterstaff | quest 92880 Return to Valanaar | unverified | `zephras-isle:reward-92880-staff` | outof.games verified; game unverified |
| 15.1 | wand | Smoldering Wand | Zane Bradford, Undercity | unverified | `silverpine-11-15:wand-uc-casters` | outof.games verified; game unverified |
| 16.2 | wand | Gloom Wand (detour) | Katis, Orgrimmar | unverified | `barrens-12-20:wand-detour-casters` | outof.games verified; game unverified |
| 19.5 | main hand | Wind Rider Staff | quest 913 Cry of the Thunderhawk | unverified | `barrens-12-20:reward-913-staff` | outof.games verified; game unverified |
| 22.2 | wand | Burning or Dusk Wand | Katis, Orgrimmar | unverified | `horde-20-40-02-barrens-b:wand-org-casters` | outof.games verified; game unverified |
| 24.7 | main hand | Polished Walking Staff (optional) | quest 6544 Torek's Assault | unverified | `horde-20-40-02-barrens-b:reward-6544-staff` | outof.games verified; game unverified |
| 27 | wand | Branding Rod | quest 873 Isha Awak | unverified | `horde-20-40-03-stonetalon-ashenvale-hillsbrad:reward-873-casters` | outof.games verified; game unverified |
| 30.6 | wand | Combustible or Pestilent Wand | Katis, Orgrimmar | unverified | `horde-20-40-05-desolace:behind-30-casters` | outof.games verified; game unverified |
| 32.9 | wand | Captain Rackmore's Tiller | quest 6161 Claim Rackmore's Treasure! | unverified | `horde-20-40-05-desolace:reward-6161-casters` | outof.games verified; game unverified |
| 37.7 | wand | Gnomish Zapper (optional) | quest 666 Sunken Treasure | unverified | `horde-20-40-06-stv-arathi:reward-666-casters` | outof.games verified; game unverified |
| 40.1 | wand | Pitchwood Wand | Katis, Orgrimmar | unverified | `horde-40-60-01-riverglades-stv:behind-40-casters` | outof.games verified; game unverified |
| 58 | main hand | Staff of the Deeproar | quest 95107 Deeproar Down | unverified | `horde-40-60-09-wrapup:reward-95107-staff` | outof.games verified; game unverified |

### Warlock

| Level | Slot | Item | Source | Cost | Step | Status |
|---|---|---|---|---|---|---|
| 4.2 | main hand | Elder's Cane | quest 757 Rite of Strength | unverified | `mulgore-1-12:reward-757-staff` | outof.games verified; game unverified |
| 5.4 | main hand | Walking Stick | Mahnott Roughwound, Bloodhoof | unverified | `mulgore-1-12:weapon-bh-staff` | outof.games verified; game unverified |
| 6 | main hand | Walking Stick | Oliver Dwor, Brill | unverified | `tirisfal-1-12:weapon-brill-staff` | outof.games verified; game unverified |
| 7 | main hand | Walking Stick | Uhgar, Razor Hill | unverified | `durotar-1-12:weapon-rh-staff` | outof.games verified; game unverified |
| 9 | main hand | Zephrali Greatstaff | Falfaan Halfwind, Valanaar | unverified | `zephras-isle:weapon-valanaar-staff` | outof.games verified; game unverified |
| 10.6 | main hand | Blemished Wooden Staff | quest 835 Securing the Lines | unverified | `durotar-1-12:reward-835-staff` | outof.games verified; game unverified |
| 11.7 | main hand | Quarter Staff | Jyn Stonehoof, Thunder Bluff | unverified | `mulgore-1-12:weapon-tb2-staff` | outof.games verified; game unverified |
| 12 | main hand | Quarter Staff | Urtharo, Orgrimmar | unverified | `durotar-1-12:weapon-org2-staff` | outof.games verified; game unverified |
| 12.5 | main hand | Darkwood Staff | quest 408 The Family Crypt | unverified | `tirisfal-1-12:reward-408-staff` | outof.games verified; game unverified |
| 13 | main hand | Balanced Quarterstaff | quest 92880 Return to Valanaar | unverified | `zephras-isle:reward-92880-staff` | outof.games verified; game unverified |
| 15.1 | wand | Smoldering Wand | Zane Bradford, Undercity | unverified | `silverpine-11-15:wand-uc-casters` | outof.games verified; game unverified |
| 16.2 | wand | Gloom Wand (detour) | Katis, Orgrimmar | unverified | `barrens-12-20:wand-detour-casters` | outof.games verified; game unverified |
| 19.5 | main hand | Wind Rider Staff | quest 913 Cry of the Thunderhawk | unverified | `barrens-12-20:reward-913-staff` | outof.games verified; game unverified |
| 22.2 | wand | Burning or Dusk Wand | Katis, Orgrimmar | unverified | `horde-20-40-02-barrens-b:wand-org-casters` | outof.games verified; game unverified |
| 24.7 | main hand | Polished Walking Staff (optional) | quest 6544 Torek's Assault | unverified | `horde-20-40-02-barrens-b:reward-6544-staff` | outof.games verified; game unverified |
| 27 | wand | Branding Rod | quest 873 Isha Awak | unverified | `horde-20-40-03-stonetalon-ashenvale-hillsbrad:reward-873-casters` | outof.games verified; game unverified |
| 30.6 | wand | Combustible or Pestilent Wand | Katis, Orgrimmar | unverified | `horde-20-40-05-desolace:behind-30-casters` | outof.games verified; game unverified |
| 32.9 | wand | Captain Rackmore's Tiller | quest 6161 Claim Rackmore's Treasure! | unverified | `horde-20-40-05-desolace:reward-6161-casters` | outof.games verified; game unverified |
| 37.7 | wand | Gnomish Zapper (optional) | quest 666 Sunken Treasure | unverified | `horde-20-40-06-stv-arathi:reward-666-casters` | outof.games verified; game unverified |
| 40.1 | wand | Pitchwood Wand | Katis, Orgrimmar | unverified | `horde-40-60-01-riverglades-stv:behind-40-casters` | outof.games verified; game unverified |
| 58 | main hand | Staff of the Deeproar | quest 95107 Deeproar Down | unverified | `horde-40-60-09-wrapup:reward-95107-staff` | outof.games verified; game unverified |

## Play-tested packs: what was added

The user approved these edits in chat for this change. Only new steps were added; no existing step, `pack.json` or
status changed. The next playtest of each pack should walk them.

- **durotar-1-12:**
  - `weapon-rh-paladin`: Wooden Mallet, Uhgar.
  - `weapon-rh-staff`: Walking Stick, Uhgar.
  - `reward-835-staff`, `reward-835-hunter`, `reward-835-melee`: Securing the Lines picks.
  - `weapon-org2-staff`, `weapon-org2-paladin`: Quarter Staff and Giant Mace, Urtharo.
- **zephras-isle:**
  - `weapon-valanaar-melee`, `weapon-valanaar-staff`, `weapon-valanaar-rogue`: Falfaan Halfwind's Zephrali weapons.
    The price is unknown.
  - `weapon-valanaar-hunter`: Fine Shortbow, Railee Thriceforged.
  - `reward-92703-melee`, `reward-92880-staff`, `reward-92880-melee`, `reward-92646-melee`: reward picks. The route's
    default picks (Roofing Hammer, the dagger, the belt) are unchanged for everyone else.

## Excluded (not solo, or not Horde)

- Elite, dungeon or group:
  - 99 Arugal's Folly (Cinder Wand, Logsplitter);
  - 6284 Arachnophobia; 5088 Arikara; 452; 550;
  - 1740 Orb of Soran'ruk (Blackfathom Deeps);
  - 608, which is likely not solo;
  - elite-tagged route quests 94768, 7847, 7850, 3463, 91685, 92959 and 96558;
  - Hyjal elites: Flags 91794, Yashiro 96983, Head Scratcher, and the 96322 chain;
  - Ruby-Adorned Blade (Scarlet Monastery).
- Not a weapon, or no item: 99156 Riptear and 98424 give no item, and 1391 gives no Cragwood Maul.
- The report's Sleeping Bag and "Old Toolbox" chain runs through Alliance zones (Westfall, Loch Modan) at 30+. It is
  not a gear step.
- Servomechanic Sledgehammer (666) needs Engineering 100.

## Solo candidates not in the route yet

These look solo and would give a weapon, but their quests are not in the route. Adding them is a route change, so it
waits for a route rework:

- 93045 Test Your Theory (Gelkis chain, Desolace).
- 93128 Khan Jehn (Abandoned Ferocity). Its elite status is unverified.
- 96060 Tempered Expectations.
- 5943 Gizelton Caravan escort.
- 91531 Revenge Exacted (Belgrom's Hammer).
- 863 The Escape: Flaring Baton, a wand with 13.7 DPS, at about 16 in the Barrens. This is the best caster option before
  Orgrimmar.
- 480 The Weaver.
- 567 Dangerous!

## Unverified or left out

- Buy prices of every vendor item. outof.games shows sell prices only.
- Falfaan Halfwind's price and currency.
- The skills each weapon master teaches, and their prices (Classic values).
- The starting weapon skills of every race and class except the Orc Warrior.
- Whether Lizzarik's greens and Ott's greens are limited supply, and whether Lizzarik wanders (Classic). Both are
  check in game.
- Garen Largo, Undercity: questie says Paladin trainer, outof.games says Warrior trainer. Check in game.
- Demolition Hammer: outof.games shows speed 2.30; Classic is 3.6. Its DPS of 17.6 is from outof.games.
- Novice's Practice Wand: its required level.
- Horde name of the free 12-slot bag (Old Toolbox or Sturdy Lunchbox).
- Rogue poison vendors in Forever.
- Lesser Healing Potion and higher potion tiers beyond the vendor lists above.

## Report claims that were wrong

- Lesser Magic Wand is learned at Enchanting 75, not 10.
- Thunder Bluff has no wand vendor.
- Shoma sells no staves.
- The coordinates given for Ansekhwa, Archibald and Sayoc were off.
- Mirelle and Iallion sell no weapons.
- Crank Fizzlebub is not a vendor.
- Blizrik is in Gadgetzan.
- Jaquilina is in north Stranglethorn, not Booty Bay.
- Camp Taurajo, Sun Rock and Cenarion Hold have no weapon vendors.
- 98424 gives no item.
- Hunter ammo is sold at the Crossroads at 10; no trip to Booty Bay is needed.
- Orgrimmar has no Paladin trainer. The Paladin trainers are Aramis Hammerhand (Deathknell), Shari Stilwell (Brill),
  Hilda the Breaker (Tirisfal) and Alodan the Hopeful (Thunder Bluff).

## In-game test list (one class per bracket)

1. Tauren Druid or Shaman, Mulgore to the Barrens: Mahnott, Jyn, the Ansekhwa tick, the Quarter Staff at 11, Lizzarik
   at 13, Ironzar at 16, and the behind-12 check.
2. Undead Mage, Tirisfal to Silverpine: the Brill staff, the Family Crypt pick, the Smoldering Wand at 15, then the
   Barrens wand detour.
3. Troll Hunter, 20 to 40: Kuna at 20, Cliffrunner's Aim, Razor ammo at Freewind, BKP 42 at 31, the Matriarch Quiver.
4. Undead Paladin or Rogue, 40 to 60: behind-40, the Rondel at Kargath, the Tok'kar picks, Rageroar's Club, and the
   Reforged Spear (Polearms at Archibald).
