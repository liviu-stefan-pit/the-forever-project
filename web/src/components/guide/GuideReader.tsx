/**
 * The guide reader: header, zone sections (map header slot + steps), sticky right panel,
 * keyboard navigation, `?step=<id>` deep links and the mobile bottom bar.
 */
import { startTransition, useCallback, useEffect, useLayoutEffect, useMemo, useRef, useState } from "react";
import { Link, useLocation, useNavigate, useSearchParams } from "react-router";
import { dataOf, useGuide, useQuestSteps } from "../../data/hooks";
import type { QuestMap, ZoneMap } from "../../data/loader";
import type { Guide, GuideIndex, Insights, RouteStyle, Step, StepSim, Stop } from "../../data/schema";
import { arrivalStep } from "../../lib/arrival";
import { successorSlug, guideName } from "../../lib/nextGuide";
import { nearMissRowsByStep } from "../../lib/nearMiss";
import { hiddenSummary, isRevealable, layoutSections, type HiddenSummary } from "../../lib/sectionLayout";
import { splitBySection } from "../../lib/grouping";
import { type TipContext } from "../../lib/stepExtras";
import { sectionStepPoints } from "../../lib/stepPoints";
import { linePlainText } from "../../lib/richtext";
import { commandForKey, navReducer, type NavCommand } from "../../state/keyboard";
import {
  useCurrentStepId,
  useEngine,
  useGuideCompletion,
  useProgressActions,
  useProfileUiKey,
  useRouteStyle,
} from "../../state/progress";
import { useUi } from "../../state/ui";
import { useVisibility, useVisibilityLayoutKey, visibilitySignature, type StepVisibility, type VisibilityEvaluator } from "../../state/visibility";
import { stepLeg, visibleRoutePolyline } from "../map/route";
import { QuestDrawer } from "../quest/QuestDrawer";
import { CatchUpPanel } from "./CatchUpPanel";
import { GUIDE_COMPLETE_ID, GuideCompleteCard } from "./GuideCompleteCard";
import { GuideHeader } from "./GuideHeader";
import { MobileGuideBar, SidePanel } from "./SidePanel";
import { hiddenReasonText, questIdsInGuide, ZoneSection } from "./ZoneSection";
import { useProgressiveSections } from "./useProgressiveSections";
import {
  applyScrollCorrection,
  guideAtEnd,
  isUserScrollIntent,
  mapAnchorAcrossVisibility,
  pickCurrentStepId,
  readTopVisibleStepId,
  scrollColumnToEnd,
  takeScrollRequest,
  wantsStartAtTop,
} from "../../lib/guideList";
import { stepPickShouldSkip, stopIsComplete } from "../../state/questProgress";
import { countsInProgress } from "../../state/stepRequirement";
import { useRecomputedSim } from "../../lib/xp/useRecomputedSim";

type ScrollMode = "center" | "nearest" | "end";

/** A continued zone sits a step gap below the block above it, not a zone gap. */
const CONTINUES = "!mt-3";

const EMPTY_ADDED: readonly number[] = [];

/**
 * A "show" reveal opens any hidden step, including one for another class or race, so the
 * player can read it. A deep link alone never opens a filter mismatch.
 */
export function stepIsShown(
  visibility: StepVisibility,
  opts: { revealed: boolean; deepLinked: boolean },
): boolean {
  if (!visibility.visible && visibility.reason === "filter") return opts.revealed;
  return visibility.visible || opts.revealed || opts.deepLinked;
}

/** Shown and part of the player's route: steps the header switch reveals are only there to read. */
export function stepIsRouted(
  visibility: StepVisibility,
  opts: { deepLinked: boolean },
): boolean {
  return stepIsShown(visibility, { revealed: false, deepLinked: opts.deepLinked });
}

function prefersReducedMotion() {
  return typeof window !== "undefined" && window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
}

/** Last countable step's sim level — same visibility rules as the completion ring. */
function exitExpectedLevel(
  steps: readonly Step[],
  vis: VisibilityEvaluator,
  simByStep: Map<string, StepSim> | null,
  routeStyle: RouteStyle,
): number | undefined {
  for (let i = steps.length - 1; i >= 0; i--) {
    const s = steps[i]!;
    const shown = vis.step(s);
    if (shown.reason === "not_applicable") continue;
    if (!shown.visible && shown.reason !== "done") continue;
    const level = simByStep?.get(s.id)?.level ?? s.sim?.[routeStyle]?.level;
    if (level != null) return level;
  }
  return undefined;
}

