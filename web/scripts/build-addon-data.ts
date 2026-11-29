/**
 * ForeverGuide data exporter (docs/FOREVER_GUIDE_ADDON_PLAN.md §5).
 *
 *   node --experimental-strip-types scripts/build-addon-data.ts [--data DIR] [--check]
 *   npm run addon:data [-- --data public/data] [-- --check]
 *
 * 1. Gets the **built** Horde 1–20 guides from the site build: by default it runs `buildData` and the XP sim
 *    into a temporary folder; `--data DIR` reads an existing `npm run data` output instead (CI does this).
 * 2. Unbatches every step into tasks: one task per `goto` (plus one for actions before the first goto, or one
 *    for a step with no goto). Each task keeps the site step id (progress stays keyed by site step ids), its
 *    1-based index in the step, one location, its actions, its text line, a kind (stop / field / travel) and the
 *    tasks of the same step it depends on.
 * 3. Attaches quest meta from the merged quest DB (QuestieDB + tpf-db, as the site): level, reqLevel, name, pre,
 *    exclusiveTo, breadcrumbFor.
 * 4. Writes deterministic Lua to `addon/ForeverGuide/Data/`: `Index.lua` (packs, race starts, quest meta) and
 *    one file per pack that registers a builder function (lazy, §5.3). `--check` writes nothing and exits 1
 *    when the committed files differ.
 *
 * Text: in a batched step the first line is the heading and then one line per location. When the counts or
 * the names don't line up, each task takes the next unused line (else the previous task's line) that names
 * one of its quests, quest NPCs or objectives; a waypoint with no actions shares the line of the task it leads to; tasks with no such line get text built from their actions, unused lines are kept as step notes,
 * and a warning is printed so the route author can fix the text.
 */
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, unlinkSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import type { Action, Filter, Guide, QuestInfo, Step } from "../../contracts/schema.ts";
import { buildData, buildQuests, loadBuildQuestDb, type QuestDb } from "./build-data.ts";
import { routesOf } from "./compact-steps.ts";
import { runXpSimPipeline } from "./xp-sim.ts";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
export const ADDON_DIR = join(ROOT, "addon/ForeverGuide");
export const DATA_DIR = join(ADDON_DIR, "Data");

/** The packs of the first release, in load order (Horde 1–20). */
export const ADDON_PACKS = ["durotar-1-12", "mulgore-1-12", "tirisfal-1-12", "zephras-isle", "silverpine-11-15", "barrens-12-20"] as const;

/** Task kinds, as stored in Lua (positional numbers keep the tables small). */
export const KIND = { stop: 1, field: 2, travel: 3 } as const;
export type TaskKind = keyof typeof KIND;

/** Route bits: 1 balanced, 2 speedrun, 3 both. */
export const ROUTE_BIT = { balanced: 1, speedrun: 2 } as const;

/** One addon action: a short code and its arguments (see ACTION_CODES). */
export type AddonAction = [string, ...(number | string)[]];

export interface AddonTask {
  stepId: string;
  /** 1-based index of the task inside its step. */
  idx: number;
  kind: TaskKind;
  map?: number;
  x?: number;
  y?: number;
  actions: AddonAction[];
  text: string;
  /** Indexes of earlier tasks of the same step that must be done first. */
  deps: number[];
  route: number;
  filter?: AddonFilter;
  /** Simulated level at the end of the step, balanced and speedrun (speedrun only when it differs). */
  simB?: number;
  simS?: number;
}

/** OR of AND-groups of terms ("r:Undead", "!r:Skyborne", "c:Paladin"), plus a `classes` whitelist. */
export interface AddonFilter {
  any: string[][];
  classes?: string[];
}

export interface StepHead {
  heading?: string;
  notes?: string;
  mergedIds?: string[];
  /** D dungeon, O open-world alternative, b/s dungeonsOffRoutes balanced/speedrun, P optional. */
  flags?: string;
  dungeon?: string;
}

export interface AddonPack {
  id: string;
  title: string;
  levels: [number, number];
  next?: string;
  nextSpeedrun?: string;
  steps: Record<string, StepHead>;
  tasks: AddonTask[];
}

export interface QuestMeta {
  id: number;
  level?: number;
  reqLevel?: number;
  name?: string;
  preSingle?: number[];
  preGroup?: number[];
  exclusiveTo?: number[];
  breadcrumbFor?: number;
}

export interface AddonData {
  packs: AddonPack[];
  starts: Record<string, string>;
  handoff?: string;
  quests: QuestMeta[];
  warnings: string[];
}

