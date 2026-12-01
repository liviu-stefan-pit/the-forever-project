# Alliance 1-20: the route decision (Dec 2026)

Decided from the five research files in this folder. This is the contract the plan rewrite works to.

## The line

```
elwynn-1-12 ──────────────► westfall-12-16 ─┐
zephras-isle-alliance (1-14) ─► westfall-12-16 ─┤  (joins at the Sentinel Hill stop, level 14)
dunmorogh-1-12 ───────────► lochmodan-12-16 ─┼─► redridge-16-20  (meets in Stormwind, level 16)
teldrassil-1-12 ──────────► darkshore-12-16 ─┘
```

- **Meeting point: Stormwind, level 16.** Westfall, Loch Modan and Darkshore each run out of safe quests at
  about 15.8-16.4 (each research file shows it); 17 would need 100-150 kills on mobs two levels up.
  Redridge's first gnolls are 15-17, so 16 is no spike. All four ways in land in Stormwind: the Westfall flight,
  the Deeprun Tram, the Auberdine ship, and (for the Zephras line, via Westfall) the flight from Sentinel Hill.
- `westfall-12-16` is shared by two starts, like the Horde's `barrens-12-20`: Elwynn enters at 12 at the bridge
  (Furlbrow / Saldean's farm), Zephras Isle enters at 14 at Sentinel Hill and skips the 12-14 north part
  (`start` filters on the low part, as barrens-plan.md does).
- `redridge-16-20` is shared by all four. It opens with one arrival step per start, all on the Stormwind map, then
  **Town stop 1, Stormwind**: class training, Deadmines pickups (dungeons on), the city's cheap Forever quests,
  Stormwind flight path for whoever lacks it; then east through Elwynn into Redridge. It ends at a Lakeshire town
  stop at 20, hearth in Lakeshire, carrying 145 Messenger to Darkshire into 20-30.

## Hand-over contract (every corridor pack)

1. The corridor's **last step is a travel step into Stormwind** (flight, tram, ship). Its own carried quests that
   end in Stormwind (e.g. 97914 Expanding Horizons, Westfall's Stormwind hand-ins) are handed in by the corridor
   in its own last Stormwind town stop *before* that travel line ends, or carried and named. A quest is turned in
   by exactly one pack.
2. Level on leaving: **16.0 or better in the worst-case walk**, with a quarter-level buffer where the zone allows
   (close the gap with ≤40 kills at a camp the route is already at, never a long grind).
3. Each corridor plan gets a top-level `"handover"` object for the next pack's arrival step:
   `{"place": "...", "level": "16.2", "hearthstone": "...", "flightPaths": [...], "carry": {"<qid>": "turned in at ..."},
   "path": "the whole way to Stormwind Keep, leg by leg"}`.
4. No corridor sends the player into Redridge. Redridge belongs to `redridge-16-20`.

## Rules for the rewrite (all packs)

- One route. No `@s`, no speedrun text, no "balanced". Town stops and field trips are `group` steps
  (`"title": "Town stop N, <place> (level ~X)."`), one per visit. Class/race/profession lines are their own short
  steps. Escorts, elites, long detours, low drop rates: cut or `optional` with one line on what they cost.
- Every quest id, NPC and coordinate from `content/questie-db-alliance`. Write text fresh; never copy guide prose.
- Plan file per pack plus a plan note `staging/alliance/research/<pack>-plan.md` (what changed and why, sim
  levels per hub, spikes left, hand-over notes, unverified items), like `research/playtests/barrens-plan.md`.
- `python3 -I staging/alliance/tools/build_pack.py --check staging/alliance/plans/<pack>.json` must show
  0 problems. Don't write packs (`--check` only); the lead rebuilds every pack at the end. Don't edit the tools:
  report what the builder lacks.
