/** The overview page's numbers: lines, guides, where they join, planned levels and time. Pure; the charts draw it. */
import { guideTitleOf } from "../data/hooks";
import type { Guide, GuideIndex, RouteStyle, Step } from "../data/schema";
import { MAX_LEVEL } from "./levels";
import { isRebuilt } from "./routeBuild";
import { chainFor } from "./startHere";
import { mergeSlug, regionName } from "./timeline";

export interface OverviewGuide {
  slug: string;
  /** Full title, with "(first visit)". */
  title: string;
  name: string;
  /** Planned level when the guide starts and ends. Never below the guide before it on the line. */
  from: number;
  to: number;
  minutes: number;
  stepIds: readonly string[];
  rebuilt: boolean;
  tested: boolean;
}

export interface OverviewLine {
  /** `firstGuide` slug. */
  id: string;
  label: string;
  /** Every guide from 1 to 60, in play order. */
  guides: OverviewGuide[];
  /** How many of `guides` come before the shared part. */
  ownCount: number;
  /** Level at which this line reaches the shared part. */
  joinLevel: number;
  /** Minutes played before the shared part. */
  joinMinutes: number;
}

export interface OverviewRoute {
  lines: OverviewLine[];
  /** First guide every line plays. */
  mergeSlug: string | undefined;
}

export function buildOverview(index: GuideIndex, route: RouteStyle): OverviewRoute {
  const entries = new Map((index.entries ?? []).map((e) => [e.slug, e]));
  const merge = index.starts[0] ? mergeSlug(index, chainFor(index.starts[0].firstGuide, route), route) : undefined;
  const lines = index.starts.map((s) => {
    const slugs = chainFor(s.firstGuide, route);
    let at = 1;
    const guides = slugs.map((slug): OverviewGuide => {
      const e = entries.get(slug);
      const title = guideTitleOf(index, slug);
      const from = slug === slugs[0] ? 1 : at;
      const to = Math.min(MAX_LEVEL, Math.max(from, e?.endLevel?.[route] ?? e?.maxLevel ?? from));
      at = to;
      return {
        slug,
        title,
        name: regionName(title),
        from,
        to,
        minutes: e?.minutes?.[route] ?? 0,
        stepIds: e?.stepIds ?? [],
        rebuilt: isRebuilt(slug),
        tested: e?.status === "play-tested",
      };
    });
    const cut = guides.findIndex((g) => g.slug === merge);
    const ownCount = cut < 0 ? guides.length : cut;
    const own = guides.slice(0, ownCount);
    return {
      id: s.firstGuide,
      label: s.label,
      guides,
      ownCount,
      joinLevel: own[own.length - 1]?.to ?? 1,
      joinMinutes: own.reduce((n, g) => n + g.minutes, 0),
    };
  });
  return { lines, mergeSlug: merge };
}

/** The line to show: the player's own, unless the guide they have open is only on another one. */
export function lineForPlayer(route: OverviewRoute, start: string | undefined, guideSlug: string | undefined): OverviewLine | undefined {
  const mine = route.lines.find((l) => l.id === start) ?? route.lines[0];
  if (!guideSlug || mine?.guides.some((g) => g.slug === guideSlug)) return mine;
  return route.lines.find((l) => l.guides.some((g) => g.slug === guideSlug)) ?? mine;
}

/** Share of the guide behind the reading cursor; the share of steps done when there is no cursor. 1 when all are done. */
export function fractionInGuide(guide: Pick<Guide, "steps"> | undefined, stepId: string | undefined, doneFraction: number | undefined): number {
  if (doneFraction !== undefined && doneFraction >= 1) return 1;
  const at = guide && stepId ? guide.steps.findIndex((s) => s.id === stepId || s.mergedIds?.includes(stepId)) : -1;
  return at >= 0 ? at / guide!.steps.length : (doneFraction ?? 0);
}

export interface PlanPoint {
  minutes: number;
  level: number;
}

/** Planned level against time played: one point per guide boundary, starting at 0 minutes, level 1. */
export function planPoints(line: OverviewLine): PlanPoint[] {
  const out: PlanPoint[] = [{ minutes: 0, level: 1 }];
  let minutes = 0;
  for (const g of line.guides) {
    minutes += g.minutes;
    out.push({ minutes, level: g.to });
  }
  return out;
}

export interface PlanSpot extends PlanPoint {
  guide: OverviewGuide;
  guideIndex: number;
  fraction: number;
}

