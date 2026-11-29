import { grayLevel, questXpForPlayer } from "./xp/rules";

/** The in-game quest-log colour of a quest for a character (Classic rules). */
export type QuestDifficulty = "grey" | "green" | "yellow" | "orange" | "red";

/**
 * Quest-log colour: red 5+ levels above you, orange 3–4, yellow within 2,
 * green down to the grey line, grey at or below `grayLevel` (little XP).
 */
export function questDifficulty(questLevel: number, charLevel: number): QuestDifficulty {
  const d = questLevel - Math.floor(charLevel);
  if (d >= 5) return "red";
  if (d >= 3) return "orange";
  if (d >= -2) return "yellow";
  if (questLevel > grayLevel(Math.floor(charLevel))) return "green";
  return "grey";
}

/** Percent of the quest's XP still paid at this level (WoW Forever outlevel penalty). */
export function questXpPercent(questLevel: number, charLevel: number): number {
  return questXpForPlayer(100, questLevel, charLevel);
}

/** Tailwind text colour per difficulty (tokens `qd-*` in tailwind.config.js). */
export const DIFFICULTY_TEXT: Record<QuestDifficulty, string> = {
  grey: "text-qd-grey",
  green: "text-qd-green",
  yellow: "text-qd-yellow",
  orange: "text-qd-orange",
  red: "text-qd-red",
};

export const DIFFICULTY_LABEL: Record<QuestDifficulty, string> = {
  grey: "grey: little XP",
  green: "green: easy",
  yellow: "yellow: your level",
  orange: "orange: hard",
  red: "red: too hard",
};

/** A usable level: the quest data uses 0 / -1 for "scales with you". */
export function hasQuestLevel(level: number | undefined): level is number {
  return typeof level === "number" && level > 0;
}
