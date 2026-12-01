/** Which zone blocks the guide page draws, and under which header. */
import type { Step } from "../data/schema";
import type { HiddenReason, VisibilityEvaluator } from "../state/visibility";
import type { SectionBlock } from "./grouping";

/** Zones with at most this many visible steps get a one-line header. */
export const SLIM_MAX_STEPS = 2;

/** `none` = the block continues the same zone under the previous block's header. */
export type SectionHeader = "full" | "slim" | "none";

export interface SectionLayout {
  shown: boolean;
  header: SectionHeader;
  position: { index: number; total: number };
}

/**
 * One entry per block, in order. A block without a visible step is not shown, unless it holds a
 * quest the player added (`keep`). Shown neighbours in the same zone share one header and number.
 */
export function layoutSections(
  blocks: readonly SectionBlock[],
  opts: { isShown: (s: Step) => boolean; currentId?: string; keep?: ReadonlySet<string> },
): SectionLayout[] {
  type Group = { mapId: number | undefined; steps: number; current: boolean };
  const groups: Group[] = [];
  const rows = blocks.map((b) => {
    const count = b.steps.filter(opts.isShown).length;
    if (!count && !b.steps.some((s) => opts.keep?.has(s.id))) return undefined;
    const last = groups[groups.length - 1];
    const mapId = b.section?.mapId;
    const continues = !!last && mapId !== undefined && last.mapId === mapId;
    const group = continues ? last : { mapId, steps: 0, current: false };
    if (!continues) groups.push(group);
    group.steps += count;
    group.current ||= b.steps.some((s) => s.id === opts.currentId);
    return { group, continues, index: groups.length };
  });
  return rows.map((r): SectionLayout => {
    if (!r) return { shown: false, header: "none", position: { index: 0, total: groups.length } };
    const slim = r.group.steps <= SLIM_MAX_STEPS && !r.group.current;
    return { shown: true, header: r.continues ? "none" : slim ? "slim" : "full", position: { index: r.index, total: groups.length } };
  });
}

/** Reasons the header's Show switch covers. Done, grey and not-applicable steps have their own switches. */
export function isRevealable(reason: HiddenReason | undefined): boolean {
  return reason === "filter" || reason === "route" || reason === "dungeons" || reason === "role" || reason === "optional";
}

export interface HiddenSummary {
  count: number;
  reasons: { reason: HiddenReason; count: number }[];
}

/** What the header's Show switch would bring back. */
export function hiddenSummary(steps: readonly Step[], vis: Pick<VisibilityEvaluator, "step">): HiddenSummary {
  const counts = new Map<HiddenReason, number>();
  let count = 0;
  for (const s of steps) {
    const r = vis.step(s).reason;
    if (!r || !isRevealable(r)) continue;
    count++;
    counts.set(r, (counts.get(r) ?? 0) + 1);
  }
  const reasons = [...counts].map(([reason, n]) => ({ reason, count: n })).sort((a, b) => b.count - a.count);
  return { count, reasons };
}
