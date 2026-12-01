# Dwarf and Gnome start: Dun Morogh 1-12 and Loch Modan 12-17 (research, Dec 2026)

Scope: `dunmorogh-1-12` and `lochmodan-12-17`, up to where the Dwarf/Gnome start should join the other races.
Game: World of Warcraft: Forever. Quest ids, NPCs and coordinates below were checked in
`content/questie-db-alliance` (catalogs `dun-morogh.md`, `ironforge.md`, `loch-modan.md`, `wetlands.md`). Level
numbers are from the worst-case XP walk (`build_pack.py --check -v`: no rested XP, no food, dungeons off). Nothing
here is play-tested.

**Method note.** `WebFetch` could not reach warcrafttavern.com or icy-veins.com from this container (host not
allowed), so I stopped fetching pages. Everything from the web below comes from search-result summaries
(WebSearch), not from reading whole pages. That lowers trust. Every claim that matters was checked against our data
where the data covers it.

---

## 1. Sources

| # | URL | What | Version | Trust |
|---|---|---|---|---|
| 1 | https://news.blizzard.com/en-us/article/24315281 (also worldofwarcraft.blizzard.com/news/24315281, bluetracker mirrors) | Blizzard's rolling "WoW: Forever Hotfixes" post (dated 9 to 25 Nov depending on the copy) | Forever | High (official) |
| 2 | https://us.forums.blizzard.com/en/wow/t/bug-shaman-class-quest-%E2%80%93-with-wind-beneath-your-wings-79365-%E2%80%93-impossible-level-requirement/2430465 | Player bug report on 79365 | Forever | Medium (one player) |
| 3 | https://www.wowhead.com/forever/quest=79365/with-wind-beneath-your-wings | Wowhead Forever quest page | Forever | Medium-high |
| 4 | https://github.com/buildthehomelab/wow-everlake-world-data/pull/291 and /pull/305 | Data project notes on 79365 min level 30 vs 100 | Forever data | Medium |
| 5 | https://mobalytics.gg/wow-forever/dungeons/hall-of-thanes-dungeon-quests, /the-hall-of-thanes-dungeon-guide | Hall of Thanes quests, giver coordinates | Forever | Medium |
| 6 | https://wow.gg/guides/hall-of-thanes | Entrance waypoint (Ironforge 39.4, 55.8) | Forever | Medium |
| 7 | https://outof.games/realms/forever/quest/96394-the-restless-dead/, https://space4games.com/en/games-en/wow-forever-hall-of-thanes/, https://www.gamespot.com/articles/wow-forever-hall-of-thanes-dungeon-guide-quests-map-bosses-loot/, https://bindonforever.com/quest/96394 | Afadra Dunwall location (Old Ironforge, top of the stairs, Thom Filch below her), quest XP | Forever | Medium (several agree) |
| 8 | https://www.warcrafttavern.com/forever/guides/hall-of-thanes-quests/, https://www.icy-veins.com/wow-forever/hall-of-thanes-quests, https://www.method.gg/wow-forever/dungeons/hall-of-thanes | Hall of Thanes quests and route (search summaries only) | Forever | Medium |
| 9 | https://conquestcapped.com/guides/wow-forever/wow-forever-hall-of-thanes-guide/, https://frostyboost.com/blog/guides/wow-forever-hall-of-thanes-quests, https://wowhandbook.com/news/wow-forever-dungeon-quests-to-level-20/ | Hall of Thanes quest XP (3,200 / 2,550 / 1,050) | Forever | Low-medium (numbers differ by build) |
| 10 | https://warcraft.wiki.gg/wiki/Underground_Map, https://wofwforever.com/en/guides/wow-forever-hall-of-thanes-guide/ | Dark Iron Map drop (anecdote: 2-10 spy kills) | Forever | Low |
| 11 | https://games.gg/world-of-warcraft/guides/call-of-fire-wow-forever-every-step-for-horde-and-dwarf-shamans/, https://urgametips.com/wow-forever/quest-guides/call-fire-braldir-tar-reagent-pouch-loch-modan/, https://bindonforever.com/quest/94468, https://www.warcrafttavern.com/forever/guides/dwarf-shaman-totem-quests/ | Dwarf Shaman Call of Earth / Call of Fire | Forever | Medium (several agree) |
| 12 | https://lfcarry.com/guides/wow-forever-gnome-priest, https://blizzardwatch.com/2026/10/09/every-priest-racial-ability-wow-forever/, https://wowclassicforever.info/races/gnome/ | Gnome Priest: Confounding Flash (10), Contingency Plan (20) from High Priestess Mims | Forever | Medium |
| 13 | https://bindonforever.com/zones/dun-morogh, https://bindonforever.com/zones/loch-modan, https://games.gg/world-of-warcraft/guides/wow-forever-dun-morogh/, https://forg.gg/en/forever/zones/dun-morogh | Forever zone guides (route order, new quests) | Forever | Low-medium (fan guides) |
| 14 | https://wowforeverinfo.com/guides/loch-modan-10-20/, https://www.wowforeverfriends.org/zones/loch-modan/, https://wowforeverguides.com/zones/loch-modan, https://wow4ever.quest/en/articles/guia-subida-1-20-wow-forever | Loch Modan hub order, "6 new quests" | Forever | Low-medium |
| 15 | https://www.foreverwisp.com/guides/wow-forever-dwarf-gnome-leveling-guide, https://wowhandbook.com/leveling/alliance/, https://polestar.guide/guides/alliance/03-loch-modan | Where Dwarves/Gnomes go after Loch Modan | Forever | Low (they disagree) |
| 16 | https://www.wowhead.com/forever/quest=86758/twisting-the-knife, https://urgametips.com/wow-forever/quest-guides/twisting-knife-daggerfang-marek/ | Daggerfang roams the east shore | Forever | Medium |
| 17 | https://www.wowhead.com/forever/quest=99158/dawn-in-the-mountains, https://bindonforever.com/quest/99159 | Misty Pine Refuge chain | Forever | Medium |
| 18 | https://foreverchanges.pro/patch-notes/page/3, https://timesaver.gg/blog/wow-forever-leveling-explained-beta | Dungeon XP hotfix claims | Forever | Low (contradict each other) |
| 19 | `staging/alliance/research/gemini-report.md` | Earlier deep-research summary | Forever | Low (no ids) |
| 20 | `content/flight-paths/flight_masters.csv`, `flight_connections.csv` | Flight nodes and links | Forever client tables | High |

