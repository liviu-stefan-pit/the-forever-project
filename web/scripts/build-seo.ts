/**
 * After `vite build`, write crawl files into dist:
 * - sitemap.xml for the public pages and every guide
 * - a copy of the built shell for each of those URLs (`guide/<slug>.html`, served at
 *   `/guide/<slug>`), with that page's title, description, canonical and Open Graph tags, and
 *   preload tags for the script chunks and data files the page asks for first
 *
 * Quest, profile and transfer stay on the shared shell (see public/_redirects).
 */
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

export const SITE_ORIGIN = "https://theforeverproject.app";

/** Written into dist. A `robots.txt` in the repo is ignored by the `*.txt` gitignore rule. */
export const ROBOTS_TXT = `User-agent: *
Allow: /
Disallow: /profile
Disallow: /transfer

Sitemap: ${SITE_ORIGIN}/sitemap.xml
`;

const DEFAULT_DESCRIPTION =
  "Free, fan-made Horde 1–60 leveling route for WoW Forever: every starting zone, solo or with dungeons, maps, quest details and class tips.";

export interface SeoPage {
  /** Path beginning with `/`. `/` is the homepage. */
  path: string;
  title: string;
  description: string;
}

export interface GuideMeta {
  slug: string;
  displayName: string;
  minLevel: number;
  maxLevel: number;
  subgroup?: string;
}

/** Public pages, in sitemap order. Guide URLs are appended from the built data. */
export const STATIC_PAGES: readonly SeoPage[] = [
  {
    path: "/",
    title: "The Forever Project — WoW Forever leveling guide",
    description: DEFAULT_DESCRIPTION,
  },
  {
    path: "/about",
    title: "About · The Forever Project",
    description: "What The Forever Project is: a free fan-made Horde leveling guide for WoW Forever, how it is tested, and how to get in touch.",
  },
  {
    path: "/credits",
    title: "Credits · The Forever Project",
    description: "Sources and credits for The Forever Project, including the quest database and the cited public pages.",
  },
  {
    path: "/addons",
    title: "Addons · The Forever Project",
    description: "WoW Forever addons: ForeverGuide shows the Horde 1-40 leveling guide in game; AdventureLog syncs your quest progress to the site.",
  },
  {
    path: "/horde",
    title: "Horde 1–60 · The Forever Project",
    description: "Pick a Horde race and follow the route from level 1 to 60.",
  },
  {
    path: "/overview",
    title: "Route overview · The Forever Project",
    description: "The Horde route from 1 to 60: zones, level brackets, and where the starting zones join.",
  },
  {
    path: "/gold",
    title: "Gold plan · The Forever Project",
    description: "What to save for while leveling: riding, dual spec, and where gold comes from in each level bracket.",
  },
];

