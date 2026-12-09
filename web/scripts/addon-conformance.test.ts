/**
 * ForeverGuide shows what the site shows (docs/FOREVER_GUIDE_ADDON_PLAN.md §7.0, §12): for every start, race, class
 * and dungeon setting, the visible steps, their visible actions and text lines are the same in the addon's Lua
 * (addon/ForeverGuide/Model/Route.lua) and in the site's own visibility code. Needs `npm run data` and Lua 5.1.
 */
import { spawnSync } from "node:child_process";
import { mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type { Guide, GuideIndex, Step } from "../../contracts/schema.ts";
import { isPassedStep } from "../src/lib/passedSteps.ts";
import { isRebuilt } from "../src/lib/routeBuild.ts";
import { ROUTE_CHAINS, startOf } from "../src/lib/routeChains.ts";
import { guideForLevel } from "../src/lib/startHere.ts";
import { isStepDone, NO_QUEST_STEPS, skipFlagsForGuide } from "../src/state/questProgress.ts";
import { createProfileEvaluator, type VisibilityEvaluator } from "../src/state/visibility.ts";
import { ADDON_DIR, ADDON_PACKS, ADDON_ROOT, buildAddonData, encodeAction, HANDOFF, isClassTraining, loadBuilt, renderFiles, type AddonData } from "./build-addon-data.ts";
import { loadBuildQuestDb } from "./build-data.ts";

const LUA = ["lua5.1", "lua"].find((bin) => /Lua 5\.1/.test(`${spawnSync(bin, ["-v"]).stderr ?? ""}${spawnSync(bin, ["-v"]).stdout ?? ""}`));
// CI always has Lua 5.1: a run there without it must fail, not skip.
const run = LUA || process.env.CI ? describe : describe.skip;

const STARTS = [undefined, ...ROUTE_CHAINS.map((c) => c.packs.balanced[0]!)];
const RACES = ["Orc", "Troll", "Tauren", "Undead", "Skyborne"];
const CLASSES = ["Warrior", "Hunter", "Rogue", "Priest", "Shaman", "Mage", "Warlock", "Druid", "Paladin"];

interface Case {
  start?: string;
  race?: string;
  cls?: string;
  dungeons: boolean;
}

const ALL: Case[] = [];
for (const dungeons of [false, true]) {
  for (const start of STARTS) {
    for (const race of [...RACES, "Human"]) for (const cls of CLASSES) ALL.push({ start, race, cls, dungeons });
    ALL.push({ start, dungeons }, { start, race: "Tauren", dungeons }, { start, cls: "Druid", dungeons });
  }
}
const caseLine = (c: Case) => `${c.start ?? "-"}|${c.race ?? "-"}|${c.cls ?? "-"}|${c.dungeons ? "on" : "off"}`;
const evaluator = (c: Case) => createProfileEvaluator({ race: c.race, cls: c.cls as never, start: c.start, routeStyle: "balanced", dungeons: c.dungeons });

const lineText = (l: Step["text"][number]) => l.segments.map((s) => s.t).join("").trim();
const visibleSteps = (g: Guide, vis: VisibilityEvaluator) => g.steps.filter((s) => vis.step(s).visible);

/** The actions the site shows on a step, as the addon writes them. */
function actionLines(step: Step, vis: VisibilityEvaluator): string[] {
  return step.actions.filter((a) => vis.line(a.filter) && !isClassTraining(a)).flatMap((a) => {
    const code = encodeAction(a, step);
    if (!code) return [];
    // Lua sees a list up to its first missing argument.
    const end = code.findIndex((v) => v == null);
    return [`A ${(end < 0 ? code : code.slice(0, end)).join(" ")}`];
  });
}

const bytes = new TextEncoder();
function hash(lines: readonly string[]): number {
  let h = 0;
  for (const l of lines) for (const b of bytes.encode(`${l}\n`)) h = (h * 31 + b) % 2147483648;
  return h;
}

run("addon conformance", () => {
  let dir: string;
  let data: AddonData;
  let guides: Map<string, Guide>;

  beforeAll(() => {
    const built = loadBuilt(join(import.meta.dirname, "../public/data"));
    guides = new Map(built.guides.map((g) => [g.slug, g]));
    data = buildAddonData(built.guides, loadBuildQuestDb(), built.starts);
    dir = mkdtempSync(join(tmpdir(), "fg-conformance-"));
    for (const [name, text] of renderFiles(data)) writeFileSync(join(dir, name), text);
  });
  afterAll(() => rmSync(dir, { recursive: true, force: true }));

  function lua(cases: readonly Case[], full: boolean): string[] {
    const file = join(dir, "cases.txt");
    writeFileSync(file, `${cases.map(caseLine).join("\n")}\n`);
    const r = spawnSync(LUA!, [join(ADDON_DIR, "tests/conformance.lua"), ADDON_DIR, dir, file, ...(full ? ["full"] : [])], { encoding: "utf8", maxBuffer: 1 << 29 });
    expect(r.stderr).toBe("");
    return r.stdout.split(/\r?\n/).filter(Boolean);
  }

  it("exports every rebuilt guide without generated text and with a place for every hearthstone and flight path", () => {
    expect(ADDON_PACKS).toHaveLength(new Set(ROUTE_CHAINS.flatMap((c) => c.packs.balanced).filter(isRebuilt)).size);
    expect(data.warnings.filter((w) => /^(text|place|goto|quest):/.test(w))).toEqual([]);
  });

  it("the committed TOC lists every Lua file of the addon: the generated guides and the code", () => {
    const listed = readFileSync(join(ADDON_DIR, "ForeverGuide.toc"), "utf8").split(/\r?\n/).map((l) => l.trim()).filter((l) => l && !l.startsWith("#")).map((l) => l.replaceAll("\\", "/"));
    for (const id of ADDON_PACKS) expect(listed).toContain(`Data/${id}.lua`);
    const onDisk = (readdirSync(ADDON_DIR, { recursive: true }) as string[]).map((p) => p.replaceAll("\\", "/")).filter((p) => p.endsWith(".lua") && !p.startsWith("tests/"));
    expect([...listed].sort()).toEqual(onDisk.sort());
    expect(readdirSync(ADDON_ROOT).filter((n) => n.startsWith("ForeverGuide"))).toEqual(["ForeverGuide", "ForeverGuide_Test"]);
  });

  it(`shows the same steps and actions for ${ALL.length} characters (start × race × class × dungeons)`, () => {
    const got = lua(ALL, false);
    const want: string[] = [];
    ALL.forEach((c, i) => {
      const vis = evaluator(c);
      for (const id of ADDON_PACKS) {
        const steps = visibleSteps(guides.get(id)!, vis);
        want.push(`${i + 1}|${id}|${steps.length}|${hash(steps.flatMap((s) => [`S ${s.id}`, ...actionLines(s, vis)]))}`);
      }
    });
    const wrong = got.flatMap((l, i) => (l === want[i] ? [] : [`addon ${l} / site ${want[i]} (${caseLine(ALL[Number(l.split("|")[0]) - 1]!)})`]));
    expect(wrong.slice(0, 10)).toEqual([]);
    expect(got).toHaveLength(want.length);
  }, 240_000);

  it("shows the same text lines: none lost, none of another character's", () => {
    const cases = ALL.filter((c) => c.start && c.race && c.race !== "Human" && (c.cls === "Shaman" || c.cls === "Warrior"));
    const got = lua(cases, true);
    const problems: string[] = [];
    let at = 0;
    cases.forEach((c, i) => {
      const vis = evaluator(c);
      for (const id of ADDON_PACKS) {
        expect(got[at++]).toBe(`# ${i + 1}|${id}`);
        const shown = new Map<string, Set<string>>();
        let cur = new Set<string>();
        for (; at < got.length && !got[at]!.startsWith("# "); at++) {
          const l = got[at]!;
          if (l.startsWith("S ")) shown.set(l.slice(2), (cur = new Set()));
          if (l.startsWith("L ")) cur.add(l.slice(2));
        }
        for (const s of visibleSteps(guides.get(id)!, vis)) {
          const mine = s.text.filter((l) => lineText(l) && vis.line(l.filter)).map(lineText);
          const others = s.text.filter((l) => lineText(l) && !vis.line(l.filter)).map(lineText);
          const lines = shown.get(s.id) ?? new Set();
          for (const l of mine) if (!lines.has(l)) problems.push(`${caseLine(c)} ${s.id} lost: ${l}`);
          for (const l of others) if (lines.has(l)) problems.push(`${caseLine(c)} ${s.id} shows: ${l}`);
          for (const l of lines) if (!mine.includes(l) && !others.includes(l)) problems.push(`${caseLine(c)} ${s.id} invents: ${l}`);
        }
      }
    });
    expect(problems.slice(0, 10)).toEqual([]);
  }, 240_000);

  it("every race starts where the site starts it", () => {
    for (const race of RACES) expect(data.starts[race]).toBe(startOf(race, undefined));
  });

  it("suggests the same guide for a level as the site (guideForLevel)", () => {
    const r = spawnSync(LUA!, [join(ADDON_DIR, "tests/levels.lua"), ADDON_DIR, dir], { encoding: "utf8" });
    expect(r.stderr).toBe("");
    const got = r.stdout.split(/\r?\n/).filter(Boolean);
    const index = JSON.parse(readFileSync(join(import.meta.dirname, "../public/data/guide_index.json"), "utf8")) as GuideIndex;
    const plain = index.entries!.map((e) => ({ ...e, startLevel: undefined }));
    const want: string[] = [];
    for (const { packs } of ROUTE_CHAINS) {
      const start = packs.balanced[0]!;
      const mine = packs.balanced.filter((id) => ADDON_PACKS.includes(id));
      for (let level = 1; level <= 60; level++) {
        // Beyond its guides the addon knows only the first one it does not have.
        const site = guideForLevel(packs.balanced, index.entries!, level)!;
        want.push(`sim|${start}|${level}|${ADDON_PACKS.includes(site) ? site : HANDOFF}`);
        want.push(`plain|${start}|${level}|${guideForLevel(mine, plain, level)}`);
      }
    }
    expect(got.sort()).toEqual(want.sort());
    expect(got).toHaveLength(4 * 60 * 2);
  });

  it("has the site's start level of every guide", () => {
    const index = JSON.parse(readFileSync(join(import.meta.dirname, "../public/data/guide_index.json"), "utf8")) as GuideIndex;
    for (const p of data.packs) expect([p.id, p.start]).toEqual([p.id, index.entries!.find((e) => e.slug === p.id)!.startLevel!.balanced]);
  });

  it("every marker quest is open to every race and class, seen by every character and in no other guide", () => {
    const db = loadBuildQuestDb();
    const problems: string[] = [];
    for (const [id, quests] of Object.entries(data.markers)) {
      const pack = data.packs.find((p) => p.id === id)!;
      for (const q of quests) {
        const row = db.quests[String(q)]!;
        if (row.classes) problems.push(`${q} class`);
        if (row.races && (row.races & 178) !== 178) problems.push(`${q} race`);
        const turnins = pack.tasks.flatMap((t) => t.actions.map((a, i) => ({ a, f: t.filter ?? t.actionFilters?.[i] }))).filter(({ a }) => a[0] === "T" && a[1] === q);
        if (!turnins.length || turnins.some(({ f }) => f)) problems.push(`${q} filter`);
        for (const other of data.packs) if (other !== pack && other.tasks.some((t) => t.actions.some((a) => (a[0] === "T" || a[0] === "A") && a[1] === q))) problems.push(`${q} also in ${other.id}`);
      }
    }
    expect(problems).toEqual([]);
  });

  it("agrees with the site on passed steps for an imported character", () => {
    // tests/passed.lua logs a character in against an empty quest log and prints the steps it calls done.
    const cases = ROUTE_CHAINS.flatMap((c) => [5, 9, 13, 22, 31, 39].map((level) => ({ start: c.packs.balanced[0]!, level })));
    const file = join(dir, "passed.txt");
    writeFileSync(file, `${cases.map((c) => `${c.start}|${c.level}`).join("\n")}\n`);
    const r = spawnSync(LUA!, [join(ADDON_DIR, "tests/passed.lua"), ADDON_DIR, dir, file], { encoding: "utf8", maxBuffer: 1 << 28 });
    expect(r.stderr).toBe("");
    const got = new Map(r.stdout.split(/\r?\n/).filter(Boolean).map((l) => [l.slice(0, l.indexOf("=")), l.slice(l.indexOf("=") + 1)]));
    const wrong: string[] = [];
    for (const { start, level } of cases) {
      const profile = { race: "Orc", cls: "Warrior", level, joinedLevel: level, routeStyle: "balanced", options: {}, steps: {}, quests: {}, questLog: [], addedQuests: [] } as never;
      const vis = evaluator({ start, race: "Orc", cls: "Warrior", dungeons: false });
      for (const slug of ROUTE_CHAINS.find((c) => c.packs.balanced[0] === start)!.packs.balanced.filter((id) => ADDON_PACKS.includes(id))) {
        const steps = guides.get(slug)!.steps;
        const later = skipFlagsForGuide(steps, (id) => isStepDone(profile, id, NO_QUEST_STEPS, steps.find((s) => s.id === id)));
        const want = steps.filter((s) => vis.step(s).visible && isPassedStep(s, profile, { slug, laterDone: later.get(s.id) === true })).map((s) => s.id);
        const mine = got.get(`${start}|${level}|${slug}`);
        if (mine !== want.join(" ")) wrong.push(`${start} ${level} ${slug}: addon ${mine} / site ${want.join(" ")}`);
      }
    }
    expect(wrong.slice(0, 5)).toEqual([]);
  }, 60_000);
});