Guides agree on: Dun Morogh 1-12 → Loch Modan; Loch Modan is the Dwarf/Gnome 12-18 zone; Hall of Thanes is a
13-18 dungeon under Ironforge best run around 15. They do **not** agree on where Dwarves and Gnomes go after Loch
Modan (Wetlands, Westfall, Darkshore and Redridge are all named).

---

## 2. Recommended route

### Dun Morogh (1 → 12)

The existing plan's content is good. The order and three facts need fixing (section 5). Hubs, with walk levels
after the fixes (scratch simulation of the one-route order, section 5):

| Hub | Arrive | Leave | Quests (ids) | Why |
|---|---|---|---|---|
| Coldridge Valley | 1 | 5.5 | 179, 233, 234, 170, 183, 3364, 3365, 3361, 182, 218, 282, 97277 (F), class runes 3106-3115 / 98574 (F, Gnome Priest) / 98581 (F, Dwarf Shaman), 1599 (Warlock), 94373-94375 (F, Dwarf Shaman), 5626 (Priest) | Everything here is on the way. 97277 Grund and Gozwin is a cheap Forever add (405 XP, one L6 cat). |
| Kharanos + Grizzled Den | 5.5 | 7.5 | 420, 96628 → 96608 → 96629 / 96047 (F camping), 2160, 5625 (Priest), 384, 400 → 317, 313, 98321 (F), 5541, 98322 → 98319 → 98323 (F), 99158 (F) | Mobs 5-7. Camping 101 quests are 270-405 XP each for a few minutes of talking. |
| Misty Pine Refuge (east) | 7.5 | 8.5 | 99158 → 99159, 99160 → 99161, 99162 (all F) | L8 quests on L7-8 elementals. Do this **before** Brewnall (see 5.2). |
| Brewnall, Shimmer Ridge, Gnomeregan, Frostmane Hold (west) | 8.5 | 9.5 | 318 → 319, 315, 310 → 311, 412, 287, 312, 98326 (F) | Leper Gnomes 8-10 and Headhunters 8-9 stop being a spike once you arrive at 8.5. |
| Kharanos at 10 + Ironforge visit | 9.5-10 | 10.3 | 291, 95041 (F), class quests (below), fp 1573 | Needed by every class: The Reports, Data Hoarders, the IF flight path, and class quests for Hunter, Warrior, Mage, Rogue, Gnome Priest. |
| Back west (Gnomeregan outskirts) | 10.3 | 10.6 | 95041 (F) data cards, 1880, 2238 → 2239, 1678 | Class pickups only, plus 630 XP of snowdrifts. |
| Amberstill, Gol'Bolar Quarry, Ironband's Compound, North Gate, South Gate | 10.6 | 11.9 | 320 → 96408 → 96392 → 96390 (F), 432, 433, 95212 (F), 95213 → 95214 (F), 96391 (F, if the map drops), 419 → 417, 413 → 414, 94449 → 94465 (Shaman) | Troggs 8-12, spies 9-11, Mangeclaw 11. Kill Rockjaw Backbreakers (11-12) at the quarry until 12.0 if short (about 15 kills). |

