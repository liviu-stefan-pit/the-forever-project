import { Link } from "react-router";
import { dataOf, guideTitleOf, useGuide } from "../../data/hooks";
import type { Guide, GuideIndex, Insights } from "../../data/schema";
import { bracketOf } from "../../lib/levels";
import { START_AT_TOP_STATE } from "../../lib/guideList";
import {
  formatGuideStepCount,
  GUIDE_STEP_COUNT_TITLE,
  guideName,
  successorSlug,
} from "../../lib/nextGuide";
import { fmtPlayTime, guideMinutes } from "../../lib/timeEstimate";
import { useCurrentGuideSlug, useGuideCompletion, useRouteStyle } from "../../state/progress";
import { pickRaceStart, useActiveProfileSummary } from "../../state/profile";
import { chainFor, levelStartGuide, otherRaceStartOf } from "../../lib/startHere";
import { StatusBadge } from "../ui/ExperimentalBadge";
import { Icon } from "../ui/Icon";
import { ProgressRing } from "../ui/ProgressRing";

export function GuideHeader({
  guide,
  index,
  insights,
  done: doneProp,
  total: totalProp,
  bonusHidden,
  onJumpCurrent,
  onMarkUpToHere,
  expectedLevel,
  hideDone,
  onHideDone,
}: {
  guide: Guide;
  index: GuideIndex | undefined;
  insights: Insights | undefined;
  done?: number;
  total?: number;
  bonusHidden: number;
  onJumpCurrent: () => void;
  onMarkUpToHere?: () => void;
  /** Fractional expected level at the reader's current step (`step.sim[route].level`). */
  expectedLevel?: number;
  /** The character's "Hide completed steps" option, with its switch. Omit to leave the switch out. */
  hideDone?: boolean;
  onHideDone?: (hide: boolean) => void;
}) {
  const routeStyle = useRouteStyle();
  const completion = useGuideCompletion(guide.slug, { defer: true });
  const done = doneProp ?? completion?.done ?? 0;
  const total = totalProp ?? completion?.total ?? 0;
  const bracket = index ? bracketOf(index, guide.slug) : undefined;
  const nextSlug = successorSlug(guide, routeStyle);
  const nextLoaded = dataOf(useGuide(nextSlug));
  const nextLabel = nextSlug ? guideName(nextSlug, nextLoaded?.displayName) : undefined;
  const nextInIndex = !!nextSlug && !!index?.brackets.some((b) => b.guides.includes(nextSlug));
  const nextComplete = total > 0 && done >= total;
  const added = insights?.added[guide.slug] ?? [];
  const bonusXp = added.reduce((n, a) => n + a.xp, 0);
  const frac = total ? done / total : 0;
  const bonusCount = guide.steps.filter((s) => s.bonus).length;
  const minutes = guideMinutes(index, guide.slug, routeStyle);
  // The guide JSON carries its pack status; the index entry is the fallback for guides cached before it did.
  const entry = index?.entries?.find((e) => e.slug === guide.slug);
  const status = guide.status ?? entry?.status;
  const playtested = guide.playtested ?? entry?.playtested;
  const otherRace = useOtherRaceStart(guide.slug, index);

  return (
    <header className="panel-animate space-y-4">
      <div className="flex flex-wrap items-center gap-2 text-[11px] font-semibold uppercase tracking-[0.2em] text-bronze-500/80">
        {bracket && <span className="text-bronze-400">Levels {bracket.replace("-", "–")}</span>}
        {bracket && <span aria-hidden="true">·</span>}
        <span>{guide.subgroup}</span>
        <StatusBadge status={status} playtested={playtested} />
      </div>
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div className="min-w-0">
          <h1 className="font-display text-3xl font-bold leading-tight tracking-wide text-bronze-400 sm:text-4xl">{guide.displayName}</h1>
          <p className="mt-1.5 flex flex-wrap items-center gap-x-2 gap-y-1 text-sm text-bronze-300/70">
            <span>
              Level <span className="font-semibold text-ink">{guide.minLevel}–{guide.maxLevel}</span>
            </span>
            {expectedLevel != null && (
              <>
                <span aria-hidden="true">·</span>
                <span title="Where the route's XP estimate puts you at your current step">
                  You should be level <span className="font-semibold text-ink">{Math.floor(expectedLevel)}</span> here
                </span>
              </>
            )}
            <span aria-hidden="true" className="hidden sm:inline">·</span>
            <span className="hidden sm:inline">
              <ZoneList zones={guide.zones} />
            </span>
            <span aria-hidden="true">·</span>
            <span title={GUIDE_STEP_COUNT_TITLE}>{formatGuideStepCount(total, guide.steps.length)}</span>
            {minutes !== undefined && (
              <>
                <span aria-hidden="true">·</span>
                <span title="Rough solo play time for this guide on your route">about {fmtPlayTime(minutes)}</span>
              </>
            )}
          </p>
        </div>
        {/* Reading another race's route for reference: your progress is not counted there. */}
        <div className={`wow-frame w-full items-center gap-3 px-3 py-2 sm:w-auto ${otherRace ? "hidden" : "flex"}`}>
          <ProgressRing value={frac} size={40} stroke={4} label={`${Math.round(frac * 100)}%`} />
          <div className="flex min-w-0 flex-1 flex-wrap items-center gap-x-4 text-xs leading-tight sm:block">
            <div className="w-full font-semibold text-ink">
              {done} / {total} done
            </div>
            <button type="button" onClick={onJumpCurrent} className="inline-flex min-h-touch items-center gap-1 text-bronze-400 transition hover:text-bronze-300 sm:mt-0.5">
              Jump to current <kbd className="hidden rounded-sm border border-stroke px-1 text-[10px] text-bronze-500/80 sm:inline touch:hidden">n</kbd>
            </button>
            {onMarkUpToHere && (
              <button type="button" onClick={onMarkUpToHere} className="flex min-h-touch items-center text-left text-[11px] text-bronze-500/80 transition hover:text-ink">
                Mark everything up to here
              </button>
            )}
          </div>
        </div>
      </div>

      {otherRace && <OtherRaceNotice guideName={guide.displayName} {...otherRace} />}

      {(bonusCount > 0 || nextSlug || onHideDone) && (
        <div className="flex flex-wrap gap-2 text-xs">
          {onHideDone && (
            <button
              type="button"
              aria-pressed={!!hideDone}
              onClick={() => onHideDone(!hideDone)}
              title="Applies to every guide. Also on the Profile page."
              className="inline-flex min-h-touch items-center gap-1.5 rounded-sm border border-bronze-500/60 px-2.5 py-1 text-ink transition hover:border-bronze-400 hover:text-bronze-300 aria-pressed:border-bronze-400 aria-pressed:bg-bronze-500/25 aria-pressed:text-bronze-200"
            >
              <Icon name={hideDone ? "eyeOff" : "eye"} className="h-3.5 w-3.5" />
              Hide completed steps: {hideDone ? "on" : "off"}
            </button>
          )}
          {bonusCount > 0 && (
            <span
              className={`inline-flex items-center gap-1.5 rounded-sm border px-2.5 py-1 ${
                routeStyle === "balanced" ? "border-bronze-500/35 bg-bronze-900/30 text-bronze-300" : "border-stroke text-bronze-500/80"
              }`}
            >
              <Icon name="sparkle" className="h-3.5 w-3.5" />
              {routeStyle === "balanced"
                ? `${bonusCount} bonus step${bonusCount === 1 ? "" : "s"}${bonusXp ? ` · +${bonusXp.toLocaleString()} XP` : ""}`
                : `Speedrun: ${bonusHidden} Balanced extra${bonusHidden === 1 ? "" : "s"} hidden`}
            </span>
          )}
          {nextSlug &&
            (nextInIndex ? (
              <Link
                to={`/guide/${nextSlug}`}
                state={START_AT_TOP_STATE}
                className={`items-center gap-1.5 rounded-sm border px-2.5 py-1 transition ${nextComplete ? "inline-flex" : "hidden sm:inline-flex"} ${
                  nextComplete
                    ? "border-bronze-400 bg-bronze-500/25 font-semibold text-bronze-200 hover:border-bronze-300 hover:bg-bronze-500/35"
                    : "border-bronze-500/60 text-ink hover:border-bronze-400 hover:text-bronze-300"
                }`}
              >
                Next guide: {nextLabel} <Icon name="arrowRight" className="h-3.5 w-3.5" />
              </Link>
            ) : (
              <span className="inline-flex items-center gap-1.5 rounded-sm border border-dashed border-stroke px-2.5 py-1 text-bronze-500/80" title="Not in the current data build">
                Next: {nextLabel} (not built yet)
              </span>
            ))}
        </div>
      )}
    </header>
  );
}

