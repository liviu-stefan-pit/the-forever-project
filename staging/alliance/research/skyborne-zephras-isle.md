# Skyborne (High Order) on Zephras Isle: the Horde route with Alliance swaps

Research for the Alliance Skyborne start, written Dec 2026 for `staging/alliance/plans/zephras-isle-alliance.json`.
**Base:** the played Horde route `research/routes/horde-1-20/zephras-isle/` and its notes `research/playtests/zephras-isle-plan.md`
(Shaman, levels 1 to 14, all steps verified). The island, its mobs, spawns, drop rates and most quests are shared. This file lists only
what changes for an Alliance character, step by step against the Horde step ids. Anything not named here stays as the Horde route has it.

Labels: **verified** = in our Alliance data and played on the Horde side (shared quest), or Blizzard post + data.
**data** = in `content/questie-db-alliance`, not played as Alliance. **reported** = one web source. **unknown** = needs a test.

---

## 1. Sources

| Source | What | Version | Trust |
|---|---|---|---|
| `content/questie-db-alliance` vs `content/questie-db` (Zephras Isle zone, 122 vs 121 quests) | The faction diff in §2 comes from comparing the two files directly | Forever | High: this is where the swaps come from |
| `content/tpf-db` (Horde Shaman AdventureLog) | Objective counts, drop sources, XP received for shared quests | Forever, played | Highest for shared quests |
| `research/playtests/zephras-isle-plan.md` | Order, deaths, drop rates, grind rates, exit reasoning | Forever, played | Highest |
| `build_pack.py --check` on the current Alliance plan and on two scratch variants (§6) | Worst-case XP walk per class | Our sim | Medium (the Horde sim ran about 0.3 levels low) |
| allthings.how quest pages: The Magical City of Dalaran, Exploring the Alliance, Desperate Times, The Missing Scholar, In Service of Zephras (search snippets only) | Exit path, capital tour, Elaadrin as the Alliance quest NPC | Forever (some beta) | Low to medium: single guide site, names sometimes misspelled |
| magicgameworld.com "How to Leave Zephras Isle", gamer-guides.com "Zephras Isle to Stormwind or Orgrimmar", xboxplay.games | Valanaar dock → Dalaran → portal room to Stormwind | Forever | Medium: several sites agree |
| dtgre.com "Can't Return to Zephras Isle? Alliance Portal Missing" (updated 9 Nov) | The Stormwind portal *to* the island reported missing; the skyboat runs about every 5 min | Forever | Low (one site, steps contradict each other) |
| icy-veins.com "Players Can Experience Zephras Isle Without Playing Skyborne" (beta) | Non-Skyborne can visit by Dalaran skyboat; capital portals Skyborne only | Forever beta | Medium, may be out of date |
| foreverchanges.pro quest 94411 (search snippet) | Meddlesome Mages is Horde only | Forever | Low to medium, and our data agrees |
| Warcraft Tavern hotfix summaries (16 and 17 Nov) and Blizzard hotfix threads (search snippets) | No Camping 101: Herbalism entry found on 16 Nov | Forever | Medium |
| `staging/alliance/research/gemini-report.md` | The bug reports and class list it cites | Second-hand | Low, used only as a lead |

**Not reachable from this session:** www.warcrafttavern.com and warcraft.wiki.gg don't resolve here, so I stopped fetching pages. Every web
claim below comes from search-result summaries, not full pages. To read the Warcraft Tavern Zephras walkthrough and the wiki's
"Skyborne starting experience" page, add those two hosts to the session's network settings. Nothing here comes from an Alliance playtest.

---

## 2. The faction difference, from our data

