# Human route research: Elwynn Forest 1-12 and Westfall 12-17 (WoW Forever, Dec 2026)

Scope: `staging/alliance/plans/elwynn-1-12.json` and `westfall-12-17.json`, up to the point where a Human leaves to
meet the other races (`redridge-17-20`). Every id, NPC and coordinate below was checked in `content/questie-db-alliance`
(catalogs: `elwynn-forest.md`, `westfall.md`, `stormwind-city.md`) and, for flights, `content/flight-paths/`.
Levels are from the walk of `build_pack.py -v --check` (worst case, no rested XP) unless marked otherwise.

Labels: **verified** = Blizzard post, or several independent sources plus our data. **reported** = one source or forum.
**unknown** = nothing reliable. **data** = our QuestieDB/client export only.

---

## 1. Sources read

Network note: `WebFetch` could not reach `us.forums.blizzard.com` or `worldofwarcraft.blizzard.com` from this
container (host does not resolve). Blizzard posts were read only through search-result summaries, so nothing below is
"verified" on a Blizzard post alone. The rest was read through WebSearch summaries of these pages.

| URL | What | Version | Trust |
|---|---|---|---|
| content/questie-db-alliance, content/flight-paths | our quest/NPC/object/item data, client flight table | Forever | high (source of truth) |
| https://warcraft.wiki.gg/wiki/Rediscovering_the_Light | wiki page for the quest | Forever | medium-high |
| https://us.forums.blizzard.com/en/wow/p/30786304 (and /t/2403040/5) | "WoW: Forever Hotfixes" forum copy (via search summary) | Forever | high source, read second-hand |
| https://www.warcrafttavern.com/forever/news/voidwalker-health-increased-wow-forever-hotfixes-for-november-6/ | hotfix roundup | Forever | medium |
| https://allthings.how/nibbled-on-book-in-wow-forever-how-to-start-and-complete-the-quest/ | Northshire book chain | Forever | medium |
| https://gamer-guides.com/warcraft-forever/shhh-were-hunting-kobolds/ , https://gamer-guides.com/warcraft-forever/book-return/ | book chain steps | Forever | medium |
| https://warcraft.wiki.gg/wiki/Josephine_Carson , https://www.u4n.com/news/wow-forever-hunter-first-pet.html , https://www.icy-veins.com/wow-forever/hunter-class-quests | Human Hunter taming chain | Forever | medium (icy-veins page has duplicate rows) |
| https://warcraft.wiki.gg/wiki/Croaky | Croaky (elite 11) | Forever | medium |
| https://leprestore.com/services/wow-forever-elmpaw/ | Elmpaw (elite 12) | Forever, commercial | low |
| https://www.warcrafttavern.com/forever/guides/cozy-sleeping-bag/ , https://www.icy-veins.com/wow-forever/sleeping-bag , https://mobalytics.gg/wow-forever/quests/how-to-get-the-cozy-sleeping-bag-in-wow-forever-rampagewow , https://wow.gg/guides/cozy-sleeping-bag , https://warcraft.wiki.gg/wiki/...and_that_note_you_found_(Alliance) , https://kotaku.com/how-to-get-a-sleeping-bag-in-world-of-warcraft-forever-2000755167 | Cozy Sleeping Bag chain | Forever | medium; Kotaku contradicts itself |
| https://www.icy-veins.com/wow-forever/deadmines-quests , https://mobalytics.gg/wow-forever/dungeons/the-deadmines-dungeon-guide , https://warcraft.wiki.gg/wiki/A_Dynamite_Plan , https://www.method.gg/wow-forever/dungeons/the-deadmines | Deadmines quests, Alba chain | Forever | medium |
| https://allthings.how/wow-forever-testing-the-wells-quest-walkthrough/ , https://allthings.how/the-state-of-the-mines-walkthrough-in-wow-forever/ , https://warcraft.wiki.gg/wiki/Murloc_Gills | Alba Fairmoon chain | Forever | medium |
| https://games.gg/world-of-warcraft/guides/wow-forever-elwynn-forest/ , https://games.gg/world-of-warcraft/guides/wow-forever-westfall-guide/ | zone guides | Forever (says it assumes Classic levels) | low-medium |
| https://wow.gg/guides/wow-forever-leveling-alliance , https://mobalytics.gg/wow-forever/guides/zone-map-level-ranges , https://www.warcrafttavern.com/forever/guides/leveling/ | zone order 12-20 | Forever | medium |
| https://www.warcrafttavern.com/forever/guides/class-trainers/ | trainer locations | Forever | medium |
| https://us.forums.blizzard.com/en/wow/t/leveling-as-alli/67444 | sample Alliance route 11-23 | Classic Era | used for order only |
| https://www.warcrafttavern.com/wotlk/guides/alliance-leveling-12-15/ (and -15-20, -20-23) | Westfall 12-15 → Loch Modan 15-20 → Redridge 20-23 | Wrath Classic | order only |
| https://www.curseforge.com/wow/addons/joanasguides , https://www.wow-pro.com/?p=2584 , https://kami-labs.fr/en/wow-forever/mise-a-jour-restedxp-wow-forever/ | Joana / WoW-Pro / RestedXP existence and scope | Classic / Forever | could not read their order; not used |
| https://allthings.how/?p=349542 , https://warcraft.wiki.gg/wiki/Flight_path/Eastern_Kingdoms | flight masters | Forever / retail | low; our client table wins |
| `staging/alliance/research/gemini-report.md` | earlier deep-research summary | Forever | low (two of its Elwynn/Westfall claims are wrong, see §3) |

