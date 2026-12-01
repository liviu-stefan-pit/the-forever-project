import type { Action, RichText } from "../data/schema";
import { linePlainText } from "./richtext";

export type Goto = Extract<Action, { type: "goto" }>;
export type QuestAction = Extract<Action, { type: "accept" | "turnin" | "complete" | "collect" }>;

/** A quest action whose label the line's own text names; the renderer highlights it in place. */
export interface LineMark {
  label: string;
  action: QuestAction;
}

export interface CardLine {
  line: RichText;
  /** "Rorian the Dayseeker" from "Rorian the Dayseeker: turn in …", shown bold. The line no longer holds it. */
  place?: string;
  /** Waypoints that belong to this line, in route order. */
  ways: Goto[];
  marks: LineMark[];
  /** Objectives done at this line's waypoint that the text doesn't name. Shown only when the log has a count. */
  trailing: QuestAction[];
}

export interface CardModel {
  lines: CardLine[];
  /** Actions the text doesn't cover (trainer, hearth, an accept the text never names): small chips under the lines. */
  extra: Action[];
}

/** Whole-word test on lower-cased text. */
const word = (w: string) => new RegExp(`(?<![a-z])(${w})(?![a-z])`);

/** Non-quest actions the text can already say in words; their chip is dropped when a line does. */
const SAID: Partial<Record<Action["type"], RegExp>> = {
  trainer: word("train[a-z]*"),
  train: word("train[a-z]*"),
  fly: word("fly|flight"),
  fp: word("flight path|flight master|fp"),
  hs: word("hearth[a-z]*"),
  home: word("hearth[a-z]*|bind|inn"),
  vendor: word("buy|sell|vendor|repair"),
};

const PLACE = /^\s*([^:.!?]{2,40}?):\s+(\S.*)$/s;

function isQuestAction(a: Action): a is QuestAction {
  return (a.type === "accept" || a.type === "turnin" || a.type === "complete" || a.type === "collect") && !!a.label;
}

/** Splits the "Place:" prefix off the first segment, unless a quest name starts inside it ("Accept WANTED: Vulgara"). */
function splitPlace(line: RichText, labels: readonly string[]): { place: string; line: RichText } | null {
  const first = line.segments[0];
  if (!first || first.kind === "link" || first.kind === "icon") return null;
  const m = PLACE.exec(first.t);
  if (!m) return null;
  const rest: RichText = { ...line, segments: [{ ...first, t: m[2]! }, ...line.segments.slice(1)] };
  // Every quest the line names must still be there after the prefix ("Aetheen of the Gales: turn in Aetheen of the Gales" is fine).
  const restText = linePlainText(rest).toLowerCase();
  if (labels.some((l) => !restText.includes(l.toLowerCase()))) return null;
  return { place: m[1]!.trim(), line: rest };
}

/** Every "43.5, 8.4" the text prints. Ranges such as "44-58, 9-91" have no single point and don't match. */
function printedPoints(text: string): { x: number; y: number }[] {
  return [...text.matchAll(/(?<![\d.-])(\d{1,3}\.\d+),\s*(\d{1,3}\.\d+)(?![\d-])/g)].map((m) => ({ x: Number(m[1]), y: Number(m[2]) }));
}

/** The text prints an area around the waypoint: "37-43, 40-47", or a whole-number spot such as "44, 20". */
function printsArea(text: string, at: { x: number; y: number }): boolean {
  for (const m of text.matchAll(/(?<![\d.-])(\d{1,3}(?:\.\d+)?)(?:-(\d{1,3}(?:\.\d+)?))?,\s*(\d{1,3}(?:\.\d+)?)(?:-(\d{1,3}(?:\.\d+)?))?(?!\d)/g)) {
    const [x0, x1, y0, y1] = [Number(m[1]), Number(m[2] ?? m[1]), Number(m[3]), Number(m[4] ?? m[3])];
    // Exact points are printedPoints' job.
    if (m[1]!.includes(".") && !m[2] && m[3]!.includes(".") && !m[4]) continue;
    if (at.x >= x0 - 0.8 && at.x <= x1 + 0.8 && at.y >= y0 - 0.8 && at.y <= y1 + 0.8) return true;
  }
  return false;
}

/** The text is rounded to one decimal and now and then a hair off the waypoint. */
const samePoint = (p: { x: number; y: number }, at: { x: number; y: number }) => Math.abs(p.x - at.x) <= 0.11 && Math.abs(p.y - at.y) <= 0.11;

const VERB = /\b(accept|turn (?:it |them )?in|hand (?:it |them )?in)\b/g;

const PRINTED = 1000;
const NAMED = 10;
const RIGHT_VERB = 4;
const WRONG_VERB = -3;
const AREA = 6;
const ERRAND = 2;

/**
 * How well a line fits one quest action: 0 when it doesn't name the quest, more when the verb in front
 * of the name (same sentence) is the action's own, less when it is another one.
 */
