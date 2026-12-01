/**
 * Floating ForeverGuide promo in the landing page's bottom right corner: an animated scout on a sign
 * that links to `/addons`, with a speech bubble that greets the visitor once per session.
 */
import { useCallback, useEffect, useRef, useState, type MouseEvent } from "react";
import { Link } from "react-router";
import { Icon } from "../ui/Icon";
import { greetingAllowed, markDismissed, markGreeted } from "./addonBeaconState";
import { ScoutMascot } from "./ScoutMascot";

const GREET_DELAY_MS = 2500;
const GREET_MS = 12_000;

export function AddonBeacon({ hidden = false }: { hidden?: boolean }) {
  const [open, setOpen] = useState(false);
  const [paused, setPaused] = useState(false);
  const remaining = useRef(GREET_MS);
  const bubble = useRef<HTMLDivElement>(null);
  const button = useRef<HTMLAnchorElement>(null);

  useEffect(() => {
    if (hidden || !greetingAllowed()) return;
    const t = window.setTimeout(() => {
      markGreeted();
      setOpen(true);
    }, GREET_DELAY_MS);
    return () => window.clearTimeout(t);
  }, [hidden]);

  // Folds away by itself; hovering or focusing the beacon holds the countdown.
  useEffect(() => {
    if (!open || paused) return;
    const start = performance.now();
    const t = window.setTimeout(() => setOpen(false), remaining.current);
    return () => {
      window.clearTimeout(t);
      remaining.current = Math.max(0, remaining.current - (performance.now() - start));
    };
  }, [open, paused]);

  const dismiss = useCallback(() => {
    markDismissed();
    if (bubble.current?.contains(document.activeElement)) button.current?.focus();
    setOpen(false);
  }, []);

  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && dismiss();
    document.addEventListener("keydown", onKey);
    return () => document.removeEventListener("keydown", onKey);
  }, [open, dismiss]);

  if (hidden) return null;

  const follow = (e: MouseEvent) => {
    markDismissed();
    if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
    // The landing page scrolls on phones; open the addons page at its top.
    window.scrollTo(0, 0);
  };

  return (
    <aside
      aria-label="ForeverGuide addon"
      className={`beacon ${open ? "beacon-open" : ""}`}
      onPointerEnter={() => setPaused(true)}
      onPointerLeave={(e) => e.pointerType === "mouse" && setPaused(false)}
      onPointerUp={(e) => e.pointerType !== "mouse" && setPaused(false)}
      onFocus={() => setPaused(true)}
      onBlur={() => setPaused(false)}
    >
      <div ref={bubble} role="status">
        {open && (
          <div className="beacon-bubble" data-testid="addon-bubble">
            <p className="pr-8 font-display text-base font-bold text-bronze-300">Psst, adventurer. <span className="block">Still alt-tabbing?</span></p>
            <p className="mt-1.5 text-sm leading-snug text-ink">
              ForeverGuide puts this route inside WoW: one step at a time, with an arrow to follow.
            </p>
            <Link to="/addons" onClick={follow} className="mt-1 inline-flex min-h-touch items-center text-sm font-semibold text-bronze-400 hover:text-bronze-300">
              <span className="touch:hidden">Take me to it →</span>
              <span className="hidden touch:inline">See the addon (for your PC) →</span>
            </Link>
            <button
              type="button"
              onClick={dismiss}
              aria-label="Close message"
              className="absolute right-1 top-1 inline-flex min-h-touch min-w-touch items-center justify-center rounded-md text-muted hover:text-ink"
            >
              <Icon name="x" className="h-4 w-4" />
            </button>
          </div>
        )}
      </div>

      <Link ref={button} to="/addons" onClick={follow} aria-label="Get the ForeverGuide addon" className="beacon-link">
        <span className="beacon-stage">
          <span className="beacon-hop">
            <ScoutMascot className="beacon-scout" />
          </span>
        </span>
        <span className="beacon-sign">
          <span className="hidden text-[10px] font-bold uppercase tracking-[0.2em] text-bronze-300 sm:block">ForeverGuide</span>
          <span className="font-display text-sm font-bold text-ink sm:text-base">
            <span className="sm:hidden">Addon</span>
            <span className="hidden sm:inline">Get the addon</span>
          </span>
        </span>
      </Link>
    </aside>
  );
}
