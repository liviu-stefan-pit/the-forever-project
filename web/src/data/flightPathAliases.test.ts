import { expect, it } from "vitest";
import type { Profile } from "./schema";
import { flightPathKnown } from "../state/questProgress.ts";

const knows = (name: string, place: string) =>
  flightPathKnown({ flightPaths: [{ name }] } as unknown as Profile, { place });

it("does not take Revantusk Village for the Riverglades flight path", () => {
  expect(knows("Revantusk Village, The Hinterlands", "Riverglades")).toBe(false);
  expect(knows("Rog'mar, Riverglades", "Riverglades")).toBe(true);
});
