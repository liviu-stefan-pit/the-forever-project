/** `/overview` — where you are on the route, how the starts join, where each guide leads, and how long it takes. */
import { useMemo, useState } from "react";
import { useSearchParams } from "react-router";
import "../components/overview/overview.css";
import { LevelCurve, PaceChart } from "../components/overview/Charts";
import { GuideProgress, StartCompare } from "../components/overview/GuideProgress";
import { Hero } from "../components/overview/Hero";
import { useRouteCompletion } from "../components/overview/hooks";
import { RouteMap } from "../components/overview/RouteMap";
import { RouteNotes } from "../components/overview/RouteNotes";
import { StationPanel } from "../components/overview/StationPanel";
import { lineColor } from "../components/overview/theme";
import { ErrorState, Skeleton } from "../components/ui/States";
import { useGuideIndex } from "../data/hooks";
import type { GuideIndex } from "../data/schema";
import { overviewZoneMatch } from "../lib/overview";
import { buildOverview, fractionInGuide, guideStates, lineForPlayer, planAt, planGap, type OverviewGuide } from "../lib/routeOverview";
import { pickRaceStart, useActiveProfileSummary } from "../state/profile";
import { useRoutePosition } from "../state/position";
import { useRouteStyle } from "../state/progress";

export function OverviewPage() {
  const res = useGuideIndex();
  if (res.status === "error") {
    return (
      <div className="mx-auto max-w-3xl px-3 py-7 sm:px-6">
        <ErrorState title="Could not load the route" error={res.error} retry={res.retry} />
      </div>
    );
  }
  if (res.status === "loading") {
    return (
      <div className="mx-auto max-w-6xl space-y-6 px-3 py-7 sm:px-6">
        <Skeleton className="h-64 w-full" />
        <Skeleton className="h-96 w-full" />
      </div>
    );
  }
  return <Overview index={res.data} />;
}