/** Quest facts the unbatcher reads: prerequisites for dependencies, names for text matching. */
export interface QuestFacts {
  pre?: { single?: number[]; group?: number[] };
  name?: string;
  objectives?: string[];
  starters?: string[];
  enders?: string[];
}
export type QuestLookup = (id: number) => QuestFacts | undefined;

// ---------------------------------------------------------------------------------------------------------
// Unbatching

const NPC_ACTIONS = new Set(["accept", "turnin", "home", "fp", "trainer", "vendor", "train"]);
const FIELD_ACTIONS = new Set(["complete", "collect", "xp", "mob", "target", "unitscan", "use"]);

interface Segment {
  goto?: Extract<Action, { type: "goto" }>;
  actions: Action[];
}

function segmentsOf(step: Step): Segment[] {
  const out: Segment[] = [];
  let cur: Segment | undefined;
  for (const a of step.actions) {
    if (a.type === "goto") {
      cur = { goto: a, actions: [] };
      out.push(cur);
    } else if (cur) {
      cur.actions.push(a);
    } else {
      // Actions before the first goto: a task of their own, done where the player already is.
      cur = { actions: [a] };
      out.push(cur);
    }
  }
  if (!out.length) out.push({ actions: [] });
  return out;
}

export function kindOf(actions: readonly Action[]): TaskKind {
  if (actions.some((a) => NPC_ACTIONS.has(a.type))) return "stop";
  if (actions.some((a) => FIELD_ACTIONS.has(a.type))) return "field";
  return "travel";
}

function questIdOf(a: Action): number | undefined {
  return "questId" in a && typeof a.questId === "number" ? a.questId : undefined;
}

/** Lua action code and arguments; `undefined` for actions with no meaning in game (links, raw commands). */
export function encodeAction(a: Action): AddonAction | undefined {
  switch (a.type) {
    case "accept":
      return ["A", a.questId];
    case "turnin":
      return ["T", a.questId];
    case "complete":
      return ["C", a.questId, a.objective];
    case "collect":
      return a.questId != null ? ["I", a.itemId, a.count, a.questId, a.objective ?? 0] : ["I", a.itemId, a.count];
    case "home":
      return ["H"];
    case "hs":
      return ["S"];
    case "fp":
      return a.place ? ["F", a.place] : ["F"];
    case "fly":
      return a.place ? ["Y", a.place] : ["Y"];
    case "trainer":
      return ["R"];
    case "train":
      return ["R", a.spellId];
    case "vendor":
      return ["V"];
    case "xp":
      return a.extra ? ["X", a.level, a.extra] : ["X", a.level];
    case "use":
      return ["U", a.itemId];
    case "equip":
      return ["E", a.itemId];
    case "destroy":
      return ["D", a.itemId];
    case "mob":
    case "target":
    case "unitscan":
      return ["M", a.name];
    case "zone":
    case "subzone":
      return a.place ? ["Z", a.place] : ["Z"];
    case "deathskip":
      return ["K"];
    default:
      return undefined;
  }
}

function norm(s: string): string {
  return s.toLowerCase().replace(/[^a-z0-9]+/g, " ").trim();
}

const NPC_IN_LABEL = /\b(?:from|at|to)\s+(.+?)\s*[.!]?\s*$/i;

/** Names a text line can use for this task: quests, their givers / enders, objectives, NPCs in labels. */
function keysOf(seg: Segment, quests: QuestLookup): string[] {
  const keys = new Set<string>();
  const add = (s: string | undefined) => {
    const n = s ? norm(s) : "";
    if (n.length >= 4) keys.add(n);
  };
  for (const a of seg.actions) {
    const qid = questIdOf(a);
    const q = qid != null ? quests(qid) : undefined;
    if ("label" in a && typeof a.label === "string") {
      if (qid != null) add(a.label);
      else add(NPC_IN_LABEL.exec(a.label)?.[1]);
    }
    if (q) {
      add(q.name);
      if (a.type === "accept") q.starters?.forEach(add);
      if (a.type === "turnin") q.enders?.forEach(add);
      if ((a.type === "complete" || a.type === "collect") && "objective" in a && a.objective) add(q.objectives?.[a.objective - 1]);
    }
  }
  return [...keys];
}

