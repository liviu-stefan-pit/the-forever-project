import { describe, expect, it } from "vitest";
import type { GuideIndex } from "../data/schema";
import { pickRaceStart } from "../state/profile";
import { levelRange, mergeSlug, otherStarts, plannedLevels, regionName, timelineBranches, timelineItems, timelineSlugs } from "./timeline";

const entry = (slug: string, minLevel: number, balanced?: number) => ({
  slug,
  title: slug,
  stepIds: [],
  stepCount: 0,
  minLevel,
  ...(balanced !== undefined ? { startLevel: { balanced } } : {}),
});
const index: GuideIndex = {
  generatedAt: "t",
  brackets: [],
  starts: [
    { race: ["Orc"], label: "Durotar", firstGuide: "durotar-1-12" },
    { race: ["Tauren"], label: "Mulgore", firstGuide: "mulgore-1-12" },
  ],
  entries: [entry("a", 1, 1.2), entry("b", 12, 12.4), entry("c", 20, 19.9), entry("d", 30, 31), entry("e", 42, 42), entry("f", 50, 50.1)],
};
const slugs = ["a", "b", "c", "d", "e", "f"];
const line = (level?: number) =>
  timelineItems(index, slugs, "balanced", level).map((i) =>
    i.kind === "level" ? (i.reached ? `(${i.level})` : i.level) : i.slug,
  );

describe("timeline line", () => {
  it("puts each tenth level at the region change nearest to where it is reached", () => {
    expect(line()).toEqual(["a", 10, "b", 20, "c", 30, "d", 40, "e", 50, "f", 60]);
  });

  it("starts at 1 and falls back to the guide's own range without sim data", () => {
    expect(plannedLevels(index, slugs, "balanced")).toEqual([1, 12.4, 19.9, 31, 42, 50.1, 60]);
    expect(plannedLevels({ ...index, entries: index.entries!.map(({ startLevel: _, ...e }) => e) }, slugs, "balanced")).toEqual([1, 12, 20, 30, 42, 50, 60]);
  });

  it("keeps the marks at the planned levels, whatever level the character is", () => {
    expect(line(14)).toEqual(["a", "(10)", "b", 20, "c", 30, "d", 40, "e", 50, "f", 60]);
    for (let level = 1; level <= 60; level++) expect(line(level).map((x) => (typeof x === "string" ? x.replace(/[()]/g, "") : String(x)))).toEqual(line().map(String));
  });

  it("shows only this race's line, plus an open region the route skips", () => {
    expect(timelineSlugs("durotar-1-12", "balanced")).not.toContain("mulgore-1-12");
    expect(timelineSlugs("durotar-1-12", "balanced", "silverpine-11-15").slice(0, 3)).toEqual(["durotar-1-12", "silverpine-11-15", "barrens-12-20"]);
    expect(timelineSlugs("durotar-1-12", "balanced", "mulgore-1-12")).not.toContain("mulgore-1-12");
    expect(otherStarts(index, index.starts[0]).map((s) => s.label)).toEqual(["Mulgore"]);
  });

  it("names the region without its part", () => {
    expect(regionName("The Barrens (second half)")).toBe("The Barrens");
  });
});

describe("starting zone", () => {
  it("is any zone the character chose, else the race's own", () => {
    expect(pickRaceStart(index, "Orc")?.label).toBe("Durotar");
    expect(pickRaceStart(index, "Orc", "mulgore-1-12")?.label).toBe("Mulgore");
    expect(pickRaceStart(index, "Orc", "gone")?.label).toBe("Durotar");
  });
});

describe("branches", () => {
  const starts = { ...index, starts: [...index.starts, { race: ["Undead" as const], label: "Tirisfal", firstGuide: "tirisfal-1-12" }] };
  it("gives every other start a lane, up to where it joins the line", () => {
    const trunk = timelineSlugs("durotar-1-12", "balanced");
    const b = timelineBranches(starts, starts.starts[0], trunk, "balanced");
    expect(b.map((x) => [x.lane, x.regions.map((r) => r.slug)])).toEqual([
      [1, ["mulgore-1-12"]],
      [2, ["tirisfal-1-12", "silverpine-11-15"]],
    ]);
    expect(mergeSlug(starts, trunk, "balanced")).toBe("barrens-12-20");
    expect(mergeSlug(starts, timelineSlugs("tirisfal-1-12", "balanced"), "balanced")).toBe("barrens-12-20");
  });

  it("shows the simulated range, else the guide's own", () => {
    const i: GuideIndex = { ...index, entries: [{ ...entry("a", 1, 1.1), maxLevel: 12, endLevel: { balanced: 14.3 } }] };
    expect(levelRange(i, "a", "balanced")).toBe("1–14");
    expect(levelRange(i, "zzz", "balanced")).toBeUndefined();
  });
});
