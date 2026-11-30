/** Left panel: the route as a tree. Every starting zone is a branch, they join one line to 60, and a mark sits every ten levels. */
import { createContext, memo, useContext, useEffect, useMemo, type ReactNode } from "react";
import { NavLink } from "react-router";
import { useGuideIndex } from "../../data/hooks";
import { loadGuide } from "../../data/loader";
import type { GuideIndex, RouteStyle } from "../../data/schema";
import { chainFor, otherRaceStartOf } from "../../lib/startHere";
import { ROUTE_CHAINS } from "../../lib/routeChains";
import { levelRange, mergeSlug, timelineBranches, timelineItems, timelineSlugs, type TimelineBranch } from "../../lib/timeline";
import { useCurrentGuideSlug, useGuideCompletion, useRouteStyle } from "../../state/progress";
import { useRoutePosition } from "../../state/position";
import { pickRaceStart, useActiveProfileSummary } from "../../state/profile";
import { lineColor } from "../overview/theme";
import { PLAYTESTED_LABEL } from "../ui/ExperimentalBadge";
import { Icon } from "../ui/Icon";
import { Skeleton } from "../ui/States";

/** Width of one lane, and where lane 0 runs. */
const LANE = 14;
const TRUNK = 13;
const laneX = (lane: number) => TRUNK + lane * LANE;
/** Colour of each lane, left to right. Lane 0 is the character's own line; a branch has its start's colour, as on the overview. */
const LaneColors = createContext<readonly string[]>([]);
const OWN_COLOR = "#e0b85a";
const useLaneColor = () => {
  const colors = useContext(LaneColors);
  return (lane: number) => colors[lane] ?? OWN_COLOR;
};

/** The graph cell of one row: the lanes running past it, and this row's node. */
function Rails({ lanes, width, node, first, last, children }: { lanes: readonly number[]; width: number; node?: number; first?: boolean; last?: boolean; children?: ReactNode }) {
  const laneColor = useLaneColor();
  return (
    <span aria-hidden="true" className="relative shrink-0 self-stretch" style={{ width }}>
      {lanes.map((lane) => (
        <span
          key={lane}
          className="absolute w-0.5 -translate-x-1/2"
          style={{
            left: laneX(lane),
            top: lane === node && first ? "50%" : 0,
            bottom: lane === node && last ? "50%" : 0,
            background: laneColor(lane),
            opacity: lane === 0 ? 0.75 : 0.5,
          }}
        />
      ))}
      {children}
    </span>
  );
}