---

## 2. Recommended route

### 2a. The big decision: Westfall first, no Loch Modan detour, leave Westfall at about 16

What the guides agree on (Forever and Classic): Humans go Elwynn → Westfall, then Redridge (wow.gg, games.gg,
mobalytics); the Classic and Wrath guides insert Loch Modan at 14-16 or 15-20 and come back to Westfall around 18 for
the Defias chain and the Deadmines (blue-forum sample route, Warcraft Tavern Wrath). Nobody sends a Human to Loch Modan
or Redridge before Westfall at 12.

What our data says:

- Westfall's normal mobs at the first hubs are 10-13 (Young Fleshripper 10-11, Coyote 10-11, Smuggler 11-12,
  Harvest Golem 11-12, Young Goretusk 12-13, Trapper 12-13). That fits a level 12 arrival exactly.
- Redridge's first quests are L15-17 (244, 246, 98407, 129, 3741) with req 11-12; Loch Modan is the Dwarf/Gnome
  12-17 pack. Going to either at 12 wastes Westfall's 12-15 quests, and Loch Modan costs a tram ride plus the Dun
  Morogh walk (Thelsamar is not a flight the Human has).
- Westfall runs out of good quests around 15.5-16: everything left is L17-20 in Moonbrook, the Dust Plains or the
  south coast (14, 152, 104, 65 chain, Deadmines). The current plan therefore ends with `xp 17 122`, a grind from
  ~16.1 to 17 on Defias Highwaymen (17-18). That is about 100 kills at ~135 XP each, far over the ROUTE_STYLE limit
  of ~40, and on mobs at player +2.

**Recommendation:** keep Elwynn → Westfall → Redridge. Do not add a Loch Modan detour (travel cost, and it doubles a
pack the Dwarf/Gnome line owns). End Westfall at **~16.3-16.5** with the extra cheap Stormwind XP listed below, carry
**65 The Defias Brotherhood** to Lakeshire, and let `redridge-17-20` take Humans at 16 (its first ring is L15-17
gnolls; arrival at 16 passes the spike rule). The Redridge pack must then accept a level-16 Human arrival (hand-over
note, §4). If the Redridge owner refuses 16, the fallback is a short top-off (≤40 kills) on Defias Looters/Pillagers
(13-15) in the Dagger Hills, not Highwaymen.

**Label: guide agreement verified (several sources); the 16 exit is our own data argument.**

### 2b. Elwynn Forest 1-12

Hub levels from the walk (class-less): Northshire 1→6.0, Goldshire/Crystal Lake 6→7.0, south farms + Fargodeep
7→8.5, eastern Elwynn 8.5→10.4, Goldshire again 10.4, Westbrook 10.8→11.1, Stormwind 11.2, final east + south
sweep 11.3→11.8, top-off to 12.

