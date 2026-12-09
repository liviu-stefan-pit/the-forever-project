import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { describe, expect, it } from "vitest";
import type { Guide, Step } from "../../contracts/schema.ts";
import { isRebuilt, NOT_REBUILT } from "../src/lib/routeBuild.ts";
import { ROUTE_CHAINS } from "../src/lib/routeChains.ts";
import type { QuestDb } from "./build-data.ts";
import {
  ADDON_CHAINS,
  ADDON_PACKS,
  alignText,
  buildAddonData,
  classTrainers,
  trainersAt,
  dungeonId,
  ADDON_ROOT,
  CODE_TEXTS,
  codeText,
  packText,
  unpackText,
  encodeFilter,
  mobsOf,
  areasOf,
  npcsOf,
  questMeta,
  generatedText,
  luaString,
  packFromGuide,
  HANDOFF,
  packLua,
  placeOf,
  TOC_GUIDES,
  tocWithGuides,
  outputFiles,
  renderFiles,
  staleFiles,
  stepNotes,
  unbatchStep,
  type QuestFacts,
  type QuestLookup,
} from "./build-addon-data.ts";

const fixture = JSON.parse(
  readFileSync(new URL("../../contracts/fixtures/forever-guide/tirisfal-steps.json", import.meta.url), "utf8"),
) as { steps: Step[]; quests: Record<string, QuestFacts> };
const lookup: QuestLookup = (id) => fixture.quests[String(id)];
const step = (id: string) => structuredClone(fixture.steps.find((s) => s.id === id)!);

const goto = (x: number, y: number) => ({ type: "goto" as const, at: { mapId: 1420, x, y, zone: "Tirisfal Glades", exact: true } });
const line = (t: string) => ({ segments: [{ t }] });
function synthetic(id: string, text: string[], actions: Step["actions"]): Step {
  return { id, n: 1, tags: {}, text: text.map(line), actions, conditions: [] };
}

describe("unbatching a town stop (tirisfal-1-12:044, Brill)", () => {
  const warnings: string[] = [];
  const { head, tasks } = unbatchStep(step("tirisfal-1-12:044"), lookup, warnings);

  it("cuts one task per goto, keeping the site step id and a 1-based index", () => {
    expect(tasks).toHaveLength(11);
    expect(tasks.map((t) => t.stepId)).toEqual(Array(11).fill("tirisfal-1-12:044"));
    expect(tasks.map((t) => t.idx)).toEqual([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]);
    expect(tasks.map((t) => [t.map, t.x, t.y])).toEqual([
      [1420, 61.72, 52.05],
      [1420, 60.59, 51.76],
      [1420, 60.6, 52.3],
      [1420, 58.2, 51.45],
      [1420, 58.47, 51.39],
      [1420, 59.45, 52.4],
      [1420, 61.26, 50.84],
      [1420, 57.44, 48.85],
      [1420, 61.75, 51.44],
      [1420, 61.82, 52.83],
      [1420, 61.82, 52.83],
    ]);
  });

  it("encodes the actions of each stop", () => {
    expect(tasks[0]!.actions).toEqual([["H", "Brill"], ["T", 8]]);
    expect(tasks[1]!.actions).toEqual([["T", 383], ["A", 427], ["A", 99134], ["A", 99141]]);
    expect(tasks[2]!.actions).toEqual([["C", 99134, 1]]);
    expect(tasks[9]!.actions).toEqual([["R"]]); // First Aid
    expect(tasks[10]!.actions).toEqual([["L", 0, 1]]); // the class trainer, a task of its own
  });

  it("gives each NPC its own text line and keeps the heading", () => {
    expect(head?.heading).toBe("Town stop 1, Brill (level ~6). Take everything here before going out:");
    expect(tasks[0]!.text).toBe("Innkeeper Renee: set your hearthstone, turn in A Rogue's Deal.");
    expect(tasks[1]!.text).toMatch(/^Executor Zygand: turn in Vital Intelligence/);
    expect(tasks[2]!.text).toMatch(/^Discipline: use the item on 5 Deathguards/);
    expect(tasks[3]!.text).toMatch(/^Deathguard Dillinger: accept A Putrid Task/);
    expect(tasks[7]!.text).toMatch(/^Junior Apothecary Holland/);
  });

  it("lets two NPCs share a line and keeps a line with no location as a note, with a warning", () => {
    // "William Pickman: … Nurse Neela: learn First Aid." covers two gotos; "Train your level 6 spells." has none.
    expect(tasks[8]!.text).toBe(tasks[9]!.text);
    expect(tasks[9]!.text).toMatch(/Nurse Neela: learn First Aid/);
    expect(head?.notes).toBe("Train your level 6 spells.");
    expect(warnings).toEqual(["text-order: tirisfal-1-12:044: lines do not name their locations in order; 1 line(s) kept as notes"]);
  });

  it("sorts stops and field objectives into kinds", () => {
    expect(tasks.map((t) => t.kind)).toEqual(["stop", "stop", "field", "stop", "stop", "stop", "stop", "stop", "stop", "stop", "stop"]);
  });

  it("keeps filter and simulated level on every task", () => {
    expect(tasks[0]!.filter).toEqual({ any: [["r:Undead"]] });
    expect(tasks[0]!.sim).toBe(6.21);
  });
});

