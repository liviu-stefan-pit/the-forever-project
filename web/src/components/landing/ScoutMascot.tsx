/**
 * The little orc scout on the landing page's addon button: our own drawing, posed and animated by
 * landing.css (`scout-*`). The eyes follow the mouse through two CSS variables, without re-rendering.
 */
import { useEffect, useId, useRef } from "react";

function useLook() {
  const ref = useRef<SVGSVGElement>(null);
  useEffect(() => {
    if (!window.matchMedia?.("(pointer: fine)").matches || window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    let raf = 0;
    let x = 0;
    let y = 0;
    const look = () => {
      raf = 0;
      const el = ref.current;
      if (!el) return;
      const r = el.getBoundingClientRect();
      const dx = x - (r.left + r.width / 2);
      const dy = y - (r.top + r.height * 0.4);
      const k = Math.max(160, Math.hypot(dx, dy));
      el.style.setProperty("--look-x", `${((dx / k) * 2.2).toFixed(2)}px`);
      el.style.setProperty("--look-y", `${((dy / k) * 1.8).toFixed(2)}px`);
    };
    const onMove = (e: PointerEvent) => {
      x = e.clientX;
      y = e.clientY;
      if (!raf) raf = requestAnimationFrame(look);
    };
    window.addEventListener("pointermove", onMove, { passive: true });
    return () => {
      window.removeEventListener("pointermove", onMove);
      cancelAnimationFrame(raf);
    };
  }, []);
  return ref;
}

export function ScoutMascot({ className }: { className?: string }) {
  const ref = useLook();
  const id = useId().replace(/[^a-zA-Z0-9]/g, "");
  const url = (name: string) => `url(#${id}${name})`;
  const line = "#1f1410";
  return (
    <svg ref={ref} viewBox="-14 0 148 132" className={`scout ${className ?? ""}`} aria-hidden="true" focusable="false">
      <defs>
        <radialGradient id={`${id}skin`} cx="0.42" cy="0.3" r="0.8">
          <stop offset="0" stopColor="#a5cf63" />
          <stop offset="0.6" stopColor="#73a344" />
          <stop offset="1" stopColor="#47702c" />
        </radialGradient>
        <linearGradient id={`${id}tunic`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#b53a36" />
          <stop offset="1" stopColor="#6a1717" />
        </linearGradient>
        <linearGradient id={`${id}gold`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#fff3c4" />
          <stop offset="0.5" stopColor="#f0c45c" />
          <stop offset="1" stopColor="#c08a2e" />
        </linearGradient>
        <linearGradient id={`${id}leather`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#9a6a3c" />
          <stop offset="1" stopColor="#5a3a1f" />
        </linearGradient>
        <radialGradient id={`${id}glow`}>
          <stop offset="0" stopColor="#ffe08a" stopOpacity="0.75" />
          <stop offset="1" stopColor="#ffe08a" stopOpacity="0" />
        </radialGradient>
      </defs>

      <g className="scout-body" stroke={line} strokeWidth="2.2" strokeLinejoin="round" strokeLinecap="round">
        {/* pack and rolled map */}
        <rect x="36" y="74" width="48" height="36" rx="12" fill={url("leather")} />
        <g transform="rotate(-14 34 78)">
          <rect x="27" y="66" width="12" height="34" rx="5" fill="#e6d3a8" />
          <path d="M27 82h12" stroke="#9b2c2c" strokeWidth="3" />
        </g>
        {/* legs and boots */}
        <path d="M47 104h11v15H47zM62 104h11v15H62z" fill="#4a3322" />
        <path d="M43 127c0-8 4-11 9-11s7 4 7 11zM61 127c0-7 2-11 7-11s9 3 9 11z" fill={url("leather")} />
        {/* tunic, belt */}
        <path d="M42 82c3-7 33-7 36 0l4 29c-13 5-31 5-44 0z" fill={url("tunic")} />
        <path d="M40 98c13 4 27 4 40 0l1 7c-13 4-29 4-42 0z" fill={url("leather")} />
        <rect x="54" y="98" width="12" height="10" rx="2.5" fill={url("gold")} />

        <g className="scout-wave-arm">
          <path d="M44 86C35 85 27 81 22 72" fill="none" strokeWidth="13" />
          <path d="M44 86C35 85 27 81 22 72" fill="none" stroke="#78a848" strokeWidth="8.6" />
          <path d="M28 80l-5-6" stroke={line} strokeWidth="13" />
          <path d="M28 80l-5-6" stroke="#7d5430" strokeWidth="9" />
          <path d="M14 69c-3-6-1-8 2-6l-1-6c0-4 4-4 5 0l1-3c1-4 5-3 5 1l1 4c3-2 5 1 3 4-1 8-3 11-8 11-4 0-6-2-8-5z" fill={url("skin")} />
        </g>

        <g className="scout-arrow-arm">
          <path d="M76 86c14 2 28-2 37-13" fill="none" strokeWidth="13" />
          <path d="M76 86c14 2 28-2 37-13" fill="none" stroke="#6a9a40" strokeWidth="8.6" />
          <path d="M107 80l5-5" strokeWidth="13" />
          <path d="M107 80l5-5" stroke="#7d5430" strokeWidth="9" />
          <g className="scout-arrow">
            <circle className="scout-arrow-glow" cx="117" cy="44" r="23" fill={url("glow")} stroke="none" />
            <path d="M117 20l14 19h-8v26h-12V39h-8z" fill={url("gold")} />
            <path d="M117 27l7 9" stroke="#fff8dc" strokeWidth="2" fill="none" />
          </g>
          <ellipse cx="116" cy="68" rx="8.5" ry="7.5" fill={url("skin")} />
          <path d="M111 66h9M111 70h8" strokeWidth="1.5" fill="none" />
        </g>

        {/* shoulder pad */}
        <path d="M66 89c0-12 22-14 25-2-7 5-18 6-25 2z" fill={url("leather")} />
        <path d="M71 80l1-9 6 8M81 79l5-8 2 10" fill="#e9dcc0" />

        <g className="scout-head">
          {/* topknot */}
          <path d="M55 20C44 12 46 1 60 3c2-4 12-3 12 3 6 2 2 10-6 14z" fill="#2b1c18" />
          <path d="M53 18c5-3 10-3 15 0l-1 5H54z" fill={url("gold")} />
          {/* ears */}
          <path d="M33 45C22 34 12 33 6 35c3 12 14 22 28 21zM87 45c11-11 21-12 27-10-3 12-14 22-28 21z" fill={url("skin")} />
          <path d="M28 46c-5-5-10-7-14-7M92 46c5-5 10-7 14-7" fill="none" stroke="#3e6327" strokeWidth="1.8" />
          <circle cx="16" cy="46" r="3.4" fill="none" stroke="#e0b85a" strokeWidth="2" />
          <path d="M60 18c20 0 31 13 30 33-1 18-13 30-30 30S31 69 30 51c-1-20 10-33 30-33z" fill={url("skin")} />
          <path d="M44 29c4-5 10-7 16-7" fill="none" stroke="#d3ee96" strokeWidth="3" opacity="0.55" />
          {/* war paint */}
          <path d="M36 61l9 3M35 66l9 2M84 61l-9 3M85 66l-9 2" stroke="#a82a2a" strokeWidth="3.2" fill="none" />
          <ellipse cx="46" cy="49" rx="9" ry="10" fill="#fffaf0" />
          <ellipse cx="74" cy="49" rx="9" ry="10" fill="#fffaf0" />
          <g className="scout-eyes" stroke="none">
            <circle cx="47" cy="50" r="5.8" fill="#7a3c12" />
            <circle cx="73" cy="50" r="5.8" fill="#7a3c12" />
            <circle cx="47" cy="50" r="3.2" fill={line} />
            <circle cx="73" cy="50" r="3.2" fill={line} />
            <circle cx="49" cy="47.5" r="2" fill="#fff" />
            <circle cx="75" cy="47.5" r="2" fill="#fff" />
          </g>
          <g className="scout-lids">
            <ellipse cx="46" cy="49" rx="9" ry="10" fill="#73a344" />
            <ellipse cx="74" cy="49" rx="9" ry="10" fill="#73a344" />
            <path d="M38 52c5 4 11 4 16 0M66 52c5 4 11 4 16 0" fill="none" />
          </g>
          <path className="scout-brows" d="M36 37c5-4 11-4 17-1M84 37c-5-4-11-4-17-1" fill="none" strokeWidth="4.4" />
          <path d="M56 60c1-4 7-4 8 0" fill="none" />
          <path className="scout-smile" d="M45 67c9 4 21 4 30 0-2 8-8 10-15 10s-13-2-15-10z" fill="#5c1414" />
          <path d="M48 70c-2-5-1-9 1-11 3 3 5 7 4 12zM72 70c2-5 1-9-1-11-3 3-5 7-4 12z" fill="#fff6df" strokeWidth="1.7" />
        </g>
      </g>
    </svg>
  );
}