const RegionRow = memo(function RegionRow({
  slug,
  name,
  collapsed,
  current,
  next,
  tested,
  lane,
  lanes,
  width,
  first,
  last,
  range,
}: {
  slug: string;
  name: string;
  collapsed: boolean;
  current: boolean;
  /** The region after a finished current one. */
  next: boolean;
  /** The pack's status is play-tested: a small green "Tested" tag next to the name (a check would read as "you finished it"). */
  tested: boolean;
  lane: number;
  /** Lanes running past this row, as "0,1,2" (a string keeps the row memoized). */
  lanes: string;
  width: number;
  first: boolean;
  last: boolean;
  range?: string;
}) {
  const laneColor = useLaneColor();
  const stats = useGuideCompletion(slug, { defer: true });
  const value = stats && stats.total > 0 ? stats.done / stats.total : undefined;
  const done = value === 1;
  const pct = value === undefined ? undefined : `${Math.round(value * 100)}%`;
  const title = [name, range ? `levels ${range}` : undefined, tested ? PLAYTESTED_LABEL : undefined, pct].filter(Boolean).join(" · ");
  const side = lane > 0;
  const here = current && !done;

  return (
    <li>
      <NavLink
        to={`/guide/${slug}`}
        title={collapsed ? title : undefined}
        aria-label={collapsed ? title : undefined}
        className={({ isActive }) =>
          `flex min-h-touch items-stretch rounded-sm pr-2 transition ${
            isActive ? "bg-horde-700/40 text-ink" : here ? "text-ink hover:bg-canvas/50" : side || done ? "text-muted/80 hover:bg-canvas/50 hover:text-ink" : "text-bronze-300/90 hover:bg-canvas/50 hover:text-ink"
          }`
        }
      >
        <Rails lanes={lanes.split(",").map(Number)} width={width} node={lane} first={first} last={last}>
          <span
            className="absolute top-1/2 flex -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full bg-frame"
            style={{
              left: laneX(lane),
              width: done ? 16 : here ? 14 : 11,
              height: done ? 16 : here ? 14 : 11,
              border: `2px solid ${done ? "#3d9a5a" : laneColor(lane)}`,
              background: done ? "#3d9a5a" : undefined,
            }}
          >
            {done && <Icon name="check" className="h-2.5 w-2.5 text-canvas" />}
            {here && <span className="h-1.5 w-1.5 rounded-full bg-bronze-400" />}
          </span>
        </Rails>
        {!collapsed && (
          <span className="flex min-w-0 flex-1 items-center gap-2 py-1.5">
            <span className="min-w-0 flex-1">
              <span className="flex flex-wrap items-center gap-x-1.5">
                <span className={`text-[13px] leading-snug ${here ? "font-semibold" : "font-medium"}`}>{name}</span>
                {tested && (
                  <span
                    title={`${PLAYTESTED_LABEL}: we played this route in the game and checked it`}
                    data-testid="timeline-tested"
                    className="shrink-0 rounded-sm border border-done/50 bg-done/10 px-1 text-[9px] font-semibold uppercase tracking-wider text-done"
                  >
                    Tested
                  </span>
                )}
              </span>
              {here && (
                <span className="block text-[11px] text-bronze-400">
                  You are here{stats && stats.total > 0 ? ` · ${stats.done}/${stats.total} steps` : ""}
                </span>
              )}
              {next && <span className="block text-[11px] text-bronze-400">Up next</span>}
            </span>
            {done && <span className="sr-only">Done</span>}
            {!here && !done && !!value && !side ? (
              <span className="shrink-0 text-[11px] tabular-nums text-bronze-500">{pct}</span>
            ) : (
              range && (
                <span className="shrink-0 text-[11px] tabular-nums text-bronze-500/80">
                  <span className="sr-only">levels </span>
                  {range}
                </span>
              )
            )}
          </span>
        )}
      </NavLink>
    </li>
  );
});

/** A thin line across the panel where the character reaches a tenth level. */
function LevelMark({ level, reached, collapsed, last }: { level: number; reached: boolean; collapsed: boolean; last: boolean }) {
  return (
    <li
      data-testid="timeline-level"
      className="relative flex h-7 items-center pr-2"
      title={reached ? `You reached level ${level}` : `About where you reach level ${level}`}
    >
      <Rails lanes={[0]} node={0} last={last} width={TRUNK * 2}>
        <span
          className={`absolute top-1/2 w-6 -translate-x-1/2 -translate-y-1/2 bg-frame text-center font-display text-xs font-bold leading-5 tabular-nums ${reached ? "text-bronze-500" : "text-bronze-400"}`}
          style={{ left: TRUNK }}
        >
          {level}
        </span>
      </Rails>
      <span className="sr-only">Level {level}</span>
      {!collapsed && <span aria-hidden="true" className={`ml-2 h-px flex-1 ${reached ? "bg-stroke/60" : "bg-bronze-500/60"}`} />}
    </li>
  );
}

/** The curves that bring every branch back into lane 0. */
function MergeCurves({ lanes }: { lanes: readonly number[] }) {
  const laneColor = useLaneColor();
  const h = 26;
  return (
    <li aria-hidden="true" data-testid="timeline-merge" style={{ height: h }}>
      <svg width={laneX(Math.max(...lanes)) + 2} height={h} className="block">
        {[...lanes].reverse().map((lane) => (
          <path
            key={lane}
            d={`M ${laneX(lane)} 0 C ${laneX(lane)} ${h * 0.75}, ${laneX(0)} ${h * 0.25}, ${laneX(0)} ${h}`}
            fill="none"
            stroke={laneColor(lane)}
            strokeOpacity={0.5}
            strokeWidth={2}
          />
        ))}
        <path d={`M ${laneX(0)} 0 V ${h}`} stroke={laneColor(0)} strokeOpacity={0.75} strokeWidth={2} />
      </svg>
    </li>
  );
}