**Northshire (1 → 6).** Keep: 783, 5261, 33, 7, 15, 21, 54, 18, 3903, 3904, 3905, 6, class letters 3100-3105 and
Forever **92479** (Hunter), Warlock 1598, Forever book chain **91741 → 92124 → 91743 → 91745 → 91752 → 91758 →
91772**, Camping breadcrumb **96627**, 2158, Priest 5623. All XP-positive and on the same mobs (kobolds, Thugs). The
book chain adds ~1,000 XP for no extra ground (Stolen Books drop from Vermin/Workers/Laborers you already kill;
Shinyfinder Narf is in Echo Ridge Mine where 21 sends you). 91772's tracks lie along the road south (13 spawns at
~45,56), so it costs nothing on the way to Goldshire. Note: the Nibbled-On Book is a drop (item 247834 from Kobold
Vermin/Workers/Laborers), so the step must say "loot it when it drops", not "go get it".

**Goldshire + Crystal Lake (6 → 7).** Keep: 54, 91772 → **91775**, 62, 2158, `home 295`, 60, 47, 5624 (Priest),
Camping **96627 → 95998 → 96626** (Cooking; exclusive with the other Camping 101 paths), Forever Crystal Lake set
**99127 → 99128 → 99129 → 99130 → 99131** and **99143** (Jason Mathers 47.5,62.2 / Lee Brown 47.6,62.3 /
Remy 42.1,67.3). 99128 alone is 630 XP on murlocs 6-7 next to town.

**Stonefield, Maclure, Fargodeep (7 → 8.5).** Keep: 85, 86, 84, 87, 106, 111, 107, 88 (accept), 47, 60, 62,
**91775** (Nimsy, data says rank 1 elite L6 at 41.6,79.9; reported "elite" by gamer-guides; at 7-8 it is soloable),
99130 (Duskweed 38,86 + Animal Blood from Stonetusk Boars, same field as 86). Then Goldshire: 62→76, 47, 60→61,
91775→**91777**, 107→112, 40→35.

**Eastern Elwynn (8.5 → 10.4).** Keep: 112, Forever Tower of Azora set **91723 → 91724**, **91725**, Eastvale set
**91733**, **91732**, classic 35 → 37 → 45 → 71, 52, 83, 5545, 88 (Princess 69.7,79.3, level 9). 91777's books also
drop from Kobold Geomancers (data), so Yip and Mother Fang (both rank 1 in data) are not required.

**Change: do not hearth out of the east.** Walk west on the road and step into Northshire at the valley entrance to
hand **91777** to Brother Paxton (49.6,40.4; 790 XP at ~10), then continue south to Goldshire. This removes the
whole Northshire leg from the current segment 08 and keeps the hearthstone for later.

**Goldshire at 10.** T 39, A 59, T 76 → A 239, T 112 → A 114, A 109, train, class breadcrumbs (1638, 1860, 1685, 2205,
94774). Hunters: **94792 → 94863 → 94864 → 94793** (see §3). Paladins: **2998** needs level 12 (see §4).

**Stormwind at ~10.5-11 (class trip).** Walk the road north-west to the gate. T 61 (Morgan Pestle 63.2,74.4),
`fp 352` (Dungar Longdrink 71.3,72.2; the only flight path a Human can have in Elwynn, **verified** by the client
flight table: there is no Goldshire or Eastvale flight point in Forever). Class quests: Warrior 1639 → 1640 → 1665 →
1666; Mage 1861 (Mirror Lake, outside the gate); Rogue 2205 → 2206; Warlock 1685 → 1688; Priest 94774. Optional
cheap city XP that needs only req 9: Forever **97220 → 97222** (Philmor at the harbor 30.5,28.8 → Trias Cheese,
810 XP). Do not do Deeprun or Hall of Thanes here (too low).

**Second east loop + south sweep (11 → 11.8).** Back down to Goldshire and east: T 59 (Sara), A/T **46** (Guard
Thomas; murlocs 9-10 south of the bridge), Warrior 1667 (Haggard 84.6,69.4), Warlock 1688 (Surena), Hunters finish
taming if not done. Hearth to Goldshire, then south: T 114 (Maybell 43.1,89.6), T 88 (Ma Stonefield 34.7,84.5), west
to Westbrook: 239 → 11 (Riverpaw Runts/Outrunners 8-10), optional 176 Hogger.

