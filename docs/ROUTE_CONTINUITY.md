# Route continuity

The route is one line from 1 to 60. The guides are only where we cut it. Nobody should ever open a guide and wonder
where to go, whether its first steps are theirs, or how to get to it. `npm test` checks the rules marked **[checked]**
(`web/scripts/continuity.ts`).

## The rules

1. **Every guide after a level 1 one opens with an arrival step** (`tags.arrival: true`), and there is exactly one
   for every way into the guide. **[checked]**
2. **A guide starts where the one before it ends.** Same town, same level (xp gate), same hearthstone, same flight
   paths, same quest log. Read the last segment of the guide before it and write those five down first. If the two
   ends don't meet, change one of the packs. Don't paper over it with text.
3. **A guide never starts from scratch.** No step may send the player to do, accept or collect something they already
   did, can't reach yet, or have outlevelled. Walk the first ten steps as someone arriving from each guide before it.
4. **A guide ends on a travel step or a town stop.** Class quests, optional extras and "not now, later" notes never
   come after it. Put them before the last town stop, or in the guide where they are done.
5. **Never ask the player where they came from.** No "if you came from X", "skip this stop", "where to start". The app
   knows the starting zone: give the step or line a `start` filter. **[checked]** in guides shared by several starts.
6. **Never use race to mean starting zone.** Any race may level in any zone. Use `race` only for race-locked quests,
   and both together when both matter (an Orc quest only Durotar hands you).
7. **Travel belongs to both sides.** The guide that ends takes the player on their way; the arrival step repeats the
   whole path in one line, for someone who logs in days later or stopped halfway.
8. **Every flight names a path the player has.** Before writing "fly to X", check that an earlier step got X's flight
   path for every start that plays this guide. Otherwise write the walk. The same goes for every hearth.
9. **Every carried quest is named** in the arrival step's "With you:" line, with the place it is handed in, and in the
   plan file's hand-over notes.

## The arrival step

Its own step, first in the first segment, for one start or for everyone. Four lines in this order **[checked]**, extra
lines after them if needed:

| Line | Says |
|---|---|
| `You come from:` | the place they stand, how they got there, and the level (`level 14 or better`, `level ~27.7`) |
| `Get there:` | the whole path to the first stop: each leg, transport, road, and coordinates. Danger on the way. |
| `With you:` | quests carried and where they go, where the hearthstone is set, flight paths they do or don't have |
| `First:` | the first stop, and what to do there first (flight path, hearthstone) |

Actions are only `goto`, on the map of the first stop **[checked]** (a section is made per map, so a goto elsewhere
opens the guide on a map with nothing on it; legs on other maps go in the text): the flight path, quests and hearthstone belong to the steps after it. It is
never optional and never depends on class, role or dungeons **[checked]**. The last guide's "Guide complete" card shows
these lines, so they must make sense without opening the guide.

```json
{
 "id": "barrens-12-20:arrive-zephras",
 "tags": { "arrival": true },
 "filter": { "any": [[{ "start": "zephras-isle" }]] },
 "text": [
  { "segments": [{ "t": "You come from: Zephras Isle, by skycutter to Skywatcher Plateau in Mulgore, level 14 or better." }] },
  { "segments": [{ "t": "Get there: Thunder Bluff → Bloodhoof Village → Camp Taurajo → the Gold Road north to the Crossroads." }] },
  { "segments": [{ "t": "With you: nothing to hand in. Your hearthstone is still in Valanaar." }] },
  { "segments": [{ "t": "First: Town stop 5 at the Crossroads (next step)." }] }
 ],
 "actions": [{ "type": "goto", "at": { "mapId": 1413, "x": 51.5, "y": 30.34, "zone": "The Barrens", "exact": true } }],
 "conditions": [], "sources": [], "verified": false
}
```

## Start filters

`{ "start": "<firstGuide slug>" }` in a filter term: `durotar-1-12`, `mulgore-1-12`, `tirisfal-1-12` (everyone through
Silverpine), `zephras-isle`. One group per start (`[[{…}], [{…}]]`), never with `not` **[checked]**. It works on a
step and on a text line. A quest action that only some starts have goes in its own step: a step counts as done from
all its quest actions, whatever their filters say.

When starts join at different levels, the low part of the guide gets the starts it is for and the others go straight
to the stop that fits their level. Both must be able to finish everything after that point: a quest opened in the low
part is either handed in there or in a step with the same filter.


## Building or rebuilding a guide (30 and up)

1. Fill this in from the guide before it, for each way in, and put it in the plan file:
   **place · level · hearthstone · flight paths · open quests · bags**.
2. Write the arrival step from it. Write the first town stop so that it starts at that place.
3. Build the guide. At the end, write the same six facts down for the next guide, and end on rule 4.
4. Open the next guide and fix its arrival step, even when it is not rebuilt yet, if your end moved.
5. Take the pack out of `NOT_REBUILT` in `web/scripts/continuity.ts`. Never add one to it.
6. Run the checks in [ROUTE_STYLE.md](ROUTE_STYLE.md#done-means), then open the end of the guide before it in the app,
   press Continue, and follow the first steps as a character of each start.

Known gaps in the guides not rebuilt yet, to fix when you get there:

- `horde-20-40-04-needles` ends on "Not now" notes for later guides after its last town stop. Its class quests also
  come after it and end in Freewind Post or Ratchet, while `horde-20-40-05-desolace` starts in Orgrimmar.
- `horde-20-40-06-stv-arathi` starts with a zeppelin from Orgrimmar; nothing brings the player there from Desolace.
- `horde-20-40-07-swamp-riverglades` starts "from Grom'gol or Stonard"; the guide before it ends in optional extras.
- `horde-40-60-01` starts on Badlands pickups (the flight to Kargath is the last step of the guide before it).
- The other 40-60 guides start on an accept with no place or path.
