/**
 * Copies addon/ForeverGuide* (the guide, its modules and the test recorder) into the game's AddOns folder.
 *
 *   npm run addon:install -- --dry-run    say what would happen, change nothing
 *   npm run addon:install                 copy (replaces ForeverGuide* folders, touches nothing else)
 *   npm run addon:install -- --game <folder>   the _forever_ folder (or the one above it)
 */
import { cpSync, existsSync, lstatSync, readdirSync, rmSync, statSync } from "node:fs";
import { basename, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseArgs } from "node:util";
import { DEFAULT_GAME, gameFolder } from "./addon-results.ts";

const SOURCE = fileURLToPath(new URL("../../addon", import.meta.url));
const OURS = /^ForeverGuide(_[A-Za-z0-9]+)*$/;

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
  if (!names.includes("ForeverGuide")) throw new Error(`No ForeverGuide addon in ${source}.`);
  const present = (path: string) => lstatSync(path, { throwIfNoEntry: false });
  // Everything is checked before the first folder changes.
  for (const name of names) {
    const found = present(join(addons, name));
    if (found && !found.isDirectory()) throw new Error(`${join(addons, name)} is a link or a file, not a folder. Nothing was changed.`);
  }
  const log = names.map((name) => `${dryRun ? "would " : ""}${present(join(addons, name)) ? "replace" : "add"} ${name}`);
  if (!dryRun) {
    for (const name of names) {
      const to = join(addons, name);
      rmSync(to, { recursive: true, force: true });
      cpSync(join(source, name), to, {
        recursive: true,
        filter: (path) => basename(path) !== "tests" && !basename(path).startsWith("."),
      });
    }
  }
  const stale = readdirSync(addons).filter((n) => OURS.test(n) && !names.includes(n));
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
