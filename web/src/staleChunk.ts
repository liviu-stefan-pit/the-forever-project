/**
 * A tab left open across a deploy still names the old page files, which the new deploy no longer
 * has: the next page it opens would fail to load. Reload once to pick up the new version.
 */
const KEY = "hgw:stale-chunk-reload";
/** A second failure this soon after a reload is not a stale tab: show the error instead of looping. */
const AGAIN_MS = 60_000;

export function shouldReload(lastReload: number, now: number, online: boolean): boolean {
  return online && !(lastReload > 0 && now - lastReload < AGAIN_MS);
}

export function reloadOnStaleChunk(): void {
  window.addEventListener("vite:preloadError", (event) => {
    try {
      if (!shouldReload(Number(sessionStorage.getItem(KEY)), Date.now(), navigator.onLine)) return;
      sessionStorage.setItem(KEY, String(Date.now()));
    } catch {
      return; // storage blocked: nothing would stop a reload loop
    }
    event.preventDefault();
    window.location.reload();
  });
}
