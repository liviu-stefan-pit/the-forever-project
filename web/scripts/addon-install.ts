/**
 * Copies addon/ForeverGuide* (the guide, its modules and the test recorder) into the game's AddOns folder, and makes
 * ForeverGuide_All there from the modules.
 *
 *   npm run addon:install -- --dry-run    say what would happen, change nothing
 *   npm run addon:install                 copy (replaces ForeverGuide* folders, touches nothing else)
 *   npm run addon:install -- --game <folder>   the _forever_ folder (or the one above it)
 */
import { cpSync, existsSync, lstatSync, mkdirSync, readFileSync, readdirSync, realpathSync, rmSync, statSync, writeFileSync } from "node:fs";
import { basename, dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseArgs } from "node:util";
import { DEFAULT_GAME, gameFolder } from "./addon-results.ts";

const SOURCE = fileURLToPath(new URL("../../addon", import.meta.url));
const OURS = /^ForeverGuide(_[A-Za-z0-9]+)*$/;

/** The fallback of the Loader (plan §5.4): every module's data in one ordinary addon, off until the Loader needs it. */
export const ALL = "ForeverGuide_All";

/** Its files by name, from the modules in `source`; empty when there are none. Nothing of it is kept in the repo. */
export function fallbackFiles(source: string): Map<string, string> {
  const out = new Map<string, string>();
  const list: string[] = [];
  let version = "";
  for (const name of sourceFolders(source)) {
    const toc = readFileSync(join(source, name, `${name}.toc`), "utf8");
    if (!/^## X-ForeverGuide-(Data|Part):/m.test(toc)) continue;
    version ||= /^## Interface:.*$/m.exec(toc)![0] + "\n" + /^## Version:.*$/m.exec(toc)![0];
    for (const line of toc.split(/\r?\n/).map((l) => l.trim()).filter((l) => l && !l.startsWith("#"))) {
      if (out.has(line.replaceAll("\\", "/"))) throw new Error(`two parts of the addon have a file called ${line}`);
      out.set(line.replaceAll("\\", "/"), readFileSync(join(source, name, line.replaceAll("\\", "/")), "utf8"));
      list.push(line);
    }
  }
  if (!list.length) return out;
  out.set(
    `${ALL}.toc`,
    [version, "## Title: ForeverGuide data: all guides", "## Notes: Only for a game that cannot load guides one by one. Leave it off.",
      "## DefaultState: disabled", "## Dependencies: ForeverGuide", "", ...list, ""].join("\n"),
  );
  return out;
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
  const all = fallbackFiles(source);
  const targets = all.size ? [...names, ALL] : names;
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
  if (!dryRun && all.size) {
    rmSync(join(addons, ALL), { recursive: true, force: true });
    for (const [name, text] of all) {
      mkdirSync(dirname(join(addons, ALL, name)), { recursive: true });
      writeFileSync(join(addons, ALL, name), text);
    }
  }
  const stale = readdirSync(addons).filter((n) => OURS.test(n) && !targets.includes(n));
  if (stale.length) log.push(`not ours to remove, delete by hand if unused: ${stale.join(", ")}`);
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
