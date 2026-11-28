// Figma: Tab Bar (12:142) — Mode=Buying 12:60 / Selling 12:101, 402x83. Tab Item 12:59.
import React from 'react';
import { StyleSheet, View } from 'react-native';
import { layout, useTheme } from '../theme';
import { TabItem } from './TabItem';

export type TabBarMode = 'Buying' | 'Selling';
export type BuyingTabId = 'explore' | 'watchlist' | 'bids' | 'messages' | 'profile';
export type SellingTabId = 'today' | 'listings' | 'offers' | 'messages' | 'profile';
export type TabId = BuyingTabId | SellingTabId;

const TABS: Record<TabBarMode, { id: TabId; label: string; icon: string }[]> = {
  Buying: [
    { id: 'explore', label: 'Explore', icon: 'search' },
    { id: 'watchlist', label: 'Watchlist', icon: 'heart' },
    { id: 'bids', label: 'Bids', icon: 'gavel' },
    { id: 'messages', label: 'Messages', icon: 'message' },
    { id: 'profile', label: 'Profile', icon: 'profile' },
  ],
  Selling: [
    { id: 'today', label: 'Today', icon: 'today' },
    { id: 'listings', label: 'Listings', icon: 'listings' },
    { id: 'offers', label: 'Offers', icon: 'tag' },
    { id: 'messages', label: 'Messages', icon: 'message' },
    { id: 'profile', label: 'Profile', icon: 'profile' },
  ],
};

export interface TabBarProps {
  mode?: TabBarMode;
  active: TabId;
  onTabPress?: (id: TabId) => void;
  /** Long-press on Profile switches mode (see ModeSwitch). */
  onProfileLongPress?: () => void;
  /** Per-tab badge: true = dot, number = count. */
  badges?: Partial<Record<TabId, boolean | number>>;
  /** Draw the 144x5 home indicator inside the bar (Figma does). Default true. */
  showHomeIndicator?: boolean;
  width?: number;
}

export function TabBar({
  mode = 'Buying', active, onTabPress, onProfileLongPress, badges = {}, showHomeIndicator = true,
  width = layout.frameWidth,
}: TabBarProps) {
  const { colors } = useTheme();
  return (
    <View
      style={[styles.root, { width, backgroundColor: colors.bgPrimary, borderTopColor: colors.borderSubtle }]}
    >
      <View style={styles.row}>
        {TABS[mode].map((t) => (
          <TabItem
            key={t.id}
            icon={t.icon}
            label={t.label}
            active={active === t.id}
            badge={badges[t.id]}
            onPress={() => onTabPress?.(t.id)}
            onLongPress={t.id === 'profile' ? onProfileLongPress : undefined}
          />
        ))}
      </View>
      {mode === 'Selling' ? (
        // Selling mode ring: 32x32 iris ring around the Profile icon (left 338, top 7 in the frame).
        <View pointerEvents="none" style={[styles.ring, { borderColor: colors.borderBrand, left: width - 64 }]} />
      ) : null}
      {showHomeIndicator ? (
        <View style={[styles.indicator, { backgroundColor: colors.bgInverse, left: (width - 144) / 2 }]} />
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  root: { height: layout.tabBarHeight, borderTopWidth: 1, paddingTop: 6 },
  row: { flexDirection: 'row', justifyContent: 'space-between', paddingHorizontal: 12 },
  ring: { position: 'absolute', top: 6, width: 32, height: 32, borderRadius: 16, borderWidth: 2 },
  indicator: { position: 'absolute', top: 69, width: 144, height: 5, borderRadius: 3 },
});
