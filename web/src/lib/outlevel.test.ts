import { describe, expect, it } from "vitest";
import type { QuestInfo, Step } from "../data/schema";
import { outlevelLabel, stepOutlevel } from "./outlevel";

const quest = (id: number, level: number) => ({ id, level } as unknown as QuestInfo);
const step = (...questIds: number[]) =>
  ({ id: "s", n: 1, actions: questIds.map((questId) => ({ type: "turnin", questId, label: "" })) }) as unknown as Step;
const quests = new Map([
  [1, quest(1, 10)],
  [2, quest(2, 14)],
  [3, quest(3, -1)],
]);

describe("stepOutlevel", () => {
  it("leaves steps alone while the quests still pay full XP", () => {
    expect(stepOutlevel(step(1), 15, quests)).toBeUndefined();
    expect(stepOutlevel(step(1), undefined, quests)).toBeUndefined();
  });

  it("marks 6–9 levels above as low with the reduced XP", () => {
    const o = stepOutlevel(step(1), 18, quests)!;
    expect(o).toMatchObject({ tier: "low", xpPercent: 40, questLevel: 10, charLevel: 18 });
    expect(outlevelLabel(o)).toBe("Low level · 40% XP");
  });

  it("marks 10+ levels above as gray", () => {
    expect(stepOutlevel(step(1), 24.6, quests)).toMatchObject({ tier: "gray", xpPercent: 10, charLevel: 24 });
  });

  it("goes by the highest quest on the step", () => {
    expect(stepOutlevel(step(1, 2), 23, quests)).toMatchObject({ tier: "low", xpPercent: 20, questLevel: 14 });
  });

  it("never marks steps without levelled quests", () => {
    expect(stepOutlevel(step(3), 60, quests)).toBeUndefined();
    expect(stepOutlevel(step(), 60, quests)).toBeUndefined();
  });
});