function lineMatches(line: string | undefined, keys: readonly string[]): boolean {
  if (line == null) return false;
  if (!keys.length) return true;
  const n = ` ${norm(line)} `;
  // Plurals: "Pesky Cirrusfly" is written "Pesky Cirrusflies", "Wolf" "Wolves".
  const variants = (k: string) => [k, k.replace(/y$/, "ies"), k.replace(/f$/, "ves")];
  return keys.some((k) => variants(k).some((v) => n.includes(` ${v}`)));
}

function labelOf(a: Action): string | undefined {
  return "label" in a && typeof a.label === "string" && a.label.trim() ? a.label.trim() : undefined;
}

/** Text built from a task's actions, e.g. "Turn in Vital Intelligence; accept Discipline, Patience." */
export function generatedText(actions: readonly Action[], quests: QuestLookup): string {
  const verbs: Record<string, string> = { accept: "accept", turnin: "turn in", complete: "complete", collect: "collect" };
  const parts: string[] = [];
  let lastVerb = "";
  let group: string[] = [];
  const flush = () => {
    if (group.length) parts.push(`${lastVerb} ${group.join(", ")}`);
    group = [];
  };
  for (const a of actions) {
    const verb = verbs[a.type];
    if (verb) {
      const qid = questIdOf(a);
      const name = labelOf(a) ?? (qid != null ? quests(qid)?.name : undefined) ?? `quest ${qid}`;
      if (verb !== lastVerb) flush();
      lastVerb = verb;
      if (!group.includes(name)) group.push(name);
    } else {
      flush();
      lastVerb = "";
      const label = labelOf(a);
      if (label) parts.push(label.charAt(0).toLowerCase() + label.slice(1));
    }
  }
  flush();
  if (!parts.length) return "Go here.";
  const s = parts.join("; ");
  return `${s.charAt(0).toUpperCase()}${s.slice(1)}.`;
}

function textLines(step: Step): string[] {
  return step.text.map((l) => l.segments.map((s) => s.t).join("").trim()).filter(Boolean);
}

interface TextResult {
  texts: string[];
  heading?: string;
  notes?: string;
  /** "text:" when a task fell back to generated text (fix the route text), "text-order:" when names resolved it. */
  warning?: string;
}

/** Matches text lines to the step's locations (see the file header). */
export function alignText(stepId: string, lines: readonly string[], segs: readonly Segment[], quests: QuestLookup): TextResult {
  const g = segs.length;
  if (g <= 1) return { texts: [lines.join("\n")] };
  if (lines.length === 1) return { texts: segs.map(() => lines[0]!) }; // one sentence for the whole step
  const keys = segs.map((s) => keysOf(s, quests));
  if (!lines.length) {
    return { texts: segs.map((s) => generatedText(s.actions, quests)), warning: `text: ${stepId}: ${g} locations but no text; all text generated` };
  }

  if (lines.length === g + 1) {
    const body = lines.slice(1);
    const bad = segs.findIndex((_, i) => !lineMatches(body[i], keys[i]!));
    if (bad < 0) return { texts: body.slice(), heading: lines[0] };
  }

  // Names decide (see the file header).
  const headingNamesTask = keys.some((k) => k.length && lineMatches(lines[0], k));
  const heading = headingNamesTask ? undefined : lines[0];
  const body = headingNamesTask ? lines.slice() : lines.slice(1);
  const used = new Set<number>();
  const texts: (string | undefined)[] = [];
  let cursor = 0;
  for (let i = 0; i < g; i++) {
    const k = keys[i]!;
    let found = -1;
    if (k.length) {
      // An unused line first (after the previous task's line, then before it: lines are not always in
      // location order); else the line the previous task took (one line can cover two NPCs).
      const order = [...body.keys()].slice(cursor).concat([...body.keys()].slice(0, cursor));
      found = order.find((j) => !used.has(j) && lineMatches(body[j], k)) ?? -1;
      if (found < 0 && used.has(cursor) && lineMatches(body[cursor], k)) found = cursor;
    } else {
      // No names to look for (a plain waypoint): the next unused line, if it names no other task.
      const j = used.size ? Math.max(...used) + 1 : cursor;
      if (j < body.length && !keys.some((other) => other.length && lineMatches(body[j], other))) found = j;
    }
    if (found >= 0) {
      texts.push(body[found]);
      used.add(found);
      cursor = found;
    } else {
      texts.push(undefined);
    }
  }
  // A waypoint with no line of its own shares the line of the task it leads to (else the one before it).
  for (let i = 0; i < g; i++) {
    if (texts[i] != null || keys[i]!.length) continue;
    texts[i] = texts.slice(i + 1).find((t) => t != null) ?? texts.slice(0, i).reverse().find((t) => t != null);
  }
  const generated = texts.map((t, i) => (t == null ? i + 1 : 0)).filter(Boolean);
  const notes = body.filter((_, j) => !used.has(j));
  const reason = lines.length === g + 1 ? "lines do not name their locations in order" : `${g} locations, ${lines.length} text lines`;
  const detail = [
    generated.length ? `generated text for task ${generated.join(", ")}` : "",
    notes.length ? `${notes.length} line(s) kept as notes` : "",
  ].filter(Boolean);
  return {
    texts: texts.map((t, i) => t ?? generatedText(segs[i]!.actions, quests)),
    heading,
    notes: notes.length ? notes.join("\n") : undefined,
    warning: `${generated.length ? "text" : "text-order"}: ${stepId}: ${reason}${detail.length ? `; ${detail.join("; ")}` : ""}`,
  };
}

