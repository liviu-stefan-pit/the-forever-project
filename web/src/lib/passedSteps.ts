/**
 * Steps the game can't report (training, shopping, travel, grinding) that lie behind the character.
 * A level 22 import never ticked "Train level 14", but has no reason to go back and do it.
 */
import type { Action, Profile, Step } from "../data/schema";
import { flightPathKnown, isQuestBackedStep } from "../state/questProgress";
import { isChainBefore } from "./routeChains";

type XpAction = Extract<Action, { type: "xp" }>;

/** Level the route's XP sim puts a character at on this step. */
export function expectedLevel(step: Step, profile: Profile): number | undefined {
  return step.sim?.[profile.routeStyle]?.level;
}

/** The character was already above this step's level when they joined the guide (import, first sync). */
export function joinedPast(step: Step, profile: Profile): boolean {
  const lv = expectedLevel(step, profile);
  return lv !== undefined && profile.joinedLevel !== undefined && Math.floor(lv) < profile.joinedLevel;
}

export function xpReached(a: XpAction, profile: Profile): boolean {
  const level = profile.level ?? 0;
  if (level !== a.level) return level > a.level;
  return !a.extra || (profile.xp !== undefined && profile.xp >= a.extra);
}

/** The game listed the character's flight paths and this one is not among them: still worth getting. */
export function flightPathMissing(a: Action, profile: Profile): boolean {
  return a.type === "fp" && !!profile.flightPaths?.length && !flightPathKnown(profile, a);
}

/**
 * A step without quests that the character has outgrown. `laterDone`: a quest step further down the
 * same guide is done. Unticking one stores a skip, which keeps it open.
 */
export function isPassedStep(step: Step, profile: Profile, ctx: { slug?: string; laterDone: boolean }): boolean {
  if (!profile.level || isQuestBackedStep(step) || step.dungeon) return false;
  const rec = profile.steps[step.id];
  if (rec && "skipped" in rec) return false;
  // How to get here is never outlevelled: it stays until something further on is done.
  if (step.tags.arrival) return ctx.laterDone || isChainBefore(ctx.slug, profile.current?.guide);
  if (step.actions.some((a) => (a.type === "xp" && !xpReached(a, profile)) || flightPathMissing(a, profile))) return false;
  if (joinedPast(step, profile)) return true;
  const lv = expectedLevel(step, profile);
  if (lv === undefined || profile.level < Math.floor(lv) + 1) return false;
  return ctx.laterDone || isChainBefore(ctx.slug, profile.current?.guide);
}