function fit(text: string, a: QuestAction): number {
  const label = a.label.toLowerCase();
  let best = 0;
  for (let at = text.indexOf(label); at >= 0; at = text.indexOf(label, at + label.length)) {
    const before = text.slice(0, at);
    const sentence = before.slice(before.search(/[^.!?]*$/));
    const verb = [...sentence.matchAll(VERB)].pop()?.[1];
    const said = !verb ? undefined : verb === "accept" ? "accept" : "turnin";
    const wants = a.type === "accept" || a.type === "turnin" ? a.type : undefined;
    best = Math.max(best, NAMED + (said === undefined ? 0 : said === wants ? RIGHT_VERB : WRONG_VERB));
  }
  // "Beware of Pterrordax: accept Beware of Pterrordax" is the accept, not the hunt.
  if (best === NAMED && a.type !== "accept" && a.type !== "turnin" && text.startsWith(`${label}:`) && text.includes(`accept ${label}`)) best += WRONG_VERB;
  return best;
}

/** A heading over the lines below it ("Optional: A, B and C, in the west", "Town stop 1. Take everything:"). */
function isIntro(texts: readonly string[], i: number): boolean {
  return i === 0 && texts.length > 1 && (/^optional\b/.test(texts[0]!) || /:\s*$/.test(texts[0]!));
}

/**
 * Lays a step out as its own lines. Each waypoint goes on the line that prints its coordinates or, failing
 * that, names the most of the quests done there with the right verb. On a tie it is the first line at or
 * after the previous waypoint's. A step with one waypoint puts it on its first line; anything left goes on
 * the last line. Quest names the text already says are highlighted in place instead of repeated as chips.
 */
export function stepLines(lines: readonly RichText[], actions: readonly Action[]): CardModel {
  const texts = lines.map((l) => linePlainText(l).toLowerCase());
  const points = texts.map(printedPoints);
  const bestLine = (score: (text: string, i: number) => number, from: number) => {
    let home = -1;
    let best = 0;
    texts.forEach((t, i) => {
      const n = score(t, i) - (isIntro(texts, i) ? 1 : 0);
      if (n > best || (n === best && n > 0 && home < from && i >= from)) {
        best = n;
        home = i;
      }
    });
    return home;
  };

  const groups: { goto?: Goto; actions: Action[] }[] = [{ actions: [] }];
  for (const a of actions) {
    if (a.type === "goto") {
      if (!a.hidden) groups.push({ goto: a, actions: [] });
    } else groups[groups.length - 1]!.actions.push(a);
  }
  const gotoCount = groups.length - 1;

  const out: CardLine[] = lines.map((line) => ({ line, ways: [], marks: [], trailing: [] }));
  if (out.length === 0 && gotoCount > 0) out.push({ line: { segments: [] }, ways: [], marks: [], trailing: [] });
  const extra: Action[] = [];

  let cursor = 0;
  // Waypoints that nothing in the text places: they lead to the next one, so they share its line.
  let leading: Goto[] = [];
  const addWay = (to: CardLine, goto: Goto) => {
    // There and back again on one line is still one place.
    if (!to.ways.some((w) => wayKey(w) === wayKey(goto))) to.ways.push(goto);
  };
  for (const g of groups) {
    const quest = g.actions.filter(isQuestAction);
    const errands = g.actions.filter((a) => !isQuestAction(a));
    let home = bestLine((t, i) => {
      const near = points[i]!.filter((p) => g.goto && samePoint(p, g.goto.at)).map((p) => Math.hypot(p.x - g.goto!.at.x, p.y - g.goto!.at.y));
      const printed = near.length ? PRINTED - (Math.min(...near) > 0.072 ? 100 : 0) : 0;
      const said = errands.some((a) => SAID[a.type]?.test(t)) ? ERRAND : 0;
      const area = g.goto && !isIntro(texts, i) && printsArea(t, g.goto.at) ? AREA + (out[i]!.ways.length ? 0 : 1) : 0;
      return printed + area + said + quest.reduce((n, a) => n + fit(t, a), 0);
    }, cursor);
    const unnamed: QuestAction[] = [];
    for (const a of g.actions) {
      if (!isQuestAction(a)) {
        const said = SAID[a.type];
        if (!(said && texts.some((t) => said.test(t)))) extra.push(a);
        continue;
      }
      const i = home >= 0 && texts[home]!.includes(a.label.toLowerCase()) ? home : bestLine((t) => fit(t, a), cursor);
      if (i >= 0) out[i]!.marks.push({ label: a.label, action: a });
      else if (a.type === "complete" || a.type === "collect") unnamed.push(a);
      else extra.push(a);
    }
    if (home >= 0) cursor = home;
    if (!g.goto) {
      if (out.length) out[home >= 0 ? home : 0]!.trailing.push(...unnamed);
      continue;
    }
    if (home < 0 && !g.actions.length && g !== groups[groups.length - 1]) {
      leading.push(g.goto);
      continue;
    }
    if (home < 0) home = gotoCount === 1 ? firstMarkedLine(out) : out.length - 1;
    const to = out[home]!;
    for (const w of leading) addWay(to, w);
    leading = [];
    addWay(to, g.goto);
    to.trailing.push(...unnamed);
  }

  for (const l of out) {
    const split = splitPlace(l.line, l.marks.map((m) => m.label));
    if (split) {
      l.place = split.place;
      l.line = split.line;
    }
  }
  return { lines: out, extra };
}

const wayKey = (g: Goto) => JSON.stringify([g.at, g.filter]);

function firstMarkedLine(lines: readonly CardLine[]): number {
  const i = lines.findIndex((l) => l.marks.length > 0);
  return i >= 0 ? i : 0;
}
