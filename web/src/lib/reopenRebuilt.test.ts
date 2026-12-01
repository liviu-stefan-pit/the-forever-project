import { describe, expect, it } from "vitest";
import { GAINED_QUESTS, OLD_QUEST_STEPS, REBUILT_AT } from "../data/routeRebuild";
import { GAINED_QUESTS_40_50, REBUILT_40_50_AT } from "../data/routeRebuild4050";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import type { Guide, GuideIndex, Profile, QuestMin } from "../data/schema";
import { hydrateQuestMin } from "../data/loader";
import { createMemoryStorage, createProfileEngine, setReopenRebuilt, setStepPickQuestCatalog, STORAGE_KEY } from "../state/profileStore";
import { reopenRebuiltSteps } from "./reopenRebuilt";

const read = <T>(p: string) => JSON.parse(readFileSync(join(__dirname, "../../public/data", p), "utf8")) as T;
const quests = new Map(read<QuestMin[]>("quests-min.json").map((q) => [q.id, hydrateQuestMin(q)]));
const guide = read<Guide>("guides/horde-20-40-06-stv-arathi.json");
/** Accepts 192, which the old step of the same id did not. */
const ID = "horde-20-40:accept-188";
const NEW = GAINED_QUESTS[ID]!;
const OLD = REBUILT_AT - 86_400_000;

const profile = (over: Partial<Profile> = {}): Profile => ({
  id: "a", name: "A", race: "Orc", cls: "Warrior", level: 35, routeStyle: "balanced",
  options: { showOptional: true, hideDone: true }, steps: { [ID]: { done: true, at: OLD } }, quests: {}, addedQuests: [],
  current: { guide: guide.slug, step: guide.steps[0]!.id }, createdAt: 1, updatedAt: 1, schema: 1, ...over,
});
const reopens = (p: Profile) => !reopenRebuiltSteps(p, guide, quests).steps[ID];
const done = (ids: readonly number[]) => Object.fromEntries(ids.map((q) => [q, "done" as const]));

describe("reopenRebuiltSteps", () => {
  it("reopens an old tick that hides a quest the player never met", () => expect(reopens(profile())).toBe(true));
  it("keeps a tick made after the rebuild", () => expect(reopens(profile({ steps: { [ID]: { done: true, at: REBUILT_AT + 1 } } }))).toBe(false));
  it("keeps it when the new quests are done or skipped", () => {
    expect(reopens(profile({ quests: done(NEW) }))).toBe(false);
    expect(reopens(profile({ quests: Object.fromEntries(NEW.map((q) => [q, "skipped" as const])) }))).toBe(false);
  });
  it("keeps it when the player ticked the quests' old steps, or those were reopened", () => {
    const ids = NEW.flatMap((q) => OLD_QUEST_STEPS[q] ?? []);
    expect(ids.length).toBeGreaterThan(0);
    const ticks = Object.fromEntries(ids.map((s, i) => [s, { done: true as const, at: OLD + i + 1 }]));
    expect(reopens(profile({ steps: { [ID]: { done: true, at: OLD }, ...ticks } }))).toBe(false);
    expect(reopens(profile({ reopened: ids }))).toBe(false);
  });
  it("keeps bulk marks and outgrown steps, but reopens transferred ticks", () => {
    const bulk = { ...Object.fromEntries([1, 2, 3, 4, 5].map((n) => [`x:${n}`, { done: true as const, at: OLD }])), [ID]: { done: true as const, at: OLD } };
    expect(reopens(profile({ steps: bulk }))).toBe(false);
    expect(reopens(profile({ steps: bulk, createdAt: OLD }))).toBe(true);
    expect(reopens(profile({ level: 45 }))).toBe(false);
  });
  it("settles in one pass on load and leaves a new tick alone", () => {
    const ticks = Object.fromEntries(guide.steps.map((s, i) => [s.id, { done: true as const, at: OLD + i }]));
    const storage = createMemoryStorage();
    storage.setItem(STORAGE_KEY, JSON.stringify({ schema: 1, activeId: "a", profiles: [profile({ steps: ticks })], guestRouteStyle: "balanced" }));
    setReopenRebuilt(reopenRebuiltSteps);
    setStepPickQuestCatalog(quests);
    try {
      const e = createProfileEngine({ storage });
      const index = read<GuideIndex>("guide_index.json");
      e.setKnownSteps(guide.steps);
      for (let i = 0; i < 3; i++) e.reconcileGuides(index, [guide]);
      const once = e.active()!;
      expect(Object.keys(once.steps).length + (once.reopened?.length ?? 0)).toBe(guide.steps.length);
      const again = reopenRebuiltSteps(once, guide, quests);
      expect(again).toBe(once);
      for (const id of once.reopened ?? []) e.setDone([id], true);
      e.reconcileGuides(index, [guide]);
      expect(Object.keys(e.active()!.steps)).toHaveLength(guide.steps.length);
    } finally {
      setReopenRebuilt(undefined);
      setStepPickQuestCatalog(undefined);
    }
  });
});

describe("the 40-50 rebuild", () => {
  const second = read<Guide>("guides/horde-40-60-01-riverglades-stv.json");
  const id = "h4060:stranglethorn-vale:travel-0a4efd";
  const at = (t: number, over: Partial<Profile> = {}) =>
    !reopenRebuiltSteps(profile({ level: 40, steps: { [id]: { done: true, at: t } }, ...over }), second, quests).steps[id];
  it("reopens ticks from before it, also those newer than the 1-40 rebuild", () => {
    expect(REBUILT_40_50_AT).toBeGreaterThan(REBUILT_AT);
    expect(at(REBUILT_40_50_AT - 1)).toBe(true);
  });
  it("keeps newer ticks and met quests", () => {
    expect(at(REBUILT_40_50_AT + 1)).toBe(false);
    expect(at(REBUILT_40_50_AT - 1, { quests: done(GAINED_QUESTS_40_50[id]!) })).toBe(false);
  });
});
