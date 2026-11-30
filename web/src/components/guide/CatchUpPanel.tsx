import { useMemo, useState } from "react";
import type { Step } from "../../data/schema";
import { dataOf, useGuideIndex, useQuestSteps } from "../../data/hooks";
import { catchUpPlan, catchUpPlanFor, routeQuestIds } from "../../lib/catchUp";
import { chainFor } from "../../lib/startHere";
import { useEngine, useProgressActions, useProgressRevision } from "../../state/progress";
import { pickRaceStart, useProfileApi } from "../../state/profile";
import type { QuestLookup } from "../../state/questAvailability";
import { showToast } from "../ui/Toast";

const dismissKey = (profileId: string) => `hgw:catchup:${profileId}`;

function readDismissed(key: string): number | undefined {
  try {
    const v = Number(localStorage.getItem(key));
    return Number.isFinite(v) && v > 0 ? v : undefined;
  } catch {
    return undefined;
  }
}

function writeDismissed(key: string, level: number | null): void {
  try {
    if (level == null) localStorage.removeItem(key);
    else localStorage.setItem(key, String(level));
  } catch {
    /* private mode: the question just comes back next visit */
  }
}

const plural = (n: number, one: string, many = `${one}s`) => `${n} ${n === 1 ? one : many}`;

/**
 * Catch-up for a character above the route: one question (skip the grey quests?) that acts on the
 * character's whole route, from whichever guide it is asked in. Once
 * answered, a summary of what the game says is done and what was skipped, with one way back.
 */
