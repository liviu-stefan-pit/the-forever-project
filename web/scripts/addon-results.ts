/**
 * Reads what the in-game test recorder (addon/ForeverGuide_Test) saved and prints a short summary. Read only.
 *
 *   npm run addon:results                 summary: fail / error / info / skipped / not run / pass by check id
 *   npm run addon:results -- --id p3.taxi everything about one check, every character
 *   npm run addon:results -- --errors     the Lua errors
 *   npm run addon:results -- --perf       the performance log
 *   npm run addon:results -- --game <folder>   the _forever_ folder (or the one above it)
 *
 * Characters print as A, B, ... with race, class and level: their names are folder names and never shown.
 */
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
import { parseArgs } from "node:util";
import { parseSavedVariables } from "../src/state/luaExport.ts";

export const DEFAULT_GAME = "C:/Program Files (x86)/World of Warcraft/_forever_";
const FILE = "ForeverGuide_Test.lua";

type Row = Record<string, unknown>;
const row = (v: unknown): Row => (v && typeof v === "object" && !Array.isArray(v) ? (v as Row) : {});
const rows = (v: unknown): Row[] => (v && typeof v === "object" ? Object.values(v).map(row) : []);
const num = (v: unknown): number => (typeof v === "number" && Number.isFinite(v) ? v : 0);
const str = (v: unknown): string => (v === undefined || v === null ? "" : typeof v === "object" ? JSON.stringify(v) : String(v));

export interface Character {
  /** A, B, ... : never the name. */
  key: string;
  /** Files that could not be read or parsed, without their path. */
  problems: string[];
  me: Row;
  client: Row;
  at: number;
  sessions: number;
  results: Record<string, Row>;
  notes: Record<string, string>;
  catalog: Record<string, Row>;
  errors: Row[];
  errorsDropped: number;
  perf: Row[];
}

/** The _forever_ folder: the given one, or the one inside it. */
export function gameFolder(game: string): string {
  if (existsSync(join(game, "WTF")) || existsSync(join(game, "Interface"))) return game;
  const inner = join(game, "_forever_");
  return existsSync(inner) ? inner : game;
}

const dirs = (path: string): string[] => {
  try {
    return readdirSync(path, { withFileTypes: true }).filter((e) => e.isDirectory()).map((e) => e.name).sort();
  } catch {
    return [];
  }
};

/** SavedVariables folders under WTF/Account/<account>/<realm>/<character>/ that have our file or its backup. */
export function findFolders(game: string): string[] {
  const root = join(gameFolder(game), "WTF", "Account");
  const out: string[] = [];
  for (const account of dirs(root))
    for (const realm of dirs(join(root, account)))
      for (const character of dirs(join(root, account, realm))) {
        const folder = join(root, account, realm, character, "SavedVariables");
        if (existsSync(join(folder, FILE)) || existsSync(join(folder, `${FILE}.bak`))) out.push(folder);
      }
  return out;
}

function emptyCharacter(key: string): Character {
  return { key, problems: [], me: {}, client: {}, at: 0, sessions: 0, results: {}, notes: {}, catalog: {}, errors: [], errorsDropped: 0, perf: [] };
}