**Exit (12).** Top off to 12 on Riverpaw Outrunners (9-10) at Forest's Edge, which is on the way, then cross the
bridge into Westfall. That is ~17 kills in the walk (11.76 → 12), inside the limit.

**Cut or optional in Elwynn:**

| Id | Quest | Why |
|---|---|---|
| 176 | WANTED: "Hogger" | elite 11 (data rank 1), groups only; optional |
| 91740 | Croaky's Head | Croaky is elite 11 (data rank 1; wiki agrees); ends at Ridgepoint Tower 84.8,79.3, far south-east; cut |
| 91746 | Elmpaw's Head | Elmpaw is elite 12 (data rank 1), north-east Elwynn; cut |
| 123 → 147 | The Collector / Manhunt | Gold Pickup Schedule is a rare drop from Riverpaw Runts/Outrunners/Hogger; Morgan is at 71.1,80.7 (east). Optional: only if the schedule drops before the second east loop |
| 91751 | Rough Wolf Pelts | needs Skinning (requiredSkill 393); profession step only, on the east loop (Gray Forest Wolves 7-8, Prowlers 9-10), T Helene 46.2,62.2 |
| 91753 | An Enchanting Lesson | needs Enchanting; profession step only |
| 91738 | An Apple Treat | 630 XP, Sergeant De Vries (Westbrook 24.1,73.2); needs a Thunder Applejack from the Applejack Still (24.6,58.0) using Shiny Red Apples; drop counts unknown. Optional, in-game test |
| 184 | Furlbrow's Deed | Westfall Deed is a rare drop from Elwynn Defias; take it only if it drops (590 XP, turned in at Furlbrow, Westfall) |
| 1097 | Elmore's Task | 105 XP breadcrumb to Stormpike's Delivery (Loch Modan); cut |
| 332/333/334 | Stormwind errands | L2, near-grey by 10; cut |

### 2c. Westfall 12 → ~16.4

Mob levels (data, spawn centres): north half 10-13; Harvest Watcher **14-15** (46,37); Dagger Hills Looter 13-14 /
Pillager 14-15 (38-39,60); Gold Coast Riverpaw Miner 14-15 (30,48); Moonbrook Pathstalker 15-16, Knuckleduster 15-17,
**Highwayman 17-18** (road 47,77); west coast Murloc Warrior 15-16, **Murloc Hunter 16-17** (27,45); south coast
**Murloc Oracle 16-18, Tidehunter 18-19**; Dust Plains (south-east 57-64, 62-78) Riverpaw Bandit 16-17, Great
Goretusk 16-17, **Harvest Reaper 17-18, Riverpaw Taskmaster 17-18, Mystic 18-19**; Dust Devils **18-19** wander the
middle of the zone (y 22-74), Foe Reaper 4000 (20, rare) patrols the fields.

**Arrival: Furlbrow's camp (60,19) → Saldean's Farm (56,31) → Sentinel Hill (56,47).** A 64, 151, 36 (+T 184 if
carried); T 36 → A 38, A 22, A 9 (accept, do later), Forever **92909** (Ozwin 51.5,32.3); Sentinel Hill: T 109, A 12,
102, 153, Human-only 6181 (T at Thor) → 6281, Forever **92742**, **92744**, `fp 523` (Thor 56.6,52.6), `home 8931`
(Innkeeper Heather 52.9,53.7).

