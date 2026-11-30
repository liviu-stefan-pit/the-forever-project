import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { MemoryRouter } from "react-router";
import { describe, expect, it, vi } from "vitest";
import type { GuideIndex } from "../../data/schema";
import { InMemoryProgressProvider } from "../../state/progress";
import { Timeline } from "./Timeline";

const index: GuideIndex = {
  generatedAt: "t",
  brackets: [{ label: "1-12", guides: ["tirisfal-1-12", "silverpine-11-15", "barrens-12-20"] }],
  starts: [{ race: ["Scourge"], label: "Tirisfal", firstGuide: "tirisfal-1-12" }, { race: ["Orc"], label: "Durotar", firstGuide: "durotar-1-12" }],
  entries: [
    { slug: "tirisfal-1-12", stepIds: [], stepCount: 0, status: "play-tested" },
    { slug: "silverpine-11-15", stepIds: [], stepCount: 0 },
    { slug: "barrens-12-20", stepIds: [], stepCount: 0, status: "experimental" },
  ],
};

vi.mock("../../data/hooks", async () => {
  const actual = await vi.importActual<typeof import("../../data/hooks")>("../../data/hooks");
  return {
    ...actual,
    useGuideIndex: () => ({ status: "ready", data: index }),
    useGuide: () => ({ status: "loading" }),
  };
});

function render(routeStyle: "balanced") {
  return renderToStaticMarkup(
    createElement(
      MemoryRouter,
      null,
      createElement(InMemoryProgressProvider, {
        initial: { routeStyle },
        children: createElement(Timeline),
      }),
    ),
  );
}

describe("Timeline line", () => {
  it("draws the other start as a branch that joins the line", () => {
    const markup = render("balanced");
    expect(markup.match(/data-testid="timeline-merge"/g)).toHaveLength(1);
    const at = (s: string) => markup.indexOf(s);
    expect(at('href="/guide/durotar-1-12"')).toBeGreaterThan(at('href="/guide/silverpine-11-15"'));
    expect(at('data-testid="timeline-merge"')).toBeGreaterThan(at('href="/guide/durotar-1-12"'));
    expect(at('href="/guide/barrens-12-20"')).toBeGreaterThan(at('data-testid="timeline-merge"'));
    // Level 10 comes after the other 1-12 starts have joined, 20 after the Barrens.
    expect(at('data-testid="timeline-merge"')).toBeLessThan(at("Level 10<"));
    expect(at("Level 20<")).toBeGreaterThan(at('href="/guide/barrens-12-20"'));
  });

  it("has one mark per ten levels and no level sections", () => {
    const markup = render("balanced");
    expect(markup.match(/data-testid="timeline-level"/g)).toHaveLength(6);
    expect(markup).not.toContain("Race start");
    expect(markup).not.toMatch(/Lv \d/);
  });
});

describe("Timeline tested-in-game check", () => {
  it("marks only play-tested packs", () => {
    const markup = render("balanced");
    expect(markup.match(/data-testid="timeline-tested"/g)).toHaveLength(1);
    expect(markup).toMatch(/href="\/guide\/tirisfal-1-12"[\s\S]*?timeline-tested[\s\S]*?href="\/guide\/silverpine-11-15"/);
  });
});
