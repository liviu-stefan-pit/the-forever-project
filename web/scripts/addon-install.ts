/**
 * Copies addon/ForeverGuide (the guide) and addon/ForeverGuide_Test (the test recorder) into the game's AddOns folder, and
 * removes what versions up to 0.3 left there: then the guide was a folder for each part and each guide.
 *
 *   npm run addon:install -- --dry-run    say what would happen, change nothing
 *   npm run addon:install                 copy (replaces ForeverGuide* folders, touches nothing else)
 *   npm run addon:install -- --game <folder>   the _forever_ folder (or the one above it)
 */
import { cpSync, existsSync, lstatSync, readFileSync, readdirSync, realpathSync, rmSync, statSync } from "node:fs";
import { basename, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseArgs } from "node:util";
import { DEFAULT_GAME, gameFolder } from "./addon-results.ts";

const SOURCE = fileURLToPath(new URL("../../addon", import.meta.url));
const OURS = /^ForeverGuide(_[A-Za-z0-9]+)*$/;

/**
 * Is this folder of the AddOns folder a part or a guide of ForeverGuide 0.3 or older? Its .toc says so; the copy of
 * everything and the two load tests of the recorder are known by name. A link is never one: it is somebody's own.
 */
export function isOldPart(addons: string, name: string): boolean {
  const dir = join(addons, name);
  if (!lstatSync(dir, { throwIfNoEntry: false })?.isDirectory()) return false;
  if (/^ForeverGuide_(All|TestLoad[AB])$/.test(name)) return true;
  const toc = join(dir, `${name}.toc`);
  return existsSync(toc) && /^## X-ForeverGuide-(Data|Part):/m.test(readFileSync(toc, "utf8"));
}

/** Folders to copy: named like ours and with their own .toc. */
export function sourceFolders(source: string): string[] {
  return readdirSync(source, { withFileTypes: true })
    .filter((e) => e.isDirectory() && OURS.test(e.name) && existsSync(join(source, e.name, `${e.name}.toc`)))
    .map((e) => e.name)
    .sort();
}

export function install(source: string, game: string, dryRun: boolean): string[] {
  const addons = join(gameFolder(game), "Interface", "AddOns");
  if (!existsSync(addons) || !statSync(addons).isDirectory()) {
    throw new Error(`No AddOns folder at ${addons}. Pass the game's _forever_ folder with --game.`);
  }
  const names = sourceFolders(source);
  const targets = names;
  if (!names.includes("ForeverGuide")) throw new Error(`No ForeverGuide addon in ${source}.`);
  const present = (path: string) => lstatSync(path, { throwIfNoEntry: false });
  // Links made by `npm run addon:link` already show what is in the repo; nothing is written through them.
  const linked = new Set(names.filter((name) => {
    const path = join(addons, name);
    return present(path)?.isSymbolicLink() && existsSync(path) && realpathSync(path) === realpathSync(join(source, name));
  }));
  // Everything is checked before the first folder changes.
  for (const name of targets) {
    const found = present(join(addons, name));
    if (!linked.has(name) && found && !found.isDirectory()) throw new Error(`${join(addons, name)} is a link or a file, not a folder. Nothing was changed.`);
  }
  const log = targets.map((name) => linked.has(name) ? `linked ${name}, nothing to do` : `${dryRun ? "would " : ""}${present(join(addons, name)) ? "replace" : "add"} ${name}`);
  if (!dryRun) {
    for (const name of names) {
      if (linked.has(name)) continue;
      const to = join(addons, name);
      rmSync(to, { recursive: true, force: true });
      cpSync(join(source, name), to, {
        recursive: true,
        filter: (path) => basename(path) !== "tests" && !basename(path).startsWith("."),
      });
    }
  }
  const stale = readdirSync(addons).filter((n) => OURS.test(n) && !targets.includes(n));
  const old = stale.filter((n) => isOldPart(addons, n));
  for (const name of old) {
    log.push(`${dryRun ? "would remove" : "removed"} ${name}, a folder of ForeverGuide 0.3 or older`);
    if (!dryRun) rmSync(join(addons, name), { recursive: true, force: true });
  }
  const others = stale.filter((n) => !old.includes(n));
  if (others.length) log.push(`not ours to remove, delete by hand if unused: ${others.join(", ")}`);
  log.push(dryRun ? `Nothing changed (dry run): ${addons}` : `Done: ${addons}. Restart the game if it is running.`);
  return log;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    const { values } = parseArgs({ options: { game: { type: "string" }, "dry-run": { type: "boolean" } } });
    console.log(install(SOURCE, values.game ?? DEFAULT_GAME, values["dry-run"] ?? false).join("\n"));
  } catch (e) {
    const code = (e as NodeJS.ErrnoException).code;
    console.error(code === "EPERM" || code === "EACCES" || code === "EBUSY"
      ? `The game folder cannot be written (${code}). Close the game and try again, if needed from an administrator terminal.`
      : e instanceof Error ? e.message : String(e));
    process.exitCode = 1;
  }
}
