import { describe, expect, it } from "vitest";
import { TONE } from "../step/ActionChips";
import { hiddenReasonText } from "./ZoneSection";

describe("hidden step copy", () => {
  it("says why dungeon steps are hidden", () => {
    expect(hiddenReasonText("dungeons")).toBe("hidden because dungeons are off");
  });

  it("says the alternatives are hidden when dungeons are on", () => {
    expect(hiddenReasonText("dungeons", true)).toBe("hidden because dungeons are on");
  });
});

describe("chip tones", () => {
  it("turn-in chips use the horde token, not amber", () => {
    expect(TONE.turnin).toContain("horde-");
    expect(TONE.turnin).not.toMatch(/amber/);
  });
});
