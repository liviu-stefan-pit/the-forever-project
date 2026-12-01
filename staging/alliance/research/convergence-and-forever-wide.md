# Alliance meeting point (12-20) and Forever-wide facts

Research pass, 1 December 2026. Not play-tested. Every quest id, NPC and coordinate below was checked in
`content/questie-db-alliance` (via `staging/alliance/tools/adb.py` and the catalogs). Labels: **verified** (Blizzard
post or several independent sources, plus our data), **reported** (one source or forum), **unknown**.

## 0. Short answer

- **Meeting point: Stormwind City at level 17**, followed by one shared guide through Redridge to 20. Stormwind is the
  one place every Alliance transport line lands: the Westfall flight, the Deeprun Tram, the new Stormwind Harbor boat
  from Auberdine, and the Skyborne portal from Dalaran.
- **Shape (mirror of `barrens-12-20`):** merge `westfall-12-17` and `redridge-17-20` into one shared guide
  ("Westfall and Redridge 12-20"). Three ways in:

  | Entry | Start | Level | How | Joins at |
  |---|---|---|---|---|
  | A | Elwynn | 12 (13 better) | walk Goldshire → Westfall road → Sentinel Hill | first Westfall stop |
  | B | Zephras Isle | 14 | Valanaar Skycutter → Dalaran → Skyborne Portal → Stormwind Keep, walk to Sentinel Hill | second Sentinel Hill stop (skip the 12-14 north part) |
  | C | Dun Morogh (via Loch Modan) | 16.5 at least, 17 better | Thelsamar → Ironforge (flight) → Deeprun Tram | Stormwind town stop (~17) |
  | C | Teldrassil (via Darkshore) | 16.5 at least, 17 better | Auberdine → Stormwind Harbor boat | Stormwind town stop (~17) |

- **End:** Lakeshire (Redridge), level 20, hearth in Lakeshire, flight paths Stormwind + Lakeshire for everyone.
  The 20-30 line should open in Lakeshire with the second half of Redridge (quests level 21-23), then Duskwood via
  Three Corners. Details in §4.

## 1. Sources read

WebFetch could not reach warcrafttavern.com, wow.gg or mobalytics.gg from this container (host not resolvable). For
those sites only the search snippets were read. Nothing here copies guide prose.

