/**
 * The left panel's line: the regions a character plays, in order, with a mark where they reach each
 * tenth level. Pure; `Timeline` draws it.
 */
import type { GuideIndex, RouteStyle } from "../data/schema";
import { guideTitleOf } from "../data/hooks";
import { MAX_LEVEL } from "./levels";
import { ROUTE_CHAINS } from "./routeChains";
import { chainFor } from "./startHere";
import { xpToNext } from "./xp/rules";

type Start = GuideIndex["starts"][number];

export interface TimelineRegion {
  kind: "region";
  slug: string;
  name: string;
}
export interface TimelineLevel {
  kind: "level";
  level: number;
  reached: boolean;
}
export type TimelineItem = TimelineRegion | TimelineLevel;

const LEVEL_STEP = 10;

/** Total XP at a fractional level. */
function xpAt(level: number): number {
  const whole = Math.min(MAX_LEVEL, Math.max(1, Math.floor(level)));
  let xp = 0;
  for (let l = 1; l < whole; l++) xp += xpToNext(l);
  return xp + xpToNext(whole) * (Math.max(1, level) - whole);
}

/** "The Barrens (second half)" → "The Barrens". */
export function regionName(title: string): string {
  return title.replace(/\s*\([^)]*\)\s*$/, "");
}

/**
 * The regions on this character's line. `openSlug` is kept on the line even when the route skips it
 * (Silverpine), next to the guide it comes after on the chain that has it.
 */
export function timelineSlugs(firstGuide: string, route: RouteStyle, openSlug?: string): string[] {
  const slugs = [...chainFor(firstGuide, route)];
  if (!openSlug || slugs.includes(openSlug)) return slugs;
  for (const chain of ROUTE_CHAINS) {
    const packs = chain.packs.balanced;
    const at = packs.indexOf(openSlug);
    // Position 0 is another starting zone: those are listed under the line.
    if (at <= 0) continue;
    const before = slugs.findIndex((s) => s === packs[at + 1]);
    slugs.splice(before < 0 ? slugs.length : before, 0, openSlug);
    break;
  }
  return slugs;
}

/** Planned level at the start of each region; the last value is the end of the route. Never goes down. */
export function plannedLevels(index: GuideIndex, slugs: readonly string[], route: RouteStyle): number[] {
  const bySlug = new Map((index.entries ?? []).map((e) => [e.slug, e]));
  const out: number[] = [];
  let last = 1;
  slugs.forEach((slug, i) => {
    const e = bySlug.get(slug);
    last = i === 0 ? 1 : Math.max(last, e?.startLevel?.[route] ?? e?.minLevel ?? last);
    out.push(last);
  });
  out.push(MAX_LEVEL);
  return out;
}

export interface TimelinePosition {
  slug: string | undefined;
  /** 0..1 of that region done. */
  fraction: number;
  /** The character's level, when known. */
  level: number | undefined;
}

/**
 * Regions with the level marks between them. A mark goes to the gap nearest to where the level is
 * reached. A character ahead of or behind the plan carries that XP difference down the line, so the
 * marks still to come move with them.
 */
