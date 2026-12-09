/** The in-game test tools: results reader and installer (temporary folders only, never the game's). */
import { mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { install, isOldPart, sourceFolders } from "./addon-install.ts";
import { findFolders, printErrors, printId, printPerf, readCharacter, run, summarize } from "./addon-results.ts";

const ADDON = fileURLToPath(new URL("../../addon", import.meta.url));

let game: string;
beforeEach(() => {
  game = mkdtempSync(join(tmpdir(), "forever-guide-"));
});
afterEach(() => rmSync(game, { recursive: true, force: true }));

const write = (path: string, text: string) => {
  mkdirSync(join(path, ".."), { recursive: true });
  writeFileSync(path, text);
};
const save = (character: string, text: string, file = "ForeverGuide_Test.lua") =>
  write(join(game, "WTF/Account/123#1/93", character, "SavedVariables", file), text);

const CATALOG = `["catalog"] = {
  ["p3.taxi"] = { ["n"] = 2, ["phase"] = "3", ["title"] = "Flying", ["fits"] = true },
  ["p3.client"] = { ["n"] = 1, ["phase"] = "3", ["title"] = "Client build", ["auto"] = true },
  ["p3.skyborne"] = { ["n"] = 3, ["phase"] = "3", ["title"] = "Token", ["who"] = "a Skyborne" },
  ["p3.load.calm"] = { ["n"] = 4, ["phase"] = "3", ["title"] = "Load" },
  ["p3.memory"] = { ["n"] = 5, ["phase"] = "3", ["title"] = "Memory" },
},`;
const file = (results: string, extra = "") => `\r\nForeverGuideTestDB = {
["schema"] = 1, ["session"] = 2, ["at"] = 1796000000,
["me"] = { ["race"] = "Orc", ["class"] = "Warrior", ["level"] = 12 },
["client"] = { ["build"] = "71139" },
${CATALOG}
["results"] = { ${results} },
${extra}
}\r\n`;
const ORC = file(
  `["p3.client"] = { ["s"] = "pass", ["at"] = 100 },
   ["p3.taxi"] = { ["s"] = "fail", ["at"] = 100, ["by"] = "auto", ["data"] = { ["UNIT_FLAGS"] = 3 }, ["size"] = 20 },
   ["p3.load.calm"] = { ["s"] = "skip", ["at"] = 100 },
   ["p3.memory"] = { ["s"] = "info", ["at"] = 100, ["data"] = { ["kb"] = 420.5, ["maps"] = { 1, 2 } } },`,
  `["notes"] = { ["p3.taxi"] = "the bird\\nstopped" },
   ["errors"] = { { ["msg"] = "Core.lua:1: boom", ["n"] = 3, ["where"] = "lua", ["level"] = 12, ["zone"] = "Durotar", ["at"] = 100 }, -- [1]
   },
   ["perf"] = { { ["at"] = 100, ["tag"] = "login", ["level"] = 12, ["zone"] = "Durotar", ["kb"] = 420, ["fps"] = 60 } },`,
);

describe("results reader", () => {
  it("finds the characters of every account and realm, and nothing else", () => {
    save("Grommet-Skullpipe", ORC);
    write(join(game, "WTF/Account/123#1/SavedVariables/ForeverGuide_Test.lua"), "ForeverGuideTestAccount = {}");
    save("Other", "x = 1", "Details.lua");
    write(join(game, "WTF/Account/456#1/94/Second/SavedVariables/ForeverGuide_Test.lua"), ORC);
    expect(findFolders(game)).toHaveLength(2);
  });

  it("prints a short summary by check id, without the character's name", () => {
    save("Grommet-Skullpipe", ORC);
    const text = run(["--game", game]);
    expect(text).toContain("A Orc Warrior 12, build 71139");
    expect(text).toContain("pass 1, info 1, FAIL 1, ERROR 0, skipped 1, not run 1");
    expect(text).toContain('FAIL p3.taxi (A): {"UNIT_FLAGS":3}');
    expect(text).toContain("SKIPPED p3.load.calm");
    expect(text).toContain("NOT RUN p3.skyborne (needs a Skyborne)");
    expect(text).toContain("NOTE p3.taxi (A): the bird stopped");
    expect(text).toContain("PASS p3.client");
    expect(text).toContain("LUA ERRORS 1 different");
    expect(text).not.toMatch(/Grommet|Skullpipe/);
    expect(text.length).toBeLessThan(800);
  });

  it("accepts the folder above _forever_, and prints one check, errors and performance on request", () => {
    write(join(game, "_forever_/WTF/Account/1/93/X/SavedVariables/ForeverGuide_Test.lua"), ORC);
    const memory = run(["--game", game, "--id", "p3.memory"]);
    expect(memory).toContain("p3.memory: Memory (phase 3)");
    expect(memory).toContain('{"kb":420.5,"maps":[1,2]}');
    expect(run(["--game", game, "--id", "p3.skyborne"])).toContain("not run");
    expect(run(["--game", game, "--id", "nope"])).toBe("No check nope.");
    expect(run(["--game", game, "--errors"])).toContain("A x3 lua, level 12 Durotar");
    expect(run(["--game", game, "--perf"])).toContain("420 KB, 60 fps");
  });

  it("a fail on one character beats a pass on another", () => {
    const a = readCharacter("A", ORC);
    const b = readCharacter("B", file(`["p3.taxi"] = { ["s"] = "pass", ["at"] = 200 }, ["p3.skyborne"] = { ["s"] = "weird" },`));
    const list = summarize([a, b]);
    expect(list.map((s) => s.id)).toEqual(["p3.client", "p3.taxi", "p3.skyborne", "p3.load.calm", "p3.memory"]);
    expect(list[1]).toMatchObject({ status: "fail", by: { fail: ["A"], pass: ["B"] } });
    expect(list[2]!.status).toBe("error");
  });

  it("takes from the client's backup what the file lost, and the newest answer of a check", () => {
    const now = file(`["p3.taxi"] = { ["s"] = "pass", ["at"] = 300 },`);
    const c = readCharacter("A", now, ORC);
    expect(c.results["p3.taxi"]!.s).toBe("pass");
    expect(c.results["p3.client"]!.s).toBe("pass");
    expect(c.errors).toHaveLength(1);
  });

  it("reports damaged, empty and missing files instead of failing", () => {
    expect(readCharacter("A", "ForeverGuideTestDB = {", ORC).problems[0]).toContain("file is damaged");
    expect(readCharacter("A", "ForeverGuideTestDB = {", ORC).results["p3.client"]!.s).toBe("pass");
    expect(readCharacter("A", "ForeverGuideTestDB = nil").problems).toEqual(["file has no test data"]);
    expect(readCharacter("A", "").problems).toEqual(["file has no test data"]);
    const odd = readCharacter("A", `ForeverGuideTestDB = { ["results"] = 3, ["errors"] = "x", ["notes"] = { 1 }, ["catalog"] = false }`);
    expect(odd.results).toEqual({});
    expect(printErrors([odd])).toBe("No errors.");
    expect(printPerf([odd])).toBe("No performance log.");
    expect(printId([odd], "x")).toBe("No check x.");
    expect(run(["--game", game])).toContain("Nothing recorded yet");
    expect(run(["--game", join(game, "nowhere")])).toContain("Nothing recorded yet");
  });

});

describe("installer", () => {
  let source: string;
  let addons: string;
  beforeEach(() => {
    source = join(game, "src");
    addons = join(game, "Interface/AddOns");
    write(join(source, "ForeverGuide/ForeverGuide.toc"), "toc");
    write(join(source, "ForeverGuide/Data/new.lua"), "new");
    write(join(source, "ForeverGuide/tests/run.lua"), "test");
    write(join(source, "ForeverGuide_Test/ForeverGuide_Test.toc"), "toc");
    write(join(source, "ForeverGuide_NoToc/x.lua"), "x");
    write(join(source, "AdventureLog/AdventureLog.toc"), "toc");
    write(join(addons, "ForeverGuide/old.lua"), "old");
    write(join(addons, "ForeverGuide_Old/x.lua"), "x");
    write(join(addons, "ForeverGuideOther/x.lua"), "keep");
    write(join(addons, "AdventureLog/mine.lua"), "keep");
  });
  const tree = (dir: string): string[] => (readdirSync(dir, { recursive: true }) as string[]).map((p) => p.replaceAll("\\", "/")).sort();

  it("changes nothing on a dry run", () => {
    const before = tree(addons);
    expect(install(source, game, true).join("\n")).toContain("would replace ForeverGuide\nwould add ForeverGuide_Test");
    expect(tree(addons)).toEqual(before);
  });

  it("replaces only our folders, without old files and tests", () => {
    const log = install(source, game, false).join("\n");
    expect(tree(join(addons, "ForeverGuide"))).toEqual(["Data", "Data/new.lua", "ForeverGuide.toc"]);
    expect(tree(join(addons, "ForeverGuide_Test"))).toEqual(["ForeverGuide_Test.toc"]);
    expect(readFileSync(join(addons, "AdventureLog/mine.lua"), "utf8")).toBe("keep");
    expect(readFileSync(join(addons, "ForeverGuideOther/x.lua"), "utf8")).toBe("keep");
    expect(readFileSync(join(addons, "ForeverGuide_Old/x.lua"), "utf8")).toBe("x");
    expect(log).toContain("delete by hand if unused: ForeverGuide_Old");
  });

  it("removes the folders of 0.3 and older, and no other", () => {
    write(join(addons, "ForeverGuide_UI/ForeverGuide_UI.toc"), "## LoadOnDemand: 1\n## X-ForeverGuide-Part: UI\n");
    write(join(addons, "ForeverGuide_20_22/ForeverGuide_20_22.toc"), "## X-ForeverGuide-Data: 20_22\n");
    write(join(addons, "ForeverGuide_20_22/Data/x.lua"), "x");
    write(join(addons, "ForeverGuide_All/ForeverGuide_All.toc"), "## DefaultState: disabled\n");
    write(join(addons, "ForeverGuide_TestLoadA/ForeverGuide_TestLoadA.toc"), "toc");
    write(join(addons, "ForeverGuide_Mine/ForeverGuide_Mine.toc"), "## Title: somebody's own\n");
    expect(isOldPart(addons, "ForeverGuide_UI")).toBe(true);
    expect(isOldPart(addons, "ForeverGuide_Mine")).toBe(false);
    const before = tree(addons);
    expect(install(source, game, true).join("\n")).toContain("would remove ForeverGuide_20_22");
    expect(tree(addons)).toEqual(before);
    const log = install(source, game, false).join("\n");
    expect(readdirSync(addons).sort()).toEqual(["AdventureLog", "ForeverGuide", "ForeverGuideOther", "ForeverGuide_Mine", "ForeverGuide_Old", "ForeverGuide_Test"]);
    expect(log).toContain("removed ForeverGuide_All");
    expect(log).toContain("delete by hand if unused: ForeverGuide_Mine, ForeverGuide_Old");
  });

  it("refuses a missing game folder, and a file in the way before changing anything", () => {
    expect(() => install(source, join(game, "nowhere"), false)).toThrow("No AddOns folder");
    writeFileSync(join(addons, "ForeverGuide_Test"), "a file");
    expect(() => install(source, game, false)).toThrow("not a folder");
    expect(readFileSync(join(addons, "ForeverGuide/old.lua"), "utf8")).toBe("old");
  });

  it("the repo has the guide as one addon and the test recorder, and the release never builds the recorder", () => {
    expect(sourceFolders(ADDON)).toEqual(["ForeverGuide", "ForeverGuide_Test"]);
    const release = readFileSync(new URL("../../.github/workflows/release-addons.yml", import.meta.url), "utf8");
    expect(release).toContain('if [[ "$name" == ForeverGuide_Test* ]]; then');
  });
});
