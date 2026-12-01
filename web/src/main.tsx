import "./legacyHash";
import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { RouterProvider } from "react-router";
import { loadGuide, loadGuideIndex, loadQuestSteps } from "./data/loader";
import { router } from "./router";
import { reloadOnStaleChunk } from "./staleChunk";
import { startSearchWorker } from "./search/workerClient";
import { ProfileProgressProvider } from "./state/profiles";
// Self-hosted fonts (no third-party font requests): only the weights the UI uses.
import "@fontsource/cinzel/600.css";
import "@fontsource/cinzel/700.css";
import "@fontsource/cinzel/800.css";
import "@fontsource/source-sans-3/400.css";
import "@fontsource/source-sans-3/500.css";
import "@fontsource/source-sans-3/600.css";
import "@fontsource/source-sans-3/700.css";
import "./index.css";

/**
 * Start the data this page needs before React mounts. It goes through the loader, so the pages
 * that ask for the same files later get the same request. Built pages also name these files in
 * `<link rel="preload">` tags (scripts/build-seo.ts), which start them before this script runs.
 */
function warmRouteData(): void {
  const slug = /^\/guide\/([^/]+)/.exec(window.location.pathname)?.[1];
  if (slug) void loadGuide(decodeURIComponent(slug)).catch(() => undefined);
  void loadGuideIndex().catch(() => undefined);
  void loadQuestSteps().catch(() => undefined);
}

/** The faction landing page (`/`) needs none of the guide data: let it paint and animate first. */
function onLanding(): boolean {
  return window.location.pathname === (import.meta.env.BASE_URL || "/");
}

if (onLanding()) {
  // Warm up after a short idle, or at once when the visitor leaves the landing page.
  let started = false;
  let unsubscribe = () => {};
  const start = () => {
    if (started) return;
    started = true;
    unsubscribe();
    warmRouteData();
    startSearchWorker();
  };
  unsubscribe = router.subscribe((state) => {
    if (state.location.pathname !== "/") start();
  });
  window.setTimeout(start, 2500);
} else {
  warmRouteData();
  startSearchWorker();
}

/** Offline support and "Add to Home Screen" (production builds only; dev keeps plain reloads). */
if (import.meta.env.PROD && "serviceWorker" in navigator && window.isSecureContext) {
  window.addEventListener("load", () => {
    void navigator.serviceWorker.register(`${import.meta.env.BASE_URL}sw.js`, { scope: import.meta.env.BASE_URL }).catch(() => undefined);
  });
}

reloadOnStaleChunk();

const root = document.getElementById("root");
if (!root) throw new Error("#root element missing");

createRoot(root).render(
  <StrictMode>
    <ProfileProgressProvider>
      <RouterProvider router={router} />
    </ProfileProgressProvider>
  </StrictMode>,
);
