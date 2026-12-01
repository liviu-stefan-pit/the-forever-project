# dunmorogh-1-12: plan notes (Dec 2026 rewrite)

The Dwarf and Gnome start, levels 1-12, rewritten to the one-route model. Research is in
`dwarf-gnome-dunmorogh-lochmodan.md`; the route decision is in `ROUTE_PLAN.md`. Nothing is play-tested.

## What changed and why

- **One route.** The `@b`/`@s` lines are merged. Town stops and field trips are `group` steps. Class, race and
  profession lines are their own steps.
- **Coldridge order.** Scalding Mornbrew (3364) is now taken on the second Grelin visit (after Grik'nir). Felix's
  things (3361), the Shaman pendants (94373) and the mug return (3365) are one loop south from Anvilmar. This fixes
  accepts below the required level in the walk. It costs about 2 minutes of running in the valley.
- **Misty Pine Refuge comes before Brewnall.** You reach the Leper Gnomes (8-10), Gibblewilt (11) and Frostmane
  Headhunters (8-9) at about 8.5 instead of 7. Frostmane Hold (287) and Operation Recombobulation (412) are
  accepted in Kharanos on the way west (they need level 7).
- **The Ironforge visit at 10 is for everyone.** It covers the Ironforge flight path, The Reports (291) and Data
  Hoarders (95041), plus the class turn-ins: Hunter 6086, Warrior 1679, Mage 1879, Rogue 2218 and Gnome Priest
  94824 (Confounding Flash). The second Ironforge visit is gone. Warriors walk up for Vejrek, because their chain
  leads into Ironband's Compound. Data Hoarders, the Mage toolbox and Onin's Report are carried to the Ironforge
  trip in Loch Modan (Honor Students).
- **Optional or warned:** Vagash (314, elite 11) is optional for a group; the walk leaves it out. Old Icebeard
  (elite 11) gets an `elite` warning on the meat-locker objective.
- **Hall of Thanes:** Afadra's Restless Dead (96394) is no longer picked up at Tundra MacGrann's camp. It moved to
  the dungeon block in Loch Modan. Underground Map (96391) and Old Ironforge Incursion (96393) stay as dungeon
  pickups at Farsen.
- The 79365 tip is removed: that quest is Horde-only (see `data-doubts.md`). The Rumbleshot tip now names the real
  hotfix (loot not showing right after another player). Never Saddle on Quality cites the drop-rate hotfix.
- **Camping 101:** the profession versions are a `prof` tip on Eric's town stop, not steps, so the walk does not
  count XP that only some players get.
- **End:** top-off on Rockjaw Backbreakers to 12.25, then Bruegs (Shamans), then the South Gate town stop with 413
  turned in and 414 taken.

## Sim levels (worst case: `build_pack.py --check -v`, no rested XP)

| Hub | Leave at |
|---|---|
| Coldridge Valley | ~5 |
| Kharanos + Grizzled Den | ~7 |
| Misty Pine Refuge | ~7.7 |
| Brewnall / west | ~9.5, then "kill until 10" on Elder Crag Boars (a few kills) |
| Ironforge visit | 10 |
| Quarry, Ironband's Compound, North Gate | ~11.9 |
| Backbreaker top-off | 12.25 (about 30 kills worst case) |
| Exit | **12.29** (Hunter 12.48, Warrior 12.35) |

The Coldridge reorder (3364 on the second Grelin visit, the Felix loop) was made while the builder still gave no
kill XP to mobs flagged `friendly: "AH"` (neutral beasts and troggs). That rule is now narrowed, but the order is
kept: it costs little and it holds even in the strictest walk.

## Spikes left

- Gibblewilt (11) among the Leper Gnomes at ~8.5-9: rare, the tip says skip him when he has friends.
- Old Icebeard (elite 11) next to the meat locker at ~9.5: the locker can be looted without pulling him.
- Mangeclaw (11) at ~11.8: fine.

## Hand-over to lochmodan-12-16

See the plan's `handover` object. South Gate Outpost, 12.25+, hearth Kharanos, flight path Ironforge.

Carried:

| Quest | Who | Hand in |
|---|---|---|
| 414 | everyone | Kadrell, Thelsamar |
| 95041 | everyone (complete) | Jemma, Ironforge |
| 94465 | Shaman | Braldir |
| 1681 | Warrior | Tormus |
| 1880 | Mage | Bink |
| 2239 | Rogue | Hulfdan |
| 96393 | dungeons on, map dropped | Magni |

## Unverified

- Forever-new quests (auto-tagged).
- Bruegs Kindleborn's cave path (reported).
- Whether Dwarves and Gnomes already know the Ironforge flight path.
- Afadra's real position.
- The Dark Iron Map drop rate.
