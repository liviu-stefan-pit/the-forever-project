import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { describe, expect, it } from "vitest";
import type { Step } from "../../contracts/schema.ts";
import { HORDE_20_60_PACKS } from "../src/lib/routeChains.ts";
import { continuityProblems, NOT_REBUILT, type ContinuityPack } from "./continuity.ts";
import { discoverPacks } from "./routeSource.ts";

const chains = [{ packs: { balanced: ["a", "shared"] } }, { packs: { balanced: ["b", "shared"] } }];
const step = (id: string, lines: string[], extra: Partial<Step> = {}): Step =>
  ({ id, n: 1, tags: {}, text: lines.map((t) => ({ segments: [{ t }] })), actions: [], conditions: [], ...extra }) as Step;
const go = { type: "goto", at: { mapId: 1413, x: 1, y: 1, zone: "The Barrens", exact: true } } as const;
const LINES = ["You come from: A, level 12.", "Get there: by road.", "With you: nothing. Hearthstone at A.", "First: town."];
const from = (start: string) => ({ any: [[{ start }]] });
const arrive = (start: string, extra: Partial<Step> = {}) =>
  step(`arrive-${start}`, LINES, { tags: { arrival: true }, actions: [go], filter: from(start), ...extra });
const check = (...steps: Step[]) => continuityProblems([{ id: "shared", steps }], chains, new Set());

describe("route continuity", () => {
  it("holds for every rebuilt guide", () => {
    const dir = join(fileURLToPath(new URL("../../", import.meta.url)), "research/routes");
    const packs = discoverPacks(dir).map((f) => ({ id: f.pack.id!, steps: f.pack.steps as unknown as Step[] }) satisfies ContinuityPack);
    expect(packs.length).toBeGreaterThan(20);
    expect(continuityProblems(packs)).toEqual([]);
  });

  it("only exempts guides that are on the route and after 34", () => {
    const late = HORDE_20_60_PACKS.slice(HORDE_20_60_PACKS.indexOf("horde-20-40-06-stv-arathi"));
    for (const slug of NOT_REBUILT) expect(late).toContain(slug);
  });

  it("wants one arrival step first, for every start", () => {
    expect(check(arrive("a"), arrive("b"), step("x", ["Town stop 1."]))).toEqual([]);
    expect(check(arrive("a"), step("x", ["Town stop 1."]))).toEqual(["shared: the first step from b is x, not an arrival step"]);
    expect(check(step("x", ["Town stop 1."], { filter: from("a") }), arrive("a"), arrive("b"))[0]).toContain("the first step from a is x");
    expect(check(arrive("a"), arrive("a", { id: "again" }), arrive("b"))[0]).toContain("2 arrival steps from a");
  });

  it("checks what an arrival step says", () => {
    expect(check(arrive("a", { text: LINES.slice(1).map((t) => ({ segments: [{ t }] })) }), arrive("b")).join()).toContain("must open with the lines");
    expect(check(arrive("a", { actions: [] }), arrive("b"))[0]).toContain("needs a goto");
    expect(check(arrive("a", { actions: [go, { type: "fp", label: "x" }] }), arrive("b"))[0]).toContain("only goto");
    expect(check(arrive("a", { tags: { arrival: true, optional: true } }), arrive("b"))[0]).toContain("can't be optional");
  });

  it("rejects steps that ask where the player came from, and bad start filters", () => {
    expect(check(arrive("a"), arrive("b"), step("x", ["If you came another way, skip this stop."]))[0]).toContain("use a start filter");
    expect(check(arrive("a"), arrive("b"), step("x", ["Town."], { filter: from("nowhere") }))).toEqual(['x: unknown start "nowhere"']);
    expect(check(arrive("a"), arrive("b"), step("x", ["Town."], { filter: { any: [[{ start: "a", not: true }]] } }))[0]).toContain("can't be negated");
  });
});