export function timelineItems(index: GuideIndex, slugs: readonly string[], route: RouteStyle, pos: TimelinePosition): TimelineItem[] {
  const planned = plannedLevels(index, slugs, route);
  const at = pos.slug ? slugs.indexOf(pos.slug) : -1;
  const xp = planned.map(xpAt);
  let here = -1;
  if (at >= 0 && pos.level !== undefined) {
    const f = Math.min(1, Math.max(0, pos.fraction));
    here = at + f;
    const plannedXp = xp[at]! + (xp[at + 1]! - xp[at]!) * f;
    // Only whole levels are known. Inside the planned level there is no difference to carry.
    const low = xpAt(pos.level);
    const high = pos.level >= MAX_LEVEL ? Infinity : xpAt(Math.floor(pos.level) + 1);
    const lead = plannedXp < low ? low - plannedXp : plannedXp >= high ? high - 1 - plannedXp : 0;
    if (lead) for (let i = at + 1; i < xp.length; i++) xp[i] = Math.max(xp[i]! + lead, low);
    xp[at] = Math.min(xp[at]!, low);
  }

  const gaps = new Map<number, number[]>();
  for (let level = LEVEL_STEP; level <= MAX_LEVEL; level += LEVEL_STEP) {
    const target = xpAt(level);
    let i = slugs.findIndex((_, n) => xp[n + 1]! >= target);
    if (i < 0) i = slugs.length - 1;
    const span = xp[i + 1]! - xp[i]!;
    let spot = i + (span > 0 ? Math.min(1, Math.max(0, (target - xp[i]!) / span)) : 1);
    const reached = pos.level !== undefined && pos.level >= level;
    let gap = Math.round(spot);
    if (here >= 0) {
      // Reached levels are never below the region you are in; levels to come never above it.
      spot = reached ? Math.min(spot, here) : Math.max(spot, here);
      gap = reached ? Math.min(Math.round(spot), at) : Math.max(Math.round(spot), at + 1);
    }
    // Level 60 closes the line: there is nothing to the route after it.
    if (level === MAX_LEVEL && !reached) gap = slugs.length;
    gap = Math.max(1, gap);
    gaps.set(gap, [...(gaps.get(gap) ?? []), level]);
  }

  const items: TimelineItem[] = [];
  const pushLevels = (gap: number) => {
    for (const level of gaps.get(gap) ?? []) items.push({ kind: "level", level, reached: pos.level !== undefined && pos.level >= level });
  };
  const titles = slugs.map((slug) => guideTitleOf(index, slug));
  const names = titles.map(regionName);
  slugs.forEach((slug, i) => {
    pushLevels(i);
    // A part is only worth saying when the same region is on the line more than once.
    const repeated = names.indexOf(names[i]!) !== names.lastIndexOf(names[i]!);
    items.push({ kind: "region", slug, name: repeated ? titles[i]! : names[i]! });
  });
  pushLevels(slugs.length);
  return items;
}

/** Starting zones this character is not leveling in. */
export function otherStarts(index: GuideIndex, mine: Start | undefined): Start[] {
  return index.starts.filter((s) => s !== mine);
}

export interface TimelineBranch {
  /** 1, 2, 3 … left to right (0 is the character's own line). */
  lane: number;
  regions: { slug: string; name: string }[];
}

/** The other starts as branches: the guides each plays before it joins the character's own line. */
export function timelineBranches(index: GuideIndex, mine: Start | undefined, trunk: readonly string[], route: RouteStyle): TimelineBranch[] {
  const out: TimelineBranch[] = [];
  for (const s of otherStarts(index, mine)) {
    const own = chainFor(s.firstGuide, route);
    const join = own.findIndex((slug) => trunk.includes(slug));
    const slugs = join < 0 ? own : own.slice(0, join);
    if (slugs.length) out.push({ lane: out.length + 1, regions: slugs.map((slug) => ({ slug, name: regionName(guideTitleOf(index, slug)) })) });
  }
  return out;
}

/** Where the branches join: the first region on the line that every start plays. */
export function mergeSlug(index: GuideIndex, trunk: readonly string[], route: RouteStyle): string | undefined {
  const chains = index.starts.map((s) => chainFor(s.firstGuide, route)).filter((c) => c.length > 1);
  return trunk.find((slug) => chains.every((c) => c.includes(slug)));
}

/** "1–14": the levels a region takes you through, from the XP sim (else the guide's own range). */
export function levelRange(index: GuideIndex, slug: string, route: RouteStyle): string | undefined {
  const e = index.entries?.find((x) => x.slug === slug);
  const lo = e?.startLevel?.[route] ?? e?.minLevel;
  const hi = e?.endLevel?.[route] ?? e?.maxLevel;
  return lo === undefined || hi === undefined ? undefined : `${Math.floor(lo)}–${Math.floor(hi)}`;
}
