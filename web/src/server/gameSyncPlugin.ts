/**
 * Local game sync for `npm run dev` / `vite preview`: the server reads the addon's sync file straight
 * from the WoW folder, so Sync needs no file picker. Chrome refuses to remember files under
 * Program Files ("contains system files"), which is where WoW installs by default; Node has no
 * such limit. Localhost requests only. The hosted static site has no endpoint and uses the
 * browser file handle instead (see state/gameFileHandle.ts).
 */
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import type { IncomingMessage, ServerResponse } from "node:http";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import type { Connect, Plugin, PreviewServer, ViteDevServer } from "vite";

const DEFAULT_WOW_ROOT = "C:\\Program Files (x86)\\World of Warcraft\\_forever_";
const CONFIG_FILE = fileURLToPath(new URL("../../../config.local.json", import.meta.url));
/** AdventureLog writes it; GuideWebExport.lua is from the old addon of that name. */
const SAVED_VARS_NAMES = ["AdventureLog.lua", "GuideWebExport.lua"];

const STATUS_PATH = "/api/game-sync/status";
const FILE_PATH = "/api/game-sync";

export interface GuideWebExportHit {
  path: string;
  mtimeMs: number;
  bytes: number;
}

export interface FindGuideWebExportOptions {
  wowRoot?: string;
  preferred?: string;
}

interface LocalConfig {
  gwe_saved_variables?: string;
  wow_root?: string;
}

function hitFor(path: string): GuideWebExportHit | null {
  try {
    const st = statSync(path);
    if (!st.isFile()) return null;
    return { path, mtimeMs: st.mtimeMs, bytes: st.size };
  } catch {
    return null;
  }
}

function readLocalConfig(): LocalConfig | null {
  if (!existsSync(CONFIG_FILE)) return null;
  try {
    const raw: unknown = JSON.parse(readFileSync(CONFIG_FILE, "utf8"));
    if (raw === null || typeof raw !== "object" || Array.isArray(raw)) return null;
    const obj = raw as Record<string, unknown>;
    const cfg: LocalConfig = {};
    if (typeof obj.gwe_saved_variables === "string" && obj.gwe_saved_variables.length > 0) {
      cfg.gwe_saved_variables = obj.gwe_saved_variables;
    }
    if (typeof obj.wow_root === "string" && obj.wow_root.length > 0) {
      cfg.wow_root = obj.wow_root;
    }
    return cfg;
  } catch {
    return null;
  }
}

/** Whether a SavedVariables file holds the export. */
function hasExport(path: string): boolean {
  try {
    return readFileSync(path, "utf8").includes("GuideWebExportDB");
  } catch {
    return false;
  }
}

/** Newest file with an export under WTF/Account star /SavedVariables (the account's, not a character's). */
function newestUnder(wowRoot: string): GuideWebExportHit | null {
  const accountDir = join(wowRoot, "WTF", "Account");
  let names: string[];
  try {
    names = readdirSync(accountDir);
  } catch {
    return null;
  }
  let best: GuideWebExportHit | null = null;
  for (const name of names) {
    for (const file of SAVED_VARS_NAMES) {
      const hit = hitFor(join(accountDir, name, "SavedVariables", file));
      if (hit && (best === null || hit.mtimeMs > best.mtimeMs) && hasExport(hit.path)) best = hit;
    }
  }
  return best;
}

/**
 * Locate the sync file. Read-only. Never uses a path supplied over HTTP.
 *
 * `preferred` wins when that file exists. An explicit `wowRoot` or
 * `WOW_FOREVER_ROOT` searches that tree. Otherwise `config.local.json`
 * `gwe_saved_variables` wins when the file exists, then `wow_root`, then the
 * default Forever install path.
 */
export function findGuideWebExport(opts?: FindGuideWebExportOptions): GuideWebExportHit | null {
  if (opts?.preferred) {
    const preferred = hitFor(opts.preferred);
    if (preferred) return preferred;
  }

  const explicitRoot = opts?.wowRoot ?? process.env.WOW_FOREVER_ROOT;
  if (explicitRoot) return newestUnder(explicitRoot);

  const cfg = readLocalConfig();
  if (cfg?.gwe_saved_variables) {
    const preferred = hitFor(cfg.gwe_saved_variables);
    if (preferred) return preferred;
  }
  return newestUnder(cfg?.wow_root ?? DEFAULT_WOW_ROOT);
}

function requestHostname(req: IncomingMessage): string {
  const host = req.headers.host;
  if (!host) return "";
  try {
    return new URL(`http://${host}`).hostname;
  } catch {
    return "";
  }
}

function isLocalhost(hostname: string): boolean {
  return hostname === "localhost" || hostname === "127.0.0.1" || hostname === "::1";
}

function sendJson(res: ServerResponse, status: number, body: unknown): void {
  const payload = JSON.stringify(body);
  res.statusCode = status;
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Cache-Control", "no-store");
  res.setHeader("Content-Length", Buffer.byteLength(payload));
  res.end(payload);
}

function handle(req: IncomingMessage, res: ServerResponse, next: Connect.NextFunction): void {
  const pathname = (req.url ?? "/").split("?")[0] ?? "/";
  if (pathname !== STATUS_PATH && pathname !== FILE_PATH) {
    next();
    return;
  }

  if (!isLocalhost(requestHostname(req))) {
    sendJson(res, 403, { reason: "game sync is localhost only" });
    return;
  }

  if (req.method !== "GET") {
    sendJson(res, 405, { reason: "method not allowed" });
    return;
  }

  const found = findGuideWebExport();
  if (pathname === STATUS_PATH) {
    if (!found) {
      sendJson(res, 200, {
        found: false,
        path: null,
        mtimeMs: null,
        bytes: null,
        reason: "The AdventureLog sync file was not found",
      });
      return;
    }
    sendJson(res, 200, {
      found: true,
      path: found.path,
      mtimeMs: found.mtimeMs,
      bytes: found.bytes,
    });
    return;
  }

  if (!found) {
    sendJson(res, 404, { reason: "The AdventureLog sync file was not found" });
    return;
  }

  let text: string;
  try {
    text = readFileSync(found.path, "utf8");
  } catch {
    sendJson(res, 404, { reason: "The AdventureLog sync file was not found" });
    return;
  }
  res.statusCode = 200;
  res.setHeader("Content-Type", "text/plain; charset=utf-8");
  res.setHeader("Cache-Control", "no-store");
  res.setHeader("Content-Length", Buffer.byteLength(text));
  res.end(text);
}

function attach(server: ViteDevServer | PreviewServer): void {
  server.middlewares.use(handle);
}

export function gameSyncPlugin(): Plugin {
  return {
    name: "game-sync",
    configureServer: attach,
    configurePreviewServer: attach,
  };
}
