import React, { createContext, useContext, useMemo, useState } from 'react';

/** Product rule: two tab bars. Buying: Explore · Watchlist · Bids · Messages · Profile.
 *  Selling: Today · Listings · Offers · Messages · Profile. */
export type Mode = 'buying' | 'selling';
interface ModeCtx { mode: Mode; setMode: (m: Mode) => void; }
const Ctx = createContext<ModeCtx | null>(null);

export function ModeProvider({ children }: { children: React.ReactNode }) {
  const [mode, setMode] = useState<Mode>('buying');
  const v = useMemo(() => ({ mode, setMode }), [mode]);
  return <Ctx.Provider value={v}>{children}</Ctx.Provider>;
}
export function useMode(): ModeCtx {
  const v = useContext(Ctx);
  if (!v) throw new Error('useMode must be used inside <ModeProvider>');
  return v;
}
