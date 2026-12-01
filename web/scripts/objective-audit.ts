/**
 * Report (it writes nothing): objectives of the addon's guides that could be tracked better.
 *
 *   npm run data && npm run audit:objectives
 *
 * 1. `complete` without an objective number, of a quest with several. Fine when the line is about the whole quest. When
 *    it is about one objective, the number may be set only if the game's order is known: tpf-db's `index`, recorded in
 *    the game. QuestieDB's order is not the game's, and a wrong number ticks the wrong objective.
 * 2. Field waypoints whose line says kill or collect and that track nothing.
 * 3. In the route files themselves: a number above the quest's number of objectives, a number on a quest whose order
 *    was never recorded (it may be right; nothing proves it), and an `alternativeTo` that names no step.
 *
 * It fails (exit 1) on a number that contradicts the recorded order or is out of range, on an `alternativeTo` without
 * its step, and when there are more unrecorded numbers than UNRECORDED: a new one needs the order from the game first.
 */
import { pathToFileURL } from "node:url";
import { join } from "node:path";
import { buildAddonData, loadBuilt, ADDON_PACKS } from "./build-addon-data.ts";
import { loadBuildQuestDb } from "./build-data.ts";
import { loadTpfDb } from "./tpf-db.ts";
import { discoverPacks } from "./routeSource.ts";

/**
 * Numbered objectives of quests with several, whose order in the game is not in tpf-db: the old-world quests of
 * 1-20 and the dungeons. Each task of such a step ticks on its number, so they stay until a play log confirms or
 * corrects them. Lower this when it goes down; never raise it.
 */
export const UNRECORDED = 211;

export interface Named { name: string; index?: number | undefined }