export function CatchUpPanel({
  slug,
  steps,
  visibleSteps,
  quests,
}: {
  slug: string;
  /** Every step of the open guide (all routes), for the "in this guide" counts. */
  steps: readonly Step[];
  /** The steps the reader shows, for moving the cursor. */
  visibleSteps: readonly Step[];
  quests: QuestLookup | undefined;
}) {
  const engine = useEngine();
  const progress = useProgressActions();
  const active = useProfileApi().active;
  const revision = useProgressRevision();
  const index = dataOf(useGuideIndex());
  const questSteps = dataOf(useQuestSteps());
  const [dismissTick, setDismissTick] = useState(0);

  const routeIds = useMemo(() => {
    if (!index?.entries || !questSteps || !active) return undefined;
    const start = pickRaceStart(index, active.race, active.options.start);
    if (!start) return undefined;
    const chain = [...chainFor(start.firstGuide, "balanced")];
    return routeQuestIds(chain, index.entries, questSteps);
  }, [index, questSteps, active?.race, active?.options.start]); // eslint-disable-line react-hooks/exhaustive-deps

  const plans = useMemo(() => {
    if (!active?.level) return undefined;
    const p = engine?.progressProfile() ?? active;
    return {
      here: catchUpPlan(steps, p, quests),
      route: catchUpPlanFor(routeIds ?? [], p, quests),
    };
    // revision: recount after every skip, tick and sync
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [steps, quests, routeIds, active?.id, active?.level, revision]);

  if (!engine || !active?.level || !plans || !routeIds) return null;
  const { here, route } = plans;
  const routeGrey = new Set(route.grey);
  const greyHere = here.grey.filter((id) => routeGrey.has(id)).length;
  const level = Math.floor(active.level);
  const key = dismissKey(active.id);
  void dismissTick;
  const dismissedAt = readDismissed(key);
  // With grey quests hidden there is nothing to ask: they are already off the page.
  const greyHidden = active.options.hideGrey !== false;
  const asking = !greyHidden && route.grey.length > 0 && !(dismissedAt !== undefined && dismissedAt >= level);

  const grey = route.grey;
  const skipGrey = () => {
    engine.setQuestsSkipped(grey, true);
    // The cursor may now sit on a finished card: move it to the first one left.
    const cur = progress.current;
    if (!cur || cur.guide === slug) {
      const curDone = !cur || progress.isDone(cur.step, quests);
      const next = curDone ? visibleSteps.find((s) => !progress.isDone(s.id, quests)) : undefined;
      if (next) progress.setCurrent({ guide: slug, step: next.id });
    }
    showToast(`Skipped ${plural(grey.length, "grey quest")} on your route`, () => engine.setQuestsSkipped(grey, false));
  };

  if (asking) {
    return (
      <section data-testid="catch-up" aria-label="Catch up" className="wow-frame space-y-3 border-bronze-500/70 bg-gradient-to-br from-[#2a1d16] to-frame px-4 py-3.5">
        <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-bronze-400">Catch up your level {level} character</p>
        <p className="text-[15px] leading-6 text-ink">
          {route.done.length + route.inLog.length > 0 && (
            <>
              Your game shows <strong className="font-semibold text-done">{route.done.length} done</strong>
              {route.inLog.length > 0 && (
                <>
                  {" "}
                  and <strong className="font-semibold text-bronze-300">{route.inLog.length} in your quest log</strong>
                </>
              )}
              .{" "}
            </>
          )}
          <strong className="font-semibold">{plural(grey.length, "quest")}</strong> on your route {grey.length === 1 ? "is" : "are"}{" "}
          <span className="text-qd-grey">grey</span> for you and pay little XP
          {greyHere > 0 ? `, ${greyHere} of them in this guide` : ""}.
        </p>
        <p className="text-sm text-muted">
          This covers every guide on your route. Quests in your log, class quests and quests that open a chain are kept.
        </p>
        <div className="flex flex-wrap gap-2">
          <button
            type="button"
            onClick={skipGrey}
            className="inline-flex min-h-touch items-center rounded-sm border border-bronze-400 bg-bronze-500 px-4 text-sm font-semibold text-canvas transition hover:bg-bronze-400"
          >
            Skip all {grey.length} grey quests
          </button>
          <button
            type="button"
            onClick={() => {
              writeDismissed(key, level);
              setDismissTick((n) => n + 1);
              showToast("Keeping every quest. Tap a quest name to skip one.", () => {
                writeDismissed(key, null);
                setDismissTick((n) => n + 1);
              });
            }}
            className="inline-flex min-h-touch items-center rounded-sm border border-stroke px-4 text-sm font-semibold text-muted transition hover:border-bronze-400 hover:text-ink"
          >
            Keep everything
          </button>
        </div>
      </section>
    );
  }

  // Every quest the character skipped, wherever it was skipped from (catch-up or one at a time).
  const allSkipped = Object.entries(engine.progressProfile().quests)
    .filter(([, v]) => v === "skipped")
    .map(([k]) => Number(k));
  // The offer stays reachable after "Bring all back" or "Keep everything".
  if (!allSkipped.length && (greyHidden || !grey.length)) return null;
  return (
    <div data-testid="catch-up-summary" className="flex flex-wrap items-center justify-between gap-x-4 gap-y-1.5 rounded-sm border border-ash-500/50 bg-ash-900/50 px-3.5 py-2 text-sm text-muted">
      <span>
        Catch-up on your route:{" "}
        {route.done.length > 0 && (
          <>
            <strong className="font-semibold text-done">{route.done.length} done</strong> ·{" "}
          </>
        )}
        <strong className="font-semibold text-ink">{allSkipped.length} skipped</strong>
        {route.inLog.length > 0 && (
          <>
            {" "}
            · <strong className="font-semibold text-bronze-300">{route.inLog.length} in your log</strong>
          </>
        )}
        {here.skipped.length > 0 && <span className="text-bronze-500/80"> ({here.skipped.length} skipped in this guide)</span>}
      </span>
      <div className="flex flex-wrap gap-x-4">
        {grey.length > 0 && !greyHidden && (
          <button type="button" onClick={skipGrey} className="min-h-touch font-semibold text-bronze-400 hover:text-bronze-300">
            Skip {plural(grey.length, "grey quest")}
          </button>
        )}
        {allSkipped.length > 0 && (
          <button
            type="button"
            onClick={() => {
              engine.setQuestsSkipped(allSkipped, false);
              writeDismissed(key, level);
              setDismissTick((n) => n + 1);
              showToast(`${plural(allSkipped.length, "skipped quest")} back on your route`, () => engine.setQuestsSkipped(allSkipped, true));
            }}
            className="min-h-touch font-semibold text-bronze-400 hover:text-bronze-300"
          >
            Bring all back
          </button>
        )}
      </div>
    </div>
  );
}
