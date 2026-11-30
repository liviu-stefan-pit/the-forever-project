/** Who you are, how far along, what to do now and what comes after. */
import { Link } from "react-router";
import { dataOf, useGuide } from "../../data/hooks";
import { START_AT_TOP_STATE } from "../../lib/guideList";
import { levelToFraction, MAX_LEVEL } from "../../lib/levels";
import { arrivalFor, arrivalsOf, rebuiltTo, type GuideState, type OverviewLine, type PlanSpot } from "../../lib/routeOverview";
import { fmtDays, fmtPlayTime } from "../../lib/timeEstimate";
import { Icon } from "../ui/Icon";
import { useCountUp, type Completion } from "./hooks";
import { TRUNK_COLOR, fmtLevel } from "./theme";

const SIZE = 168;

function LevelRing({ level }: { level: number }) {
  const share = levelToFraction(level);
  const shown = useCountUp(Math.floor(level + 1e-6));
  return (
    <div className="relative mx-auto shrink-0" style={{ width: SIZE, height: SIZE }}>
      <svg width={SIZE} height={SIZE} viewBox="0 0 168 168" aria-hidden="true" className="-rotate-90">
        <circle cx={84} cy={84} r={74} fill="none" stroke="#33271a" strokeWidth={10} />
        {share > 0 && <circle cx={84} cy={84} r={74} pathLength={1} fill="none" stroke="#e0b85a" strokeWidth={10} strokeDasharray={`${share} 1`} className="ov-ring" />}
        {/* A notch every ten levels. */}
        {[10, 20, 30, 40, 50].map((l) => (
          <line key={l} x1={152} x2={164} y1={84} y2={84} stroke="#1c150f" strokeWidth={2} transform={`rotate(${levelToFraction(l) * 360} 84 84)`} />
        ))}
      </svg>
      <div className="absolute inset-0 flex flex-col items-center justify-center">
        <span className="text-sm text-muted">Level</span>
        <span className="text-6xl font-bold leading-none text-ink">{Math.round(shown)}</span>
        <span className="mt-1 text-sm text-muted">of {MAX_LEVEL}</span>
      </div>
    </div>
  );
}

function Stat({ value, label, sub }: { value: string; label: string; sub?: string }) {
  return (
    <div className="min-w-0 border-t border-stroke/60 pt-3">
      <dt className="text-sm text-muted">{label}</dt>
      <dd className="text-2xl font-bold leading-tight text-ink">{value}</dd>
      {sub && <dd className="mt-0.5 text-xs text-muted">{sub}</dd>}
    </div>
  );
}

export interface HeroProps {
  who: string;
  line: OverviewLine;
  level: number;
  spot: PlanSpot | undefined;
  /** Whole levels above (+) or below (-) the plan. */
  gap: number | undefined;
  currentIndex: number;
  currentDone: boolean;
  resumeStep?: string;
  completion: (slug: string) => Completion | undefined;
  states: readonly GuideState[];
}

