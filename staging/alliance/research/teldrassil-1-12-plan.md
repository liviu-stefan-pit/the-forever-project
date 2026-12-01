# Teldrassil 1-12: plan notes (rewrite, Dec 2026)

**Status: not play-tested.** Source: `content/questie-db-alliance` and the checker's XP walk. Research behind it:
`nightelf-teldrassil-darkshore.md`. `--check` shows 0 problems (classless and Warrior, Hunter, Rogue, Priest, Druid).

## 1. What changed

- **One route, grouped steps.** 174 one-NPC steps became 100 entries (62 shown to a classless character): 17 town
  stops and field trips as `group` steps, class lines as their own short steps, optional lines marked.
- **Ursal the Mauler (486, mob level 12) moved** from the Gnarlpine Hold trip at level ~9.4 (+2.6, a spike) to the
  last Lake Al'Ameth loop at ~11.5. The quest is still taken at Athridas in Town stop 8; turned in at Town stop 14.
  The level-10 top-off stays on Gnarlpine Pathfinders (9-10) at the pools.
- **98403 Twisted Hatred (Forever) is optional**: Xethorr the Wicked is rank 1 (elite) level 12 in the data.
- **99053 Escaping Ban'ethil (Forever escort) is optional**, accept and turn-in both.
- **98067 Eyes of the Sentinels (Forever) added, optional**: accepted at the temple on the segment-06 Darnassus stop;
  the four owls are placed on the way through the city in segment 07 (gate 89.1,34.8; inn 66.5,15.4; Cenarion
  Enclave 33.4,16.8; bank 41.0,43.6), turned in at the temple stop. `noPin` on the four placement steps.
- Mist (938) and Blackmoss / Planting the Heart (927, 941) stay optional, as before.
- Speedrun-only steps (`@s`, A 2518 without the breadcrumb) are gone; the breadcrumb 98391 → 2519 → 2518 is the one line.
- Lasher tip now cites the 6 Nov hotfix (Wowhead summary) instead of the rolling Blizzard post title.
- Fixed a wrong tip: 1684 Elanaria is given by Moon Priestess Amara (road west of Dolanaar), not Kyra.
- `next` is `darkshore-12-16`.

## 2. Sim levels (worst case: no rested XP, one kill per kill objective, ~1.6 per drop)

| Point | With optional steps | Without |
|---|---|---|
| Leave Shadowglen (Porthannius) | 5.9 | 5.9 |
| Dolanaar first stop done | 6.3 | 6.3 |
| Lake Al'Ameth done | 8.3 | 8.3 |
| Barrow den / Town stop 8 | 9.3-9.5 | 9.3 |
| Level-10 class quests (after the top-off) | 10.0 | 10.0 |
| Oracle Glade done | 11.0 | 10.8 |
| Hearth to Dolanaar | 11.5 | 11.2 |
| Ursal | 12.0 | 11.5 |
| Flight to Auberdine (exit) | **12.57** | **12.04** |

The sim counts optional steps that carry quest actions. Exit is 12.0 or better either way.

## 3. Spikes left

- Ursal (12) at ~11.5-12: +0.5. Lady Sathrah (12) at ~11: +1. Witchmother Arysa (12) at ~10.8: +1.2. All named
  single mobs, ordinary fights.
- Xethorr (elite 12) only on the optional line.

## 4. Hand-over to darkshore-12-16

| Fact | Value |
|---|---|
| Place | Auberdine pier, by the free hippogryph of 6342 Flight to Auberdine (Rut'theran, Vesprystus) |
| Level | 12.0 (no optionals) to 12.6 |
| Hearthstone | Dolanaar (Innkeeper Keldamyr) |
| Flight paths | Rut'theran Village (Vesprystus) |
| Carried (`carry`) | 6342 Flight to Auberdine (Laird, Auberdine pier), 952 Grove of the Ancients (Onu, Darkshore), 6001 Body and Heart (druids; Moonkin Stone, then Mathrengyl), 1686 The Shade of Elura (warriors; sunken ship west of Auberdine, then Elanaria) |

The Darkshore arrival step names all four.

## 5. Unverified

- Every Forever quest (auto-tagged). 98067's owl placement mechanics (where the item is used) are unknown.
- Xethorr's elite rank comes from the data only.
- Druid Moonglade return: the druid flight from Nighthaven to Rut'theran is classic; not re-checked for Forever.

## 6. Update after the builder change (optional steps out of the walk, no kill XP for "friendly" objective NPCs)

- Added `xp 3 1988` after the grell camp (Webwood Venom needs 3) and `xp 11 2013 2500` at Gnarlpine Hold after Ursal
  (about 33 Avenger/Pathfinder kills) as the quarter-level buffer. Exit now **12.26** (worst case, optional steps out).
- **Builder defect, not fixed here:** the new rule skips kill XP for objective NPCs whose `friendly` field contains
  "A". In this data the neutral beasts are "AH" (Young Nightsaber, Young Thistle Boar, Mangy Nightsaber, Thistle Boar,
  Grell, Grellkin, Gremlin, Strigid Owl/Hunter/Screecher, Darkshore crawlers, Sickly Deer) and the Forever lashers
  are "A". All of them are killed, so the walk now undercounts. That is why the level-10 top-off at the pools
  shows about 6,600 XP (~80 kills) where the old walk needed none; real play should need a handful. The 3 and 10
  top-offs are artefacts of that and can shrink once the builder only skips NPCs with services or quest roles.

## 7. Rebalance after the talk-target fix (beasts and lashers count again)

- Removed `xp 3 1988` (no longer needed: 3.0 at the grell camp).
- The quests alone end Teldrassil near 11.55 in the worst case, so about 7,000 XP of kills is spread over three
  camps the route already visits, none over ~35 kills:
  `xp 9 2011 1700` in Ban'ethil Barrow Den (Augurs/Defenders, ~21 kills),
  `xp 10 2012` at the Pools (Pathfinders, ~2,600 XP, ~28 kills), `xp 11 2013 2500` at Gnarlpine Hold after Ursal
  (~33 kills). Exit **12.28** classless (Hunter 12.59, Rogue 12.43, Warrior 12.39, Druid 12.38, Priest 12.31).
- Darkshore re-checked: 0 problems, exit 16.52.
