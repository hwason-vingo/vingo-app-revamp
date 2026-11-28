import React from 'react';
import { ScrollView, View } from 'react-native';
import { Icon, type IconName } from '../../icons/Icon';
import { Text } from '../../components';
import { useChrome } from '../../app/chrome';
import { radius, useTheme } from '../../theme';

/**
 * Tabs that exist in the product rules (Watchlist, Messages, Listings) but have NO frame in Figma yet.
 * Shown as an explicit, honest empty state so nobody mistakes them for finished design.
 */
export function Placeholder({ title, icon, note }: { title: string; icon: IconName; note: string }) {
  const { colors } = useTheme();
  const { top, tabBar } = useChrome();
  return (
    <ScrollView contentContainerStyle={{ paddingTop: top + 12, paddingBottom: tabBar + 24, paddingHorizontal: 24, flexGrow: 1 }}>
      <Text variant="titleXL" style={{ marginBottom: 24 }}>{title}</Text>
      <View style={{ alignItems: 'center', padding: 32, borderRadius: radius.xl, backgroundColor: colors.bgSecondary, gap: 12 }}>
        <Icon name={icon} size={32} color={colors.iconSecondary} />
        <Text variant="headingCard">Not designed yet</Text>
        <Text variant="bodySmall" color="textSecondary" style={{ textAlign: 'center' }}>{note}</Text>
      </View>
    </ScrollView>
  );
}

export const WatchlistScreen = () => <Placeholder title="Watchlist" icon="heart" note="Listed in Product rules (Buying tab bar) but there is no Figma frame yet." />;
export const MessagesScreen = () => <Placeholder title="Messages" icon="message" note="Shared between Buying and Selling (Product rules) — no Figma frame yet." />;
export const ListingsScreen = () => <Placeholder title="Listings" icon="listings" note="Listed in Product rules (Selling tab bar) but there is no Figma frame yet." />;
