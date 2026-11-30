/** The guide picked on the map: how you get in, what it takes, and where it leads. */
import { Link } from "react-router";
import { dataOf, useGuide } from "../../data/hooks";
import { arrivalFor, arrivalsOf, type OverviewLine, type OverviewRoute } from "../../lib/routeOverview";
import { fmtPlayTime } from "../../lib/timeEstimate";
import { StatusBadge } from "../ui/ExperimentalBadge";
import { Icon } from "../ui/Icon";
import { Skeleton } from "../ui/States";
import type { Completion } from "./hooks";
import { fmtLevel, fmtSpan, lineColor } from "./theme";

const MAX_ZONES = 7;

export function StationPanel({
  route,
  line,
  slug,
  resume,
  completion,
  onSelect,
  onLine,
}: {
  route: OverviewRoute;
  line: OverviewLine;
  slug: string;
  /** Step to resume at, when this is the guide being played. */
  resume?: string;
  completion: Completion | undefined;
  onSelect: (slug: string) => void;
  /** Look at a way in from another start. */
  onLine: (id: string) => void;
}) {
  const res = useGuide(slug);
  const guide = dataOf(res);
  const home = line.guides.some((g) => g.slug === slug) ? line : route.lines.find((l) => l.guides.some((g) => g.slug === slug));
  const i = home?.guides.findIndex((g) => g.slug === slug) ?? -1;
  if (!home || i < 0) return null;
  const g = home.guides[i]!;
  const prev = home.guides[i - 1];
  const next = home.guides[i + 1];
  const arrivals = guide ? arrivalsOf(guide.steps) : [];
  const arrival = arrivalFor(arrivals, home.id);
  const waysIn = route.lines.filter((l) => arrivals.some((a) => a.starts.includes(l.id)));
  const zones = [...new Set(guide?.sections.map((s) => s.zone) ?? [])].filter((z) => z && z !== "Unknown");
  const linkButton = "text-left font-semibold text-bronze-400 hover:text-bronze-300";

  return (
    <section className="border-t border-stroke/60 p-5" aria-labelledby="station-title">
      <div key={`${home.id}/${slug}`} className="panel-animate grid gap-6 lg:grid-cols-[minmax(0,2fr)_minmax(0,5fr)]">
        <div className="space-y-4">
          <div>
            <h3 id="station-title" className="font-display text-xl font-bold text-bronze-400">
              {g.title}
            </h3>
            <p className="mt-1 text-sm text-muted">
              Levels {fmtSpan(g)} · about {fmtPlayTime(g.minutes)}
              {completion && ` · ${completion.done}/${completion.total} steps done`}
            </p>
            <div className="mt-2 flex flex-wrap items-center gap-2">
              <StatusBadge status={g.tested ? "play-tested" : "experimental"} />
              {!g.rebuilt && <span className="text-xs text-warn">Old steps, not rebuilt yet</span>}
            </div>
          </div>
          <Link
            to={resume ? `/guide/${slug}?step=${encodeURIComponent(resume)}` : `/guide/${slug}`}
            className="press inline-flex min-h-touch items-center gap-2 rounded-sm border border-bronze-500 px-4 py-2 text-sm font-semibold text-ink hover:bg-bronze-900/50"
          >
            {resume ? "Resume this guide" : "Open guide"} <Icon name="arrowRight" className="h-4 w-4" />
          </Link>
          <dl className="space-y-2 text-sm">
            {prev && (
              <div>
                <dt className="text-xs text-muted">Comes after</dt>
                <dd>
                  <button type="button" className={linkButton} onClick={() => onSelect(prev.slug)}>
                    {prev.title}
                  </button>
                  <span className="text-muted">, which ends at level {fmtLevel(prev.to)}</span>
                </dd>
              </div>
            )}
            <div>
              <dt className="text-xs text-muted">Continues to</dt>
              <dd>
                {next ? (
                  <button type="button" className={linkButton} onClick={() => onSelect(next.slug)}>
                    {next.title}
                  </button>
                ) : (
                  "Nothing: this is the end of the route."
                )}
              </dd>
            </div>
            {zones.length > 0 && (
              <div>
                <dt className="text-xs text-muted">Zones, in the order you first visit them</dt>
                <dd className="text-ink">
                  {zones.slice(0, MAX_ZONES).join(" → ")}
                  {zones.length > MAX_ZONES && <span className="text-muted"> and {zones.length - MAX_ZONES} more</span>}
                </dd>
              </div>
            )}
          </dl>
        </div>

        <div className="min-w-0">
          {waysIn.length > 0 && (
            <div className="mb-4 flex flex-wrap items-center gap-2" role="group" aria-label="Way in">
              <span className="text-sm text-muted">Coming from</span>
              {waysIn.map((l) => (
                <button
                  key={l.id}
                  type="button"
                  aria-pressed={l.id === home.id}
                  onClick={() => onLine(l.id)}
                  className={`inline-flex min-h-touch items-center gap-2 rounded-sm border px-3 text-sm ${l.id === home.id ? "border-bronze-500 bg-bronze-900/50 font-semibold text-ink" : "border-stroke text-muted hover:text-ink"}`}
                >
                  <span className="h-2.5 w-2.5 rotate-45" style={{ background: lineColor(l.id) }} />
                  {l.label}
                </button>
              ))}
            </div>
          )}
          {res.status === "loading" ? (
            <Skeleton className="h-32 w-full" />
          ) : res.status === "error" ? (
            <p className="text-sm text-muted">
              Could not load this guide.{" "}
              <button type="button" className="font-semibold text-bronze-400 underline" onClick={res.retry}>
                Retry
              </button>
            </p>
          ) : arrival ? (
            <dl className="grid gap-x-6 gap-y-4 text-sm leading-relaxed sm:grid-cols-2">
              {arrival.lines.map((l, n) => (
                <div key={n} className={l.label ? "" : "sm:col-span-2"}>
                  {l.label ? <dt className="font-semibold text-bronze-400">{l.label}</dt> : <dt className="sr-only">Also</dt>}
                  <dd className={`first-letter:uppercase ${l.label ? "text-ink" : "text-muted"}`}>{l.text}</dd>
                </div>
              ))}
            </dl>
          ) : (
            <p className="text-sm text-muted">
              {prev ? "This guide has no arrival step yet, so the way here from the guide before it is not written down." : "This is a starting zone: you begin here at level 1."}
            </p>
          )}
        </div>
      </div>
    </section>
  );
}
