import { GAINED_QUESTS, OLD_QUEST_STEPS, REBUILT_AT } from "../data/routeRebuild";
import type { Guide, Profile, Step } from "../data/schema";
import { isQuestExcluded, lookupQuest, type QuestLookup } from "../state/questAvailability";
import { matchesFilter } from "../state/visibility";
import { stepActionQuestIds } from "./catchUp";
import { isPastStep } from "./hideQuests";
import { startOf } from "./routeChains";

/** "Mark done" in one go (start at my level, done up to here) gives this many ticks the same time. */
const BULK = 5;

const oldTick = (profile: Profile, id: string): number | undefined => {
  const rec = profile.steps[id];
  return rec && "done" in rec && rec.done && rec.at < REBUILT_AT ? rec.at : undefined;
};

/** The step has a quest this character can take and has never met: not done, skipped or ticked on the old route. */
function hasNewQuest(step: Step, profile: Profile, quests: QuestLookup): boolean {
  const char = { race: profile.race, cls: profile.cls, start: startOf(profile.race, profile.options.start) };
  if (!matchesFilter(step.filter, char)) return false;
  const gained = GAINED_QUESTS[step.id]!;
  const shown = new Set(stepActionQuestIds({ ...step, actions: step.actions.filter((a) => matchesFilter(a.filter, char)) }));
  return gained.some((id) => {
    if (!shown.has(id) || profile.quests[id] === "done" || profile.quests[id] === "skipped") return false;
    const info = lookupQuest(quests, id);
    if (info && isQuestExcluded(info, profile)) return false;
    return !OLD_QUEST_STEPS[id]?.some((s) => oldTick(profile, s) !== undefined || profile.reopened?.includes(s));
  });
}

/**
 * Take back ticks from before the 1-40 rebuild where the step has since gained a quest the player never
 * saw, so hide-completed does not swallow it. Only in the guide the player is in, never behind their
 * level, and never ticks made in bulk. A tick made after the rebuild is newer, so this never undoes it.
 */
export function reopenRebuiltSteps(profile: Profile, guide: Guide, quests: QuestLookup): Pick<Profile, "steps" | "reopened"> {
  const candidates = guide.steps.filter((s) => GAINED_QUESTS[s.id] && oldTick(profile, s.id) !== undefined);
  if (!candidates.length) return profile;
  const sameTime = new Map<number, number>();
  for (const rec of Object.values(profile.steps)) if (rec && "at" in rec) sameTime.set(rec.at, (sameTime.get(rec.at) ?? 0) + 1);
  // Judge every step against the ticks as they were, not as this loop leaves them.
  const reopen = candidates.filter((s) => {
    const at = oldTick(profile, s.id)!;
    // A phone transfer gives every tick the time the profile was added: not a bulk mark.
    const bulk = sameTime.get(at)! >= BULK && at > profile.createdAt;
    return !bulk && !isPastStep(s, profile) && hasNewQuest(s, profile, quests);
  });
  if (!reopen.length) return profile;
  const steps = { ...profile.steps };
  for (const s of reopen) delete steps[s.id];
  return { steps, reopened: [...(profile.reopened ?? []), ...reopen.map((s) => s.id)] };
}
