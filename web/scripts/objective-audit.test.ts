import { describe, expect, it } from "vitest";
import { contradicts, namedIn, sourceProblems, verdict } from "./objective-audit.ts";

const wolves = [{ name: "Injured Druids healed", index: 1 }, { name: "Find Jorel Windsinger", index: 2 }];

describe("objective audit", () => {
  it("finds names in one or many, and only whole words", () => {
    expect(namedIn("Kill 8 Grimtotem Mercenaries.", [{ name: "Grimtotem Mercenary" }, { name: "Grim" }])).toEqual([0]);
  });
  it("gives a number only when one objective is named and the game's order is known", () => {
    expect(verdict("Heal 7 Injured Druids.", wolves)).toEqual({ kind: "one", index: 1 });
    expect(verdict("Loot the Golem Oil.", [{ name: "Heart of Flame" }, { name: "Golem Oil" }])).toEqual({ kind: "one" });
    expect(verdict("Heal the Injured Druids, find Jorel Windsinger", wolves)).toEqual({ kind: "whole" });
    expect(verdict("Anything.", wolves)).toEqual({ kind: "whole" });
  });
  it("sees a number that contradicts its label", () => {
    expect(contradicts("Find Jorel Windsinger", 1, wolves)).toBe(true);
    expect(contradicts("Find Jorel Windsinger", 2, wolves)).toBe(false);
    expect(contradicts("Find Jorel Windsinger", 1, [{ name: "Injured Druids" }, { name: "Find Jorel Windsinger" }])).toBe(false);
  });
  it("judges the numbers and the alternatives of the route files", () => {
    const of = (q: number) => (q === 1 ? wolves : q === 2 ? [{ name: "Heart of Flame" }, { name: "Golem Oil" }] : q === 3 ? [{ name: "Boar" }] : []);
    const steps = [
      { id: "a", actions: [{ type: "complete", questId: 1, objective: 2 }, { type: "complete", questId: 1, objective: 3, label: "x" }] },
      { id: "b", alternativeTo: ["a", "gone"], actions: [{ type: "collect", questId: 2, objective: 1 }, { type: "complete", questId: 3, objective: 1 }, { type: "complete", questId: 4, objective: 5 }] },
    ];
    expect(sourceProblems(steps, of)).toEqual({
      range: ["a quest 1 objective 3 (x): the quest has 2"],
      unrecorded: ["b quest 2 objective 1"],
      dangling: ["b: alternativeTo gone, which is no step"],
    });
  });
});