describe("unbatching a field trip (tirisfal-1-12:024, Deathknell)", () => {
  const warnings: string[] = [];
  const { head, tasks } = unbatchStep(step("tirisfal-1-12:024"), lookup, warnings);

  it("makes one field task per area, matched to its line by objective names", () => {
    expect(tasks.map((t) => [t.idx, t.kind, t.x, t.y])).toEqual([
      [1, "field", 33, 61.6],
      [2, "field", 36.2, 62.5],
      [3, "field", 29, 64.1],
    ]);
    expect(head?.heading).toBe("Graveyard and the edges of Deathknell, all in one loop:");
    expect(tasks[0]!.text).toMatch(/Rattlecage Skeletons/);
    expect(tasks[1]!.text).toMatch(/Scavenger Paws/);
    expect(tasks[2]!.text).toMatch(/Duskbat Wings/);
    expect(warnings).toEqual([]);
  });

  it("has no dependencies: the areas can be done in any order", () => {
    expect(tasks.map((t) => t.deps)).toEqual([[], [], []]);
  });
});

describe("dependency edges inside a step", () => {
  it("objective and turn-in depend on the accept of the same quest", () => {
    const { tasks } = unbatchStep(step("tirisfal-1-12:044"), lookup, []);
    // 044.3 completes Discipline and 044.4 does Patience's objective: both accepted at 044.2 (Executor Zygand).
    expect(tasks.map((t) => t.deps)).toEqual([[], [], [2], [2], [], [], [], [], [], [], []]);
  });

  it("an accept depends on the task that turns in its QuestieDB prerequisite (pre.single and pre.group)", () => {
    const quests: QuestLookup = (id) =>
      ({
        1: { name: "First" },
        2: { name: "Second", pre: { single: [1] } },
        3: { name: "Third", pre: { group: [2] } },
        4: { name: "Fourth" },
      })[id];
    const s = synthetic("t:1", ["Heading", "Ana: turn in First.", "Bo: accept Second, Fourth.", "Ana: turn in Second, accept Third."], [
      goto(10, 10),
      { type: "turnin", questId: 1, label: "First" },
      goto(20, 20),
      { type: "accept", questId: 2, label: "Second" },
      { type: "accept", questId: 4, label: "Fourth" },
      goto(10, 11),
      { type: "turnin", questId: 2, label: "Second" },
      { type: "accept", questId: 3, label: "Third" },
    ]);
    const warnings: string[] = [];
    const { tasks } = unbatchStep(s, quests, warnings);
    expect(tasks.map((t) => t.deps)).toEqual([[], [1], [2]]);
    expect(warnings).toEqual([]);
  });

  it("a turn-in depends on the objective task of the same quest", () => {
    const s = synthetic("t:2", ["Heading", "Field: kill the boars.", "Ana: turn in Boars."], [
      goto(10, 10),
      { type: "complete", questId: 5, objective: 1, label: "Boar" },
      goto(20, 20),
      { type: "turnin", questId: 5, label: "Boars" },
    ]);
    const { tasks } = unbatchStep(s, (id) => (id === 5 ? { name: "Boars", objectives: ["Boar"] } : undefined), []);
    expect(tasks.map((t) => t.deps)).toEqual([[], [1]]);
  });

  it("text that says 'after' keeps the authored order", () => {
    const s = synthetic("t:3", ["Heading", "Ana: accept First.", "Bo, after that: accept Fourth."], [
      goto(10, 10),
      { type: "accept", questId: 1, label: "First" },
      goto(20, 20),
      { type: "accept", questId: 4, label: "Fourth" },
    ]);
    const { tasks } = unbatchStep(s, () => undefined, []);
    expect(tasks.map((t) => t.deps)).toEqual([[], [1]]);
  });

  it("warns when a prerequisite is turned in at a later task of the same step", () => {
    const s = synthetic("t:4", ["Heading", "Bo: accept Second.", "Ana: turn in First."], [
      goto(10, 10),
      { type: "accept", questId: 2, label: "Second" },
      goto(20, 20),
      { type: "turnin", questId: 1, label: "First" },
    ]);
    const warnings: string[] = [];
    const { tasks } = unbatchStep(s, (id) => (id === 2 ? { name: "Second", pre: { single: [1] } } : { name: "First" }), warnings);
    expect(tasks.map((t) => t.deps)).toEqual([[], []]);
    expect(warnings).toEqual(["deps: t:4: task 1 accepts 2 whose prerequisite 1 is turned in at task 2, which comes later"]);
  });
});

