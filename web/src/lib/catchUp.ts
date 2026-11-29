import type { Profile, QuestInfo, Step } from "../data/schema";
import { lookupQuest, questAvailability, type QuestLookup } from "../state/questAvailability";
import { CLASS_MASK } from "../state/raceClassMask";
import { hasQuestLevel, questDifficulty } from "./questDifficulty";

/** Quests a step works on: accepts, turn-ins and objectives (not bonus suggestions). */
export function stepActionQuestIds(step: Step): number[] {
  const ids: number[] = [];
  for (const a of step.actions) {
    if ((a.type === "accept" || a.type === "turnin" || a.type === "complete" || a.type === "collect") && a.questId !== undefined) {
      if (!ids.includes(a.questId)) ids.push(a.questId);
    }
  }
  return ids;
}

export type QuestState = "done" | "log" | "skipped" | "open";

/** Done in game beats the quest log, which beats a skip. */
export function questState(profile: Profile, id: number, quests: QuestLookup | undefined): QuestState {
  const rec = profile.quests[id];
  if (rec === "done") return "done";
  const avail = questAvailability(id, profile, quests);
  if (avail === "in_log" || avail === "ready") return "log";
  if (rec === "skipped") return "skipped";
  return "open";
}

const ALL_CLASSES = Object.values(CLASS_MASK).reduce((a, b) => a + b, 0);

/** A quest only some classes get (class letters, spell and totem quests). */
export function isClassQuest(info: QuestInfo): boolean {
  return !!info.classes && info.classes !== ALL_CLASSES;
}

function eachQuest(quests: QuestLookup, fn: (q: QuestInfo) => void): void {
  if (quests instanceof Map) quests.forEach(fn);
  else Object.values(quests as Readonly<Record<number, QuestInfo>>).forEach(fn);
}

/** Quests that need `id` first (directly or further down the chain). */
export function followUps(id: number, quests: QuestLookup | undefined): number[] {
  if (!quests) return [];
  const byPre = new Map<number, number[]>();
  eachQuest(quests, (q) => {
    // One of several alternatives (`single`) does not lock the follow-up on its own.
    for (const p of [...q.pre.group, ...(q.pre.single.length === 1 ? q.pre.single : [])]) {
      const list = byPre.get(p) ?? [];
      list.push(q.id);
      byPre.set(p, list);
    }
  });
  const out: number[] = [];
  const queue = [id];
  while (queue.length) {
    const cur = queue.shift()!;
    for (const next of byPre.get(cur) ?? []) {
      if (next !== id && !out.includes(next)) {
        out.push(next);
        queue.push(next);
      }
    }
  }
  return out;
}

export interface CatchUpPlan {
  /** Every quest the visible steps work on. */
  all: number[];
  done: number[];
  inLog: number[];
  skipped: number[];
  /** Open grey quests the catch-up would skip (class quests and chain openers kept). */
  grey: number[];
}

/**
 * What catch-up sees in a guide for a character: quests done in game, in the log, already
 * skipped, and the open grey ones it offers to skip. A grey quest is kept when it is a class
 * quest or opens a chain whose next quest is not grey.
 */
export function catchUpPlan(steps: readonly Step[], profile: Profile, quests: QuestLookup | undefined): CatchUpPlan {
  const plan: CatchUpPlan = { all: [], done: [], inLog: [], skipped: [], grey: [] };
  const level = profile.level;
  for (const s of steps) {
    for (const id of stepActionQuestIds(s)) {
      if (plan.all.includes(id)) continue;
      plan.all.push(id);
      const st = questState(profile, id, quests);
      if (st === "done") plan.done.push(id);
      else if (st === "log") plan.inLog.push(id);
      else if (st === "skipped") plan.skipped.push(id);
      else if (level) {
        const info = lookupQuest(quests, id);
        if (!info || !hasQuestLevel(info.level) || questDifficulty(info.level, level) !== "grey") continue;
        if (isClassQuest(info)) continue;
        const next = info.next !== undefined ? lookupQuest(quests, info.next) : undefined;
        if (next && hasQuestLevel(next.level) && questDifficulty(next.level, level) !== "grey") continue;
        plan.grey.push(id);
      }
    }
  }
  return plan;
}
