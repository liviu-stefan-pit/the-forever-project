import { describe, expect, it } from "vitest";
import { HORDE_HOME } from "../config";
import { currentGuideTarget } from "./CurrentGuideRedirect";

describe("currentGuideTarget", () => {
  it("waits for the guide list instead of falling back to the dashboard", () => {
    expect(currentGuideTarget(undefined, "loading")).toBeUndefined();
  });

  it("opens the current guide, also when it is known before the list", () => {
    expect(currentGuideTarget("durotar-1-12", "ready")).toBe("/guide/durotar-1-12");
    expect(currentGuideTarget("durotar-1-12", "loading")).toBe("/guide/durotar-1-12");
  });

  it("falls back to the dashboard when there is no guide or the list failed", () => {
    expect(currentGuideTarget(undefined, "ready")).toBe(HORDE_HOME);
    expect(currentGuideTarget(undefined, "error")).toBe(HORDE_HOME);
  });
});
