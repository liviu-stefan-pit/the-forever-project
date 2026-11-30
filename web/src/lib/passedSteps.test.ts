import { describe, expect, it } from "vitest";
import type { Guide, Profile, Step } from "../data/schema";
import type { GameExportCharacter } from "../state/luaExport";
import { createMemoryStorage, createProfileEngine, importProfileJson } from "../state/profileStore";
import { isPassedStep } from "./passedSteps";

const step = (id: string, n: number, level: number, actions: unknown[]): Step =>
  ({ id, n, tags: {}, conditions: [], text: [], actions, sim: { balanced: { level } } }) as unknown as Step;
const train = (n: number, level: number) => step(`durotar-1-12:train-${n}`, n, level, [{ type: "trainer", label: "Train" }]);
const turnin = (n: number, level: number, questId: number) => step(`durotar-1-12:q-${n}`, n, level, [{ type: "turnin", questId, label: "Q" }]);
const grind = step("durotar-1-12:grind", 9, 11.8, [{ type: "xp", level: 11, extra: 7300, label: "Kill" }]);

const profile = (over: Partial<Profile> = {}): Profile =>
  ({ id: "p", name: "P", race: "Orc", cls: "Warrior", level: 20, routeStyle: "balanced", options: { showOptional: true, hideDone: true }, steps: {}, quests: {}, addedQuests: [], schema: 1, ...over }) as Profile;
const none = { slug: "durotar-1-12", laterDone: false };

describe("isPassedStep", () => {
  it("passes untracked steps below the level the character joined at", () => {
    expect(isPassedStep(train(1, 8.5), profile({ joinedLevel: 20 }), none)).toBe(true);
    expect(isPassedStep(train(1, 20.2), profile({ joinedLevel: 20 }), none)).toBe(false);
    expect(isPassedStep(turnin(1, 8.5, 1), profile({ joinedLevel: 20 }), none)).toBe(false);
  });
  it("keeps an arrival step until something after it is done, whatever the level", () => {
    const arrive = { ...step("barrens-12-20:117", 1, 12.3, []), tags: { arrival: true } };
    const ctx = { slug: "barrens-12-20", laterDone: false };
    expect(isPassedStep(arrive, profile({ joinedLevel: 14 }), ctx)).toBe(false);
    expect(isPassedStep(arrive, profile({ joinedLevel: 14 }), { ...ctx, laterDone: true })).toBe(true);
  });
  it("needs both the level and proof of moving on for a character that leveled in the guide", () => {
    expect(isPassedStep(train(1, 8.5), profile(), none)).toBe(false);
    expect(isPassedStep(train(1, 8.5), profile(), { ...none, laterDone: true })).toBe(true);
    expect(isPassedStep(train(1, 8.5), profile({ level: 8 }), { ...none, laterDone: true })).toBe(false);
    expect(isPassedStep(train(1, 8.5), profile({ current: { guide: "barrens-12-20", step: "x" } }), none)).toBe(true);
  });
  it("keeps a grind until its level and XP are reached", () => {
    const at = (level: number, xp?: number) => isPassedStep(grind, profile({ level, xp, joinedLevel: 12 }), none);
    expect([at(11), at(11, 7000), at(11, 7300), at(12)]).toEqual([false, false, true, true]);
  });
  it("keeps a flight path the game says is missing", () => {
    const fp = step("durotar-1-12:fp", 1, 8, [{ type: "fp", label: "Get the Ratchet flight path", place: "Ratchet" }]);
    const p = (name?: string) => profile({ joinedLevel: 20, ...(name ? { flightPaths: [{ id: 1, name }] } : {}) });
    expect([p(), p("Orgrimmar, Durotar"), p("Ratchet, The Barrens")].map((x) => isPassedStep(fp, x, none))).toEqual([true, false, true]);
  });
});

const character = (over: Partial<GameExportCharacter> = {}): GameExportCharacter =>
  ({ key: "Grom-R", name: "Grom", race: "Orc", cls: "Warrior", level: 22, schemaVersion: 4, questLogOk: true, questLog: [], completedQuests: [1], ...over }) as GameExportCharacter;

function engineWith(steps: Step[]) {
  const e = createProfileEngine({ storage: createMemoryStorage(), now: () => 1 });
  e.noteGuides([{ slug: "durotar-1-12", steps } as unknown as Guide]);
  e.setKnownSteps(steps);
  return e;
}

describe("importing a character above level 1", () => {
  const steps = [train(1, 8), turnin(2, 9, 1), grind, train(4, 23)];

  it("hides finished and grey, leaves dungeons off and counts errands behind it as done", () => {
    const e = engineWith(steps);
    const p = e.importGameCharacter(character(), true);
    expect(p.options).toEqual({ showOptional: true, hideDone: true, hideGrey: true });
    expect(p.joinedLevel).toBe(22);
    expect(steps.map((s) => e.isDone(s.id))).toEqual([true, true, true, false]);
    expect(steps.map((s) => e.isPassed(s.id))).toEqual([true, false, true, false]);
    expect(e.requirement(steps[0]!).kind).toBe("done");
    expect(e.guideCompletion("durotar-1-12")).toEqual({ done: 3, total: 4 });
  });

  it("lets the player bring a passed step back and tick it again", () => {
    const e = engineWith(steps);
    e.importGameCharacter(character(), true);
    const id = steps[0]!.id;
    const seen = [1, 2, 3].map(() => (e.toggle(id, steps[0]!), [e.isDone(id), e.isPassed(id)]));
    expect(seen[0]).toEqual([false, false]);
    expect(seen[1]).toEqual([true, false]);
  });

  it("does not take over the guest's ticks, cursor or dungeons", () => {
    const e = engineWith(steps);
    e.toggle(steps[3]!.id, steps[3]!);
    e.setOptions({ dungeons: true });
    const p = e.importGameCharacter(character({ level: 1, completedQuests: [] }), true);
    expect([p.steps, p.options.dungeons, p.joinedLevel]).toEqual([{}, undefined, undefined]);
  });

  it("sets the joined level on the first sync of an untouched profile, not on a played one", () => {
    const exp = { characters: [character()] };
    const fresh = engineWith(steps);
    fresh.create({ name: "Grom", race: "Orc", cls: "Warrior" });
    fresh.syncFromGame(exp);
    expect(fresh.active()!.joinedLevel).toBe(22);
    const played = engineWith(steps);
    played.create({ name: "Grom", race: "Orc", cls: "Warrior" });
    played.toggle(steps[0]!.id, steps[0]!);
    played.syncFromGame(exp);
    expect(played.active()!.joinedLevel).toBeUndefined();
  });

  it("counts imported quests for guides that are not loaded", () => {
    const e = createProfileEngine({ storage: createMemoryStorage() });
    e.setStepsForQuest(() => [], new Map([[1, ["g:1", "g:2"]], [2, ["g:2"]]]));
    e.importGameCharacter(character(), true);
    expect(e.selectMarkedCompletion("g", ["g:1", "g:2", "g:3"])).toEqual({ done: 1, total: 3 });
  });

  it("keeps explicit off switches through a JSON round trip and turns missing ones on", () => {
    const base = { name: "A", race: "Orc", cls: "Warrior" };
    const opts = (options?: object) => importProfileJson(JSON.stringify({ ...base, options }), { id: "x", now: 1 }).options;
    expect(opts()).toMatchObject({ hideDone: true, hideGrey: true, dungeons: false });
    expect(opts({ showOptional: true, hideDone: false, hideGrey: false })).toMatchObject({ hideDone: false, hideGrey: false });
  });
});
