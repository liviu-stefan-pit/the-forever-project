# Barrens 12-20 route rework: plan (research pass, 2026-11-30)

**Status: not play-tested.** Everything comes from `content/` (QuestieDB; tpf-db has nothing for this zone yet) and the XP sim.

> **This branch does not build alone.** It takes ten quests over from the 20-30 packs, and `npm run data` rejects a quest that two packs turn in. Merge it together with (or after) the shared 20-30 branch that drops them. It also needs the one-line build fix in §6.

## 1. What changed

- **165 one-NPC steps became 51**: town stops, field trips, and a few race, dungeon and optional lines. Six segments instead of five.
- **Three entries, one line.** `117` at the top says where to start. Segments 01-02 are for 12-14 only and carry "skip once you are level 14"; everyone meets at Town stop 5 (`009` / `012`).
- **A later entry needs nothing from the early trips.** Plainstrider Menace, The Zhevra and Raptor Thieves gate the rest, so `009` repeats their pickups for entries B and C. Their only tracked turn-ins are in `018` and `012`, because the build allows one turn-in step per quest: in `009`, handing in Plainstrider Menace is a text line. Samophlange, Miner's Fortune and Raptor Horns are taken only at the second Ratchet stop, after the meeting point.
- **Order by mob level:** west Razormane 10-12, east Razormane 12-13, pirates 12-14 then Longshore 16, Pools and Kolkar 12-16, Dry Hills 14-17, raptor nests 16-18, Lushwater 15-19, quilboar 16-20, Serena 20, Sludge Fen 13-18, Ishamuhale 19, Stormsnouts 18-20. End: Camp Taurajo at 20.
- **One 45k grind became eleven small top-offs**, each a kill target at a camp the trip already visits, 40 kills at most.

## 2. Quests

**Moved here from `horde-20-40-01/02` (agreed with the parent session):** 851 Verog, 852 Hezrul, 876 Serena, 878 Tribes at War, 5052 Blood Shards, 899 Consumed by Hatred, 4921 Lost in Battle, 95774 Her Name Is Olgra, 907 Enraged Thunder Lizards, 913 Cry of the Thunderhawk. Surviving ids: `horde-20-40:complete-852`, `complete-878`, `turnin-899`, `complete-876`, `turnin-913`.

**New:** 853 Apothecary Zamah (with the Thunder Bluff flight path), 6361-6364 Ride to Thunder Bluff (Tauren, 1,890 XP), 6365 / 6384-6386 Ride to Orgrimmar (Orc and Troll, 1,890 XP). Both rides are race-locked in the data and share the level 16 training flight.

**Cut:**

| Quest | Why |
|---|---|
| 97003 Chol'aruk, 92706 Bruuz, 97250 Wrongly Blamed, 4021 Counterattack! | elites (Krom'zar is a level 20 elite) or Alliance at 22-23 |
| 95495 / 95621 / 95508 Hermit Tanner chain | Alliance soldiers 18-19. Optional line, 2,485 XP |
| 863 The Escape | escort. Optional line, 1,700 XP |
| 1486 Deviate Hides | elites; now shown only with dungeons on |
| 924 The Demon Seed | timed walk from Far Watch Post to the altar and back, 1,250 XP |
| 3921-3924 Samophlange, later parts | back to the Fen, then Orgrimmar twice |
| 3301 Mura Runetotem | Silverpine |
| 854 Journey to the Crossroads | exclusive with Plainstrider Menace in the data |
| 866 Root Samples | needs Herbalism: optional line |

Optional lines have no quest actions, so the sim does not count them.

## 3. Sim levels (one character, no optional steps, one kill per drop)

| Stop, level on arrival | A (12.1) | B (14.0) | C (15.2) |
|---|---|---|---|
| 1 / 2 Crossroads | 12.1 / 12.4 | - | - |
| 3 / 4 Ratchet | 13.1 / 13.6 | - | - |
| 5 Crossroads (`012`) | 14.2 | 14.3 | 15.5 |
| 6 Crossroads | 15.2 | 15.2 | 16.1 |
| 7 Crossroads | 16.0 | 16.0 | 16.6 |
| 8 Ratchet | 16.2 | 16.2 | 16.7 |
| 9 Crossroads | 16.5 | 16.5 | 16.8 |
| 10 Camp Taurajo | 17.3 | 17.3 | 17.4 |
| 11 Taurajo / Crossroads | 18.25 | 18.25 | 18.25 |
| 12 Ratchet | 19.0 | 19.0 | 19.0 |
| 13 Crossroads | 19.3 | 19.3 | 19.3 |
| 14 Camp Taurajo | 19.4 | 19.4 | 19.4 |
| End | 20 | 20 | 20 |

