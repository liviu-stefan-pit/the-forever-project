/** `/addons`: download the in-game addons (ForeverGuide, AdventureLog) from GitHub Releases. */
import { useState, type ReactNode } from "react";
import { copyText } from "../lib/clipboard";
import { Link } from "react-router";
import { Icon } from "../components/ui/Icon";
import { ADVENTURELOG_ZIP_URL, FOREVERGUIDE_ZIP_URL, ISSUES_URL, RELEASES_URL } from "../config";

const CODE = "break-all rounded-sm border border-stroke bg-canvas/60 px-1 py-px font-mono text-xs text-bronze-300";

function Code({ children }: { children: ReactNode }) {
  return <code className={CODE}>{children}</code>;
}

function DownloadButton({ href, children }: { href: string; children: ReactNode }) {
  return (
    <a
      href={href}
      rel="noopener noreferrer"
      className="press inline-flex min-h-touch items-center gap-2 rounded-sm border border-bronze-500 bg-horde-500 px-4 py-2 text-sm font-semibold text-ink shadow-lg shadow-horde-700/40 hover:bg-horde-400 focus-visible:outline-white"
    >
      <Icon name="download" className="h-4 w-4" />
      {children}
    </a>
  );
}

/**
 * The addon's icon (sources in addon/<Name>/branding/, copied by web/scripts/render-addon-icons.mjs).
 * The SVG animates itself and holds still under prefers-reduced-motion; the PNG is the fallback.
 */
function AddonIcon({ id, alt }: { id: string; alt: string }) {
  return (
    <picture className="shrink-0">
      <source type="image/svg+xml" srcSet={`/addons/${id}.svg`} />
      <img
        src={`/addons/${id}-128.png`}
        alt={alt}
        width={64}
        height={64}
        loading="lazy"
        decoding="async"
        className="h-14 w-14 drop-shadow-[0_4px_10px_rgba(0,0,0,0.55)] sm:h-16 sm:w-16"
        data-testid={`addon-icon-${id}`}
      />
    </picture>
  );
}

function Addon({
  id,
  name,
  tag,
  iconAlt,
  children,
  download,
}: {
  id: string;
  name: string;
  tag: string;
  iconAlt: string;
  children: ReactNode;
  download: ReactNode;
}) {
  return (
    <section id={id} aria-labelledby={`${id}-heading`} className="wow-frame panel-animate scroll-mt-20 space-y-4 p-5">
      <div className="flex items-center gap-4">
        <AddonIcon id={id} alt={iconAlt} />
        <div className="flex min-w-0 flex-1 flex-wrap items-baseline justify-between gap-2">
          <h2 id={`${id}-heading`} className="font-display text-xl font-bold text-bronze-400">
            {name}
          </h2>
          <span className="text-[11px] font-semibold uppercase tracking-wider text-muted">{tag}</span>
        </div>
      </div>
      <div className="space-y-3 text-sm leading-relaxed text-ink">{children}</div>
      <div className="flex flex-wrap items-center gap-3">{download}</div>
    </section>
  );
}

/** Phones only: the addons install on the gaming PC, so offer to send this page there instead. */
function PhoneNotice() {
  const [copied, setCopied] = useState(false);
  const url = typeof window !== "undefined" ? window.location.href : "";
  const send = async () => {
    try {
      if (navigator.share) {
        await navigator.share({ title: "Forever Project addons", url });
        return;
      }
    } catch {
      return; // share sheet dismissed
    }
    if (await copyText(url)) {
      setCopied(true);
      window.setTimeout(() => setCopied(false), 1600);
    }
  };
  return (
    <div className="hidden space-y-3 rounded-sm border border-bronze-500/50 bg-frame/70 p-4 text-sm text-ink touch:block" data-testid="addons-phone-notice">
      <p>
        <strong>The addons install on the PC you play on</strong>, not on your phone. Open this page on that PC to download them.
      </p>
      <button
        type="button"
        onClick={send}
        className="press inline-flex min-h-touch items-center gap-2 rounded-sm border border-bronze-500/60 bg-frame px-3 text-sm font-semibold text-ink"
      >
        <Icon name={copied ? "check" : "external"} className="h-4 w-4" />
        {copied ? "Link copied" : "Send this page to your PC"}
      </button>
    </div>
  );
}