**North loop (12 → 13.5).** 22 + 38.1/38.3 (Young Goretusk 12-13, Young Fleshripper 10-11 round Saldean's), 92742
(wells: Molsen 46,38; Jansen 57,19), 12 (Trappers 12-13, Smugglers 11-12), 151 (oat sacks), 64 (wardrobe 49,19),
102 (Riverpaw Gnolls 11-12 at 49,15: paws drop from any Riverpaw), 92744 + 38.2 (north coast Coastrunners 12-13 and
Minor Oracles 12-14), 38.4 and 92909 on Harvest Golems 11-12 (45,43). **Change:** leave 9 (Harvest Watchers 14-15) for
the end of this loop at ≥13.5, or for the next loop at 14; at 12 it is a +3 spike. Turn in at Saldean's and Sentinel
Hill.

**Mines (14).** **92745** (Kobold Diggers 12-13 in Jangolode 45,20; Riverpaw Miners 14-15 at the Gold Coast Quarry
30,48), finish 9 on the way back. **Change:** make the treasure hunt (136-140) and Ozwin's follow-up (92910 → 92911)
optional-only; the footlocker (25.9,47.8) and the Crude Scope/Copper Modulator drops sit among Murloc Hunters 16-17,
a +3 spike at 14. 92910 is a drop-start (Precessive Autocognition Assembly) anyway.

**Dagger Hills and Moonbrook (14.5 → 15.5).** 13 (Looters/Pillagers 38,61), Forever **92747** (crates 43,69),
153 (Red Leather Bandanas drop from every Westfall Defias in our item data, incl. Trappers/Looters/Pillagers, so it
mostly fills on the way). Accept 103 at the lighthouse (30,86) only if the walk is safe; the south coast is 16-19.
Sleeping-bag pickup **79008** at the Burned-Out Remains (37.4,50.7), req 14 (§3). Hearth or deathskip to Sentinel Hill.

**Stormwind trip (~15.5).** `fly 523` → Stormwind: T 6281 → A 6261 → T 6261 (Dungar) → A 6285; Forever **92748 →
92750 → 92751**; A **399** (Baros Alexston 57.7,47.9); cheap city XP **97220 → 97222** if not done at 11, and
**97234 → 97237** (req 13; Roy Lewells 38.8,62.4 → library 75,30; 1,360 XP). Class: Warlock 1688/1689 if still open,
Rogue T 2206, Paladin 2998 → 1642 → 1643 → 1644 (Tome of Divinity, §4), Mage 1920 (req 15). Dungeons on: Deadmines
pickups **168** (Wilder Thistlenettle 70.3,40.8, req 14), **167**, **2040** (Shoni 62.6,34.1, req 15) and Alba's
**92749** (10 dynamite); Deeprun Tram → Hall of Thanes 96403/96395/98423 (13-18). Optional tram XP: **6661 → 6662**
Deeprun Rat Roundup (Monty, 1,000 XP; Monty has no coordinates in our data, needs an `at` and a test). `fly 352` back.

**Finish (15.5 → ~16.4).** T 6285, A 14, 103 (oil from Harvest Golems 11-12 at 45,43: collect it on the way, any
golem drops it), 399 (Alexston's chest 36,55; next to the 79008 remains), 14 (Highwaymen 17-18 + Pathstalkers +
Knuckledusters round Moonbrook: pull singly; +2 at 16). T 103, T 14, **A 65** (carry to Wiley in Lakeshire).
Fly to Stormwind, T 399, then walk the Elwynn road east to Redridge.

Walk XP check (my arithmetic on the current walk): the plan reaches L15 + 12,815 before its grind; +103, 14, 399
(3,800) = L16 + 2,215; + 97220/97222 + 97234/97237 (2,170) = **16.27**; + 6661/6662 (1,000) = 16.33. Real players
overkill objectives, so ~16.5 is the realistic exit. The Redridge turn-in of 65 adds 1,350 more.

**Cut in Westfall:**

| Id | Quest | Why |
|---|---|---|
| 152 | The Coast Isn't Clear | 7 each of Coastrunner/Warrior/Oracle/Tidehunter along the whole coast; Tidehunters 18-19 (+3 at 16) |
| 104 | The Coastal Menace | Old Murk-Eye 20; spike |
| 136-140 | Captain Sander's Hidden Treasure | map is a drop; Murloc Hunters 16-17 at the footlocker; four long legs; optional only |
| 92910/92911 | Harvesting the Harvesters 2-3 | drop start; Crude Scope from Murloc Hunters/Netters or Dagger Hills Defias; optional |
| 92109/92110 | My First Alchemy Set / Real Potion | Alchemy required (requiredSkill 171); Odd Child in the Moonbrook barn 42.8,72.8; profession step only |
| 93928 | Of Mice and Milk | ends at Hemet Nesingwary in Stranglethorn; 105 XP |
| 132-155, 166, 214 | rest of the Defias chain | needs 65 turned in in Redridge first; 155 is an escort; 166 is VanCleef. Belongs to a later Westfall/Deadmines return |
| 117 | Thunderbrew | repeatable, no XP |
| 92749 → 92752 → 92753 → 92819 | Alba's Deadmines end | needs 10 dynamite (sources disagree: Rough or Coarse) and a Deadmines run; dungeons-on only |

---

## 3. Forever changes in these zones

| Thing | Ids | What | Label |
|---|---|---|---|
| Northshire book chain | 91741, 92124, 91743, 91745, 91752, 91758, 91772, 91775, 91777 | Nibbled-On Book drop (Vermin/Worker/Laborer) → Daniel → 8 Stolen Books → Kelsey Fargo (Echo Ridge, also junior Mining trainer) → Narf's sack → Tordrin Sternblade → kobold tracks → Dughan → Fargodeep books + Nimsy → Rare Books back to Paxton. Book Return rewards a 6-slot Book Bag (reported) | verified (data + 3 guides) |
| Crystal Lake chain | 99127, 99128, 99129, 99130, 99131, 99143 | fishing traps, murlocs, bait (Animal Blood + 18 Duskweed), shiny junk | data |
| Tower of Azora / Eastvale | 91723, 91724, 91725, 91732, 91733, 91753 | Geomancers in Jasperlode, Rogue Wizards, gnoll-camp supplies, mining tools, washed-down tools; 91753 needs Enchanting | data |
| Rough Wolf Pelts | 91751 | Skinning-only (requiredSkill 393). Hotfix: the quest is now dropped automatically if you unlearn Skinning | reported (forum hotfix post via search summary) |
| "Rediscovering the Light" | not in our Alliance data | **Not an Elwynn quest.** It is the Forsaken Paladin quest (Aramis Hammerhand, Tirisfal, level 2); its hotfix fixed being unable to heal NPCs. The Gemini report filed it under Elwynn by mistake | reported (wiki + hotfix summary) |
| Rares with quests | 91740 (Croaky, elite 11), 91746 (Elmpaw, elite 12); Elder Finseer (rare 11, drops murloc fins for 46) | data + wiki |
| Apple still | 91736 (repeatable), 91738 | Applejack Still at 24.6,58.0; apples drop from several Elwynn mobs | data, details unknown |
| Camping 101 | 96627, 95998, 96626, 97915-97925 | breadcrumb from McBride after 21; Sam Sarsaparilla 44.9,63.4; the profession paths are mutually exclusive; Mining version is Night Elf/Gnome only in our data | data; Camping 101 Skinning needs Skinning (wowhead says 20, our data says 1) |
| Human Hunter | 92479, 94792, 94863, 94864, 94793 | Scribbled Letter → Tordrin Sternblade (Northshire stable 51.2,40.8; he is also the 91758/91772 NPC). At 10: Josephine Carson (Goldshire 41.1,66.2, Hunter trainer) gives the Taming Rod for a Rockhide Boar, then a Gray Forest Wolf, then a Young Forest Bear, each handed back to her; Training the Beast ends at Isaac Chan (41.8,66.4) | verified (data + wiki + u4n) |
| Westfall Alba Fairmoon chain | 92742, 92744, 92745, 92747, 92748, 92750, 92751, 92749, 92752, 92753, 92819 | wells → gills → mines → Moonbrook crates → Stormwind engineer + SI:7 detonator → 10 dynamite → Deadmines forge → detonate at the exit (38.7,83.7). Wiki: "Coarse" dynamite; our data: "Rough" | verified chain, item name unknown |
| Ozwin | 92909, 92910, 92911 | golem parts at Saldean's | data |
| Odd Child | 92109, 92110 | Alchemy-only, Moonbrook barn | data |
| Cozy Sleeping Bag | 79008 → 79192 → 79980 → 79974 → 79975 → 79976 | **Alliance** starts at the Burned-Out Remains (Westfall 37.4,50.7), req 14, quest **79008 "... and that note you found"**, which **ends in the Barrens** (46.4,73.9, the burnt tower). Stepping Stones (79192) is taken there for Alliance; the Westfall Nailed Plank (424010, 37.4,50.8) is the **Horde** pickup after their 79007. Then Stonetalon (Scramble), Wetlands (Stonewrought Dam), Arathi (Thoradin's Wall). The Gemini report's "Stepping Stones at the Alexston wagon" is the Horde side | verified (data + 4 guides; Kotaku contradicts itself) |
| Skyborne arrival | 98021, 93963 | Bolvar sends Skyborne to Sentinel Hill | data |
| Stormwind city | 97220/97222, 97234/97237, 95065 | cheap city XP; 95065's objects point at Western Plaguelands in our data (doubt) | data |
| Flight paths | Stormwind (352), Sentinel Hill (523), Lakeshire (931) | no Goldshire/Eastvale flight point in Forever | verified (client table) |
| Possible SoD leaks | Defias Scout 210549 (rank 1, 50,48 by Sentinel Hill), Harvest Reaper Prototype 210501 (18, Alexston 35,52), Aggressive Squashling, Silverspur, Fel Interloper, Undying Laborer, Horror of the Deep | flagged `forever: true` in our NPC data but look like Season of Discovery event/rune NPCs. If real, an elite sits next to Sentinel Hill and a level-18 mob next to the sleeping-bag pickup | unknown, test in game |

---

## 4. Exit and hand-over

**Elwynn → Westfall.** Place: Westbrook bridge into Westfall, level 12. Hearth: Goldshire (Lion's Pride Inn).
Flight paths: Stormwind only. Quests carried: **109** Report to Gryan Stoutmantle (Sentinel Hill), Rogue **2206**
Snatch and Grab (Shaw, Stormwind), Warlock **1688/1689** if not finished, optional **184** Furlbrow's Deed if it
dropped. The plan's end must be a travel step (walk the bridge to Furlbrow's camp 60,19), not the `xp 12 116` grind
west of Goldshire with Paladin text after it (ROUTE_CONTINUITY rule 4).

**Paladin 2998.** It needs 12 and starts only at Brother Wilhelm in Goldshire (41.1,66.0); 1642 starts from the
item 2998 gives, so the Stormwind half cannot be started without it. Put a Paladin-only step on the last Goldshire
visit ("if you are 12"), and a Paladin-only fallback on the Westfall Stormwind trip (Stormwind gate → Goldshire is a
short walk). Today the plan only tips it.

**Westfall → Redridge.** Place: Stormwind (flown from Sentinel Hill), then the Elwynn road east to Lakeshire.
Level: ~16.3-16.5 (walk), not 17. Hearth: Sentinel Hill. Flight paths: Stormwind, Sentinel Hill. Quests carried:
**65** The Defias Brotherhood (Wiley the Black, Lakeshire 21.4,45.4), **79008** sleeping bag (Barrens, 20-30 route;
one log slot for a long time, optional), Skyborne **93963** (already in the current carry list). Dungeons on: 168,
167, 2040 if the Deadmines run is moved into the Redridge pack.

Level spikes to avoid: Harvest Watchers before 13.5, Murloc Hunters/west coast before 16, the south coast (16-19)
before 17, the Dust Plains (17-19) at all in this pack, Moonbrook Highwaymen (17-18) before 15.5, Dust Devils
(18-19) wherever they wander.

---

## 5. Concrete plan changes

`elwynn-1-12.json`
1. Segment 04: replace the closing `hs Goldshire` with a walk west plus `T 91777` at Brother Paxton (Northshire),
   then on to Goldshire. Remove `T 91777` from segment 08.
2. Segment 05: Hunter tips. Rockhide Boars and Young Forest Bears both spawn just south of Goldshire (data:
   47.3,75.8 and 45.6,76.0), not "south-west of the Tower of Azora". Gray Forest Wolves start at 58.5,63 (east shore
   of Crystal Lake). Each tame goes back to Josephine before the next.
3. Reorder 05-09 into one line: Goldshire L10 → Stormwind (07, with `fp 352`, class quests, optional 97220/97222) →
   back east (46, 59, 1666/1667, 1688, Hunter leftovers) → hearth Goldshire (Paladin 2998 if 12) → 114, 88 south →
   Westbrook 239/11 (06, Hogger optional) → top-off on Riverpaw Outrunners → bridge. The Westbrook segment moves
   after Stormwind so the zone ends next to the Westfall bridge. `routes: "b"` markers go (one route).
4. Warlock 1689 moves to the Westfall Stormwind trip if 1688 is not finished before leaving Elwynn.
5. Add a Paladin-only `A 2998` step (§4). Add `start` filter text: none needed, this is a level-1 pack.
6. Optional steps: 91751 (prof: Skinning), 123/147 (drop), 91738 (test).
7. `carry`: add 184 only as optional drop-start; keep 109 and 2206.

`westfall-12-17.json`
1. Add arrival steps: one for `start: elwynn-1-12` (from the Westbrook bridge, level 12, hearth Goldshire, carrying
   109 / 2206 / 184) and one for `start: zephras-isle-alliance` (Stormwind, ~14, carrying 93963). The checker already
   fails on both.
2. Segment 02: move `C 9` after `C 12` / `C 102` / `C 92744`, or into segment 03 (Harvest Watchers 14-15).
3. Segment 03: mark 136/138/139/140 and 92910/92911 optional with a spike note (Murloc Hunters 16-17), or cut.
4. Segment 04: add `A 79008` at the Burned-Out Remains (37.4,50.7) as optional, and put it in `carry`.
5. Segment 05: add 97220 → 97222 and 97234 → 97237 (Stormwind, req 9 / 13); optional 6661 → 6662 on the tram walk
   (needs `at`, Monty has no data coordinates); Paladin `A 2998` fallback.
6. Segment 06: replace `xp 17 122` with the turn-ins and `A 65` (carry), and a short "kill to 16.5 on Looters/
   Pillagers" only if needed. Set `levels` to [12, 16] (or [12, 17] only if the Redridge owner insists) and update
   `redridge-17-20`'s arrival and `enterLevel` for Humans to 16.
7. Fix the segment-04 tip for 103: the oil comes from any harvest golem, so collect it in the north loop (Harvest
   Golems 11-12) before the lighthouse visit, and give the lighthouse only one visit if possible (accept + turn in
   needs two; place the accept on the Moonbrook loop).
8. `carry`: 65, 79008 (optional), 93963 (Skyborne).

Hand-over notes for `redridge-17-20`: Humans arrive at ~16 from Stormwind with 65 for Wiley the Black; the Lakeshire
flight path is new for them; the Deadmines quests (168/167/2040, Alba's 92753) and the rest of the Defias chain
(132 → 135 → 141 → 142 → 155 → 166) need a later Westfall return, which belongs to whichever pack runs the Deadmines.

---

## 6. Open questions for an in-game test

1. Nibbled-On Book drop rate and Stolen Book drop rate: how many kobolds does 91741 + 91743 take?
2. Is Nimsy (91775) elite in Forever, and soloable at 7?
3. Are Mother Fang and Geosculptor Yip elite? Do Kobold Geomancers really drop both Rare Books (91777)?
4. Can the Hunter tames be done in one trip (does Josephine hand out the next rod immediately)? Time the 3 round trips.
5. An Apple Treat (91738): how many Shiny Red Apples, and from which mobs, for one Thunder Applejack?
6. A Dynamite Plan (92749): Rough or Coarse Dynamite?
7. Is Deeprun Rat Roundup (6661) still in Forever's tram, and where does Monty stand?
8. Do the SoD-looking NPCs (Defias Scout elite at Sentinel Hill, Harvest Reaper Prototype at Alexston, Fel
   Interlopers on the west coast) exist in Forever?
9. Real level on leaving Westfall with this order (target 16.3-16.5) and whether Lakeshire's first ring is
   comfortable at 16.
10. 79008: does the Alliance version really end only in the Barrens (two end objects there in our data), or can an
    Alliance player continue from the Westfall Nailed Plank (424010)? Our data lists 424010 as a start for 79192 with
    `races: 0`, so try clicking it after accepting 79008.
11. Camping 101 Skinning/other professions: skill 1 (our data) or skill 20 (wowhead)?
