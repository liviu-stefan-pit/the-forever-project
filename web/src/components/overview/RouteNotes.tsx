/** Build notes that apply to the route, one line per message, folded. */
import { Link } from "react-router";
import { dataOf, useGuideTitle, useInsights, useQuests } from "../../data/hooks";
import { groupOverviewNotes, overviewIssues } from "../../lib/overview";
import { Icon } from "../ui/Icon";

const CHIP = "inline-flex min-h-touch items-center rounded-sm border border-stroke px-2 text-xs font-semibold text-bronze-400 hover:border-bronze-500 hover:text-bronze-300";

export function RouteNotes() {
  const res = useInsights();
  const quests = dataOf(useQuests());
  const guideTitle = useGuideTitle();
  const notes = groupOverviewNotes(overviewIssues(dataOf(res)));
  if (!notes.length) return null;
  return (
    <section className="wow-frame p-5" aria-labelledby="route-notes">
      <h2 id="route-notes" className="font-display text-lg font-bold text-bronze-400">
        Route notes
      </h2>
      <p className="mb-2 mt-0.5 text-sm text-muted">Worth knowing before you play a guide.</p>
      {notes.map((note) => (
        <details key={note.msg} className="group border-t border-bronze-900">
          <summary className="flex min-h-touch cursor-pointer list-none items-center gap-2.5 py-2 text-sm text-ink hover:text-bronze-300 [&::-webkit-details-marker]:hidden">
            <Icon name={note.severity === "warn" ? "alert" : "info"} className={`h-4 w-4 shrink-0 ${note.severity === "warn" ? "text-rt-warn" : "text-bronze-400"}`} />
            <span className="min-w-0 flex-1">{note.msg}</span>
            <Icon name="chevronDown" className="h-4 w-4 shrink-0 text-bronze-500 transition-transform group-open:rotate-180" />
          </summary>
          <ul className="flex flex-wrap gap-1.5 pb-3 pl-6">
            {note.questIds.map((id) => (
              <li key={id}>
                <Link to={`/quest/${id}`} className={CHIP}>
                  {quests?.get(id)?.name ?? note.questNames[id] ?? `Quest ${id}`}
                </Link>
              </li>
            ))}
            {note.questIds.length === 0 &&
              note.guides.map((g) => (
                <li key={g.slug}>
                  <Link to={g.firstStep ? `/guide/${g.slug}?step=${encodeURIComponent(g.firstStep)}` : `/guide/${g.slug}`} className={CHIP}>
                    {guideTitle(g.slug)}
                    {g.count > 0 && (
                      <span className="ml-1 font-normal text-muted">
                        · {g.count} step{g.count === 1 ? "" : "s"}
                      </span>
                    )}
                  </Link>
                </li>
              ))}
          </ul>
        </details>
      ))}
    </section>
  );
}
