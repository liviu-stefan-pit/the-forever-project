/**
 * Play-tested packs are frozen: fails when a change touches a route pack that was already
 * `"status": "play-tested"` at the base of the change.
 *
 *   node --experimental-strip-types scripts/frozen-packs.ts --base <git ref>
 *   npm run audit:frozen -- --base origin/main
 *
 * A pack's folder under research/routes/ is frozen when its pack.json says play-tested at the
 * base ref. Any added, changed, deleted or renamed file in that folder fails the check, unless a
 * commit in base..HEAD carries the trailer `Play-Data-Update: <pack id>`. That trailer is only for
 * a change the user asked for with new play data (see CLAUDE.md, "Play-tested routes are frozen").
 *
 * The generated Lua is not checked here: it only follows the routes, and `addon:data --check`
 * already fails when it does not match them.
 *
 * Exit 0 when nothing frozen changed, 1 otherwise. In GitHub Actions it also writes an error
 * annotation per changed file.
 */
import { execFileSync } from "node:child_process";
import { fileURLToPath, pathToFileURL } from "node:url";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const ROUTES = "research/routes/";
export const TRAILER = "Play-Data-Update";

export interface FrozenPack {
  id: string;
  /** Repository-relative folder, forward slashes, ending in "/". */
  dir: string;
}

export interface FrozenViolation {
  pack: FrozenPack;
  path: string;
}

/** Changed paths that fall inside a frozen pack whose id no approval trailer names. */
export function findViolations(frozen: FrozenPack[], changed: string[], approved: Set<string>): FrozenViolation[] {
  const out: FrozenViolation[] = [];
  for (const raw of changed) {
    const path = raw.replace(/\\/g, "/");
    const pack = frozen.find((p) => path.startsWith(p.dir));
    if (pack && !approved.has(pack.id)) out.push({ pack, path });
  }
  return out;
}

/** Pack ids named by `Play-Data-Update:` trailers in the given commit messages. */
export function approvedPackIds(messages: string): Set<string> {
  const ids = new Set<string>();
  const re = new RegExp(`^${TRAILER}:\\s*(.+)$`, "gim");
  for (const m of messages.matchAll(re)) {
    for (const id of (m[1] ?? "").split(/[\s,]+/)) if (id) ids.add(id);
  }
  return ids;
}

function git(args: string[]): string {
  return execFileSync("git", args, { cwd: ROOT, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
}

/** Packs that are play-tested at `ref`. */
export function frozenPacksAt(ref: string): FrozenPack[] {
  const files = git(["ls-tree", "-r", "--name-only", ref, "--", ROUTES]).split("\n");
  const packs: FrozenPack[] = [];
  for (const file of files) {
    if (!file.endsWith("/pack.json")) continue;
    let manifest: { id?: string; status?: string };
    try {
      manifest = JSON.parse(git(["show", `${ref}:${file}`]));
    } catch {
      continue;
    }
    if (manifest.status !== "play-tested") continue;
    const dir = file.slice(0, -"pack.json".length);
    packs.push({ id: manifest.id ?? dir, dir });
  }
  return packs;
}

function main(argv: string[]): number {
  const at = argv.indexOf("--base");
  const base = at >= 0 ? argv[at + 1] : "origin/main";
  if (!base || /^0+$/.test(base)) {
    console.log("frozen-packs: no base commit (new branch), nothing to compare.");
    return 0;
  }
  const mergeBase = git(["merge-base", base, "HEAD"]).trim();
  const frozen = frozenPacksAt(mergeBase);
  if (frozen.length === 0) {
    console.log("frozen-packs: no play-tested packs at the base.");
    return 0;
  }
  // --no-renames: a rename shows as a delete of the old path and an add of the new one.
  const changed = git(["diff", "--name-only", "--no-renames", mergeBase, "HEAD", "--", ROUTES])
    .split("\n")
    .filter(Boolean);
  const approved = approvedPackIds(git(["log", "--format=%B", `${mergeBase}..HEAD`]));
  const violations = findViolations(frozen, changed, approved);

  console.log(`frozen-packs: play-tested at base: ${frozen.map((p) => p.id).join(", ")}`);
  if (approved.size) console.log(`frozen-packs: approved by ${TRAILER}: ${[...approved].join(", ")}`);
  if (violations.length === 0) {
    console.log("frozen-packs: no play-tested pack changed.");
    return 0;
  }
  for (const v of violations) {
    const msg = `play-tested pack '${v.pack.id}' is frozen; this change edits it`;
    if (process.env.GITHUB_ACTIONS) console.log(`::error file=${v.path}::${msg}`);
    console.error(`${v.path}: ${msg}`);
  }
  console.error(
    `\nPlay-tested packs change only when the user brings new play data and asks for that route to be updated.\n` +
      `Undo these edits, or, for such a requested update, add the trailer '${TRAILER}: <pack id>' to a commit.`,
  );
  return 1;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? "").href) {
  process.exit(main(process.argv.slice(2)));
}