describe("packs and hand-off", () => {
  it("takes every rebuilt pack of every chain, in play order, and hands off to the first one that is not", () => {
    const rebuilt = new Set(ROUTE_CHAINS.flatMap((c) => c.packs.balanced).filter(isRebuilt));
    expect(rebuilt.size).toBeGreaterThan(0);
    expect(ADDON_PACKS).toHaveLength(rebuilt.size);
    expect(new Set(ADDON_PACKS)).toEqual(rebuilt);
    for (const c of ROUTE_CHAINS) {
      const mine = ADDON_CHAINS.find((x) => x.start === c.packs.balanced[0])!;
      expect(HANDOFF ? [...mine.packs, HANDOFF] : mine.packs).toEqual(c.packs.balanced.slice(0, mine.packs.length + 1));
      expect(mine.packs.every((id) => ADDON_PACKS.includes(id) && !NOT_REBUILT.has(id))).toBe(true);
      expect([...mine.packs].sort((a, b) => ADDON_PACKS.indexOf(a) - ADDON_PACKS.indexOf(b))).toEqual(mine.packs);
    }
    // Once every guide is rebuilt there is nothing to hand off to.
    if (HANDOFF) expect(NOT_REBUILT.has(HANDOFF)).toBe(true);
    else expect(NOT_REBUILT.size).toBe(0);
  });
});

describe("filters", () => {
  const enc = (any: unknown, classes?: string[]) => encodeFilter({ any } as never, "here", classes);
  it("keeps every field of a term", () => {
    expect(enc([[{ race: "Tauren", cls: "Druid" }], [{ start: "durotar-1-12" }, { race: "Orc", not: true }]])).toEqual({
      any: [["r:Tauren+c:Druid"], ["s:durotar-1-12", "!r:Orc"]],
    });
    expect(enc([[{ race: "Scourge" }]], ["Mage"])).toEqual({ any: [["r:Undead"]], classes: ["Mage"] });
    expect(encodeFilter(undefined, "here")).toBeUndefined();
    expect(enc([])).toBeUndefined();
  });
  it("fails on anything it cannot express, naming the place", () => {
    expect(() => enc([[{ faction: "Horde" }]])).toThrow(/here: filter field faction/);
    expect(() => enc([[{ race: "Orc", level: 3 }]])).toThrow(/level/);
    expect(() => enc([[{}]])).toThrow(/no race, class or start/);
    expect(() => enc([[{ not: true }]])).toThrow(/no race, class or start/);
    expect(() => enc([[{ race: "" }]])).toThrow(/cannot be encoded/);
    expect(() => enc([[]])).toThrow(/empty filter group/);
    expect(() => enc([[{ start: "nowhere-1-12" }]])).toThrow(/not a starting zone/);
    expect(() => encodeFilter({ any: [], all: [] } as never, "here")).toThrow(/filter field all/);
  });

  const skyborne = { any: [[{ race: "Skyborne" }]] };
  it("keeps the filter of every action, goto and text line, with what the others read", () => {
    const s = synthetic("t:f", [], [
      goto(1, 1),
      { type: "accept", questId: 1, label: "First" },
      { ...goto(2, 2), filter: skyborne },
      { type: "accept", questId: 2, label: "Second", filter: skyborne },
      { type: "accept", questId: 3, label: "Third" },
      { ...goto(3, 3), filter: skyborne },
      { type: "turnin", questId: 2, label: "Second", filter: skyborne },
    ]);
    s.text = [line("Heading"), line("Ana: accept First."), { ...line("Bo: accept Second."), filter: skyborne }, { ...line("Cy: turn in Second."), filter: skyborne }];
    const { tasks } = unbatchStep(s, () => undefined, []);
    const f = { any: [["r:Skyborne"]] };
    expect(tasks.map((t) => t.gotoFilter)).toEqual([undefined, f, f]);
    expect(tasks.map((t) => t.actionFilters)).toEqual([undefined, [f, undefined], [f]]);
    expect(tasks.map((t) => t.text)).toEqual(["Ana: accept First.", [{ t: "Bo: accept Second.", f, alt: "Accept Third." }], [{ t: "Cy: turn in Second.", f }]]);
  });
  it("treats alternative first lines as one heading and keeps filters on notes", () => {
    const s = synthetic("t:h", [], [goto(1, 1), { type: "accept", questId: 1, label: "First" }, goto(2, 2), { type: "accept", questId: 2, label: "Second" }]);
    const a = { any: [[{ start: "durotar-1-12" }]] };
    const b = { any: [[{ start: "zephras-isle" }]] };
    s.text = [{ ...line("Fly there."), filter: a }, { ...line("Walk there."), filter: b }, line("Ana: accept First."), line("Bo: accept Second."), { ...line("Leave the rest."), filter: b }];
    const { head, tasks } = unbatchStep(s, () => undefined, []);
    expect(head!.heading).toEqual([{ t: "Fly there.", f: { any: [["s:durotar-1-12"]] } }, { t: "Walk there.", f: { any: [["s:zephras-isle"]] } }]);
    expect(head!.notes).toEqual([{ t: "Leave the rest.", f: { any: [["s:zephras-isle"]] } }]);
    expect(tasks.map((t) => t.text)).toEqual(["Ana: accept First.", "Bo: accept Second."]);
  });
});