export function AddonsPage() {
  return (
    <div className="mx-auto max-w-3xl space-y-5 px-4 py-6 sm:px-6 sm:py-8">
      <header className="space-y-2">
        <h1 className="font-display text-3xl font-bold text-bronze-400">Addons</h1>
        <p className="text-sm text-muted">
          Small, optional addons for <strong className="text-ink">WoW Forever 1.60.x only</strong>. Like the routes, they are{" "}
          <Link to="/about#experimental" className="text-bronze-400 hover:text-bronze-300">
            experimental
          </Link>
          . They are open source; the zips come from the project&apos;s GitHub Releases.
        </p>
      </header>

      <PhoneNotice />

      <Addon
        id="foreverguide"
        name="ForeverGuide"
        tag="Test build"
        iconAlt="ForeverGuide icon: the guide site's F inside two sync arrows"
        download={<DownloadButton href={FOREVERGUIDE_ZIP_URL}>Download ForeverGuide.zip</DownloadButton>}
      >
        <p>
          <strong>The guide inside the game.</strong> The Horde leveling guides, levels 1 to 57, without leaving WoW. It proposes the guide and
          the step that fit your character, shows one thing to do at a time, points an arrow at it, and ticks it when the game confirms it.
        </p>
        <ol className="list-decimal space-y-2 pl-5">
          <li>
            Close the game. Unzip <strong>every</strong> <Code>ForeverGuide</Code> folder of the zip into{" "}
            <Code>World of Warcraft\_forever_\Interface\AddOns\</Code>, so that <Code>AddOns\ForeverGuide\ForeverGuide.toc</Code> exists. They
            belong together: most load only when needed.
          </li>
          <li>
            On the character screen open <strong>AddOns</strong> and tick <strong>ForeverGuide</strong>. Leave{" "}
            <strong>ForeverGuide data: all guides</strong> off.
          </li>
          <li>
            Log in. The window opens by itself; <Code>/fg</Code> or the minimap button shows and hides it.
          </li>
        </ol>
        <p className="rounded-sm border border-bronze-500/40 bg-canvas/40 px-3 py-2 text-sm">
          <strong>First test build.</strong> It has been played on few characters: new characters, Skyborne and levels 36 to 57 least of all. If
          something is wrong, please{" "}
          <a href={ISSUES_URL} target="_blank" rel="noopener noreferrer" className="text-bronze-400 hover:text-bronze-300">
            report it
          </a>{" "}
          with your race, class, level and the step you were on.
        </p>
        <p>
          <strong>Not yet:</strong> Alliance, and levels above 40 (it gives you the link to this site). On a client that is not in English, setting
          your hearthstone and learning a flight path have to be ticked by hand. It does not tick steps on this site; AdventureLog does. It
          sends nothing anywhere.
        </p>
      </Addon>

      <Addon
        id="adventurelog"
        name="AdventureLog"
        tag="Optional"
        iconAlt="AdventureLog icon: an open journal with a quill tracing a route"
        download={<DownloadButton href={ADVENTURELOG_ZIP_URL}>Download AdventureLog.zip</DownloadButton>}
      >
        <p>
          <strong>Sync with the guide.</strong> Saves your character&apos;s progress (completed quests, quest log, level, professions, gold, gear) so the site can tick the quests
          you have already done.
        </p>
        <ol className="list-decimal space-y-2 pl-5">
          <li>
            Unzip it so the file ends up at <Code>World of Warcraft\_forever_\Interface\AddOns\AdventureLog\AdventureLog.toc</Code>.
          </li>
          <li>
            In the addon folder, double-click <Code>Copy to Documents.bat</Code> and leave its window open while you play. It copies the
            export to <Code>Documents\TheForeverProject\GuideWebExport.lua</Code> after every <Code>/reload</Code> or logout.
          </li>
          <li>
            In game, type <Code>/gwe</Code>, then <Code>/reload</Code>. WoW writes the export file only on <Code>/reload</Code> or logout.
          </li>
          <li>
            On the{" "}
            <Link to="/profile" className="text-bronze-400 hover:text-bronze-300">
              Profile
            </Link>{" "}
            page, choose the file in <Code>Documents\TheForeverProject</Code> under Game sync (once), then press Sync after each{" "}
            <Code>/reload</Code>. The file is read in your browser and never uploaded anywhere.
          </li>
        </ol>
        <p className="rounded-sm border border-bronze-500/40 bg-canvas/40 px-3 py-2 text-sm">
          <strong>Why the copy?</strong> WoW writes the file to{" "}
          <Code>World of Warcraft\_forever_\WTF\Account\&lt;account&gt;\SavedVariables\AdventureLog.lua</Code>. When WoW is under Program
          Files, Chrome and Edge refuse that folder (&ldquo;contains system files&rdquo;). Windows may ask before running the .bat the first
          time: choose <strong>More info</strong>, then <strong>Run anyway</strong>, or right-click the downloaded zip, open{" "}
          <strong>Properties</strong> and tick <strong>Unblock</strong> before unzipping.
        </p>
        <p>
          <strong>Diary.</strong> It also keeps a diary of each character while you play: where you go, quests,
          experience, loot, kills, deaths and time. Everything stays on your PC. To help
          improve the routes, you can share it:
        </p>
        <ol className="list-decimal space-y-2 pl-5">
          <li>
            <Code>/adv status</Code>, <Code>/adv pause</Code> and <Code>/adv resume</Code> control the recording.
          </li>
          <li>
            Close the game, then double-click <strong>Export Adventure.bat</strong> in the addon folder. It runs the <Code>export.ps1</Code>{" "}
            script next to it; both are plain text, so you can read them before you run them.
          </li>
          <li>
            The script writes <Code>World of Warcraft\_forever_\Adventures\&lt;Character&gt; - adventure\</Code> and a zip next to it. Send
            that zip only if you want to share your run.
          </li>
        </ol>
      </Addon>

      <p className="text-sm text-muted">
        Older builds and release notes:{" "}
        <a href={RELEASES_URL} target="_blank" rel="noopener noreferrer" className="inline-flex items-center gap-0.5 text-bronze-400 hover:text-bronze-300">
          All versions <Icon name="external" className="h-3 w-3" />
        </a>
      </p>
    </div>
  );
}