Cut or keep optional in Dun Morogh:

| Id | Quest | Decision | Reason |
|---|---|---|---|
| 314 | Protecting the Herd (Vagash) | Optional, group only | Vagash is an **elite** L11 (rank 1 in our data). Solo at 10-11 is the definition of a spike. |
| 312 | Tundra MacGrann's Stolen Stash | Keep, with a warning | Old Icebeard is an **elite** L11 next to the locker. Loot it without pulling him; never earlier than 9. |
| 95217 | The Quarry's Smith (F) | Profession only | Needs 12 Copper Bars. 630 XP for miners/blacksmiths who have the bars. |
| 97263 | Your Package Has Arrived (F) | Cut | 45 XP, Ironforge errand. |
| 96243 | Call of Earth (F, IF breadcrumb) | Not needed | For Shamans who did not start in Coldridge. |
| 415 | Rejold's New Brew | Cut | Breadcrumb into 413; we already get 413 from 315. |
| 9261 | Investigate the Scourge of Ironforge | Cut | Invasion event quest. |
| 5637 vs 5639 | Desperate Prayer (Dwarf Priest) | Take 5639 in Ironforge at the end of Loch Modan | They are exclusive; 5637 would sit in the log from 10 to 17. |

### Loch Modan (12 → about 16 solo, 17+ with the Hall of Thanes)

**Main finding: Loch Modan cannot take a solo player from 12 to 17 in the worst-case walk without a long grind.**

- The current plan reaches 17 only through two `xp` steps: about 6,300 XP to 16 and about 12,900 XP to 17. At
  130 XP a kill that is roughly 150 kills, far past the ~40-kill limit in ROUTE_STYLE "Level spikes" rule 4.
- It also has two real spikes: the Farstrider Lodge segment runs at **13** (Mountain Buzzards 15-16, Elder Mountain
  Boars 16-17 for 258), and Ironband's dig site runs at **14** (297/86613 troggs 17-20, Berserk Troggs 19-20).
- I re-ordered the plan in a scratch copy, putting each hub where the player out-levels it (order below). With every
  solo quest kept, including the dig site last, the walk ends at **about 15.8** (15.9 with the Stormwind turn-in
  1338). The dam quests (250/199, required level 16) are not even reachable.

Recommended order (levels from the scratch walk):

