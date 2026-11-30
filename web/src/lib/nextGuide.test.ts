import { describe, expect, it } from "vitest";
import {
  formatGuideStepCount,
  guideName,
  successorSlug,
} from "./nextGuide";
import { resolveNextGuide } from "./routeChains";

describe("successorSlug", () => {
  it("uses resolveNextGuide over nextByRoute when it returns a slug", () => {
    for (const style of ["speedrun", "balanced"] as const) {
      expect(successorSlug({ slug: "tirisfal-1-12", next: "x", nextByRoute: { [style]: "y" } }, style)).toBe("silverpine-11-15");
      expect(successorSlug({ slug: "silverpine-11-15", next: "x" }, style)).toBe("barrens-12-20");
    }
  });

  it("falls through to nextByRoute then next for a dungeon that is not on a chain", () => {
    expect(resolveNextGuide("rfc", "speedrun")).toBeUndefined();
    expect(
      successorSlug({ slug: "rfc", next: "fallback", nextByRoute: { speedrun: "barrens-12-20" } }, "speedrun"),
    ).toBe("barrens-12-20");
    expect(successorSlug({ slug: "rfc", next: "barrens-12-20" }, "speedrun")).toBe("barrens-12-20");
  });

  it("has no successor for the wrapup pack", () => {
    expect(successorSlug({ slug: "horde-40-60-09-wrapup" }, "speedrun")).toBeUndefined();
    expect(successorSlug({ slug: "horde-40-60-09-wrapup" }, "balanced")).toBeUndefined();
  });
});

describe("guideName", () => {
  it("prefers a real displayName over prettifySlug", () => {
    expect(guideName("barrens-12-20", "The Barrens 12-20")).toBe("The Barrens 12-20");
    expect(guideName("barrens-12-20")).toBe("Barrens");
  });
});

describe("formatGuideStepCount", () => {
  it("shows the ring total first and the full length as secondary", () => {
    expect(formatGuideStepCount(95, 154)).toBe("95 steps (154 total)");
  });

  it("falls back to the full length when the ring total is 0", () => {
    expect(formatGuideStepCount(0, 154)).toBe("154 steps");
  });
});