const ORDER_WORD = /\bafter\b/i;

/** Dependencies between tasks of one step (§5.2). Only earlier tasks; a later prerequisite is a warning. */
export function taskDeps(segs: readonly Segment[], texts: readonly string[], quests: QuestLookup, stepId: string, warnings: string[]): number[][] {
  const turnedInAt = new Map<number, number>();
  const acceptedAt = new Map<number, number>();
  const completedAt = new Map<number, number[]>();
  segs.forEach((s, i) => {
    for (const a of s.actions) {
      const q = questIdOf(a);
      if (q == null) continue;
      if (a.type === "turnin" && !turnedInAt.has(q)) turnedInAt.set(q, i);
      if (a.type === "accept" && !acceptedAt.has(q)) acceptedAt.set(q, i);
      if (a.type === "complete" || a.type === "collect") completedAt.set(q, [...(completedAt.get(q) ?? []), i]);
    }
  });
  return segs.map((s, i) => {
    const deps = new Set<number>();
    const need = (j: number | undefined, why: string) => {
      if (j == null || j === i) return;
      if (j < i) deps.add(j + 1);
      else warnings.push(`deps: ${stepId}: task ${i + 1} ${why} at task ${j + 1}, which comes later`);
    };
    for (const a of s.actions) {
      const q = questIdOf(a);
      if (q == null) continue;
      if (a.type === "accept") {
        const pre = quests(q)?.pre;
        for (const p of [...(pre?.single ?? []), ...(pre?.group ?? [])]) need(turnedInAt.get(p), `accepts ${q} whose prerequisite ${p} is turned in`);
      }
      if (a.type === "turnin" || a.type === "complete" || a.type === "collect") need(acceptedAt.get(q), `needs ${q}, accepted`);
      if (a.type === "turnin") for (const j of completedAt.get(q) ?? []) need(j, `turns in ${q}, completed`);
    }
    if (i > 0 && ORDER_WORD.test(texts[i] ?? "") && texts[i] !== texts[i - 1]) deps.add(i);
    return [...deps].sort((a, b) => a - b);
  });
}

function round2(n: number): number {
  return Math.round(n * 100) / 100;
}

export function encodeFilter(step: Step): AddonFilter | undefined {
  const any = (step.filter as Filter | undefined)?.any?.map((group) =>
    group.map((t) => `${t.not ? "!" : ""}${t.race != null ? `r:${t.race}` : `c:${t.cls}`}`),
  );
  const classes = step.classes?.length ? [...step.classes] : undefined;
  if (!any?.length && !classes) return undefined;
  return { any: any ?? [], ...(classes ? { classes } : {}) };
}

function routeBits(step: Step): number {
  return routesOf(step).reduce((n, r) => n | ROUTE_BIT[r], 0);
}

function stepHead(step: Step, text: TextResult): StepHead | undefined {
  let flags = "";
  if (step.dungeon) flags += "D";
  if (step.dungeonsOff) flags += "O";
  if (step.dungeonsOffRoutes?.includes("balanced")) flags += "b";
  if (step.dungeonsOffRoutes?.includes("speedrun")) flags += "s";
  if (step.tags?.optional) flags += "P";
  const head: StepHead = {};
  if (text.heading) head.heading = text.heading;
  if (text.notes) head.notes = text.notes;
  if (step.mergedIds?.length) head.mergedIds = [...step.mergedIds];
  if (flags) head.flags = flags;
  if (step.dungeon?.name) head.dungeon = step.dungeon.name;
  return Object.keys(head).length ? head : undefined;
}

