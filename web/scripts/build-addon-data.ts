/**
 * ForeverGuide data exporter (docs/FOREVER_GUIDE_ADDON_PLAN.md §5).
 *
 *   node --experimental-strip-types scripts/build-addon-data.ts [--data DIR] [--check]
 *   npm run addon:data [-- --data public/data] [-- --check]
 *
 * 1. Gets the **built** Horde guides from the site build: every pack on `ROUTE_CHAINS` up to the first one in
 *    `NOT_REBUILT` (the hand-off). By default it runs `buildData` and the XP sim into a temporary folder;
 *    `--data DIR` reads an existing `npm run data` output instead (CI does this).
 * 2. Unbatches every step into tasks: one task per `goto` (plus one for actions before the first goto, or one
 *    for a step with no goto). Each task keeps the site step id (progress stays keyed by site step ids), its
 *    1-based index in the step, one location, its actions, its text line, a kind (stop / field / travel) and the
 *    tasks of the same step it depends on. Every task of an arrival step carries all its lines.
 * 3. Encodes filters whole (race, class, start, not) on steps, text lines and actions. A filter it cannot encode
 *    fails the export.
 * 4. Attaches quest meta from the merged quest DB (QuestieDB + tpf-db, as the site): level, reqLevel, name, pre,
 *    exclusiveTo, breadcrumbFor. Adds the place that proves a hearthstone / flight path action.
 * 5. Writes deterministic Lua: `addon/ForeverGuide/Data/Index.lua` (packs, chains, starts, dungeons) and the
 *    load-on-demand modules `addon/ForeverGuide_<name>/` (TOC and one file per pack with two lazy builders, §5.3: the
 *    tasks with their quest meta, and the tips / elites / profession hooks). `--check` writes nothing and exits 1 when
 *    the committed files differ.
 *
 * Text: in a batched step the first line is the heading and then one line per location. When the counts or
 * the names don't line up, each task takes the next unused line (else the previous task's line) that names
 * one of its quests, quest NPCs or objectives; a waypoint with no actions shares the line of the task it leads to; tasks with no such line get text built from their actions, unused lines are kept as step notes,
 * and a warning is printed so the route author can fix the text.
 */
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, unlinkSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import type { Action, Filter, Guide, Pin, QuestInfo, Step, Tip } from "../../contracts/schema.ts";
import { buildData, buildQuests, loadBuildQuestDb, type QuestDb } from "./build-data.ts";
import { FLIGHT_PATH_ALIASES } from "../src/data/flightPathAliases.ts";
import { isRebuilt } from "../src/lib/routeBuild.ts";
import { ROUTE_CHAINS } from "../src/lib/routeChains.ts";
import { routesOf } from "./compact-steps.ts";
import { runXpSimPipeline } from "./xp-sim.ts";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
export const ADDON_DIR = join(ROOT, "addon/ForeverGuide");
export const ADDON_ROOT = join(ROOT, "addon");

/** The part of each chain the addon covers: up to the first guide that is not rebuilt, which is the hand-off. */
export const ADDON_CHAINS: readonly { start: string; packs: readonly string[] }[] = ROUTE_CHAINS.map((c) => {
  const all = c.packs.balanced;
  const end = all.findIndex((id) => !isRebuilt(id));
  const packs = end < 0 ? all : all.slice(0, end);
  if (!packs.length) throw new Error(`chain ${c.id}: its first guide is not rebuilt`);
  return { start: packs[0]!, packs };
});

/** Every pack the addon ships, in load order: the parts only some chains have first, then the shared ones. */
export const ADDON_PACKS: readonly string[] = (() => {
  const shared = ADDON_CHAINS[0]!.packs.filter((id) => ADDON_CHAINS.every((c) => c.packs.includes(id)));
  const own = ADDON_CHAINS.flatMap((c) => c.packs.filter((id) => !shared.includes(id)));
  return [...new Set([...own, ...shared])];
})();

/** The first guide after the addon's data (shown at the end); undefined once the whole route is rebuilt. */
export const HANDOFF: string | undefined = ROUTE_CHAINS.map((c) => c.packs.balanced.find((id) => !isRebuilt(id))).find(Boolean);

const STARTS: ReadonlySet<string> = new Set(ROUTE_CHAINS.map((c) => c.packs.balanced[0]!));

/** Task kinds, as stored in Lua (positional numbers keep the tables small). */
export const KIND = { stop: 1, field: 2, travel: 3 } as const;
export type TaskKind = keyof typeof KIND;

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
  text: AddonText;
  /** Indexes of earlier tasks of the same step that must be done first (one of them may be filtered out). */
  deps: number[];
  filter?: AddonFilter;
  /** Filter per action, same order as `actions`. */
  actionFilters?: (AddonFilter | undefined)[];
  /** Filter of the goto itself. A character it hides does the remaining actions where the task before is. */
  gotoFilter?: AddonFilter;
  /** Simulated level at the end of the step. */
  sim?: number;
}

/** Plain text, or lines shown only to some characters: `alt` is what the others read instead. */
export type AddonText = string | { t: string; f?: AddonFilter; alt?: string }[];

/**
 * OR of AND-groups of terms, plus a `classes` whitelist. A term is "r:Undead", "c:Druid", "s:durotar-1-12" or
 * several joined by "+" (all must hold), with "!" in front to negate the whole term.
 */
export interface AddonFilter {
  any: string[][];
  classes?: string[];
}

export interface StepHead {
  heading?: AddonText;
  notes?: AddonText;
  mergedIds?: string[];
  /** A arrival, B hidden when dungeons are on, D dungeon, O open-world alternative, P optional, E elites, S strict order. */
  flags?: string;
  dungeon?: string;
  dungeonPart?: string;
}

/** What a card can show next to the step. Kept out of the task rows, in a builder of its own. */
export interface StepNotes {
  tips?: AddonTip[];
  elite?: { name: string; level?: number; group?: number; tips?: AddonTip[] }[];
  professions?: { profession: string; note: string; itemId?: number; itemName?: string; qty?: number; skill?: number }[];
}

export interface AddonTip {
  kind: string;
  text: string;
  classes?: string[];
  roles?: string[];
  dungeons?: boolean;
}

export interface AddonPack {
  id: string;
  title: string;
  levels: [number, number];
  /** Simulated level at the first step, as the site's guide index has it. */
  start?: number;
  next?: string;
  steps: Record<string, StepHead>;
  notes: Record<string, StepNotes>;
  tasks: AddonTask[];
  /** Where the field tasks' monsters are: see `areasOf`. */
  areas?: string;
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
  /** Who gives it and who takes it: "n" + NPC id or "o" + object id. Not in the quest's row: see `npcsOf`. */
  givers?: string[];
  enders?: string[];
  /** Who is killed for it. Not in the quest's row: see `mobsOf`. */
  mobs?: number[];
  /** Who drops what it asks for. */
  drops?: number[];
}

export interface AddonData {
  packs: AddonPack[];
  starts: Record<string, string>;
  /** Dungeon id → its name and level range. */
  dungeons: Record<string, DungeonMeta>;
  quests: QuestMeta[];
  /** Guide id → quests that prove this character played it (§7.0). */
  markers: Record<string, number[]>;
  /** Starting zone → the map most of its tasks are on. */
  maps: Record<string, number>;
  warnings: string[];
}

