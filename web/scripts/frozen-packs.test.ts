import { describe, expect, it } from "vitest";
import { approvedPackIds, findViolations, frozenPacksAt, type FrozenPack } from "./frozen-packs.ts";

const ZEPHRAS: FrozenPack = { id: "zephras-isle", dir: "research/routes/horde-1-20/zephras-isle/" };

describe("frozen packs", () => {
  it("flags any file inside a frozen pack", () => {
    const v = findViolations(
      [ZEPHRAS],
      [
        "research/routes/horde-1-20/zephras-isle/03-valanaar.json",
        "research/routes/horde-1-20/zephras-isle/pack.json",
        "research/routes/horde-1-20/barrens-12-20/01-entry-and-crossroads.json",
      ],
      new Set(),
    );
    expect(v.map((x) => x.path)).toEqual([
      "research/routes/horde-1-20/zephras-isle/03-valanaar.json",
      "research/routes/horde-1-20/zephras-isle/pack.json",
    ]);
  });

  it("does not match a sibling folder that only shares the prefix", () => {
    expect(findViolations([ZEPHRAS], ["research/routes/horde-1-20/zephras-isle-2/pack.json"], new Set())).toEqual([]);
  });

  it("lets a pack through only when a trailer names it", () => {
    const changed = ["research/routes/horde-1-20/zephras-isle/03-valanaar.json"];
    expect(findViolations([ZEPHRAS], changed, approvedPackIds("Fix\n\nPlay-Data-Update: zephras-isle\n"))).toEqual([]);
    expect(findViolations([ZEPHRAS], changed, approvedPackIds("Fix\n\nPlay-Data-Update: durotar-1-12\n"))).toHaveLength(1);
    expect(findViolations([ZEPHRAS], changed, approvedPackIds("Fix zephras-isle"))).toHaveLength(1);
  });

  it("reads several ids from one trailer", () => {
    expect([...approvedPackIds("play-data-update: a, b\n")]).toEqual(["a", "b"]);
  });

  it("finds the play-tested packs in this repository", () => {
    expect(frozenPacksAt("HEAD")).toContainEqual(ZEPHRAS);
  });
});