/** One site step → its tasks (+ the step's heading / notes / flags). */
export function unbatchStep(step: Step, quests: QuestLookup, warnings: string[]): { head?: StepHead; tasks: AddonTask[] } {
  const segs = segmentsOf(step);
  const text = alignText(step.id, textLines(step), segs, quests);
  if (text.warning) warnings.push(text.warning);
  const deps = taskDeps(segs, text.texts, quests, step.id, warnings);
  const route = routeBits(step);
  const filter = encodeFilter(step);
  const simB = step.sim?.balanced?.level;
  const simS = step.sim?.speedrun?.level;
  const tasks = segs.map((s, i): AddonTask => {
    const at = s.goto?.at;
    if (s.goto && !at) warnings.push(`goto: ${step.id}: no map coordinates (task ${i + 1})`);
    const actions = s.actions.map(encodeAction).filter((a): a is AddonAction => !!a);
    const t: AddonTask = {
      stepId: step.id,
      idx: i + 1,
      kind: kindOf(s.actions),
      actions,
      text: text.texts[i]!,
      deps: deps[i]!,
      route,
    };
    if (at && Number.isFinite(at.x) && Number.isFinite(at.y)) {
      t.map = at.mapId;
      t.x = round2(at.x);
      t.y = round2(at.y);
    }
    if (filter) t.filter = filter;
    if (typeof simB === "number") t.simB = round2(simB);
    if (typeof simS === "number" && (simB == null || round2(simS) !== round2(simB))) t.simS = round2(simS);
    return t;
  });
  return { head: stepHead(step, text), tasks };
}

export function packFromGuide(guide: Guide, quests: QuestLookup, warnings: string[]): AddonPack {
  const steps: Record<string, StepHead> = {};
  const tasks: AddonTask[] = [];
  for (const step of guide.steps) {
    const r = unbatchStep(step, quests, warnings);
    if (r.head) steps[step.id] = r.head;
    tasks.push(...r.tasks);
  }
  const next = guide.nextByRoute?.balanced ?? guide.next;
  const speed = guide.nextByRoute?.speedrun;
  return {
    id: guide.slug,
    title: guide.displayName,
    levels: [guide.minLevel, guide.maxLevel],
    ...(next ? { next } : {}),
    ...(speed && speed !== next ? { nextSpeedrun: speed } : {}),
    steps,
    tasks,
  };
}

// ---------------------------------------------------------------------------------------------------------
// Quest meta

type DbQuest = QuestDb["quests"][string];

export function questMeta(id: number, q: DbQuest | undefined): QuestMeta {
  const m: QuestMeta = { id };
  if (!q) return m;
  if (typeof q.level === "number") m.level = q.level;
  if (typeof q.reqLevel === "number") m.reqLevel = q.reqLevel;
  if (q.name) m.name = q.name;
  if (q.pre?.single?.length) m.preSingle = [...q.pre.single].sort((a, b) => a - b);
  if (q.pre?.group?.length) m.preGroup = [...q.pre.group].sort((a, b) => a - b);
  if (q.exclusiveTo?.length) m.exclusiveTo = [...q.exclusiveTo].sort((a, b) => a - b);
  if (typeof q.breadcrumbFor === "number") m.breadcrumbFor = q.breadcrumbFor;
  return m;
}

/** Quest facts for the unbatcher from the DB rows and the site's QuestInfo (giver and objective names). */
export function questLookup(db: QuestDb, infos: readonly QuestInfo[]): QuestLookup {
  const byId = new Map(infos.map((q) => [q.id, q]));
  const cache = new Map<number, QuestFacts | undefined>();
  return (id) => {
    if (cache.has(id)) return cache.get(id);
    const row = db.quests[String(id)];
    const info = byId.get(id);
    const facts: QuestFacts | undefined =
      row || info
        ? {
            pre: row?.pre,
            name: info?.name ?? row?.name,
            objectives: info?.objectives.map((o) => o.name),
            starters: info?.start.map((g) => g.name),
            enders: info?.end.map((g) => g.name),
          }
        : undefined;
    cache.set(id, facts);
    return facts;
  };
}

function taskQuestIds(packs: readonly AddonPack[]): number[] {
  const ids = new Set<number>();
  for (const p of packs) {
    for (const t of p.tasks) {
      for (const a of t.actions) {
        if (a[0] === "A" || a[0] === "T" || a[0] === "C") ids.add(a[1] as number);
        if (a[0] === "I" && typeof a[3] === "number") ids.add(a[3]);
      }
    }
  }
  return [...ids].sort((a, b) => a - b);
}

