"""Insert class gear steps (weapons, wands, weapon skills, reward picks, "you are behind" checks) into route packs.

The steps are written in a spec file, one per phase (research/gear/steps-*.json):

    {"steps": [{"pack": "mulgore-1-12", "after": "mulgore-1-12:031", "step": {"id": "mulgore-1-12:weapon-bh-warrior", ...}}]}

Each step goes into the segment file that holds `after`, right after it and after any gear steps already placed
behind it by this spec (so the order in the spec is kept). A step whose id already exists is replaced in place, so
running the tool twice changes nothing. Packs are found by id under research/routes/.

    python -I research/tools/gear_steps.py research/gear/steps-1-20.json [--check]
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ROUTES = ROOT / "research" / "routes"
FIELDS = ["id", "tags", "text", "actions", "conditions", "filter", "classes", "sources", "verified"]


def read(p: Path):
    return json.loads(p.read_text(encoding="utf-8"))


def write(p: Path, doc) -> None:
    p.write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")


def pack_dirs() -> dict[str, Path]:
    out = {}
    for m in ROUTES.rglob("pack.json"):
        out[read(m)["id"]] = m.parent
    return out


def ordered(step: dict) -> dict:
    """Same key order as the hand-written gear steps."""
    keys = [k for k in FIELDS if k in step] + [k for k in step if k not in FIELDS]
    return {k: step[k] for k in keys}


def main(argv: list[str]) -> int:
    spec = read(Path(argv[0]))
    check = "--check" in argv
    dirs = pack_dirs()
    segs: dict[Path, dict] = {}
    changed: set[Path] = set()
    placed_after: dict[str, str] = {}  # anchor id -> last gear id placed behind it
    errors = []
    for entry in spec["steps"]:
        pack, after, step = entry["pack"], entry["after"], ordered(entry["step"])
        if not step["id"].startswith(pack + ":"):
            errors.append(f"{step['id']}: id must start with {pack}:")
            continue
        folder = dirs.get(pack)
        if folder is None:
            errors.append(f"{step['id']}: no pack {pack}")
            continue
        manifest = read(folder / "pack.json")
        files = [folder / s for s in manifest["segments"]]
        for f in files:
            if f not in segs:
                segs[f] = read(f)
        # existing copy: replace in place
        hit = next(((f, i) for f in files for i, s in enumerate(segs[f]["steps"]) if s["id"] == step["id"]), None)
        if hit:
            f, i = hit
            if segs[f]["steps"][i] != step:
                segs[f]["steps"][i] = step
                changed.add(f)
            placed_after[after] = step["id"]
            continue
        anchor = placed_after.get(after, after)
        loc = next(((f, i) for f in files for i, s in enumerate(segs[f]["steps"]) if s["id"] == anchor), None)
        if loc is None:
            errors.append(f"{step['id']}: anchor {anchor} not found in {pack}")
            continue
        f, i = loc
        segs[f]["steps"].insert(i + 1, step)
        placed_after[after] = step["id"]
        changed.add(f)
    for e in errors:
        print("error:", e, file=sys.stderr)
    if errors:
        return 1
    for f in sorted(changed):
        print(("would change " if check else "wrote ") + str(f.relative_to(ROOT)))
        if not check:
            write(f, segs[f])
    return 1 if (check and changed) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
