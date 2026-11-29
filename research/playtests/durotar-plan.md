# Durotar route rework: plan (research pass, 2026-11-29)

**Status: not play-tested yet.** The Zephras Isle playtest rules (`zephras-isle-plan.md` §3) are applied here using our quest and spawn data (QuestieDB) and the XP sim, the same way as `mulgore-plan.md` and `tirisfal-plan.md`. Outside guides (Hardcore Helper, wowfdb) could not be reached from the build environment, so every location below comes from QuestieDB spawns. The next Durotar playtest checks this, and its findings go in a new section at the end.

## 1. Why the order looks the way it does

Durotar is not linear. Every hub hands out quests for two or three level bands at once, and some objectives for one hub's quests sit next to another hub's:

| Hub | Quests you can take at once | Level of the mobs they send you to |
|---|---|---|
| Sen'jin (arrive ~6) | Solvent Spirit, Kolkar Crag, Legging It | 5-8 |
| | Minshina's Skull, Zalazane, Loa Idols, Matriarch, Practical Prey | 8-10 (Echo Isles, south coast) |
| Razor Hill (arrive ~7) | Tiragarde, For Honor, Carry Your Weight | 5-8 |
| | Break a Few Eggs | eggs on the Echo Isles coast, 6-8 |
| | Encroachment, This Fruit Could Bite Back | 6-10 (Battleguards 9-10) |
| | Dark Storms | Fizzle Darkstorm, 12, Thunder Ridge |

So the route takes everything at each stop, does only the part that fits the level now, and **carries** the rest to a later trip that goes past the same place anyway. Each town-stop step says which quests to carry and why.

## 2. What changed

