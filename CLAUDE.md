# The Forever Project

Notes for anyone (or any agent) changing this repo. `CONTRIBUTING.md` has the setup and required checks.

## Play-tested routes are frozen (strict, no exceptions)

A route pack whose `pack.json` has `"status": "play-tested"` must never be changed by an agent: not its steps, not its
`pack.json`, not its generated Lua, not for style, cleanup, renames, merges, fixes or to make another change fit. The
only exception: the user brings new play data (an AdventureLog run, notes from playing it) **and** explicitly asks
for that route to be updated in that request. Earlier approval does not carry over to a later change.

If a task would touch a play-tested pack (for example the previous guide's end moves and this pack's arrival step
would need to follow), stop and ask the user instead; change the other route to fit the tested one where you can.

Two checks enforce this. In Claude Code, `.claude/hooks/frozen-packs.mjs` makes every edit or shell command that
touches a play-tested pack ask the user first. In CI, "Play-tested packs unchanged" (`web/scripts/frozen-packs.ts`)
fails a change that edits a pack that was play-tested at its base. For an update the user asked for with new play
data, the commit carries the trailer `Play-Data-Update: <pack id>`; never add that trailer on your own.

## Before touching a route (`research/routes/`)

Read, in this order:

1. [docs/ROUTE_CONTINUITY.md](docs/ROUTE_CONTINUITY.md): how one guide leads into the next. Every guide opens with an
   arrival step, and nothing ever asks the player where they came from.
2. [docs/ROUTE_STYLE.md](docs/ROUTE_STYLE.md): how steps are written, level rules, merge points, what "done" means.
3. [docs/ROUTE_FILES.md](docs/ROUTE_FILES.md): file layout. Never rename a step id that still has a job.

Edit only `research/routes/`. Never edit the generated Lua
(`addon/ForeverGuide/Data/*.lua`, and the list of those files at the end of `ForeverGuide.toc`): `npm run data`, `npm run dev` and `npm run build` in
`web/` rewrite it from the routes. Commit the regenerated files with the route edit; CI fails when they differ.

Changing where a guide ends means fixing the next guide's arrival step in the same change.