describe("step fields", () => {
  it("marks arrival steps and gives every task all their lines", () => {
    const s = { ...synthetic("t:a", ["You come from: x.", "Get there: y.", "With you: z.", "First: w."], [goto(1, 1), goto(2, 2)]), tags: { arrival: true } };
    const warnings: string[] = [];
    const { head, tasks } = unbatchStep(s, () => undefined, warnings);
    expect(head!.flags).toBe("A");
    expect(tasks.map((t) => t.text)).toEqual(Array(2).fill("You come from: x.\nGet there: y.\nWith you: z.\nFirst: w."));
    expect(warnings).toEqual([]);
  });
  it("exports dungeon id and part, and flags", () => {
    const s = synthetic("t:d", ["Go."], [goto(1, 1)]);
    const dungeon = { name: "Ragefire Chasm", levels: [13, 18] as [number, number] };
    expect(unbatchStep({ ...s, dungeon, tags: { dungeonId: "ragefire-chasm", dungeonPart: "run", optional: true } as never }, () => undefined, []).head).toEqual({
      flags: "DP",
      dungeon: "ragefire-chasm",
      dungeonPart: "run",
    });
    expect(dungeonId({ ...s, dungeon })).toBe("ragefire-chasm");
    expect(unbatchStep({ ...s, dungeonsOffRoutes: ["balanced"] }, () => undefined, []).head!.flags).toBe("B");
    expect(unbatchStep({ ...s, dungeonsOff: true }, () => undefined, []).head!.flags).toBe("O");
  });
  it("exports tips, elites and profession hooks without their sources", () => {
    const src = { sources: [{ url: "https://example.com", label: "x" }], verified: true };
    const s = {
      ...synthetic("t:n", ["Go."], [goto(1, 1)]),
      tips: [{ kind: "speed" as const, text: "Fast.", dungeons: false, ...src }, { kind: "advice" as const, text: "Pull.", roles: ["tank" as const], classes: ["Warrior" as const], ...src }],
      elite: [{ name: "Ogre", npcId: 1, level: 12, groupSize: 2, tips: [{ kind: "elite" as const, text: "Kite.", ...src }], ...src }],
      professionHooks: [{ profession: "Cooking" as const, note: "Keep meat.", itemName: "Meat", qty: 5, skillTarget: 60, ...src }],
    };
    expect(stepNotes(s)).toEqual({
      tips: [{ kind: "speed", text: "Fast.", dungeons: false }, { kind: "advice", text: "Pull.", classes: ["Warrior"], roles: ["tank"] }],
      elite: [{ name: "Ogre", level: 12, group: 2, tips: [{ kind: "elite", text: "Kite." }] }],
      professions: [{ profession: "Cooking", note: "Keep meat.", itemId: undefined, itemName: "Meat", qty: 5, skill: 60 }],
    });
    expect(stepNotes(synthetic("t:e", ["Go."], []))).toBeUndefined();
  });
  it("finds the place of a hearthstone or flight path action", () => {
    const at = (type: "home" | "fp" | "fly" | "hs", label: string, first = "") => placeOf({ type, label }, synthetic("t:p", [first], []));
    expect(at("home", "Set your hearthstone at Innkeeper Grosk", "Town stop 1, Razor Hill (level ~6.7). Take it:")).toBe("Razor Hill");
    expect(at("home", "Set your hearthstone at Donaal Downbreeze", "Town stop 1, Valanaar east side (level 9). Walk in")).toBe("Valanaar");
    expect(at("home", "Set your hearthstone at the Crossroads", "Fly to the Crossroads.")).toBe("Crossroads");
    expect(at("home", "Set your hearthstone at Innkeeper Grosk")).toBeUndefined();
    expect(at("fp", "Get the Brackenwall flight path from Shardi")).toBe("Brackenwall");
    expect(at("fp", "Sun Rock Retreat flight path")).toBe("Sun Rock Retreat");
    expect(at("fp", "Get the flight path from Doras")).toBe("Orgrimmar");
    expect(at("fp", "Get the flight path from Nobody")).toBeUndefined();
    const fp = { type: "fp" as const, label: "Get the flight path from Nobody" };
    const city = { ...goto(47, 49), at: { mapId: 1456, x: 47, y: 49, zone: "Thunder Bluff", exact: true } };
    expect(placeOf(fp, synthetic("t:p", ["Up."], [city, fp]))).toBe("Thunder Bluff");
    expect(at("fly", "Fly from Ratchet to Camp Taurajo")).toBe("Camp Taurajo");
    expect(at("hs", "Use your hearthstone")).toBeUndefined();
  });
});