export interface DungeonMeta {
  name: string;
  levels?: [number, number];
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

const TRAVEL_CODE = { home: "H", hs: "S", fp: "F", fly: "Y" } as const;
const CITY_MAPS = new Set([1454, 1456, 1458]);

/** Where a hearthstone, flight path or flight action takes place: what the client must report to prove it. */
export function placeOf(a: Extract<Action, { type: "fp" | "vendor" | "trainer" | "fly" | "home" | "hs" | "zone" | "subzone" | "deathskip" }>, step?: Pick<Step, "actions" | "text">): string | undefined {
  if (a.place) return a.place;
  if (a.type === "hs" || a.type === "fly") return /\bto (?:the )?([A-Z].+)$/.exec(a.label)?.[1]?.trim();
  if (a.type === "fp") {
    const alias = FLIGHT_PATH_ALIASES[norm(a.label)]?.[0];
    if (alias) return alias.replace(/(^|\s)\S/g, (c) => c.toUpperCase());
    const named = /^(?:Get the )?(\S.*?) flight path\b/.exec(a.label)?.[1];
    if (named && named !== "Get the") return named;
  }
  // "Town stop 1, the Crossroads (level 12.1) …" names the inn's town when the label only names the innkeeper.
  const first = step?.text[0]?.segments.map((x) => x.t).join("") ?? "";
  const stop = /Town stop \d+, (?:the )?([^(,:.]+?)(?: (?:north|south|east|west) side)? \(/.exec(first)?.[1];
  if (a.type === "home" && stop) return stop;
  const label = /\bat (?:the )?(.+)$/.exec(a.label)?.[1];
  if (a.type === "home" && label && !/^Innkeeper\b/.test(label)) return label;
  // A city is a map of its own: the waypoint of the action says which one.
  let zone: string | undefined;
  for (const x of step?.actions ?? []) {
    if (x.type === "goto") zone = CITY_MAPS.has(x.at?.mapId) ? x.at.zone : undefined;
    if (x === (a as Action)) return zone;
  }
  return undefined;
}

/** Class abilities, not a profession: the game can prove the visit, so it becomes a task of its own. */
export function isClassTraining(a: Action): boolean {
  return a.type === "trainer" || (a.type === "train" && a.spellId == null)
    ? !/\b(First Aid|Cooking|Fishing|Herbalism|Skinning|Mining|Alchemy|Blacksmithing|Enchanting|Engineering|Leatherworking|Tailoring|Riding|weapon)/i.test("label" in a ? (a.label ?? "") : "")
    : false;
}

/** A Horde class trainer. */
export interface TrainerSpot {
  id: number;
  cls: string;
  name: string;
  map: number;
  x: number;
  y: number;
}

const CLASS_TRAINER = /^(Warrior|Hunter|Rogue|Priest|Shaman|Mage|Warlock|Druid|Paladin) Trainer$/;
/** How far from the stop, in percent of the map, a trainer still belongs to the same town. */
const TOWN = 15;

/** The Horde's class trainers, from the quest DB. */
export function classTrainers(db: Pick<QuestDb, "npcs" | "zones">): TrainerSpot[] {
  const out: TrainerSpot[] = [];
  for (const [id, n] of Object.entries(db.npcs ?? {})) {
    const npc = n as { name?: string; sub?: string; friendly?: string; services?: string[]; spawns?: Record<string, [number, number][]> };
    const cls = CLASS_TRAINER.exec(npc.sub ?? "")?.[1];
    if (!cls || !npc.name || !npc.friendly?.includes("H") || !npc.services?.includes("trainer")) continue;
    for (const [zone, at] of Object.entries(npc.spawns ?? {})) {
      const map = db.zones[zone]?.uiMapId;
      if (map && at[0]) out.push({ id: Number(id), cls, name: npc.name, map, x: round2(at[0][0]), y: round2(at[0][1]) });
    }
  }
  return out.sort((a, b) => a.id - b.id || a.map - b.map);
}

/** The nearest trainer of each class around a place, as one text: "Warrior:3153:Frang:1411:42.89:69.44;…". In a city, anywhere in it. */
export function trainersAt(at: { mapId: number; x: number; y: number } | undefined, trainers: readonly TrainerSpot[]): string | undefined {
  if (!at) return undefined;
  const best = new Map<string, { t: TrainerSpot; d: number }>();
  for (const t of trainers) {
    if (t.map !== at.mapId) continue;
    const d = Math.hypot(t.x - at.x, t.y - at.y);
    if (d > TOWN && !CITY_MAPS.has(t.map)) continue;
    const b = best.get(t.cls);
    if (!b || d < b.d) best.set(t.cls, { t, d });
  }
  if (!best.size) return undefined;
  return [...best.values()].map(({ t }) => t).sort((a, b) => (a.cls < b.cls ? -1 : 1)).map((t) => [t.cls, t.id, t.name, t.map, t.x, t.y].join(":")).join(";");
}

/** Lua action code and arguments; `undefined` for actions with no meaning in game (links, raw commands). */
export function encodeAction(a: Action, step?: Pick<Step, "actions" | "text">): AddonAction | undefined {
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
    case "hs":
    case "fp":
    case "fly": {
      const place = placeOf(a, step);
      return place ? [TRAVEL_CODE[a.type], place] : [TRAVEL_CODE[a.type]];
    }
    case "trainer":
      return isClassTraining(a) ? ["L"] : ["R"];
    case "train":
      return isClassTraining(a) ? ["L"] : ["R", a.spellId];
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
      else if (a.type !== "xp") add(NPC_IN_LABEL.exec(a.label)?.[1]);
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
  return keys.some((k) => variants(k).some((v) => n.includes(` ${v} `) || n.includes(` ${v}s `) || n.includes(` ${v}es `)));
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

interface TextResult {
  texts: string[];
  heading?: string;
  notes?: string;
  /** "text:" when a task fell back to generated text (fix the route text), "text-order:" when names resolved it. */
  warning?: string;
  /** Line each text came from; undefined when it was built from the actions. */
  from: (number | undefined)[];
  headingAt?: number;
  notesAt: number[];
}

/** Matches text lines to the step's locations (see the file header). */
export function alignText(stepId: string, lines: readonly string[], segs: readonly Segment[], quests: QuestLookup): TextResult {
  const g = segs.length;
  if (g <= 1) return { texts: [lines.join("\n")], from: [0], notesAt: [] };
  if (lines.length === 1) return { texts: segs.map(() => lines[0]!), from: segs.map(() => 0), notesAt: [] }; // one sentence for the whole step
  const keys = segs.map((s) => keysOf(s, quests));
  if (!lines.length) {
    return { texts: segs.map((s) => generatedText(s.actions, quests)), from: segs.map(() => undefined), notesAt: [], warning: `text: ${stepId}: ${g} locations but no text; all text generated` };
  }

  if (lines.length === g + 1) {
    const body = lines.slice(1);
    const bad = segs.findIndex((_, i) => !lineMatches(body[i], keys[i]!));
    if (bad < 0) return { texts: body.slice(), heading: lines[0], from: body.map((_, i) => i + 1), headingAt: 0, notesAt: [] };
  }

  // Names decide (see the file header).
  const headingNamesTask = keys.some((k) => k.length && lineMatches(lines[0], k));
  const heading = headingNamesTask ? undefined : lines[0];
  const body = headingNamesTask ? lines.slice() : lines.slice(1);
  const used = new Set<number>();
  const base = headingNamesTask ? 0 : 1;
  const from: (number | undefined)[] = [];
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
      from.push(found + base);
      used.add(found);
      cursor = found;
    } else {
      from.push(undefined);
    }
  }
  // A waypoint with no line of its own shares the line of the task it leads to (else the one before it).
  for (let i = 0; i < g; i++) {
    if (from[i] != null || keys[i]!.length) continue;
    from[i] = from.slice(i + 1).find((t) => t != null) ?? from.slice(0, i).reverse().find((t) => t != null);
  }
  const generated = from.map((t, i) => (t == null ? i + 1 : 0)).filter(Boolean);
  const notesAt = [...body.keys()].filter((j) => !used.has(j)).map((j) => j + base);
  const notes = notesAt.map((j) => lines[j]!);
  const reason = lines.length === g + 1 ? "lines do not name their locations in order" : `${g} locations, ${lines.length} text lines`;
  const detail = [
    generated.length ? `generated text for task ${generated.join(", ")}` : "",
    notes.length ? `${notes.length} line(s) kept as notes` : "",
  ].filter(Boolean);
  return {
    texts: from.map((j, i) => (j == null ? generatedText(segs[i]!.actions, quests) : lines[j]!)),
    from,
    ...(heading != null ? { headingAt: 0 } : {}),
    notesAt,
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

const TERM_KEYS = new Set(["race", "cls", "start", "not"]);

function encodeTerm(t: Filter["any"][number][number], where: string): string {
  const bad = Object.keys(t).filter((k) => !TERM_KEYS.has(k));
  if (bad.length) throw new Error(`${where}: filter field ${bad.join(", ")} has no encoding in the addon`);
  const part = (kind: string, v: string | undefined): string[] => {
    if (v == null) return [];
    if (!v || /[+:!]/.test(v)) throw new Error(`${where}: filter value ${JSON.stringify(v)} cannot be encoded`);
    return [`${kind}:${v}`];
  };
  if (t.start != null && !STARTS.has(t.start)) throw new Error(`${where}: ${t.start} is not a starting zone`);
  const parts = [...part("r", t.race === "Scourge" ? "Undead" : t.race), ...part("c", t.cls), ...part("s", t.start)];
  if (!parts.length) throw new Error(`${where}: filter term with no race, class or start`);
  return `${t.not ? "!" : ""}${parts.join("+")}`;
}

/** A whole filter (`any` + `classes`), or undefined when everyone matches. Throws on anything it cannot express. */
export function encodeFilter(filter: Filter | undefined, where: string, classes?: readonly string[]): AddonFilter | undefined {
  const bad = Object.keys(filter ?? {}).filter((k) => k !== "any");
  if (bad.length) throw new Error(`${where}: filter field ${bad.join(", ")} has no encoding in the addon`);
  const any = (filter?.any ?? []).map((group) => {
    if (!group.length) throw new Error(`${where}: empty filter group`);
    return group.map((t) => encodeTerm(t, where));
  });
  if (!any.length && !classes?.length) return undefined;
  return { any, ...(classes?.length ? { classes: [...classes] } : {}) };
}

/** Same rule as `dungeonMode` in web/src/state/visibility.ts. */
function dungeonFlag(step: Step): string {
  if (step.dungeon) return "D";
  if (step.dungeonsOff) return "O";
  const c = step.conditions.find((x) => x.cmd === "dungeon");
  return !c ? "" : /^\s*!/.test(c.args) ? "O" : "D";
}

/** Dungeon id of a step. Expanded steps have it in their tags, the others only name the dungeon. */
export function dungeonId(step: Step): string | undefined {
  const tag = (step.tags as { dungeonId?: unknown }).dungeonId;
  if (typeof tag === "string" && tag) return tag;
  return step.dungeon?.name ? norm(step.dungeon.name).replace(/ /g, "-") : undefined;
}

function stepHead(step: Step, heading: AddonText | undefined, notes: AddonText | undefined): StepHead | undefined {
  let flags = step.tags?.arrival ? "A" : "";
  if (step.dungeonsOffRoutes?.includes("balanced")) flags += "B";
  flags += dungeonFlag(step);
  if (step.tags?.optional) flags += "P";
  if (step.elite?.length) flags += "E";
  if ((step.tags as { ordered?: unknown } | undefined)?.ordered) flags += "S";
  const head: StepHead = {};
  if (heading) head.heading = heading;
  if (notes) head.notes = notes;
  if (step.mergedIds?.length) head.mergedIds = [...step.mergedIds];
  if (flags) head.flags = flags;
  const id = dungeonId(step);
  if (id) head.dungeon = id;
  if (step.tags?.dungeonPart) head.dungeonPart = step.tags.dungeonPart;
  return Object.keys(head).length ? head : undefined;
}

function encodeTips(tips: readonly Tip[] | undefined): AddonTip[] {
  return (tips ?? [])
    .filter((t) => !t.routes?.length || t.routes.includes("balanced"))
    .map((t) => ({
      kind: t.kind,
      text: t.text,
      ...(t.classes?.length ? { classes: [...t.classes] } : {}),
      ...(t.roles?.length ? { roles: [...t.roles] } : {}),
      ...(t.dungeons != null ? { dungeons: t.dungeons } : {}),
    }));
}

export function stepNotes(step: Step): StepNotes | undefined {
  const tips = encodeTips(step.tips);
  const elite = (step.elite ?? []).map((e) => ({ name: e.name, level: e.level, group: e.groupSize, tips: encodeTips(e.tips) }));
  const professions = (step.professionHooks ?? []).map((h) => ({
    profession: h.profession,
    note: h.note,
    itemId: h.itemId,
    itemName: h.itemName,
    qty: h.qty,
    skill: h.skillTarget,
  }));
  const out: StepNotes = {};
  if (tips.length) out.tips = tips;
  if (elite.length) out.elite = elite;
  if (professions.length) out.professions = professions;
  return Object.keys(out).length ? out : undefined;
}

interface FilteredLine {
  t: string;
  f?: AddonFilter;
}

function textLines(step: Step): FilteredLine[] {
  return step.text
    .map((l, i) => ({ t: l.segments.map((s) => s.t).join("").trim(), f: encodeFilter(l.filter, `${step.id} text line ${i + 1}`) }))
    .filter((l) => l.t);
}

function joinLines(lines: readonly FilteredLine[]): AddonText | undefined {
  if (!lines.length) return undefined;
  if (lines.every((l) => !l.f)) return lines.map((l) => l.t).join("\n");
  return lines.map((l) => (l.f ? { t: l.t, f: l.f } : { t: l.t }));
}

/** The step's lines on its tasks, each line with its own filter. */
function stepText(step: Step, segs: readonly Segment[], quests: QuestLookup, warnings: string[]): { texts: AddonText[]; heading?: AddonText; notes?: AddonText } {
  const lines = textLines(step);
  if (step.tags?.arrival || segs.length <= 1) {
    // One place, but the first line is the stop's heading ("Town stop 6, Deathknell (level ~5.4). Last stop here:") and a
    // later one names who is there: the heading stands apart, as in a step of several places, so that the task is called
    // after its NPC and not after the stop.
    const keys = !step.tags?.arrival && segs.length === 1 ? keysOf(segs[0]!, quests) : [];
    const first = lines[0];
    if (first && !first.f && /^Town stop\b/.test(first.t) && lines.length > 1 && keys.length && !lineMatches(first.t, keys)
      && lines.slice(1).some((l) => lineMatches(l.t, keys))) {
      return { texts: [joinLines(lines.slice(1)) ?? ""], heading: first.t };
    }
    return { texts: segs.map(() => joinLines(lines) ?? "") };
  }
  // Alternative first lines, one per start ("Fly there." / "Walk the road east."), are one heading.
  let lead = 0;
  while (lead < lines.length && lines[lead]!.f) lead++;
  const drop = lead >= 2 ? lead - 1 : 0;
  const rest = lines.slice(drop);
  const r = alignText(step.id, rest.map((l) => l.t), segs, quests);
  if (r.warning) warnings.push(r.warning);
  const texts = segs.map((s, i): AddonText => {
    const line = r.from[i] == null ? undefined : rest[r.from[i]!];
    if (!line?.f) return r.texts[i]!;
    // Someone the line is not for still does the task's other actions: their line, else text from those actions.
    const open = s.actions.filter((a) => !a.filter?.any.length);
    if (!open.length) return [{ t: line.t, f: line.f }];
    const keys = keysOf({ actions: open }, quests);
    const other = keys.length ? rest.find((l) => !l.f && lineMatches(l.t, keys)) : undefined;
    return [{ t: line.t, f: line.f, alt: other?.t ?? generatedText(open, quests) }];
  });
  const heading = r.headingAt == null ? undefined : joinLines(lines.slice(0, drop + 1));
  return { texts, heading, notes: joinLines(r.notesAt.map((j) => rest[j]!)) };
}

/** One site step → its tasks (+ the step's heading / notes / flags). */
export function unbatchStep(step: Step, quests: QuestLookup, warnings: string[], trainers: readonly TrainerSpot[] = []): { head?: StepHead; tasks: AddonTask[] } {
  const segs = segmentsOf(step);
  const text = stepText(step, segs, quests, warnings);
  const plain = text.texts.map((t) => (typeof t === "string" ? t : t.map((l) => l.t).join("\n")));
  const deps = taskDeps(segs, plain, quests, step.id, warnings);
  const filter = encodeFilter(step.filter, step.id, step.classes);
  const sim = step.sim?.balanced?.level;
  const tasks = segs.map((s, i): AddonTask => {
    const at = s.goto?.at;
    if (s.goto && !at) warnings.push(`goto: ${step.id}: no map coordinates (task ${i + 1})`);
    const actions: AddonAction[] = [];
    const actionFilters: (AddonFilter | undefined)[] = [];
    for (const a of s.actions) {
      const f = encodeFilter(a.filter, `${step.id} ${a.type}`);
      const code = encodeAction(a, step);
      if (!code) continue;
      if ((a.type === "home" || a.type === "fp") && code.length < 2) warnings.push(`place: ${step.id}: no place in "${a.label}"; the player ticks it by hand`);
      actions.push(code);
      actionFilters.push(f);
    }
    const gotoFilter = encodeFilter(s.goto?.filter, `${step.id} goto`);
    const t: AddonTask = { stepId: step.id, idx: i + 1, kind: kindOf(s.actions), actions, text: text.texts[i]!, deps: deps[i]! };
    if (at && Number.isFinite(at.x) && Number.isFinite(at.y)) {
      t.map = at.mapId;
      t.x = round2(at.x);
      t.y = round2(at.y);
    }
    if (filter) t.filter = filter;
    if (actionFilters.some(Boolean)) t.actionFilters = actionFilters;
    if (gotoFilter) t.gotoFilter = gotoFilter;
    if (typeof sim === "number") t.sim = round2(sim);
    return t;
  });
  return { head: stepHead(step, text.heading, text.notes), tasks: townTraining(step, splitTraining(tasks, segs, trainers), trainers) };
}

/**
 * Training is a task of its own, right after the stop it was written on (before it when the player flies off from there): a
 * stop is done with its quests, and the training went with it. It knows the trainers of the place, unless the step names one.
 */
function splitTraining(tasks: readonly AddonTask[], segs: readonly Segment[], trainers: readonly TrainerSpot[]): AddonTask[] {
  const out: AddonTask[] = [];
  const now = new Map<AddonTask, number>();
  let place: { mapId: number; x: number; y: number } | undefined;
  tasks.forEach((t, i) => {
    if (t.map != null) place = { mapId: t.map, x: t.x!, y: t.y! };
    const k = t.actions.findIndex((a) => a[0] === "L");
    if (k < 0) {
      out.push(t);
      return;
    }
    const filter = t.actionFilters?.[k];
    const source = segs[i]!.actions.find(isClassTraining);
    const label = source && "label" in source ? (source.label ?? "") : "";
    const named = /^Train at /.test(label) && t.map != null;
    const spots = named ? undefined : trainersAt(place, trainers);
    const action: AddonAction = spots ? ["L", spots] : ["L"];
    if (t.actions.every((a) => a[0] === "L")) {
      out.push({ ...t, actions: [action], actionFilters: filter ? [filter] : undefined });
      return;
    }
    const keep = t.actions.map((_, n) => n).filter((n) => t.actions[n]![0] !== "L");
    const rest: AddonTask = { ...t, actions: keep.map((n) => t.actions[n]!), actionFilters: t.actionFilters && keep.some((n) => t.actionFilters![n]) ? keep.map((n) => t.actionFilters![n]) : undefined };
    const train: AddonTask = { ...t, kind: "stop", actions: [spots ? ["L", spots, 1] : ["L", 0, 1]], text: "", deps: [], actionFilters: filter ? [filter] : undefined };
    now.set(train, -1);
    if (rest.actions.some((a) => a[0] === "Y" || a[0] === "S")) out.push(train, rest);
    else out.push(rest, train);
  });
  if (out.length === tasks.length) return out;
  // Their places in the step have moved.
  const at = new Map<number, number>();
  out.forEach((t, i) => {
    if (!now.has(t)) at.set(t.idx, i + 1);
  });
  return out.map((t, i) => ({ ...t, idx: i + 1, deps: t.deps.map((d) => at.get(d)!) }));
}

/**
 * A town stop the route did not write a training for, in a town that has class trainers: a training task of its own at
 * its end (before a flight or the hearthstone). The route's training steps are written for the levels its own walker has
 * there; a class with more quests, or a player who could not pay last time, has new abilities at other stops. The addon
 * shows the task only to a class with a trainer there, and keeps it hidden until it is due (Progress: trainingDue): from
 * level 2 before the first visit, from the level the trainer's list showed as next after one, and only with money.
 */
function townTraining(step: Step, tasks: AddonTask[], trainers: readonly TrainerSpot[]): AddonTask[] {
  if (tasks.some((t) => t.actions.some((a) => a[0] === "L"))) return tasks;
  const first = step.text[0]?.segments.map((x) => x.t).join("") ?? "";
  if (!/^Town stop\b/.test(first) || step.tags?.arrival || step.tags?.optional || step.filter?.any.length || step.classes?.length) return tasks;
  const last = [...tasks].reverse().find((t) => t.map != null);
  const spots = last ? trainersAt({ mapId: last.map!, x: last.x!, y: last.y! }, trainers) : undefined;
  if (!last || !spots) return tasks;
  const train: AddonTask = { ...last, kind: "stop", actions: [["L", spots, 1]], text: "", deps: [] };
  delete train.actionFilters;
  delete train.gotoFilter;
  const end = tasks[tasks.length - 1]!;
  const out = end.actions.some((a) => a[0] === "Y" || a[0] === "S") ? [...tasks.slice(0, -1), train, end] : [...tasks, train];
  const at = new Map<number, number>();
  out.forEach((t, i) => {
    if (t !== train) at.set(t.idx, i + 1);
  });
  return out.map((t, i) => ({ ...t, idx: i + 1, deps: t.deps.map((d) => at.get(d)!) }));
}

export function packFromGuide(guide: Guide, quests: QuestLookup, warnings: string[], trainers: readonly TrainerSpot[] = []): AddonPack {
  if (guide.filter?.any.length) throw new Error(`${guide.slug}: a filter on the whole guide has no encoding in the addon`);
  const steps: Record<string, StepHead> = {};
  const notes: Record<string, StepNotes> = {};
  const tasks: AddonTask[] = [];
  for (const step of guide.steps) {
    if (!routesOf(step).includes("balanced")) continue;
    const r = unbatchStep(step, quests, warnings, trainers);
    if (r.head) steps[step.id] = r.head;
    const n = stepNotes(step);
    if (n) notes[step.id] = n;
    tasks.push(...r.tasks);
  }
  const next = guide.nextByRoute?.balanced ?? guide.next;
  const start = guide.steps.find((s) => s.sim?.balanced?.level !== undefined)?.sim?.balanced?.level;
  return { id: guide.slug, title: guide.displayName, levels: [guide.minLevel, guide.maxLevel], ...(start !== undefined ? { start: Math.round(start * 100) / 100 } : {}), ...(next ? { next } : {}), steps, notes, tasks };
}

// ---------------------------------------------------------------------------------------------------------
// Quest meta

type DbQuest = QuestDb["quests"][string];

export function questMeta(id: number, q: DbQuest | undefined, items: QuestDb["items"] = {}): QuestMeta {
  const m: QuestMeta = { id };
  if (!q) return m;
  if (typeof q.level === "number") m.level = q.level;
  if (typeof q.reqLevel === "number") m.reqLevel = q.reqLevel;
  if (q.name) m.name = q.name;
  if (q.pre?.single?.length) m.preSingle = [...q.pre.single].sort((a, b) => a - b);
  if (q.pre?.group?.length) m.preGroup = [...q.pre.group].sort((a, b) => a - b);
  if (q.exclusiveTo?.length) m.exclusiveTo = [...q.exclusiveTo].sort((a, b) => a - b);
  if (typeof q.breadcrumbFor === "number") m.breadcrumbFor = q.breadcrumbFor;
  const who = (g: { npc?: number[]; object?: number[] } | undefined) => [...(g?.npc ?? []).map((i) => `n${i}`), ...(g?.object ?? []).map((i) => `o${i}`)];
  const givers = who(q.start);
  const enders = who(q.end);
  if (givers.length) m.givers = givers;
  if (enders.length) m.enders = enders;
  const mobs = new Set((q.objectives?.creatures ?? []).map((c) => c.id));
  const drops = new Set<number>();
  for (const it of q.objectives?.items ?? []) for (const id of (items[String(it.id)]?.npcDrops ?? []).slice(0, 8)) drops.add(id);
  if (mobs.size) m.mobs = [...mobs].sort((a, b) => a - b);
  if (drops.size) m.drops = [...drops].sort((a, b) => a - b);
  return m;
}

/**
 * Who in this guide gives (a) and takes (t) which quest, as one text: " n1938a421t421 o55a7 ". Looked at only when the
 * player talks to somebody, and far smaller than tables.
 */
export function npcsOf(pack: AddonPack, quests: readonly QuestMeta[]): string | undefined {
  const byId = new Map(quests.map((q) => [q.id, q]));
  const out = new Map<string, Set<string>>();
  for (const t of pack.tasks) {
    for (const a of t.actions) {
      if (a[0] !== "A" && a[0] !== "T") continue;
      const q = byId.get(a[1] as number);
      for (const who of (a[0] === "A" ? q?.givers : q?.enders) ?? []) out.set(who, (out.get(who) ?? new Set()).add(`${a[0].toLowerCase()}${a[1]}`));
    }
  }
  return out.size ? ` ${[...out].map(([who, what]) => who + [...what].join("")).join(" ")} ` : undefined;
}

/**
 * Which monsters the quests of this guide are about, as one text: " ow:2f2 ox:2es,4d;1a " is quest and ids in base 36,
 * ids ascending and each as what it is more than the one before. Before the ";" those that are killed for it, after it
 * those that drop what it asks for. For the markers over them, which go when the kills or the items are done. Not by
 * objective: our objective numbers and the game's need not agree.
 */
export function mobsOf(pack: AddonPack, quests: readonly QuestMeta[]): string | undefined {
  const byId = new Map(quests.map((q) => [q.id, q]));
  const out = new Map<number, string>();
  for (const t of pack.tasks) {
    for (const a of t.actions) {
      const q = a[0] === "C" ? byId.get(a[1] as number) : undefined;
      if (!q?.mobs && !q?.drops) continue;
      const packed = (ids: number[] = []) => ids.map((id, i) => (id - (ids[i - 1] ?? 0)).toString(36)).join(",");
      out.set(a[1] as number, packed(q.mobs) + (q.drops ? `;${packed(q.drops)}` : ""));
    }
  }
  return out.size ? ` ${[...out].map(([q, ids]) => `${q.toString(36)}:${ids}`).join(" ")} ` : undefined;
}

/** How far around a field task's goto its monsters and things are looked for, and the bounds of an area, in map percent. */
export const AREA_SEARCH = 10;
const AREA_MIN = 2;
const AREA_MAX = 15;
const AREA_NEAR = 3;

/**
 * Where the monsters and things of the field tasks' quests are, around each task's goto, as one text:
 * " 818.0:612,700,40;… " is quest, objective (0: any of the quest's; QuestieDB's order of objectives is not the game's, so
 * no other number is written), and areas of x, y and radius in tenths of a map percent. Keyed by quest, not by row: a
 * guide drops rows that another race or class would see. The planner merges field tasks whose areas overlap into one
 * place (plan §7.2). A hand-placed `mobArea` pin of the step for one of the quest's monsters wins over the spawns:
 * those are the points within AREA_SEARCH of the goto, their centre and the distance that holds four in five of them.
 * Only a step with two field tasks or more on one map can merge anything, and only an area that reaches past AREA_NEAR
 * percent of the goto tells more than the planner's guess, so only those are written.
 */
export function areasOf(pack: AddonPack, guide: Pick<Guide, "steps">, db: Pick<QuestDb, "quests" | "npcs" | "objects" | "items" | "zones">): string | undefined {
  const pins = new Map<string, Pin[]>();
  for (const s of guide.steps) if (s.pins?.length) pins.set(s.id, s.pins);
  const mapOf = (zone: string) => db.zones[zone]?.uiMapId;
  const out = new Map<number, Set<string>>();
  const field = (t: AddonTask) => t.kind === "field" && t.map != null && t.x != null && t.y != null && t.actions.some((a) => a[0] === "C");
  const many = new Map<string, number>();
  for (const t of pack.tasks) if (field(t)) many.set(`${t.stepId} ${t.map}`, (many.get(`${t.stepId} ${t.map}`) ?? 0) + 1);
  for (const t of pack.tasks) {
    if (!field(t) || many.get(`${t.stepId} ${t.map}`)! < 2) continue;
    for (const a of t.actions) {
      if (a[0] !== "C") continue;
      const q = a[1] as number;
      const row = db.quests[String(q)];
      const mobs = new Set<number>((row?.objectives?.creatures ?? []).map((c) => c.id));
      for (const it of row?.objectives?.items ?? []) for (const id of (db.items[String(it.id)]?.npcDrops ?? []).slice(0, 8)) mobs.add(id);
      let area: [number, number, number] | undefined;
      for (const p of pins.get(t.stepId) ?? []) {
        if (p.kind !== "mobArea" || p.mapId !== t.map || !p.npcIds.some((id) => mobs.has(id))) continue;
        if (p.center && p.radius) area = [p.center.x, p.center.y, p.radius];
        else if (p.polygon && p.polygon.length >= 3) {
          const cx = p.polygon.reduce((s, v) => s + v.x, 0) / p.polygon.length;
          const cy = p.polygon.reduce((s, v) => s + v.y, 0) / p.polygon.length;
          area = [cx, cy, Math.max(...p.polygon.map((v) => Math.hypot(v.x - cx, v.y - cy)))];
        }
        if (area) break;
      }
      if (!area) {
        const points: [number, number][] = [];
        const take = (spawns: Record<string, number[][]> | undefined) => {
          for (const [zone, list] of Object.entries(spawns ?? {})) {
            if (mapOf(zone) !== t.map) continue;
            for (const [x, y] of list) {
              if (x !== undefined && y !== undefined && x >= 0 && y >= 0 && Math.hypot(x - t.x!, y - t.y!) <= AREA_SEARCH) points.push([x, y]);
            }
          }
        };
        for (const id of [...mobs].sort((x, y) => x - y)) take(db.npcs[String(id)]?.spawns);
        for (const o of row?.objectives?.objects ?? []) take(db.objects[String(o.id)]?.spawns);
        if (points.length >= 3) {
          const cx = points.reduce((s, p) => s + p[0], 0) / points.length;
          const cy = points.reduce((s, p) => s + p[1], 0) / points.length;
          const d = points.map((p) => Math.hypot(p[0] - cx, p[1] - cy)).sort((x, y) => x - y);
          area = [cx, cy, d[Math.min(d.length - 1, Math.floor(d.length * 0.8))]!];
        }
      }
      if (!area) continue;
      const r = Math.min(AREA_MAX, Math.max(AREA_MIN, area[2]));
      // What reaches no further than the planner's own guess around a goto (75 yards) tells it nothing.
      if (Math.hypot(area[0] - t.x!, area[1] - t.y!) + r <= AREA_NEAR) continue;
      const text = [area[0], area[1], r].map((v) => Math.round(v * 10)).join(",");
      out.set(q, (out.get(q) ?? new Set()).add(text));
    }
  }
  if (!out.size) return undefined;
  return ` ${[...out].sort((a, b) => a[0] - b[0]).map(([q, list]) => `${q}.0:${[...list].join(";")};`).join(" ")} `;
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

const HORDE_RACES = 2 | 16 | 32 | 128;
const MARKERS = { start: 12, shared: 8 };

/** Every Horde character who levels here can do this quest, whatever its race and class. */
export function openToAll(q: DbQuest | undefined): boolean {
  if (!q || q.repeatable) return false;
  return !q.classes && (!q.races || (q.races & HORDE_RACES) === HORDE_RACES);
}

/**
 * Marker quests (§7.0): turn-ins only this guide has, that everyone does (no race, class or start filter, not for a
 * dungeon, not one of a pair, not a breadcrumb), spread over the guide.
 */
export function markersOf(packs: readonly AddonPack[], rows: Record<string, DbQuest | undefined>): Record<string, number[]> {
  const usedIn = new Map<number, number>();
  for (const p of packs) for (const id of taskQuestIds([p])) usedIn.set(id, (usedIn.get(id) ?? 0) + 1);
  const out: Record<string, number[]> = {};
  for (const p of packs) {
    const found = new Set<number>();
    const filtered = new Set<number>();
    for (const t of p.tasks) {
      const part = t.filter || /[DBOP]/.test(p.steps[t.stepId]?.flags ?? "");
      t.actions.forEach((a, i) => {
        if (a[0] !== "T" && a[0] !== "A") return;
        const id = a[1] as number;
        if (part || t.actionFilters?.[i]) filtered.add(id);
        else if (a[0] === "T") found.add(id);
      });
    }
    const all = [...found].filter((id) => {
      const q = rows[String(id)];
      return !filtered.has(id) && usedIn.get(id) === 1 && openToAll(q) && !q!.exclusiveTo?.length && !q!.breadcrumbFor;
    });
    const n = Math.min(all.length, ADDON_CHAINS.every((c) => c.packs.includes(p.id)) ? MARKERS.shared : MARKERS.start);
    out[p.id] = Array.from({ length: n }, (_, i) => all[Math.floor(((i + 0.5) * all.length) / n)]!);
  }
  return out;
}

function homeMap(pack: AddonPack): number | undefined {
  const n = new Map<number, number>();
  for (const t of pack.tasks) if (t.map != null) n.set(t.map, (n.get(t.map) ?? 0) + 1);
  return [...n].sort((a, b) => b[1] - a[1] || a[0] - b[0])[0]?.[0];
}

/** Race → first pack, from the guide index "starts" (fallback: the plan's chains). */
export function raceStarts(starts: readonly { race: string[]; firstGuide: string }[] | undefined): Record<string, string> {
  const out: Record<string, string> = {};
  for (const s of starts ?? []) for (const r of s.race) if (STARTS.has(s.firstGuide)) out[r] = s.firstGuide;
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
  const trainers = classTrainers(db);
  const packs = ADDON_PACKS.map((id) => packFromGuide(bySlug.get(id)!, lookup, warnings, trainers));
  for (const p of packs) {
    const areas = areasOf(p, bySlug.get(p.id)!, db);
    if (areas) p.areas = areas;
  }
  const quests = taskQuestIds(packs).map((id) => questMeta(id, db.quests[String(id)], db.items));
  for (const q of quests) if (!q.name) warnings.push(`quest: ${q.id} is not in the quest DB`);
  const dungeons: Record<string, DungeonMeta> = {};
  for (const id of ADDON_PACKS) {
    for (const s of bySlug.get(id)!.steps) {
      const d = dungeonId(s);
      if (d && s.dungeon && !dungeons[d]) dungeons[d] = { name: s.dungeon.name, ...(s.dungeon.levels ? { levels: s.dungeon.levels } : {}) };
    }
  }
  const maps: Record<string, number> = {};
  for (const c of ADDON_CHAINS) {
    const map = homeMap(packs.find((p) => p.id === c.start)!);
    if (map !== undefined) maps[c.start] = map;
  }
  return { packs, starts, dungeons, quests, markers: markersOf(packs, db.quests), maps, warnings };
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

/** Keyed table of the given fields, in the given order; missing ones left out. */
function luaFields(fields: readonly (readonly [string, string | undefined])[]): string {
  return `{${fields
    .filter(([, v]) => v != null)
    .map(([k, v]) => `${k} = ${v}`)
    .join(", ")}}`;
}

const opt = (v: unknown): string | undefined => (v == null || (Array.isArray(v) && !v.length) ? undefined : luaValue(v));

const luaList = (items: readonly string[] | undefined): string | undefined => (items?.length ? `{${items.join(", ")}}` : undefined);

function luaTip(t: AddonTip): string {
  return luaFields([
    ["kind", opt(t.kind)],
    ["text", opt(t.text)],
    ["classes", opt(t.classes)],
    ["roles", opt(t.roles)],
    ["dungeons", opt(t.dungeons)],
  ]);
}

function luaNotes(n: StepNotes): string {
  const elite = n.elite?.map((e) =>
    luaFields([
      ["name", opt(e.name)],
      ["level", opt(e.level)],
      ["group", opt(e.group)],
      ["tips", luaList(e.tips?.map(luaTip))],
    ]),
  );
  const professions = n.professions?.map((h) =>
    luaFields([
      ["profession", opt(h.profession)],
      ["note", opt(h.note)],
      ["item", opt(h.itemId)],
      ["itemName", opt(h.itemName)],
      ["qty", opt(h.qty)],
      ["skill", opt(h.skill)],
    ]),
  );
  return luaFields([
    ["tips", luaList(n.tips?.map(luaTip))],
    ["elite", luaList(elite)],
    ["professions", luaList(professions)],
  ]);
}

/** What a module addon is called: ForeverGuide_<name>. */
const MODULE_PREFIX = "ForeverGuide_";

/**
 * The load-on-demand addon of a guide (§5.4): the guides of one start share that start's, shared guides below 20 have
 * their own, and so do the rest, named by their levels: a module loads in one frame, and the builders in it are in memory
 * from then on, so none may be big. A newly rebuilt guide finds its module by the same rule.
 */
export function moduleOf(pack: Pick<AddonPack, "id" | "levels">): string {
  const word = (id: string) => id.charAt(0).toUpperCase() + /^[a-z]+/.exec(id)![0].slice(1);
  const chains = ADDON_CHAINS.filter((c) => c.packs.includes(pack.id));
  if (chains.length === 1) return word(chains[0]!.start);
  if (pack.levels[0] < 20) return word(pack.id);
  return `${pack.levels[0]}_${pack.levels[1]}`;
}

const questsOf = (pack: AddonPack, data: AddonData): QuestMeta[] => {
  const ids = new Set(taskQuestIds([pack]));
  return data.quests.filter((q) => ids.has(q.id));
};

const HEADER = "-- Generated by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit: change the route packs.";

/** One guide: its tasks with the meta of the quests in them, and its notes. */
export function packLua(pack: AddonPack, quests: readonly QuestMeta[] = []): string {
  const filters: string[] = [];
  const filterIndex = new Map<string, number>();
  const ref = (f: AddonFilter | undefined): string | undefined => {
    if (!f) return undefined;
    const k = filterKey(f);
    if (!filterIndex.has(k)) {
      filterIndex.set(k, filters.length + 1);
      filters.push(luaFilter(f));
    }
    return `F[${filterIndex.get(k)}]`;
  };
  const deps: string[] = [];
  const depsRef = (d: readonly number[]): string | undefined => {
    if (!d.length) return undefined;
    const k = luaArray(d);
    if (!deps.includes(k)) deps.push(k);
    return `D[${deps.indexOf(k) + 1}]`;
  };
  const luaLine = (l: { t: string; f?: AddonFilter; alt?: string }) =>
    `{${luaString(l.t)}${l.f || l.alt != null ? `, ${ref(l.f) ?? "nil"}` : ""}${l.alt != null ? `, ${luaString(l.alt)}` : ""}}`;
  const luaText = (t: AddonText | undefined): string | undefined => (t == null || typeof t === "string" ? opt(t) : luaList(t.map(luaLine)));
  // Action lists that come up more than once ("train here") are one table.
  const listOf = (t: AddonTask) =>
    `{${t.actions
      .map((a, i) => {
        const f = ref(t.actionFilters?.[i]);
        return f ? `{${a.map(luaValue).join(", ")}, f = ${f}}` : luaArray(a);
      })
      .join(", ")}}`;
  const times = new Map<string, number>();
  for (const t of pack.tasks) times.set(listOf(t), (times.get(listOf(t)) ?? 0) + 1);
  const shared = [...times].filter(([, n]) => n > 1).map(([list]) => list);
  const rows = pack.tasks.map((t) => {
    const list = listOf(t);
    const at = shared.indexOf(list);
    const cells = [
      luaString(t.stepId),
      luaNumber(t.idx),
      luaNumber(KIND[t.kind]),
      t.map != null ? luaNumber(t.map) : "nil",
      t.x != null ? luaNumber(t.x) : "nil",
      t.y != null ? luaNumber(t.y) : "nil",
      at < 0 ? list : `A[${at + 1}]`,
      luaText(t.text) ?? '""',
      depsRef(t.deps) ?? "nil",
      ref(t.filter) ?? "nil",
      t.sim != null ? luaNumber(t.sim) : "nil",
      ref(t.gotoFilter) ?? "nil",
    ];
    while (cells.length && cells[cells.length - 1] === "nil") cells.pop();
    return `      {${cells.join(", ")}},`;
  });
  const heads = Object.entries(pack.steps).map(([id, h]) => {
    const fields = luaFields([
      ["heading", luaText(h.heading)],
      ["notes", luaText(h.notes)],
      ["merged", opt(h.mergedIds)],
      ["flags", opt(h.flags)],
      ["dungeon", opt(h.dungeon)],
      ["part", opt(h.dungeonPart)],
    ]);
    return `      [${luaString(id)}] = ${fields},`;
  });
  const L: string[] = [];
  L.push(HEADER);
  L.push("-- Quest data derived from QuestieDB (GPL-3.0). See CREDITS.md.");
  L.push("local NS = ForeverGuideNS");
  L.push(`NS.packs[${luaString(pack.id)}] = function()`);
  L.push("  -- Filters shared by tasks, actions (f) and text lines: OR of AND-groups; r: race, c: class, s: start zone,");
  L.push("  -- + all of them, ! not. classes = only these.");
  L.push(`  local F = {${filters.length ? "" : "}"}`);
  for (const f of filters) L.push(`    ${f},`);
  if (filters.length) L.push("  }");
  if (deps.length) L.push(`  local D = {${deps.join(", ")}}`);
  if (shared.length) L.push(`  local A = {${shared.join(", ")}} -- action lists of more than one task`);
  L.push("  return {");
  L.push(`    id = ${luaString(pack.id)}, title = ${luaString(pack.title)}, levels = ${luaArray(pack.levels)},`);
  const npcs = npcsOf(pack, quests);
  if (npcs) {
    L.push("    -- Who gives (a) and takes (t) which quest; n NPC, o object.");
    L.push(`    npcs = ${luaString(npcs)},`);
  }
  const mobs = mobsOf(pack, quests);
  if (mobs) {
    L.push("    -- Quest: the NPC ids of its monsters, base 36, each as the difference to the one before.");
    L.push(`    mobs = ${luaString(mobs)},`);
  }
  if (pack.areas) {
    L.push("    -- Quest.objective: where its monsters are, x,y,radius in tenths of a map percent.");
    L.push(`    areas = ${luaString(pack.areas)},`);
  }
  L.push("    -- flags: A arrival, B hidden when dungeons are on, D dungeon, O open-world alternative, P optional, E elites, S strict order.");
  L.push("    steps = {");
  L.push(...heads);
  L.push("    },");
  L.push("    -- {stepId, idx, kind (1 stop, 2 field, 3 travel), map, x, y, actions, text, deps, filter, sim, gotoFilter}");
  L.push("    -- A text with filters is a list of {line, filter, what the others read instead}.");
  L.push("    tasks = {");
  L.push(...rows);
  L.push("    },");
  L.push("    -- Quest id -> {level, reqLevel, name, preSingle, preGroup, exclusiveTo, breadcrumbFor}");
  L.push("    quests = {");
  for (const q of quests) {
    L.push(`      [${q.id}] = ${luaArray([q.level, q.reqLevel, q.name, q.preSingle, q.preGroup, q.exclusiveTo, q.breadcrumbFor])},`);
  }
  L.push("    },");
  L.push("  }");
  L.push("end");
  const notes = Object.entries(pack.notes);
  if (notes.length) {
    L.push("-- Step id -> tips, elites and profession hooks. Built only to show a card.");
    L.push(`NS.notes[${luaString(pack.id)}] = function()`);
    L.push("  return {");
    for (const [id, n] of notes) L.push(`    [${luaString(id)}] = ${luaNotes(n)},`);
    L.push("  }");
    L.push("end");
  }
  return `${L.join("\n")}\n`;
}

export function indexLua(data: AddonData): string {
  const L: string[] = [];
  L.push(HEADER);
  L.push("local _, NS = ...");
  L.push("NS.data = NS.data or {}");
  L.push("local D = NS.data");
  L.push("");
  L.push("-- Packs in load order: id -> {title, minLevel, maxLevel, next, tasks, module, highest level of a task, start level}");
  L.push(`D.order = ${luaArray(data.packs.map((p) => p.id))}`);
  L.push("D.packs = {");
  for (const p of data.packs) L.push(`  [${luaString(p.id)}] = ${luaArray([p.title, p.levels[0], p.levels[1], p.next, p.tasks.length, moduleOf(p), Math.max(0, ...p.tasks.map((t) => t.sim ?? 0)), p.start])},`);
  L.push("}");
  L.push("");
  L.push("-- Starting zone (its first pack) -> packs in play order");
  L.push("D.chains = {");
  for (const c of ADDON_CHAINS) L.push(`  [${luaString(c.start)}] = ${luaArray(c.packs)},`);
  L.push("}");
  L.push("-- Race (site name) -> starting zone unless the player chose another");
  L.push("D.starts = {");
  for (const race of Object.keys(data.starts).sort()) L.push(`  [${luaString(race)}] = ${luaString(data.starts[race]!)},`);
  L.push("}");
  if (HANDOFF) L.push(`D.handoff = ${luaString(HANDOFF)}`);
  L.push("-- The addon's guides end at this level");
  L.push(`D.top = ${luaNumber(Math.max(...data.packs.map((p) => p.levels[1])))}`);
  L.push("-- Guide -> quests that prove it was played (text: smaller than a list); starting zone -> its map");
  L.push("D.markers = {");
  for (const p of data.packs) if (data.markers[p.id]?.length) L.push(`  [${luaString(p.id)}] = ${luaString(` ${data.markers[p.id]!.join(" ")} `)},`);
  L.push("}");
  L.push(`D.maps = {${Object.entries(data.maps).map(([id, map]) => `[${luaString(id)}] = ${map}`).join(", ")}}`);
  L.push("");
  L.push("-- Dungeon id -> {name, minLevel, maxLevel}");
  L.push("D.dungeons = {");
  for (const id of Object.keys(data.dungeons).sort()) {
    const d = data.dungeons[id]!;
    L.push(`  [${luaString(id)}] = ${luaArray([d.name, ...(d.levels ?? [])])},`);
  }
  L.push("}");
  return `${L.join("\n")}\n`;
}

/** File name (relative to Data/) → content. */
export function renderFiles(data: AddonData): Map<string, string> {
  const files = new Map<string, string>();
  files.set("Index.lua", indexLua(data));
  for (const p of data.packs) files.set(`${p.id}.lua`, packLua(p, questsOf(p, data)));
  return files;
}

/** Module name → its guides, in load order. */
export function modules(data: AddonData): Map<string, AddonPack[]> {
  const out = new Map<string, AddonPack[]>();
  for (const p of data.packs) out.set(moduleOf(p), [...(out.get(moduleOf(p)) ?? []), p]);
  return out;
}

/** The generated TOC of a load-on-demand module. Interface, author, license and version are the main addon's. */
export function moduleToc(name: string, packs: readonly AddonPack[], mainToc: string): string {
  const field = (key: string) => {
    const value = new RegExp(`^## ${key}: *(.*?)\\s*$`, "m").exec(mainToc)?.[1];
    if (!value) throw new Error(`ForeverGuide.toc has no ## ${key}`);
    return `## ${key}: ${value}`;
  };
  return [
    field("Interface"),
    `## Title: ForeverGuide data: ${name.replace("_", "-")}`,
    "## Notes: Guide data. ForeverGuide loads it when this character needs it.",
    field("Author"),
    field("X-License"),
    field("Version"),
    "## LoadOnDemand: 1",
    "## Dependencies: ForeverGuide",
    `## X-ForeverGuide-Data: ${name}`,
    "",
    "# Generated by web/scripts/build-addon-data.ts (npm run addon:data).",
    ...packs.map((p) => `Data\\${p.id}.lua`),
    "",
  ].join("\n");
}

const LUA_TOKEN = /--[^\n]*|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|0[xX][\da-fA-F]+|\d+\.?\d*(?:[eE][+-]?\d+)?|[A-Za-z_]\w*|\.\.\.|\.\.|[=~<>]=|\S/g;

/** Code as text (NS.lazy compiles it when it is needed): without comments and without the blanks nobody needs. */
export function codeText(source: string, file: string, key: string): string {
  const lines = source.replace(/\r\n/g, "\n").split("\n").map((line) => {
    let out = "";
    for (const token of line.match(LUA_TOKEN) ?? []) {
      if (token.startsWith("--")) break;
      // A blank only where two tokens would become one.
      if (/[\w.]$/.test(out) && /^[\w.]/.test(token) && !(/[A-Za-z_]\w*$/.test(out) && /^\.(?!\.)/.test(token)) && !/(^|[^.\d])\.$/.test(out)) out += " ";
      else if (/[-[=~<>]$/.test(out) && /^[-[=]/.test(token)) out += " ";
      out += token;
    }
    return out;
  });
  const code = lines.filter(Boolean).join("\n");
  if (code.includes("]==]")) throw new Error(`${file} must not contain ]==]`);
  if (/\[=*\[|--\[/.test(source)) throw new Error(`${file}: long strings and comments are not supported`);
  const packed = packText(code);
  if (packed.includes("]==]")) throw new Error(`${file}: the packed text must not contain ]==]`);
  return `-- Generated from ${file} by web/scripts/build-addon-data.ts (npm run addon:data). Do not edit.\nForeverGuideNS.${key} = [==[\n${packed}\n]==]\n`;
}

/** Characters that stand for a word: printable, without the mark itself. Core.lua counts them the same way. */
const WORD_CODES = Array.from({ length: 94 }, (_, i) => String.fromCharCode(33 + i)).filter((c) => c !== "`");
const packedTexts = new Map<string, string>();

/**
 * Code text at two thirds of its size, because it is in memory the whole session: up to 93 words that come often, one a
 * line, then "`", a line end and the code with "`" and a character for each of them.
 */
export function packText(code: string): string {
  const known = packedTexts.get(code);
  if (known) return known;
  if (/[^\n\x20-\x5f\x61-\x7e]/.test(code)) throw new Error("code kept as text must be plain ASCII without `");
  const place = (k: number) => String.fromCharCode(0xe000 + k); // stands for a word meanwhile
  const counts = new Map<string, number>();
  for (const line of code.split("\n")) {
    const tokens = line.match(/[A-Za-z_]\w*|\d+|./g) ?? [];
    for (let i = 0; i < tokens.length; i++) {
      let word = "";
      for (let n = 0; n < 8 && i + n < tokens.length; n++) {
        word += tokens[i + n];
        if (word.length > 2) counts.set(word, (counts.get(word) ?? 0) + 1);
      }
    }
  }
  const saves = (word: string, n: number) => (word.length - 2) * n - word.length - 1;
  let candidates = [...counts].filter(([w, n]) => saves(w, n) > 3)
    .sort((a, b) => saves(b[0], b[1]) - saves(a[0], a[1]) || (a[0] < b[0] ? -1 : 1)).slice(0, 600).map(([w]) => w);
  const words: string[] = [];
  let body = code;
  while (words.length < WORD_CODES.length) {
    let best = "";
    let most = 3;
    const left: string[] = [];
    for (const word of candidates) {
      const s = saves(word, body.split(word).length - 1);
      if (s <= 3) continue;
      left.push(word);
      if (s > most) [best, most] = [word, s];
    }
    if (!best) break;
    candidates = left.filter((w) => w !== best);
    body = body.split(best).join(place(words.length));
    words.push(best);
  }
  body = body.replace(/[-]/g, (c) => "`" + WORD_CODES[c.charCodeAt(0) - 0xe000]);
  const out = [...words, "`", body].join("\n");
  packedTexts.set(code, out);
  return out;
}

/** What Core.lua makes of it again. */
export function unpackText(packed: string): string {
  const at = packed.startsWith("`\n") ? 0 : packed.indexOf("\n`\n") + 1;
  const words = packed.slice(0, at).split("\n").filter(Boolean);
  return packed.slice(at + 2).replace(/`([^\n])/g, (_, c: string) => words[WORD_CODES.indexOf(c)]!);
}

/** Code files kept as text: source, where the text goes, and its name in the addon's namespace. */
export const CODE_TEXTS = [
  ["ForeverGuide_Suggest/Suggest.lua", "ForeverGuide_Suggest/Text.lua", "suggestText"],
  ["ForeverGuide_Suggest/Start.lua", "ForeverGuide_Suggest/StartText.lua", "startText"],
  ["ForeverGuide_Cold/Cold.lua", "ForeverGuide/ColdText.lua", "coldText"],
  ["ForeverGuide_Commands/Commands.lua", "ForeverGuide_Commands/CommandsText.lua", "commandsText"],
  ["ForeverGuide_Nav/ArrowRare.lua", "ForeverGuide_Nav/ArrowText.lua", "arrowText"],
  ["ForeverGuide_Planner/Plan.lua", "ForeverGuide_Planner/PlanText.lua", "planText"],
  ["ForeverGuide_Planner/Rare.lua", "ForeverGuide_Planner/RareText.lua", "plannerText"],
  ["ForeverGuide_Planner/Trip.lua", "ForeverGuide_Planner/TripText.lua", "tripText"],
  ["ForeverGuide_UI/Card.lua", "ForeverGuide_UI/CardText.lua", "cardText"],
  ["ForeverGuide_UI/Frame.lua", "ForeverGuide_UI/FrameText.lua", "frameText"],
  ["ForeverGuide_UI/View.lua", "ForeverGuide_UI/ViewText.lua", "viewText"],
  ["ForeverGuide_Train/Train.lua", "ForeverGuide_Train/TrainText.lua", "trainText"],
  ["ForeverGuide_UI/Goals.lua", "ForeverGuide_UI/GoalsText.lua", "goalsText"],
  ["ForeverGuide_Marks/MarksRare.lua", "ForeverGuide_Marks/MarksText.lua", "marksText"],
  ["ForeverGuide_UI/Panel.lua", "ForeverGuide_UI/PanelText.lua", "panelText"],
  ["ForeverGuide_UI/List.lua", "ForeverGuide_UI/ListText.lua", "listText"],
] as const;

/** Every generated file, by its path under addon/. */
export function outputFiles(data: AddonData, mainToc: string): Map<string, string> {
  const content = renderFiles(data);
  const out = new Map([["ForeverGuide/Data/Index.lua", content.get("Index.lua")!]]);
  for (const [source, target, key] of CODE_TEXTS) {
    out.set(target, codeText(readFileSync(join(ADDON_ROOT, source), "utf8"), source.split("/")[1]!, key));
  }
  for (const [name, packs] of modules(data)) {
    const dir = MODULE_PREFIX + name;
    out.set(`${dir}/${dir}.toc`, moduleToc(name, packs, mainToc));
    for (const p of packs) out.set(`${dir}/Data/${p.id}.lua`, content.get(`${p.id}.lua`)!);
  }
  return out;
}

/** Generated files on disk, by path under addon/: Data/ of the main addon and whole modules (known by their TOC). */
export function generatedOnDisk(addonRoot: string): string[] {
  const out: string[] = [];
  const list = (dir: string, want: RegExp) => {
    const path = join(addonRoot, dir);
    if (existsSync(path)) for (const f of readdirSync(path)) if (want.test(f)) out.push(`${dir}/${f}`);
  };
  list("ForeverGuide/Data", /\.lua$/);
  for (const dir of readdirSync(addonRoot).sort()) {
    const toc = join(addonRoot, dir, `${dir}.toc`);
    if (!existsSync(toc) || !/^## X-ForeverGuide-Data:/m.test(readFileSync(toc, "utf8"))) continue;
    list(dir, /\.toc$/);
    list(`${dir}/Data`, /\.lua$/);
  }
  return out;
}

/** What differs between the generated files and the folder. */
export function staleFiles(addonRoot: string, files: ReadonlyMap<string, string>): string[] {
  const problems: string[] = [];
  for (const [name, text] of files) {
    const p = join(addonRoot, name);
    if (!existsSync(p)) problems.push(`${name} missing`);
    else if (readFileSync(p, "utf8").replace(/\r\n/g, "\n") !== text) problems.push(`${name} is out of date`);
  }
  for (const f of generatedOnDisk(addonRoot)) if (!files.has(f)) problems.push(`${f} is not generated any more`);
  return problems;
}

// ---------------------------------------------------------------------------------------------------------
// Getting the built guides

function readJson<T>(p: string): T {
  return JSON.parse(readFileSync(p, "utf8")) as T;
}

/** The built guides of the addon + race starts from an `npm run data` output folder. */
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

/** The main addon lists the index and no guide: those load on demand. */
function checkToc(toc: string): string[] {
  const listed = toc.split(/\r?\n/).map((l) => l.trim().replace(/\//g, "\\")).filter((l) => /^Data\\/.test(l));
  return JSON.stringify(listed) === JSON.stringify(["Data\\Index.lua"]) ? [] : ["ForeverGuide.toc must list Data\\Index.lua and no other Data file"];
}

/** Tasks in one guide above which the build says so. From 20 on a guide has about 100; a starting zone has 200, of which a character sees 150. */
const BIG_GUIDE = 210;

function main(argv: string[]): number {
  const i = argv.indexOf("--data");
  const dataDir = i >= 0 && argv[i + 1] ? resolve(argv[i + 1]!) : undefined;
  const check = argv.includes("--check");
  // Part of `npm run data`, dev and build. Not in CI: it builds the data right before `--check`, and
  // regenerating there would make that check pass whatever is committed.
  const withSite = argv.includes("--with-site");
  if (withSite && process.env.CI) {
    console.log("[addon-data] CI is set: committed addon data left as it is");
    return 0;
  }
  try {
    const built = dataDir ? loadBuilt(dataDir) : buildFresh();
    const data = buildAddonData(built.guides, loadBuildQuestDb(), built.starts);
    const mainToc = readFileSync(join(ADDON_DIR, "ForeverGuide.toc"), "utf8");
    const files = outputFiles(data, mainToc);
    if (!withSite) for (const w of data.warnings) console.warn(`[addon-data] warn: ${w}`);
    const byKind = new Map<string, number>();
    for (const w of data.warnings) byKind.set(w.split(":")[0]!, (byKind.get(w.split(":")[0]!) ?? 0) + 1);
    if (byKind.size) console.log(`[addon-data] warnings: ${[...byKind].map(([k, n]) => `${k} ${n}`).join(", ")} (text: a task got text built from its actions; text-order: lines matched by name)`);
    const counts = data.packs.map((p) => `${p.id} ${p.tasks.length}`).join(", ");
    // A guide is in memory whole, and the next one waits beside it for its last steps: the big ones are what puts the addon
    // over its memory budget (docs/FOREVER_GUIDE_ADDON_PLAN.md §9, addon/ForeverGuide/tests/perf.lua).
    const big = data.packs.filter((p) => p.tasks.length > BIG_GUIDE).map((p) => `${p.id} ${p.tasks.length}`);
    if (big.length) console.log(`[addon-data] guides of more than ${BIG_GUIDE} tasks, to split when their route is next reworked: ${big.join(", ")}`);
    const problems = checkToc(mainToc);
    if (check) {
      problems.push(...staleFiles(ADDON_ROOT, files));
      if (problems.length) {
        console.error(`[addon-data] ${problems.join("\n[addon-data] ")}\n[addon-data] regenerate with: cd web && npm run addon:data`);
        return 1;
      }
      console.log(`[addon-data] up to date: ${counts}; ${data.quests.length} quests; ${data.warnings.length} warnings`);
      return 0;
    }
    for (const f of generatedOnDisk(ADDON_ROOT)) if (!files.has(f)) unlinkSync(join(ADDON_ROOT, f));
    for (const [name, text] of files) {
      mkdirSync(dirname(join(ADDON_ROOT, name)), { recursive: true });
      writeFileSync(join(ADDON_ROOT, name), text);
    }
    console.log(`[addon-data] tasks: ${counts}; ${data.quests.length} quests; ${data.warnings.length} warnings -> addon/ForeverGuide*/Data`);
    for (const p of problems) console.error(`[addon-data] ${p}`);
    return problems.length ? 1 : 0;
  } catch (e) {
    console.error(`[addon-data] ${(e as Error).message}`);
    return 1;
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exit(main(process.argv.slice(2)));