/** Where the plan is `fraction` of the way through guide `i`. */
export function planAt(line: OverviewLine, i: number, fraction: number): PlanSpot | undefined {
  const guide = line.guides[i];
  if (!guide) return undefined;
  const f = Math.min(1, Math.max(0, fraction));
  const before = line.guides.slice(0, i).reduce((n, g) => n + g.minutes, 0);
  return { guide, guideIndex: i, fraction: f, minutes: before + guide.minutes * f, level: guide.from + (guide.to - guide.from) * f };
}

export function planAtMinutes(line: OverviewLine, minutes: number): PlanSpot | undefined {
  let left = Math.max(0, minutes);
  for (let i = 0; i < line.guides.length; i++) {
    const g = line.guides[i]!;
    if (left <= g.minutes || i === line.guides.length - 1) return planAt(line, i, g.minutes > 0 ? left / g.minutes : 1);
    left -= g.minutes;
  }
  return undefined;
}

/** Whole levels the character is above (+) or below (-) where the plan has them. */
export function planGap(characterLevel: number | undefined, planned: number | undefined): number | undefined {
  if (characterLevel === undefined || planned === undefined) return undefined;
  return Math.floor(characterLevel) - Math.floor(planned + 1e-6);
}

export type GuideState = "done" | "passed" | "current" | "next" | "ahead";

/** `passed`: before the current guide, with steps left undone. A finished current guide makes the one after it `next`. */
export function guideStates(line: OverviewLine, currentIndex: number, currentDone: boolean, fraction: (slug: string) => number | undefined): GuideState[] {
  return line.guides.map((g, i) => {
    if (fraction(g.slug) === 1 || (i === currentIndex && currentDone)) return "done";
    if (i < currentIndex) return "passed";
    if (i === currentIndex) return "current";
    return i === currentIndex + 1 ? "next" : "ahead";
  });
}

/** Minutes per level gained, 0 when the guide gains none. */
export function minutesPerLevel(g: Pick<OverviewGuide, "from" | "to" | "minutes">): number {
  const gained = g.to - g.from;
  return gained > 0.01 ? g.minutes / gained : 0;
}

/** Level up to which every guide on the line is rebuilt. */
export function rebuiltTo(line: OverviewLine): number {
  const first = line.guides.find((g) => !g.rebuilt);
  return first ? first.from : MAX_LEVEL;
}

/** A step's text, one string per line. */
export const plainLines = (step: Pick<Step, "text">): string[] => step.text.map((l) => l.segments.map((s) => s.t).join(""));

export interface Arrival {
  /** Starts this arrival is for; empty = every start. */
  starts: string[];
  /** The four labelled lines ("Get there"), then any extra lines without a label. */
  lines: { label?: string; text: string }[];
}

/** Every way into a guide, from its arrival steps. */
export function arrivalsOf(steps: readonly Step[]): Arrival[] {
  return steps
    .filter((s) => s.tags.arrival)
    .map((s) => ({
      starts: [...new Set((s.filter?.any ?? []).flat().flatMap((t) => (t.start ? [t.start] : [])))],
      lines: plainLines(s).map((line) => {
        const m = /^(You come from|Get there|With you|First):\s*/.exec(line);
        return m ? { label: m[1]!, text: line.slice(m[0].length) } : { text: line };
      }),
    }));
}

export function arrivalFor(arrivals: readonly Arrival[], start: string): Arrival | undefined {
  return arrivals.find((a) => a.starts.includes(start)) ?? arrivals.find((a) => !a.starts.length);
}

// ---------- map layout ----------

export interface XY {
  x: number;
  y: number;
}
export interface MapNode extends XY {
  slug: string;
  /** Line id for a lane before the merge; undefined on the shared trunk. */
  line?: string;
  /** Where the label goes. */
  label: "right-above" | "right-below" | "below";
  /** Room for the label. */
  width: number;
}
export interface MapSegment {
  key: string;
  slug: string;
  line?: string;
  d: string;
}
export interface MapLayout {
  width: number;
  height: number;
  nodes: MapNode[];
  segments: MapSegment[];
  /** Where each lane meets the trunk. `trunk` is the merge guide's path from there on, `axis` its part on the level axis. */
  joins: (XY & { line: string; level: number; trunk: string; axis: string })[];
  ticks: { x: number; level: number }[];
  ticksY: number;
  end: XY;
}

const PAD = 30;
const LANE_H = 74;
const ROW_H = 118;
const RADIUS = 26;

/**
 * Two blocks. Top: the lanes of every start on a true level axis, joining the merge guide where they reach it.
 * Below: the shared guides as a line that winds back and forth, evenly spaced (their level spans are too short to label).
 */
