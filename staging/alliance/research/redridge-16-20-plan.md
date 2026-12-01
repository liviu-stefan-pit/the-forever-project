# redridge-16-20: plan note (rewrite, 1 December 2026)

**Status: not play-tested.** The ids, NPCs and coordinates come from `content/questie-db-alliance`. Levels come from the
builder's worst-case walk (no rested XP, no food, dungeons off, no optional steps). This is the shared guide of
`research/ROUTE_PLAN.md`: all four starts meet in Stormwind at 16, and the guide ends in Lakeshire at 20.

## 1. What changed

- The pack was `redridge-17-20`, a balanced/speedrun pack that entered at 17. It is now one route, `starts` = all four, with
  `after` keyed by start. 54 one-NPC steps became 43 steps, mostly `group` town stops and field trips (13 town stops).
- **Four arrival steps** open the guide, all on the Stormwind map. They were written from the corridors' `handover` objects:
  - Elwynn and Zephras Isle (each its own step, same text) come by the flight Sentinel Hill → Stormwind, at Baros Alexston.
  - Dun Morogh comes by the Deeprun Tram, at Furen Longbeard.
  - Teldrassil comes by the Auberdine ship, at Baros Alexston.
- **Town stop 1, Stormwind** offers training and the Forever city quests 97234 Reading Room, 97237 Shelf Picked,
  97220 Philmor's Favor and 97222 Gatehouse Goods (2,160 XP). It is followed by:
  - Deadmines pickups 168, 167 and 2040 as `dungeon` pickup lines.
  - Rogue 2281.
  - Dun Morogh carry-ins: Priest 5639 (T), and Warlock 1715 (T) plus 1688 (A).
  - The Stormwind flight path step was removed: every corridor now takes `fp 352` on its last Stormwind stop.
- The road east has Warlock 1688 Surena Caledon (Elwynn 71, 81, Dun Morogh start only). The guide then goes Guard
  Parker → Lakeshire bridge (Lakeshire flight path) → Lakeshire (home), and the order of the old pack is kept from there:
  - southwest gnolls
  - Lake Everstill
  - the Stormwind errand (120/121, 118/119)
  - the northern gnolls
  - Alther's Mill and the Blackrock camps
- **The Deadmines** is a dungeon line on the Stormwind errand (~17.8). The run collects 168, 167 and 2040, and the
  turn-ins are in Stormwind on the same visit. The Warlock 1688 → 1689 (voidwalker) hand-ins are on the same visit.
- **The end is two Lakeshire stops.**
  - Town stop 12: turn-ins at ~19.8.
  - A gnoll top-off to 20.
  - Warrior 1699 (req 20, carried).
  - Town stop 13: the innkeeper (hearth already set) and training.
- **Added:** T 65 for the Elwynn and Zephras starts (carried by the Westfall line), 98386/98387/20 accepts moved to
  stop 5 (they need 18), Rogue 2282/2358, Warrior 1699.
- **Cut:**

| Quest | Why |
|---|---|
| 116 Dry Times | The four drinks are sold in Westfall (239), Stormwind (277), **Duskwood** (274) and Goldshire (465). That is a four-zone shopping trip for 1,050 XP. |
| 145/146 Messenger to Darkshire | **Not possible as planned**: 145 needs 144, which needs the Westfall round trip 143 (Gryan). That is 735 XP for about 15 minutes. Left to the 20-30 line. |
| 143/144 Messenger to Westfall | as above |
| 34 Bellygrub | level 24 boar |
| 150 Murloc Poachers | req 20, and the murlocs are on the far side of the lake. It goes to the next Redridge visit. |
| 115 Shadow Magic, 19 Tharil'zun | Shadowcasters 22-23, and Tharil'zun is an elite. Named in a tip for the next visit. |
| 126 Howling in the Hills | Yowler 25 |
| 91, 178, 95999, 128, 219, 248, 169, 180 | mobs 22-26 or elites: the 20-30 line's Redridge visit |
| 92749 A Dynamite Plan (Westfall hand-over note) | needs 10 Rough Dynamite (crafted or bought). Not offered. |
| Mage 1920-1941 | 1920's coffers have no spawn in our data, and 1921 sends you to Loch Modan. Not offered. |

- Carry out: 79008 (Elwynn and Zephras, optional sleeping-bag start) and 1699 (Warriors). 93963 is no longer carried
  (the Zephras plan skips it).

## 2. Sim levels (classless walk from 16.0)

| Stop | Level on leaving |
|---|---|
| Town stop 1, Stormwind | 16.14 |
| Lakeshire stops 2-4 | 16.15 |
| Southwest field trip (+ top-off) | 16.70 |
| Town stop 6, Lakeshire | 16.88 |
| Lake Everstill (+ top-off) | 17.45 |
| Town stop 7, Lakeshire | 17.73 |
| Stormwind errand, Goldshire, stop 10 | 17.83 |
| Northern gnolls (+ top-off) | 18.36 |
| Town stop 11 | 18.50 |
| Alther's Mill and Blackrock (+ 3 top-offs) | 19.50 |
| Town stop 12 | 19.82 |
| Gnoll top-off | 20.00 |
| End (Town stop 13) | 20.0 |

