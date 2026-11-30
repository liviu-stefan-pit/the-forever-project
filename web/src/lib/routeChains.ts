/**
 * Horde 1–60 play order. One definition.
 * Shared tail packs (Barrens and 20–60) have the same neighbor in every chain.
 */
import type { RouteStyle } from "../data/schema";

/** Play order for the split 20–60 Horde route. Guide slugs, not step ids. */
export const HORDE_20_60_PACKS = [
  "horde-20-40-01-barrens-a",
  "horde-20-40-02-barrens-b",
  "horde-20-40-03-stonetalon-ashenvale-hillsbrad",
  "horde-20-40-04-needles",
  "horde-20-40-05-desolace",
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
] as const;

export type Horde2060Pack = (typeof HORDE_20_60_PACKS)[number];

/** Last pack of the 1–60 route. No successor in either style. */
export const FINAL_LEVELING_PACK: Horde2060Pack = "horde-40-60-09-wrapup";

const TAIL = ["barrens-12-20", ...HORDE_20_60_PACKS] as const;

export interface RouteChain {
  id: string;
  title: string;
  packs: Record<RouteStyle, readonly string[]>;
  /** How this chain was discovered from pack endings. */
  handoff: string;
}

export const ROUTE_CHAINS: readonly RouteChain[] = [
  {
    id: "orc",
    title: "Durotar → Barrens → 20-60",
    packs: {
      balanced: ["durotar-1-12", ...TAIL],
    },
    handoff:
      "durotar-1-12 last step leaves Orgrimmar west gate into the Barrens (Far Watch). barrens-12-20 ends on grind-to-20 (Stormsnouts north of Camp Taurajo until level 20), which the first 20-40 pack names as its start. 40-60 continues from the end of 20-40.",
  },
  {
    id: "tauren",
    title: "Mulgore → Barrens → 20-60",
    packs: {
      balanced: ["mulgore-1-12", ...TAIL],
    },
    handoff:
      "mulgore-1-12 last step runs east to Thork at the Crossroads. Then the same Barrens → 20-60 tail.",
  },
  {
    id: "undead",
    title: "Tirisfal → Silverpine → Barrens → 20-60",
    packs: {
      balanced: ["tirisfal-1-12", "silverpine-11-15", ...TAIL],
    },
    handoff:
      "tirisfal-1-12 goes south into silverpine-11-15 (Delivery to Silverpine Forest); silverpine ends at about 16, then the zeppelin joins barrens-12-20. Then 20-60.",
  },
  {
    id: "skyborne",
    title: "Zephras Isle → Barrens → 20-60",
    packs: {
      balanced: ["zephras-isle", ...TAIL],
    },
    handoff:
      "zephras-isle ends on the road from Thunder Bluff to the Crossroads (skycutter to Skywatcher Plateau, then Camp Taurajo), joining barrens-12-20 at Town stop 5, level 14.",
  },
];

const NEXT: Record<RouteStyle, Map<string, string | undefined>> = {
  balanced: neighborIndex("balanced", 1),
};
const PREV: Record<RouteStyle, Map<string, string | undefined>> = {
  balanced: neighborIndex("balanced", -1),
};

/** Next slug when every chain that contains `slug` agrees. Undefined when the slug is absent or neighbors disagree. */
export function resolveNextGuide(slug: string, routeStyle: RouteStyle): string | undefined {
  return NEXT[routeStyle].get(slug);
}

export function resolvePrevGuide(slug: string, routeStyle: RouteStyle): string | undefined {
  return PREV[routeStyle].get(slug);
}

/** True when `slug` is on a chain and neither style has a successor (the wrapup pack). */
export function isChainTerminal(slug: string): boolean {
  const onChain = ROUTE_CHAINS.some(
    (c) => c.packs.balanced.includes(slug),
  );
  if (!onChain) return false;
  return resolveNextGuide(slug, "balanced") === undefined;
}

function neighborIndex(style: RouteStyle, delta: 1 | -1): Map<string, string | undefined> {
  const votes = new Map<string, Set<string | undefined>>();
  for (const chain of ROUTE_CHAINS) {
    const packs = chain.packs[style];
    for (let i = 0; i < packs.length; i++) {
      const slug = packs[i]!;
      const neighbor = packs[i + delta];
      let set = votes.get(slug);
      if (!set) {
        set = new Set();
        votes.set(slug, set);
      }
      set.add(neighbor);
    }
  }
  const out = new Map<string, string | undefined>();
  for (const [slug, set] of votes) {
    out.set(slug, set.size === 1 ? [...set][0] : undefined);
  }
  return out;
}

/** Starting zone (`firstGuide` slug) each race begins in unless the player picked another. Matches `GuideIndex.starts`. */
const RACE_START: Readonly<Record<string, string>> = {
  Orc: "durotar-1-12",
  Troll: "durotar-1-12",
  Tauren: "mulgore-1-12",
  Undead: "tirisfal-1-12",
  Scourge: "tirisfal-1-12",
  Skyborne: "zephras-isle",
};

/** "Zephras Isle" for `zephras-isle`: the first name in the chain's title. */
export function startName(slug: string): string {
  return ROUTE_CHAINS.find((c) => c.packs.balanced[0] === slug)?.title.split(" → ")[0] ?? slug;
}

/** The starting zone a character came from: the chosen one, else the race's own. Undefined when neither is known. */
export function startOf(race: string | undefined, chosen: string | undefined): string | undefined {
  if (chosen && ROUTE_CHAINS.some((c) => c.packs.balanced[0] === chosen)) return chosen;
  return race ? RACE_START[race] : undefined;
}

/** `a` comes before `b` on a chain that has both. */
export function isChainBefore(a: string | undefined, b: string | undefined): boolean {
  if (!a || !b) return false;
  return ROUTE_CHAINS.some((c) => {
    const i = c.packs.balanced.indexOf(a);
    return i >= 0 && i < c.packs.balanced.indexOf(b);
  });
}
