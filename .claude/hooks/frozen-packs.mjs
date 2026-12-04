// PreToolUse hook: a Claude Code edit to a play-tested route pack always asks the user first.
//
// A pack is play-tested when its pack.json under research/routes/ has "status": "play-tested".
// Edit, Write, MultiEdit and NotebookEdit ask when their file is inside such a pack. Bash and
// PowerShell ask when the command names such a pack's folder. Everything else passes untouched.
// The rule behind it is in CLAUDE.md ("Play-tested routes are frozen"); CI enforces it too
// (web/scripts/frozen-packs.ts).
import { readdirSync, readFileSync } from "node:fs";
import { join, relative, resolve, sep } from "node:path";

const root = resolve(process.env.CLAUDE_PROJECT_DIR || process.cwd());
const routes = join(root, "research", "routes");

function frozenPacks(dir, out = []) {
  let entries;
  try {
    entries = readdirSync(dir, { withFileTypes: true });
  } catch {
    return out;
  }
  for (const e of entries) {
    const full = join(dir, e.name);
    if (e.isDirectory()) frozenPacks(full, out);
    else if (e.name === "pack.json") {
      try {
        const m = JSON.parse(readFileSync(full, "utf8"));
        if (m.status === "play-tested") out.push({ id: m.id || dir, dir });
      } catch {
        // An unreadable pack.json is not a frozen one.
      }
    }
  }
  return out;
}

const norm = (p) => (process.platform === "win32" ? p.toLowerCase() : p);

function ask(pack, what) {
  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "ask",
        permissionDecisionReason:
          `${what} touches the play-tested route pack '${pack.id}', which is frozen. ` +
          `Allow only if you brought new play data and asked for this route to be updated.`,
      },
    }),
  );
}

let input = "";
process.stdin.setEncoding("utf8");
process.stdin.on("data", (c) => (input += c));
process.stdin.on("end", () => {
  let payload;
  try {
    payload = JSON.parse(input);
  } catch {
    return;
  }
  const tool = payload.tool_name;
  const ti = payload.tool_input || {};
  const packs = frozenPacks(routes);
  if (packs.length === 0) return;

  if (tool === "Bash" || tool === "PowerShell") {
    const cmd = norm(String(ti.command || "").replace(/\\/g, "/"));
    for (const p of packs) {
      const rel = norm(relative(root, p.dir).split(sep).join("/"));
      // "research/routes/horde-1-20/zephras-isle" and the shorter "horde-1-20/zephras-isle".
      const short = rel.split("/").slice(-2).join("/");
      if (new RegExp(`${short.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}(?![\\w-])`).test(cmd)) {
        return ask(p, "This command");
      }
    }
    return;
  }

  const file = ti.file_path || ti.notebook_path;
  if (!file) return;
  const abs = norm(resolve(root, file));
  for (const p of packs) {
    const dir = norm(p.dir) + (process.platform === "win32" ? "\\" : "/");
    if (abs.startsWith(dir)) return ask(p, "This edit");
  }
});
