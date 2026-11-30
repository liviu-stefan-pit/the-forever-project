import { describe, expect, it } from "vitest";
import type { GuideIndex, Step } from "../data/schema";
import { ROUTE_CHAINS } from "./routeChains";
import { arrivalFor, arrivalsOf, buildOverview, fractionInGuide, guideStates, layoutMap, lineForPlayer, planAt, planAtMinutes, planGap, planPoints, rebuiltTo } from "./routeOverview";

const slugs = [...new Set(ROUTE_CHAINS.flatMap((c) => c.packs.balanced))];
const ends: Record<string, number> = { "durotar-1-12": 12.3, "mulgore-1-12": 12.4, "tirisfal-1-12": 12.7, "silverpine-11-15": 15.2, "zephras-isle": 13.8, "barrens-12-20": 20 };
const tail = ROUTE_CHAINS[0]!.packs.balanced.slice(2);
tail.forEach((s, i) => (ends[s] = 20 + ((i + 1) * 40) / tail.length));
const index: GuideIndex = {
  generatedAt: "t",
  brackets: [],
  starts: ROUTE_CHAINS.map((c) => ({ race: [], label: c.title.split(" → ")[0]!, firstGuide: c.packs.balanced[0]! })),
  entries: slugs.map((slug) => ({ slug, title: slug, stepIds: ["a", "b"], stepCount: 2, minutes: { balanced: 60 }, startLevel: { balanced: 12.26 }, endLevel: { balanced: ends[slug]! } })),
};
const route = buildOverview(index, "balanced");
const line = (id: string) => route.lines.find((l) => l.id === id)!;

describe("buildOverview", () => {
  it("knows where every start joins the shared line, and never goes down a level", () => {
    expect(route.mergeSlug).toBe("barrens-12-20");
    expect(line("tirisfal-1-12")).toMatchObject({ ownCount: 2, joinLevel: 15.2, joinMinutes: 120 });
    expect(line("zephras-isle").guides[1]).toMatchObject({ slug: "barrens-12-20", from: 13.8, to: 20 });
    for (const l of route.lines) for (const g of l.guides) expect(g.to).toBeGreaterThanOrEqual(g.from);
  });
  it("follows the open guide when only another line has it", () => {
    expect(lineForPlayer(route, "durotar-1-12", "silverpine-11-15")!.id).toBe("tirisfal-1-12");
    expect(lineForPlayer(route, "zephras-isle", "barrens-12-20")!.id).toBe("zephras-isle");
    expect(lineForPlayer(route, undefined, undefined)!.id).toBe(route.lines[0]!.id);
  });
  it("is rebuilt up to the first guide that is not", () => {
    const l = line("durotar-1-12");
    const first = l.guides.find((g) => !g.rebuilt);
    expect(rebuiltTo(l)).toBe(first ? first.from : 60);
  });
});

describe("plan", () => {
  it("places a spot by guide and by time", () => {
    const l = line("durotar-1-12");
    expect(planAt(l, 1, 0.5)!.minutes).toBe(90);
    expect(planAtMinutes(l, 90)).toMatchObject({ guideIndex: 1, fraction: 0.5 });
    expect(planAtMinutes(l, 1e9)!.guideIndex).toBe(l.guides.length - 1);
    expect(planPoints(l)).toHaveLength(l.guides.length + 1);
  });
  it("compares whole levels", () => {
    expect(planGap(14, 14.9)).toBe(0);
    expect(planGap(16, 14.9)).toBe(2);
    expect(planGap(undefined, 3)).toBeUndefined();
  });
  it("uses the cursor before the ticks, and a finished guide before both", () => {
    const steps = [{ id: "a" }, { id: "b" }, { id: "c" }, { id: "d" }] as Step[];
    expect(fractionInGuide({ steps }, "c", 0.1)).toBe(0.5);
    expect(fractionInGuide({ steps }, "c", 1)).toBe(1);
    expect(fractionInGuide({ steps }, undefined, 0.25)).toBe(0.25);
  });
  it("marks guides before, at and after the current one", () => {
    const s = guideStates(line("durotar-1-12"), 1, false, (slug) => (slug === "durotar-1-12" ? 1 : 0));
    expect(s.slice(0, 4)).toEqual(["done", "current", "next", "ahead"]);
  });
});

describe("arrivals", () => {
  it("picks the way in for a start", () => {
    const step = (id: string, start: string) =>
      ({ id, tags: { arrival: true }, filter: { any: [[{ start }]] }, text: [{ segments: [{ t: "Get there: " }, { t: id }] }, { segments: [{ t: "extra" }] }], actions: [], conditions: [] }) as unknown as Step;
    const arrivals = arrivalsOf([step("x", "durotar-1-12"), step("y", "zephras-isle")]);
    expect(arrivalFor(arrivals, "zephras-isle")!.lines).toEqual([{ label: "Get there", text: "y" }, { text: "extra" }]);
    expect(arrivalFor(arrivals, "mulgore-1-12")).toBeUndefined();
  });
});

describe("layoutMap", () => {
  it.each([320, 700, 1300])("draws every guide once, inside the map, at %i px", (w) => {
    const m = layoutMap(route, w);
    expect(m.nodes.map((n) => n.slug).sort()).toEqual([...slugs].sort());
    for (const n of m.nodes) {
      expect(n.x).toBeGreaterThan(0);
      expect(n.x).toBeLessThan(w);
      expect(n.y).toBeLessThan(m.height);
    }
    expect(m.joins.map((j) => j.level)).toEqual([...m.joins.map((j) => j.level)].sort((a, b) => a - b));
  });
});