`--check` with the corridors' current plans: every start exits at 20 (Elwynn +0%, Dun Morogh +6%, Teldrassil +15%,
Zephras +0%). Zephras currently enters at 15 because `westfall-12-16` walks the Skyborne below 16; that belongs to the
Westfall pack.

**Where quests run out:** the Redridge quests at 15-21 plus the Stormwind quests take a character from 16.0 to only
**18.0**. That leaves about 41k XP at 18-20. Every remaining Redridge quest has mobs of 22+ or is an elite.

**Top-offs (seven, each at a camp the trip already visits):**

| Where | Target | Kills |
|---|---|---|
| Mongrels/poachers | 16.7 | ~38 |
| Flesheaters | 17.4 | ~40 |
| Brutes/mystics | 18.3 | ~40 |
| Greater Tarantulas | 18.9 | ~40 |
| Whelps | 19.2 | ~30 |
| Blackrock Outrunners | 19.5 | ~40 |
| Brutes, to 20 | 20.0 | ~30 |

That is about 34.5k XP, close to the Barrens' entry A (32-37k across eleven top-offs). The sim counts no kills on the
road, no rested XP and no food, so the real gap is smaller.

Ways to shrink it (owner decision, outside this pack):
- An early Darkshire dip at 18.5-19, about 12k with kills: 5 → 93 → 240, 245, 226, 96139. It would take Duskwood's
  starter quests from the 20-30 line.
- Accept leaving the guide at ~19.5 and let the 20-30 Redridge visit start there.

## 3. Spikes

| Fight | Level when you get there |
|---|---|
| Mongrels/poachers 15-17, thrashers 14 | 16.2 |
| Tarantulas 15-16 | 16.3 |
| Goretusks 16 | ~17 |
| Murlocs 16-19 | ~17 |
| Condors 18-19 | ~17.2 (+1.5, the thinnest) |
| Brutes/mystics 17-19 | 18 (Bashers 19-20 deeper in the camp: the text says stay at the south edge) |
| Greater Tarantulas 18-20 | 18.5 |
| Outrunners/Grunts 19-21 | ~18.9 |
| SE camp | ~19.2 (Summoners 22-23 at the edges) |

- Blackrock Renegades (21-22) are avoided: the axes also drop from Outrunners and Grunts.
- **Dro'zem the Blasphemous (23)** patrols the mill road and the SE camp (59 spawn points in the data). A tip says to keep
  away from him.

## 4. Hand-over notes

- **In:**

| Start | Arrives at | Level | Hearthstone | Flight paths | Brings |
|---|---|---|---|---|---|
| Elwynn / Zephras | Stormwind | 16.0 | Sentinel Hill | Stormwind, Sentinel Hill | 65, optional 79008 |
| Dun Morogh | Stormwind | 16.2 | Thelsamar | Ironforge, Thelsamar, Stormwind | Priest 5639, Warlock 1715 |
| Teldrassil | Stormwind | 16.5 | Auberdine | Rut'theran, Auberdine, Stormwind | nothing (97914 and 2260 are handed in by Darkshore) |

  The Stormwind flight path for Dun Morogh relies on `lochmodan-12-16` adding `fp 352` (the coordinator says it will).
  Its handover object does not list it yet.
- **Out:**
  - Lakeshire town stop, level 20, hearth Lakeshire.
  - Flight paths: Stormwind and Lakeshire for all starts, plus each start's own.
  - Carried: 79008 (optional, Barrens), Warrior 1699 (Rethban ore, Redridge).
  - The 20-30 line can open right here with Redridge's level 21-25 quests (91, 94 via Theocritus in Elwynn, 115, 128,
    178, 219, 248, 95999, 150), then Duskwood.
- **Quests owned here now** (no other pack may turn them in): 168, 167, 2040, 65, 5639, 1715, 1688, 1689, 2281, 2282, 2358.
  `westfall-12-16` and `lochmodan-12-16` must not take 168/167/2040.
- The pack folder is still the old `routes/alliance-1-20/redridge-17-20` until the lead rebuilds.

## 5. Builder notes

- `xp <level> <mob> <extra>` adds `extra` as flat XP once the level is reached, so "kill until 16.7" has to be written as
  a hand-computed flat amount. It is right only for the worst-case entry. A fractional target (`xp 16.7 423`) would be
  better.
- A `trainer` step without an NPC id has no goto. The last town stop needs a goto entry (here the innkeeper) for the rule-4 check.

## 6. Unverified, check in game

- Stormwind Harbor dock position and the ship. Where the Forever Stormwind map puts Roy Lewells (38.8, 62.4) and
  Philmor (30.5, 28.8): Town stop 1 crosses the city twice.
- Whether the Deadmines quest XP in Forever matches the data (dungeon-quest bonus halved on 1 October, reported).
- Dro'zem's patrol and level; Lucius's Lockbox (47.0, 44.7) and the Horns of Nez'ra drop rate.
- The Rethban Gauntlet (1699) has no objectives in the data.
