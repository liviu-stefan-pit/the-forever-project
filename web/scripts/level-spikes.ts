/**
 * Level spikes: steps that send the player against mobs well above the level the XP sim says they are.
 *
 *   npm run audit:spikes [-- <packId> ...]      (after `npm run data`)
 *
 * A step is flagged when a non-elite objective mob is SPIKE or more levels above the player, or an elite one
 * is at or above the player's level. Dungeon and optional steps are skipped. Reports only; never fails.
 */
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { isHordeFriendlyNpc } from "../src/lib/xp/simulate.ts";
import { loadBuiltGuides, loadSimTables } from "./xp-sim.ts";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
/** Orange and harder: misses, resists and extra adds start to kill solo players here. */
const SPIKE = 3;

const only = process.argv.slice(2);
const tables = loadSimTables(ROOT);
let total = 0;
for (const g of loadBuiltGuides(join(ROOT, "web/public/data"))) {
  if (g.subgroup === "Dungeons" || (only.length && !only.includes(g.slug))) continue;
  let level = g.minLevel;
  const lines: string[] = [];
  for (const s of g.steps) {
    if (!s.dungeon && !s.tags.optional) {
      for (const a of s.actions) {
        if (a.type !== "complete") continue;
        const q = tables.quests.get(a.questId);
        for (const c of q?.objectives?.creatures ?? []) {
          const npc = tables.npcs.get(c.id);
          const mob = npc?.minLevel;
          // A level of 100 or more is the data's "no level" (a boss-flagged quest giver), not a mob to fight.
          if (mob === undefined || mob >= 100 || isHordeFriendlyNpc(npc)) continue;
          const elite = npc!.rank === 1 || npc!.rank === 2;
          const over = mob - Math.floor(level);
          if (elite ? over >= 0 : over >= SPIKE) {
            lines.push(`  ${s.id}: player ~${level.toFixed(1)}, ${elite ? "ELITE " : ""}${npc!.name} ${mob} (+${over}) for ${q!.name} (${q!.id})`);
          }
        }
      }
    }
    level = s.sim?.balanced?.level ?? level;
  }
  const uniq = [...new Set(lines)];
  total += uniq.length;
  console.log(`${g.slug}: ${uniq.length} spike(s)`);
  for (const l of uniq) console.log(l);
}
console.log(`level-spikes: ${total} in total`);
