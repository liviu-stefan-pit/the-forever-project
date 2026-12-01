import { Navigate } from "react-router";
import { GuideSkeleton } from "../components/ui/States";
import { HORDE_HOME } from "../config";
import { useGuideIndex } from "../data/hooks";
import { useRoutePosition } from "../state/position";

/** Where `/guide` goes; undefined while the guide list, which decides it, is still loading. */
export function currentGuideTarget(guideSlug: string | undefined, indexStatus: "loading" | "ready" | "error"): string | undefined {
  if (guideSlug) return `/guide/${guideSlug}`;
  return indexStatus === "loading" ? undefined : HORDE_HOME;
}

/** `/guide` with no slug: open the guide you are on (the dashboard when there is none). */
export function CurrentGuideRedirect() {
  const target = currentGuideTarget(useRoutePosition().guideSlug, useGuideIndex().status);
  if (target) return <Navigate to={target} replace />;
  return (
    <div className="mx-auto max-w-3xl px-3 py-7 sm:px-6">
      <GuideSkeleton />
    </div>
  );
}
