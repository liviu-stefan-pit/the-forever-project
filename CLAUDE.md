# The Forever Project

Notes for anyone (or any agent) changing this repo. `CONTRIBUTING.md` has the setup and required checks.

## Before touching a route (`research/routes/`)

Read, in this order:

1. [docs/ROUTE_CONTINUITY.md](docs/ROUTE_CONTINUITY.md): how one guide leads into the next. Every guide opens with an
   arrival step, and nothing ever asks the player where they came from.
2. [docs/ROUTE_STYLE.md](docs/ROUTE_STYLE.md): how steps are written, level rules, merge points, what "done" means.
3. [docs/ROUTE_FILES.md](docs/ROUTE_FILES.md): file layout. Never rename a step id that still has a job.

Changing where a guide ends means fixing the next guide's arrival step in the same change.
