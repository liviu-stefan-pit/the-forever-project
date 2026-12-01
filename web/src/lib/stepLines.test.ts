import { describe, expect, it } from "vitest";
import type { Action, RichText } from "../data/schema";
import { stepLines } from "./stepLines";

const text = (...lines: string[]): RichText[] => lines.map((t) => ({ segments: [{ t }] }) as RichText);
const goto = (x: number, y: number) => ({ type: "goto", at: { x, y, zone: "Un'Goro Crater" } }) as unknown as Action;
const act = (type: "accept" | "turnin" | "complete", questId: number, label: string) => ({ type, questId, label }) as unknown as Action;
const ways = (lines: RichText[], actions: Action[]) => stepLines(lines, actions).lines.map((l) => l.ways.map((w) => [w.at.x, w.at.y]));

describe("stepLines waypoints", () => {
  it("puts each waypoint on its own line, not on the heading that names every quest", () => {
    const lines = text(
      "Optional: Beware of Pterrordax and Lost!, in the west.",
      "Beware of Pterrordax (43.5, 8.4): accept Beware of Pterrordax.",
      "Spraggle Frock (43.6, 8.5): accept Lost!.",
      "Beware of Pterrordax: 10 Pterrordax (50-52), 44-58, 9-91.",
      "Ringo (51.9, 49.9): turn in Lost!.",
      "Spraggle Frock (43.6, 8.5): turn in Beware of Pterrordax.",
    );
    const actions = [
      goto(43.53, 8.44), act("accept", 1, "Beware of Pterrordax"),
      goto(43.62, 8.5), act("accept", 2, "Lost!"),
      goto(35, 50), act("complete", 1, "Beware of Pterrordax"),
      goto(51.9, 49.85), act("turnin", 2, "Lost!"),
      goto(43.62, 8.5), act("turnin", 1, "Beware of Pterrordax"),
    ];
    expect(ways(lines, actions)).toEqual([[], [[43.53, 8.44]], [[43.62, 8.5]], [[35, 50]], [[51.9, 49.85]], [[43.62, 8.5]]]);
    expect(stepLines(lines, actions).lines.map((l) => l.marks.map((m) => m.action.type))).toEqual([[], ["accept"], ["accept"], ["complete"], ["turnin"], ["turnin"]]);
  });

  it("tells accept and turn-in at one NPC apart when no coordinates are printed", () => {
    const lines = text("Torwa: accept The Apes.", "The Apes: 2 pelts each.", "Torwa: turn in The Apes.");
    const actions = [goto(71.6, 76), act("accept", 1, "The Apes"), goto(65, 16), act("complete", 1, "The Apes"), goto(71.6, 76), act("turnin", 1, "The Apes")];
    expect(ways(lines, actions)).toEqual([[[71.6, 76]], [[65, 16]], [[71.6, 76]]]);
  });

  it("uses a printed area when the line doesn't name the quest", () => {
    const lines = text("West trip (30-70, 30-70):", "Darkhounds (37-43, 40-47): 6 hides.", "Warriors (30-34, 46-51).", "Then go home.");
    expect(ways(lines, [goto(39.6, 43), act("complete", 1, "Hides"), goto(32.1, 47.7), act("complete", 2, "War")])).toEqual([[], [[39.6, 43]], [[32.1, 47.7]], []]);
  });

  it("shows a place once on a line and keeps a bare waypoint with the one it leads to", () => {
    const lines = text("Krang: accept Sparring Match, then turn it in.", "Basilisks for Bump.");
    const actions = [goto(48.4, 63.7), act("accept", 1, "Sparring Match"), goto(48.4, 63.7), act("turnin", 1, "Sparring Match"), goto(74.7, 60.2), goto(71.2, 90.7), act("complete", 2, "Bump")];
    expect(ways(lines, actions)).toEqual([[[48.4, 63.7]], [[74.7, 60.2], [71.2, 90.7]]]);
  });
});
