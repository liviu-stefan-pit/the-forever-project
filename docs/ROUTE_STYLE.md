# Route style and merge points (levels 1–60)

One solo leveling route, written the same way everywhere. Goal: fastest safe leveling. Gold and gear planning come
later. Read this with [ROUTE_FILES.md](ROUTE_FILES.md), [ROUTE_SCHEMA.md](ROUTE_SCHEMA.md) and, for how one guide leads into the next,
[ROUTE_CONTINUITY.md](ROUTE_CONTINUITY.md). The model pack is
`durotar-1-12`; `research/playtests/zephras-isle-plan.md` §3 is where the rules come from.

## Merge points

| Pack | Starts at | Ends at | Hands over to |
|---|---|---|---|
| `durotar-1-12` | 1 | 12–13, west into the Barrens | Barrens entry A |
| `mulgore-1-12` | 1 | 12–13, east through Camp Taurajo | Barrens entry A |
| `zephras-isle` | 1 | 14–15, skycutter to Mulgore / Thunder Bluff | Barrens entry B |
| `tirisfal-1-12` | 1 | 12–13, road south | `silverpine-11-15` |
| `silverpine-11-15` | 12–13 | about 16, zeppelin to Orgrimmar | Barrens entry C |
| `barrens-12-20` | 12 (A), 14 (B), 16 (C) | 20, Camp Taurajo | `horde-20-40-01-barrens-a` |
| `horde-20-40-01` … `04` | 20 | 30, Orgrimmar | `horde-20-40-05-desolace` |
| `horde-20-40-05-desolace` | 30, Orgrimmar | 35, Grom'gol | `horde-20-40-06-stv-arathi` |
| `horde-20-40-06-stv-arathi` | 35, Grom'gol | 38, Grom'gol | `horde-20-40-07-swamp-riverglades` |
| `horde-20-40-07-swamp-riverglades` | 38, Grom'gol | 40, Orgrimmar | `horde-40-60-01-riverglades-stv` |
| `horde-40-60-01-riverglades-stv` | 40, Orgrimmar | 43.5, Grom'gol | `horde-40-60-02-riverglades-arathi` |
| `horde-40-60-02-riverglades-arathi` | 43.5, Rog'mar | 45, Powderfuse Port | `horde-40-60-03-tanaris-feralas` |
| `horde-40-60-03-tanaris-feralas` | 45, Steamwheedle Port | 47, Camp Mojache | `horde-40-60-04-hinterlands-azshara` |
| `horde-40-60-04-hinterlands-azshara` | 47, Gadgetzan | 48.8, Revantusk Village | `horde-40-60-05-ungoro-felwood` |
| `horde-40-60-05-ungoro-felwood` | 48.8, Kargath | 50.6, Orgrimmar | `horde-40-60-06-plaguelands` |
| `horde-40-60-06-plaguelands` (Azshara) | 50.6, Orgrimmar | 52.1, Splintertree Post | `horde-40-60-07-hyjal-winterspring` |
| `horde-40-60-07-hyjal-winterspring` (Felwood, Western Plaguelands) | 52.1, Splintertree Post | 54.2, Everlook | `horde-40-60-08-hyjal-to-60` |
| `horde-40-60-08-hyjal-to-60` (Winterspring, Plaguelands, Hyjal foothills) | 54.2, Everlook | 57.2, Curious Crow | `horde-40-60-09-wrapup` |
| `horde-40-60-09-wrapup` (Mount Hyjal, Silithus) | 57.2, Curious Crow | 60, Cenarion Hold | the end |

Any race may play any starting zone. From 20 on there is one line for everyone.

## Level spikes: the hard rule

Never send the player somewhere too early. Arriving in the Barrens at 10, for example, is miserable.

1. Arrive at the first objective of a zone at or above the level of its normal mobs, minus 1 at most.
   Leaving for the Barrens means **12 at least, 13 better**.
2. Ordinary fights: mob level at most player + 2. Player + 3 or more is a spike. Elites only when the player
   out-levels them, or the step is optional and says so.
3. Plan a buffer: end every hub at least a quarter of a level above what the next one needs, because the sim knows
   nothing about deaths, bad drops or skipped quests.