/** Long guides (e.g. 40–60 with 70+ zones) list the first few zones and fold the rest. */
export const ZONE_LIST_MAX = 6;

export function ZoneList({ zones }: { zones: readonly string[] }) {
  const unique = [...new Set(zones)];
  if (unique.length <= ZONE_LIST_MAX) return <span className="min-w-0 break-words">{unique.join(", ")}</span>;
  const rest = unique.length - ZONE_LIST_MAX;
  return (
    <span className="min-w-0 break-words" title={unique.join(", ")}>
      {unique.slice(0, ZONE_LIST_MAX).join(", ")} <span className="text-bronze-500/80">+{rest} more</span>
    </span>
  );
}

/**
 * This guide is another race's level 1 start zone, not the active character's: its
 * steps are race-filtered away, so the reader would otherwise look empty for no stated reason.
 */
function useOtherRaceStart(slug: string, index: GuideIndex | undefined) {
  const profile = useActiveProfileSummary();
  const cursorGuide = useCurrentGuideSlug();
  const routeStyle = useRouteStyle();
  if (!index || !profile?.race) return undefined;
  const mine = pickRaceStart(index, profile.race);
  const owner = otherRaceStartOf(index, slug, mine);
  if (!mine || !owner) return undefined;
  const myChain = [...chainFor(mine.firstGuide, "balanced"), ...chainFor(mine.firstGuide, "speedrun")];
  const mySlug =
    cursorGuide && myChain.includes(cursorGuide) ? cursorGuide : levelStartGuide(index, mine.firstGuide, profile.level, routeStyle);
  return { ownerRaces: owner.race.join(" / "), myRace: profile.race, mySlug, myGuide: guideTitleOf(index, mySlug) };
}

function OtherRaceNotice({ guideName: name, ownerRaces, myRace, mySlug, myGuide }: { guideName: string; ownerRaces: string; myRace: string; mySlug: string; myGuide: string }) {
  return (
    <div role="note" data-testid="other-race-notice" className="flex flex-wrap items-center gap-x-3 gap-y-2 rounded-sm border border-bronze-500/40 bg-bronze-900/30 px-3 py-2.5 text-sm text-bronze-200">
      <Icon name="flag" className="h-4 w-4 shrink-0 text-bronze-400" />
      <span className="min-w-0 flex-1">
        {name} is the {ownerRaces} starting route. Your {myRace} does not run it, so it is shown as {ownerRaces} would play it,
        for reference.
      </span>
      <Link to={`/guide/${mySlug}`} className="inline-flex items-center gap-1.5 rounded-sm border border-bronze-500/60 px-2.5 py-1 text-xs text-ink hover:border-bronze-400 hover:text-bronze-300">
        Go to your guide: {myGuide} <Icon name="arrowRight" className="h-3.5 w-3.5" />
      </Link>
    </div>
  );
}
