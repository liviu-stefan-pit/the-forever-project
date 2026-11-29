import { useEffect, useSyncExternalStore } from "react";

/** One short message at the bottom of the screen, with an optional Undo. Replaces any earlier one. */
interface ToastMsg {
  id: number;
  text: string;
  undo?: () => void;
}

let current: ToastMsg | null = null;
let seq = 0;
const listeners = new Set<() => void>();
const emit = () => listeners.forEach((l) => l());

export function showToast(text: string, undo?: () => void): void {
  current = { id: ++seq, text, undo };
  emit();
}

function dismiss(id: number): void {
  if (current?.id !== id) return;
  current = null;
  emit();
}

const subscribe = (l: () => void) => {
  listeners.add(l);
  return () => listeners.delete(l);
};

export function ToastHost() {
  const msg = useSyncExternalStore(subscribe, () => current, () => null);
  useEffect(() => {
    if (!msg) return;
    const t = window.setTimeout(() => dismiss(msg.id), 6000);
    return () => window.clearTimeout(t);
  }, [msg]);
  if (!msg) return null;
  return (
    <div
      role="status"
      data-testid="toast"
      className="fade-in fixed bottom-[calc(5.5rem+env(safe-area-inset-bottom,0px))] xl:bottom-[calc(1.25rem+env(safe-area-inset-bottom,0px))] left-1/2 z-[80] flex max-w-[calc(100%-2rem)] -translate-x-1/2 items-center gap-4 rounded-sm border border-bronze-500 bg-frame px-3.5 py-2.5 text-sm text-ink shadow-card"
    >
      <span className="min-w-0">{msg.text}</span>
      {msg.undo && (
        <button
          type="button"
          onClick={() => {
            msg.undo!();
            dismiss(msg.id);
          }}
          className="shrink-0 font-semibold text-bronze-300 hover:text-ink"
        >
          Undo
        </button>
      )}
    </div>
  );
}
