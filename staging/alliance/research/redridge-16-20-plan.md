# redridge-16-20: plan note (rewrite, 1 December 2026)

**Status: not play-tested.** Every id, NPC and coordinate below comes from `content/questie-db-alliance`. The levels come from the
builder's **classless** worst-case walk: no rested XP, no food, dungeons off, optional steps left out. This is the
shared guide in `research/ROUTE_PLAN.md`. All four starts meet in Stormwind at 16, and the guide ends in Lakeshire at 20.
`--check` shows **0 problems**. Every start leaves at 20.

## 1. What changed

- The old `redridge-17-20` was a balanced/speedrun pack that started at 17. It is now one route: `starts` lists all four,
  and `after` is keyed by start. The guide has 55 steps in 9 segments, mostly `group` town stops and field trips.
- **Arrival steps.** There are four, all on the Stormwind map, and they match the final hand-overs:

  | Start | Arrives by | Level | Hearthstone | Flight paths | Carries |
  |---|---|---|---|---|---|
  | Elwynn | flight from Sentinel Hill, Baros Alexston (57.7, 47.9) | 16.0 | Sentinel Hill | Stormwind, Sentinel Hill | 65, optional 79008 |
  | Zephras | same as Elwynn | ~16.35 | Sentinel Hill | Stormwind, Sentinel Hill | 65, optional 79008 |
  | Dun Morogh | Deeprun Tram, Furen Longbeard (64.6, 37.2) | ~16.2 | Thelsamar | Ironforge, Thelsamar, Stormwind | Priest 5639, Warlock 1715 |
  | Teldrassil | Auberdine ship, Baros Alexston | ~16.5 | Auberdine | Rut'theran, Auberdine, Stormwind | nothing |

  Loch Modan hands in 1338 and 2041 itself. Darkshore hands in 97914 itself. Westfall hands in 399 itself.
- **Town stop 1, Stormwind:**
  - Training.
  - New Forever quests for everyone: 97234, 97237, 97220 and 97222 (2,160 XP).
  - Deadmines pickups as dungeon lines: 168, 167 and 2040. Westfall starts also get 92749 → 92752 (from the Westfall hand-over).
  - Rogue 2281.
  - Dun Morogh only: Priest 5639, and Warlock 1715 → 1688.
- **Redridge:**
  - On the road east, Dun Morogh warlocks kill Surena Caledon (1688).
  - Then Guard Parker, the Lakeshire bridge (Lakeshire flight path) and Lakeshire (hearthstone).
  - Westfall starts hand 65 to Wiley.
  - The old order follows: the southwest gnolls, Lake Everstill, the Stormwind errand (120/121, 118/119, Deadmines run
    and turn-ins, Warlock 1689), the northern gnolls, and Alther's Mill with the Blackrock camps.
  - Town stop 12 in Lakeshire takes the turn-ins.
- **New: a Duskwood detour at 19.4-19.9.**
  - Darkshire (flight path, 163, 164, 96139).
  - Watcher Dodds (245).
  - The pygmy spiders.
  - Jitters (T 163, A 5) and the Raven Hill tome.
  - Sven (T 164).
  - Lars (226 and the wolves).
  - Back to Dodds, then Darkshire (T 5, T 96139).
  - Fly to Lakeshire.
- **End:**
  - Rogue turn-ins (2282, 2358).
  - A small top-off to 20.
  - Warrior 1699.
  - Town stop 15, Lakeshire: the innkeeper (the hearthstone is already set there) and training.
- **Hand-over:** the guide carries nothing out except the optional 79008 (sleeping-bag start, for Westfall starts) and
  Warrior 1699. 145 is not carried.
- **Cut:**

  | Quest | Why |
  |---|---|
  | 116 | Its drinks are sold in four zones, including Duskwood. |
  | 143-146 | 145 needs 144, and 144 needs a Westfall round trip. |
  | 34 | |
  | 150 | Needs level 20. |
  | 115, 19 | Named in a tip. |
  | 126 | |
  | Level 22-26 Redridge quests | |
  | Mage 1920 chain | No coffer spawn in the data, and it sends you to Loch Modan. |
  | 93/240 | The spider legs mean a second trip west. |
  | Sven's level-20 follow-ups | Need level 20. |

## 2. How to fill 18-20: the three options compared

The Redridge and Stormwind quests take a character from 16.0 to only **~19.4**, and that already includes four
top-offs. Without top-offs, the quests end at ~18.0.