describe("text and action mismatch warnings", () => {
  const segs = (n: number) => Array.from({ length: n }, (_, i) => ({ goto: goto(i, i), actions: [{ type: "accept" as const, questId: 100 + i, label: `Quest ${i}` }] }));
  const quests: QuestLookup = () => undefined;

  it("no warning when the heading plus one line per location name their quests in order", () => {
    const r = alignText("s", ["Heading", "Ana: accept Quest 0.", "Bo: accept Quest 1."], segs(2), quests);
    expect(r.warning).toBeUndefined();
    expect(r.heading).toBe("Heading");
    expect(r.texts).toEqual(["Ana: accept Quest 0.", "Bo: accept Quest 1."]);
  });

  it("too few lines: the task with no line gets text built from its actions and a 'text' warning", () => {
    const r = alignText("s", ["Heading", "Ana: accept Quest 0."], segs(2), quests);
    expect(r.texts).toEqual(["Ana: accept Quest 0.", "Accept Quest 1."]);
    expect(r.warning).toBe("text: s: 2 locations, 2 text lines; generated text for task 2");
  });

  it("lines in another order than the locations are matched by name", () => {
    const r = alignText("s", ["Heading", "Bo: accept Quest 1.", "Ana: accept Quest 0."], segs(2), quests);
    expect(r.texts).toEqual(["Ana: accept Quest 0.", "Bo: accept Quest 1."]);
    expect(r.warning).toBe("text-order: s: lines do not name their locations in order");
  });

  it("a one-sentence step shares its line and is not a mismatch", () => {
    const r = alignText("s", ["Accept Quest 0 from Ana and hand it to Bo."], segs(2), quests);
    expect(r.texts).toEqual(["Accept Quest 0 from Ana and hand it to Bo.", "Accept Quest 0 from Ana and hand it to Bo."]);
    expect(r.warning).toBeUndefined();
  });

  it("a waypoint with no actions shares the line of the task it leads to", () => {
    const s = synthetic("s", ["Heading", "Ana (up the hill): turn in Quest 9."], [goto(1, 1), goto(2, 2), { type: "turnin", questId: 9, label: "Quest 9" }]);
    const { tasks } = unbatchStep(s, quests, []);
    expect(tasks.map((t) => [t.kind, t.text])).toEqual([
      ["travel", "Ana (up the hill): turn in Quest 9."],
      ["stop", "Ana (up the hill): turn in Quest 9."],
    ]);
  });

  it("builds readable fallback text from actions", () => {
    expect(
      generatedText(
        [
          { type: "turnin", questId: 1, label: "Vital Intelligence" },
          { type: "accept", questId: 2, label: "Discipline" },
          { type: "accept", questId: 3, label: "Patience" },
          { type: "home", label: "Set your hearthstone at Innkeeper Renee" },
        ],
        quests,
      ),
    ).toBe("Turn in Vital Intelligence; accept Discipline, Patience; set your hearthstone at Innkeeper Renee.");
  });
});

describe("class training", () => {
  const spots = [
    { id: 1, cls: "Mage", name: "Far", map: 1420, x: 90, y: 90 },
    { id: 2, cls: "Mage", name: "Near", map: 1420, x: 22, y: 20 },
    { id: 3, cls: "Warrior", name: "Frang", map: 1420, x: 25, y: 20 },
    { id: 4, cls: "Warrior", name: "Other map", map: 1411, x: 20, y: 20 },
    { id: 5, cls: "Rogue", name: "City", map: 1454, x: 90, y: 90 },
  ];
  const trainer = (label: string) => ({ type: "trainer", label }) as Step["actions"][number];
  const accept = (questId: number) => ({ type: "accept", questId, label: `Q${questId}` }) as Step["actions"][number];
  const turnin = (questId: number) => ({ type: "turnin", questId, label: `Q${questId}` }) as Step["actions"][number];
  const run = (actions: Step["actions"]) => unbatchStep(synthetic("s", ["Do it."], actions), () => undefined, [], spots).tasks;

  it("comes right after its stop, with the nearest trainer of each class, and the rest moves on", () => {
    const tasks = run([goto(20, 20), accept(1), trainer("Visit your class trainer"), goto(30, 30), turnin(1)]);
    expect(tasks.map((t) => [t.idx, t.actions, t.deps])).toEqual([
      [1, [["A", 1]], []],
      [2, [["L", "Mage:2:Near:1420:22:20;Warrior:3:Frang:1420:25:20", 1]], []],
      [3, [["T", 1]], [1]],
    ]);
  });

  it("is before the flight of the same stop", () => {
    expect(run([goto(20, 20), trainer("Visit your class trainer"), { type: "fly", label: "Fly to Ratchet" } as Step["actions"][number]]).map((t) => t.actions[0]![0])).toEqual(["L", "Y"]);
  });

  it("stays where the step names the trainer, and professions stay what they were", () => {
    expect(run([goto(20, 20), trainer("Train at Frang")])[0]).toMatchObject({ idx: 1, x: 20, y: 20, actions: [["L"]], text: "Do it." });
    expect(run([goto(20, 20), accept(1), trainer("Train First Aid at Rawrk")]).map((t) => t.actions)).toEqual([[["A", 1], ["R"]]]);
  });

  it("knows Horde class trainers only", () => {
    const npc = (sub: string, friendly: string) => ({ name: "N", sub, friendly, services: ["trainer"], spawns: { "14": [[1, 2]] } });
    const db = { npcs: { 7: npc("Mage Trainer", "H"), 8: npc("Mage Trainer", "A"), 9: npc("Cook", "H") }, zones: { "14": { uiMapId: 1411 } } } as never;
    expect(classTrainers(db)).toEqual([{ id: 7, cls: "Mage", name: "N", map: 1411, x: 1, y: 2 }]);
    expect(trainersAt({ mapId: 1454, x: 1, y: 1 }, spots)).toBe("Rogue:5:City:1454:90:90");
    expect(trainersAt({ mapId: 1458, x: 1, y: 1 }, spots)).toBeUndefined();
  });
});

