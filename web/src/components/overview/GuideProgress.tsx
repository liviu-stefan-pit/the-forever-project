/** Every guide on the line with the steps done, and how the starts compare. Also the table view of the charts. */
import { Link } from "react-router";
import type { GuideState, OverviewLine, OverviewRoute } from "../../lib/routeOverview";
import { fmtPlayTime } from "../../lib/timeEstimate";
import { Icon } from "../ui/Icon";
import { useSeen, type Completion } from "./hooks";
import { DONE, TRUNK_COLOR, fmtLevel, fmtSpan, lineColor } from "./theme";

const STATE_TEXT: Record<GuideState, string> = { done: "Done", passed: "Behind you", current: "You are here", next: "Up next", ahead: "" };

export function GuideProgress({ line, states, completion }: { line: OverviewLine; states: readonly GuideState[]; completion: (slug: string) => Completion | undefined }) {
  const [ref, seen] = useSeen<HTMLHeadingElement>();
  return (
    <section className="wow-frame p-5" aria-labelledby="progress">
      <h2 id="progress" ref={ref} className="font-display text-lg font-bold text-bronze-400">
        Guide by guide
      </h2>
      <p className="mb-3 mt-0.5 text-sm text-muted">Steps done in every guide from {line.label} to 60.</p>
      <ol>
        {line.guides.map((g, i) => {
          const c = completion(g.slug);
          const st = states[i]!;
          const share = c ? c.done / c.total : 0;
          const color = i < line.ownCount ? lineColor(line.id) : TRUNK_COLOR;
          return (
            <li key={g.slug} className="border-t border-bronze-900 first:border-t-0">
              <Link
                to={`/guide/${g.slug}`}
                className={`grid grid-cols-[2.8rem_minmax(0,1fr)_auto] items-center gap-x-3 gap-y-1 px-1 py-2 text-sm hover:bg-canvas/50 md:grid-cols-[3rem_minmax(0,3fr)_minmax(0,3fr)_4.5rem_3.5rem_6.5rem] ${st === "current" ? "bg-bronze-900/40" : ""}`}
              >
                <span className="tabular-nums text-muted">{fmtSpan(g)}</span>
                <span className="min-w-0">
                  <span className={`block truncate ${st === "current" ? "font-bold text-bronze-300" : "text-ink"}`}>{g.title}</span>
                  {!g.rebuilt && <span className="block text-xs text-warn">Not rebuilt yet</span>}
                </span>
                <span className="order-last col-span-3 h-2 overflow-hidden rounded-full bg-canvas md:order-none md:col-span-1" aria-hidden="true">
                  {seen && share > 0 && (
                    <span
                      className="ov-grow-x block h-full rounded-full"
                      style={{ width: `${share * 100}%`, background: st === "done" ? DONE : color, animationDelay: `${i * 35}ms` }}
                    />
                  )}
                </span>
                <span className="text-right tabular-nums text-muted">{c ? `${c.done}/${c.total}` : ""}</span>
                <span className="hidden text-right tabular-nums text-muted md:block">{fmtPlayTime(g.minutes)}</span>
                <span className="hidden items-center justify-end gap-1 text-xs text-bronze-400 md:flex">
                  {st === "done" && <Icon name="check" className="h-3.5 w-3.5 text-done" />}
                  {STATE_TEXT[st]}
                </span>
              </Link>
            </li>
          );
        })}
      </ol>
    </section>
  );
}

/** Time to the place where the lines join, per start: the only part of the route that differs between them. */
export function StartCompare({ route, line, onLine }: { route: OverviewRoute; line: OverviewLine; onLine: (id: string) => void }) {
  const [ref, seen] = useSeen<HTMLUListElement>();
  const max = Math.max(1, ...route.lines.map((l) => l.joinMinutes));
  const merge = route.lines[0]?.guides.find((g) => g.slug === route.mergeSlug)?.name;
  return (
    <section className="wow-frame p-5" aria-labelledby="starts">
      <h2 id="starts" className="font-display text-lg font-bold text-bronze-400">
        Before the lines join
      </h2>
      <p className="mb-4 mt-0.5 text-sm text-muted">Time from level 1 to {merge ?? "the shared part"}, per start. From there everyone plays the same guides.</p>
      <ul ref={ref} className="grid gap-x-8 gap-y-5 md:grid-cols-2">
        {route.lines.map((l, i) => {
          const own = l.guides.slice(0, l.ownCount);
          return (
            <li key={l.id}>
              <button type="button" aria-pressed={l.id === line.id} onClick={() => onLine(l.id)} className="block w-full text-left hover:brightness-125">
                <span className="flex flex-wrap items-baseline justify-between gap-x-3 text-sm">
                  <span className={l.id === line.id ? "font-bold text-bronze-300" : "text-ink"}>{own.map((g) => g.name).join(" → ")}</span>
                  <span className="text-muted">
                    {fmtPlayTime(l.joinMinutes)} to level {fmtLevel(l.joinLevel)}
                  </span>
                </span>
                <span className="mt-1.5 flex h-3 gap-0.5" aria-hidden="true">
                  {seen &&
                    own.map((g, n) => (
                      <span
                        key={g.slug}
                        className="ov-grow-x block h-full last:rounded-r"
                        style={{ width: `${(g.minutes / max) * 100}%`, background: lineColor(l.id), animationDelay: `${i * 90 + n * 200}ms` }}
                      />
                    ))}
                </span>
              </button>
            </li>
          );
        })}
      </ul>
    </section>
  );
}