/** One character out of its saved file and the client's backup of the file before it: the newest answer of a check wins. */
export function readCharacter(key: string, text: string | undefined, backup?: string): Character {
  const out = emptyCharacter(key);
  const dbs: Row[] = [];
  for (const [name, source] of [["file", text], ["backup", backup]] as const) {
    if (source === undefined) continue;
    try {
      const db = parseSavedVariables(source).ForeverGuideTestDB;
      if (db && typeof db === "object" && !Array.isArray(db)) dbs.push(row(db));
      else out.problems.push(`${name} has no test data`);
    } catch (e) {
      out.problems.push(`${name} is damaged: ${e instanceof Error ? e.message : String(e)}`);
    }
  }
  for (const db of dbs) {
    for (const [id, value] of Object.entries(row(db.results))) {
      const r = row(value);
      const have = out.results[id];
      if (typeof r.s === "string" && (!have || num(r.at) > num(have.at))) out.results[id] = r;
    }
    for (const [id, note] of Object.entries(row(db.notes))) out.notes[id] ??= str(note);
    out.catalog = { ...row(db.catalog), ...out.catalog } as Record<string, Row>;
  }
  const [db] = dbs;
  if (db) {
    out.me = row(db.me);
    out.client = row(db.client);
    out.at = num(db.at);
    out.sessions = num(db.session);
    // The backup of a file that was not restored at login still has the errors of earlier sessions.
    const seen = new Set<string>();
    for (const d of dbs)
      for (const e of rows(d.errors)) {
        if (seen.has(str(e.msg))) continue;
        seen.add(str(e.msg));
        out.errors.push(e);
      }
    out.errorsDropped = num(db.errorsDropped);
    out.perf = rows(db.perf);
  }
  return out;
}

export function readAll(game: string): Character[] {
  return findFolders(game).map((folder, i) => {
    const key = i < 26 ? String.fromCharCode(65 + i) : `#${i + 1}`;
    const load = (name: string): string | undefined => {
      try {
        return readFileSync(join(folder, name), "utf8");
      } catch {
        return undefined;
      }
    };
    return readCharacter(key, load(FILE), load(`${FILE}.bak`));
  });
}

export type Status = "fail" | "error" | "info" | "skip" | "none" | "pass";

export interface Summary {
  id: string;
  phase: string;
  who: string;
  status: Status;
  /** Characters with an answer, by answer. */
  by: Partial<Record<Status, string[]>>;
}

/** Every known check with one verdict: a fail or error on any character beats a pass on another. */
export function summarize(chars: Character[]): Summary[] {
  const known = new Map<string, Row>();
  for (const c of chars) for (const [id, info] of Object.entries(c.catalog)) if (!known.has(id)) known.set(id, row(info));
  for (const c of chars) for (const id of Object.keys(c.results)) if (!known.has(id)) known.set(id, {});
  const order: Status[] = ["fail", "error", "pass", "info", "skip"];
  return [...known]
    .sort(([a, x], [b, y]) => num(x.n) - num(y.n) || a.localeCompare(b))
    .map(([id, info]) => {
      const by: Summary["by"] = {};
      for (const c of chars) {
        const s = c.results[id]?.s;
        if (s === undefined) continue;
        const status = order.find((o) => o === s) ?? "error";
        (by[status] ??= []).push(c.key);
      }
      return { id, phase: str(info.phase), who: str(info.who), status: order.find((o) => by[o]) ?? "none", by };
    });
}

const date = (at: unknown): string => (num(at) > 0 ? new Date(num(at) * 1000).toISOString().slice(0, 16).replace("T", " ") : "?");
const short = (s: string, n: number): string => {
  const line = s.replace(/\s+/g, " ").trim();
  return line.length > n ? `${line.slice(0, n - 3)}...` : line;
};
const who = (c: Character): string =>
  `${c.key} ${[c.me.race, c.me.class, c.me.level].map(str).filter(Boolean).join(" ") || "?"}`;

const INSTALL = "Nothing recorded yet. Install with npm run addon:install, play the checks, then /reload or log out.";