/**
 * Guides on this character's line (no other starting zone) up to their level. Progress rings need a guide's JSON, so without this
 * only the guide you opened shows its count (imported characters looked like they had done nothing else).
 */
function guidesToPrefetch(index: GuideIndex, mine: GuideIndex["starts"][number] | undefined, level: number, route: RouteStyle): string[] {
  if (!mine) return [];
  const bySlug = new Map((index.entries ?? []).map((e) => [e.slug, e]));
  // Own chain first, then guides off it that any race can play (Silverpine).
  const all = [...chainFor(mine.firstGuide, route), ...ROUTE_CHAINS.flatMap((c) => c.packs[route])];
  return [...new Set(all)].filter((slug) => {
    if (otherRaceStartOf(index, slug, mine)) return false;
    const e = bySlug.get(slug);
    const from = e?.startLevel?.[route] ?? e?.minLevel;
    return from === undefined || Math.floor(from) <= level;
  });
}

function usePrefetchGuides(slugs: readonly string[]) {
  const key = slugs.join(",");
  useEffect(() => {
    if (!key) return;
    let alive = true;
    const queue = key.split(",");
    const idle = (fn: () => void) =>
      typeof requestIdleCallback === "function" ? requestIdleCallback(fn, { timeout: 1500 }) : setTimeout(fn, 50);
    // One at a time, when the page is idle: each loaded guide re-indexes the progress engine.
    const next = () => {
      const slug = queue.shift();
      if (!alive || !slug) return;
      loadGuide(slug).then(
        () => idle(next),
        () => idle(next),
      );
    };
    idle(next);
    return () => {
      alive = false;
    };
  }, [key]);
}