- **177 one-NPC steps became 80 steps** (town stops, field trips, class steps). Merged steps keep one old id each, so saved progress on that id still matches; pins from the merged steps are kept. `durotar-1-12:142` (Neeru, Orgrimmar visit 2) keeps its id because the Ragefire Chasm pickup is anchored after it. New ids: the class letters (`letter-<questId>`), the level-10 class breadcrumbs (`class10-<questId>`, `class10-<questId>-turnin`) and `grind-12`. The last segment is now `07-exit-to-the-barrens.json`.
- **Valley of Trials: 4 town stops, 3 fields.** Boars + training weapons → (stop 2, 2.2) scorpids, cactus apples, Sarkoth (Hana'zua is at the scorpid field) and the Vile Familiars → (stop 3, 4.3) Lazy Peons are done **around the Den** (five peons sleep there), so Thazz'ril's Pick is taken before the cave instead of needing a second cave trip → cave (Yarrog + the pick + Felstalker hooves) → stop 4.
- **Class letters for every Orc and Troll class** (the old route only had the Orc Mage and Troll Warlock ones), and the level-10 breadcrumbs that cost nothing: Warrior → Uzzek at Far Watch (the exit), Warlock → Gan'rul, Orc Rogue → Therzok, Troll Priest → Ur'kyo (all handed in during the Orgrimmar visit).
- **Sen'jin, first visit (6 → 7):** take all ten quests; do the east coast (Solvent Spirit) and the Kolkar Crag (3 plans + Pal'juh's escort). Sen'jin sits between them, so the Solvent hand-in is on the way.
- **Ridgeshade field on the road north:** Legging It, and Ukor's Lost Pack from the Ukorsbane spiders in the same field. The pack is carried, because Ukor stands on the road you take south to the Echo Isles later.
- **Razor Hill: 3 stops before the Echo Isles.** Tiragarde (Vanquish, Carry Your Weight, For Honor, Admiral's Orders) → stop 2 (Wreckage needs Vanquish handed in first; A Missing Hand needs 8, reached by the stop-2 hand-ins) → east coast (Heglan + his 3 items + the Gnomish toolboxes, all at 58-65, 41-61) → stop 3, on the way south (Threat from Below → Naga Spinefins, carried north).
- **Echo Isles trip (8.8 → 9.7):** Ukor's pack → **north-east beach first**: the Bloodtalon Matriarch and the Taillasher Egg nests are at the same spot (68-70, 70-75) → tigers down the coast → Echo Isles (idols, trolls, Zalazane, Minshina) → Sen'jin hand-ins → hearth to Razor Hill. The old route walked to Sen'jin, then did each isle objective as its own step.
- **North, trip 1 (9.8 → 11):** Razormane Grounds (Fruit + Encroachment, now at level 10 instead of 8.8) on the way to Rezlak → Drygulch (sacks, harpies, orb) + the Spitelash naga next to it (Spinefins) → Thunder Ridge, where **Stormy Potential, Fizzle (Dark Storms) and Halikor are all in one field** → back to Razor Hill (stop 5: Encroachment, Fruit, Dark Storms, Spinefins, Conscript and the level-10 letters).
- **North, trip 2 (11.3 → 12):** Margoz → Orgrimmar visit 1 (flight path, Halikor's Hoof, Admiral's Orders, **Thrall's Hidden Enemies before Skull Rock**, because the insignia only drops while you have the quest) → Skull Rock (collars + insignia, Gazz'uz optional) → XP top-off → Margoz → Orgrimmar visit 2 (Neeru, Hidden Enemies 2, train 12).
- **Dropped:** Need for a Cure / Finding the Antidote (812/813: a poison on you and two Orgrimmar trips for 980 XP), Lost But Not Forgotten (816: rare crocolisk drop), This Is Spinal Axe / Beasts of Thunder Ridge (profession quests), and the two Speedrun grind steps (50 Spitelash Attendants + 15 Storm Witches).

## 3. Speedrun vs Balanced (grind rate ~150 XP/min at 6–10, ~200 at 11–12)

| Quest | Verdict |
|---|---|
| Lazy Peons, Thazz'ril's Pick, Lost in the Shadows, For Honor, This Fruit Could Bite Back, A Missing Hand + Threat from Below (99049, 99051), Ukor's Lost Pack, Forgotten Loa Idols, Bloodtalon Matriarch, A Simmering Storm, Stormy Potential, Halikor's Hoof, Hidden Enemies (both) | **now both routes**: in the field you clear anyway, or handed in at a stop you visit anyway (they were Balanced only) |
| Threat from Below 3 (99052, Aggor the Young, level 11 elite) | **Balanced only**: an elite, and the hand-in means walking back to Razor Hill instead of leaving from Orgrimmar |
| A Pain in the Neck | Balanced only, enchanters |
| Burning Shadows | both, only if Gazz'uz (level 14) drops the eye |

Sim exit levels: **Speedrun 12.1**, **Balanced 12.2**, with one top-off at Skull Rock (about 0.2 of a level) so you ding 12 at the Orgrimmar trainer. The old route left Speedrun at 10.6 and grinded ~1.4 levels. `npm run xp:gate` passes. Note: the sim counts every class's class quests (letters, Call of Earth, warlock familiars, level-10 letters), so a real character is a bit lower than the sim at each stop; the top-off step says how many XP short to stop at instead of a fixed kill count.

Sim level at each stop: Den 2.2 / 4.3 / 5.4, Sen'jin 6.2 / 6.9, Razor Hill 7.3 / 7.9 / 8.4, Echo Isles 9.1, Sen'jin 9.7, Razor Hill 9.8 / 11.0, Skull Rock 11.5, Orgrimmar 2 → 12.1.

## 4. Please check in the playtest

- Real level at each stop compared with the sim (above). A Missing Hand needs 8 at Razor Hill stop 2; Conscript needs 10 at stop 5.
- Do five Lazy Peons really sleep close enough to the Den to do the quest from there?
- The east-coast Solvent Spirit loop: enough Makrura and Pygmy Surf Crawlers north of y 78?
- Pal'juh's escort: how long, and where it ends.
- Echo Isles at ~9: Zalazane (10) and the troll packs.
- Does the Matriarch stand with the egg nests at 68.8, 71.8?
- Fizzle Darkstorm at ~10.8 and Halikor (12 elite): solo-able? If Halikor isn't, the hoof (1,150 XP) is an optional line.
- Is the hearthstone ready again at the end for Balanced (it was used after the Echo Isles)?
- Where the Orgrimmar west gate really comes out, and whether it's faster than the Razor Hill west road to Far Watch.
- **Open:** Shaman Call of Fire (the old reviews keep the Water/Fire/Air chains out), and the Hunter taming quests (three round trips to Thotar) are not in the route.
