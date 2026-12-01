import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import type { Section } from "../../data/schema";
import { ZoneMapSlot } from "./ZoneMapSlot";

describe("ZoneMapSlot slim", () => {
  it("is one line with the zone, its number and the map button, and draws no map", () => {
    const section = { id: "s", zone: "Moonglade", mapId: 1, stops: [] } as unknown as Section;
    const html = renderToStaticMarkup(
      createElement(ZoneMapSlot, { section, variant: "slim", stepCount: 1, position: { index: 12, total: 75 } }),
    );
    expect(html).toContain("Zone 12 of 75");
    expect(html).toContain("Open Moonglade map full screen");
    expect(html).not.toContain('role="img"');
  });
});
