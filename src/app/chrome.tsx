import React, { createContext, useContext } from 'react';
import { Platform, StyleSheet, View, type ViewStyle } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { HomeIndicator, StatusBar, type StatusBarStyle } from '../components';
import { layout, useTheme, type ColorTokens } from '../theme';

/**
 * Figma frames are 402 × 874 and include a drawn status bar + home indicator.
 * - Web preview: we draw them (fake chrome) so the frame matches Figma exactly.
 * - iOS / Android: the OS draws them; we only reserve the real safe-area insets.
 */
export const FAKE_CHROME = Platform.OS === 'web';

export function useChrome() {
  const insets = useSafeAreaInsets();
  return {
    fake: FAKE_CHROME,
    /** Space above content (status bar). 62 in Figma. */
    top: FAKE_CHROME ? layout.statusBarHeight : Math.max(insets.top, 20),
    /** Space the tab bar occupies at the bottom (83 in Figma). */
    tabBar: FAKE_CHROME ? layout.tabBarHeight : 49 + insets.bottom,
    /** Home-indicator zone for screens without a tab bar (34 in Figma). */
    bottom: FAKE_CHROME ? layout.homeIndicatorHeight : insets.bottom,
  };
}

interface ScreenFrameProps {
  children: React.ReactNode;
  statusBar?: StatusBarStyle;
  background?: keyof ColorTokens;
  /** Draw the home indicator (Figma frames without a tab bar). Default true. */
  homeIndicator?: boolean;
  style?: ViewStyle;
}

/** When a screen is rendered inside a multi-step flow (onboarding C) the flow owns background + chrome. */
const EmbeddedCtx = createContext(false);
export const EmbeddedProvider = EmbeddedCtx.Provider;
export const useEmbedded = () => useContext(EmbeddedCtx);

/** Full-screen page wrapper: background + status bar + home indicator. Children fill the frame
 *  and should add `useChrome().top` / `.bottom` padding themselves where Figma content starts below the bar. */
export function ScreenFrame({ children, statusBar = 'Dark', background = 'bgPrimary', homeIndicator = true, style }: ScreenFrameProps) {
  const { colors } = useTheme();
  const embedded = useEmbedded();
  if (embedded) return <View style={[styles.fill, style]}>{children}</View>;
  return (
    <View style={[styles.fill, { backgroundColor: colors[background] }, style]}>
      {children}
      {FAKE_CHROME && (
        <View pointerEvents="none" style={styles.statusBar}>
          <StatusBar style={statusBar} />
        </View>
      )}
      {FAKE_CHROME && homeIndicator && (
        <View pointerEvents="none" style={styles.homeIndicator}>
          <HomeIndicator />
        </View>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1, overflow: 'hidden' },
  statusBar: { position: 'absolute', top: 0, left: 0, right: 0, zIndex: 50 },
  homeIndicator: { position: 'absolute', bottom: 0, left: 0, right: 0, zIndex: 50 },
});
