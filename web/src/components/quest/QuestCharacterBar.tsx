import type { QuestInfo } from "../../data/schema";
import { DIFFICULTY_TEXT, hasQuestLevel, questDifficulty, questXpPercent } from "../../lib/questDifficulty";
import { useEngine, useQuestState } from "../../state/progress";
import { useProfileApi } from "../../state/profile";
import type { QuestLookup } from "../../state/questAvailability";
import { markQuestDone, skipQuestWithChain, unskipQuests } from "./skipActions";

const BTN = "inline-flex min-h-touch items-center rounded-sm border px-3 text-sm font-semibold transition";

/** What this quest is to the active character (difficulty, done, in the log, skipped) and the skip / done actions. */
export function QuestCharacterBar({ quest, quests }: { quest: QuestInfo; quests: QuestLookup | undefined }) {
  const engine = useEngine();
  const active = useProfileApi().active;
  const state = useQuestState(quest.id, quests);
  if (!engine || !active) return null;
  const level = active.level;
  const diff = level && hasQuestLevel(quest.level) ? questDifficulty(quest.level, level) : undefined;
  const pct = diff && level ? questXpPercent(quest.level, level) : 100;

  const status =
    state === "done" ? (
      <span className="text-done">✓ Done in your game.</span>
    ) : state === "log" ? (
      <span className="text-bronze-300">In your quest log.</span>
    ) : state === "skipped" ? (
      <span className="text-ash-300">You skipped this quest. Its steps count as finished.</span>
    ) : diff ? (
      <span>
        <span className={`font-semibold ${DIFFICULTY_TEXT[diff]}`}>Level {quest.level}</span>
        {diff === "grey" ? `: grey for you, pays ${pct}% of its XP.` : pct < 100 ? `: pays ${pct}% of its XP at your level.` : ": full XP at your level."}
      </span>
    ) : null;

  return (
    <div data-testid="quest-character-bar" className="flex flex-wrap items-center gap-x-4 gap-y-2 border-b border-stroke px-4 py-2.5 text-sm text-muted">
      {status && <p className="min-w-0 flex-1">{status}</p>}
      {state === "open" && (
        <div className="flex flex-wrap gap-2">
          <button type="button" onClick={() => skipQuestWithChain(engine, quest.id, quests)} className={`${BTN} border-ash-500/60 bg-ash-900/60 text-ash-300 hover:border-ash-400 hover:text-ink`}>
            Skip this quest
          </button>
          <button type="button" onClick={() => markQuestDone(engine, quest.id, quests)} className={`${BTN} border-stroke text-muted hover:border-bronze-400 hover:text-ink`}>
            I already did it
          </button>
        </div>
      )}
      {state === "skipped" && (
        <button type="button" onClick={() => unskipQuests(engine, [quest.id], quests)} className={`${BTN} border-bronze-500/60 text-bronze-300 hover:border-bronze-400 hover:text-ink`}>
          Bring it back
        </button>
      )}
    </div>
  );
}
