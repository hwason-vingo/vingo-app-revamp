import React, { createContext, useContext, useMemo, useState } from 'react';
import { useColorScheme } from 'react-native';
import { darkColors, lightColors, type ColorTokens } from './tokens';

export type SchemePref = 'light' | 'dark';
interface ThemeCtx { scheme: SchemePref; colors: ColorTokens; isDark: boolean; setScheme: (s: SchemePref) => void; }
const Ctx = createContext<ThemeCtx | null>(null);

export function ThemeProvider({ children, initial }: { children: React.ReactNode; initial?: SchemePref }) {
  const system = useColorScheme();
  const [scheme, setScheme] = useState<SchemePref>(initial ?? (system === 'dark' ? 'dark' : 'light'));
  const value = useMemo<ThemeCtx>(
    () => ({ scheme, isDark: scheme === 'dark', colors: scheme === 'dark' ? darkColors : lightColors, setScheme }),
    [scheme],
  );
  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useTheme(): ThemeCtx {
  const v = useContext(Ctx);
  if (!v) throw new Error('useTheme must be used inside <ThemeProvider>');
  return v;
}
