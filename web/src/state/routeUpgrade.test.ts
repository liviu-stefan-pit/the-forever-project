/** Imports and route rebuilds against the built data: every race and level lands on a step that is theirs. */
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import type { ClassKey, Guide, GuideIndex, RaceKey } from "../data/schema";
import { startOf } from "../lib/routeChains";
import { levelStartCursor, levelStartGuide } from "../lib/startHere";
import { buildPayload, payloadToProfileJson } from "../lib/transferCode";
import { pickRaceStart } from "./profile";
import { createMemoryStorage, createProfileEngine, STORAGE_KEY } from "./profileStore";
import { createProfileEvaluator } from "./visibility";

const DATA = join(__dirname, "../../public/data");
const read = <T>(p: string) => JSON.parse(readFileSync(join(DATA, p), "utf8")) as T;
const index = read<GuideIndex>("guide_index.json");
const guides = new Map(readdirSync(join(DATA, "guides")).map((f) => read<Guide>(`guides/${f}`)).map((g) => [g.slug, g]));
const races: RaceKey[] = ["Orc", "Troll", "Tauren", "Undead", "Skyborne"];

function evaluator(race: RaceKey, cls: ClassKey) {
  return createProfileEvaluator({ race, cls, start: startOf(race, undefined), routeStyle: "balanced" });
}

describe("importing a character", () => {
  it.each(races)("puts a %s of any level on a step of their own start", async (race) => {
    for (const cls of ["Warrior", "Shaman"] as const) {
      const vis = evaluator(race, cls);
      for (let level = 2; level <= 60; level++) {
        const start = pickRaceStart(index, race)!.firstGuide;
        const cur = await levelStartCursor(index, start, level, "balanced", (s) => vis.step(s).visible, async (s) => guides.get(s)!);
        const step = guides.get(cur!.guide)!.steps.find((s) => s.id === cur!.step)!;
        expect(vis.step(step).visible, `${race} ${cls} ${level} ${step.id}`).toBe(true);
      }
    }
  });

  it("finishes the own start before the shared Barrens guide", () => {
    const at = (race: RaceKey, level: number) => levelStartGuide(index, startOf(race, undefined)!, level, "balanced");
    expect([12, 13, 14].map((l) => at("Undead", l))).toEqual(["silverpine-11-15", "silverpine-11-15", "silverpine-11-15"]);
    expect([12, 13].map((l) => at("Skyborne", l))).toEqual(["zephras-isle", "zephras-isle"]);
    expect([at("Skyborne", 14), at("Undead", 16), at("Orc", 12)]).toEqual(["barrens-12-20", "barrens-12-20", "barrens-12-20"]);
  });
});

function saved(guide: string, level: number | undefined, start?: string) {
  const profile = {
    id: "a", name: "A", race: "Undead", cls: "Warrior", level, routeStyle: "speedrun",
    options: { showOptional: true, hideDone: true, ...(start ? { start } : {}) },
    steps: {}, quests: {}, addedQuests: [], current: { guide, step: "horde-20-40:removed-step" }, createdAt: 1, updatedAt: 1, schema: 1,
  };
  const storage = createMemoryStorage();
  storage.setItem(STORAGE_KEY, JSON.stringify({ schema: 1, activeId: "a", profiles: [profile], guestRouteStyle: "speedrun" }));
  const engine = createProfileEngine({ storage });
  const g = guides.get(guide)!;
  engine.noteGuides([g]);
  engine.setKnownSteps(g.steps);
  engine.reconcileGuides(index, [g]);
  return { engine, g };
}

describe("a saved step that a rebuild removed", () => {
  const slugs = index.entries!.map((e) => e.slug).filter((s) => !s.includes("dungeons"));

  it.each(slugs)("reopens %s at the character's level", (slug) => {
    const { engine, g } = saved(slug, g0(slug));
    const step = g.steps.find((s) => s.id === engine.current!.step);
    expect(engine.current!.guide).toBe(slug);
    expect(step).toBeDefined();
    expect(evaluator("Undead", "Warrior").step(step!).reason ?? "ok").not.toBe("dungeons");
  });

  it("does not reopen at the top, and keeps an unknown level at the start", () => {
    const { engine, g } = saved("horde-20-40-06-stv-arathi", 37);
    const step = g.steps.find((s) => s.id === engine.current!.step)!;
    expect(Math.floor(step.sim!.balanced!.level)).toBeGreaterThanOrEqual(37);
    const unknown = saved("horde-20-40-06-stv-arathi", undefined);
    expect(unknown.g.steps.findIndex((s) => s.id === unknown.engine.current!.step)).toBeLessThan(3);
  });
});

function g0(slug: string): number {
  const g = guides.get(slug)!;
  return Math.round((g.minLevel + g.maxLevel) / 2);
}

describe("starting zone", () => {
  it("leaves other starts' steps out of the progress count", () => {
    const { engine, g } = saved("barrens-12-20", 16);
    const vis = evaluator("Undead", "Warrior");
    expect(engine.guideCompletion(g.slug)!.total).toBeLessThanOrEqual(g.steps.filter((s) => vis.step(s).visible).length);
  });

  it("travels with a phone transfer", () => {
    const { engine } = saved("barrens-12-20", 16, "durotar-1-12");
    const json = payloadToProfileJson(buildPayload(engine.active()!, index), index, 1);
    expect(createProfileEngine({ storage: createMemoryStorage() }).importParsed(json).options.start).toBe("durotar-1-12");
  });
});
