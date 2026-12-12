import React from 'react';
import { Animated, Easing, Platform, Pressable, StyleSheet, Text, View } from 'react-native';
import type { HomeIconName } from './icons';
import { HomeIcon } from './primitives';
import { F, H, t } from './tokens';

export type HomeNavTab = 'Home' | 'Explore' | 'Sell' | 'Bids' | 'Profile';
const NATIVE = Platform.OS !== 'web';

/** Phosphor icons: Weight=Fill when selected, Weight=Light otherwise (Figma Home/Nav item 977:1854). */
const ITEMS: { tab: HomeNavTab; label: string; fill: HomeIconName; light: HomeIconName }[] = [
  { tab: 'Home', label: 'For You', fill: 'navHouseFill', light: 'navHouseLight' },
  { tab: 'Explore', label: 'Explore', fill: 'navSquaresFill', light: 'navSquaresLight' },
  { tab: 'Sell', label: 'Sell', fill: 'navStorefrontFill', light: 'navStorefrontLight' },
  { tab: 'Bids', label: 'Bids', fill: 'navGavelFill', light: 'navGavelLight' },
  { tab: 'Profile', label: 'User', fill: 'navUserFill', light: 'navUserLight' },
];

function NavItem({ it, selected, onPress }: { it: (typeof ITEMS)[number]; selected: boolean; onPress: () => void }) {
  const press = React.useRef(new Animated.Value(1)).current;
  const pop = React.useRef(new Animated.Value(1)).current;
  const first = React.useRef(true);
  React.useEffect(() => {
    if (selected && !first.current) {
      pop.setValue(0);
      Animated.timing(pop, { toValue: 1, duration: 420, easing: Easing.bezier(0.33, 0, 0.2, 1), useNativeDriver: NATIVE }).start();
    }
    first.current = false;
  }, [selected]);
  return (
    <Animated.View style={{ transform: [{ scale: press }] }}>
      <Pressable
        accessibilityRole="tab"
        accessibilityState={{ selected }}
        accessibilityLabel={it.label}
        onPress={onPress}
        onPressIn={() => Animated.spring(press, { toValue: 0.92, useNativeDriver: NATIVE, speed: 40, bounciness: 0 }).start()}
        onPressOut={() => Animated.spring(press, { toValue: 1, useNativeDriver: NATIVE, speed: 16, bounciness: 8 }).start()}
        style={styles.item}
      >
        <Animated.View style={{ transform: [
          { scale: pop.interpolate({ inputRange: [0, 0.35, 0.7, 1], outputRange: [1, 1.16, 0.97, 1] }) },
          { translateY: pop.interpolate({ inputRange: [0, 0.35, 1], outputRange: [0, -2, 0] }) },
        ] }}>
          <HomeIcon name={selected ? it.fill : it.light} size={H.nav.item.icon} />
        </Animated.View>
        <Text numberOfLines={1} style={[styles.label, { color: selected ? H.nav.item.selectedFg : H.nav.item.fg }]}>{it.label}</Text>
      </Pressable>
    </Animated.View>
  );
}

/** Home/Bottom nav (Figma 977:2038): floating white pill, 16px margin, 5 evenly spaced items. The lilac bubble glides between tabs. */
export function BottomNav({ active, onChange, bottomInset }: { active: HomeNavTab; onChange: (t: HomeNavTab) => void; bottomInset: number }) {
  const [w, setW] = React.useState(0);
  const idx = ITEMS.findIndex((i) => i.tab === active);
  const pos = React.useRef(new Animated.Value(idx)).current;
  const stretch = React.useRef(new Animated.Value(0)).current;
  React.useEffect(() => {
    Animated.parallel([
      Animated.spring(pos, { toValue: idx, useNativeDriver: NATIVE, speed: 14, bounciness: 6 }),
      Animated.sequence([
        Animated.timing(stretch, { toValue: 1, duration: 110, useNativeDriver: NATIVE }),
        Animated.spring(stretch, { toValue: 0, useNativeDriver: NATIVE, speed: 12, bounciness: 8 }),
      ]),
    ]).start();
  }, [idx]);
  // items are spaced evenly (space-between) inside the pill's 4px padding
  const step = w ? (w - n.padding * 2 - n.item.width) / (ITEMS.length - 1) : 0;
  return (
    <View pointerEvents="box-none" style={[styles.wrap, { paddingBottom: H.nav.margin + bottomInset }]}>
      <View style={styles.pill} onLayout={(e) => setW(e.nativeEvent.layout.width)}>
        {w ? (
          <Animated.View pointerEvents="none" style={[styles.bubble, { transform: [
            { translateX: pos.interpolate({ inputRange: [0, ITEMS.length - 1], outputRange: [0, step * (ITEMS.length - 1)] }) },
            { scaleX: stretch.interpolate({ inputRange: [0, 1], outputRange: [1, 1.1] }) },
          ] }]} />
        ) : null}
        {ITEMS.map((it) => <NavItem key={it.tab} it={it} selected={it.tab === active} onPress={() => onChange(it.tab)} />)}
      </View>
    </View>
  );
}

const n = H.nav;
const styles = StyleSheet.create({
  wrap: { position: 'absolute', left: 0, right: 0, bottom: 0, paddingTop: n.margin, paddingHorizontal: n.margin },
  pill: {
    height: n.height, padding: n.padding, borderRadius: n.radius, backgroundColor: n.bg, boxShadow: n.shadow,
    flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between',
  },
  bubble: { position: 'absolute', left: n.padding, top: n.padding, width: n.item.width, height: n.item.height, borderRadius: 999, backgroundColor: n.item.selectedBg, boxShadow: n.bubbleShadow },
  item: {
    // Fixed 72px item; Figma's 16px side padding only matters for hug sizing, so it is omitted here to keep labels unclipped.
    width: n.item.width, height: n.item.height, paddingVertical: n.item.paddingY,
    gap: n.item.gap, borderRadius: 999, alignItems: 'center', justifyContent: 'center',
  },
  label: t(F.pjs.regular, 11, n.item.fg, { width: 72, textAlign: 'center' }),
});