export function printSummary(chars: Character[]): string {
  if (chars.length === 0) return INSTALL;
  const list = summarize(chars);
  const of = (s: Status): Summary[] => list.filter((x) => x.status === s);
  const out: string[] = [];
  for (const c of chars) {
    out.push(`${who(c)}, build ${str(c.client.build) || "?"}, saved ${date(c.at)}, ${c.sessions} logins${c.problems.length ? `. PROBLEM: ${c.problems.join("; ")}` : ""}`);
  }
  out.push(`pass ${of("pass").length}, info ${of("info").length}, FAIL ${of("fail").length}, ERROR ${of("error").length}, skipped ${of("skip").length}, not run ${of("none").length}`);
  for (const s of [...of("fail"), ...of("error")]) {
    const bad = [...(s.by.fail ?? []), ...(s.by.error ?? [])];
    const c = chars.find((x) => bad.includes(x.key));
    const r = c?.results[s.id];
    const good = s.by.pass ? `, passed on ${s.by.pass.join("")}` : "";
    out.push(`${s.status === "fail" ? "FAIL" : "ERROR"} ${s.id} (${bad.join("")}${good}): ${short(str(r?.data), 160) || "answered No"}`);
  }
  if (of("skip").length) out.push(`SKIPPED ${of("skip").map((s) => s.id).join(", ")}`);
  for (const s of of("none")) out.push(`NOT RUN ${s.id}${s.who ? ` (needs ${s.who})` : ""}`);
  for (const c of chars) for (const [id, note] of Object.entries(c.notes)) out.push(`NOTE ${id} (${c.key}): ${short(note, 300)}`);
  if (of("info").length) out.push(`INFO ${of("info").map((s) => s.id).join(", ")}`);
  if (of("pass").length) out.push(`PASS ${of("pass").map((s) => s.id).join(", ")}`);
  const errors = chars.reduce((n, c) => n + c.errors.length, 0);
  out.push(errors ? `LUA ERRORS ${errors} different (--errors)` : "LUA ERRORS none");
  return out.join("\n");
}

export function printId(chars: Character[], id: string): string {
  const out: string[] = [];
  const info = row(chars.map((c) => c.catalog[id]).find(Boolean));
  if (info.title) out.push(`${id}: ${str(info.title)} (phase ${str(info.phase)}${info.who ? `, needs ${str(info.who)}` : ""})`);
  for (const c of chars) {
    const r = c.results[id];
    if (!r) continue;
    const { s, at, data, size: _size, ...rest } = r;
    out.push(`${who(c)}: ${str(s)}, ${date(at)}, ${JSON.stringify(rest)}`);
    if (c.notes[id]) out.push(`note: ${c.notes[id]}`);
    if (data !== undefined) out.push(typeof data === "string" ? data : JSON.stringify(data));
  }
  if (out.length === 0) return `No check ${id}.`;
  if (!chars.some((c) => c.results[id])) out.push("not run");
  return out.join("\n");
}

export function printErrors(chars: Character[]): string {
  const out: string[] = [];
  for (const c of chars) {
    for (const e of c.errors) out.push(`${c.key} x${num(e.n)} ${str(e.where)}${e.check ? ` during ${str(e.check)}` : ""}, level ${str(e.level)} ${str(e.zone)}, ${date(e.at)}\n  ${short(str(e.msg), 600)}`);
    if (c.errorsDropped) out.push(`${c.key}: ${c.errorsDropped} more were not kept`);
  }
  return out.length ? out.join("\n") : "No errors.";
}

export function printPerf(chars: Character[]): string {
  const out: string[] = [];
  for (const c of chars)
    for (const p of c.perf) {
      const { at, tag, level, zone, kb, fps, ...rest } = p;
      out.push(`${c.key} ${date(at)} ${str(tag)}, level ${str(level)} ${str(zone)}: ${str(kb)} KB, ${str(fps)} fps ${JSON.stringify(rest)}`);
    }
  return out.length ? out.join("\n") : "No performance log.";
}

export function run(argv: string[]): string {
  const { values } = parseArgs({
    args: argv,
    options: { game: { type: "string" }, id: { type: "string" }, errors: { type: "boolean" }, perf: { type: "boolean" } },
  });
  const chars = readAll(values.game ?? DEFAULT_GAME);
  if (chars.length === 0) return INSTALL;
  if (values.id) return printId(chars, values.id);
  if (values.errors) return printErrors(chars);
  if (values.perf) return printPerf(chars);
  return printSummary(chars);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  console.log(run(process.argv.slice(2)));
}
