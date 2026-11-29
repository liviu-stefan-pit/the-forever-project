import type { QuestInfo, Step } from "../data/schema";
import { lookupQuest, type QuestLookup } from "../state/questAvailability";
import { questXpForPlayer } from "./xp/rules";

/**
 * How far a character has outlevelled a step's quests.
 * `low`: 6–9 levels above the quest (quest XP cut to 80–20%).
 * `gray`: 10+ levels above (quest XP down to 10%): tick it and move on.
 */
export type OutlevelTier = "low" | "gray";

export interface Outlevel {
  tier: OutlevelTier;
  /** Quest XP still paid at the character's level, in percent (100, 80, … 10). */
  xpPercent: number;
  /** Highest quest level on the step (the most generous quest decides). */
  questLevel: number;
  charLevel: number;
}

/** Quests a step works on: accepts, turn-ins and objectives. */
function stepQuests(step: Step, quests: QuestLookup | undefined): QuestInfo[] {
  const out: QuestInfo[] = [];
  const seen = new Set<number>();
  for (const a of step.actions) {
    if (a.type !== "accept" && a.type !== "turnin" && a.type !== "complete" && a.type !== "collect") continue;
    const id = a.questId;
    if (id === undefined || seen.has(id)) continue;
    seen.add(id);
    const info = lookupQuest(quests, id);
    if (info && info.level > 0) out.push(info);
  }
  return out;
}

/**
 * Outlevel tier for a step at `charLevel`, from the game's quest-XP penalty
 * (`questXpForPlayer`). Undefined when the step has no levelled quests, the
 * level is unknown, or the quests still pay full XP. Steps without quests
 * (travel, training, flight paths) are never marked.
 */
export function stepOutlevel(step: Step, charLevel: number | undefined, quests: QuestLookup | undefined): Outlevel | undefined {
  if (charLevel == null || charLevel <= 1) return undefined;
  const qs = stepQuests(step, quests);
  if (!qs.length) return undefined;
  const questLevel = Math.max(...qs.map((q) => q.level));
  const xpPercent = questXpForPlayer(100, questLevel, charLevel);
  if (xpPercent >= 100) return undefined;
  return { tier: xpPercent <= 10 ? "gray" : "low", xpPercent, questLevel, charLevel: Math.floor(charLevel) };
}

export function outlevelLabel(o: Outlevel): string {
  return o.tier === "gray" ? `Outleveled · ${o.xpPercent}% XP` : `Low level · ${o.xpPercent}% XP`;
}

export function outlevelTitle(o: Outlevel): string {
  const gap = o.charLevel - o.questLevel;
  return o.tier === "gray"
    ? `Quest level ${o.questLevel}, you are ${o.charLevel} (${gap} above): it pays ${o.xpPercent}% XP. Safe to tick as done and move on, unless you want it for a chain or a reward.`
    : `Quest level ${o.questLevel}, you are ${o.charLevel} (${gap} above): it pays ${o.xpPercent}% XP. Worth it only if you are already nearby.`;
}
