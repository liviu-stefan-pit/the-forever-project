import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { describe, expect, it } from "vitest";

const rules = readFileSync(fileURLToPath(new URL("../public/_redirects", import.meta.url)), "utf8")
  .split("\n")
  .map((line) => line.trim())
  .filter((line) => line && !line.startsWith("#"))
  .map((line) => line.split(/ +/));

describe("_redirects", () => {
  // Cloudflare Pages answers /index.html with a 308 to the front page.
  it("serves the shell from the root, not from index.html", () => {
    expect(rules.length).toBeGreaterThan(0);
    for (const [, target, status] of rules) expect([target, status]).toEqual(["/", "200"]);
  });

  it("covers every page that has no HTML file of its own", () => {
    expect(rules.map(([from]) => from)).toEqual(expect.arrayContaining(["/quest/*", "/profile", "/transfer", "/guide"]));
  });
});
