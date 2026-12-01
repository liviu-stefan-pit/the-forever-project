import { describe, expect, it } from "vitest";
import { contradicts, namedIn, verdict } from "./objective-audit.ts";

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
});
