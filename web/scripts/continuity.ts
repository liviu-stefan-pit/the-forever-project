/**
 * Route continuity: every guide picks the player up where the one before it left them.
 * The rules, and how to write an arrival step, are in docs/ROUTE_CONTINUITY.md. Runs in `npm test`.
 */
import type { Step } from "../../contracts/schema.ts";
import { ROUTE_CHAINS, startName } from "../src/lib/routeChains.ts";
import { sees } from "./turnin-check.ts";

/**
 * Guides from before these rules, not rebuilt yet. Take a slug out when you rebuild its pack. Never add one.
 */
export const NOT_REBUILT: ReadonlySet<string> = new Set([
  "horde-20-40-06-stv-arathi",
  "horde-20-40-07-swamp-riverglades",
  "horde-40-60-01-riverglades-stv",
  "horde-40-60-02-riverglades-arathi",
  "horde-40-60-03-tanaris-feralas",
  "horde-40-60-04-hinterlands-azshara",
  "horde-40-60-05-ungoro-felwood",
  "horde-40-60-06-plaguelands",
  "horde-40-60-07-hyjal-winterspring",
  "horde-40-60-08-hyjal-to-60",
  "horde-40-60-09-wrapup",
]);

/** The lines of an arrival step, in this order. */
export const ARRIVAL_LINES = ["You come from:", "Get there:", "With you:", "First:"] as const;

const RACES = ["Orc", "Troll", "Tauren", "Undead", "Skyborne"];
const CLASSES = ["Warrior", "Hunter", "Rogue", "Priest", "Shaman", "Mage", "Warlock", "Druid", "Paladin"];
/** Text that leaves it to the player to work out whether a step is theirs. */
const ASKS_ORIGIN = /\b(if you (came|come) (from|another way)|you came another way|where to start)\b|\b(from|for characters from) (Durotar|Mulgore|Zephras Isle|Tirisfal|Silverpine)\b/i;

export interface ContinuityPack {
  id: string;
  steps: readonly Step[];
}

const plain = (s: Step) => s.text.map((l) => l.segments.map((x) => x.t).join(""));

export function continuityProblems(
  packs: readonly ContinuityPack[],
  chains: readonly { packs: { balanced: readonly string[] } }[] = ROUTE_CHAINS,
  notRebuilt: ReadonlySet<string> = NOT_REBUILT,
): string[] {
  const out = new Set<string>();
  const byId = new Map(packs.map((p) => [p.id, p]));
  const startSlugs = new Set(chains.map((c) => c.packs.balanced[0]!));
  for (const p of packs) {
    for (const s of p.steps) {
      const filters = [s.filter, ...s.text.map((l) => l.filter), ...s.actions.map((a) => a.filter)];
      for (const t of filters.flatMap((f) => f?.any ?? []).flat()) {
        if (t.start === undefined) continue;
        if (t.not) out.add(`${s.id}: a start filter can't be negated; list the starts it is for`);
        if (!startSlugs.has(t.start)) out.add(`${s.id}: unknown start "${t.start}"`);
      }
      if (s.tags.arrival && startSlugs.has(p.id)) out.add(`${s.id}: a level 1 guide has no arrival step`);
    }
  }

  for (const chain of chains) {
    const [start, ...rest] = chain.packs.balanced;
    for (const slug of rest) {
      const pack = byId.get(slug);
      if (!pack || notRebuilt.has(slug)) continue;
      const shared = chains.filter((c) => c.packs.balanced.includes(slug)).length > 1;
      for (const race of RACES)
        for (const cls of CLASSES) {
          const own = pack.steps.filter((s) => sees(s, race, cls, start));
          const who = `from ${startName(start!)}`;
          const first = own[0];
          const count = own.filter((s) => s.tags.arrival).length;
          if (!first?.tags.arrival) out.add(`${slug}: the first step ${who} is ${first?.id ?? "missing"}, not an arrival step`);
          const map = (s?: Step) => s?.actions.find((a) => a.type === "goto")?.at.mapId;
          const stop = own.find((s) => !s.tags.arrival && map(s) !== undefined);
          if (first?.tags.arrival && stop && map(first) !== undefined && map(first) !== map(stop)) {
            out.add(`${first.id}: its first goto must be on the map of the first stop (${stop.id}), or the guide opens on an empty map`);
          }
          if (count > 1) out.add(`${slug}: ${count} arrival steps ${who}, expected one`);
        }
      for (const s of pack.steps) {
        const text = plain(s);
        if (s.tags.arrival) {
          const heads = ARRIVAL_LINES.map((h) => text.findIndex((t) => t.startsWith(h)));
          if (heads.some((h, i) => h !== i)) out.add(`${s.id}: must open with the lines ${ARRIVAL_LINES.map((h) => `"${h}"`).join(", ")}`);
          if (!/\blevel ~?\d+/.test(text[0] ?? "")) out.add(`${s.id}: "You come from:" must say the level`);
          if (!/[Hh]earthstone/.test(text[2] ?? "")) out.add(`${s.id}: "With you:" must say where the hearthstone is set`);
          if (s.actions.some((a) => a.type !== "goto")) out.add(`${s.id}: an arrival step has only goto actions`);
          if (!s.actions.length) out.add(`${s.id}: needs a goto for the place it sends the player to`);
          if (s.tags.optional || s.dungeon || s.dungeonsOff || s.classes?.length || s.roles?.length) out.add(`${s.id}: an arrival step can't be optional or depend on class, role or dungeons`);
        } else if (shared && text.some((t) => ASKS_ORIGIN.test(t))) {
          out.add(`${s.id}: asks the player where they came from; use a start filter instead`);
        }
      }
    }
  }
  return [...out].sort();
}