**Top-off XP, all eleven together:** A 32.4k (Orc, Tauren) to 36.8k (a race with no ride chain, arriving at exactly 12.0), B 28.7k, C 12.1k. The last one before 20 is 4.4k (about 35 kills). The sim pays one kill per drop and nothing for kills on the road, so real gaps are smaller; one exception: it counts the Tribes at War kills and the 60 tusks separately, although the same 30 mobs serve both (about 4k too high).

The site's own sim counts every race's ride chain, so its levels are a little higher.

**Where quests run out:** without any top-off, entry A would end near 18.3. No safe Barrens quest is left to take.

## 4. Spikes

`audit:spikes -- barrens-12-20`: **0**. The audit reads kill objectives only, so item and named mobs were checked by hand: Kreenig 15 at 13, Longshore 16 at 14, Barak 16 at 14.4, Verog 18 at 16.5, Hezrul 19 at 17.15, Geomancers 19-20 at 18.25, Serena 20 at 18.25+, Lugwizzle 18 and Ishamuhale 19 at about 19. Nothing on the line is above +2. Level 18 elites in the western Razormane camp and Chol'aruk in the eastern one are named as "keep away".

Buffers thinner than a quarter level: Kreenig (exactly 13), Longshore (exactly 14). Both are the last kill of their trip and named as such.

## 5. Checks

Run with the ten quests removed from packs 01/02 and the fix from §6 applied, both locally and not committed:

| Check | Result |
|---|---|
| `npm run data`, `tsc`, `npm test` | pass (764 tests) |
| `xp:gate` | 73/73 |
| `audit:spikes` | 0 |
| integrity errors | **313** (308 before): see below |

The 5 extra: +3 for 1358 (Sample for Helbrim), gone with the Silverpine branch (checked: 310); +3 "accepted too early" in later packs, which lost those quests' XP and now belong to the 20-30 rewrite; -1 because 854 is gone. Not zero until the branches are merged.

## 6. Hand-over notes

- **Build fix needed** (`web/scripts/build-data.ts`, `isDungeonPack`): it counts dungeon steps spliced into a pack. With 51 own steps and 77 spliced ones the Barrens is filed as a dungeon guide and the sim fails with "missing guide pack". Count only own steps: `const own = steps.filter((s) => !/\+(?:dungeons|prep):/.test(s.id));`. The patch is in the shared notes folder (`build-data-isDungeonPack.patch`). Outside this pack's folder, so not committed here.
- **To the 20-30 pack, done here:** 875, 882, 876 (opens 1060), 913 (opens 874), 5052 (opens 879). Taken but nothing left open: the quest log is empty at the end. The player stands in Camp Taurajo at 20, hearth at the Crossroads, flight paths Crossroads, Ratchet, Camp Taurajo.
- `horde-20-40:…` ids now live in this pack: `complete-852`, `complete-878`, `turnin-899`, `complete-876`, `turnin-913`. The 20-30 pack must not keep steps with those ids.
- **Candidates to move here later** (Stonetalon, not taken): 6548 Avenge My Village (mobs 14-15) and 6629 Grundig Darkcloud (15-18), 2,700 XP, from Makaba at 35.2, 27.8, west of the Crossroads. With them the last top-offs could go. 1062 Goblin Invaders (18-19) starts beside her.
- **Ashenvale:** 6541 / 6543 (Report to Kadrak, Warsong Reports, 1,945 XP): Kadrak (48.1, 5.4) is close to the Sludge Fen trip.
- **Breadcrumbs:** 840 and 809 (Durotar) are handed in at Far Watch Post. The tracked step is Orc / Troll only, and other races get the same stop as a text line (`far-watch-others`), because the integrity check knows no other Durotar line. Report to Kadrak stays with 20-30. 860 and 886 are handed in by Mulgore.
- **Dungeon anchors kept:** `033`, `061`, `100`, `125`, `134`, `135`, `3281-turnin`, `grind-to-20`. Ragefire (`061`) now comes at about 18.8 instead of 15, Ruins of Lordaeron (`100`) at 16: re-estimate them in the plan.
- `web/src/lib/routeChains.ts` still says the pack ends grinding "south of Camp Taurajo"; the Stormsnouts are north of it.
- Class quests (Warrior 1498-1503, Shaman Call of Fire and Water) are still not in the pack.

