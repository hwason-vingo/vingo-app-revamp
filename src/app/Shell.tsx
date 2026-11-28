import React from 'react';
import { StyleSheet, View } from 'react-native';
import { TabBar, StatusBar } from '../components';
import { useTheme } from '../theme';
import { FAKE_CHROME } from './chrome';
import { useNav } from './nav';
import { getScreen } from './registry';

/**
 * Renders the current navigation state:
 *   base  (onboarding step, or a tab screen with Status Bar + Tab Bar drawn here)
 *   stack (pushed pages, each draws its own chrome with <ScreenFrame>)
 *   layer (bottom sheet / overlay)
 */
export function Shell() {
  const nav = useNav();
  const { colors } = useTheme();
  const { base, stack, layer, mode, tab } = nav.state;
  const baseDef = getScreen(base);
  const isTab = baseDef?.kind === 'tab';
  const Base = baseDef?.component;

  return (
    <View style={[styles.fill, { backgroundColor: colors.bgPrimary }]}>
      {Base && <View style={styles.fill}><Base {...(baseDef?.props ?? {})} /></View>}

      {isTab && FAKE_CHROME && (
        <View pointerEvents="none" style={styles.statusBar}>
          <StatusBar style={baseDef?.statusBar ?? 'Dark'} />
        </View>
      )}
      {isTab && (
        <View style={styles.tabBar}>
          <TabBar
            mode={mode === 'buying' ? 'Buying' : 'Selling'}
            active={tab}
            badges={mode === 'buying' ? { bids: true } : { offers: true }}
            showHomeIndicator={FAKE_CHROME}
            onTabPress={(id) => nav.goTab(id)}
            onProfileLongPress={() => nav.go('quick-switch')}
          />
        </View>
      )}

      {stack.map((id, i) => {
        const d = getScreen(id);
        const C = d?.component;
        return C ? <View key={`${id}-${i}`} style={styles.abs}><C {...(d?.props ?? {})} /></View> : null;
      })}

      {layer && (() => {
        const d = getScreen(layer);
        const C = d?.component;
        return C ? <View style={styles.abs}><C {...(d?.props ?? {})} /></View> : null;
      })()}
    </View>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1 },
  abs: { ...StyleSheet.absoluteFill, zIndex: 10 },
  statusBar: { position: 'absolute', top: 0, left: 0, right: 0, zIndex: 5 },
  tabBar: { position: 'absolute', bottom: 0, left: 0, right: 0, zIndex: 5 },
});
