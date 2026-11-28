// Quick switch — Figma "Sell & switch" › "Quick switch · long-press Profile" (18:182).
// Mounted once in the root layout; opens when the Profile tab is long-pressed (TabBar → setSwitcherOpen).
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Platform, Pressable, StyleSheet, Text, View } from 'react-native';
import { router } from 'expo-router';
import { C, elevation, type } from '../theme/tokens';
import { Icon } from './Icon';
import { T } from './ui';
import { useMode } from './chrome';

const TAB_H = 83;
const NATIVE = Platform.OS !== 'web';

export function QuickSwitch() {
  const { mode, setMode, switcherOpen, setSwitcherOpen } = useMode();
  const anim = useRef(new Animated.Value(0)).current;
  const [visible, setVisible] = useState(false);

  useEffect(() => {
    if (switcherOpen) setVisible(true);
    Animated.timing(anim, { toValue: switcherOpen ? 1 : 0, duration: switcherOpen ? 200 : 150, useNativeDriver: NATIVE }).start(({ finished }) => {
      if (finished && !switcherOpen) setVisible(false);
    });
  }, [switcherOpen]);

  if (!visible) return null;

  const close = () => setSwitcherOpen(false);
  const pick = (m: 'buying' | 'selling') => {
    close();
    if (m === mode) return;
    setMode(m);
    router.replace(m === 'selling' ? '/selling/today' : '/home');
  };
  const lift = { opacity: anim, transform: [{ translateY: anim.interpolate({ inputRange: [0, 1], outputRange: [12, 0] }) }, { scale: anim.interpolate({ inputRange: [0, 1], outputRange: [0.96, 1] }) }] };

  return (
    <View pointerEvents="box-none" style={[StyleSheet.absoluteFill, { zIndex: 100 }]}>
      {/* scrim: everything above the tab bar */}
      <Animated.View style={[s.scrim, { opacity: anim }]}>
        <Pressable accessibilityLabel="Close mode switcher" style={StyleSheet.absoluteFill} onPress={close} />
      </Animated.View>

      {/* held Profile tab: active state + soft brand halo */}
      <Animated.View pointerEvents="none" style={[s.heldTab, { opacity: anim }]}>
        <View style={s.halo} />
        <View>
          {mode === 'selling' ? <View style={s.ring} /> : null}
          <Icon name="profile" size={24} color={C.icon.brand} />
        </View>
        <Text style={[type.labelTabActive, { color: C.text.brand }]}>Profile</Text>
      </Animated.View>

      <Animated.View pointerEvents="none" style={[s.tip, lift]}>
        <T v="captionStrong" c={C.text.inverse}>Hold Profile from any tab</T>
      </Animated.View>

      <Animated.View style={[s.menu, elevation.floating, lift]}>
        <View style={{ paddingLeft: 20, paddingTop: 8, paddingBottom: 4 }}>
          <T v="captionStrong" c={C.text.secondary}>Switch mode</T>
        </View>
        <ModeRow icon="search" title="Buying" sub="Explore, bids and your watchlist" on={mode === 'buying'} onPress={() => pick('buying')} />
        <ModeRow icon="tag" title="Selling" sub="5 live · 2 offers waiting" subColor={C.text.live} on={mode === 'selling'} onPress={() => pick('selling')} />
      </Animated.View>
    </View>
  );
}

function ModeRow({ icon, title, sub, subColor = C.text.secondary, on, onPress }: { icon: string; title: string; sub: string; subColor?: string; on: boolean; onPress: () => void }) {
  return (
    <Pressable
      accessibilityRole="menuitem"
      accessibilityLabel={title}
      accessibilityState={{ selected: on }}
      onPress={onPress}
      style={({ pressed }) => [s.row, pressed && { backgroundColor: C.bg.secondary }]}
    >
      <View style={[s.rowIcon, { backgroundColor: on ? C.bg.brandSubtle : C.bg.secondary }]}>
        <Icon name={icon} size={20} color={on ? C.icon.brand : C.icon.primary} />
      </View>
      <View style={{ flex: 1 }}>
        <T v="bodyMediumStrong">{title}</T>
        {/* Figma lets the subtitle run under the check column (fixed 178pt text box) */}
        <T v="caption" c={subColor} style={{ width: 178 }}>{sub}</T>
      </View>
      {on ? <Icon name="check" size={20} color={C.icon.brand} /> : <View style={{ width: 20 }} />}
    </Pressable>
  );
}

const s = StyleSheet.create({
  scrim: { position: 'absolute', left: 0, right: 0, top: 0, bottom: TAB_H, backgroundColor: C.bg.scrim },
  menu: { position: 'absolute', right: 16, bottom: TAB_H + 12, width: 272, borderRadius: 20, backgroundColor: C.bg.primary, paddingVertical: 8 },
  row: { height: 64, flexDirection: 'row', alignItems: 'center', gap: 14, paddingHorizontal: 20 },
  rowIcon: { width: 40, height: 40, borderRadius: 12, alignItems: 'center', justifyContent: 'center' },
  tip: { position: 'absolute', right: 16, bottom: TAB_H + 12 + 172 + 10, height: 28, paddingHorizontal: 12, borderRadius: 999, backgroundColor: C.bg.inverse, justifyContent: 'center' },
  // Profile tab sits at the right end of the tab bar row (12pt side padding, 72pt items)
  heldTab: { position: 'absolute', right: 12, bottom: TAB_H - 6 - 52, width: 72, height: 52, alignItems: 'center', justifyContent: 'center', gap: 4, backgroundColor: C.bg.primary },
  halo: { position: 'absolute', left: 8, top: -8, width: 56, height: 56, borderRadius: 28, backgroundColor: 'rgba(90,46,245,0.14)' },
  ring: { position: 'absolute', top: -4, left: -4, width: 32, height: 32, borderRadius: 16, borderWidth: 2, borderColor: C.border.brand },
});
