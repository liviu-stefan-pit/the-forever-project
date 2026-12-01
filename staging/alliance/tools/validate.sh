#!/usr/bin/env bash
# Validate the staged Alliance packs with the real site build, without touching the site.
#
#   bash staging/alliance/tools/validate.sh [WORKDIR]
#
# Makes a throwaway git worktree (default: $TMPDIR/alliance-validate), swaps in
#   content/questie-db      <- content/questie-db-alliance
#   research/routes         <- staging/alliance/routes (only the Alliance packs)
# and runs the data build (schema, prereq, turn-in and integrity checks) and the XP sim per pack.
# The real checkout is never modified; the worktree is removed at the end unless KEEP=1.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
WT="${1:-${TMPDIR:-/tmp}/alliance-validate}"
cd "$ROOT"
git worktree remove --force "$WT" 2>/dev/null || rm -rf "$WT"
git worktree add --detach "$WT" HEAD >/dev/null
cleanup() { if [ "${KEEP:-0}" != "1" ]; then git -C "$ROOT" worktree remove --force "$WT" >/dev/null 2>&1 || true; fi; }
trap cleanup EXIT

rm -rf "$WT/content/questie-db"
cp -r "$ROOT/content/questie-db-alliance" "$WT/content/questie-db"
# Horde-only plans that name Horde packs would only add noise; the dungeon plan is optional for the build.
mv "$WT/research/dungeons/integration-plan.json" "$WT/research/dungeons/integration-plan.horde.json" 2>/dev/null || true
ln -s "$ROOT/web/node_modules" "$WT/web/node_modules"

# The site's duplicate turn-in check only knows the Horde chains (routeChains.ts), so it would treat all Alliance
# packs as one line. Build each start's line on its own instead: that is the real rule (one turn-in per line).
LINES=(
  "elwynn-1-12 westfall-12-16 redridge-16-20"
  "zephras-isle-alliance westfall-12-16 redridge-16-20"
  "dunmorogh-1-12 lochmodan-12-16 redridge-16-20"
  "teldrassil-1-12 darkshore-12-16 redridge-16-20"
)
FAIL=0
cd "$WT/web"
for line in "${LINES[@]}"; do
  echo "== build-data: $line"
  rm -rf "$WT/research/routes" "$WT/web/public/data/guides"
  mkdir -p "$WT/research/routes/alliance-1-20"
  for id in $line; do cp -r "$ROOT/staging/alliance/routes/alliance-1-20/$id" "$WT/research/routes/alliance-1-20/"; done
  # The build's whole-chain XP pass is hardwired to the Horde packs (leveling-chain.ts) and stops with
  # "missing guide pack durotar-1-12" after the guides are written; schema / prereq / turn-in errors come first.
  LOG="$WT/build-data.log"
  node --experimental-strip-types scripts/build-data.ts >"$LOG" 2>&1 || true
  grep -v "tpf-db vs QuestieDB" "$LOG" | grep -iE "fail|error|duplicate|^- |prereq|warn" | grep -v "missing guide pack durotar" | tail -25
  if grep -q "validation failed\|check (leveling packs) failed" "$LOG" || { grep -qE "Error:|error:" "$LOG" && ! grep -q "missing guide pack durotar" "$LOG"; }; then
    echo "   build-data FAILED"; FAIL=1; continue
  fi
  echo "   build-data ok"
  for id in $line; do
    lvl="$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['levels'][0])" "$WT/research/routes/alliance-1-20/$id/pack.json")"
    echo "   -- xp-sim $id (enter $lvl)"
    node --experimental-strip-types scripts/xp-sim.ts --only "$id" --enter-level "$lvl" 2>&1 | grep -oE "[a-z0-9-]+/balanced=[0-9.]+|FAIL.*" | tail -3 | sed 's/^/      /' || true
  done
done
exit $FAIL
