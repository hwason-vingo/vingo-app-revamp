import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import type { HomeIconName } from './icons';
import { HomeIcon } from './primitives';
import { F, H, t } from './tokens';

export type HomeNavTab = 'Home' | 'Explore' | 'Sell' | 'Bids' | 'Profile';

/** Phosphor icons: Weight=Fill when selected, Weight=Light otherwise (Figma Home/Nav item 977:1854). */
const ITEMS: { tab: HomeNavTab; label: string; fill: HomeIconName; light: HomeIconName }[] = [
  { tab: 'Home', label: 'For You', fill: 'navHouseFill', light: 'navHouseLight' },
  { tab: 'Explore', label: 'Explore', fill: 'navSquaresFill', light: 'navSquaresLight' },
  { tab: 'Sell', label: 'Sell', fill: 'navStorefrontFill', light: 'navStorefrontLight' },
  { tab: 'Bids', label: 'Bids', fill: 'navGavelFill', light: 'navGavelLight' },
  { tab: 'Profile', label: 'User', fill: 'navUserFill', light: 'navUserLight' },
];

/** Home/Bottom nav (Figma 977:2038): floating white pill, 16px margin, 5 evenly spaced items. */
export function BottomNav({ active, onChange, bottomInset }: { active: HomeNavTab; onChange: (t: HomeNavTab) => void; bottomInset: number }) {
  return (
    <View pointerEvents="box-none" style={[styles.wrap, { paddingBottom: H.nav.margin + bottomInset }]}>
      <View style={styles.pill}>
        {ITEMS.map((it) => {
          const selected = it.tab === active;
          return (
            <Pressable
              key={it.tab}
              accessibilityRole="tab"
              accessibilityState={{ selected }}
              accessibilityLabel={it.label}
              onPress={() => onChange(it.tab)}
              style={[styles.item, selected && styles.itemSelected]}
            >
              <HomeIcon name={selected ? it.fill : it.light} size={H.nav.item.icon} />
              <Text numberOfLines={1} style={[styles.label, { color: selected ? H.nav.item.selectedFg : H.nav.item.fg }]}>{it.label}</Text>
            </Pressable>
          );
        })}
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
  item: {
    // Fixed 72px item; Figma's 16px side padding only matters for hug sizing, so it is omitted here to keep labels unclipped.
    width: n.item.width, height: n.item.height, paddingVertical: n.item.paddingY,
    gap: n.item.gap, borderRadius: 999, alignItems: 'center', justifyContent: 'center',
  },
  itemSelected: { backgroundColor: n.item.selectedBg },
  label: t(F.pjs.regular, 12, n.item.fg, { width: 72, textAlign: 'center' }),
});