/** Race → first pack, from the guide index "starts" (fallback: the plan's chains). */
export function raceStarts(starts: readonly { race: string[]; firstGuide: string }[] | undefined): Record<string, string> {
  const out: Record<string, string> = {};
  for (const s of starts ?? []) for (const r of s.race) if (ADDON_PACKS.includes(s.firstGuide as never)) out[r] = s.firstGuide;
  return out;
}

export function buildAddonData(guides: readonly Guide[], db: QuestDb, starts: Record<string, string>): AddonData {
  const warnings: string[] = [];
  const bySlug = new Map(guides.map((g) => [g.slug, g]));
  const missing = ADDON_PACKS.filter((id) => !bySlug.has(id));
  if (missing.length) throw new Error(`built guides missing: ${missing.join(", ")}`);
  const questIds = new Set<number>();
  for (const id of ADDON_PACKS) for (const s of bySlug.get(id)!.steps) for (const a of s.actions) if (questIdOf(a) != null) questIds.add(questIdOf(a)!);
  const lookup = questLookup(db, buildQuests(db, questIds));
  const packs = ADDON_PACKS.map((id) => packFromGuide(bySlug.get(id)!, lookup, warnings));
  const quests = taskQuestIds(packs).map((id) => questMeta(id, db.quests[String(id)]));
  for (const q of quests) if (!q.name) warnings.push(`quest: ${q.id} is not in the quest DB`);
  const last = packs.find((p) => p.id === "barrens-12-20");
  return { packs, starts, handoff: last?.next, quests, warnings };
}

// ---------------------------------------------------------------------------------------------------------
// Lua output (deterministic: fixed key order, no timestamps)

export function luaString(s: string): string {
  let out = '"';
  for (const ch of s) {
    const c = ch.codePointAt(0)!;
    if (ch === '"') out += '\\"';
    else if (ch === "\\") out += "\\\\";
    else if (ch === "\n") out += "\\n";
    else if (c < 32 || c === 127) out += `\\${c}`;
    else out += ch;
  }
  return `${out}"`;
}

export function luaNumber(n: number): string {
  if (!Number.isFinite(n)) throw new Error(`not a finite number: ${n}`);
  if (Object.is(n, -0)) return "0";
  return String(n);
}

function luaValue(v: unknown): string {
  if (v == null) return "nil";
  if (typeof v === "string") return luaString(v);
  if (typeof v === "number") return luaNumber(v);
  if (typeof v === "boolean") return v ? "true" : "false";
  if (Array.isArray(v)) return luaArray(v);
  throw new Error(`cannot write ${typeof v} as Lua`);
}

/** Positional table; trailing nils dropped. */
function luaArray(items: readonly unknown[]): string {
  let n = items.length;
  while (n > 0 && items[n - 1] == null) n--;
  return `{${items.slice(0, n).map(luaValue).join(", ")}}`;
}

function filterKey(f: AddonFilter): string {
  return JSON.stringify(f);
}

function luaFilter(f: AddonFilter): string {
  const groups = f.any.map((g) => luaArray(g)).join(", ");
  const classes = f.classes ? `${groups ? ", " : ""}classes = ${luaArray(f.classes)}` : "";
  return `{${groups}${classes}}`;
}

const HEADER = "-- Generated by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit: change the route packs.";

