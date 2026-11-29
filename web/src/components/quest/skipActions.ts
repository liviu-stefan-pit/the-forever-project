import { followUps, questState } from "../../lib/catchUp";
import type { ProfileEngine } from "../../state/profileStore";
import { lookupQuest, type QuestLookup } from "../../state/questAvailability";
import { showToast } from "../ui/Toast";

const nameOf = (id: number, quests: QuestLookup | undefined) => lookupQuest(quests, id)?.name ?? `Quest ${id}`;

/**
 * Skip a quest and the open follow-ups that need it (they can't be picked up without it).
 * Quests done in game or in the log are left alone. The toast offers Undo.
 */
export function skipQuestWithChain(engine: ProfileEngine, id: number, quests: QuestLookup | undefined): void {
  const profile = engine.progressProfile();
  const chain = followUps(id, quests).filter((q) => questState(profile, q, quests) === "open");
  const ids = [id, ...chain];
  engine.setQuestsSkipped(ids, true);
  const also = chain.length ? ` and ${chain.length === 1 ? nameOf(chain[0]!, quests) : `${chain.length} follow-ups`}` : "";
  showToast(`Skipped ${nameOf(id, quests)}${also}`, () => engine.setQuestsSkipped(ids, false));
}

export function unskipQuests(engine: ProfileEngine, ids: readonly number[], quests: QuestLookup | undefined): void {
  engine.setQuestsSkipped(ids, false);
  showToast(ids.length === 1 ? `${nameOf(ids[0]!, quests)} is back` : `${ids.length} quests are back`, () => engine.setQuestsSkipped(ids, true));
}

export function markQuestDone(engine: ProfileEngine, id: number, quests: QuestLookup | undefined): void {
  const before = engine.progressProfile().quests[id];
  engine.markQuestsDone([id]);
  showToast(`Marked ${nameOf(id, quests)} done`, () => {
    // Undo puts the quest back the way it was (open or skipped).
    engine.setQuestsSkipped([id], false);
    const p = engine.progressProfile();
    if (p.quests[id] === "done") engine.unmarkQuestsDone([id], before === "skipped");
  });
}
