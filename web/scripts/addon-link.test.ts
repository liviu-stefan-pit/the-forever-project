import { existsSync, lstatSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { install } from "./addon-install.ts";
import { kind, link, unlink } from "./addon-link.ts";

let root: string, source: string, game: string, addons: string;
beforeEach(() => {
  root = realpathSync(mkdtempSync(join(tmpdir(), "fg-link-")));
  source = join(root, "addon");
  game = join(root, "_forever_");
  addons = join(game, "Interface", "AddOns");
  mkdirSync(addons, { recursive: true });
  for (const n of ["ForeverGuide", "ForeverGuide_UI", "AdventureLog"]) {
    mkdirSync(join(source, n), { recursive: true });
    writeFileSync(join(source, n, `${n}.toc`), "## Interface: 16001\n## Version: 1\n");
    writeFileSync(join(source, n, "a.lua"), "one");
  }
  mkdirSync(join(addons, "Questie"));
});
afterEach(() => rmSync(root, { recursive: true, force: true }));

describe("addon:link", () => {
  it("links only ForeverGuide folders, and an edit shows through", () => {
    link(source, game, false);
    expect(lstatSync(join(addons, "ForeverGuide")).isSymbolicLink()).toBe(true);
    expect(existsSync(join(addons, "AdventureLog"))).toBe(false);
    writeFileSync(join(source, "ForeverGuide", "a.lua"), "two");
    expect(readFileSync(join(addons, "ForeverGuide", "a.lua"), "utf8")).toBe("two");
    expect(link(source, game, false)[0]).toBe("already linked ForeverGuide");
  });
  it("a dry run changes nothing", () => {
    link(source, game, true);
    expect(existsSync(join(addons, "ForeverGuide"))).toBe(false);
  });
  it("never replaces a real folder or a foreign link, and then makes no link at all", () => {
    mkdirSync(join(addons, "ForeverGuide_UI"));
    expect(() => link(source, game, false)).toThrow(/ForeverGuide_UI/);
    expect(existsSync(join(addons, "ForeverGuide"))).toBe(false);
    rmSync(join(addons, "ForeverGuide_UI"), { recursive: true });
    symlinkSync(join(addons, "Questie"), join(addons, "ForeverGuide_UI"), "junction");
    expect(() => link(source, game, false)).toThrow(/ForeverGuide_UI/);
    expect(kind(join(addons, "ForeverGuide_UI"), join(source, "ForeverGuide_UI"))).toBe("other");
  });
  it("unlink removes the link and leaves what it points at, real folders and foreign links", () => {
    link(source, game, false);
    unlink(source, game, false);
    expect(existsSync(join(addons, "ForeverGuide"))).toBe(false);
    expect(readFileSync(join(source, "ForeverGuide", "a.lua"), "utf8")).toBe("one");
    mkdirSync(join(addons, "ForeverGuide"));
    writeFileSync(join(addons, "ForeverGuide", "mine.lua"), "keep");
    expect(unlink(source, game, false)[0]).toMatch(/left alone ForeverGuide/);
    expect(existsSync(join(addons, "ForeverGuide", "mine.lua"))).toBe(true);
    expect(existsSync(join(addons, "Questie"))).toBe(true);
  });
  it("addon:install leaves links alone and says so", () => {
    link(source, game, false);
    expect(install(source, game, false).join("\n")).toMatch(/linked ForeverGuide/);
    expect(lstatSync(join(addons, "ForeverGuide")).isSymbolicLink()).toBe(true);
    expect(readFileSync(join(source, "ForeverGuide", "a.lua"), "utf8")).toBe("one");
  });
});