export function Timeline({ collapsed = false, onToggleCollapsed }: { collapsed?: boolean; onToggleCollapsed?: () => void }) {
  const indexRes = useGuideIndex();
  const currentSlug = useCurrentGuideSlug();
  const routeStyle = useRouteStyle();
  const profile = useActiveProfileSummary();
  const pos = useRoutePosition();
  const index = indexRes.status === "ready" ? indexRes.data : undefined;
  const myStart = index ? pickRaceStart(index, profile?.race, profile?.start) : undefined;
  const prefetch = useMemo(
    () => (index && profile ? guidesToPrefetch(index, myStart, Math.max(pos.level, profile.level ?? 1), routeStyle) : []),
    [index, profile, myStart, pos.level, routeStyle],
  );
  usePrefetchGuides(prefetch);

  // A cursor on a start zone means that is the line being played (guests have no saved choice).
  const lineStart = index ? ((profile?.start ? undefined : index.starts.find((s) => s.firstGuide === currentSlug)) ?? myStart) : undefined;
  const tree = useMemo(() => {
    if (!index || !lineStart) return undefined;
    const slugs = timelineSlugs(lineStart.firstGuide, routeStyle, currentSlug);
    // The estimate from ticked steps counts too: a character's typed-in level is often behind it.
    const level = profile ? Math.max(profile.level ?? 1, Math.floor(pos.level)) : undefined;
    return {
      slugs,
      items: timelineItems(index, slugs, routeStyle, level),
      branches: timelineBranches(index, lineStart, slugs, routeStyle),
      merge: mergeSlug(index, slugs, routeStyle),
    };
  }, [index, lineStart, routeStyle, currentSlug, pos.level, profile]);
  // A finished region points on to the one after it.
  const nextSlug = tree && pos.guideFraction === 1 && pos.guideSlug ? tree.slugs[tree.slugs.indexOf(pos.guideSlug) + 1] : undefined;

  // Where the branches go: right after the last region before the merge.
  let branchAt = tree ? tree.items.findIndex((it) => it.kind === "region" && it.slug === tree.merge) : -1;
  while (tree && branchAt > 0 && tree.items[branchAt - 1]!.kind === "level") branchAt--;

  const row = (slug: string, name: string, lane: number, lanes: readonly number[], first: boolean, last: boolean) => (
    <RegionRow
      key={slug}
      slug={slug}
      name={name}
      collapsed={collapsed}
      current={slug === currentSlug}
      next={slug === nextSlug}
      tested={index?.entries?.find((e) => e.slug === slug)?.status === "play-tested"}
      lane={lane}
      lanes={lanes.join(",")}
      width={collapsed ? TRUNK * 2 : laneX(Math.max(...lanes)) + 14}
      first={first}
      last={last}
      range={index ? levelRange(index, slug, routeStyle) : undefined}
    />
  );
  /** The other starts, fanned out beside the line, then the curves that join it. */
  const branchRows = (branches: readonly TimelineBranch[]) => {
    const open = [0];
    return [
      ...branches.flatMap((b) => {
        open.push(b.lane);
        const lanes = [...open];
        return b.regions.map((r, i) => row(r.slug, r.name, b.lane, lanes, i === 0, false));
      }),
      <MergeCurves key="merge" lanes={branches.map((b) => b.lane)} />,
    ];
  };

  const laneColors = useMemo(() => [OWN_COLOR, ...(tree?.branches ?? []).map((b) => lineColor(b.regions[0]?.slug))], [tree]);

  return (
    <LaneColors.Provider value={laneColors}>
    <nav aria-label="Level timeline" className="flex h-full flex-col">
      <div className={`flex items-center gap-2 border-b border-stroke/70 py-3 ${collapsed ? "justify-center px-2" : "justify-between px-4"}`}>
        {!collapsed && <h2 className="font-display text-sm font-bold tracking-wider text-bronze-400">Route 1–60</h2>}
        {onToggleCollapsed && (
          <button
            type="button"
            onClick={onToggleCollapsed}
            className="rounded-sm p-1.5 text-bronze-500/80 transition hover:bg-canvas/50 hover:text-bronze-300"
            aria-label={collapsed ? "Expand timeline" : "Collapse timeline"}
            aria-expanded={!collapsed}
          >
            <Icon name={collapsed ? "chevronRight" : "chevronLeft"} className="h-4 w-4" />
          </button>
        )}
      </div>

      <div className={`flex-1 overflow-y-auto overflow-x-hidden ${collapsed ? "px-2 py-3" : "px-3 py-3"}`}>
        {indexRes.status === "loading" && (
          <div className="space-y-3 px-1">
            <Skeleton className="h-3 w-full" />
            <Skeleton className="h-12 w-full" />
            <Skeleton className="h-8 w-3/4" />
            <Skeleton className="h-8 w-2/3" />
          </div>
        )}
        {indexRes.status === "error" && !collapsed && (
          <p className="px-1 text-xs text-rt-warn">
            Could not load the route index.{" "}
            <button type="button" className="underline" onClick={indexRes.retry}>
              Retry
            </button>
          </p>
        )}
        {tree && (
          <ol>
            {tree.items.flatMap((item, i) => {
              const last = i === tree.items.length - 1;
              // Branches join before the level marks above the merge region: the other starts play up to those levels too.
              const branches = i === branchAt && !collapsed && tree.branches.length > 0 ? branchRows(tree.branches) : [];
              const self =
                item.kind === "level" ? (
                  <LevelMark key={`level-${item.level}`} level={item.level} reached={item.reached} collapsed={collapsed} last={last} />
                ) : (
                  row(item.slug, item.name, 0, [0], i === 0, last)
                );
              return [...branches, self];
            })}
          </ol>
        )}
      </div>

      {!collapsed && (
        <div className="border-t border-stroke/70 px-4 py-3 text-[11px] text-bronze-500/80 touch:hidden">
          <div className="flex items-center gap-1.5">
            <Icon name="keyboard" className="h-3.5 w-3.5" />
            <span>
              <kbd className="text-ink">j</kbd>/<kbd className="text-ink">k</kbd> move · <kbd className="text-ink">space</kbd> done ·{" "}
              <kbd className="text-ink">n</kbd> next · <kbd className="text-ink">/</kbd> search
            </span>
          </div>
        </div>
      )}
    </nav>
    </LaneColors.Provider>
  );
}