| URL | What | Version | Trust |
|---|---|---|---|
| research/wow-forever.md (repo) | our own Forever notes, with Blizzard hotfix links | Forever | high: already checked |
| [Blizzard hotfixes, 20 Nov 2026](https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-november-20-2026) (via [bluetracker copy](https://www.bluetracker.gg/wow/topic/us-en/24315281-wow-forever-hotfixes-november-20-2026/)) | running hotfix post | Forever | high |
| [Blizzard: Legacy System](http://worldofwarcraft.blizzard.com/en-us/news/24307383) | Legacy perks | Forever | high (no numbers) |
| [Wowhead: dungeon XP 60% of Era](https://www.wowhead.com/forever/news/dungeon-experience-in-wow-forever-is-now-60-of-classic-era-blizzard-happy-with-383831), [Wowhead 13 Nov hotfixes](https://www.wowhead.com/forever/news/many-fixes-to-dungeons-quests-enemies-and-classes-wow-forever-hotfixes-for-383876) | hotfix summaries | Forever | high |
| [wowhandbook 12-level rule](https://wowhandbook.com/news/wow-forever-dungeon-xp-level-gap-rule/), [timesaver.gg](https://timesaver.gg/blog/wow-forever-dungeon-leveling-vs-questing), [pcgamesn](https://www.pcgamesn.com/world-of-warcraft/dungeon-xp-hotfix), [pcgamer](https://www.pcgamer.com/games/world-of-warcraft/wow-forevers-continued-to-wrestle-with-dungeons-as-blizzard-admits-it-briefly-missed-the-mark-on-hotfixes-over-the-weekend/), [senseos dungeon cut-offs](https://senseos.gg/guides/wow-forever/dungeon-xp-by-level/) | dungeon XP hotfixes | Forever | medium, agree with each other |
| [Wowhead Cozy Sleeping Bag](https://www.wowhead.com/forever/guide/cozy-sleeping-bag-locations-rewards), [Icy Veins sleeping bag](https://www.icy-veins.com/wow-forever/sleeping-bag), [mobalytics](https://mobalytics.gg/wow-forever/quests/how-to-get-the-cozy-sleeping-bag-in-wow-forever-rampagewow), [warcrafttavern](https://www.warcrafttavern.com/forever/guides/cozy-sleeping-bag/), [method.gg](https://www.method.gg/wow-forever/how-to-unlock-the-cozy-sleeping-bag-in-wow-forever), [frostyboost](https://frostyboost.com/blog/guides/wow-forever-cozy-sleeping-bag) | bag chain | Forever | medium; our data settles the order |
| [outputlag boats](https://outputlag.com/guides/wow-forever-ship-routes-flying-mounts/), [games.gg travel](https://games.gg/world-of-warcraft/guides/wow-forever-travel-guide-every-boat-zeppelin-and-skyship-route/), [method.gg travel](https://www.method.gg/wow-forever/all-travel-routes-in-wow-forever-boats-zeppelins), [icy-veins Wetlands death run](https://www.icy-veins.com/wow/news/here-is-how-to-skip-the-infamous-wetlands-death-run-in-wow-forever/), [warcrafttavern Darnassus from SW](https://www.warcrafttavern.com/forever/guides/how-to-get-to-darnassus-from-stormwind/) | boats | Forever | medium (fan sites, agree on the SW boat, disagree on the triangle) |
| [conquestcapped rested XP](https://conquestcapped.com/guides/wow-forever/wow-forever-rested-xp/), [wowforeverleveling camping](https://wowforeverleveling.com/guides/wow-forever-camping-boosted-rest), [lfcarry boosted rest](https://lfcarry.com/guides/wow-forever-boosted-rest-buff) | rested, Camp Tent | Forever | medium |
| [mobalytics Legacy guide](https://mobalytics.gg/wow-forever/guides/legacy-system-guide), [foreverwow legacy](https://foreverwow.com/legacy/guide/), [raidbuilds perks](https://raidbuilds.com/wow-forever/guides/legacy-perks/), [myrtana wiki](https://www.myrtana.net/en/wow-forever/wiki/legacy-system) | Legacy perk numbers | Forever | medium; numbers differ |
| [Icy Veins shaman quests](https://www.icy-veins.com/wow-forever/shaman-class-quests), [warcrafttavern dwarf shaman totems](https://www.warcrafttavern.com/forever/guides/dwarf-shaman-totem-quests/), [Icy Veins hunter quests](https://www.icy-veins.com/wow-forever/hunter-class-quests) | class quests | Forever | medium; our data has the full chains |
| [games.gg mount cost](https://games.gg/world-of-warcraft/guides/wow-forever-mount-cost-level-40-riding-prices-and-trainers/), [method.gg mounts](https://www.method.gg/wow-forever/how-to-get-a-mount-in-wow-forever-cost-requirement-and-mount-options), [icy-veins 100g riding](https://www.icy-veins.com/wow-forever/news/two-wow-forever-classes-can-skip-the-100-gold-riding-cost/) | riding at 40 | Forever | medium |
| Hall of Thanes: [warcrafttavern](https://www.warcrafttavern.com/forever/news/how-to-find-the-hall-of-thanes-dungeon-quests/), [icy-veins](https://www.icy-veins.com/wow-forever/hall-of-thanes-guide), [method.gg](https://www.method.gg/wow-forever/dungeons/hall-of-thanes), [gamer-guides](https://gamer-guides.com/warcraft-forever/hall-of-thanes-quests/) | dungeon | Forever | medium; entrance coordinates disagree |
| Deadmines: [Icy Veins](https://www.icy-veins.com/wow-forever/deadmines-quests), [kami-labs](https://kami-labs.fr/en/les-mortemines-wow-forever/), [mobalytics](https://mobalytics.gg/wow-forever/dungeons/the-deadmines-dungeon-guide) | dungeon | Forever | medium |
| Zone/route overviews: [wow.gg Alliance](https://wow.gg/guides/wow-forever-leveling-alliance), [games.gg Westfall](https://games.gg/world-of-warcraft/guides/wow-forever-westfall-guide/), [games.gg Redridge](https://games.gg/world-of-warcraft/guides/wow-forever-redridge-mountains/), [expcarry](https://expcarry.com/wow-forever-leveling-guide-alliance), [bytetavern](https://bytetavern.com/wow-forever-alliance-leveling-route/), [wowforevertierlist](https://wowforevertierlist.com/leveling/alliance), [warcrafttavern Forever leveling](https://www.warcrafttavern.com/forever/guides/leveling/) | Forever zone order | Forever (beta-era, many say "Classic data") | low-medium |
| Classic routes: [Wowhead Classic Alliance guide](https://www.wowhead.com/classic/guide/alliance-leveling-classic-wow), [Judgement (warcrafttavern classic)](https://warcrafttavern.com/wow-classic/guides/alliance-leveling-guide), [Joana's guides addon](https://www.curseforge.com/wow/addons/joanasguides), [RestedXP addon](https://www.curseforge.com/wow/addons/restedxp-guide), [Blizzard forum "Leveling as alli"](https://us.forums.blizzard.com/en/wow/t/leveling-as-alli/67444) | Classic Era / original | Classic | for order only |

What the guides agree on (Forever and Classic alike): 12-20 is Westfall, Loch Modan or Darkshore, with Redridge as the
15-20 follow-up; 20-30 is Duskwood, Wetlands, Ashenvale (sometimes Stonetalon, Redridge again, Hillsbrad). Classic
community routes for Humans usually go Westfall → (Loch Modan) → Redridge, and visit Darkshore/Ashenvale in the low
20s; Joana-style lines bounce between Kalimdor and the Eastern Kingdoms in the 20s. I could not open Joana's, Jame's
or RestedXP's actual step lists here (only addon pages), so no single order is quoted from them. **No source proposes
a 1-20 meeting zone for all Alliance starts**; most Forever guides simply list the zones per race.

## 2. The candidates, compared

Quest XP pools from our data (Alliance/neutral, no class quests; worst-case sim levels from `staging/alliance/README.md`):

| Zone | quests L13-16 | L17-20 | L21-24 | today's pack exit | quests not used by today's pack |
|---|---|---|---|---|---|
| Westfall | 23 / 16.7k | 10 / 10.8k | 1 / 1.8k | 17.2 | Defias Brotherhood chain 65-155 (6.1k), 152, 104 (elite 20), 79008 |
| Loch Modan | 15 / 11.6k | 17 / 20.2k | 1 / 1.8k | 17.2-17.3 | A Dark Threat Looms 161/274/278/280/283 (5.7k), 255, 271/531, 256 |
| Darkshore | 25 / 19.2k | 35 / 42.2k | 5 / 9.4k | 17.5 | 741/942/943, 2078/2098, 87760 F, 98028 F, 968, 4763, 973, 994/995 (~16k) |
| Redridge | 11 / 6.1k | 11 / 11.6k | 10 / 16.3k | 20.1 (with a grind) | 116, 145/146, and all of 91, 94, 115, 128, 178, 219, 248, 95999 F, elites 19/169/180 |
| Wetlands | - | - | 16 / 19.3k | - | every quest is L21+; req 18-20 |

| Option | Who travels | Good | Bad | Verdict |
|---|---|---|---|---|
| **Westfall ~12-14** (everyone at 12) | Dwarf/Gnome by tram, Night Elf by two boats, at 12 | big zone next to Stormwind; Deadmines | throws away Loch Modan and Darkshore, the two best home zones; Night Elves cross the sea at 12; Westfall+Redridge cannot carry four starts from 12 to 20 without grinding | no as a 4-way meet; yes as the shared low part for Elwynn and Zephras |
| **Stormwind ~17 → Redridge 17-20** (recommended) | Dwarf/Gnome tram, Night Elf one boat, both at 17 | every transport lands here; keeps every home zone; same shape as the Barrens (12/14/16-17); Lakeshire is next to Duskwood and keeps Redridge 21-25 for the 20-30 opener; Deadmines quests (168, 167, 2040) are handed out in Stormwind | Redridge 17-20 alone is short of quests (today's pack ends with a murloc grind); Night Elves see Redridge, not Ashenvale, at 17-20 | **yes** |
| **Wetlands/Menethil ~18-20** | Humans: tram + Loch Modan walk or a long ride; Night Elves: triangle boat | Menethil boats to Auberdine and Southshore (Forever) | all Wetlands quests are L21+ (req 18-20): arriving at 18 is a spike; Humans have nothing on the way | no; it is a 20-30 zone (§4) |
| **Darkshore ~12-16** | Humans and Skyborne by the Stormwind Harbor boat at 12-14, Dwarves after Loch Modan | biggest pool (≈80k quest XP to L24); Forever boat makes it one ride from Stormwind; Moonglade/Darnassus class quests next door | Westfall, Redridge and the Deadmines unused 1-20; Humans leave their home side at 12; sleeping-bag start (Westfall) is skipped | strong runner-up; pick it only if the 20-30 line goes to Kalimdor first |

Why Stormwind at 17 and not Lakeshire at 17 (today): Stormwind is the first place each line arrives anyway, so the
arrival steps are one line each ("tram / boat / flight to Stormwind"), the shared town stop can hand in what each line
carries (see §5), and it is where the Deadmines and Stormwind Forever quests are picked up. Redridge has no flight path
for anyone on arrival; Stormwind has one for everybody after the first stop.

## 3. Recommended route for the shared part

Levels are on arrival / on leaving; sims are worst case (no rested, no food, dungeons off). Re-run the sim after the merge.

### Part 1, Westfall (A from 12, B from 14): keep today's `westfall-12-17` order

- **A** starts at Sentinel Hill as today (`fp 523`, `home 8931`). Segments 01-02 (Furlbrow, Saldean, Molsen, Jangolode,
  coast) are A-only (`start: elwynn-1-12`): 12 → ~14.
- **B** (Skyborne) joins at the Sentinel Hill stop that opens segment 03 (~14): 98021 Journey to Sentinel Hill is its
  breadcrumb. Like Barrens entry B, the stop repeats any pickup a later step needs (102, 153, 92745 → 92747).
- Segments 03-06 (Gold Coast, Dagger Hills, Moonbrook, Stormwind trip, People's Militia 14): A and B. Leave at ~16.5-17.
- **Add for A/B** at the last Sentinel Hill stop: 65 The Defias Brotherhood (Gryan → Wiley the Black in Lakeshire,
  1,350 XP, carried into Redridge). Do not chase 132-155 (Westfall↔Redridge↔Stormwind ping-pong plus an escort, 155).
- **Add (optional, A/B only):** 79008 "... and that note you found" from Burned-Out Remains (Westfall 37.41, 50.70),
  req 14. It is the start of the Cozy Sleeping Bag chain (§6). Carry it out of the guide; its turn-in is in the Barrens.
- **Hall of Thanes (13-18)** stays where today's plans put it: the Westfall Stormwind trip (A/B via the tram) and the
  Ironforge part of Loch Modan (C). It belongs before the meeting.

### Part 2, Stormwind town stop (everyone, ~17): the meeting point

Arrival steps (one per start, `start` filters):
- `elwynn-1-12` and `zephras-isle`: "Fly Sentinel Hill → Stormwind (Dungar Longdrink, 71.3, 72.2)".
- `dunmorogh-1-12`: "Thelsamar → Ironforge by flight (Thorgrum Borrelson 33.9, 51.0 → Gryth Thurden), Deeprun Tram to
  the Dwarven District". Learn the Stormwind flight path (`fp 352`).
- `teldrassil-1-12`: "Auberdine docks → Stormwind Harbor boat (new in Forever)". Learn `fp 352`.

On the stop (each NPC exists in our data):
- 97234 Reading Room (Roy Lewells 38.8, 62.4 → Donyal Tovald 75.0, 30.1) and 97237 Shelf Picked (library books, back to
  Roy): 1,360 XP inside the city, req 13. New in Forever.
- 97220 Philmor's Favor / 97222 Gatehouse Goods (Philmor 30.5, 28.8 → Elaine Trias 66.6, 73.4): 810 XP, req 9.
  Keep only if the level gap still gives full XP (quest L15).
- Deadmines pickups for the optional dungeon line: 168 Collecting Memories and 167 Oh Brother (Wilder Thistlenettle
  70.3, 40.8), 2040 Underground Assault (Shoni the Shilent 62.6, 34.1). Line C from Loch Modan already carries 2041
  Speak with Shoni: hand it in here.
- Hand-ins carried by each line: Loch Modan's 1338 Stormpike's Order (Furen Longbeard), 5639 Desperate Prayer and 1715
  The Slaughtered Lamb (today's `lochmodan-12-17` segment 10: move that segment's content here, filtered to that start);
  Darkshore line: 97914 Expanding Horizons (take it from Thundris Windweaver in Auberdine, hand it to Baros Alexston
  57.7, 47.9; 630 XP; do **not** take 97926 Making Do, it sends you back to Auberdine).
- Class stops at ~17: Mage 1920/1921 (Jennea Cannon, req 15), Rogue 2300 → 2281 Redridge Rendezvous (Renzik, req 16).

### Part 3, Redridge 17-20 (everyone): today's `redridge-17-20`, with these changes

1. Walk east through Elwynn (Goldshire → Eastvale → the Redridge bridge). Guard Parker (10.4, 71.3) is the first stop:
   244, 129 turn-in. The Azeroth Commerce Authority trade hub (Marcy Baker / Elaine Compton, 9.7-10.3, 70.9) is next to
   him: Forever's supply-crate quests (98247 Shipping Label) hand in there.
2. Lakeshire: `fp 931` (Ariena Stormfeather 25.5, 59.4) and `home 6727` first.
3. Hand in 65 to Wiley the Black (21.4, 45.4) for A/B; take 132 only if the line returns to Westfall (it does not): leave it.
4. **Add 116 Dry Times** (1,050 XP; the four drinks are vendor items: buy them in Stormwind on the meeting stop). Data has
   no source for the items: check in game, else cut.
5. **Add 145 Messenger to Darkshire** only as the last accept (req 18, Magistrate Solomon); carry it into 20-30
   (it is handed in at Darkshire, Lord Ello Ebonlocke 71.9, 46.4). 120/121 stay (Stormwind errand). Cut 143/144
   (Westfall round trip for 735 XP).
6. Use the existing mid-pack Stormwind flight (`05-stormwind-errands`) for the Deadmines turn-ins (168, 167, 2040,
   and 92753/92819 for A/B) with `dungeon` tags.
7. Keep the Forever quests 98407 Show of Force, 98386 Alther's Mill, 98387 Blackrock Blockade. Keep 20 Blackrock Menace
   and 98387 at the end (renegades 21-22: the player should be 19+).
8. **Cut** (leave for the 20-30 opener, §4): 34 Bellygrub (L24 boar), 150 Murloc Poachers (req 20), and the end grind
   `xp 20 422` should shrink once 116, 145 and the Stormwind quests are in. Elites 19 Tharil'zun, 169 Gath'Ilzogg,
   180 Fangore stay cut. 126 Howling in the Hills (Yowler 25) cut.
9. Class lines in Redridge: Rogue 2282 Alther's Mill (Lucius 23.0, 52.0, req 16) and 2358 Horns of Nez'ra (Arantir, req
   16); Warrior 1698 → 1699 The Rethban Gauntlet (Yorus Barleybrew 21.5, 44.7, req 20) at the last Lakeshire stop.

Spikes to watch: Redridge Thrashers/Goretusks 17-18 for C arriving at 16.5; Blackrock Renegades 21-22; Bellygrub 24.
Nothing else in the loop is above player +2 at 17.

## 4. Exit and the level-20 hand-over

**End of the shared guide:** Lakeshire town stop, level 20 (+0.25 buffer), hearth Lakeshire. Flight paths: Stormwind and
Lakeshire for all; Sentinel Hill (A/B); Ironforge, Thelsamar (C, Dun Morogh); Rut'theran, Auberdine (C, Teldrassil).
Carried: 145 Messenger to Darkshire (everyone), 79008 (A/B, optional), 132 never taken. Log otherwise empty.

**Where 20-30 should start: Lakeshire, Redridge second visit (20-23), then Duskwood.** Reasons:
- No travel at the cut (ROUTE_CONTINUITY rule 2). Redridge has ~16k of non-elite quest XP at 21-23 that nobody did:
  94 A Watchful Eye (Theocritus, Elwynn 65.2, 69.7), 248 Looking Further, 91 Solomon's Law, 115 Shadow Magic,
  178 Theocritus' Retrieval, 128 Blackrock Bounty, 219 Missing In Action, 95999 WANTED: Incinerator Gar'im (F), 150.
  This is the Alliance copy of the Horde's `barrens-a` opener.
- Duskwood is a walk through Three Corners; 145 opens it, and Duskwood's own first quests are L20-21 (5, 93, 163, 240,
  226, 245). Its bulk is 24-30, so Duskwood after Redridge 2 (≈22-23) avoids a spike.
- Forever transport then favours a loop: Stormwind Harbor → Auberdine (Darkshore 20-24 leftovers nobody did: 741/942/943,
  2078/2098, 87760, 98028, 973) → Ashenvale/Stonetalon → Menethil by boat → Wetlands (Forever 98459, 98461, 98197,
  98282 at req 18-20) → Southshore boat → Hillsbrad/Arathi. That loop also matches the sleeping-bag chain (§6) and the
  level-20 class quests in Kalimdor (Warlock, Druid, Paladin 78088). That is the 20-30 researcher's call; the hand-over
  works for either order because Stormwind is one flight away.
- Not Wetlands at 20: reaching Menethil costs Humans a tram + Loch Modan + Dun Algaz walk.
- Not Stonetalon/Ashenvale at 20 as the hand-over place: it would put a sea crossing inside the cut.

## 5. Concrete changes to the plan files

| File | Change |
|---|---|
| `westfall-12-17.json` + `redridge-17-20.json` | merge into one shared pack (Westfall and Redridge 12-20). Keep both packs' step ids (merging keeps one of the old ids). `races` → start filters per ROUTE_CONTINUITY. |
| shared pack, top | arrival steps: Elwynn (12, walk), Zephras (14, portal + walk), Dun Morogh (17, tram), Teldrassil (17, boat). |
| shared pack, Westfall 01-02 | `start: elwynn-1-12` only. |
| shared pack, Westfall 03 stop | entry for Zephras; repeat pickups 102, 153, 92745 there. |
| shared pack, Westfall end | add `A 65` (A/B), optional `A 79008` (carry). Drop the `xp 17 122` grind if the sim allows. |
| new segment "Stormwind" (~17) | the meeting stop of §3 Part 2: 97234, 97237, (97220, 97222), 168, 167, 2040 pickups; line hand-ins 1338, 2041, 5639, 1715, 97914; Mage 1920, Rogue 2281. |
| `lochmodan-12-17.json` | end at Ironforge after the Hall of Thanes, on the tram travel step; move its "Stormwind" segment (1338, 2041, 5639, 1715) into the shared Stormwind stop. Target exit 16.5-17. |
| `darkshore-12-17.json` | take 97914 in Auberdine; end on the Auberdine → Stormwind boat step (already there). Target exit 17. |
| `zephras-isle-alliance.json` | `next` → shared pack; exit ≥14 (today 13.04 on speedrun). Carry 93963 stays. |
| Redridge part | add 116, 145 (carry), 1698/1699 Warrior, 2282/2358 Rogue; cut 34, 150, 143/144; Deadmines turn-ins on the Stormwind errand. End on a Lakeshire town stop. |
| `dunmorogh-1-12`, `elwynn-1-12` | no change for the meeting. |

## 6. Forever-wide facts for every Alliance pack

### XP and rest
| Fact | Label |
|---|---|
| Quest XP and open-world kill XP are unchanged from Classic; no hotfix touched them (sources agree) | verified (hotfix posts list no such change) |
| XP to 20 is the Classic total, 167,200 | data |
| Well Fed (cooked food): +5% kill XP only, lost on death | verified (Icy Veins, Warcraft Tavern; our notes) |
| Rested XP: normal inn rules. Basic Campfire gives no rest. Leatherworking **Camp Tent** tops rested up to 5% of a level (1 min sitting, 1 h lockout), never above | reported (several fan sites agree) |
| Legacy perks (per character, 16 points at launch): **Well Rested** +4%/rank to rested rate and cap (5 ranks, 20%); **Talented** first talent at 5 instead of 10; **Thrill of Adventure** health/mana back on non-trivial kills (1-5%, sources differ); **Frequent Flier** flights 50% cheaper, 20% faster (needs Field Guide 3/3 + 10 Adventure points) | perks verified (Blizzard 24307383), numbers reported |
| Merchant's Favor supply crates (Azeroth Commerce Authority): Redridge hub at Guard Parker's corner (NPCs 256390/256391 in our data, quests 98247/95816) | data + reported |

### Cozy Sleeping Bag chain (+3% XP)
Our data gives the Alliance order (all objects, no NPCs):

| Step | Quest | Where | XP |
|---|---|---|---|
| 1 | 79008 "... and that note you found" (req 14) | Burned-Out Remains, **Westfall 37.41, 50.70** → Nailed Plank, **Barrens 46.39, 73.82** (south of Camp Taurajo) | 1,750 |
| 2 | 79192 Stepping Stones | Barrens plank → Pocket Litter, **Stonetalon 40.75, 52.57** | 1,950 |
| 3 | 79980 Scramble | → Mound of Dirt, Stonetalon 39.62, 49.82 (jump) | 195 |
| 4 | 79974 Wet Job | → Carved Figurine, **Stonewrought Dam, Loch Modan 49.43, 12.92** (a miss drops you into the Wetlands) | 2,550 |
| 5 | 79975 Eagle's Fist | → Messenger Bag, **Thoradin's Wall, Arathi 22.48, 24.14** | 2,550 |
| 6 | 79976 This Must Be The Place | → Hastily Rolled-Up Satchel, same spot | 1,950 |

Total ≈ 10.9k quest XP plus the bag: +1% XP per minute rested in it, up to 3%, 2 h buff, 1 h cooldown; 12-slot bag
(verified as a system by several guides; numbers reported). The Horde pack defers the chain to after 20; for Alliance
the same is right: steps 2-6 are in the 20-30 zones (Kalimdor, Loch Modan dam by the Wetlands, Arathi from
Refuge Pointe/Southshore). Pick up step 1 in Westfall (A/B in the 1-20 guide); C needs a Westfall visit later
(e.g. a Deadmines trip in 20-30). Some guides add a Duskwood/Stranglethorn leg; our data has none: **unknown**, check in game.

### Dungeons
| Fact | Label |
|---|---|
| Dungeon kill XP = 60% of the Classic table since the 8 Nov hotfix (+50% on 40%) | verified |
| No kill XP for the party when its highest member is >12 levels above the mob (13 Nov, narrowed 14 Nov) | verified (Blizzard + several) |
| Dungeon quests: bonus XP above normal quest value halved on 1 Oct; quest XP otherwise large | reported |
| 5 instance entries per hour | reported (our Gemini notes) |
| **Hall of Thanes 13-18** under Ironforge (Old Ironforge). Quests in data: 96403 Important Heirlooms, 96395 An Ancient Grudge, 96394 The Restless Dead, 96393 Old Ironforge Incursion (Dark Iron map from spies in Dun Morogh), 98423 (in today's Westfall plan). Entrance coordinates disagree between guides (43.5, 52.0 / 39.4, 55.8). Comfortable at 15 | dungeon verified; details reported |
| **Deadmines 17-26** (some say 16). Quests: 214, 168, 167, 2040, 166 (Classic), Forever 92749 → 92752 → 92753 → 92819 (Alba Fairmoon, Westfall 52.5, 53.0 then 38.7, 83.7) | data; Forever XP unknown |

### Transport
| Fact | Label |
|---|---|
| **Stormwind Harbor ↔ Auberdine** boat (new); replaces the Wetlands run to Kalimdor. Dock position unknown in our data | verified as existing (many guides agree), details reported |
| **Menethil → Southshore → Auberdine** ship; whether the old direct Menethil ↔ Auberdine boat still runs: sources disagree | reported / unknown |
| Auberdine ↔ Rut'theran boat, Deeprun Tram unchanged | verified |
| Skyborne: Valanaar Skycutter → Dalaran (Alterac); Skyborne Portal → Stormwind (94947 objective). Dalaran has no flight master; Southshore is the nearest. No flight back to Valanaar | data + reported |
| Flight masters each start has at the meeting: see §4. Redridge's (931) is at 25.5, 59.4 on the Forever map | data |
| New ship Steamwheedle Port (Tanaris) ↔ Powderfuse Port (Riverglades): 40+ only | reported |

### New class/race combos and class quests that send the player somewhere
Combos: Human Hunter, Dwarf Shaman, Gnome Priest; Alliance Skyborne Druid/Hunter/Mage/Rogue/Warrior (**verified**,
Blizzard 24315643/24315821). All quests below are in our data.

| Class | Level | Quest(s) | Where it sends you |
|---|---|---|---|
| Hunter (Human, any race in Elwynn) | 10 | 94792/94863/94864 Taming the Beast, 94793 Training the Beast (F) | Josephine Carson, Goldshire area (Elwynn 41.2, 66.2): stays in Elwynn |
| Hunter (Dwarf / NE / Skyborne) | 10 | 6064/6084/6085/6086; 6063/6101/6102/6103; 94007/94013/94978/94979/94050 | home zone; 6086 ends in Ironforge, 6103 in Darnassus |
| Shaman (Dwarf) | 4 | 94375 Call of Earth (F) | Dun Morogh |
| Shaman | 10 | 94449 → 94465 → 94466 → 94467 → 94468 Call of Fire (F) | Ironforge → Dun Morogh (Bruegs 87.9, 44.8) → Loch Modan (Braldir 32.2, 66.0; brazier 31.8, 64.5) → back to Dun Morogh. Fits the Loch Modan line. |
| Shaman | 20 | 94494 → 94495 → 94497/94499/94500 → 94501 → 94502 → 94503 → 94505 Call of Water (F) | Ironforge → Loch Modan (Norric 41.8, 19.1) → **Wetlands** (Hervdana 65.8, 76.5) → Loch Modan → **Westfall** shrine (45.6, 59.9) → **Silverpine** (38.7, 44.6) → Loch Modan. A 20-30 job; the 79365 bug report (level-100 requirement) is still unverified |
| Paladin | 12 | Tome of Divinity 2998 → 1641-1644, 1780, 1781, 1786-1788 (Human); 2997/2999/3000 → 1645-1648, 1778, 1779, 1783-1785 (Dwarf) | Stormwind (or Ironforge) + Henze Faulk, Elwynn 72.6, 51.4 / Narm Faulk, Dun Morogh 78.3, 58.1. Fits the Westfall Stormwind trip (already in the plan). |
| Paladin | 20-22 | 1649-1652 Tome of Valor, 1653/1654/1806 Test of Righteousness, 1442 Kor Gem, 1655 | **Westfall** (Daphne Stilwell 41.7, 89.2), Ironforge, Loch Modan, **Darkshore**: 20-30 |
| Paladin (Forever) | 22 | 78088 A Strange Artifact (Darkshore orb) → 78089 → 78090-78093 | Darkshore → Ashenvale (Delgren) → Stormwind → Ashenvale (Spear of Mannoroth 89.5, 77.0): 20-30 |
| Warlock | 10 | 1685/1715 → 1688 Surena Caledon → 1689 (Voidwalker) | Stormwind Slaughtered Lamb (Gakin 39.2, 85.2) + Elwynn. Line C hands in 1715 at the meeting stop. |
| Warlock | 20 | 1716 → 1738 / Forever 65602 What Is Love? → 65603 The Binding (incubus), 1739 (succubus) | Stormwind → **Barrens** (Takar 49.3, 57.1) → Ashenvale figurine (27, 22) → Stormwind: 20-30, Kalimdor |
| Druid (NE) | 10 / 14 / 16 | 5923-5925 → 5921 → 5929 → 5931 → 6001 (Bear); 6121-6125 (Cure Poison); 26 → 29 → 272 → 5061 (Aquatic) | Darnassus ↔ Moonglade; 6122-6124 in Auberdine. Fits the Darkshore line. |
| Druid (Skyborne) | 10 | 94006, 94638 (Zephras); 94912 Child of Nature → 94914 Moonglade (F) | Dalaran → Stormwind (Sheldras 35.8, 67.4) → Moonglade. A Skyborne druid must reach Moonglade from Stormwind: boat to Auberdine. |
| Druid (Forever) | 20 | 98393 → 98394/98396/98731 (NE), 98404/98738/98341 (Skyborne) → 98397 Cat Form | Darnassus → Moonglade: 20-30 |
| Priest | 10 | Human 94773-94779 Divine Grace (F), Gnome 94817/94821-94826 Confounding Flash (F), Dwarf 5634-5640, NE 5627-5633 | capital trainers |
| Priest | 20 | Human 5676-5678, Gnome 94818-94820 Contingency Plan (F, Mims in Ironforge), Dwarf 5641/5645/5647, NE 5672-5675 | capitals; Gnome goes to Ironforge |
| Mage | 15 | 1919 → 1920 Investigate the Blue Recluse → 1921 → 1941 (Human/Gnome/Skyborne) | Stormwind (Jennea Cannon 49.6, 85.8): meeting stop |
| Rogue | 16 | 2300/2299/2259 → 2260 → 2281 Redridge Rendezvous → 2282; 2358 Horns of Nez'ra | Stormwind → **Redridge** (Lucius / Arantir, 23.0, 52): in the shared guide |
| Rogue | 20 | 2360 Mathias and the Defias → 2359 Klaven's Tower; 2607-2609 Touch of Zanzil | Westfall (Agent Kearnen 68.5, 70.1) / Stormwind: 20-30 |
| Warrior | 10 | 1638-1667 (Human), 1679-1682 (Dwarf/Gnome), 1684-1693 (NE), 94003 (Skyborne, F) | home zones |
| Warrior | 20 | 1698 → 1699 Rethban Gauntlet, 1702 → Furen; 1700/1701/1705/1706, 1703/1710/1711, 1704/1708/1709, 1782 | Ironforge → **Redridge** (Yorus 21.5, 44.7) → Stormwind/Ironforge/Darnassus: start it at the last Lakeshire stop |

Skyborne carry 93963 Exploring the Alliance: Stormwind (Randal Emerson), Ironforge (Magni, Mekkatorque), Darnassus
(Tyrande). The C line from Dun Morogh never sees Darnassus; the Skyborne line only reaches Darnassus in 20-30 if it
goes through Auberdine. Keep it carried, name it in every arrival step.

### Riding and costs
Apprentice Riding at **40**, 100 g (90 g at Honored), first racial mount free via a vendor quest (97171/98166 Your
First Horse for Humans in our data); Paladin/Warlock class mounts at 40 (**reported**, several guides). Nothing at 20:
no mount or training cost that changes the 1-20 route. Level-20 training is the usual trainer visit.

## 7. Open questions for an in-game test

1. Stormwind Harbor dock position, boat timing and whether the old direct Menethil ↔ Auberdine boat still runs.
2. Arrival levels after the merge: does Loch Modan end ≥16.5 without the Stormwind segment, Darkshore ≥16.5, Zephras ≥14?
3. Redridge 17-20 with 116, 145 and the Stormwind quests: how big is the end grind left?
4. Dry Times drinks: are they sold in Stormwind/Ironforge/Lakeshire in Forever?
5. Philmor's Favor / Gatehouse Goods (L15) at 17: full XP?
6. Sleeping bag: is there a Duskwood/Stranglethorn leg for Alliance? Is the Barrens plank reachable past Camp Taurajo at ~22?
7. Hall of Thanes entrance coordinates; Deadmines Forever quest XP (92753 has none in the data).
8. Call of Water and 79365 (Dwarf shaman) bug report; Divine Grace / Confounding Flash race locks.
9. Redridge flight master position on the changed Forever map.