export function packLua(pack: AddonPack): string {
  const filters: string[] = [];
  const filterIndex = new Map<string, number>();
  for (const t of pack.tasks) {
    if (!t.filter) continue;
    const k = filterKey(t.filter);
    if (!filterIndex.has(k)) {
      filterIndex.set(k, filters.length + 1);
      filters.push(luaFilter(t.filter));
    }
  }
  const L: string[] = [];
  L.push(HEADER);
  L.push("-- Quest data derived from QuestieDB (GPL-3.0). See CREDITS.md.");
  L.push("local _, NS = ...");
  L.push("NS.packs = NS.packs or {}");
  L.push(`NS.packs[${luaString(pack.id)}] = function()`);
  L.push("  -- Race / class filters shared by tasks: OR of AND-groups; r: race, c: class, ! not.");
  L.push(`  local F = {${filters.length ? "" : "}"}`);
  for (const f of filters) L.push(`    ${f},`);
  if (filters.length) L.push("  }");
  L.push("  return {");
  L.push(`    id = ${luaString(pack.id)}, title = ${luaString(pack.title)}, levels = ${luaArray(pack.levels)},`);
  if (pack.next) L.push(`    next = ${luaString(pack.next)},`);
  if (pack.nextSpeedrun) L.push(`    nextSpeedrun = ${luaString(pack.nextSpeedrun)},`);
  L.push("    -- step id -> {heading, notes, mergedIds, flags, dungeon}; flags: D dungeon, O open-world alternative,");
  L.push("    -- b/s hidden on balanced/speedrun when dungeons are on, P optional.");
  L.push("    steps = {");
  for (const id of Object.keys(pack.steps)) {
    const h = pack.steps[id]!;
    L.push(`      [${luaString(id)}] = ${luaArray([h.heading, h.notes, h.mergedIds, h.flags, h.dungeon])},`);
  }
  L.push("    },");
  L.push("    -- {stepId, idx, kind (1 stop, 2 field, 3 travel), map, x, y, actions, text, deps, route (1 balanced,");
  L.push("    --  2 speedrun, 3 both), filter, simBalanced, simSpeedrun}");
  L.push("    tasks = {");
  for (const t of pack.tasks) {
    const f = t.filter ? `F[${filterIndex.get(filterKey(t.filter))}]` : "nil";
    const cells = [
      luaString(t.stepId),
      luaNumber(t.idx),
      luaNumber(KIND[t.kind]),
      t.map != null ? luaNumber(t.map) : "nil",
      t.x != null ? luaNumber(t.x) : "nil",
      t.y != null ? luaNumber(t.y) : "nil",
      luaArray(t.actions),
      luaString(t.text),
      t.deps.length ? luaArray(t.deps) : "nil",
      luaNumber(t.route),
      f,
      t.simB != null ? luaNumber(t.simB) : "nil",
      t.simS != null ? luaNumber(t.simS) : "nil",
    ];
    while (cells.length && cells[cells.length - 1] === "nil") cells.pop();
    L.push(`      {${cells.join(", ")}},`);
  }
  L.push("    },");
  L.push("  }");
  L.push("end");
  return `${L.join("\n")}\n`;
}

export function indexLua(data: AddonData): string {
  const L: string[] = [];
  L.push(HEADER);
  L.push("-- Quest meta derived from QuestieDB (GPL-3.0). See CREDITS.md.");
  L.push("local _, NS = ...");
  L.push("NS.data = NS.data or {}");
  L.push("local D = NS.data");
  L.push("");
  L.push("-- Packs in load order: id -> {title, minLevel, maxLevel, next, nextSpeedrun, tasks}");
  L.push(`D.order = ${luaArray(data.packs.map((p) => p.id))}`);
  L.push("D.packs = {");
  for (const p of data.packs) {
    L.push(`  [${luaString(p.id)}] = ${luaArray([p.title, p.levels[0], p.levels[1], p.next, p.nextSpeedrun, p.tasks.length])},`);
  }
  L.push("}");
  L.push("");
  L.push("-- Race (site name) -> first pack");
  L.push("D.starts = {");
  for (const race of Object.keys(data.starts).sort()) L.push(`  [${luaString(race)}] = ${luaString(data.starts[race]!)},`);
  L.push("}");
  if (data.handoff) L.push(`D.handoff = ${luaString(data.handoff)}`);
  L.push("");
  L.push("-- Quest id -> {level, reqLevel, name, preSingle, preGroup, exclusiveTo, breadcrumbFor}");
  L.push("D.quests = {");
  for (const q of data.quests) {
    L.push(`  [${q.id}] = ${luaArray([q.level, q.reqLevel, q.name, q.preSingle, q.preGroup, q.exclusiveTo, q.breadcrumbFor])},`);
  }
  L.push("}");
  return `${L.join("\n")}\n`;
}

/** File name (relative to Data/) → content. */
export function renderFiles(data: AddonData): Map<string, string> {
  const files = new Map<string, string>();
  files.set("Index.lua", indexLua(data));
  for (const p of data.packs) files.set(`${p.id}.lua`, packLua(p));
  return files;
}

/** TOC lines (backslash paths, as the client lists them) for the generated files, in load order. */
export function tocDataLines(data: AddonData): string[] {
  return ["Data\\Index.lua", ...data.packs.map((p) => `Data\\${p.id}.lua`)];
}

// ---------------------------------------------------------------------------------------------------------
// Getting the built guides

function readJson<T>(p: string): T {
  return JSON.parse(readFileSync(p, "utf8")) as T;
}

