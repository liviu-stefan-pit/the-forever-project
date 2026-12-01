import { describe, expect, it } from "vitest";
import type { Step } from "../data/schema";
import type { HiddenReason } from "../state/visibility";
import type { SectionBlock } from "./grouping";
import { hiddenSummary, layoutSections } from "./sectionLayout";

const block = (id: string, mapId: number | undefined, ...steps: string[]): SectionBlock => ({
  id,
  section: mapId === undefined ? undefined : ({ id, mapId, zone: id, stops: [] } as unknown as SectionBlock["section"]),
  steps: steps.map((s) => ({ id: s }) as Step),
});
const showing = (...ids: string[]) => (s: Step) => ids.includes(s.id);

describe("layoutSections", () => {
  const blocks = [block("A", 1, "a1", "a2", "a3"), block("B", 2, "b1"), block("C", 3, "c1", "c2")];

  it("drops zones with nothing to do and numbers the rest", () => {
    const l = layoutSections(blocks, { isShown: showing("a1", "a2", "a3", "c1") });
    expect(l.map((x) => x.shown)).toEqual([true, false, true]);
    expect(l[0]!.position).toEqual({ index: 1, total: 2 });
    expect(l[2]!.position).toEqual({ index: 2, total: 2 });
  });

  it("uses the slim header for one or two steps, except where the player is", () => {
    const all = showing("a1", "a2", "a3", "b1", "c1", "c2");
    expect(layoutSections(blocks, { isShown: all }).map((x) => x.header)).toEqual(["full", "slim", "slim"]);
    expect(layoutSections(blocks, { isShown: all, currentId: "b1" }).map((x) => x.header)).toEqual(["full", "full", "slim"]);
  });

  it("continues a zone split by a hidden one, and counts both halves", () => {
    const split = [block("A", 1, "a1", "a2"), block("B", 2, "b1"), block("A2", 1, "a3")];
    const l = layoutSections(split, { isShown: showing("a1", "a2", "a3") });
    expect(l.map((x) => x.header)).toEqual(["full", "none", "none"]);
    expect(l[2]!.shown).toBe(true);
    expect(l[2]!.position).toEqual({ index: 1, total: 1 });
  });

  it("gives the large header when the current step is in the continued half", () => {
    const split = [block("A", 1, "a1"), block("A2", 1, "a2")];
    expect(layoutSections(split, { isShown: showing("a1", "a2"), currentId: "a2" })[0]!.header).toBe("full");
  });

  it("never joins two blocks without a zone", () => {
    const none = [block("x", undefined, "1", "2", "3"), block("y", undefined, "4", "5", "6")];
    expect(layoutSections(none, { isShown: () => true }).map((x) => x.header)).toEqual(["full", "full"]);
  });

  it("keeps an empty zone that holds a quest the player added", () => {
    const l = layoutSections(blocks, { isShown: showing("a1"), keep: new Set(["b1"]) });
    expect(l.map((x) => x.shown)).toEqual([true, true, false]);
  });

  it("shows nothing when every step is hidden", () => {
    expect(layoutSections(blocks, { isShown: () => false }).some((x) => x.shown)).toBe(false);
  });
});

describe("hiddenSummary", () => {
  it("counts by reason and leaves out done, grey and not-applicable steps", () => {
    const reason: Record<string, HiddenReason> = { a: "filter", b: "dungeons", c: "dungeons", d: "done", e: "grey", f: "not_applicable" };
    const steps = ["a", "b", "c", "d", "e", "f", "g"].map((id) => ({ id }) as Step);
    const s = hiddenSummary(steps, { step: (st) => ({ visible: !reason[st.id], reason: reason[st.id] }) });
    expect(s).toEqual({ count: 3, reasons: [{ reason: "dungeons", count: 2 }, { reason: "filter", count: 1 }] });
  });
});

describe("a tick with Hide completed on", () => {
  it("drops the emptied zone but leaves every block at its index", () => {
    const blocks = [block("A", 1, "a1"), block("B", 2, "b1"), block("C", 3, "c1")];
    const before = layoutSections(blocks, { isShown: showing("a1", "b1", "c1"), currentId: "b1" });
    const after = layoutSections(blocks, { isShown: showing("a1", "c1"), currentId: "c1" });
    expect(before.map((l) => l.position.index)).toEqual([1, 2, 3]);
    expect(after.map((l) => l.shown)).toEqual([true, false, true]);
    expect(after[2]!.position).toEqual({ index: 2, total: 2 });
  });
});
