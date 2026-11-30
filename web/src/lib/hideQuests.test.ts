import { describe, expect, it } from "vitest";
import type { Profile, QuestInfo, Step } from "../data/schema";
import { createProfileEvaluator } from "../state/visibility";
import { hideQuestLines, isGreyStep, questHide } from "./hideQuests";
import { stepLines } from "./stepLines";

const q = (id: number, level: number, over: Partial<QuestInfo> = {}): QuestInfo =>
  ({ id, name: `Quest ${id}`, level, pre: { group: [], single: [] }, exclusiveTo: [], start: [], end: [], ...over }) as unknown as QuestInfo;

// 1 grey, 2 green, 3 grey class quest, 4 -> 5 -> 2 (grey chain into a green quest).
const quests = new Map([q(1, 2), q(2, 18), q(3, 2, { classes: 1 }), q(4, 2, { next: 5 }), q(5, 3, { next: 2 })].map((x) => [x.id, x]));

const profile = (over: Partial<Profile> = {}): Profile =>
  ({ id: "p", name: "P", race: "Orc", cls: "Warrior", level: 20, routeStyle: "balanced", options: { showOptional: true, hideDone: false }, steps: {}, quests: {}, addedQuests: [], schema: 1, ...over }) as Profile;

const step = (ids: number[], more: unknown[] = []): Step =>
  ({
    id: "g:1",
    n: 1,
    tags: {},
    conditions: [],
    text: ids.map((id) => ({ segments: [{ kind: "text", t: `Accept Quest ${id}.` }] })),
    actions: [...ids.map((id) => ({ type: "accept", questId: id, label: `Quest ${id}` })), ...more],
  }) as unknown as Step;

describe("grey steps", () => {
  it("hides a step with only grey quests, at the character's level", () => {
    expect(isGreyStep(step([1]), profile(), quests)).toBe(true);
    expect(isGreyStep(step([1]), profile({ level: 3 }), quests)).toBe(false);
    expect(isGreyStep(step([1]), profile({ level: undefined }), quests)).toBe(false);
  });
  it("keeps a step with a quest still worth doing, a quest in the log, a class quest or a chain opener", () => {
    for (const ids of [[1, 2], [1, 3], [4]]) expect(isGreyStep(step(ids), profile(), quests)).toBe(false);
    const log = profile({ questLog: [{ questId: 1, complete: 0 }] as unknown as Profile["questLog"], questLogSyncedAt: "x" });
    expect(isGreyStep(step([1]), log, quests)).toBe(false);
  });
  it("drops a level 1 class letter", () => {
    const letter = new Map([[9, q(9, 1, { classes: 1 })]]);
    expect(isGreyStep(step([9]), profile(), letter)).toBe(true);
  });
  it("keeps errands and grinds still ahead", () => {
    expect(isGreyStep(step([1], [{ type: "fp", label: "x" }]), profile(), quests)).toBe(false);
    expect(isGreyStep(step([1], [{ type: "xp", level: 21, label: "x" }]), profile(), quests)).toBe(false);
    expect(isGreyStep(step([1], [{ type: "xp", level: 5, label: "x" }]), profile(), quests)).toBe(true);
  });
  it("drops a trainer visit once the character is well past the step, not a missing flight path", () => {
    const at = (level: number, type: string) => ({ ...step([1], [{ type, label: "x" }]), sim: { balanced: { level } } }) as unknown as Step;
    expect(isGreyStep(at(4, "trainer"), profile(), quests)).toBe(true);
    expect(isGreyStep(at(19, "trainer"), profile(), quests)).toBe(false);
    for (const type of ["hs", "home", "fly", "fp"]) expect(isGreyStep(at(4, type), profile(), quests)).toBe(true);
    // The game lists flight paths and "x" is not one of them.
    expect(isGreyStep(at(4, "fp"), profile({ flightPaths: [{ id: 1, name: "Orgrimmar, Durotar" }] }), quests)).toBe(false);
    expect(isGreyStep(at(19, "trainer"), profile({ joinedLevel: 20 }), quests)).toBe(true);
  });
  it("counts done and skipped quests as settled next to a grey one", () => {
    expect(isGreyStep(step([1, 2]), profile({ quests: { 2: "done" } }), quests)).toBe(true);
    expect(questHide(1, profile({ quests: { 1: "skipped" } }), quests)).toBe("done");
  });
  it("hides through the evaluator only while the option is on, and never a done step", () => {
    const ev = (over: object) =>
      createProfileEvaluator({ routeStyle: "balanced", hideGrey: true, isGrey: () => true, ...over });
    expect(ev({}).step(step([1]))).toEqual({ visible: false, reason: "grey" });
    expect(ev({ hideGrey: false }).step(step([1])).visible).toBe(true);
    expect(ev({ isDone: () => true }).step(step([1])).visible).toBe(true);
    expect(ev({}).layoutKey).not.toBe(ev({ hideGrey: false }).layoutKey);
  });
});

describe("hideQuestLines", () => {
  const run = (hide: { done: boolean; grey: boolean }) => {
    const s = step([1, 2, 3]);
    const p = profile({ quests: { 2: "done" } });
    const r = hideQuestLines(stepLines(s.text, s.actions), hide, p, quests);
    return { left: r.model.lines.flatMap((l) => l.marks.map((m) => m.action.questId)), hidden: r.hidden };
  };
  it("takes out grey and completed lines, each by its own option", () => {
    expect(run({ done: false, grey: true })).toEqual({ left: [2, 3], hidden: 1 });
    expect(run({ done: true, grey: false })).toEqual({ left: [1, 3], hidden: 1 });
    expect(run({ done: true, grey: true })).toEqual({ left: [3], hidden: 2 });
  });
  it("drops training and shopping lines from a step behind the character, not the way there", () => {
    const s = { ...step([2]), sim: { balanced: { level: 5 } } } as unknown as Step;
    const text = ["Train your level 4 spells.", "Walk to the bridge and buy water.", "Accept Quest 2."].map((t) => ({ segments: [{ kind: "text", t }] })) as unknown as Step["text"];
    const r = (p: Profile) => hideQuestLines(stepLines(text, s.actions), { done: true, grey: true }, p, quests, s).hidden;
    expect(r(profile({ joinedLevel: 20 }))).toBe(1);
    expect(r(profile({ level: 5 }))).toBe(0);
  });
  it("keeps plain lines and lines that also send you on an errand", () => {
    const s = step([1]);
    const text = [{ segments: [{ kind: "text", t: "Town stop." }] }, { segments: [{ kind: "text", t: "Accept Quest 1, then train." }] }] as unknown as Step["text"];
    expect(hideQuestLines(stepLines(text, s.actions), { done: true, grey: true }, profile(), quests).hidden).toBe(0);
  });
});
