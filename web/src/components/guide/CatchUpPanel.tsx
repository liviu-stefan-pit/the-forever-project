import { useMemo, useState } from "react";
import type { Step } from "../../data/schema";
import { catchUpPlan } from "../../lib/catchUp";
import { useEngine, useProgressActions, useProgressRevision } from "../../state/progress";
import { useProfileApi } from "../../state/profile";
import type { QuestLookup } from "../../state/questAvailability";
import { showToast } from "../ui/Toast";

const dismissKey = (profileId: string, slug: string) => `hgw:catchup:${profileId}:${slug}`;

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

/**
 * Catch-up for a character above the guide: one question (skip the grey quests?) and, once
 * answered, a summary of what the game says is done and what was skipped.
 */
export function CatchUpPanel({ slug, steps, quests }: { slug: string; steps: readonly Step[]; quests: QuestLookup | undefined }) {
  const engine = useEngine();
  const progress = useProgressActions();
  const active = useProfileApi().active;
  const revision = useProgressRevision();
  const [dismissTick, setDismissTick] = useState(0);
  const plan = useMemo(
    () => (active?.level ? catchUpPlan(steps, engine?.progressProfile() ?? active, quests) : undefined),
    // revision: recount after every skip, tick and sync
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [steps, quests, active?.id, active?.level, revision],
  );
  if (!engine || !active?.level || !plan) return null;
  const level = Math.floor(active.level);
  const key = dismissKey(active.id, slug);
  void dismissTick;
  const dismissedAt = readDismissed(key);
  const asking = plan.grey.length > 0 && !(dismissedAt !== undefined && dismissedAt >= level);

  if (asking) {
    const grey = plan.grey;
    return (
      <section data-testid="catch-up" aria-label="Catch up" className="wow-frame space-y-3 border-bronze-500/70 bg-gradient-to-br from-[#2a1d16] to-frame px-4 py-3.5">
        <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-bronze-400">Your character is ahead of this guide</p>
        <p className="text-[15px] leading-6 text-ink">
          You are level {level}.
          {plan.done.length + plan.inLog.length > 0 && (
            <>
              {" "}
              Your game shows <strong className="font-semibold text-done">{plan.done.length} done</strong>
              {plan.inLog.length > 0 && (
                <>
                  {" "}
                  and <strong className="font-semibold text-bronze-300">{plan.inLog.length} in your quest log</strong>
                </>
              )}
              .
            </>
          )}{" "}
          <strong className="font-semibold">{grey.length} quest{grey.length === 1 ? "" : "s"}</strong> left here {grey.length === 1 ? "is" : "are"}{" "}
          <span className="text-qd-grey">grey</span> for you and pay little XP.
        </p>
        <p className="text-sm text-muted">Quests in your log, class quests and quests that open a chain are kept.</p>
        <div className="flex flex-wrap gap-2">
          <button
            type="button"
            onClick={() => {
              engine.setQuestsSkipped(grey, true);
              // The cursor may now sit on a finished card: move it to the first one left.
              const cur = progress.current;
              if (!cur || cur.guide === slug) {
                const curDone = !cur || progress.isDone(cur.step, quests);
                const next = curDone ? steps.find((s) => !progress.isDone(s.id, quests)) : undefined;
                if (next) progress.setCurrent({ guide: slug, step: next.id });
              }
              showToast(`Skipped ${grey.length} grey quest${grey.length === 1 ? "" : "s"}`, () => engine.setQuestsSkipped(grey, false));
            }}
            className="inline-flex min-h-touch items-center rounded-sm border border-bronze-400 bg-bronze-500 px-4 text-sm font-semibold text-canvas transition hover:bg-bronze-400"
          >
            Skip the grey quests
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

  if (!plan.skipped.length) return null;
  const skipped = plan.skipped;
  return (
    <div data-testid="catch-up-summary" className="flex flex-wrap items-center justify-between gap-x-4 gap-y-1.5 rounded-sm border border-ash-500/50 bg-ash-900/50 px-3.5 py-2 text-sm text-muted">
      <span>
        Catch-up for your level {level} character:{" "}
        {plan.done.length > 0 && (
          <>
            <strong className="font-semibold text-done">{plan.done.length} done</strong> ·{" "}
          </>
        )}
        <strong className="font-semibold text-ink">{skipped.length} skipped</strong>
        {plan.inLog.length > 0 && (
          <>
            {" "}
            · <strong className="font-semibold text-bronze-300">{plan.inLog.length} in your log</strong>
          </>
        )}
      </span>
      <button
        type="button"
        onClick={() => {
          engine.setQuestsSkipped(skipped, false);
          writeDismissed(key, level);
          setDismissTick((n) => n + 1);
          showToast(`${skipped.length} skipped quest${skipped.length === 1 ? " is" : "s are"} back`, () => engine.setQuestsSkipped(skipped, true));
        }}
        className="min-h-touch font-semibold text-bronze-400 hover:text-bronze-300"
      >
        Bring all back
      </button>
    </div>
  );
}