/** The objectives a line names: whole words, singular or plural. */
export function namedIn(line: string, objectives: readonly Named[]): number[] {
  const text = ` ${line.toLowerCase().replace(/[^\p{L}\p{N}']+/gu, " ")} `;
  const out: number[] = [];
  objectives.forEach((o, k) => {
    const name = o.name.toLowerCase().replace(/[^\p{L}\p{N}']+/gu, " ").trim().replace(/ (slain|killed|healed|destroyed)$/, "");
    const forms = [name, `${name}s`, `${name}es`, name.replace(/s$/, ""), name.replace(/y$/, "ies"), name.replace(/f$/, "ves")];
    if (name && forms.some((f) => text.includes(` ${f} `))) out.push(k);
  });
  return out;
}

/** A label that names only other objectives than the one of its number, where the game's order is recorded. */
export function contradicts(label: string, objective: number, objectives: readonly Named[]): boolean {
  if (objectives.length < 2 || objectives.some((o) => o.index === undefined)) return false;
  const hit = namedIn(label, objectives).map((k) => objectives[k]!.index);
  return hit.length > 0 && !hit.includes(objective);
}

/** "whole": the line is about all of them or names none; "one": exactly one; "some": several, not all. */
export function verdict(line: string, objectives: readonly Named[]): { kind: "whole" | "one" | "some"; index?: number } {
  const hit = namedIn(line, objectives);
  if (!hit.length || hit.length === objectives.length) return { kind: "whole" };
  if (hit.length > 1) return { kind: "some" };
  const index = objectives[hit[0]!]!.index;
  return index === undefined ? { kind: "one" } : { kind: "one", index };
}

interface SourceStep { id: string; alternativeTo?: string[]; actions?: { type?: string; questId?: number; objective?: number; label?: string }[] }

/** What is wrong in the route files: `range` and `dangling` are errors, `unrecorded` is counted against UNRECORDED. */
export function sourceProblems(steps: readonly SourceStep[], objectivesOf: (quest: number) => readonly Named[]): { range: string[]; unrecorded: string[]; dangling: string[] } {
  const out = { range: [] as string[], unrecorded: [] as string[], dangling: [] as string[] };
  const ids = new Set(steps.map((s) => s.id));
  for (const s of steps) {
    for (const other of s.alternativeTo ?? []) if (!ids.has(other)) out.dangling.push(`${s.id}: alternativeTo ${other}, which is no step`);
    for (const a of s.actions ?? []) {
      if (a.objective === undefined || a.questId === undefined) continue;
      const objectives = objectivesOf(a.questId);
      const said = `${s.id} quest ${a.questId} objective ${a.objective}${a.label ? ` (${a.label})` : ""}`;
      // A quest the data has no objectives for is not judged: the number may be all that is known about it.
      if (objectives.length && (a.objective < 1 || a.objective > objectives.length)) out.range.push(`${said}: the quest has ${objectives.length}`);
      else if (objectives.length > 1 && objectives.some((o) => o.index === undefined)) out.unrecorded.push(said);
    }
  }
  return out;
}

function main(): void {
  const db = loadBuildQuestDb() as any;
  const tpf = loadTpfDb() as any;
  const built = loadBuilt(join(import.meta.dirname, "../public/data"));
  const data = buildAddonData(built.guides, db, built.starts);
  const objectivesOf = (q: number): Named[] => {
    const live = tpf?.quests?.[q]?.objectives;
    const rec = live ?? db.quests[q]?.objectives ?? {};
    const out: Named[] = [];
    for (const [type, table] of [["creatures", "npcs"], ["objects", "objects"], ["items", "items"], ["events", ""]] as const) {
      for (const o of rec[type] ?? []) out.push({ name: db[table]?.[o.id]?.name ?? o.text ?? "", index: live ? o.index : undefined });
    }
    return out;
  };
  let all = 0, bare = 0;
  const lists: Record<string, string[]> = { wrong: [], set: [], unsure: [], some: [], whole: [], waypoint: [] };
  for (const p of data.packs) {
    for (const t of p.tasks as any[]) {
      const line: string = typeof t.text === "string" ? t.text : JSON.stringify(t.text ?? "");
      for (const a of t.actions as any[]) {
        const q = a[0] === "C" ? a[1] : a[0] === "I" ? a[3] : undefined;
        if (!q) continue;
        all++;
        if (a[0] === "C" ? a[2] : a[4]) continue;
        const objectives = objectivesOf(q);
        if (objectives.length < 2) continue;
        bare++;
        const v = verdict(line, objectives);
        const said = `${t.stepId}#${t.idx} quest ${q} [${objectives.map((o) => `${o.name}${o.index === undefined ? "" : `=${o.index}`}`).join(" | ")}]: ${line.slice(0, 170)}`;
        lists[v.kind === "whole" ? "whole" : v.kind === "some" ? "some" : v.index === undefined ? "unsure" : "set"]!.push(v.index === undefined ? said : `objective ${v.index}: ${said}`);
      }
      if (!t.actions.length && t.x !== undefined && /\b(kill|collect|loot|drops? from)\b/i.test(line)) lists.waypoint!.push(`${t.stepId}#${t.idx}: ${line.slice(0, 260)}`);
    }
  }
  for (const g of built.guides as any[]) {
    for (const a of (g.sections ?? []).flatMap((x: any) => x.steps ?? []).concat(g.steps ?? []).flatMap((x: any) => x.actions ?? [])) {
      if (a.questId && a.objective && contradicts(a.label ?? "", a.objective, objectivesOf(a.questId))) lists.wrong!.push(`${g.id} quest ${a.questId}: ${a.label} is not objective ${a.objective}`);
    }
  }
  console.log(`${ADDON_PACKS.length} guides, ${all} objective actions, ${bare} without a number on a quest with several objectives`);
  for (const [k, words] of [["wrong", "the number is not the game's: fix it"], ["set", "one objective, order known: set the number"], ["unsure", "one objective, order not known: look in the game"], ["some", "some of the objectives: read it"], ["waypoint", "says kill or collect, tracks nothing"]] as const) {
    console.log(`\n${words}: ${lists[k]!.length}`);
    for (const l of lists[k]!) console.log(`  ${l}`);
  }
  console.log(`\nabout the whole quest, nothing to do: ${lists.whole!.length}`);

  const steps = discoverPacks(join(import.meta.dirname, "../../research/routes")).flatMap((f) => f.pack.steps as unknown as SourceStep[]);
  const source = sourceProblems(steps, objectivesOf);
  for (const [k, words] of [["range", "the quest has no objective of that number: fix it"], ["dangling", "alternativeTo names no step: fix it"]] as const) {
    console.log(`
${words}: ${source[k].length}`);
    for (const l of source[k]) console.log(`  ${l}`);
  }
  console.log(`
a number on a quest whose order was never recorded in the game: ${source.unrecorded.length} (at most ${UNRECORDED})`);
  if (process.argv.includes("--unrecorded")) for (const l of source.unrecorded) console.log(`  ${l}`);

  const failed = lists.wrong!.length + source.range.length + source.dangling.length;
  if (failed || source.unrecorded.length > UNRECORDED) {
    if (source.unrecorded.length > UNRECORDED) console.error(`
${source.unrecorded.length - UNRECORDED} more numbered objectives without a recorded order than before: leave the number out until it is seen in the game (docs/ROUTE_STYLE.md). List them with -- --unrecorded.`);
    process.exitCode = 1;
  } else if (source.unrecorded.length < UNRECORDED) {
    console.log(`fewer than the ${UNRECORDED} allowed: lower UNRECORDED in scripts/objective-audit.ts to ${source.unrecorded.length}.`);
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) main();