export function Hero({ who, line, level, spot, gap, currentIndex, currentDone, resumeStep, completion, states }: HeroProps) {
  const current = line.guides[currentIndex];
  const next = line.guides[currentIndex + 1];
  const go = currentDone && next ? next : current;
  const nextGuide = dataOf(useGuide(next?.slug));
  const way = nextGuide ? arrivalFor(arrivalsOf(nextGuide.steps), line.id)?.lines.find((l) => l.label === "Get there")?.text : undefined;
  const total = line.guides.reduce((n, g) => n + g.minutes, 0);
  const played = spot?.minutes ?? 0;
  const left = Math.max(0, total - played);
  const steps = line.guides.reduce(
    (s, g) => {
      const c = completion(g.slug);
      return { done: s.done + (c?.done ?? 0), total: s.total + (c?.total ?? g.stepIds.length) };
    },
    { done: 0, total: 0 },
  );
  const c = current && completion(current.slug);
  const doneShown = useCountUp(steps.done);
  const built = rebuiltTo(line);
  const builtCount = line.guides.filter((g) => g.rebuilt).length;
  const merge = line.guides[line.ownCount];
  const beforeMerge = currentIndex < line.ownCount;
  const doneGuides = states.filter((s) => s === "done").length;
  const behind = states.filter((s) => s === "passed").length;
  const finished = currentDone && !next;
  const plan =
    gap === undefined ? undefined : gap === 0 ? "Right on the plan" : `${Math.abs(gap)} level${Math.abs(gap) === 1 ? "" : "s"} ${gap > 0 ? "ahead of" : "behind"} the plan`;

  return (
    <header className="wow-frame panel-animate p-5 sm:p-7">
      <div className="grid items-center gap-7 md:grid-cols-[auto_minmax(0,1fr)]">
        <LevelRing level={level} />
        <div className="min-w-0">
          <p className="text-sm text-muted">{who}</p>
          <h1 className="font-display text-3xl font-bold text-bronze-400">{go ? go.title : "Overview"}</h1>
          {current && (
            <p className="mt-1 text-ink">
              {finished
                ? "You finished the route."
                : currentDone
                  ? `${current.title} is done. This is next.`
                  : `${c ? `${c.done} of ${c.total} steps done in this guide. ` : ""}${
                      beforeMerge && merge ? `Your line joins the others in ${merge.name} at level ${fmtLevel(line.joinLevel)}.` : "You are on the part every start shares."
                    }`}
            </p>
          )}
          {plan && (
            <p className="mt-1 text-sm text-muted">
              <span className={`font-semibold ${gap! < 0 ? "text-warn" : "text-bronze-300"}`}>{plan}</span>
              {spot && `, which has you at level ${fmtLevel(spot.level)} here.`}
            </p>
          )}
          {go && !finished && (
            <Link
              to={!currentDone && resumeStep ? `/guide/${go.slug}?step=${encodeURIComponent(resumeStep)}` : `/guide/${go.slug}`}
              state={currentDone ? START_AT_TOP_STATE : undefined}
              className="press mt-4 inline-flex min-h-touch items-center gap-2 rounded-sm border border-bronze-500 bg-horde-500 px-5 py-3 font-semibold text-ink hover:bg-horde-400"
            >
              {currentDone || resumeStep ? "Continue" : "Start"} <Icon name="arrowRight" className="h-4 w-4" />
            </Link>
          )}
          {next && (
            <div className="mt-5 border-l-2 pl-4 text-sm" style={{ borderColor: TRUNK_COLOR }}>
              {currentDone ? (
                <p className="text-muted">How to get there</p>
              ) : (
                <p className="text-muted">
                  After this guide: <span className="font-semibold text-bronze-400">{next.title}</span>, at level {fmtLevel(next.from)}
                </p>
              )}
              {way && <p className={`mt-0.5 text-ink first-letter:uppercase ${currentDone ? "" : "line-clamp-3"}`}>{way}</p>}
            </div>
          )}
        </div>
      </div>
      <dl className="mt-7 grid grid-cols-2 gap-x-6 gap-y-5 lg:grid-cols-4">
        <Stat label="Steps done" value={`${Math.round(doneShown)} of ${steps.total}`} sub={[`${doneGuides} guide${doneGuides === 1 ? "" : "s"} finished`, behind ? `${behind} behind you` : ""].filter(Boolean).join(", ")} />
        <Stat label="Played, by the plan" value={played < 3 ? "0 min" : fmtPlayTime(played)} sub={`of about ${fmtPlayTime(total)}`} />
        <Stat label="Left to 60" value={left < 3 ? "0 min" : fmtPlayTime(left)} sub={left < 3 ? undefined : `${fmtDays(left, 2)} at 2 h a day`} />
        <Stat label="Route rebuilt" value={built >= MAX_LEVEL ? "All of it" : `To level ${fmtLevel(built)}`} sub={`${builtCount} of ${line.guides.length} guides on this line`} />
      </dl>
    </header>
  );
}
