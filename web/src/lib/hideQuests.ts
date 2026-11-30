/** What "Hide completed" and "Hide grey quests" take off a guide page. */
import type { Action, Profile, Step } from "../data/schema";
import { isQuestExcluded, lookupQuest, type QuestLookup } from "../state/questAvailability";
import { isGreyQuest, questState, stepActionQuestIds } from "./catchUp";
import { expectedLevel, flightPathMissing, joinedPast } from "./passedSteps";
import type { CardModel } from "./stepLines";

/** Errands worth keeping a step on the page for, even when every quest in it is grey. */
const ERRANDS: ReadonlySet<Action["type"]> = new Set<Action["type"]>(["fp", "fly", "home", "hs", "trainer", "train", "vendor", "zone"]);

const CHORES: ReadonlySet<Action["type"]> = new Set<Action["type"]>(["trainer", "train", "vendor", "home"]);

/** Errands only matter around the step's own level (the spells of a level 4 stop, a bag sale, a hearth). */
const PAST_LEVELS = 3;

/** The character joined above this step or has outgrown it. */
export function isPastStep(step: Step, profile: Profile): boolean {
  const expected = expectedLevel(step, profile);
  if (!profile.level || expected === undefined) return false;
  return joinedPast(step, profile) || profile.level >= expected + PAST_LEVELS;
}

const ERRAND_TEXT = /\b(train\w*|fly|flight|hearth\w*|bind|inn|buy|sell|vendor|repair)\b/i;

const CHORE_TEXT = /\b(train\w*|buy|sell|vendor|repair)\b/i;
const TRAVEL_TEXT = /\b(fly|flight|hearth\w*|bind|zeppelin|boat|run|go|walk|take|kill|loot)\b/i;

export type QuestHide = "done" | "grey" | null;

/** `done` = finished, skipped or not for this character; `grey` = open but below the character's level. */
export function questHide(id: number, profile: Profile, quests: QuestLookup | undefined): QuestHide {
  const st = questState(profile, id, quests);
  if (st === "done" || st === "skipped") return "done";
  const info = lookupQuest(quests, id);
  if (info && isQuestExcluded(info, profile)) return "done";
  return isGreyQuest(id, profile, quests) ? "grey" : null;
}

/** Nothing left in the step but grey quests: no open quest, errand or grind the character still needs. */
export function isGreyStep(step: Step, profile: Profile, quests: QuestLookup | undefined): boolean {
  const level = profile.level;
  if (!level) return false;
  const ids = stepActionQuestIds(step);
  if (!ids.length) return false;
  const past = isPastStep(step, profile);
  const needed = step.actions.some((a) => {
    if (a.type === "xp") return a.level > level;
    return ERRANDS.has(a.type) && (!past || flightPathMissing(a, profile));
  });
  if (needed) return false;
  const kinds = ids.map((id) => questHide(id, profile, quests));
  return kinds.every((k) => k !== null) && kinds.includes("grey");
}

/**
 * The card without the lines and chips whose quests are all hidden. Lines without a quest stay, and so
 * does a line that also sends the player on an errand, unless `step` is behind the character: then
 * its shopping and training lines go too. `hidden` counts what was taken out.
 */
export function hideQuestLines(
  model: CardModel,
  hide: { done: boolean; grey: boolean },
  profile: Profile,
  quests: QuestLookup | undefined,
  step?: Step,
): { model: CardModel; hidden: number } {
  const gone = (id: number | undefined) => {
    if (id === undefined) return false;
    const k = questHide(id, profile, quests);
    return (k === "done" && hide.done) || (k === "grey" && hide.grey);
  };
  const past = hide.done && !!step && isPastStep(step, profile);
  const lines = model.lines.filter((l) => {
    const text = l.line.segments.map((s) => ("t" in s ? s.t : "")).join("");
    if (past && !l.marks.length && !l.trailing.length && CHORE_TEXT.test(text) && !TRAVEL_TEXT.test(text)) return false;
    const acts = [...l.marks.map((m) => m.action), ...l.trailing];
    if (!l.marks.length || !acts.every((a) => gone(a.questId))) return true;
    return !past && ERRAND_TEXT.test(text);
  });
  const extra = model.extra.filter((a) => !((a.type === "accept" || a.type === "turnin") && gone(a.questId)) && !(past && CHORES.has(a.type)));
  const hidden = model.lines.length - lines.length + (model.extra.length - extra.length);
  return hidden ? { model: { lines, extra }, hidden } : { model, hidden: 0 };
}