function Overview({ index }: { index: GuideIndex }) {
  const style = useRouteStyle();
  const pos = useRoutePosition();
  const profile = useActiveProfileSummary();
  const [params, setParams] = useSearchParams();
  const zone = params.get("zone") ?? "";
  const route = useMemo(() => buildOverview(index, style), [index, style]);
  const all = useMemo(() => [...new Map(route.lines.flatMap((l) => l.guides).map((g) => [g.slug, g])).values()], [route]);
  const completion = useRouteCompletion(all);
  // Looking at another start changes the page, not the character.
  const [viewed, setViewed] = useState<string>();
  const [picked, setPicked] = useState<string>();

  const start = pickRaceStart(index, profile?.race, profile?.start)?.firstGuide;
  const mine = lineForPlayer(route, start, pos.guideSlug);
  const line = route.lines.find((l) => l.id === viewed) ?? mine;
  if (!mine || !line) return null;

  const share = (slug: string) => {
    const c = completion(slug);
    return c ? c.done / c.total : undefined;
  };
  // A cursor in a guide off the route (dungeons): stand at the character's level instead.
  const cursorAt = mine.guides.findIndex((g) => g.slug === pos.guideSlug);
  const byLevel = mine.guides.findIndex((g) => pos.level < g.to);
  const currentIndex = cursorAt >= 0 ? cursorAt : byLevel >= 0 ? byLevel : mine.guides.length - 1;
  const current = mine.guides[currentIndex]!;
  const currentDone = share(current.slug) === 1;
  // No reading position yet (a fresh import): where the plan has this level, if the ticks are not further on.
  const byLevelShare = Math.min(1, Math.max(0, ((profile?.level ?? 1) - current.from) / Math.max(0.01, current.to - current.from)));
  const ticked = fractionInGuide(pos.guide, pos.stepId, share(current.slug));
  const fraction = cursorAt >= 0 && pos.stepId ? ticked : Math.max(byLevelShare, cursorAt >= 0 ? ticked : 0);
  const spot = planAt(mine, currentIndex, fraction);
  const level = profile?.level ?? spot?.level ?? 1;
  const resumeStep = cursorAt >= 0 ? pos.stepId : undefined;

  const isOwnLine = line.id === mine.id;
  const states = guideStates(line, isOwnLine ? currentIndex : -2, isOwnLine && currentDone, share);
  const selected = picked ?? current.slug;
  const matches = (g: OverviewGuide) => overviewZoneMatch(g.slug, [g.title], zone);
  /** Look at a line. Keeps the open guide when that line has it, else opens its first one. */
  const view = (id: string) => {
    setViewed(id);
    const l = route.lines.find((x) => x.id === id);
    if (l && !l.guides.some((g) => g.slug === selected)) setPicked(l.guides[0]!.slug);
  };
  const select = (slug: string) => {
    setPicked(slug);
    const owner = line.guides.some((g) => g.slug === slug) ? undefined : route.lines.find((l) => l.guides.some((g) => g.slug === slug));
    if (owner) setViewed(owner.id);
  };

  return (
    <div className="mx-auto max-w-6xl space-y-6 px-3 py-7 sm:px-6">
      <Hero
        who={profile ? [profile.name, profile.race, profile.cls].filter(Boolean).join(" · ") : `No character yet. Showing the line from ${mine.label}`}
        line={mine}
        level={level}
        spot={spot}
        gap={planGap(profile?.level, spot?.level)}
        currentIndex={currentIndex}
        currentDone={currentDone}
        resumeStep={resumeStep}
        completion={completion}
        states={isOwnLine ? states : guideStates(mine, currentIndex, currentDone, share)}
      />

      <div className="flex flex-wrap items-center gap-2" role="group" aria-label="Starting zone to look at">
        <span className="mr-1 text-sm text-muted">Show the route from</span>
        {route.lines.map((l) => (
          <button
            key={l.id}
            type="button"
            aria-pressed={l.id === line.id}
            onClick={() => view(l.id)}
            className={`press inline-flex min-h-touch items-center gap-2 rounded-sm border px-3 text-sm ${l.id === line.id ? "border-bronze-500 bg-bronze-900/60 font-semibold text-ink" : "border-stroke text-muted hover:border-bronze-500 hover:text-ink"}`}
          >
            <span className="h-2.5 w-2.5 rotate-45" style={{ background: lineColor(l.id) }} />
            {l.label}
            {l.id === mine.id && profile && <span className="text-xs font-normal text-bronze-400">yours</span>}
          </button>
        ))}
        {zone && (
          <button type="button" onClick={() => setParams({})} className="min-h-touch px-2 text-sm font-semibold text-bronze-400 hover:text-bronze-300">
            Showing {zone} only. Show all
          </button>
        )}
      </div>

      <section className="wow-frame overflow-hidden" aria-labelledby="route-map">
        <div className="px-5 pt-5">
          <h2 id="route-map" className="font-display text-lg font-bold text-bronze-400">
            Route map
          </h2>
          <p className="mt-0.5 text-sm text-muted">Pick a guide to see how you get there and where it leads.</p>
        </div>
        <RouteMap
          route={route}
          line={line}
          states={states}
          currentIndex={isOwnLine ? currentIndex : -1}
          fraction={fraction}
          isOwnLine={isOwnLine}
          selected={selected}
          onSelect={select}
          matches={matches}
          completion={completion}
        />
        <StationPanel
          route={route}
          line={line}
          slug={selected}
          resume={selected === current.slug && !currentDone ? resumeStep : undefined}
          completion={completion(selected)}
          onSelect={select}
          onLine={view}
        />
      </section>

      <div className="grid gap-6 lg:grid-cols-2">
        <LevelCurve line={line} spot={isOwnLine ? spot : undefined} level={level} />
        <PaceChart line={line} selected={selected} onSelect={select} />
      </div>
      <StartCompare route={route} line={line} onLine={view} />
      <GuideProgress line={line} states={states} completion={completion} />
      <RouteNotes />
    </div>
  );
}
