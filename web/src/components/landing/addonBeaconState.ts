/** When the landing page's addon message may pop up, and what the browser remembers about it. */
import { readPref, writePref } from "../../state/ui";

const KEY = "addon-beacon";
const SESSION_KEY = `hgw:${KEY}-shown`;

/** Once per browser session, and never again once the visitor closed it or followed the link. */
export function shouldGreet(dismissed: boolean, shownThisSession: boolean): boolean {
  return !dismissed && !shownThisSession;
}

export function greetingAllowed(): boolean {
  let shown = false;
  try {
    shown = sessionStorage.getItem(SESSION_KEY) === "1";
  } catch {
    /* storage blocked */
  }
  return shouldGreet(readPref(KEY) === "dismissed", shown);
}

export function markGreeted(): void {
  try {
    sessionStorage.setItem(SESSION_KEY, "1");
  } catch {
    /* storage blocked */
  }
}

export function markDismissed(): void {
  writePref(KEY, "dismissed");
}
