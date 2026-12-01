import { describe, expect, it } from "vitest";
import { shouldReload } from "./staleChunk";

describe("shouldReload", () => {
  it("reloads a stale tab once, and again only after a while", () => {
    expect(shouldReload(0, 1_000_000, true)).toBe(true);
    expect(shouldReload(990_000, 1_000_000, true)).toBe(false);
    expect(shouldReload(900_000, 1_000_000, true)).toBe(true);
  });

  it("leaves an offline tab alone", () => {
    expect(shouldReload(0, 1_000_000, false)).toBe(false);
  });
});
