/** The route as a map: every start is a lane, the lanes join, and one line winds on to 60. */
import { useLayoutEffect, useMemo, useRef, useState } from "react";
import { layoutMap, type GuideState, type MapSegment, type OverviewGuide, type OverviewLine, type OverviewRoute } from "../../lib/routeOverview";
import { Icon } from "../ui/Icon";
import { useWidth, type Completion } from "./hooks";
import { DONE, FRAME, GRID, TRUNK_COLOR, fmtLevel, fmtSpan, lineColor } from "./theme";

export function RouteMap({
  route,
  line,
  states,
  currentIndex,
  fraction,
  isOwnLine,
  selected,
  onSelect,
  matches,
  completion,
}: {
  route: OverviewRoute;
  line: OverviewLine;
  states: readonly GuideState[];
  currentIndex: number;
  /** 0..1 inside the current guide. */
  fraction: number;
  /** The player is on this line, so it carries the "you are here" marker. */
  isOwnLine: boolean;
  selected: string;
  onSelect: (slug: string) => void;
  matches: (g: OverviewGuide) => boolean;
  completion: (slug: string) => Completion | undefined;
}) {
  const [box, width] = useWidth<HTMLDivElement>();
  const m = useMemo(() => layoutMap(route, width), [route, width]);
  const byLine = new Map(route.lines.map((l) => [l.id, l]));
  const indexOf = new Map(line.guides.map((g, i) => [g.slug, i]));
  const guideOf = (slug: string, id?: string) => (byLine.get(id ?? line.id) ?? line).guides.find((g) => g.slug === slug)!;
  const ownJoin = m.joins.find((j) => j.line === line.id);
  /** The merge guide starts at this line's own join. While it is being played, it ends where the level axis does. */
  const ownPath = (s: MapSegment) => (s.slug === route.mergeSlug && ownJoin ? (indexOf.get(s.slug) === currentIndex ? ownJoin.axis : ownJoin.trunk) : s.d);

  const here = useRef<SVGPathElement>(null);
  const [marker, setMarker] = useState<{ x: number; y: number }>();
  useLayoutEffect(() => {
    const p = here.current;
    if (!p || !isOwnLine) return setMarker(undefined);
    const pt = p.getPointAtLength(p.getTotalLength() * fraction);
    setMarker({ x: pt.x, y: pt.y });
  }, [m, line.id, currentIndex, fraction, isOwnLine]);

  return (
    <div ref={box} className="w-full min-w-0">
      <div className="relative" style={{ height: m.height }}>
        <svg width={width} height={m.height} className="absolute inset-0" aria-hidden="true">
          {m.ticks.map((t) => (
            <g key={t.level}>
              <line x1={t.x} x2={t.x} y1={32} y2={m.ticksY - 14} stroke={GRID} />
              <text x={t.x} y={m.ticksY + 4} textAnchor="middle" fontSize={12} fill="#c4b496">
                {t.level === 1 ? "Level 1" : t.level}
              </text>
            </g>
          ))}
          {m.segments.map((s, n) => {
            const g = guideOf(s.slug, s.line);
            const own = indexOf.has(s.slug);
            const i = indexOf.get(s.slug) ?? -1;
            const color = lineColor(s.line);
            const share = !isOwnLine || !own ? 0 : i < currentIndex ? 1 : i === currentIndex ? fraction : 0;
            return (
              <g key={s.key}>
                <path d={s.d} fill="none" stroke={FRAME} strokeWidth={10} />
                <path
                  d={s.d}
                  fill="none"
                  stroke={color}
                  strokeOpacity={own ? 0.45 : 0.3}
                  strokeWidth={own ? 5 : 3}
                  strokeDasharray={g.rebuilt ? undefined : "9 7"}
                />
                {share > 0 && (
                  <path
                    d={ownPath(s)}
                    pathLength={1}
                    className="ov-draw"
                    style={{ animationDelay: `${i * 160}ms`, animationDuration: "420ms" }}
                    fill="none"
                    stroke={color}
                    strokeWidth={7}
                    strokeDasharray={`${share} 1`}
                  />
                )}
                <path
                  d={s.d}
                  fill="none"
                  stroke={own ? "#ffe9a3" : color}
                  strokeWidth={own ? 2.5 : 2}
                  strokeLinecap="round"
                  strokeOpacity={own ? 0.85 : 0.6}
                  className={`ov-flow ${own ? "ov-flow-own" : ""}`}
                  style={{ animationDelay: `${-n * 0.37}s` }}
                />
                {own && i === currentIndex && <path ref={here} d={ownPath(s)} fill="none" stroke="none" />}
              </g>
            );
          })}
          {m.joins.map((j) => (
            <rect
              key={j.line}
              x={-5}
              y={-5}
              width={10}
              height={10}
              transform={`translate(${j.x} ${j.y}) rotate(45)`}
              fill={lineColor(j.line)}
              stroke={FRAME}
              strokeWidth={2}
            />
          ))}
          <circle cx={m.end.x} cy={m.end.y} r={22} fill={FRAME} stroke={TRUNK_COLOR} strokeWidth={3} />
          <text x={m.end.x} y={m.end.y + 6} textAnchor="middle" fontSize={17} fontWeight={700} fill="#ffe9a3">
            60
          </text>
        </svg>

        <ol aria-label="Guides on the route" className="contents">
          {m.nodes.map((n, k) => {
            const i = indexOf.get(n.slug) ?? -1;
            const own = i >= 0;
            const g = guideOf(n.slug, n.line);
            const st = own ? states[i] : undefined;
            const done = st === "done" || st === "passed";
            const color = lineColor(n.line);
            const on = selected === n.slug;
            const c = completion(n.slug);
            const size = n.slug === route.mergeSlug ? 26 : own ? 22 : 16;
            const status = st === "current" ? "you are here" : st === "done" ? "done" : st === "passed" ? "behind you" : st === "next" ? "up next" : undefined;
            return (
              <li key={n.slug} className="list-none">
                <button
                  type="button"
                  onClick={() => onSelect(n.slug)}
                  aria-pressed={on}
                  aria-label={[g.title, `levels ${fmtSpan(g)}`, status, c ? `${c.done} of ${c.total} steps done` : "", g.rebuilt ? "" : "not rebuilt yet"]
                    .filter(Boolean)
                    .join(", ")}
                  className={`group absolute h-0 w-0 text-left ${matches(g) ? "" : "opacity-25"}`}
                  style={{ left: n.x, top: n.y }}
                >
                  {/* Bigger than the dot, so it is easy to hit. */}
                  <span className="absolute -left-[18px] -top-[18px] h-9 w-9" />
                  <span className="absolute left-0 top-0 block transition-transform duration-200 group-hover:scale-125">
                    <span
                      className="ov-pop absolute flex -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full"
                      style={{
                        width: size,
                        height: size,
                        animationDelay: `${k * 45}ms`,
                        background: st === "done" ? DONE : st === "passed" ? color : FRAME,
                        border: `3px solid ${st === "done" ? DONE : color}`,
                        boxShadow: on ? `0 0 0 3px ${FRAME}, 0 0 0 5px #ffe9a3` : undefined,
                      }}
                    >
                      {done && <Icon name="check" className="h-3 w-3 shrink-0 text-canvas" strokeWidth={4} />}
                    </span>
                  </span>
                  <span
                    className={`ov-fade absolute block leading-tight ${n.label === "below" ? "text-center" : ""}`}
                    style={{
                      width: n.width,
                      animationDelay: `${k * 45 + 120}ms`,
                      ...(n.label === "below" ? { left: -n.width / 2, top: 20 } : { left: n.slug === route.mergeSlug ? 16 : -8, bottom: 15 }),
                    }}
                  >
                    <span
                      className={`text-[13px] group-hover:text-bronze-300 ${n.label === "below" ? "line-clamp-2" : "block truncate"} ${on ? "font-bold text-bronze-300" : own ? "font-semibold text-ink" : "text-muted"}`}
                    >
                      {g.name}
                    </span>
                    <span className="block whitespace-nowrap text-xs tabular-nums text-muted">
                      {fmtSpan(g)}
                      {st === "current" && <span className="font-semibold text-bronze-400"> · here</span>}
                      {st === "next" && <span className="font-semibold text-bronze-400"> · next</span>}
                    </span>
                  </span>
                </button>
              </li>
            );
          })}
        </ol>

        {marker && (
          <div aria-hidden="true" className="pointer-events-none absolute" style={{ left: marker.x, top: marker.y }}>
            <span className="ring-ping absolute -left-5 -top-5 h-10 w-10 rounded-full border-2 border-bronze-300" />
            <span className="absolute -left-2.5 -top-2.5 h-5 w-5 rounded-full border-4 border-canvas bg-bronze-300" />
          </div>
        )}
      </div>

      <ul className="flex flex-wrap gap-x-5 gap-y-1.5 px-5 pb-5 pt-2 text-xs text-muted">
        {m.joins.map((j) => (
          <li key={j.line} className="flex items-center gap-2">
            <span className="h-2.5 w-2.5 rotate-45" style={{ background: lineColor(j.line) }} />
            {byLine.get(j.line)!.label} joins at level {fmtLevel(j.level)}
          </li>
        ))}
        <li className="flex items-center gap-2">
          <svg width="26" height="5" aria-hidden="true">
            <path d="M0 2.5H26" stroke={TRUNK_COLOR} strokeWidth="4" strokeDasharray="7 5" />
          </svg>
          Old steps, not rebuilt yet
        </li>
        {isOwnLine && (
          <li className="flex items-center gap-2">
            <span className="h-3 w-3 rounded-full bg-bronze-300" />
            You are here
          </li>
        )}
      </ul>
    </div>
  );
}