| Hub | Arrive | Leave | Quests (ids) | Notes |
|---|---|---|---|---|
| Algaz Station → Thelsamar | 12.1 | 12.2 | 307, 414 T, 416, 1339, 418, 6387, 86667 (F), fp 1572, home 6734 | Algaz is the tunnel mouth, Thelsamar 3-4 min south. |
| Southern guard tower, Stonesplinter Valley mouth | 12.2 | 12.9 | 224, 267, 237, Shaman 94465 T → 94466 (Reagent Pouch from Seers) | Troggs 11-14: the right level. |
| North: Silver Stream Mine, Algaz | 12.9 | 13.7 | 418, 416, 307, 1339 → 1338, 86667 T, 86614 (F, 1,550 XP, object start 45.7, 43.3), Shaman Fire Tar, 436 A | Rats 10-13, boars/bears/lurkers 10-12. 86614 is the best XP per minute in the zone (no fight). |
| Ironband's camp (first visit) | 13.7 | 13.7 | 298, 436 T (do **not** take 297 yet) | Road passes Cliff Lurkers (18) around 59, 64: stay on the road. |
| Hearth, Ironforge by gryphon | 13.7 | 14.0 | 298 T → 301, 6387 → 6391 → 6388 → 6392, 301 T → 302, 2039 (Find Bingles, 270 XP), train, Warrior 1681 T → 1682, Paladin 2999 chain | Honor Students pays the flights. |
| Excavation escort | 14.0 | 14.1 | 302 T → 273 → 454 → 309 | Miran's escort, Dark Iron ambush is weak. |
| Farstrider Lodge, east shore, Bingles | 14.1 | 15.0 | 257 → 258, 385, 86758 (F), 2039 T → 2038 | Do this at 15 if possible: Elder Mountain Boars are 16-17. 258 is optional at 14 (12-min timer). |
| Stonesplinter Valley (south) | 15.0 | 15.3 | 263, 86585 (F), 217, Shaman 94466 T → 94467 → 94468 | Grawmug 17 + Gnasher 16 + Brawler 16 come as three (not elite): optional below 16. |
| Dam (needs 16) | 16 | 16 | 250 → 199 | Only if 16. Leave 161 onward (Dun Modr, Wetlands). |
| Ironband's dig site (last) | 15.5+ | 15.8 | 297, 86613 (F) | Optional; Geomancers 17-18 and Diggers 18-19 are +2/+3. Pull singles at the edge; skip Berserk Troggs. |

Cut in Loch Modan: 255 Mercenaries (ogres 18-20), 256 WANTED: Chok'sul (**elite** L22), 271/531 Vyrin's Revenge
(Ol' Sooty is an **elite** L20), 161/274/278/280/283 (A Dark Threat Looms after 199: Dun Modr in the Wetlands, a
Mo'grosh ogre, L18-20), 86776 Ingredients for the Forge (F, 10 Bronze Bars, L30), 1655 / 94616 / 94495+ (L20+).

Elites and named mobs (from our npc data): Bingles Blastenheimer is a friendly L16 NPC, not a fight. The only Loch
Modan elites in reach are Chok'sul (22) and Ol' Sooty (20): skip both. Daggerfang (15) is not elite but roams the
east shore (355 spawn points in our data, 54-69 x, 30-58 y). Headsplitter (15-17) is summoned by the banner in
86585. In Dun Morogh, Vagash and Old Icebeard (both 11) are elites; Mangeclaw, Vejrek (11), Frosthowl (9), Avala (8)
and the Snow Leopard Prowler (6) are not.

### Hall of Thanes (13-18, under Ironforge): optional dungeon block, not solo

| Id | Quest | Giver / where | Turn-in | XP (data / web) | Notes |
|---|---|---|---|---|---|
| 96391 | Underground Map | item Dark Iron Map (Dark Iron Spy, Captain Beld) | Earthseer Farsen, Dun Morogh 64.9, 58.5 | 1,050 / 1,050 | Map drops while doing 96390. Anecdotal: 2-10 spy kills. Not tradeable (reported). |
| 96393 | Old Ironforge Incursion | Earthseer Farsen | King Magni, IF 39.1, 56.2 | ? / 3,200 live (4,950 beta) | Head of Durgen Dirgehammer (last boss). |
| 96403 | Important Heirlooms | Thom Filch, IF 32.2, 44.5 (Old Ironforge, in front of the portal) | Thom Filch | ? / unknown | 8 Dwarven Heirlooms inside. |
| 96394 | The Restless Dead | Afadra Dunwall, **Old Ironforge, top of the stairs above Thom** | Afadra | ? / 1,050, 2,300 or 3,550 (sources differ) | 15 Enraged Apparitions, 10 Tormented Souls, plus "the spirit of Anvilmar". |
| 96395 | An Ancient Grudge | Ghostly Attendant, inside | Ghostly Attendant | ? / unknown | Faldrim Anvilmar (first boss). |
| 98423 | The Treaty of Understanding | tablet in the last vault (item 281030) | King Magni | ? / 2,550 | Everyone loots their own tablet. |

- **Verified:** the dungeon exists, 13-18, under Ironforge (Blizzard dungeon post per the Gemini report; every guide).
- **Entrance (reported, sources agree on the path, not the numbers):** enter the High Seat (wow.gg: IF 39.4, 55.8),
  take the left corridor into Old Ironforge, follow the lower path to the portal. Thom and Afadra stand by the portal.
- **Belongs on the route as optional (`dungeon`), not on the solo line.** It is a 5-player dungeon of elites. The
  quests are worth roughly 9,000-14,000 XP plus kills (sources disagree), which is exactly the 16→17 gap.
- **When:** at the end of Loch Modan, on the way to the tram (no extra travel; level 16-17 is inside 13-18, quests
  are L15-16 so full XP). Picking up 96403/96394 at the Honor Students visit (14) is also fine, but they then sit in
  the log for a long time.
- The kill-XP rule (no kill XP when a party member is more than 12 levels above the mob) and the 5 entries per hour
  cap are from the Gemini report (hotfixes 13-20 Nov), labelled mixed there. Dungeon-XP numbers contradict each other:
  "kill XP 60% of Classic" (Gemini), "+50% enemy XP on 8 Nov" (foreverchanges.pro), "dungeon quests 50% less extra
  XP, 1 Oct" (frostyboost). **Unknown** which is current.

---

## 3. Forever changes in these zones

### New quests (all in our data, `forever: true`)

- **Coldridge Valley:** 98581 Archaic Rune (Dwarf Shaman), 98574 Hallowed Memorandum (Gnome Priest), 94373 → 94374 →
  94375 Call of Earth (Dwarf Shaman; 94472 Earth Sapta is the repeatable refill), 97277 Grund and Gozwin, 96628 The
  Adventurer (camping breadcrumb from Thalos).
- **Kharanos:** 96608 The Great Outdoors, Camping 101 (96629 Cooking, 96047 First Aid; 96046 Mining → Yarr, 96044
  Blacksmithing → Tognus, 96058 Engineering → Bronk in Kharanos; 96050 Fishing → Paxton Ganter at Iceflow Lake
  35.5, 40.2; Herbalism, Skinning, Tailoring, Leatherworking, Alchemy, Enchanting → Ironforge trainers), 98322 → 98319
  → 98323 Secure the Mountain, 98321 Flintfire's Shipment, 99158 Dawn in the Mountains (one search summary called it
  an old quest; our data and Wowhead Forever list it as new), 94824 Confounding Flash (Gnome Priest, Maxan → Mims).
