/** Writes ForeverGuide_All (the fallback of the Loader, made from the modules) into a folder: the release workflow adds it to the zip. */
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { ALL, fallbackFiles } from "./addon-install.ts";

const to = process.argv[2];
if (!to) throw new Error("addon-pack.ts <folder>");
const files = fallbackFiles(fileURLToPath(new URL("../../addon", import.meta.url)));
if (!files.size) throw new Error("no modules");
for (const [name, text] of files) {
  const path = join(to, ALL, name);
  mkdirSync(dirname(path), { recursive: true });
  writeFileSync(path, text);
}
console.log(`${ALL}: ${files.size} files`);
