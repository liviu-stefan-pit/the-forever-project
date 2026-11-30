/** Planned level over time, and how long each level takes. Both read the same line. */
import type { PointerEvent, ReactNode } from "react";
import { minutesPerLevel, planAtMinutes, planPoints, type OverviewGuide, type OverviewLine, type PlanSpot } from "../../lib/routeOverview";
import { fmtPlayTime } from "../../lib/timeEstimate";
import { usePick, useSeen, useWidth } from "./hooks";
import { FRAME, GRID, TRUNK_COLOR, fmtLevel } from "./theme";

const H = 290;
const L = 34;
const R = 18;
const T = 18;
const B = 46;
const MUTED = "#c4b496";
const TIP_W = 210;
const POINTS = 80;

function Tooltip({ x, width, title, children }: { x: number; width: number; title: string; children: ReactNode }) {
  return (
    <div
      className="pointer-events-none absolute top-0 rounded-sm border border-stroke bg-canvas/95 px-3 py-2 text-xs text-muted shadow-card"
      style={{ width: TIP_W, left: Math.max(0, Math.min(width - TIP_W, x < width / 2 ? x + 14 : x - TIP_W - 14)) }}
    >
      <p className="font-semibold text-ink">{title}</p>
      {children}
    </div>
  );
}

function ChartFrame({ id, title, sub, children }: { id: string; title: string; sub: string; children: ReactNode }) {
  return (
    <section className="wow-frame min-w-0 p-5" aria-labelledby={id}>
      <h2 id={id} className="font-display text-lg font-bold text-bronze-400">
        {title}
      </h2>
      <p className="mb-4 mt-0.5 text-sm text-muted">{sub}</p>
      {children}
    </section>
  );
}

const Grid = ({ width, y, label }: { width: number; y: number; label: string }) => (
  <g>
    <line x1={L} x2={width - R} y1={y} y2={y} stroke={GRID} />
    <text x={L - 7} y={y + 4} textAnchor="end" fontSize={12} fill={MUTED}>
      {label}
    </text>
  </g>
);

const XLabel = ({ x, y = H - B + 20, children }: { x: number; y?: number; children: ReactNode }) => (
  <text x={x} y={y} textAnchor="middle" fontSize={12} fill={MUTED}>
    {children}
  </text>
);

export function LevelCurve({ line, spot, level }: { line: OverviewLine; spot: PlanSpot | undefined; level: number }) {
  const [box, width] = useWidth<HTMLDivElement>(600);
  const [seenRef, seen] = useSeen<HTMLDivElement>();
  const { pick, setPick, onKeyDown } = usePick(POINTS + 1);
  const inner = width - L - R;
  const pts = planPoints(line);
  const total = Math.max(1, pts[pts.length - 1]!.minutes);
  const x = (min: number) => L + (min / total) * inner;
  const y = (lv: number) => T + (1 - (lv - 1) / 59) * (H - T - B);
  const path = (list: readonly { minutes: number; level: number }[]) => list.map((p, i) => `${i ? "L" : "M"}${x(p.minutes)} ${y(p.level)}`).join("");
  const done = spot ? [...pts.slice(0, spot.guideIndex + 1), spot] : [];
  const hours = total / 60;
  const step = hours > 60 ? 20 : hours > 30 ? 10 : 5;
  const at = pick === undefined ? undefined : planAtMinutes(line, (pick / POINTS) * total);
  const move = (e: PointerEvent<HTMLDivElement>) => {
    const px = e.clientX - e.currentTarget.getBoundingClientRect().left;
    setPick(Math.round(Math.min(1, Math.max(0, (px - L) / inner)) * POINTS));
  };
  // Off the line when the character is a level or more above or below the plan.
  const youAt = spot && Math.floor(level) !== Math.floor(spot.level + 1e-6) ? level : (spot?.level ?? 1);
  const late = !!spot && spot.minutes > total * 0.7;
  return (
    <ChartFrame
      id="curve"
      title="Level over time"
      sub={`The plan from ${line.label}: about ${fmtPlayTime(total)} played, solo.${spot && spot.minutes > 0 ? " The bright part is behind you." : ""}`}
    >
      <div ref={seenRef}>
        <div
          ref={box}
          className="relative touch-pan-y"
          tabIndex={0}
          role="group"
          aria-label="Level over time. Use the left and right arrow keys to read it."
          onPointerMove={move}
          onPointerDown={move}
          onPointerLeave={() => setPick(undefined)}
          onBlur={() => setPick(undefined)}
          onKeyDown={onKeyDown}
        >
          <svg width={width} height={H} aria-hidden="true" className="block">
            {[10, 20, 30, 40, 50, 60].map((lv) => (
              <Grid key={lv} width={width} y={y(lv)} label={String(lv)} />
            ))}
            {Array.from({ length: Math.floor(hours / step) + 1 }, (_, i) => i * step).map((h) => (
              <XLabel key={h} x={x(h * 60)}>
                {h} h
              </XLabel>
            ))}
            <XLabel x={L + inner / 2} y={H - 4}>
              Time played
            </XLabel>
            {seen && (
              <g key={line.id} className="ov-wipe">
                <path d={path(pts)} fill="none" stroke={TRUNK_COLOR} strokeOpacity={0.6} strokeWidth={2} strokeLinejoin="round" />
                {done.length > 1 && (
                  <>
                    <path d={`${path(done)}L${x(spot!.minutes)} ${y(1)}L${x(0)} ${y(1)}Z`} fill={TRUNK_COLOR} fillOpacity={0.14} />
                    <path d={path(done)} fill="none" stroke="#e0b85a" strokeWidth={3} strokeLinejoin="round" />
                  </>
                )}
              </g>
            )}
            {spot && seen && (
              <g transform={`translate(${x(spot.minutes)} ${y(youAt)})`}>
                <circle r={8} fill="none" stroke="#ffe9a3" strokeWidth={2} className="stop-ping" />
                <circle r={6} fill="#ffe9a3" stroke={FRAME} strokeWidth={2} />
                <text x={late ? -12 : 12} y={late ? -8 : 15} textAnchor={late ? "end" : "start"} fontSize={13} fontWeight={600} fill="#f3ead7">
                  You, level {fmtLevel(level)}
                </text>
              </g>
            )}
            {at && (
              <g>
                <line x1={x(at.minutes)} x2={x(at.minutes)} y1={T} y2={H - B} stroke={MUTED} strokeOpacity={0.6} />
                <circle cx={x(at.minutes)} cy={y(at.level)} r={5} fill="#f3ead7" stroke={FRAME} strokeWidth={2} />
              </g>
            )}
          </svg>
          <div aria-live="polite">
            {at && (
              <Tooltip x={x(at.minutes)} width={width} title={`Level ${at.level.toFixed(1)}`}>
                <p>{at.guide.title}</p>
                <p>After {at.minutes < 5 ? "0 min" : fmtPlayTime(at.minutes)}</p>
              </Tooltip>
            )}
          </div>
        </div>
      </div>
    </ChartFrame>
  );
}