- **Misty Pine Refuge (new hub, Father Gavin 57.7, 44.9):** 99159, 99160 → 99161, 99162.
- **Brewnall:** 98326 Frosthowl.
- **Ironforge:** 95041 Data Hoarders (cards in snowdrifts outside Gnomeregan), 97263 (cut), Hall of Thanes quests
  96403, 96394.
- **East:** 95212 Never Saddle on Quality, 95213 → 95214 Stolen Blasting Powder, 95217 The Quarry's Smith, 96408 →
  96392 → 96390 (Earthseer Farsen), 96391 → 96393.
- **Loch Modan (6 new, matches the "6 new quests" guide):** 86667 Snowbound, 86614 Silver of the Waves, 86758 Twisting
  the Knife, 86585 Banner of the Fallen, 86613 Excavation Tools, 86776 Ingredients for the Forge.
- **Shaman in Loch Modan:** 94466, 94467, 94468 Call of Fire (Braldir Ashmantle 32.2, 66.0; brazier 31.8, 64.5;
  hand-in Bruegs Kindleborn, Dun Morogh 87.9, 44.8). Call of Water 94494 starts at 20 and points back to Norric
  Lochthane in Loch Modan (41.8, 19.1): outside this part.

### Hotfixes

| Fix | Label | Effect on the route |
|---|---|---|
| Ammo for Rumbleshot (5541): loot could not be seen when you interacted right after another player | **Verified** (Blizzard post 24315281 and mirrors). The plan's "9 November" date is not certain: the post is a rolling page | Keep 5541. Reword the tip: if the crate looks empty, wait a moment and loot again. |
| Gol'Bolar Quarry troggs respawned too quickly: fixed | **Verified** (same post) | Fewer free extra troggs at the quarry; the grind top-up there is a little slower. |
| Never Saddle on Quality (95212): more spawns and drops | **Verified** (same post, 20 and 25 Nov copies) | Keep 95212. |
| Confounding Flash usable in Shadowform (11 Nov) | Reported (fan sites) | None. |

