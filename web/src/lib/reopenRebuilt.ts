import { GAINED_QUESTS, OLD_QUEST_STEPS, REBUILT_AT } from "../data/routeRebuild";
import { GAINED_QUESTS_40_50, OLD_QUEST_STEPS_40_50, REBUILT_40_50_AT } from "../data/routeRebuild4050";
import { GAINED_QUESTS_50_54, OLD_QUEST_STEPS_50_54, REBUILT_50_54_AT } from "../data/routeRebuild5054";
import { GAINED_QUESTS_54_57, OLD_QUEST_STEPS_54_57, REBUILT_54_57_AT } from "../data/routeRebuild5457";
import { GAINED_QUESTS_57_60, OLD_QUEST_STEPS_57_60, REBUILT_57_60_AT } from "../data/routeRebuild5760";
import type { Guide, Profile, Step } from "../data/schema";
import { isQuestExcluded, lookupQuest, type QuestLookup } from "../state/questAvailability";
import { matchesFilter } from "../state/visibility";
import { stepActionQuestIds } from "./catchUp";
import { isPastStep } from "./hideQuests";
import { startOf } from "./routeChains";

/** "Mark done" in one go (start at my level, done up to here) gives this many ticks the same time. */
const BULK = 5;

/** One rebuild of a part of the route. No two share a step. */
interface Rebuild {
  at: number;
  gained: Readonly<Record<string, readonly number[]>>;
  oldSteps: Readonly<Record<number, readonly string[]>>;
}

const REBUILDS: readonly Rebuild[] = [
  { at: REBUILT_AT, gained: GAINED_QUESTS, oldSteps: OLD_QUEST_STEPS },
  { at: REBUILT_40_50_AT, gained: GAINED_QUESTS_40_50, oldSteps: OLD_QUEST_STEPS_40_50 },
  { at: REBUILT_50_54_AT, gained: GAINED_QUESTS_50_54, oldSteps: OLD_QUEST_STEPS_50_54 },
  { at: REBUILT_54_57_AT, gained: GAINED_QUESTS_54_57, oldSteps: OLD_QUEST_STEPS_54_57 },
  { at: REBUILT_57_60_AT, gained: GAINED_QUESTS_57_60, oldSteps: OLD_QUEST_STEPS_57_60 },
];

const rebuildOf = (stepId: string): Rebuild | undefined => REBUILDS.find((r) => r.gained[stepId]);

const oldTick = (profile: Profile, id: string, rebuild: Rebuild): number | undefined => {
  const rec = profile.steps[id];
  return rec && "done" in rec && rec.done && rec.at < rebuild.at ? rec.at : undefined;
};

/** The step has a quest this character can take and has never met: not done, skipped or ticked on the old route. */
function hasNewQuest(step: Step, profile: Profile, quests: QuestLookup, rebuild: Rebuild): boolean {
  const char = { race: profile.race, cls: profile.cls, start: startOf(profile.race, profile.options.start) };
  if (!matchesFilter(step.filter, char)) return false;
  const gained = rebuild.gained[step.id]!;
  const shown = new Set(stepActionQuestIds({ ...step, actions: step.actions.filter((a) => matchesFilter(a.filter, char)) }));
  return gained.some((id) => {
    if (!shown.has(id) || profile.quests[id] === "done" || profile.quests[id] === "skipped") return false;
    const info = lookupQuest(quests, id);
    if (info && isQuestExcluded(info, profile)) return false;
    return !rebuild.oldSteps[id]?.some((s) => oldTick(profile, s, rebuild) !== undefined || profile.reopened?.includes(s));
  });
}

/**
 * Take back ticks from before a rebuild (1-40, 40-50, 50-54, 54-57, 57-60) where the step has since gained a quest the player never
 * saw, so hide-completed does not swallow it. Only in the guide the player is in, never behind their
 * level, and never ticks made in bulk. A tick made after the rebuild is newer, so this never undoes it.
 */
export function reopenRebuiltSteps(profile: Profile, guide: Guide, quests: QuestLookup): Pick<Profile, "steps" | "reopened"> {
  const candidates = guide.steps.flatMap((step) => {
    const rebuild = rebuildOf(step.id);
    const at = rebuild && oldTick(profile, step.id, rebuild);
    return rebuild && at !== undefined ? [{ step, rebuild, at }] : [];
  });
  if (!candidates.length) return profile;
  const sameTime = new Map<number, number>();
  for (const rec of Object.values(profile.steps)) if (rec && "at" in rec) sameTime.set(rec.at, (sameTime.get(rec.at) ?? 0) + 1);
  // Judge every step against the ticks as they were, not as this loop leaves them.
  const reopen = candidates.filter(({ step, rebuild, at }) => {
    // A phone transfer gives every tick the time the profile was added: not a bulk mark.
    const bulk = sameTime.get(at)! >= BULK && at > profile.createdAt;
    return !bulk && !isPastStep(step, profile) && hasNewQuest(step, profile, quests, rebuild);
  });
  if (!reopen.length) return profile;
  const steps = { ...profile.steps };
  for (const { step } of reopen) delete steps[step.id];
  return { steps, reopened: [...(profile.reopened ?? []), ...reopen.map(({ step }) => step.id)] };
}