The hubs are the same three on both sides: Thendal Grove (Rorian's camp), Shen'dar Village and Valanaar. Most NPCs are shared.
The swaps (ids, level, XP):

| Where | Horde (drop) | Alliance (use) |
|---|---|---|
| Thendal stop 2 | 92598 The Gift of Skysight (Horde Skyborne, 180) | **92597 Reading the Leylines** (Falorne Fallwind 43.3, 24.9; Alliance Skyborne only, 180; Ley Line object 46, 18) |
| Thendal class intros | 92484 Embracing the Elements + Call of Earth 92466-92468 (Shaman) | **92481 A Student of the Arcane** (Mage, Rorian → Dorii Brightwhisper 41.5, 23.7, 85). There is no Shaman for Alliance |
| Shen'dar stop 1 | 92514 Welcome to Shen'dar Village, 92595 The Windshapers, 94411 Meddlesome Mages (405) | **93461** Welcome to Shen'dar Village (Aonda; talk to Rathiril + Coriella), **92596 The High Order** (Rathiril Sunlance 45.0, 46.4, sit on the bench, 135), **94413 A Magical Affront** (6 Windshaper Novice Seers 39, 47, 540) |
| Shen'dar Camping 101 | 97972 Tailoring, 98284 Enchanting, 98285 Engineering (Strange Hermit) | 97973 Tailoring, 98286 Enchanting; **no Engineering Camping 101 for Alliance** |
| Shen'dar exit | 92579 To Valanaar (175) | **92701** To Valanaar (80). Same `pre.group` [92550, 93927] |
| Valanaar story giver | Ayessa Dawnsinger: 92700 Grand Skyseer, 92708 A Grand Adventure | **Elaadrin Evengale** (Supreme Magister, 66.6, 79.9): **92699 The Supreme Magister** (80), **92709 A Grand Adventure** (90) |
| Valanaar side chain | 93735/93737/93738 The Broken Construct (1,960), 93736 Unwelcome Spirits (780) | **92727 → 92849 → 92850 The Missing Scholar** (210 + 840 + 840), **99260 Fillion's Mission** (85), **92741 Unwelcome Visitors** (Iaadaria Bitterwind 66.3, 79.5: 8 Shriekling Talons, 910) |
| Bridge to the east | 93746 A Firm Response (590, round trip), 92871 In Service (220), 93740 Blood for Blood (660) | **92840 Catching Wind** (Index Esoteria at the Overlook Standing Stones 48, 69; 880), **92860 In Service of Zephras** (225), **92834 Avenged Tenfold** (10 Windstone Charms, 880) |
| Hunter | (Horde route has no Hunter taming chain) | **94978 → 94979 → 94013 → 94050** Taming the Beast (Quel'ana Quickgale 59.6, 72.6; Alliance Skyborne only; 840 × 3 + 420) |
| Mage, level 10 | n/a | **93791 Speak with Belann → 93797 Boughs in the Wind** (Belann Windwood 62.9, 77.4; bough object at 49, 68, next to the Overlook Stones; 420 + 840) |
| Finale | 92646 Confront Lorthuna, 93836 Fate (455), 93090 What Comes Next (455), 95349 The Earthen Ring | **93835** Confront Lorthuna (455), **94369** The Fate of Zephras (90), **93089** What Comes Next (90), **94946 The Magical City of Dalaran** (90) |
| Exit | skycutter to Mulgore, 95350 Welcome to Azeroth (to Thrall) | skycutter to Dalaran: **94947 Welcome to Azeroth** (Denaaris Stargale → Bolvar, 680), **93963 Exploring the Alliance** (1,150), **98021 Journey to Sentinel Hill** (Bolvar → Gryan, 455) |

Shared and unchanged on both sides: every other Thendal, Shen'dar, Windfield, northern-hollows, East Pylon, turncoat, cult and shrine quest,
plus the Warrior (94003) and Druid (94006, 94638) class quests. Their mask is "both Skyborne" (12884901888), so the Horde steps' `race: Skyborne`
filter fits Alliance too.

**Race masks in the Alliance data look right.** Alliance = 4294967373, Alliance Skyborne = 4294967296, both Skyborne = 12884901888. The Horde data's
wrong "Tauren only" (32) on 92700/92646 has no Alliance counterpart.

---

## 3. Step by step against the Horde segments

### 01 Rorian's camp (1 → 6): as-is, with two line swaps
- **005** (town stop 2): replace A/C/T 92598 Gift of Skysight with **A 92597 Reading the Leylines** (Falorne Fallwind, Skyborne filter).
  In the field step **036**, use Read Leyline on the Ley Line (46, 18) north of the Converts, where Skysight went. Turn it in at stop 3 (**026**) instead of 92598.
- **014** (Shaman) and **034 / 043** (Call of Earth): drop. Add a **Mage** class step at stop 2: A/T 92481 (Rorian → Dorii Brightwhisper).
  Hunter, Druid, Rogue and Warrior (**012, 016, 018, 020**) stay as they are.
- Level: the Horde sim had non-Shaman characters at 5.61 on stop 4, the playtest 5.9 → 6. Without Call of Earth (805 XP) Alliance players
  arrive at stop 4 about 0.1 level lower than the Shaman. Keep the "XP check before stop 4" line.
- The current Alliance plan's segment 01 is the old one-NPC-per-step order, which the Horde playtest already replaced. **Use the Horde
  segment 01 structure (4 town stops) instead.** The Urs'anah den killed the Shaman once, so keep that danger line. Alliance players get no earth totem there.

### 02 Shen'dar Village (6 → 9.2): as-is, with the stop-1 lines swapped
- **056** (town stop 1): replace the Illaya Amberwind lines (92514, 92595, 94411) with:
  Aonda: T 92472, A **93461**. Rathiril Sunlance (bench, 45.0, 46.4): talk to him for 93461, then A/C/T **92596**, A **94413**. Coriella for 93461.
  Aonda: T 93461, A 92517. The rest of 056 stays as it is, **including 92553 Restocking the Larders** (see §5). The current Alliance plan leaves it out.
- **070** (Windsong Standing, "kill 6 High Order Apprentices" for Meddlesome Mages): swap to **C 94413**, 6 Windshaper Novice Seers. Their spawns
  cluster at **39, 47, west of the village** (data), not north-east. So kill them in **082** (the Prideclaw/Galestrider field west of town, 39-40, 41-46)
  instead, and 070 becomes the bandit step only (92517, 93319). **071**: T 94413 at Rathiril instead of T 94411. Hand it in at stop 2 (**083**) if that comes first.
  Check in game that the Seers are really at 39, 47.
- Camping 101 lines: Tailoring and Enchanting use 97973 and 98286. Leave out Engineering (98285 is Horde only).
- **086 / 098**: 92551 Stolen Supplies is in the Alliance data (Alliance Skyborne only), so the Horde steps stand. **098**: A **92701** To Valanaar
  instead of 92579. A 93948 Deliver the Signet stays.
- XP: A Magical Affront pays 135 more than Meddlesome Mages, and To Valanaar 95 less. Hunter 94007 (Elayaa, req 10) stays out: the taming chain
  starts at Quel'ana without it (94978 has no `pre`).

### 03 Valanaar (9.2 → 10): new stop 1, Missing Scholar loop
- **103** (stop 1, east side): T **92701** at Valennia, then A **92699** (and T 93948 at Talaanis, A 93949 Bugged, which needs 93948 first, as on Horde).
  Keep A 93317 Crab Season, A 92679 Blood Tithe, A 94484 Unnerving Silence, A 94896/94897 (Ealaane).
- **110** (stop 1, west side → now Elaadrin, east side 66.6, 79.9): T 92699, A/C/T **92709**. Dondallion Whisperwind (66.3, 79.8): A **92727**.
  Iaadaria Bitterwind (66.3, 79.5): A **92741** Unwelcome Visitors (talons from Shadowgale Shrieklings in segment 05). Drop 92700/92708/93735/93736/93737.
- **107** Bugged stays: only Skyhopper npc 251727 counts.
- **Hunter** (new class step at Quel'ana Quickgale, 59.6, 72.6, at level 10): 94978 Windsong Crawler, then 94979 Ornery Galestrider, then 94013 Vuldren Alpha.
  Each rod goes back to Quel'ana before the next one, so this costs three short loops. Galestriders and Vuldren Alphas are on the Windfield way
  (49-56, 73-82); Windsong Crawlers are at Windsong Lake (52-55.5, 44-53), so the first tame fits the Crab Season leg better. Our npc data puts a
  spawn of all three next to Quel'ana, which looks wrong. Test it. T 94050 at Quel'dora.
- **New loop "Missing Scholar" right after stop 1** (replaces the Horde Construct Parts steps **construct-core** and **shriekling-den**):
  Bloodstained Satchel (53.3, 72.1): T 92727, A 92849. Dusty Bedroll (52, 69), then Fillion (52.1, 69.4): C/T 92849, A 92850.
  Shriekling Den (51.4, 68, same den as the Horde step): kill the Shriekling Matriarch (level 9) for her head.
  Back in Valanaar (Fillion 66.2, 79.9): T 92850, A 99260, then T 99260 at Elaadrin, A **92840** Catching Wind.
  92849 and 92850 are Alliance Skyborne only.
- **Why before Windfield:** Catching Wind's stones (48, 69) and the Mage bough (49, 68) sit between the den and the orchard. Doing the Scholar first
  puts the stones on the way out to Windfield. That costs one extra Valanaar visit (den ↔ town, about 2 min each way), the same price the Horde paid
  for the construct turn-ins. The current Alliance plan already uses this order; keep it.

### 04 Windfield farm (10 → 11): as-is
- Before **122**: Overlook Standing Stones (48, 69): C **92840** with the Index Esoteria. *Mage:* loot the Wind-Infused Bough (49, 68) for 93797
  (taken from Belann, 62.9, 77.4, at stop 1 if level 10, otherwise at stop 2).
- 122-136 unchanged (all shared). Drop **construct-core** and **shriekling-den**.

### 05 Valanaar stop 2 and the northern hollows (10 → 12): as-is, plus charms and talons
- **141** (stop 2): T 92703, T 93949, plus T **92840**, A **92834** Avenged Tenfold, A **92860** In Service of Zephras → T at Valennia, A **93320** Tower Defense
  (carried to the East Pylon in segment 07). *Mage:* T 93797. Drop **cof-1** to **cof-3** (Shaman).
- Druid (118, 119, 160-162) and Warrior (163, 164) stay as they are.
- **w2-94487-2** (Al'Aketh camp 63-65.5, 36.5-39): add **C 92834**. Stormchasers and Footsoldiers drop the Windstone Charms as well as heirlooms
  and ears (data). Charms still missing at the end fill up at the Shrine of Akir (Guardians, Spiritcallers). The drop rate is unknown.
- **w2-94486-2** (Shadowgale Shrieklings 56-63, 36-41): add **C 92741**, 8 Shriekling Talons, from the same shrieklings as the 20 feathers.
- **w2-93736-2** (Ban'aethal ruins): drop C 93736 (Unwelcome Spirits is Horde only). Belongings and Resaan stay. Wind Hollows are still needed for
  93172 Free the Hollows. 93161 The Ancient Hilt starts from an object here (58.2, 24.0); leave it out (§5).
- **w2-93317-2** (Windsong Lake): drop the Construct Parts line. Crab Season stays. The Hunter's Crawler tame can go here if it isn't done yet.

### 06 Town stop 3 (12)
- Drop **cof-4** to **cof-7**.
- **142**: drop T 93736, T 93737, A/T 93738. Add T **92741** at Iaadaria. Keep T 93317, T 94491, T 94896, T 94897.
  Avenged Tenfold is still open if the charms aren't done.
- **165** Warrior hand-in stays where it is.

### 07 East Pylon, the cult and the exit (12 → 14)
- **extended-story, 145, 146**: **drop for Alliance.** There is no A Firm Response round trip, measured at about 100 XP/min and 6 minutes. Tower Defense
  is already in the log from stop 2. The East Pylon block starts straight at **153**. Drop Blood for Blood from **155** and **167**.
- 153-186 stay as they are (shared): East Pylon, turncoat, assassins, the cult, Desperate Times, Prepare for Battle, Making Our Move, The Inner Sanctum.
  **183** (shrine): finish 92834's charms here if needed, then T 92834 at Elaadrin on the last stop.
  Death warnings stay: two Spiritcallers at the west entrance (59.4, 51.3), and the ledge south of Valanaar.
- **Desperate Times (92640)**: Alliance talks to Valennia, Ayessa and Elaadrin (same objectives in our data). One guide says Alliance "recruits the High Order
  through Elaadrin" (reported).
- **confront-lorthuna / 188 (optional Finale)**: Alliance chain 93835 → 94369 → 93089 → 94946. That is **only 725 XP** (455 + 90 + 90 + 90) against Horde's
  1,455 + 90. It is less worth doing than on Horde (about 60 XP/min at the Horde's measured 12 minutes, with a level 13 elite). **Keep it optional.**
- **leave-zephras** (town stop 6, Valanaar, level ~14): train, T 92834, T any open Ealaane quests, then the skycutter. Replace **194, skywatcher-plateau and to-the-barrens** with §4.

---

## 4. The Alliance exit

| Leg | What | Label |
|---|---|---|
| Valanaar dock → Dalaran | Valanaar Skycutter from the Valanaar dock (one guide says the **eastern** dock for High Order), to the north side of Dalaran in the Alterac Mountains. About every 5 minutes. Our data has no dock coordinates | reported (several guides agree on the destination) |
| Dalaran | Denaaris Stargale (Alterac Mountains 12.3, 56.3, High Order): T 94946 if you did the Finale, **A 94947 Welcome to Azeroth** (680 XP). In our data 94947 has **no prerequisite**, so a player who skipped the Finale should still get it. Kirin Tor +100 reputation from 94946 (reported) | data / unknown in game |
| Dalaran → Stormwind | Skyborne Portal to Stormwind (object 631299, 12.0, 56.2, right next to Denaaris). This is the objective of 94947. Where it lands in Stormwind is not in our data (probably the Mage Quarter) | data / unknown |
| Stormwind Keep | Highlord Bolvar Fordragon (80.2, 38.4): T 94947, A **98021 Journey to Sentinel Hill** (455, Alliance Skyborne only, ends at Gryan Stoutmantle in Westfall), A **93963 Exploring the Alliance** | data |
| Capital tour | 93963 needs Randal Emerson (Royal Advisor, 79.0, 45.0, in the Keep), Magni (Ironforge 39.1, 56.2), Mekkatorque (Ironforge 68.8, 49.0), Tyrande (Darnassus 39.1, 81.6), then back to Bolvar. 1,150 XP. One guide describes the trip as the tram to Ironforge, then the Stormwind Harbor boat to Darnassus | data / reported |
| Flight path | Dungar Longdrink, Stormwind (71.3, 72.2). Dalaran has no flight master in our data | data |

**Recommendation for the exit:**
1. Leave after The Inner Sanctum, as on Horde. The Finale is optional.
2. In Stormwind Keep (one town stop): T 94947, A 98021, A 93963, and talk to Randal (2 min, same building).
3. Take the Stormwind flight path, then **walk through Elwynn to Westfall**. The new Skyborne has no Sentinel Hill flight path yet.
4. **Carry 93963**: the Ironforge part is cheap whenever the route goes there (Hall of Thanes, tram), but Darnassus isn't on the Skyborne 1-20 line.
   Doing the whole tour now costs a tram and a boat round trip for 1,150 XP, about 7% of a level at 14. It is slower than Westfall. If no later
   guide visits Darnassus before about 25, leave 93963 out entirely instead of carrying it.

**Hand-over to `westfall-12-17`** (rule 2 of ROUTE_CONTINUITY):
- Place: Stormwind Keep, then on foot to Sentinel Hill.
- Level: about 14.0 to 14.3. That's an estimate: worst-case sim 14.17 for a Rogue with no class quests, including 94947. The Horde playtest ran
  about 0.3 above its sim.
- Hearthstone: still Valanaar, so it's useless. Set it at Sentinel Hill.
- Flight paths: Stormwind only, if taken in the Keep stop. None on the island.
- Quests carried: 98021 (to Gryan Stoutmantle) and 93963 (Bolvar, after the tour).

The current Westfall plan opens with `A 98021` at Bolvar. Under the continuity rules, accept 98021 on the Zephras pack's last town stop instead, and
open Westfall with a Skyborne arrival step ("You come from: Stormwind Keep via the Dalaran portal, level ~14 · Get there: Stormwind gate → Goldshire →
the Westfall bridge → Sentinel Hill · With you: Journey to Sentinel Hill, Exploring the Alliance; hearth in Valanaar").

**Level spikes:** Westfall mobs at the first stops are 9-14 and the Humans arrive at 12, so a 14 arrival is safe. Skyborne arrive above the low Westfall quests.
Like Barrens entry B, Westfall could send `start: zephras-isle` past its first, lowest field step. Elwynn on the walk is all grey.

**Fallback if the Stormwind portal is missing** (dtgre reports the *return* portal missing; nobody reports this one): walk from Dalaran to Southshore and
take the boats Southshore → Menethil → Ironforge (Wetlands road) → tram. That is very long. Test the portal first; this is **unknown**.

---

## 5. Bugs and data doubts

| Item | Finding | Route |
|---|---|---|
| Quests not entering the log for non-Skyborne Alliance (reported: Elegael Thornpaw, Ealaane Nimbuswalker) | In our data the Elegael and Ealaane quests have race 0 (anyone). But the **Alliance story needs 92849/92850 The Missing Scholar, which are Alliance Skyborne only**. A Human visitor can't reach 99260 → 92840 → 92860 → 93320, so the whole East Pylon, cult and shrine line is closed to them. That fits "quests don't show" for visitors. | No effect: only Skyborne start here, and this pack is the Skyborne start. Unknown whether the Elegael part is a real bug |
| Horde-only quest showing in Shen'dar (Meddlesome Mages, 94411) | Horde only in our data (8589934770) and per foreverchanges.pro. The Alliance equivalent is 94413 A Magical Affront | Never name 94411. If an Alliance player sees a "!" for it, they ignore it |
| Camping 101: Herbalism (97968) moved | Our data: turn-in **Halassa Fernbreeze, Shen'dar (43.0, 43.5)**, but the text still says Syriel Nightrain in Valanaar. I could not find a 16 Nov hotfix entry for it: the 16 Nov notes found cover the Fishing Rack, and the Gemini report's "hotfix 24315281" is the 5/11 Nov hotfix article. The turn-in move itself is in the data | Profession text line at Shen'dar stop 1 naming Halassa, like the Horde hook. Mark the date **reported** |
| 92553 Restocking the Larders | QuestieDB lists classic Westfall/Darkshore sources (item ids 6889/5469 reused). **tpf-db (played):** 3 Small Egg + 8 Strider Meat, both from **Galestrider (npc 251661, level 5-6) at 36-39, 42-47** in the Shen'dar highlands, 410 XP at 7. The Horde route has it in 056/082/083 | **Add**, with `at` ≈ 39, 43, killed with the Prideclaws |
| 92516 Hippogryph Harassment "8 Matriarchs" | tpf-db: 8 Youth, 6 Protector, **1 Matriarch** (35.5, 54.2), 625 XP. The "8" is an artefact of our catalog | Keep, 1 Matriarch |
| 92551 / 93949 / 94486 / 94487 counts | tpf-db: 10 / 8 / 20 / 10, as the text says. 93949: only Skyhopper 251727 counts | Text counts are right |
| 93161 The Ancient Hilt → 97029 Eluvi'ana | Level -1, no XP in either database, never seen in the Horde log. It starts from an object at Ban'aethal (58.2, 24.0), and the sword object is near 55, 63 | Leave out; open question |
| 93459 More Al'Aketh Ears | Repeatable, no XP | Leave out |
| 94007 Taming the Beast (Hunter, Shen'dar, req 10) | The route leaves Shen'dar at about 9.2. 94978 starts the chain without it | Leave out (210 XP) |
| Rohashi Spires / Lorthuna coordinates | Not in the Alliance data; the current plan copied them from the Horde pack | Finale is optional; keep the Horde coordinates, marked unverified |
| Skycutter dock, portal landing | No coordinates in our data | Unverified travel step |

---

## 6. Levels and what to cut

Worst-case walk of the current Alliance plan (everything included, Finale too): exit 14.14 (Rogue) to 14.33 (Hunter).
Scratch variants (`build_pack.py --check`, files in the session scratchpad, plans untouched):

| Variant | Mage | Warrior | Hunter | Druid | Rogue |
|---|---|---|---|---|---|
| Current plan, all in | 14.21 | 14.21 | 14.33 | 14.24 | 14.14 |
| **A: Finale cut, 92553 added** | 14.26 | 14.24 | 14.38 | 14.30 | 14.17 |
| B: also cut East Pylon → Inner Sanctum | 13.35 | 13.35 | 13.49 | 13.38 | 13.26 |

Checkpoints in variant A (Rogue): Shen'dar stop 1 at 6.1, To Valanaar hand-in at 9.4, level 10 at Valanaar stop 2, 11.2 after Windfield,
12.2 after Desperate Times, 12.7 after The Inner Sanctum, 14.0 at the last Valanaar stop (plan order has Shadowgale after the shrine), 14.2 after Welcome to Azeroth.

Compared with the Horde route, the Alliance swaps are worth about **+700 XP on the route** (Catching Wind, Avenged Tenfold, Unwelcome Visitors,
A Magical Affront, minus To Valanaar), plus 680 for Welcome to Azeroth at the exit. The Alliance also skips A Firm Response's 6-minute round trip.
So expect about 0.1-0.15 level more than the Horde non-Shaman, in less time.

**Cuts (on top of the Horde route's own):**
- The Finale (93835 → 94946): optional. 725 XP, a level 13 elite, about 12 minutes.
- Exploring the Alliance tour: carry or skip (§4). Only the Randal talk is done now.
- Hilt chain, 93459, 94007, Fishing (optional, as on Horde).
- **Not cut:** East Pylon → Inner Sanctum. Variant B would leave at about 13.3 (sim) / 13.6 (expected), still enough for Westfall, where Humans arrive at 12.
  But the block measured about 200 XP/min on Horde, and nobody has measured Westfall yet. It also holds the Warrior's shield (94003 at the shrine).
  **Keep it until a Westfall playtest shows more than about 220 XP/min there.** Then variant B is the faster line and stop 3 becomes the exit.

---

## 7. Concrete changes to `plans/zephras-isle-alliance.json`

1. Rebuild segments 01 and 02 on the Horde structure (town stops and field steps), with the swaps in §3. The current Alliance segments are the
   pre-playtest one-NPC order.
2. Add 92553 (A at Zerril on stop 1, C with the Prideclaws `at` ≈ 39, 43, T at stop 2 or 3).
3. Move A 94413's kill step to the west field (Seers at 39, 47). Correct the "Novice Seers just west" tip if the field shows otherwise.
4. Valanaar: accept 92741 on stop 1 (it currently sits late, after Desperate Times). Accept 94484, 94896 and 94897 on stop 1 as Horde does.
5. **Move the Shadowgale/northern-hollows block (94484-94491, 93165, 93159/93160/93172, 94896/94897, 92741) before the East Pylon**, right after
   Valanaar stop 2, as the Horde played it (234 XP/min at 10-12). Right now it comes after the shrine, at 12-13, as a "b" block. Add C 92834 (charms) to the Al'Aketh camp step there.
6. Fix the tips: Windsong Crawlers are at **Windsong Lake (52-55.5, 44-53)**, not "just west of town". Ornery Galestriders are at **49-53, 78-82.5**.
   Ur'endra is at 54.2, 64.6.
7. Make the Finale (93835, 94369, 93089, 94946 and the two Rohashi gotos) optional. Take 94947 from Denaaris without 94946.
8. End on a Stormwind Keep town stop (T 94947, A 98021, A 93963 + Randal, flight path), then a travel line to Westfall. `carry`: [98021, 93963].
   Remove `A 98021` from the Westfall plan's first step, and give Westfall a Skyborne arrival step (§4).
9. Drop every "routes: b/s" marker (one route), and the "hs Valanaar" speed steps that are no longer needed.
10. Title "Zephras Isle 1-14 (Alliance Skyborne)", levels [1, 14].

---

## 8. Open questions for an in-game test (Alliance Skyborne, any class)

1. Does Denaaris offer 94947 Welcome to Azeroth without The Magical City of Dalaran (Finale skipped)? Does the skycutter need a quest?
2. Which Valanaar dock does the High Order use (coordinates)? Where does the Skyborne Portal land in Stormwind?
3. Where do the Windshaper Novice Seers (94413) stand: 39, 47 west, or Windsong Standing north-east like the Horde's mages?
4. Avenged Tenfold charm drop rate from Stormchasers/Footsoldiers, and whether Brawlers drop charms too ("Gustberry Fields" in the text).
5. Mage 93791/93797: is Belann at 62.9, 77.4, and is the bough at 49, 68?
6. Hunter tames: where Quel'ana sends you, and the three-loop cost.
7. Does Camping 101: Herbalism finish at Halassa (Shen'dar)?
8. Is the Ancient Hilt (93161 / 97029) worth anything (XP, reward)?
9. Druid 94006/94638 and Warrior 94003 on Alliance: same NPCs as Horde?
10. Westfall XP/min at 14, to decide between exits A and B (§6).