### 79365 "With Wind Beneath Your Wings": not a Dwarf Shaman quest

- In our **Horde** data (`content/questie-db`) 79365 is a level 40 Shaman quest, races 34 (Orc, Tauren), from
  Bath'rah the Windwatcher in Alterac Mountains to Rau Cliffrunner at Freewind Post. Wowhead Forever and the forum
  report agree. The report is from a level 40 player who got "not high enough level" at the turn-in; databases list
  a level-100 minimum. Bug: **reported** (one forum thread, one data-project PR, which later left it unchanged).
- It is part of the Horde Call of Air chain. Our Alliance data does not have it, correctly. The Dwarf Shaman air
  quest is **94789 Call of Air** (L30, Eldrun Stormbreaker in Ironforge).
- So the Gemini report and `data-doubts.md` filed it under the wrong race and zone. Remove the 79365 tip from the
  plan's last Dun Morogh step, and move the `data-doubts.md` row to the Horde 30-40 notes.

### New class and race combos here

- **Dwarf Shaman** (verified, Blizzard). Trainers: Teo Hammerstorm (Anvilmar 28.8, 66.2), Ingrid Dunwald (Kharanos
  47.6, 52.0), Eldrun Stormbreaker (Ironforge 47.1, 13.8). Chain: 98581 → 94373 (Iceclaw Bear Pendants from
  Frostmane Troll Whelps/Novices) → 94374 (drink Earth Sapta at the Spirit Stone 24.8, 61.9) → 94375 (Rough Quartz)
  = Earth Totem at 4. At 10: 94449 (any of the three trainers) → Bruegs Kindleborn (cave above South Gate Outpost,
  path from about 86.7, 47.0, reported) → 94465 → Braldir in Loch Modan → 94466 (Reagent Pouch from Stonesplinter
  Seers; **Fire Tar from Tunnel Rat Geomancers in the Silver Stream Mine**: reported by three guides, but our data
  lists only Barrens Razormane mobs for Fire Tar, a data hole) → 94467 (Minor Manifestation of Fire, L12) → 94468
  back to Bruegs in Dun Morogh = Fire Totem. 94466-94468 are L14 quests (980 + 1,250 + 1,250 XP).
- **Gnome Priest** (verified). 98574 at 1, 5626 → 5625 at 5 (Maxan Anvol, Kharanos; races Dwarf/Gnome in our data),
  94824 Confounding Flash at 10 (Maxan → High Priestess Mims, Mystic Ward IF 24.6, 10.0; 94817 is the same quest
  taken from Mims directly), 94818 Contingency Plan at 20 (Mims).
- Human Hunter is new but does not start here. Dwarf Hunter (classic) keeps 6064 → 6084 → 6085 → 6086.

### Camping, sleeping bag, Legacy

- Eric Brighthammer's camp (46.6, 53.9) by the Kharanos inn: 96608 gives the Boosted Rest buff. Rested XP from
  camping is real XP the worst-case walk ignores, so actual levels will run ahead of the walk.
- The Cozy Sleeping Bag chain starts in Westfall at 14 (79192, per the Gemini report). Not on this route. Say so in
  one line at most.

### Flight paths and the Ironforge timing

- Thelsamar (node 8, Thorgrum Borrelson 33.9, 51.0) flies to Ironforge (6), Menethil (7), Refuge Pointe (16) and the
  new Farholde Keep in the Riverglades (3276, `new_in_forever`). Only Ironforge is known at this point.
- **Get the Ironforge flight path (Gryth Thurden, IF 55.5, 47.7) on the first Ironforge visit at about 10.** In
  Classic the start tables are said to give Dwarves and Gnomes Ironforge for free, but I found nothing that confirms
  this for Forever (**unknown**). Honor Students (6391) needs a flight Thelsamar → Ironforge at 13-14, so the step is
  cheap insurance. Today it is balanced-only, and the speedrun line flies to Ironforge without it.

---

## 4. Exit and hand-over

### Dun Morogh → Loch Modan (inside this part)

