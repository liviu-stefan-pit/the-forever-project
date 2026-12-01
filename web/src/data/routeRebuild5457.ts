/**
 * The rebuild of 2026-12-01 (route 54-57), same idea as routeRebuild.ts: steps that kept their id and got quests they
 * did not have before. Frozen: never regenerate.
 */

/** Ticks before this are from the old 54-57 route. */
export const REBUILT_54_57_AT = Date.UTC(2026, 11, 1, 11, 46, 20);

/** Step id -> quests the rebuild added to it. */
export const GAINED_QUESTS_54_57: Readonly<Record<string, readonly number[]>> = {
  "h4060:winterspring:a3783": [6029, 6030],
  "h4060:felwood:t5084": [5085],
  "h4060:winterspring:t5085": [5086],
  "h4060:eastern-plaguelands:t5961": [6042],
  "h4060:eastern-plaguelands:t6030": [5211, 5241, 6021, 6030],
  "h4060:winterspring:a92859": [977],
  "h4060:winterspring:t92859": [977],
  "h4060:mount-hyjal:a96830": [97319],
  "h4060:mount-hyjal:a95568": [94479, 95569],
  "h4060:mount-hyjal:c95569": [95568],
  "h4060:mount-hyjal:t95568": [93747, 93759, 94479, 95569, 96796],
  "h4060:mount-hyjal:t96796": [92008, 92594],
  "h4060:mount-hyjal:a91754": [91755],
  "h4060:mount-hyjal:c91755": [91754, 92594, 93747, 93759],
  "h4060:mount-hyjal:t92008": [92009],
  "h4060:mount-hyjal:t92594": [92009],
  "h4060:mount-hyjal:t93759": [90487, 93747, 95611],
  "h4060:mount-hyjal:t91754": [90487, 91755, 91770, 95766],
  "h4060:mount-hyjal:t92959": [91923],
  "h4060:mount-hyjal:a95317": [95320, 95766],
  "h4060:mount-hyjal:c95317": [95318, 95319, 95320],
  "h4060:mount-hyjal:t95317": [95380, 96262],
  "h4060:mount-hyjal:c95380": [95319, 96262],
  "h4060:mount-hyjal:t95380": [95316, 96262],
  "h4060:mount-hyjal:t95316": [94782],
};

/** Quest -> the steps of the old route that had it. */
export const OLD_QUEST_STEPS_54_57: Readonly<Record<number, readonly string[]>> = {
  977: ["h4060:winterspring:a977", "h4060:winterspring:c977", "h4060:winterspring:t977"],
  5085: ["h4060:felwood:a5085", "h4060:winterspring:t5085"],
  5086: ["h4060:winterspring:a5086", "h4060:winterspring:t5086"],
  90487: ["h4060:mount-hyjal:a90487", "h4060:mount-hyjal:t90487"],
  91754: ["h4060:mount-hyjal:a91754", "h4060:mount-hyjal:c91754", "h4060:mount-hyjal:t91754"],
  91755: ["h4060:mount-hyjal:a91755", "h4060:mount-hyjal:c91755", "h4060:mount-hyjal:t91755"],
  91770: ["h4060:mount-hyjal:a91770", "h4060:mount-hyjal:c91770", "h4060:mount-hyjal:t91770"],
  91923: ["h4060:mount-hyjal:a91923", "h4060:mount-hyjal:c91923", "h4060:mount-hyjal:t91923"],
  92008: ["h4060:mount-hyjal:a92008", "h4060:mount-hyjal:t92008"],
  92009: ["h4060:mount-hyjal:a92009", "h4060:mount-hyjal:t92009"],
  92594: ["h4060:mount-hyjal:a92594", "h4060:mount-hyjal:c92594", "h4060:mount-hyjal:t92594"],
  93747: ["h4060:mount-hyjal:a93747", "h4060:mount-hyjal:t93747"],
  93759: ["h4060:mount-hyjal:a93759", "h4060:mount-hyjal:c93759", "h4060:mount-hyjal:t93759"],
  94479: ["h4060:mount-hyjal:a94479", "h4060:mount-hyjal:t94479"],
  94782: ["h4060:mount-hyjal:a94782", "h4060:mount-hyjal:t94782"],
  95316: ["h4060:mount-hyjal:a95316", "h4060:mount-hyjal:t95316"],
  95318: ["h4060:mount-hyjal:a95318", "h4060:mount-hyjal:c95318", "h4060:mount-hyjal:t95318"],
  95319: ["h4060:mount-hyjal:a95319", "h4060:mount-hyjal:c95319", "h4060:mount-hyjal:t95319"],
  95320: ["h4060:mount-hyjal:a95320", "h4060:mount-hyjal:t95320"],
  95380: ["h4060:mount-hyjal:a95380", "h4060:mount-hyjal:c95380", "h4060:mount-hyjal:t95380"],
  95568: ["h4060:mount-hyjal:a95568", "h4060:mount-hyjal:c95568", "h4060:mount-hyjal:t95568"],
  95569: ["h4060:mount-hyjal:a95569", "h4060:mount-hyjal:c95569", "h4060:mount-hyjal:t95569"],
  95611: ["h4060:mount-hyjal:a95611", "h4060:mount-hyjal:t95611"],
  95766: ["h4060:mount-hyjal:a95766", "h4060:mount-hyjal:t95766"],
  96262: ["h4060:mount-hyjal:a96262", "h4060:mount-hyjal:c96262", "h4060:mount-hyjal:t96262"],
  96796: ["h4060:mount-hyjal:a96796", "h4060:mount-hyjal:t96796"],
  97319: ["h4060:mount-hyjal:t97319", "h4060:western-plaguelands:a97319"],
};
