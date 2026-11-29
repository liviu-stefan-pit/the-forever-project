import { describe, expect, it } from "vitest";
import type { Profile, QuestInfo, Step } from "../data/schema";
import { applySetQuestsSkipped, applyToggle, isStepDone, stepStatus } from "../state/questProgress";
import { catchUpPlan, catchUpPlanFor, followUps, questState, routeQuestIds } from "./catchUp";
import { questDifficulty, questXpPercent } from "./questDifficulty";
import { withSettledRuns } from "../components/guide/ZoneSection";

function profile(partial: Partial<Profile> = {}): Profile {
  return {
    id: "p1", name: "Thrall", race: "Orc", cls: "Warrior", routeStyle: "balanced",
    options: { showOptional: true, hideDone: false }, steps: {}, quests: {}, addedQuests: [],
    createdAt: 1, updatedAt: 1, schema: 1, ...partial,
  };
}
const step = (id: string, actions: Step["actions"]): Step => ({ id, n: 1, tags: {}, text: [], actions, conditions: [] });
const q = (id: number, level: number, extra: Partial<QuestInfo> = {}) =>
  ({ id, name: `Q${id}`, level, reqLevel: 1, races: 0, classes: 0, custom: false, start: [], end: [], objectivesText: [], objectives: [],
     pre: { group: [], single: [] }, exclusiveTo: [], repeatable: false, ...extra }) as QuestInfo;

// Sen'jin-like town stop: a grey hand-in, two greys to take, one green, a class quest.
const quests = new Map<number, QuestInfo>([
  [805, q(805, 5)],
  [96821, q(96821, 6)],
  [818, q(818, 7)],
  [900, q(900, 4, { classes: 1 })],
  [901, q(901, 5, { next: 902 })],
  [902, q(902, 11, { pre: { group: [901], single: [] } })],
  [903, q(903, 5)],
  [904, q(904, 6, { pre: { group: [903], single: [] } })],
  [905, q(905, 7, { pre: { group: [], single: [903, 805] } })],
]);
const stop = step("g:32", [
  { type: "turnin", questId: 805, label: "Report to Sen'jin Village" },
  { type: "accept", questId: 96821, label: "Legging It" },
  { type: "accept", questId: 818, label: "A Solvent Spirit" },
  { type: "accept", questId: 900, label: "Class letter" },
  { type: "accept", questId: 901, label: "Chain opener" },
]);

describe("questDifficulty", () => {
  it("uses the quest-log colours", () => {
    expect(questDifficulty(17, 12)).toBe("red");
    expect(questDifficulty(15, 12)).toBe("orange");
    expect(questDifficulty(10, 12)).toBe("yellow");
    expect(questDifficulty(7, 12)).toBe("green");
    expect(questDifficulty(6, 12)).toBe("grey");
    expect(questXpPercent(4, 12)).toBe(40);
  });
});

describe("catchUpPlan", () => {
  it("offers the open grey quests and keeps class quests and chain openers", () => {
    const plan = catchUpPlan([stop], profile({ level: 12 }), quests);
    expect(plan.grey).toEqual([805, 96821]);
  });

  it("never offers quests done in game or in the log", () => {
    const p = profile({
      level: 12,
      quests: { 805: "done" },
      questLogSyncedAt: "2026-11-29",
      questLog: [{ questId: 96821, complete: 0 }] as Profile["questLog"],
    });
    const plan = catchUpPlan([stop], p, quests);
    expect(plan.done).toEqual([805]);
    expect(plan.inLog).toEqual([96821]);
    expect(plan.grey).toEqual([]);
  });
});

describe("skipping", () => {
  it("a skipped quest resolves its step and never blocks", () => {
    const st = step("g:x", [{ type: "turnin", questId: 805, label: "Report" }]);
    const p = applySetQuestsSkipped(profile(), [805], true, 2);
    expect(isStepDone(p, st.id, () => [], st, quests)).toBe(true);
    expect(stepStatus(p, st, () => [], quests).status).toBe("done");
  });

  it("game done beats a skip and bringing back leaves done alone", () => {
    const p = profile({ quests: { 805: "done" } });
    expect(applySetQuestsSkipped(p, [805], true, 2)).toBe(p);
    expect(questState(p, 805, quests)).toBe("done");
  });

  it("unticking a card resolved by skips brings its quests back", () => {
    const st = step("g:x", [{ type: "accept", questId: 805, label: "Report" }]);
    const p = applySetQuestsSkipped(profile(), [805], true, 2);
    const next = applyToggle(p, st.id, st, { stepsForQuest: () => [], now: 3, quests });
    expect(next.quests[805]).toBeUndefined();
    expect(isStepDone(next, st.id, () => [], st, quests)).toBe(false);
  });

  it("ticking a card does not turn a skipped hand-in into done", () => {
    const st = step("g:x", [
      { type: "turnin", questId: 805, label: "Report" },
      { type: "turnin", questId: 818, label: "Solvent" },
    ]);
    const p = applySetQuestsSkipped(profile(), [805], true, 2);
    const next = applyToggle(p, st.id, st, { stepsForQuest: () => [], now: 3, quests });
    expect(next.quests).toEqual({ 805: "skipped", 818: "done" });
  });

  it("follow-ups need the skipped quest; one of several alternatives does not lock", () => {
    expect(followUps(903, quests)).toEqual([904]);
    expect(followUps(901, quests)).toEqual([902]);
  });
});

describe("withSettledRuns", () => {
  const g = (id: string) => ({ kind: "group" as const, group: { key: id, main: step(id, []), companions: [] } });
  const hidden = { kind: "hidden" as const, key: "h", steps: [step("h1", [])] };
  it("folds two or more settled cards, swallowing hidden rows between them", () => {
    const items = [g("a"), hidden, g("b"), g("c"), hidden, g("d")];
    const settled = (s: Step) => (s.id === "a" || s.id === "b" ? "skip" : s.id === "d" ? "done" : null);
    const out = withSettledRuns(items, settled);
    expect(out.map((i) => i.kind)).toEqual(["settled", "group", "hidden", "group"]);
  });
});

describe("routeQuestIds", () => {
  it("collects the quests of every guide on the chain, both routes, from the index and quest-steps", () => {
    const entries = [
      { slug: "durotar-1-12", stepIds: ["durotar-1-12:1", "durotar-1-12:2"] },
      { slug: "barrens-12-20", stepIds: ["barrens-12-20:1"] },
      { slug: "mulgore-1-12", stepIds: ["mulgore-1-12:1"] },
    ];
    const qs = new Map<number, string[]>([
      [1, ["durotar-1-12:2"]],
      [2, ["barrens-12-20:1"]],
      [3, ["mulgore-1-12:1"]],
    ]);
    expect(routeQuestIds(["durotar-1-12", "barrens-12-20"], entries, qs)).toEqual([1, 2]);
  });

  it("leaves out quests the race or class can't take", () => {
    const qmap = new Map<number, QuestInfo>([[1, q(1, 2, { races: 32 })], [2, q(2, 2)]]);
    expect(catchUpPlanFor([1, 2], profile({ level: 20 }), qmap).grey).toEqual([2]);
  });
});
