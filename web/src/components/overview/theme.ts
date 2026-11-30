/**
 * Lane colours, checked for colour-blind separation in the order they are drawn (Mulgore, Durotar, shared, Zephras,
 * Tirisfal) on the frame colour. A start keeps its colour whichever line is being viewed.
 */
export const TRUNK_COLOR = "#b98a1f";
const LINE_COLORS: Readonly<Record<string, string>> = {
  "durotar-1-12": "#3f8fd6",
  "mulgore-1-12": "#c9524a",
  "zephras-isle": "#8f6fe0",
  "tirisfal-1-12": "#1f9e8f",
};
export const lineColor = (id: string | undefined): string => (id && LINE_COLORS[id]) || TRUNK_COLOR;
export const DONE = "#3d9a5a";
export const FRAME = "#1c150f";
export const GRID = "#33271a";

export const fmtLevel = (n: number): string => (n >= 59.85 ? "60" : String(Math.floor(n + 1e-6)));
export const fmtSpan = (g: { from: number; to: number }): string => `${fmtLevel(g.from)}–${fmtLevel(g.to)}`;
