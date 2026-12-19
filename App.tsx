import React, { useCallback, useEffect, useMemo, useState } from 'react';
import { DevSettings, Platform, StatusBar as RNStatusBar, View } from 'react-native';
import { useFonts } from 'expo-font';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { ThemeProvider, fontAssets } from './src/theme';
import { NavProvider, useNav } from './src/app/nav';
import { Shell } from './src/app/Shell';
import { Gallery } from './src/app/Gallery';
import { PhoneFrame } from './src/app/PhoneFrame';
import { SCREENS, getScreen } from './src/app/registry';
import type { ScreenId } from './src/app/ids';

/** Web deep links for review/QA:  ?screen=<id>  &scheme=dark  &bare=1 (no bezel) */
function readParams() {
  if (Platform.OS !== 'web' || typeof window === 'undefined') return {} as Record<string, string>;
  return Object.fromEntries(new URLSearchParams(window.location.search).entries());
}

function Main() {
  const nav = useNav();
  const params = useMemo(readParams, []);
  // On a phone, open straight into the final homepage; the gallery stays in the dev menu ("Screen gallery").
  const [galleryOpen, setGalleryOpen] = useState(Platform.OS === 'web' ? !params.screen : false);

  useEffect(() => {
    if (Platform.OS !== 'web') DevSettings.addMenuItem?.('Screen gallery', () => setGalleryOpen(true));
  }, []);

  const open = useCallback((id: ScreenId) => { nav.reset(id); setGalleryOpen(false); }, [nav]);
  const run = useCallback(() => { nav.reset('welcome-c'); setGalleryOpen(false); }, [nav]);

  const side = (
    <div
      onClick={() => setGalleryOpen(true)}
      data-testid="gallery-button"
      style={{ font: '600 12px system-ui, sans-serif', background: '#222', color: '#fff', padding: '8px 14px', borderRadius: 999, cursor: 'pointer' }}
    >
      ← Screen gallery
    </div>
  );

  return (
    <PhoneFrame side={Platform.OS === 'web' && !galleryOpen ? side : undefined}>
      <View style={{ flex: 1 }}>
        <Shell />
        {galleryOpen && (
          <View style={{ position: 'absolute', top: 0, left: 0, right: 0, bottom: 0, zIndex: 100 }}>
            <Gallery onOpen={open} onRun={run} />
          </View>
        )}
      </View>
    </PhoneFrame>
  );
}

function Themed() {
  const params = useMemo(readParams, []);
  const lookup = useCallback((id: ScreenId) => getScreen(id), []);
  const wanted = params.screen as ScreenId | undefined;
  const fallback: ScreenId = Platform.OS === 'web' ? 'welcome-c' : 'home-final';
  const initial: ScreenId = wanted && SCREENS.some((s) => s.id === wanted) ? wanted : fallback;
  return (
    <NavProvider lookup={lookup} initial={initial}>
      <Main />
    </NavProvider>
  );
}

export default function App() {
  const [loaded] = useFonts(fontAssets);
  const params = useMemo(readParams, []);
  if (!loaded) return null;
  return (
    <GestureHandlerRootView style={{ flex: 1 }}>
      <SafeAreaProvider>
        <ThemeProvider initial={params.scheme === 'dark' ? 'dark' : params.scheme === 'light' ? 'light' : undefined}>
          <RNStatusBar barStyle="dark-content" />
          <Themed />
        </ThemeProvider>
      </SafeAreaProvider>
    </GestureHandlerRootView>
  );
}