export function GuideReader({
  guide,
  index,
  quests,
  zones,
  insights,
  ignoreDeepStep = false,
}: {
  guide: Guide;
  index: GuideIndex | undefined;
  quests: QuestMap | undefined;
  zones: ZoneMap | undefined;
  insights: Insights | undefined;
  /** Profile just changed; do not adopt the previous profile's `?step=` into this cursor. */
  ignoreDeepStep?: boolean;
}) {
  const engine = useEngine();
  const progress = useProgressActions();
  const vis = useVisibility();
  const layoutKey = useVisibilityLayoutKey();
  const rulesKey = vis.rulesKey;
  // `vis` is one stable object reading live state, so it can't tell a memo that its answers changed.
  // `hiddenSig` can: everything below that calls `vis.step` inside a memo depends on it.
  // eslint-disable-next-line react-hooks/exhaustive-deps
  const hiddenSig = useMemo(() => visibilitySignature(guide.steps, vis), [guide, vis, layoutKey, quests]);
  const profileKey = useProfileUiKey();
  const routeStyle = useRouteStyle();
  const simByStep = useRecomputedSim(guide.steps, routeStyle);
  const completion = useGuideCompletion(guide.slug, { defer: true });
  const nextSlug = successorSlug(guide, routeStyle);
  const nextLoaded = dataOf(useGuide(nextSlug));
  const ui = useUi();
  const questStepsMap = dataOf(useQuestSteps());
  const [params, setParams] = useSearchParams();
  const paramStep = params.get("step") ?? undefined;
  const questParam = params.get("quest");
  const drawerQuestId = questParam && Number.isFinite(Number(questParam)) ? Number(questParam) : undefined;
  const [showHidden, setShowHidden] = useState(false);
  const [sheetOpen, setSheetOpen] = useState(false);
  const scrollReq = useRef<{ id: string; mode: ScrollMode } | null>(null);
  const [scrollTick, setScrollTick] = useState(0);
  const userMoved = useRef(false);
  // "Continue to …" / "Next guide" open the guide at its top. Read once: the reader is keyed per guide.
  const location = useLocation();
  const startAtTop = useRef(wantsStartAtTop(location.state));

  const progressProfile = engine ? engine.progressProfile() : undefined;
  const active = engine?.active() ?? null;
  const profileId = active?.id ?? "guest";
  const tipCtx = useMemo<TipContext>(
    () => ({
      route: routeStyle,
      dungeons: progressProfile?.options.dungeons ?? false,
      cls: active?.cls,
      role: active?.role,
      professions: active?.professions,
      skills: active?.skills,
      profile: active,
      quests,
      playtested: guide.status === "play-tested" ? guide.playtested : undefined,
    }),
    // profileKey covers character / options identity without step ticks
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [routeStyle, profileKey, quests, guide.status, guide.playtested],
  );

  const slug = guide.slug;
  const stepById = useMemo(() => new Map(guide.steps.map((s) => [s.id, s])), [guide]);
  const blocks = useMemo(() => splitBySection(guide), [guide]);
  const stepsForQuest = useCallback(
    (qid: number) => questStepsMap?.get(qid) ?? [],
    [questStepsMap],
  );
  const resolveStep = useCallback((id: string) => stepById.get(id), [stepById]);
  const isDone = useCallback((id: string) => (engine ? engine.isDone(id, quests) : progress.isDone(id, quests)), [engine, progress, quests]);
  const shouldSkip = useCallback(
    (id: string) => {
      const step = stepById.get(id);
      if (!step) return false;
      const st = progress.stepStatus(step, quests).status;
      return stepPickShouldSkip(step, guide.steps, (sid) => progress.isDone(sid, quests), st);
    },
    [progress, quests, stepById, guide.steps],
  );

  // Reset reveals when the list rules change, not on every tick.
  useEffect(() => setShowHidden(false), [rulesKey, slug]);

  const storedCurrent = useCurrentStepId(slug);
  const cursorStep = storedCurrent && stepById.has(storedCurrent) ? storedCurrent : undefined;
  const deepStep = !ignoreDeepStep && paramStep && stepById.has(paramStep) ? paramStep : undefined;

  const isShown = useCallback(
    (s: Step) => {
      const v = vis.step(s);
      return stepIsShown(v, { revealed: showHidden && isRevealable(v.reason), deepLinked: s.id === deepStep });
    },
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [vis, hiddenSig, showHidden, deepStep],
  );
  // Navigation, the map and the step counter skip revealed steps.
  const isRouted = useCallback(
    (s: Step) => stepIsRouted(vis.step(s), { deepLinked: s.id === deepStep }),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [vis, hiddenSig, deepStep],
  );
  const order = useMemo(() => guide.steps.filter(isRouted).map((s) => s.id), [guide, isRouted]);

  const allStepIds = useMemo(() => guide.steps.map((s) => s.id), [guide]);
  const mappedDeep = useMemo(
    () => mapAnchorAcrossVisibility(deepStep, order, allStepIds) ?? deepStep,
    [deepStep, order, allStepIds],
  );
  const mappedCursor = useMemo(
    () => mapAnchorAcrossVisibility(cursorStep, order, allStepIds) ?? cursorStep,
    [cursorStep, order, allStepIds],
  );
  const currentId = useMemo(
    () => pickCurrentStepId(order, { deepStep: mappedDeep, cursorStep: mappedCursor, isDone, shouldSkip }),
    [mappedDeep, mappedCursor, order, isDone, shouldSkip, quests],
  );
  const currentStep = currentId ? stepById.get(currentId) : undefined;
  // With every remaining step hidden as grey there is nothing left to do here either.
  const allGrey = order.length === 0 && guide.steps.some((s) => vis.step(s).reason === "grey");
  const atEnd = allGrey || guideAtEnd(completion?.done, completion?.total, order, isDone, shouldSkip);
  const visibleInBlock = useCallback((block: (typeof blocks)[number]) => block.steps.filter(isShown).length, [isShown]);
  const addedQuests = progressProfile?.addedQuests ?? EMPTY_ADDED;
  const nearMisses = insights?.nearMisses[slug];
  // Steps that carry a "More quests nearby" quest the player added: their zone stays even when empty.
  const keep = useMemo(
    () => new Set(nearMissRowsByStep(nearMisses ?? [], addedQuests, questIdsInGuide(guide.steps)).keys()),
    [nearMisses, addedQuests, guide],
  );
  const layout = useMemo(() => layoutSections(blocks, { isShown, currentId, keep }), [blocks, isShown, currentId, keep]);
  const hidden = useMemo(() => hiddenSummary(guide.steps, vis), [guide, vis, hiddenSig]); // eslint-disable-line react-hooks/exhaustive-deps
  const headerIn = useCallback((block: (typeof blocks)[number]) => layout[blocks.indexOf(block)]?.header ?? "full", [blocks, layout]);
  // All blocks, hidden ones too: the hook works by index, and a tick can hide a block.
  const progressive = useProgressiveSections({
    headerIn,
    slug,
    layoutKey: rulesKey,
    blocks,
    order,
    currentId,
    pinnedStepId: scrollReq.current?.id === GUIDE_COMPLETE_ID ? order.at(-1) : scrollReq.current?.id,
    allStepIds,
    visibleIn: visibleInBlock,
  });

  // A zone header growing, shrinking or leaving moves the cards below it. Browser scroll anchoring
  // does not reliably hold them, so note where the cards are before the commit and put one back after.
  const selectedId = useRef<string | undefined>(undefined);
  const headerSig = layout.map((l) => l.header + (l.shown ? "" : "-")).join();
  const headerSigRef = useRef(headerSig);
  // Show / Hide and option changes redraw the whole list on purpose: leave the scroll alone there.
  const listSig = `${rulesKey}|${showHidden}`;
  const listSigRef = useRef(listSig);
  const heldCards = useRef<{ id: string; top: number }[]>([]);
  if (headerSigRef.current !== headerSig && listSigRef.current === listSig && typeof document !== "undefined") {
    const bar = parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--topbar-h")) || 0;
    heldCards.current = [...new Set([selectedId.current, currentId, readTopVisibleStepId(bar)])].flatMap((id) => {
      const box = id ? document.getElementById(`step-${id}`)?.getBoundingClientRect() : undefined;
      return id && box && box.bottom > bar && box.top < window.innerHeight ? [{ id, top: box.top }] : [];
    });
  }
  useLayoutEffect(() => {
    headerSigRef.current = headerSig;
    listSigRef.current = listSig;
    const held = heldCards.current;
    heldCards.current = [];
    for (const { id, top } of held) {
      const card = document.getElementById(`step-${id}`);
      if (!card) continue;
      const delta = applyScrollCorrection(window.scrollY, top, card.getBoundingClientRect().top, { anchorInView: true });
      if (delta !== undefined) window.scrollBy(0, delta);
      return;
    }
  }, [headerSig, listSig]);

  const select = useCallback(
    (id: string, mode: ScrollMode | null) => {
      selectedId.current = id;
      progress.setCurrent({ guide: slug, step: id });
      if (mode) {
        userMoved.current = false;
        scrollReq.current = { id, mode };
        setScrollTick((n) => n + 1);
      }
      if (params.get("step") !== id || params.get("stepFor") !== profileId) {
        setParams(
          (p) => {
            const next = new URLSearchParams(p);
            next.set("step", id);
            next.set("stepFor", profileId);
            return next;
          },
          { replace: true, preventScrollReset: true },
        );
      }
    },
    [progress, slug, params, setParams, profileId],
  );

  // `?step=` keeps its own step open, so a step the option just hid has to leave the URL.
  const setHide = (partial: { hideDone?: boolean; hideGrey?: boolean }) => {
    if (!engine) return;
    engine.setOptions(partial);
    if (!deepStep || vis.step(stepById.get(deepStep)!).visible) return;
    const from = guide.steps.findIndex((s) => s.id === deepStep);
    const next = [...guide.steps.slice(from), ...guide.steps.slice(0, from)].find(
      (s) => vis.step(s).visible && !isDone(s.id) && !shouldSkip(s.id),
    );
    if (next) select(next.id, null);
    else
      setParams(
        (p) => {
          const rest = new URLSearchParams(p);
          rest.delete("step");
          rest.delete("stepFor");
          return rest;
        },
        { replace: true, preventScrollReset: true },
      );
  };

  // Deep link (?step=) → cursor + centre scroll. Also on first mount with a stored cursor.
  const mounted = useRef<string | null>(null);
  useEffect(() => {
    if (mounted.current !== slug) userMoved.current = false;
    if (startAtTop.current && !deepStep) {
      mounted.current = slug;
      return;
    }
    if (ignoreDeepStep) {
      // Highlighted step: stored cursor when it is visible, otherwise the first visible step.
      // Scroll only while ignoring a stale deep link, not on a normal mount of a pasted ?step=.
      if (currentId) {
        userMoved.current = false;
        scrollReq.current = { id: currentId, mode: "center" };
        setScrollTick((n) => n + 1);
      }
      mounted.current = slug;
      return;
    }
    if (deepStep && deepStep !== cursorStep) {
      const land = shouldSkip(deepStep) && currentId ? currentId : deepStep;
      progress.setCurrent({ guide: slug, step: land });
      userMoved.current = false;
      scrollReq.current = { id: deepStep, mode: "center" };
      setScrollTick((n) => n + 1);
    } else if (mounted.current !== slug && (deepStep ?? cursorStep)) {
      userMoved.current = false;
      scrollReq.current = { id: (deepStep ?? cursorStep)!, mode: "center" };
      setScrollTick((n) => n + 1);
    }
    mounted.current = slug;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [deepStep, slug, ignoreDeepStep]);

  // A finished guide opens at the end. An open ?step= still wins. A done step in the URL is the old cursor, not a request to stay there.
  const finishedScrollSlug = useRef<string | null>(null);
  useEffect(() => {
    if (!atEnd) return;
    if (deepStep && !isDone(deepStep) && !shouldSkip(deepStep)) return;
    if (finishedScrollSlug.current === slug) return;
    finishedScrollSlug.current = slug;
    if (userMoved.current || startAtTop.current) return;
    scrollReq.current = { id: GUIDE_COMPLETE_ID, mode: "end" };
    setScrollTick((n) => n + 1);
  }, [atEnd, deepStep, slug, isDone, shouldSkip]);

  // Arriving from the previous guide's "Continue": the old page's scroll offset must not carry over.
  // Drop the flag from history afterwards so a reload or Back resumes at the cursor as usual.
  const navigate = useNavigate();
  useLayoutEffect(() => {
    if (!startAtTop.current) return;
    window.scrollTo(0, 0);
    if (wantsStartAtTop(location.state)) {
      navigate({ pathname: location.pathname, search: location.search, hash: location.hash }, { replace: true, state: null, preventScrollReset: true });
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // A manual scroll drops any in-flight jump / deep-link retry.
  useEffect(() => {
    const onUser = (e: Event) => {
      const t = e.target as HTMLElement | null;
      if (!isUserScrollIntent({ type: e.type, key: (e as KeyboardEvent).key, targetTag: t?.tagName, targetEditable: t?.isContentEditable })) {
        return;
      }
      userMoved.current = true;
      scrollReq.current = null;
    };
    for (const ev of ["wheel", "touchstart", "touchmove", "keydown"] as const) {
      window.addEventListener(ev, onUser, { passive: true });
    }
    return () => {
      for (const ev of ["wheel", "touchstart", "touchmove", "keydown"] as const) {
        window.removeEventListener(ev, onUser);
      }
    };
  }, []);

  // End-of-guide jumps stay armed across section mounts. One scrollIntoView stops
  // short: content-visibility placeholders grow the page only after the scroll passes them.
  useLayoutEffect(() => {
    if (scrollReq.current?.id !== GUIDE_COMPLETE_ID) return;
    if (userMoved.current) {
      scrollReq.current = null;
      return;
    }
    const root = document.scrollingElement;
    if (!root) return;
    const lastId = order.at(-1);
    const lastMounted = !lastId || !!document.getElementById(`step-${lastId}`);
    const max = root.scrollHeight - root.clientHeight;
    const already = max <= 1 || root.scrollTop >= max - 1;
    // Drop the jump only once a later layout finds us already at the true bottom.
    // Clearing on the same pass would miss the sections that mount because of this scroll.
    if (already && lastMounted && document.getElementById(GUIDE_COMPLETE_ID)) {
      scrollReq.current = null;
      return;
    }
    scrollColumnToEnd(root);
    document.getElementById(GUIDE_COMPLETE_ID)?.scrollIntoView({ block: "end", behavior: "auto" });
    scrollColumnToEnd(root);
  }, [scrollTick, atEnd, order, progressive.isMounted]);

  // Perform requested scrolls once the target is rendered (keep the request if it is still a placeholder).
  useEffect(() => {
    if (scrollReq.current?.id === GUIDE_COMPLETE_ID) return;
    const decision = takeScrollRequest(
      scrollReq.current,
      currentId,
      (id) => document.getElementById(`step-${id}`),
      userMoved.current,
    );
    if ("skip" in decision) {
      if (userMoved.current) scrollReq.current = null;
      return;
    }
    if ("keep" in decision) return;
    const req = decision.consume;
    scrollReq.current = null;
    const el = document.getElementById(`step-${req.id}`);
    if (!el) return;
    // Effects run after commit, so layout is ready; no rAF (it never fires in background tabs).
    el.scrollIntoView({ block: req.mode, behavior: prefersReducedMotion() || req.mode === "center" || req.mode === "end" ? "auto" : "smooth" });
  }, [scrollTick, currentId]);

  const jumpToCurrent = useCallback(() => {
    if (atEnd) {
      userMoved.current = false;
      scrollReq.current = { id: GUIDE_COMPLETE_ID, mode: "end" };
      setScrollTick((n) => n + 1);
      return;
    }
    if (currentId) select(currentId, "center");
  }, [atEnd, currentId, select]);

  const runNav = useCallback(
    (cmd: NavCommand) => {
      const res = navReducer(currentId, cmd, { order, isDone, shouldSkip });
      if (cmd === "nextUnchecked" && atEnd && res.current === currentId) {
        userMoved.current = false;
        scrollReq.current = { id: GUIDE_COMPLETE_ID, mode: "end" };
        setScrollTick((n) => n + 1);
        return;
      }
      if (res.toggle) progress.toggle(res.toggle, stepById.get(res.toggle), quests);
      if (res.current) {
        const advance = () => select(res.current!, res.current !== currentId ? "nearest" : null);
        if (cmd === "toggle") startTransition(advance);
        else advance();
      }
    },
    [currentId, order, progress, stepById, select, isDone, shouldSkip, quests, atEnd],
  );

  // Keyboard: j/k/space/n (search is handled by the shell).
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (ui.searchOpen || ui.drawerOpen || sheetOpen || drawerQuestId != null || e.defaultPrevented) return;
      const t = e.target as HTMLElement | null;
      const cmd = commandForKey({ key: e.key, ctrlKey: e.ctrlKey, metaKey: e.metaKey, altKey: e.altKey, targetTag: t?.tagName, targetEditable: t?.isContentEditable });
      if (!cmd || cmd === "search") return;
      e.preventDefault();
      runNav(cmd);
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [runNav, ui.searchOpen, ui.drawerOpen, sheetOpen, drawerQuestId]);

  const onToggle = useCallback(
    (s: Step, via?: "tap") => {
      if (progress.requirement(s, quests).kind === "not_applicable") return;
      if (via === "tap") {
        // Card tap on a phone: tick it and move the cursor to the next open step; tap again to undo.
        try {
          navigator.vibrate?.(10);
        } catch {
          // Haptics are optional.
        }
        if (isDone(s.id) || !order.includes(s.id)) {
          progress.toggle(s.id, s, quests);
          select(s.id, null);
          return;
        }
        const res = navReducer(s.id, "toggle", { order, isDone, shouldSkip });
        if (res.toggle) progress.toggle(res.toggle, stepById.get(res.toggle), quests);
        const next = res.current;
        if (next) startTransition(() => select(next, null));
        return;
      }
      if (s.id === currentId && !isDone(s.id)) runNav("toggle");
      else progress.toggle(s.id, s, quests);
    },
    [currentId, progress, runNav, isDone, quests, order, shouldSkip, stepById, select],
  );
  const onSelect = useCallback((s: Step) => select(s.id, null), [select]);
  const onJump = useCallback((id: string) => select(id, "center"), [select]);
  const onStopSelect = useCallback(
    (stop: Stop) => {
      const id = stop.steps.find((sid) => order.includes(sid));
      if (id) select(id, "center");
    },
    [order, select],
  );
  const questName = useCallback((id: number) => quests?.get(id)?.name, [quests]);
  const onToggleNearMiss = useCallback(
    (questId: number) => {
      if (!engine) return;
      if (addedQuests.includes(questId)) engine.removeNearMiss(questId);
      else engine.addNearMiss(questId);
    },
    [addedQuests, engine],
  );
  const closeQuestDrawer = useCallback(() => {
    setParams(
      (p) => {
        const next = new URLSearchParams(p);
        next.delete("quest");
        return next;
      },
      { replace: true, preventScrollReset: true },
    );
  }, [setParams]);

  // Stats. Header ratio includes steps hidden only because Hide done is on.
  const visibleSteps = useMemo(() => guide.steps.filter((s) => vis.step(s).visible), [guide, vis, hiddenSig]); // eslint-disable-line react-hooks/exhaustive-deps
  const countsStep = useCallback((s: Step) => countsInProgress(progress.requirement(s, quests)), [progress, quests]);

  // Right panel: the current step's section.
  const panelBlock = blocks.find((b) => b.steps.some((s) => s.id === currentId)) ?? blocks.find((_, i) => layout[i]!.shown);
  const panelDoneStops = useMemo(() => {
    const set = new Set<number>();
    for (const stop of panelBlock?.section?.stops ?? []) {
      const ids = stop.steps.filter((id) => order.includes(id));
      const notApplicable = (id: string) => {
        const step = stepById.get(id);
        return !!step && progress.stepStatus(step, quests).status === "not_applicable";
      };
      if (stopIsComplete(ids, isDone, notApplicable)) set.add(stop.n);
    }
    return set;
  }, [panelBlock, order, isDone, progress, quests, stepById]);

  const selectedLeg = useMemo(() => {
    if (!currentStep || !panelBlock?.section) return undefined;
    if (!panelBlock.steps.some((s) => s.id === currentStep.id)) return undefined;
    const idx = visibleSteps.findIndex((s) => s.id === currentStep.id);
    const prev = idx > 0 ? visibleSteps[idx - 1] : undefined;
    const previous = prev && prev.section === currentStep.section ? prev : undefined;
    const section = panelBlock.section;
    const stop = currentStep.stop != null ? section.stops.find((s) => s.n === currentStep.stop) : undefined;
    const previousStop = previous?.stop != null ? section.stops.find((s) => s.n === previous.stop) : undefined;
    return stepLeg({
      step: currentStep,
      previous,
      previousStop: previousStop ? { x: previousStop.x, y: previousStop.y } : undefined,
      stop: stop ? { x: stop.x, y: stop.y } : undefined,
      mapId: section.mapId,
      lineVisible: vis.line,
    });
  }, [currentStep, panelBlock, visibleSteps, vis.line]);

  const stepCaption = currentStep
    ? (currentStep.text[0] ? linePlainText(currentStep.text[0]) : "") || `Step ${currentStep.n}`
    : undefined;

  const panelMapId = panelBlock?.section?.mapId;
  const panelPoints = useMemo(
    () =>
      panelBlock && panelMapId !== undefined
        ? sectionStepPoints({
            steps: panelBlock.steps,
            mapId: panelMapId,
            isShown: isRouted,
            isDone,
            omit: (s) => !countsStep(s),
            currentId,
            lineVisible: vis.line,
          })
        : undefined,
    [panelBlock, panelMapId, isRouted, currentId, vis.line, isDone, countsStep],
  );
  const panelRoute = useMemo(
    () => (panelBlock && panelMapId !== undefined ? visibleRoutePolyline(panelBlock.steps, panelMapId, isRouted, vis.line) : undefined),
    [panelBlock, panelMapId, isRouted, vis.line],
  );
  const panel = (
    <SidePanel
      section={panelBlock?.section}
      stepCount={panelBlock ? panelBlock.steps.filter(isShown).length : 0}
      doneStops={panelDoneStops}
      step={currentStep}
      leg={selectedLeg}
      caption={selectedLeg ? stepCaption : undefined}
      sectionRoute={panelRoute}
      tipCtx={tipCtx}
      stepPoints={panelPoints}
      onStepPointSelect={(id) => {
        const s = stepById.get(id);
        if (s) {
          setSheetOpen(false);
          onSelect(s);
        }
      }}
      quests={quests}
      zones={zones}
      onStopSelect={(s) => {
        setSheetOpen(false);
        onStopSelect(s);
      }}
    />
  );

  const posInOrder = currentId ? order.indexOf(currentId) + 1 : 0;

  return (
    <div className="mx-auto max-w-[1440px] px-3 pb-28 pt-5 sm:px-6 sm:pt-7 xl:pb-12">
      <div className="xl:grid xl:grid-cols-[minmax(0,1fr)_minmax(320px,370px)] xl:gap-7">
        <div className="mx-auto w-full min-w-0 max-w-3xl space-y-8 xl:max-w-none">
          <GuideHeader
            guide={guide}
            index={index}
            done={completion?.done}
            total={completion?.total}
            expectedLevel={(currentStep && simByStep?.get(currentStep.id)?.level) ?? currentStep?.sim?.[routeStyle]?.level}
            onJumpCurrent={jumpToCurrent}
            hideDone={engine ? (progressProfile?.options.hideDone ?? false) : undefined}
            onHideDone={engine ? (hide) => setHide({ hideDone: hide }) : undefined}
            hideGrey={engine ? (progressProfile?.options.hideGrey !== false) : undefined}
            onHideGrey={engine ? (hide) => setHide({ hideGrey: hide }) : undefined}
            hasLevel={!!progressProfile?.level}
            hidden={hidden}
            dungeonsOn={tipCtx.dungeons}
            showHidden={showHidden}
            onShowHidden={setShowHidden}
            onMarkUpToHere={
              currentStep
                ? () => {
                    const ids = visibleSteps.filter((s) => s.n <= currentStep.n).map((s) => s.id);
                    if (ids.length) progress.setDone(ids, true);
                  }
                : undefined
            }
          />
          <CatchUpPanel slug={guide.slug} steps={guide.steps} visibleSteps={visibleSteps} quests={quests} />
          {!atEnd && !layout.some((l) => l.shown) && (
            <NothingShown hidden={hidden} dungeonsOn={tipCtx.dungeons} onShow={() => setShowHidden(true)} />
          )}
          {blocks.map((b, i) =>
            !layout[i]!.shown ? null : progressive.isMounted(i) ? (
              <div key={b.id} ref={(el) => progressive.setMeasureNode(b.id, el)} className={layout[i]!.header === "none" ? CONTINUES : undefined}>
                <ZoneSection
                  guide={guide}
                  simByStep={simByStep}
                  block={b}
                  position={layout[i]!.position}
                  header={layout[i]!.header}
                  zones={zones}
                  vis={vis}
                  isShown={isShown}
                  isDone={isDone}
                  currentId={currentId}
                  questName={questName}
                  lineVisible={vis.line}
                  onToggle={onToggle}
                  onSelect={onSelect}
                  onJump={onJump}
                  onStopSelect={onStopSelect}
                  quests={quests}
                  nearMisses={nearMisses}
                  addedQuests={addedQuests}
                  hasProfile={!!active}
                  onToggleNearMiss={onToggleNearMiss}
                  leg={b.steps.some((s) => s.id === currentId) ? selectedLeg : undefined}
                  caption={b.steps.some((s) => s.id === currentId) ? stepCaption : undefined}
                  tipCtx={tipCtx}
                  progressProfile={progressProfile}
                  stepStatus={progress.stepStatus}
                  stepsForQuest={stepsForQuest}
                  resolveStep={resolveStep}
                />
              </div>
            ) : (
              <div
                key={b.id}
                ref={(el) => progressive.setMeasureNode(b.id, el)}
                id={`section-${b.id}`}
                aria-hidden="true"
                className={layout[i]!.header === "none" ? CONTINUES : undefined}
                data-section-placeholder={b.id}
                data-section-first-step={b.steps.find((s) => order.includes(s.id))?.id ?? b.steps[0]?.id}
                style={{
                  minHeight: progressive.placeholderHeight(b),
                  contentVisibility: "auto",
                  containIntrinsicSize: `auto ${progressive.placeholderHeight(b)}px`,
                }}
              />
            ),
          )}
          {atEnd && (
            <GuideCompleteCard
              nextSlug={nextSlug}
              nextName={nextSlug ? guideName(nextSlug, nextLoaded?.displayName) : undefined}
              expectedLevel={exitExpectedLevel(guide.steps, vis, simByStep, routeStyle)}
              directions={arrivalStep(nextLoaded?.steps, vis)?.text.filter((l) => vis.line(l.filter))}
            />
          )}
        </div>
        <aside aria-label="Current section" className="hidden xl:block">
          <div className="sticky top-[calc(var(--topbar-h)+1.25rem)] max-h-[calc(100vh-var(--topbar-h)-2.5rem)] overflow-y-auto pb-2 pr-1">{panel}</div>
        </aside>
      </div>
      <MobileGuideBar
        panel={panel}
        stepLabel={currentStep ? `Step ${currentStep.n}` : "—"}
        currentId={currentId}
        open={sheetOpen}
        setOpen={setSheetOpen}
        onPrev={() => runNav("prev")}
        onNext={() => runNav("next")}
        onToggle={() => runNav("toggle")}
        onJumpCurrent={jumpToCurrent}
      />
      <span className="sr-only" aria-live="polite">
        {currentStep ? `Step ${posInOrder} of ${order.length}${isDone(currentStep.id) ? ", done" : ""}` : ""}
      </span>
      {drawerQuestId != null && (
        <QuestDrawer questId={drawerQuestId} quests={quests} zones={zones} onClose={closeQuestDrawer} />
      )}
    </div>
  );
}

/** A guide with no step on this character's route, e.g. the dungeon guide with dungeons off. */
function NothingShown({ hidden, dungeonsOn, onShow }: { hidden: HiddenSummary; dungeonsOn: boolean; onShow: () => void }) {
  const why = hidden.reasons.map((r) => hiddenReasonText(r.reason, dungeonsOn)).join(", ");
  const btn = "inline-flex min-h-touch items-center rounded-sm border border-bronze-500/60 px-3 text-xs text-ink hover:border-bronze-400 hover:text-bronze-300";
  return (
    <div role="note" data-testid="nothing-shown" className="wow-frame space-y-3 px-4 py-4 text-sm text-muted">
      <p>No step in this guide is on your route{why ? `: ${why}` : ""}.</p>
      <div className="flex flex-wrap gap-2">
        {hidden.count > 0 && (
          <button type="button" onClick={onShow} className={btn}>
            Show hidden steps
          </button>
        )}
        {!dungeonsOn && hidden.reasons.some((r) => r.reason === "dungeons") && (
          <Link to="/profile" className={btn}>
            Turn dungeons on in Profile
          </Link>
        )}
      </div>
    </div>
  );
}
