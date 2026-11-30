import type { Step } from "../data/schema";
import type { VisibilityEvaluator } from "../state/visibility";

/** The guide's arrival step for this character: how to get from the guide before it to the first stop. */
export function arrivalStep(steps: readonly Step[] | undefined, vis: Pick<VisibilityEvaluator, "step">): Step | undefined {
  return steps?.find((s) => s.tags.arrival && vis.step(s).reason !== "filter");
}
