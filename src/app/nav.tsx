import React, { createContext, useCallback, useContext, useMemo, useState } from 'react';
import type { ScreenId } from './ids';
import type { TabId } from '../components';

/**
 * Tiny deterministic navigator (no native deps) so the gallery can open ANY screen directly.
 * Model: `base` = onboarding / tab-shell screen id, `stack` = pushed pages, `layer` = sheet/overlay.
 */
export type Mode = 'buying' | 'selling';

interface NavState {
  base: ScreenId;            // onboarding screen id, or 'shell' tab id
  stack: ScreenId[];         // pushed pages above the tabs
  layer: ScreenId | null;    // sheet / overlay on top
  mode: Mode;
  tab: TabId;
}
export interface Nav {
  state: NavState;
  /** Push a page (kind 'stack'), or open a sheet/overlay (kind 'sheet' | 'overlay'), or switch tab / onboarding step by id. */
  go: (id: ScreenId) => void;
  back: () => void;
  /** Close sheet/overlay only. */
  closeLayer: () => void;
  /** Switch tab inside the current mode (keeps mode). */
  goTab: (tab: TabId) => void;
  setMode: (m: Mode) => void;
  /** Switch mode AND land on that mode's first tab (Explore / Today). */
  switchMode: (m: Mode) => void;
  /** Replace everything with a gallery-chosen screen. */
  reset: (id: ScreenId) => void;
}
const Ctx = createContext<Nav | null>(null);
export function useNav(): Nav {
  const v = useContext(Ctx);
  if (!v) throw new Error('useNav must be used inside <NavProvider>');
  return v;
}

export interface KindLookup { (id: ScreenId): { kind: string; mode?: Mode; tab?: TabId; behind?: ScreenId } | undefined }

export function NavProvider({ lookup, initial, children }: { lookup: KindLookup; initial: ScreenId; children: React.ReactNode }) {
  const [state, setState] = useState<NavState>(() => seed(initial, lookup));

  const go = useCallback((id: ScreenId) => {
    const d = lookup(id);
    if (!d) return;
    setState((s) => {
      switch (d.kind) {
        case 'onboarding': return { ...s, base: id, stack: [], layer: null };
        case 'tab': return { ...s, base: id, stack: [], layer: null, mode: d.mode ?? s.mode, tab: d.tab ?? s.tab };
        case 'stack': return { ...s, stack: [...s.stack, id], layer: null };
        default: return { ...s, layer: id };
      }
    });
  }, [lookup]);

  const back = useCallback(() => setState((s) => (s.layer ? { ...s, layer: null } : { ...s, stack: s.stack.slice(0, -1) })), []);
  const closeLayer = useCallback(() => setState((s) => ({ ...s, layer: null })), []);
  const goTab = useCallback((tab: TabId) => setState((s) => ({ ...s, base: tab as ScreenId, tab, stack: [], layer: null })), []);
  const setMode = useCallback((m: Mode) => setState((s) => ({ ...s, mode: m })), []);
  const switchMode = useCallback((m: Mode) => setState((s) => ({
    ...s, mode: m, stack: [], layer: null,
    base: m === 'buying' ? 'explore' : 'today', tab: m === 'buying' ? 'explore' : 'today',
  })), []);
  const reset = useCallback((id: ScreenId) => setState(seed(id, lookup)), [lookup]);

  const value = useMemo<Nav>(() => ({ state, go, back, closeLayer, goTab, setMode, switchMode, reset }), [state, go, back, closeLayer, goTab, setMode, switchMode, reset]);
  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

function seed(id: ScreenId, lookup: KindLookup): NavState {
  const d = lookup(id);
  const mode: Mode = d?.mode ?? 'buying';
  const base: NavState = { base: 'explore', stack: [], layer: null, mode, tab: d?.tab ?? (mode === 'buying' ? 'explore' : 'today') };
  if (!d) return base;
  if (d.behind && (d.kind === 'sheet' || d.kind === 'overlay')) return { ...seed(d.behind, lookup), layer: id };
  if (d.kind === 'onboarding') return { ...base, base: id };
  if (d.kind === 'tab') return { ...base, base: id };
  if (d.kind === 'stack') return { ...base, stack: [id] };
  return { ...base, layer: id };
}