4. Close a gap with kills on the way, on mobs of player −2 to +1, in a camp the route is already at. Write the target
   ("kill until 12.5"), never a filler grind. More than ~40 extra kills in a row means the route lacks quests: fix
   that first and say so if you can't.
5. `npm run audit:spikes -- <pack>` (after `npm run data`) must report 0 for the pack, or each line left must be
   explained in the plan file (it reads quest data, so a quest giver listed as an "objective" is a false hit).

## Writing steps

1. **Town stop:** one step per visit. First line `Town stop N, <place> (level ~X).` Then one text line per NPC:
   `Name (where, x, y): turn in A, B. Accept C.` with one `goto` per NPC in `actions`, in the same order. Say what to
   carry for later and what must be done now. Train on the stop where new spells appear.
2. **Field trip:** one step per area. First line says where and the level. Then one line per objective: counts, mob
   names with levels, place. Merge quests that share mobs or ground. The addon shows them as one card when they lie
   together; *then*, *first*, *last*, *after*, *before*, *once* and *until* in a line keep it apart, so write them only
   where the order matters. An objective number is the game's order (`GetQuestObjectives`), not QuestieDB's: leave it out
   when it is not known (`npm run audit:objectives`). The 211 numbers of 1-20 and the dungeons that were written before
   this rule stay until a play log confirms them, because each waypoint of such a step ticks on its number; the audit
   and CI fail when there are more of them than that.
3. **Travel** is a line inside the next step unless it needs its own (flight path, zeppelin, hearth).
4. No filler (`Work through X`, `Complete X`). No one-NPC-at-a-time steps. No text copied from a guide: write it fresh.
5. Class, race and profession lines stay separate short steps with `classes` / `filter`, so others don't see them.
   Use a race filter only when the quest itself is race-locked in the quest data. Race never says where someone came
   from: use a `start` filter for that ([ROUTE_CONTINUITY.md](ROUTE_CONTINUITY.md)).
6. Escorts, elites, long detours and low drop rates: cut, or `tags.optional` with one line saying what it costs.
7. Near a level gate, add a line with the number of kills to it.
8. Never mention Balanced or Speedrun. There is one route.
9. Coordinates come from `content/` (tpf-db first, then questie-db), zone %.

## What to keep

- **Keep a quest** when its XP per extra minute beats killing the mobs around you, or it opens a chain that does, gives
  a class spell, or costs no extra time.
- **Play-tested packs are frozen.** A pack with `"status": "play-tested"` in its `pack.json` is never edited, unless
  the user brings new play data and explicitly asks for that route to be updated. If another change would need it to
  move, stop and ask; fit the untested route to the tested one instead.
- **Play-tested beats data, data beats guides.** Steps that are `verified: true` from a playtest are not rewritten for
  style alone. Change a decision only when a guide agrees with our data, or our data has a hole the guide fills and
  the ids, levels and places exist in our quest data.
- The research PDFs are second-hand and contradict each other. Use them for order, level checks and skip lists. Their
  quest ids, XP and coordinates must be checked here. Claims that can't be checked stay out.

## Rules that keep the packs working together

- Keep the pack folder, pack id and **every step id that still has a job**. Merging steps keeps one of the old ids.
  Ids that `research/dungeons/integration-plan.json` names (`afterStepId`, `movePickupsFrom`) must survive on a step
  near the same place; don't edit that file.
- A quest is turned in by exactly one pack on a line. Stay inside your pack's folder; if a quest should move to another
  pack, write it under "Hand-over notes" in your plan file instead.
- Quests carried across a hand-over are listed in the plan file and in the next pack's arrival step.
- Segment files follow hub or zone visits, 15–60 steps at most. Delete segment files that end up empty and update
  `pack.json` (`segments`, and `levels` when the real range changed).
- Plan file: `research/playtests/<pack>-plan.md`, one per pack: what changed and why, what is unverified, sim levels
  at each hub, spikes left, hand-over notes.

## Done means

From `web/`: `npm run data`, `npx tsc --noEmit`, `npm test`, `npm run xp:gate`, `npm run audit:spikes -- <pack>` all
clean, and the integrity error count (`npm run data` prints it) no higher than before you started.