| Fact | Value |
|---|---|
| Place | South Gate Outpost (Mountaineer Barleybrew 86.3, 48.8), then the tunnel east to Algaz Station, Loch Modan |
| Level | 12.0 (walk 11.9 before a short Backbreaker top-up) |
| Hearthstone | Kharanos (Innkeeper Belm) |
| Flight paths | Ironforge |
| Quests carried | 414 Stout to Kadrell (Kadrell, Thelsamar 32.6, 49.7); Shaman 94465 (Braldir 32.2, 66.0); Warrior 1681 (Umbral Ore → Tormus Deepforge, IF); if the map dropped, 96393 Old Ironforge Incursion (Magni, after the dungeon) |

The `lochmodan-12-17` arrival step: "You come from: South Gate Outpost in eastern Dun Morogh, level 12 or better.
Get there: through the tunnel to Algaz Station, then the road south to Thelsamar. With you: 414 (and the class
quests above); hearthstone in Kharanos; Ironforge flight path. First: Mountaineer Stormpike at Algaz Station, then
town stop in Thelsamar." The checker already reports the missing arrival step.

### Loch Modan → the meeting point

**Where:** Ironforge → Deeprun Tram (Tinker Town) → Stormwind Dwarven District → Stormwind flight path (Dungar
Longdrink 71.3, 72.2) → Elwynn road east → Lakeshire (`redridge-17-20`).

Why not the alternatives:

| Option | Verdict | Reason |
|---|---|---|
| Wetlands via Dun Algaz or Menethil | No | Quests start at 18-21 required level (98459, 98461, 98197, 469), mobs 20+. A spike at 16-17. Wetlands belongs after 20. |
| Westfall | No | Built for 12-17 Humans; a Dwarf arrives as it ends. Quests would go gray or green. |
| Darkshore via the Menethil boat | No | Same problem (12-17), and the walk to Menethil crosses the Wetlands. |
| Redridge via the tram | **Yes** | Redridge has 15-17 quests (116, 129, 3741, 125, 244, 246, 98407) next to Lakeshire. It is the shared meeting point already. Stormwind turn-ins on the way: 1338, 2041, Priest 5639, Warlock 1715 → 1688 (Surena Caledon in Elwynn is on the road). |

**Level:** with dungeons on, the Hall of Thanes brings the Dwarf/Gnome start to about 17-18. With dungeons off,
the honest number is **about 16**. Two ways to settle it (an owner decision):

1. **Recommended:** let this start join Redridge at 16. Give `redridge-17-20` an `enterLevels` value for the
   `dunmorogh-1-12` start and a short `start`-filtered low part, using its 15-17 Lakeshire quests first
   (ROUTE_CONTINUITY "When starts join at different levels"). No spike: Lakeshire mobs are 15-17.
2. Keep "17 or better" and grind about 16,000 XP in Loch Modan (about 120 kills). This breaks rule 4. Not advised.

**Hearthstone:** Thelsamar. Do not hearth at the end. Walk from Stonesplinter Valley or the dig site to Thelsamar and
fly to Ironforge. `redridge-17-20` sets a new home in Lakeshire. **Flight paths on leaving:** Ironforge, Thelsamar;
Stormwind is learned on arrival (`redridge-17-20` step `fp 352` is already its first step). **Carried:** nothing if
1338/2041/5639/1715 are handed in at Stormwind; Warlock 1688 if not done in Elwynn.

---

## 5. Concrete changes to the plans

### 5.1 Both plans

- Merge `@b` / `@s` into one route (CLAUDE/ROUTE_STYLE: one route). Keep step ids that still have a job.
- Add arrival steps: `lochmodan-12-17` (from South Gate, above). `dunmorogh-1-12` is a level-1 guide and needs none.

### 5.2 `dunmorogh-1-12`

1. **Move segment `04-misty-pine-refuge` before `03-brewnall-and-the-west`.** 99158 is already accepted at the end of
   segment 02. Brewnall then starts at ~8.5 instead of 7 (Leper Gnomes 8-10, Gibblewilt 11). Scratch walk: 412 done
   at 8→9, 287 at 9.
