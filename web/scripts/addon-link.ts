/**
 * Links addon/ForeverGuide* into the game's AddOns folder (directory junctions, no admin rights), so that an edit in the repo
 * is in the game after /reload. A new file or folder, or a changed .toc, needs a restart of the game.
 *
 *   npm run addon:link                  link every ForeverGuide* folder that is not there yet
 *   npm run addon:unlink                take our links away again; what they point at is never touched
 *   ... -- --dry-run                    say what would happen, change nothing
 *   ... -- --game <folder>              the _forever_ folder (or the one above it)
 *
 * A real folder or a link to somewhere else is never replaced or removed: the command stops and names it.
 */
import { existsSync, lstatSync, readdirSync, realpathSync, rmdirSync, statSync, symlinkSync, unlinkSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseArgs } from "node:util";
import { sourceFolders } from "./addon-install.ts";
import { DEFAULT_GAME, gameFolder } from "./addon-results.ts";

const SOURCE = fileURLToPath(new URL("../../addon", import.meta.url));

/** "none", "ours" (a link to this repo's folder), "other" (a link elsewhere, also a dead one) or "real". */
export function kind(path: string, target: string): "none" | "ours" | "other" | "real" {
  const stat = lstatSync(path, { throwIfNoEntry: false });
  if (!stat) return "none";
  if (!stat.isSymbolicLink()) return "real";
  try {
    return realpathSync(path) === realpathSync(target) ? "ours" : "other";
  } catch {
    return "other";
  }
}

function addonsFolder(game: string): string {
  const addons = join(gameFolder(game), "Interface", "AddOns");
  if (!existsSync(addons) || !statSync(addons).isDirectory()) throw new Error(`No AddOns folder at ${addons}. Pass the game's _forever_ folder with --game.`);
  return addons;
}

export function link(source: string, game: string, dryRun: boolean): string[] {
  const addons = addonsFolder(game);
  const names = sourceFolders(source);
  if (!names.includes("ForeverGuide")) throw new Error(`No ForeverGuide addon in ${source}.`);
  const kinds = new Map(names.map((n) => [n, kind(join(addons, n), join(source, n))]));
  // Everything is checked before the first link is made.
  const blocked = names.filter((n) => kinds.get(n) === "real" || kinds.get(n) === "other");
  if (blocked.length) throw new Error(`Not a link to this project, so not touched: ${blocked.join(", ")} in ${addons}. Move them away and try again. Nothing was changed.`);
  const log: string[] = [];
  for (const n of names) {
    if (kinds.get(n) === "ours") {
      log.push(`already linked ${n}`);
      continue;
    }
    if (!dryRun) symlinkSync(join(source, n), join(addons, n), "junction");
    log.push(`${dryRun ? "would link" : "linked"} ${n}`);
  }
  log.push(dryRun ? `Nothing changed (dry run): ${addons}` : `Done: ${addons}. After an edit: /reload. After a new file, folder or .toc change: restart the game.`);
  return log;
}

export function unlink(source: string, game: string, dryRun: boolean): string[] {
  const addons = addonsFolder(game);
  const log: string[] = [];
  for (const n of sourceFolders(source)) {
    const path = join(addons, n);
    const k = kind(path, join(source, n));
    if (k === "real" || k === "other") log.push(`left alone ${n} (not our link)`);
    if (k !== "ours") continue;
    if (!dryRun) {
      // Only the link itself: neither call follows it, and rmdir refuses a folder with something in it.
      try {
        unlinkSync(path);
      } catch {
        rmdirSync(path);
      }
    }
    log.push(`${dryRun ? "would unlink" : "unlinked"} ${n}`);
  }
  // A link of ours whose folder is gone from the repo is named, not guessed at.
  const dead = readdirSync(addons).filter((n) => /^ForeverGuide(_|$)/.test(n) && !existsSync(join(addons, n)));
  if (dead.length) log.push(`dead links, delete by hand: ${dead.join(", ")}`);
  return log.length ? log : ["Nothing is linked."];
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    const { values } = parseArgs({ options: { game: { type: "string" }, "dry-run": { type: "boolean" }, remove: { type: "boolean" } } });
    const run = values.remove ? unlink : link;
    console.log(run(SOURCE, values.game ?? DEFAULT_GAME, values["dry-run"] ?? false).join("\n"));
  } catch (e) {
    console.error(e instanceof Error ? e.message : String(e));
    process.exitCode = 1;
  }
}
