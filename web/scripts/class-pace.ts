/**
 * Class pace: how far each class runs ahead of (or falls behind) the character the route is written for.
 *
 *   node --experimental-strip-types scripts/class-pace.ts [--data DIR] [--out DIR]
 *   npm run audit:classes            (after `npm run data`)
 *
 * The XP simulator walks every chain as one Warrior (`simulate.ts`, WALKER_CLASS), so the "level ~X" of the headings, the
 * training steps and the level gate are that Warrior's. A class with quests of its own (the Undead Paladin's chain, the
 * Shaman's totems, the Warlock's pets …) has more XP at the same step. This walks the same chains once per class and
 * says, per pack, how many levels each class is ahead at the pack's end.
 *
 * A report, not a gate: it always exits 0. It writes `class-pace.json` to data/reports and prints the classes that differ.
 */
import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { CLASS_MASK } from "../src/state/raceClassMask.ts";
import { LEVELING_CHAINS, simulateGuides } from "../src/lib/xp/simulate.ts";
import { loadBuiltGuides, loadSimTables } from "./xp-sim.ts";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const BASE = "Warrior";
/** Levels ahead or behind that are worth a line. */
const NOTABLE = 0.2;

export interface ClassPaceRow {
  chainId: string;
  cls: string;
  pack: string;
  /** Simulated level at the pack's end as this class, and as the Warrior the route is written for. */
  end: number;
  base: number;
  /** end − base. */
  ahead: number;
}

export function classPace(dataDir: string, root = ROOT): ClassPaceRow[] {
  const guides = loadBuiltGuides(dataDir);
  const tables = loadSimTables(root);
  const now = new Date(0).toISOString();
  const ends = (cls: string) => simulateGuides(guides, tables, now, { walkerClass: cls }).report.chains.filter((c) => c.mode === "balanced");
  const base = ends(BASE);
  const rows: ClassPaceRow[] = [];
  for (const cls of Object.keys(CLASS_MASK)) {
    if (cls === BASE) continue;
    for (const chain of ends(cls)) {
      const warrior = base.find((c) => c.chainId === chain.chainId);
      const packs = LEVELING_CHAINS.find((c) => c.id === chain.chainId)?.packs ?? [];
      for (const pack of packs) {
        const end = chain.packEnds[pack];
        const was = warrior?.packEnds[pack];
        if (typeof end !== "number" || typeof was !== "number") continue;
        rows.push({ chainId: chain.chainId, cls, pack, end, base: was, ahead: Math.round((end - was) * 100) / 100 });
      }
    }
  }
  return rows;
}

function main(): void {
  const arg = (name: string, fallback: string) => {
    const i = process.argv.indexOf(name);
    return i >= 0 && process.argv[i + 1] ? process.argv[i + 1]! : fallback;
  };
  const dataDir = arg("--data", join(ROOT, "web/public/data"));
  const out = arg("--out", join(ROOT, "data/reports"));
  const rows = classPace(dataDir);
  mkdirSync(out, { recursive: true });
  writeFileSync(join(out, "class-pace.json"), `${JSON.stringify({ base: BASE, rows }, null, 2)}\n`);
  const notable = rows.filter((r) => Math.abs(r.ahead) >= NOTABLE);
  console.log(`[class-pace] ${rows.length} class × pack ends compared with the ${BASE}; ${notable.length} differ by ${NOTABLE} level or more -> ${join(out, "class-pace.json")}`);
  // The first pack of each chain and class where it shows, and the largest lead.
  const seen = new Map<string, { first: ClassPaceRow; most: ClassPaceRow }>();
  for (const r of notable) {
    const key = `${r.chainId}/${r.cls}`;
    const s = seen.get(key);
    if (!s) seen.set(key, { first: r, most: r });
    else if (Math.abs(r.ahead) > Math.abs(s.most.ahead)) s.most = r;
  }
  for (const [key, s] of seen) {
    const sign = (n: number) => `${n >= 0 ? "+" : ""}${n.toFixed(2)}`;
    console.log(`[class-pace] ${key}: ${sign(s.first.ahead)} level at the end of ${s.first.pack} (${s.first.end.toFixed(2)} against ${s.first.base.toFixed(2)}), most ${sign(s.most.ahead)} in ${s.most.pack}`);
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) main();