describe("Lua output", () => {
  const guide = (steps: Step[]): Guide => ({
    slug: "tirisfal-1-12",
    name: "Tirisfal",
    displayName: "Tirisfal Glades 1-12",
    subgroup: "Horde",
    minLevel: 1,
    maxLevel: 12,
    next: "silverpine-11-15",
    nextByRoute: { balanced: "silverpine-11-15" },
    zones: ["Tirisfal Glades"],
    source: "builtin",
    sections: [],
    steps,
  });

  it("is deterministic and has no timestamps", () => {
    const a = packLua(packFromGuide(guide(fixture.steps), lookup, []));
    const b = packLua(packFromGuide(guide(structuredClone(fixture.steps)), lookup, []));
    expect(a).toBe(b);
    expect(a).not.toMatch(/\d{4}-\d{2}-\d{2}T/);
  });

  it("writes one task per line with shared filters and the lazy builder of §5.3", () => {
    const lua = packLua(packFromGuide(guide(fixture.steps), lookup, []));
    expect(lua).toContain('NS.packs["tirisfal-1-12"] = function()');
    expect(lua).toContain("    {{\"r:Undead\"}},\n");
    expect(lua).toContain(
      '      {"tirisfal-1-12:044", 1, 1, 1420, 61.72, 52.05, {{"H", "Brill"}, {"T", 8}}, "Innkeeper Renee: set your hearthstone, turn in A Rogue\'s Deal.", nil, F[1], 6.21},\n',
    );
    expect(lua).toContain('{"tirisfal-1-12:044", 3, 2, 1420, 60.6, 52.3, {{"C", 99134, 1}}, ');
    expect(lua.match(/^ {6}\{"tirisfal-1-12:/gm)).toHaveLength(14);
  });

  it("lists the site's steps in their order, so that the window shows the site's step number", () => {
    const pack = packFromGuide(guide(fixture.steps), lookup, []);
    expect(pack.order).toEqual(fixture.steps.map((s) => s.id.replace("tirisfal-1-12:", "")));
    expect(packLua(pack)).toContain(`    order = "${pack.order.join(",")}",\n`);
    // A step brought in from another guide keeps its whole id; a comma would cut the list in the wrong place.
    const other = { ...fixture.steps[0]!, id: "horde-20-40:complete-852" };
    expect(packFromGuide(guide([other]), lookup, []).order).toEqual(["horde-20-40:complete-852"]);
    expect(() => packFromGuide(guide([{ ...fixture.steps[0]!, id: "tirisfal-1-12:a,b" }]), lookup, [])).toThrow("comma");
  });

  it("escapes strings for Lua 5.1 (no \\u escapes)", () => {
    expect(luaString('Say "hi"\\ now\nnext')).toBe('"Say \\"hi\\"\\\\ now\\nnext"');
    expect(luaString("Zul'Farrak – Ahn'Qiraj")).toBe('"Zul\'Farrak – Ahn\'Qiraj"');
    expect(luaString("bell\u0007")).toBe('"bell\\7"');
  });

  it("does not depend on the order of quest rows in the database", () => {
    const rows = Object.fromEntries(
      Object.entries(fixture.quests).map(([id, q]) => [id, { id: Number(id), name: q.name, level: 5, reqLevel: 1, pre: q.pre }]),
    );
    const reversed = Object.fromEntries(Object.entries(rows).reverse());
    const guides = ADDON_PACKS.map((slug) => ({ ...guide(slug === "tirisfal-1-12" ? fixture.steps : []), slug }));
    const db = (quests: Record<string, unknown>) => ({ quests, npcs: {}, objects: {}, items: {}, zones: {} }) as unknown as QuestDb;
    const one = renderFiles(buildAddonData(guides, db(rows), { Undead: "tirisfal-1-12" }));
    const two = renderFiles(buildAddonData(guides, db(reversed), { Undead: "tirisfal-1-12" }));
    expect([...one.keys()]).toEqual(["Index.lua", ...ADDON_PACKS.map((p) => `${p}.lua`)]);
    expect([...one.entries()]).toEqual([...two.entries()]);
    expect(one.get("tirisfal-1-12.lua")).toContain('[8] = {5, 1, "A Rogue\'s Deal"}');
    expect(one.get("Index.lua")).toContain('["Undead"] = "tirisfal-1-12"');
  });

  it("names who gives and takes the quests of a guide, once each", () => {
    const step = { ...fixture.steps[0], id: "x:1", actions: [{ type: "accept", questId: 1 }, { type: "turnin", questId: 2 }, { type: "accept", questId: 1 }] } as unknown as Step;
    const pack = packFromGuide(guide([step]), () => undefined, []);
    const meta = [questMeta(1, { start: { npc: [7], object: [9] }, end: { npc: [8] } } as never), questMeta(2, { end: { npc: [7] } } as never)];
    expect(npcsOf(pack, meta)).toBe(" n7a1t2 o9a1 ");
    expect(npcsOf(pack, [])).toBeUndefined();
  });

  it("names the monsters of the quests a guide completes, killed or looted", () => {
    const step = { ...fixture.steps[0], id: "x:1", actions: [{ type: "complete", questId: 1 }, { type: "accept", questId: 2 }, { type: "complete", questId: 3 }] } as unknown as Step;
    const pack = packFromGuide(guide([step]), () => undefined, []);
    const items = { 50: { id: 50, npcDrops: [8, 7, 9, 10, 11, 12, 13, 14, 15] } };
    const meta = [
      questMeta(1, { objectives: { creatures: [{ id: 7 }], items: [{ id: 50 }, { id: 51 }] } } as never, items),
      questMeta(2, { objectives: { creatures: [{ id: 99 }] } } as never, items),
      questMeta(3, { objectives: { objects: [{ id: 5 }] } } as never, items),
    ];
    expect(mobsOf(pack, [questMeta(1, { objectives: { creatures: [{ id: 3281 }, { id: 3124 }] } } as never)])).toBe(" 1:2es,4d ");
    // Who is killed, then eight a looted item, each once; a quest only taken here and one without monsters have none.
    expect(mobsOf(pack, meta)).toBe(" 1:7;7,1,1,1,1,1,1,1 ");
    expect(mobsOf(pack, [questMeta(1, { objectives: { items: [{ id: 50 }] } } as never, { 50: { id: 50, npcDrops: [40, 38] } })])).toBe(" 1:;12,2 ");
    expect(mobsOf(pack, [])).toBeUndefined();
  });

  it("writes where the monsters of field tasks are, around each goto, with the route's own pins first", () => {
    const task = (stepId: string, kind: "field" | "stop", x: number, q: number) =>
      ({ stepId, idx: 1, kind, map: 1411, x, y: 50, actions: [["C", q]], text: "", deps: [] }) as never;
    const pack = { id: "p", title: "P", levels: [1, 2], steps: {}, notes: {}, tasks: [task("s:1", "field", 47, 1), task("s:1", "field", 20, 2), task("s:3", "stop", 50, 3), task("s:4", "field", 50, 3)] } as never;
    const db = {
      zones: { 14: { uiMapId: 1411 } },
      quests: { 1: { objectives: { creatures: [{ id: 7 }] } }, 2: { objectives: { items: [{ id: 50 }] } }, 3: { objectives: { creatures: [{ id: 7 }] } } },
      // Three spawns around 50,50 and one far away; the item's dropper has only two near 20,50.
      npcs: { 7: { id: 7, spawns: { 14: [[49, 50], [51, 50], [50, 52], [90, 90]] } }, 8: { id: 8, spawns: { 14: [[20, 50], [21, 50]] } } },
      objects: {},
      items: { 50: { id: 50, npcDrops: [8] } },
    } as never;
    // Centre 50, 50.67; four in five within 1.67 percent, held at the smallest radius, 2. The field task alone in its
    // step (quest 3) merges with nothing: it has none.
    const close = { ...(pack as { tasks: unknown[] }), tasks: [task("s:1", "field", 50, 1), task("s:1", "field", 20, 2)] } as never;
    // An area within three percent of its goto tells the planner nothing new.
    expect(areasOf(close, { steps: [] }, db)).toBeUndefined();
    expect(areasOf(pack, { steps: [] }, db)).toBe(" 1.0:500,507,20; ");
    const pin = { kind: "mobArea", npcIds: [8], name: "Camp", mapId: 1411, zone: "Durotar", center: { x: 22, y: 51 }, radius: 4 };
    expect(areasOf(pack, { steps: [{ id: "s:1", pins: [pin] }] } as never, db)).toBe(" 1.0:500,507,20; 2.0:220,510,40; ");
    const far = { ...(pack as { tasks: unknown[] }), tasks: [task("s:1", "field", 80, 1), task("s:1", "field", 80, 3)] } as never;
    expect(areasOf(far, { steps: [] }, db)).toBeUndefined();
  });

  it("marks elites and a strict order, and shares action lists that come up again", () => {
    const step = (id: string, extra: object) => ({ ...fixture.steps[0], id, mergedIds: undefined, actions: [{ type: "accept", questId: 1 }], ...extra }) as unknown as Step;
    const pack = packFromGuide(guide([step("x:1", { elite: [{ name: "Boss", tips: [] }] }), step("x:2", { tags: { ordered: true } })]), () => undefined, []);
    expect(pack.steps["x:1"]!.flags).toBe("E");
    expect(pack.steps["x:2"]!.flags).toBe("S");
    const lua = packLua(pack);
    expect(lua).toContain('local A = {{{"A", 1}}}');
    expect(lua.match(/A\[1\]/g)).toHaveLength(2);
  });

  it("keeps code as text, without comments and blanks nobody needs", () => {
    const source = [
      "-- comment",
      'local a, b = 1, "x -- y  z" -- end',
      "if not a and b ~= 'q  \"' then return a .. 1 .. b end",
      "local c = a - -1 + #b",
      "x = t[ t[1]] ; y = 1 .. 2",
    ].join("\n");
    const lines = codeText(source, "F.lua", "k").split("\n");
    expect(lines[1]).toBe("ForeverGuideNS.k = [==[");
    expect(unpackText(lines.slice(2, -2).join("\n")).split("\n")).toEqual([
      'local a,b=1,"x -- y  z"',
      "if not a and b~='q  \"'then return a .. 1 .. b end",
      "local c=a- -1+#b",
      "x=t[t[1]];y=1 .. 2",
    ]);
    expect(() => codeText("local s = [[x]]", "F.lua", "k")).toThrow("long strings");
  });

  it("packs a text into words and gets it back", () => {
    const code = Array.from({ length: 300 }, (_, i) => `local value${i % 7}=NS.Progress.current(${i})\nif value${i % 7}then return end`).join("\n");
    const packed = packText(code);
    expect(packed.length).toBeLessThan(code.length * 0.5);
    expect(unpackText(packed)).toBe(code);
    expect(packText(code)).toBe(packed);
    expect(unpackText(packText("x=1"))).toBe("x=1");
    expect(() => packText("x='`'")).toThrow("plain ASCII");
    expect(() => packText("x='é'")).toThrow("plain ASCII");
  });

  it("the committed texts have every token of their source", () => {
    const tokens = (code: string) =>
      (code.replace(/\r\n/g, "\n").match(/--[^\n]*|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|[A-Za-z_]\w*|\d+(?:\.\d+)?|\.\.\.|\.\.|[=~<>]=|\S/g) ?? []).filter((x) => !x.startsWith("--"));
    for (const [source, target, key] of CODE_TEXTS) {
      const text = readFileSync(join(ADDON_ROOT, target), "utf8");
      expect(text).toContain(`ForeverGuideNS.${key} = [==[`);
      expect(tokens(unpackText(text.replace(/\r\n/g, "\n").slice(text.replace(/\r\n/g, "\n").indexOf("[==[") + 5, -6))), target).toEqual(tokens(readFileSync(join(ADDON_ROOT, source), "utf8")));
    }
  });

  describe("one folder", () => {
    const toc = `## Interface: 16001\n## Version: 1.2.3\n\nCore.lua\nData\\Index.lua\n\n${TOC_GUIDES}\nData\\old-guide.lua\n`;
    const db = { quests: {}, npcs: {}, objects: {}, items: {}, zones: {} } as unknown as QuestDb;
    const LEVELS = [1, 1, 1, 11, 1, 12, 20, 22, 25, 27, 30, 35, 38, 40, 43, 45, 47, 49, 50, 52, 54, 57, 60];
    const data = buildAddonData(ADDON_PACKS.map((slug, i) => ({ ...guide([]), slug, minLevel: LEVELS[i]!, maxLevel: LEVELS[i + 1]! })), db, { Undead: "tirisfal-1-12" });

    it("lists every guide at the end of the TOC, in load order, and leaves what is above alone", () => {
      const lines = tocWithGuides(toc, data.packs).split("\n");
      expect(lines.slice(0, 6)).toEqual(["## Interface: 16001", "## Version: 1.2.3", "", "Core.lua", "Data\\Index.lua", ""]);
      expect(lines.slice(7)).toEqual([...ADDON_PACKS.map((id) => `Data\\${id}.lua`), ""]);
      expect(tocWithGuides(toc.replace(/\n/g, "\r\n"), data.packs)).toBe(tocWithGuides(toc, data.packs));
      expect(() => tocWithGuides("## Interface: 16001\n", data.packs)).toThrow("has no line");
    });
    it("writes every guide into the addon's own Data folder", () => {
      const files = [...outputFiles(data, toc).keys()];
      for (const id of ADDON_PACKS) expect(files).toContain(`ForeverGuide/Data/${id}.lua`);
      expect(files.filter((f) => !f.startsWith("ForeverGuide/"))).toEqual([]);
    });
    it("sees a missing, changed and left over file", () => {
      const root = mkdtempSync(join(tmpdir(), "fg-modules-"));
      try {
        const files = outputFiles(data, toc);
        for (const [name, text] of files) {
          mkdirSync(dirname(join(root, name)), { recursive: true });
          writeFileSync(join(root, name), text);
        }
        expect(staleFiles(root, files)).toEqual([]);
        rmSync(join(root, "ForeverGuide/Data/barrens-12-20.lua"));
        writeFileSync(join(root, "ForeverGuide/ForeverGuide.toc"), toc);
        writeFileSync(join(root, "ForeverGuide/Data/old-guide.lua"), "");
        expect(staleFiles(root, files).sort()).toEqual([
          "ForeverGuide/Data/barrens-12-20.lua missing",
          "ForeverGuide/Data/old-guide.lua is not generated any more",
          "ForeverGuide/ForeverGuide.toc is out of date",
        ]);
      } finally {
        rmSync(root, { recursive: true, force: true });
      }
    });
  });
});
