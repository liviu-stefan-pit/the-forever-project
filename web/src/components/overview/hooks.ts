import { useCallback, useEffect, useRef, useState, useSyncExternalStore, type KeyboardEvent, type RefObject } from "react";
import type { OverviewGuide } from "../../lib/routeOverview";
import { useEngine, useProgressActions } from "../../state/progress";

/** Width of an element, kept up to date. */
export function useWidth<T extends HTMLElement>(initial = 900): [RefObject<T | null>, number] {
  const ref = useRef<T>(null);
  const [width, setWidth] = useState(initial);
  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    const read = () => el.clientWidth > 0 && setWidth(el.clientWidth);
    read();
    const ro = new ResizeObserver(read);
    ro.observe(el);
    return () => ro.disconnect();
  }, []);
  return [ref, width];
}

/** Becomes true (and stays true) once the element has been on screen, so charts draw when they are seen. */
export function useSeen<T extends HTMLElement>(): [RefObject<T | null>, boolean] {
  const ref = useRef<T>(null);
  const [seen, setSeen] = useState(false);
  useEffect(() => {
    const el = ref.current;
    if (!el || seen) return;
    const io = new IntersectionObserver((e) => e.some((x) => x.isIntersecting) && setSeen(true), { threshold: 0.1 });
    io.observe(el);
    return () => io.disconnect();
  }, [seen]);
  return [ref, seen];
}

/** Counts up to `value`. Goes straight there under reduced motion or in a hidden page (no frames run there). */
export function useCountUp(value: number, ms = 900): number {
  const [shown, setShown] = useState(value);
  const last = useRef(0);
  useEffect(() => {
    const from = last.current;
    if (document.hidden || matchMedia("(prefers-reduced-motion: reduce)").matches) {
      last.current = value;
      setShown(value);
      return;
    }
    const t0 = performance.now();
    const tick = (t: number) => {
      const k = Math.min(1, Math.max(0, (t - t0) / ms));
      last.current = from + (value - from) * (1 - (1 - k) ** 3);
      setShown(last.current);
      if (k < 1) raf = requestAnimationFrame(tick);
    };
    let raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [value, ms]);
  return shown;
}

export interface Completion {
  done: number;
  total: number;
}

const noop = () => () => {};

/**
 * Steps done per guide, live. A loaded guide gives the same count as the sidebar (steps this character has);
 * the others count ticks against every step id in the index.
 */
export function useRouteCompletion(guides: readonly OverviewGuide[]): (slug: string) => Completion | undefined {
  const engine = useEngine();
  const store = useProgressActions();
  const read = (): string =>
    JSON.stringify(
      guides.map((g) => {
        const c = engine
          ? (engine.selectGuideCompletion(g.slug) ?? engine.selectMarkedCompletion(g.slug, g.stepIds))
          : { done: store.countDone(g.slug, undefined, g.stepIds), total: g.stepIds.length };
        return [g.slug, c?.done ?? 0, c?.total ?? 0];
      }),
    );
  const sig = useSyncExternalStore(engine?.subscribe ?? noop, read, read);
  return useCallback(
    (slug) => {
      const row = (JSON.parse(sig) as [string, number, number][]).find((r) => r[0] === slug);
      return row && row[2] > 0 ? { done: row[1], total: row[2] } : undefined;
    },
    [sig],
  );
}

/** Which data point the pointer or the arrow keys are on. */
export function usePick(count: number) {
  const [pick, setPick] = useState<number | undefined>();
  const onKeyDown = (e: KeyboardEvent) => {
    if (e.key === "Escape") return setPick(undefined);
    const d = e.key === "ArrowRight" ? 1 : e.key === "ArrowLeft" ? -1 : 0;
    if (!d) return;
    e.preventDefault();
    setPick((p) => Math.min(count - 1, Math.max(0, p === undefined ? (d > 0 ? 0 : count - 1) : p + d)));
  };
  return { pick, setPick, onKeyDown };
}