export function PaceChart({ line, selected, onSelect }: { line: OverviewLine; selected: string; onSelect: (slug: string) => void }) {
  const [box, width] = useWidth<HTMLDivElement>(600);
  const [seenRef, seen] = useSeen<HTMLDivElement>();
  const bars = line.guides.filter((g) => minutesPerLevel(g) > 0);
  const { pick, setPick, onKeyDown } = usePick(bars.length);
  const inner = width - L - R;
  const max = Math.max(60, ...bars.map(minutesPerLevel));
  const stepMin = max > 120 ? 60 : 30;
  const top = Math.ceil(max / stepMin) * stepMin;
  const x = (lv: number) => L + ((lv - 1) / 59) * inner;
  const y = (min: number) => T + (1 - min / top) * (H - T - B);
  const slowest = bars.reduce<OverviewGuide | undefined>((a, b) => (a && minutesPerLevel(a) >= minutesPerLevel(b) ? a : b), undefined);
  const at = pick === undefined ? undefined : bars[pick];
  const move = (e: PointerEvent<HTMLDivElement>) => {
    const lv = 1 + ((e.clientX - e.currentTarget.getBoundingClientRect().left - L) / inner) * 59;
    const i = bars.findIndex((g) => lv <= g.to);
    setPick(i < 0 ? bars.length - 1 : i);
  };
  return (
    <ChartFrame
      id="pace"
      title="Time per level"
      sub={slowest ? `One bar per guide, as wide as the levels it covers. Slowest: ${slowest.name}, about ${fmtPlayTime(minutesPerLevel(slowest))} a level.` : "No times yet."}
    >
      <div ref={seenRef}>
        <div
          ref={box}
          className="relative cursor-pointer touch-pan-y"
          tabIndex={0}
          role="group"
          aria-label="Time per level. Use the left and right arrow keys to read it, Enter to pick a guide on the map."
          onPointerMove={move}
          onPointerDown={move}
          onPointerLeave={() => setPick(undefined)}
          onBlur={() => setPick(undefined)}
          onClick={() => at && onSelect(at.slug)}
          onKeyDown={(e) => (e.key === "Enter" && at ? onSelect(at.slug) : onKeyDown(e))}
        >
          <svg width={width} height={H} aria-hidden="true" className="block">
            {Array.from({ length: top / stepMin + 1 }, (_, i) => i * stepMin).map((v) => (
              <Grid key={v} width={width} y={y(v)} label={v % 60 ? `${v}m` : `${v / 60} h`} />
            ))}
            {[1, 10, 20, 30, 40, 50, 60].map((lv) => (
              <XLabel key={lv} x={x(lv)}>
                {lv}
              </XLabel>
            ))}
            <XLabel x={L + inner / 2} y={H - 4}>
              Character level
            </XLabel>
            {seen &&
              bars.map((g, i) => {
                const x0 = x(g.from) + 1;
                const w = Math.max(2, x(g.to) - 1 - x0);
                const yv = y(minutesPerLevel(g));
                const r = Math.min(4, w / 2, y(0) - yv);
                const on = at ? at.slug === g.slug : selected === g.slug;
                return (
                  <path
                    key={`${line.id}-${g.slug}`}
                    className="ov-grow-y"
                    style={{ animationDelay: `${i * 35}ms`, transition: "fill-opacity .15s" }}
                    d={`M${x0} ${y(0)}V${yv + r}Q${x0} ${yv} ${x0 + r} ${yv}H${x0 + w - r}Q${x0 + w} ${yv} ${x0 + w} ${yv + r}V${y(0)}Z`}
                    fill={TRUNK_COLOR}
                    fillOpacity={on ? 1 : 0.55}
                  />
                );
              })}
          </svg>
          <div aria-live="polite">
            {at && (
              <Tooltip x={x((at.from + at.to) / 2)} width={width} title={at.title}>
                <p>
                  Levels {at.from.toFixed(1)} to {at.to.toFixed(1)}
                </p>
                <p>
                  {Math.round(minutesPerLevel(at))} min a level, {fmtPlayTime(at.minutes)} in all
                </p>
              </Tooltip>
            )}
          </div>
        </div>
      </div>
    </ChartFrame>
  );
}