## 7. Research texts

Adopted, confirmed in our data: pick up whole hubs before leaving; leave Kreenig, harpy and Kolkar leaders until the level fits; skip Northwatch; Camp Taurajo as the place for 18-20; Ride to Thunder Bluff with the first city flight.

Rejected: The Guns of Northwatch and the escorts; Stonetalon at 18 (20-30's ground); running Centaur Bracers at 16-18 (mobs 12-14 would be nearly grey). Drop rates cannot be checked here, so no decision depends on them.

## 8. Please check in the playtest

- How close the level 18 elites stand to the Water Seekers and Thornweavers, and whether the crates can be reached at 12.
- Drop rates of hooves, raptor heads, talons, rings and tusks.
- Does the Blood Shard drop before its quest is taken? `turnin-899` has a fallback line.
- Verog and Echeyakee: what makes them appear.
- Where Chen's Empty Keg spawns, and Vrang: the data has him at 43.8, 12.2 and at 41.9, 11.3.
- Hezrul at 17.15 and Serena at 18.25: soloable for every class?

## 9. Solo pass from the Durotar playtest (2026-12-06)

- **Weapon check on Crossroads stop 1**, for the Durotar and Mulgore starts, one step per class right after Sergra
  (`weapon-xr-warrior`, `weapon-xr-rogue`, `weapon-xr-shaman`): Nargal Deatheye (51.2, 29.2) sells the Tabar, Jambiya
  and Mace. The Durotar playtest warrior reached 12 without ever upgrading a weapon and fought slowly all the way; see
  `durotar-plan.md` §8 and §9.
- **Elite pass over segments 01-02:** nothing to change. `audit:spikes` reports 0. By hand: every elite there
  (Flesheaters 18, Chol'aruk 20) already has a "leave it" line, and the named mobs (Kreenig 15, Baron Longshore 16) sit
  behind +2 gates.
- The arrival step `117` is unchanged: Durotar still ends at the bridge at 12.25 with Conscript of the Horde and
  Ak'Zeloth. Hidden Enemies was never in its carry list.
- Not checked yet: the rest of the pack for solo play. The playtest character is at the Crossroads and plays it next.

## Gear steps (2026-12-06)

Class-filtered weapon, wand, weapon-skill, reward, ammo and potion steps from `research/gear/horde-gear-plan.md`. All are `verified: false`: check on the next playtest that each vendor sells the item, the price, and that the pick is offered.

- `barrens-12-20:behind-12-melee` (~12.3, Warrior, Paladin)
- `barrens-12-20:behind-12-staff` (~12.3, Druid, Shaman)
- `barrens-12-20:behind-12-rogue` (~12.3, Rogue)
- `barrens-12-20:behind-12-hunter` (~12.3, Hunter)
- `barrens-12-20:weapon-ratchet-melee` (~13.3, Warrior, Paladin)
- `barrens-12-20:potions-ratchet` (~13.3, everyone)
- `barrens-12-20:reward-855-melee` (~15.2, Warrior, Paladin, Shaman, Druid)
- `barrens-12-20:reward-855-hunter` (~15.2, Hunter)
- `barrens-12-20:weapon-xr16-hunter` (~16.2, Hunter)
- `barrens-12-20:wand-detour-casters` (~16.2, Mage, Priest, Warlock)
- `barrens-12-20:weapon-ratchet16-melee` (~16.3, Warrior, Paladin)
- `barrens-12-20:weapon-ratchet16-staff` (~16.3, Druid, Shaman)
- `barrens-12-20:weapon-ratchet16-rogue` (~16.3, Rogue)
- `barrens-12-20:reward-902-shield` (~19.3, Shaman, Paladin)
- `barrens-12-20:reward-876-axe` (~19.4, Warrior, Hunter, Shaman)
- `barrens-12-20:reward-876-rogue` (~19.4, Rogue)
- `barrens-12-20:reward-876-paladin` (~19.4, Paladin)
- `barrens-12-20:reward-913-staff` (~19.8, Druid, Shaman, Mage, Priest, Warlock)