2. Put `312` (Tundra's stash) after 315/412 in the west, and add the tip that Old Icebeard is an **elite** L11.
3. Make `314` (Vagash, elite) `optional` with a one-line cost, or cut it.
4. **Remove `A 96394` from segment 07** (and its tip "Afadra camps beside Tundra MacGrann"). Several guides put
   Afadra in Old Ironforge above the dungeon portal. Our data puts her at Dun Morogh 34.58, 51.65, right on Tundra
   MacGrann (34.6, 51.6). That looks like an Old Ironforge position filed under Dun Morogh. Add it to
   `data-doubts.md`. Pick 96394 up next to Thom Filch in the Hall of Thanes block.
5. Make segment `06-ironforge` part of the one route (not `"routes": "b"`): `fp 1573`, `T 291`, `A 95041`, and the
   class turn-ins, including Gnome Priest `T 94824`. Make sure the player is level 10 first: the scratch walk
   reaches Ironforge at 9.6, so keep a "kill until 10" line at the refuge or do the eastern trainers first.
6. Replace the tip on the `T 94449; A 94465` step: remove the 79365 sentence. 79365 is a Horde L40 air quest; the
   Dwarf air quest is 94789 at 30.
7. Reword the 5541 tip (section 3 hotfix table).
8. Optional `prof` lines: Camping 101 Mining (96046, Yarr, Kharanos), Fishing (96050, Paxton Ganter by Brewnall),
   Skinning/Herbalism (96056/96055, Ironforge, on the IF visit). 270 XP each if you have the profession.
9. End: `xp 12 1118` for everyone (not speedrun only), with the target "kill Rockjaw Backbreakers until 12.0".
10. Update `carry`: `[414, 94465, 1681]` plus 96393 (dungeons, when the map dropped).

### 5.3 `lochmodan-12-17`

1. New segment order (section 2 table): 01 Algaz/Thelsamar → 02 southern tower → 03 north (mine) → **new short
   segment: Ironband's camp (A 298, T 436)** → 05 Ironforge errands (add `A 2039`) → 06 escort only (302 → 273 → 454
   → 309) → 04 Farstrider Lodge + Bingles (`T 2039; A 2038`) → 07 Stonesplinter Valley → 08 dam (only if 16) →
   dig site (297, 86613, optional, last) → Ironforge (Hall of Thanes) → Stormwind.
2. Move `A 436` to Thelsamar at the end of segment 03 and turn it in on the first Ironband visit. Do not accept
   297 until the end.
3. Mark `258` A Hunter's Challenge optional below 15 (Elder Mountain Boars 16-17).
4. Mark `217` (Grawmug + two guards, all at once) optional below 16.
5. Hall of Thanes block: replace the `at: [32.2, 44.5]` placeholder text with the High Seat → Old Ironforge path.
   Pick up 96403 and 96394 there. Change the `T 96394` tip: Afadra is by the portal, not west of Kharanos.
6. Replace `xp 17 1192` (dungeonsOff) with the owner's choice from section 4. If the start joins Redridge at 16,
   delete it.
7. Do not hearth at the end (`hs Thelsamar` in segment 09). Walk to Thelsamar and fly. Shamans walk the Algaz tunnel
   to Bruegs (94468) and on to Ironforge.
8. Warlocks: `A 1715` stays in Ironforge at the end. Add a line: Surena Caledon (1688) is on the Elwynn road to
   Redridge. The Voidwalker comes at about 16-17 on this route; that is a known cost of staying in Dun Morogh.

---

## 6. Open questions (in-game only)

1. Afadra Dunwall: Old Ironforge (guides) or Tundra MacGrann's camp (our data)? Record her real map and position.
2. Do Dwarves and Gnomes start with the Ironforge flight path in Forever?
3. Hall of Thanes quest XP on live (96393, 96394, 96395, 96403, 98423); our data has none.
4. Dark Iron Map (274268) drop rate from Dark Iron Spies while doing 96390, at 10-11.
5. Does Old Icebeard (elite) wake when you loot MacGrann's Meat Locker at level 9?
6. Fire Tar (94466) source for Alliance: Tunnel Rat Geomancers? Fix the data hole.
7. Real Loch Modan exit level for a normal solo player (with camping rest and the kills made on the way).
8. Is the Bruegs Kindleborn cave reachable from the Loch Modan side, or only from the Dun Morogh side of the tunnel
   (guides disagree)?
9. Can a level-16 player solo the dig site's Geomancers and Diggers (+2/+3) without deaths?
10. Which dungeon-XP hotfix is current (60% of Classic kill XP vs +50%)?
