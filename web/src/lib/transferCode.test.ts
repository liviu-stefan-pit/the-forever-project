import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import type { GuideIndex, Profile } from "../data/schema";
import { buildPayload, decodePayload, encodePayload, indexBuildKey, indexStepIds, MAX_QR_URL, payloadMatchesIndex, payloadToProfileJson } from "./transferCode";

const index = JSON.parse(readFileSync(join(__dirname, "../../public/data/guide_index.json"), "utf8")) as GuideIndex;

function profileAtLevel40(): Profile {
  const ids = indexStepIds(index);
  // Every step of the Orc chain through the 20-40 packs done.
  const upTo = ids.indexOf(index.entries!.find((e) => e.slug === "horde-40-60-01-riverglades-stv")!.stepIds[0]!);
  const steps: Profile["steps"] = {};
  ids.slice(0, upTo).forEach((id, i) => {
    if (!id.startsWith("mulgore") && !id.startsWith("tirisfal") && !id.startsWith("zephras") && !id.startsWith("silverpine")) steps[id] = i % 97 === 0 ? { skipped: true, at: 1 } : { done: true, at: 1 };
  });
  const quests: Profile["quests"] = {};
  for (let q = 0; q < 900; q++) quests[800 + q * 7] = q % 50 === 0 ? "skipped" : "done";
  for (let q = 0; q < 20; q++) quests[90000 + q * 13] = "accepted";
  return {
    id: "x",
    name: "Grommash",
    race: "Orc",
    cls: "Warrior",
    level: 40,
    routeStyle: "balanced",
    role: "tank",
    professions: ["Mining", "Skinning"],
    options: { showOptional: true, hideDone: false, dungeons: true },
    steps,
    quests,
    addedQuests: [123],
    current: { guide: "horde-40-60-01-riverglades-stv", step: "abc" },
    createdAt: 1,
    updatedAt: 1,
    schema: 1,
  };
}

describe("transfer code", () => {
  it("round-trips a level 40 profile and fits a QR code", async () => {
    const p = profileAtLevel40();
    const code = await encodePayload(buildPayload(p, index));
    const url = `https://example.pages.dev/#/transfer?d=${code}`;
    expect(url.length).toBeLessThan(MAX_QR_URL);
    const back = JSON.parse(payloadToProfileJson(await decodePayload(code), index, 5)) as Profile;
    expect(Object.keys(back.steps).length).toBe(Object.keys(p.steps).length);
    expect(Object.entries(back.steps).filter(([, v]) => "skipped" in v).length).toBe(Object.entries(p.steps).filter(([, v]) => "skipped" in v).length);
    expect(back.quests).toEqual(p.quests);
    expect(back.current).toEqual(p.current);
    expect(back.professions).toEqual(["Mining", "Skinning"]);
    expect(back.options.dungeons).toBe(true);
    expect(back.addedQuests).toEqual([123]);
  });

  it("keys the build on the step list, not the build time", () => {
    const rebuilt = { ...index, generatedAt: "2030-01-01T00:00:00.000Z" };
    expect(indexBuildKey(rebuilt)).toBe(indexBuildKey(index));
    const changed = { ...index, entries: [{ ...index.entries![0]!, stepIds: [...index.entries![0]!.stepIds, "new-step"] }, ...index.entries!.slice(1)] };
    expect(indexBuildKey(changed)).not.toBe(indexBuildKey(index));
  });

  it("still adds the profile from another step list, without step ticks", async () => {
    const p = profileAtLevel40();
    const payload = { ...buildPayload(p, index), build: "something-else" };
    expect(payloadMatchesIndex(payload, index)).toBe(false);
    const back = JSON.parse(payloadToProfileJson(payload, index, 5)) as Profile;
    expect(back.name).toBe("Grommash");
    expect(back.level).toBe(40);
    expect(back.steps).toEqual({});
    expect(back.current).toBeUndefined();
    expect(back.quests).toEqual(p.quests);
  });

  it("opens a code made by an older deploy (timestamp build)", async () => {
    // A real link from a PC: Troll Hunter, level 29, no ticks yet.
    const code =
      "LY47DsIwEESvgqbeIMcKKNkTUNCRis7JWmDF2MH5NCh3R_lUbzTzivlhBueEZnJewNBKX7M8z3RZq4KLgpU-V5fyCUIwHwvGo3P96R6NuPACIZl2besUvQeh9QMYtymMNoHg7Ww9WFeEFKdxNRvjTWitgBD7EfxD3B68wYogYLUQJIbVBWHoXL-nrxw0B4edRsRu0_IH";
    const payload = await decodePayload(code);
    const back = JSON.parse(payloadToProfileJson(payload, index, 5)) as Profile;
    expect(back).toMatchObject({ name: "Skip Loading", race: "Troll", cls: "Hunter", level: 29, routeStyle: "balanced" });
  });

  it("rejects junk", async () => {
    await expect(decodePayload("not-a-code")).rejects.toThrow();
  });
});