export function escapeHtml(value: string): string {
  return value.replace(/&/g, "&amp;").replace(/"/g, "&quot;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
}

export function guidePage(guide: GuideMeta): SeoPage {
  const title = `${guide.displayName} · The Forever Project`;
  const description =
    guide.subgroup === "Dungeons"
      ? `Dungeon guide: ${guide.displayName}. Optional dungeon steps for the Horde route on WoW Forever.`
      : `Horde ${guide.minLevel}–${guide.maxLevel} guide: ${guide.displayName}. Solo route and dungeons for WoW Forever.`;
  return { path: `/guide/${guide.slug}`, title, description };
}

export function pagesFor(guides: readonly GuideMeta[]): SeoPage[] {
  const guidesInOrder = [...guides].sort((a, b) => a.slug.localeCompare(b.slug));
  return [...STATIC_PAGES, ...guidesInOrder.map(guidePage)];
}

/** Replace the shared title and description, and add canonical plus og:url. */
export function applyPageMeta(html: string, page: SeoPage): string {
  const title = escapeHtml(page.title);
  const description = escapeHtml(page.description);
  const url = escapeHtml(pageUrl(page.path));
  let next = html.replace(/<title>[^<]*<\/title>/, `<title>${title}</title>`);
  next = replaceMeta(next, "name", "description", description);
  next = replaceMeta(next, "property", "og:title", title);
  next = replaceMeta(next, "property", "og:description", description);
  next = replaceMeta(next, "name", "twitter:title", title);
  next = replaceMeta(next, "name", "twitter:description", description);
  next = replaceMeta(next, "property", "og:url", url);
  next = replaceLink(next, "canonical", url);
  return next;
}

export function sitemapXml(pages: readonly SeoPage[]): string {
  const urls = pages
    .map((page) => `  <url><loc>${escapeHtml(pageUrl(page.path))}</loc></url>`)
    .join("\n");
  return `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls}\n</urlset>\n`;
}

export function loadGuides(guidesDir: string): GuideMeta[] {
  return readdirSync(guidesDir)
    .filter((name) => name.endsWith(".json"))
    .map((name) => {
      const guide = JSON.parse(readFileSync(join(guidesDir, name), "utf8")) as Partial<GuideMeta>;
      if (!guide.slug || !guide.displayName || guide.minLevel == null || guide.maxLevel == null) {
        throw new Error(`${name} is missing slug, displayName, or levels`);
      }
      return {
        slug: guide.slug,
        displayName: guide.displayName,
        minLevel: guide.minLevel,
        maxLevel: guide.maxLevel,
        ...(guide.subgroup ? { subgroup: guide.subgroup } : {}),
      };
    });
}

/** One chunk in Vite's build manifest (`build.manifest`), keyed by source path. */
export interface ManifestChunk {
  file: string;
  isEntry?: boolean;
  imports?: string[];
  css?: string[];
}
export type BuildManifest = Record<string, ManifestChunk>;

/** The lazy page module behind a public path (see src/router.tsx). */
function pageModule(path: string): string {
  if (path.startsWith("/guide/")) return "src/pages/GuidePage.tsx";
  const name: Record<string, string> = {
    "/": "LandingPage",
    "/about": "AboutPage",
    "/credits": "CreditsPage",
    "/addons": "AddonsPage",
    "/horde": "DashboardPage",
    "/overview": "OverviewPage",
    "/gold": "GoldPage",
  };
  return `src/pages/${name[path]}.tsx`;
}

/** Data files (under /data/) a page fetches as soon as it starts. Keep in step with the pages' hooks. */
export function pageData(path: string): string[] {
  if (path === "/") return ["landing.json"];
  if (path === "/about" || path === "/credits" || path === "/addons") return [];
  // The profile store wants the quest catalog and quest-steps on every guide-side page.
  const shared = ["guide_index.json", "quest-steps.json", "quests-min.json"];
  if (path.startsWith("/guide/")) return [`guides/${encodeURIComponent(path.slice("/guide/".length))}.json`, ...shared];
  return path === "/gold" ? ["gold-plan.json", ...shared] : shared;
}

/** Files of a lazy module and everything it imports, leaving out what the entry script already loads. */
function chunkFiles(manifest: BuildManifest, key: string, js = new Set<string>(), css = new Set<string>(), seen = new Set<string>()) {
  const chunk = manifest[key];
  if (!chunk || chunk.isEntry || seen.has(key)) return { js, css };
  seen.add(key);
  js.add(chunk.file);
  for (const file of chunk.css ?? []) css.add(file);
  for (const dep of chunk.imports ?? []) chunkFiles(manifest, dep, js, css, seen);
  return { js, css };
}

/**
 * `<link>` tags that start a page's own script chunks and first data files while the entry script
 * is still downloading. Without them the browser learns about both only after that script has run.
 * The data tags carry `crossorigin` so the app's `fetch()` reuses the response.
 */
export function preloadTags(page: SeoPage, manifest: BuildManifest): string[] {
  const { js, css } = chunkFiles(manifest, pageModule(page.path));
  const data = pageData(page.path);
  // The quest catalog waits for the route-rebuild tables (data/loader.ts): fetch both together.
  if (data.includes("quests-min.json")) chunkFiles(manifest, "src/lib/reopenRebuilt.ts", js, css);
  return [
    ...[...js].map((file) => `<link rel="modulepreload" crossorigin href="/${file}" />`),
    ...[...css].map((file) => `<link rel="stylesheet" crossorigin href="/${file}" />`),
    ...data.map((file) => `<link rel="preload" as="fetch" crossorigin href="/data/${file}" />`),
  ];
}

function addToHead(html: string, tags: readonly string[]): string {
  return tags.length ? html.replace("</head>", `${tags.map((tag) => `    ${tag}\n`).join("")}  </head>`) : html;
}

/**
 * Write sitemap.xml and one HTML file per public URL. `shellHtml` is the built homepage.
 * A page is `<path>.html`, not `<path>/index.html`: Cloudflare Pages serves the first at `/path`
 * (the canonical URL) and the second only at `/path/`, behind a redirect.
 */
export function writeSeo(distDir: string, shellHtml: string, guides: readonly GuideMeta[], manifest?: BuildManifest): SeoPage[] {
  const pages = pagesFor(guides);
  for (const page of pages) {
    const html = addToHead(applyPageMeta(shellHtml, page), manifest ? preloadTags(page, manifest) : []);
    const file = join(distDir, page.path === "/" ? "index.html" : `${page.path.slice(1)}.html`);
    mkdirSync(dirname(file), { recursive: true });
    writeFileSync(file, html);
  }
  writeFileSync(join(distDir, "sitemap.xml"), sitemapXml(pages));
  writeFileSync(join(distDir, "robots.txt"), ROBOTS_TXT);
  return pages;
}

function pageUrl(path: string): string {
  return path === "/" ? `${SITE_ORIGIN}/` : `${SITE_ORIGIN}${path}`;
}

function replaceMeta(html: string, attr: "name" | "property", key: string, content: string): string {
  const tag = `<meta ${attr}="${key}" content="${content}" />`;
  const re = new RegExp(`<meta\\b[^>]*\\b${attr}="${key}"[^>]*>`, "i");
  if (re.test(html)) return html.replace(re, tag);
  return html.replace("</head>", `    ${tag}\n  </head>`);
}

function replaceLink(html: string, rel: string, href: string): string {
  const tag = `<link rel="${rel}" href="${href}" />`;
  const re = new RegExp(`<link\\b[^>]*\\brel="${rel}"[^>]*>`, "i");
  if (re.test(html)) return html.replace(re, tag);
  return html.replace("</head>", `    ${tag}\n  </head>`);
}

function main(): void {
  const distDir = fileURLToPath(new URL("../dist", import.meta.url));
  const shellPath = join(distDir, "index.html");
  const guidesDir = join(distDir, "data", "guides");
  const shellHtml = readFileSync(shellPath, "utf8");
  const guides = loadGuides(guidesDir);
  // Vite's manifest names the hashed chunk files. It is build input only: not deployed.
  const manifestDir = join(distDir, ".vite");
  const manifestPath = join(manifestDir, "manifest.json");
  const manifest = existsSync(manifestPath) ? (JSON.parse(readFileSync(manifestPath, "utf8")) as BuildManifest) : undefined;
  if (!manifest) console.warn("[seo] no Vite manifest: pages are written without preload tags");
  const pages = writeSeo(distDir, shellHtml, guides, manifest);
  rmSync(manifestDir, { recursive: true, force: true });
  console.log(`[seo] ${pages.length} pages (${guides.length} guides) → sitemap.xml`);
}

const invokedDirectly = process.argv[1] != null && import.meta.url === pathToFileURL(resolve(process.argv[1])).href;
if (invokedDirectly) main();
