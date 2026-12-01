import { parseCredits, type Credits } from "./credits";

/**
 * `CREDITS.md` from the repo root, bundled at build time. Missing file = empty credits.
 * Its own module: the footer imports credits.ts on every page, and must not carry the whole file.
 */
const files = import.meta.glob("../../../CREDITS.md", { query: "?raw", import: "default", eager: true }) as Record<string, string>;
export const CREDITS: Credits = parseCredits(Object.values(files)[0]);