/** The built 1–20 guides + race starts from an `npm run data` output folder. */
export function loadBuilt(dataDir: string): { guides: Guide[]; starts: Record<string, string> } {
  const guides = ADDON_PACKS.map((id) => {
    const p = join(dataDir, "guides", `${id}.json`);
    if (!existsSync(p)) throw new Error(`${p} missing; run npm run data first`);
    return readJson<Guide>(p);
  });
  const index = readJson<{ starts?: { race: string[]; firstGuide: string }[] }>(join(dataDir, "guide_index.json"));
  return { guides, starts: raceStarts(index.starts) };
}

/** Runs the site build (and its XP sim) into a temporary folder. */
export function buildFresh(): { guides: Guide[]; starts: Record<string, string> } {
  const out = mkdtempSync(join(tmpdir(), "fg-data-"));
  try {
    buildData({ research: join(ROOT, "research"), out, now: "2000-01-01T00:00:00.000Z" });
    runXpSimPipeline({ dataDir: out, root: ROOT, reportDir: join(out, "reports"), now: "2000-01-01T00:00:00.000Z" });
    return loadBuilt(out);
  } finally {
    rmSync(out, { recursive: true, force: true });
  }
}

function checkToc(data: AddonData): string[] {
  const toc = readFileSync(join(ADDON_DIR, "ForeverGuide.toc"), "utf8")
    .split(/\r?\n/)
    .map((l) => l.trim())
    .filter((l) => l && !l.startsWith("#"));
  const listed = toc.filter((l) => /^Data[\\/]/.test(l)).map((l) => l.replace(/\//g, "\\"));
  const want = tocDataLines(data);
  return JSON.stringify(listed) === JSON.stringify(want) ? [] : [`ForeverGuide.toc must list, in this order:\n  ${want.join("\n  ")}`];
}

function main(argv: string[]): number {
  const i = argv.indexOf("--data");
  const dataDir = i >= 0 && argv[i + 1] ? resolve(argv[i + 1]!) : undefined;
  const check = argv.includes("--check");
  try {
    const built = dataDir ? loadBuilt(dataDir) : buildFresh();
    const data = buildAddonData(built.guides, loadBuildQuestDb(), built.starts);
    const files = renderFiles(data);
    for (const w of data.warnings) console.warn(`[addon-data] warn: ${w}`);
    const byKind = new Map<string, number>();
    for (const w of data.warnings) byKind.set(w.split(":")[0]!, (byKind.get(w.split(":")[0]!) ?? 0) + 1);
    if (byKind.size) console.log(`[addon-data] warnings: ${[...byKind].map(([k, n]) => `${k} ${n}`).join(", ")} (text: a task got text built from its actions; text-order: lines matched by name)`);
    const counts = data.packs.map((p) => `${p.id} ${p.tasks.length}`).join(", ");
    const problems = checkToc(data);
    if (check) {
      const existing = existsSync(DATA_DIR) ? readdirSync(DATA_DIR).filter((f) => f.endsWith(".lua")) : [];
      for (const [name, text] of files) {
        const p = join(DATA_DIR, name);
        if (!existsSync(p)) problems.push(`Data/${name} missing`);
        else if (readFileSync(p, "utf8").replace(/\r\n/g, "\n") !== text) problems.push(`Data/${name} is out of date`);
      }
      for (const f of existing) if (!files.has(f)) problems.push(`Data/${f} is not generated any more`);
      if (problems.length) {
        console.error(`[addon-data] ${problems.join("\n[addon-data] ")}\n[addon-data] regenerate with: cd web && npm run addon:data`);
        return 1;
      }
      console.log(`[addon-data] up to date: ${counts}; ${data.quests.length} quests; ${data.warnings.length} warnings`);
      return 0;
    }
    mkdirSync(DATA_DIR, { recursive: true });
    for (const f of readdirSync(DATA_DIR)) if (f.endsWith(".lua") && !files.has(f)) unlinkSync(join(DATA_DIR, f));
    for (const [name, text] of files) writeFileSync(join(DATA_DIR, name), text);
    console.log(`[addon-data] tasks: ${counts}; ${data.quests.length} quests; ${data.warnings.length} warnings -> addon/ForeverGuide/Data`);
    for (const p of problems) console.error(`[addon-data] ${p}`);
    return problems.length ? 1 : 0;
  } catch (e) {
    console.error(`[addon-data] ${(e as Error).message}`);
    return 1;
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exit(main(process.argv.slice(2)));