export function layoutMap(route: OverviewRoute, width: number): MapLayout {
  const nodes: MapNode[] = [];
  const segments: MapSegment[] = [];
  const trunk = route.lines[0]?.guides.slice(route.lines[0].ownCount) ?? [];
  const merge = trunk[0];
  const lanes = [...route.lines].sort((a, b) => a.joinLevel - b.joinLevel);
  // The lanes that join first sit next to the trunk, so no lane crosses another.
  const half = Math.ceil(lanes.length / 2);
  const above = lanes.slice(0, half).reverse();
  const below = lanes.slice(half);
  const top = 60;
  const yTrunk = top + above.length * LANE_H;
  const xEnd = width - PAD;
  const topLevel = merge?.to ?? Math.max(...lanes.map((l) => l.joinLevel), 2);
  const x = (level: number) => PAD + ((level - 1) / (topLevel - 1)) * (xEnd - PAD - RADIUS);
  const laneY = new Map<string, number>();
  above.forEach((l, i) => laneY.set(l.id, top + i * LANE_H));
  below.forEach((l, i) => laneY.set(l.id, yTrunk + (i + 1) * LANE_H));
  const bendW = Math.min(64, width * 0.1);

  const joins = lanes.map((l) => ({ line: l.id, level: l.joinLevel, x: x(l.joinLevel), y: yTrunk, trunk: "", axis: `M${x(l.joinLevel)} ${yTrunk}H${x(topLevel)}` }));
  for (const l of lanes) {
    const y = laneY.get(l.id)!;
    const own = l.guides.slice(0, l.ownCount);
    own.forEach((g, i) => {
      const x0 = x(g.from);
      const last = i === own.length - 1;
      const x1 = x(g.to);
      const bend = Math.min(bendW, (x1 - x0) * 0.8);
      const roomTo = last ? x1 - (i === 0 ? bend * 0.6 : -40) : x1;
      nodes.push({ slug: g.slug, line: l.id, x: x0, y, label: "right-above", width: Math.max(90, roomTo - x0 - 10) });
      segments.push({
        key: g.slug,
        slug: g.slug,
        line: l.id,
        d: last ? `M${x0} ${y}H${x1 - bend}C${x1 - bend / 3} ${y} ${x1 - bend / 3} ${yTrunk} ${x1} ${yTrunk}` : `M${x0} ${y}H${x1}`,
      });
    });
  }

  const bottom = yTrunk + below.length * LANE_H;
  const ticksY = bottom + 46;
  const ticks = [1, 5, 10, 15, 20].filter((l) => l <= topLevel + 0.5).map((level) => ({ level, x: x(level) }));

  const tail = trunk.slice(1);
  const cols = Math.min(6, Math.max(2, Math.floor((width - 2 * PAD) / 168)));
  const cell = (width - 2 * PAD) / cols;
  const row0 = ticksY + 62;
  const spot = (i: number): XY => {
    const r = Math.floor(i / cols);
    const c = i % cols;
    return { x: PAD + cell * ((r % 2 === 0 ? cols - 1 - c : c) + 0.5), y: row0 + r * ROW_H };
  };
  /** Along the row; or out to its edge, down and back in. */
  const link = (a: XY, b: XY, edge?: number): string => {
    if (a.y === b.y) return `H${b.x}`;
    const e = edge ?? (a.x > width / 2 ? width - 12 : 12);
    const s = e > a.x ? -1 : 1;
    return `H${e + s * RADIUS}Q${e} ${a.y} ${e} ${a.y + RADIUS}V${b.y - RADIUS}Q${e} ${b.y} ${e + s * RADIUS} ${b.y}H${b.x}`;
  };
  const end = spot(tail.length);
  if (merge) {
    const x0 = joins[0]?.x ?? PAD;
    const out = link({ x: x(topLevel), y: yTrunk }, tail.length ? spot(0) : end, width - 12);
    nodes.push({ slug: merge.slug, x: x0, y: yTrunk, label: "right-above", width: Math.max(90, xEnd - x0 - 20) });
    segments.push({ key: merge.slug, slug: merge.slug, d: `M${x0} ${yTrunk}${out}` });
    for (const j of joins) j.trunk = `M${j.x} ${yTrunk}${out}`;
  }
  tail.forEach((g, i) => {
    const a = spot(i);
    const b = i + 1 < tail.length ? spot(i + 1) : end;
    nodes.push({ slug: g.slug, ...a, label: "below", width: cell - 12 });
    segments.push({ key: g.slug, slug: g.slug, d: `M${a.x} ${a.y}${link(a, b)}` });
  });
  return { width, height: end.y + 84, nodes, segments, joins, ticks, ticksY, end };
}
