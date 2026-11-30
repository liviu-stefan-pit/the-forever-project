/**
 * Guides from before these rules, not rebuilt yet. Take a slug out when you rebuild its pack. Never add one.
 */
export const NOT_REBUILT: ReadonlySet<string> = new Set([
  "horde-20-40-06-stv-arathi",
  "horde-20-40-07-swamp-riverglades",
  "horde-40-60-01-riverglades-stv",
  "horde-40-60-02-riverglades-arathi",
  "horde-40-60-03-tanaris-feralas",
  "horde-40-60-04-hinterlands-azshara",
  "horde-40-60-05-ungoro-felwood",
  "horde-40-60-06-plaguelands",
  "horde-40-60-07-hyjal-winterspring",
  "horde-40-60-08-hyjal-to-60",
  "horde-40-60-09-wrapup",
]);

/** The guide follows docs/ROUTE_CONTINUITY.md: it picks the player up where the one before it left them. */
export const isRebuilt = (slug: string): boolean => !NOT_REBUILT.has(slug);