| Option | Quest XP | Kill XP | Time (estimate) | XP/min | Spikes | Verdict |
|---|---|---|---|---|---|---|
| Top-off kills at Redridge camps (mobs 18-21 at 18-19) | - | ~145 per kill | ~1 kill per minute with rest | ~150-200 | none | baseline |
| **Duskwood west loop** (163, 5, 164, 96139, 245, 226) | 5.6k | ~3.9k (28 kills) | ~40 min from Lakeshire, flight back | **~240** | spiders 18-19, wolves 19-21 | **taken** |
| Westfall second visit (Sander's chain 136-140, Harvesters 92910/92911, 152 coast, Defias chain 132-142 for 65 holders, 143/144) | ~7k, plus ~3k for Westfall starts | almost nothing: golems and murlocs 9-18 are grey or green at 18 | ~35-45 min plus the trip (Dun Morogh and Teldrassil starts have no Sentinel Hill flight path) | ~170-190 | none, but grey | rejected: no better than kills. The chains start from drops and run along the whole coast |
| Loch Modan dam (250 → 199 → 161 … 283, 255) | ~7.5k | ogres 18-20 | tram + Thelsamar flight. Only Dun Morogh starts have that flight path | ~200 for them, much less for the others | Chok'sul 22 | rejected: travel |

**Westfall quest ids this guide uses: none.** The only Westfall ids it touches are the Forever Deadmines chain
92749/92752/92753/92819, as dungeon lines for the Westfall starts, which the Westfall hand-over passed to this guide.
`westfall-12-16` must not turn those in, nor 168/167/2040/65.

The Duskwood detour takes Duskwood's starter quests from the 20-30 line. That line's Duskwood visit would start at
Night Watch / Sven's Revenge (req 20) and still has 93/240 left.

## 3. Sim levels (classless, Elwynn start entering at 16.0)

| Stop | Level on leaving |
|---|---|
| Town stop 1, Stormwind | 16.14 |
| Lakeshire stops 2-4, T 65 | 16.24 |
| Southwest gnolls, with top-off | 16.78 |
| Town stop 6 | 16.97 |
| Lake Everstill, with top-off | 17.53 |
| Town stop 7 | 17.80 |
| Stormwind errand, Goldshire, stop 10 | 17.90 |
| Northern gnolls, with top-off | 18.43 |
| Town stop 11 | 18.57 |
| Alther's Mill and Blackrock, with top-off | 19.13 |
| Town stop 12 | 19.44 |
| Western Duskwood | 19.84 |
| Darkshire | 19.93 |
| Top-off to 20 | 20.00 |

Starts that enter higher overshoot a little: Teldrassil leaves at 20 +24%, Zephras at +17%, Dun Morogh at +2%.

**Top-offs:**

| Camp | Kills | XP | Target |
|---|---|---|---|
| Mongrels/poachers | 38 | 4.8k | 16.8 |
| Murloc Flesheaters | 40 | 5.4k | 17.5 |
| Brutes/mystics | 40 | 5.4k | 18.4 |
| Blackrock Outrunners | 37 | 5.5k | 19.1 |
| Brutes, to 20 | ~12 | ~1.5k | 20.0 |

That is **~22.6k XP and ~167 kills** in total, down from 34.5k and 257. Each top-off is ≤40 kills in the classless
walk. A class walk that enters at 17 can show 44 for the first one (Night Elf druid), because the top-offs are flat XP
amounts sized for a 16.0 entry.

**The ≤12k target is not met.** Every remaining quest in Redridge, Duskwood and Elwynn is either level 22+ mobs, an
elite, needs level 20, or is the drop/coast travel rejected above. The worst-case walk counts no kills on the road and
no rested XP or food, and the Barrens' entry A carries 32-37k of top-offs. The remaining way to cut more is the Deadmines
(dungeons on: 168/167/2040 alone are 4.45k of quest XP).

## 4. Spikes

| Fight | Your level when you get there |
|---|---|
| Mongrels/poachers 15-17 | 16.2 |
| Goretusks 16, murlocs 16-19 | ~17 |
| Condors 18-19 | ~17.3 |
| Brutes/mystics 17-19 (stay off the Bashers 19-20) | 17.9 |
| Greater Tarantulas 18-20 | 18.6 |
| Outrunners/Grunts 19-21 | ~18.8 |
| Pygmy spiders 18-19 | 19.4 |
| Wolves 19-21 (226 needs 19) | ~19.6 |

- The axes for Blackrock Menace are taken from Outrunners and Grunts, so the Renegades (21-22) are avoided.
- **Dro'zem the Blasphemous (23)** patrols the mill road and the south-east camp. A tip says to keep away from him.

## 5. Builder notes

- `xp <level> <mob> <extra>` adds a flat amount once the level is reached. Fractional targets like "until 16.8" are
  therefore hand-sized for a 16.0 entry, and later entries overshoot. A fractional level (`xp 16.8 423`) would fix this.
- A `trainer` step without an NPC has no goto. The last town stop uses the innkeeper as its goto entry.

## 6. Unverified, check in game

- Stormwind Harbor ship and dock.
- Town stop 1 crosses the city twice (Roy Lewells at 38.8, 62.4; Philmor at 30.5, 28.8).
- Deadmines quest XP in Forever (dungeon-quest bonus halved on 1 October, reported only). 92753 has no XP in the data.
- Dro'zem's patrol.
- Lucius's Lockbox (47.0, 44.7) and the drop rate of the Horns of Nez'ra.
- 1699 has no objectives in the data.
- The Darkshire → Lakeshire flight.
- The walking time of the Duskwood loop, especially the Lars back-and-forth.
