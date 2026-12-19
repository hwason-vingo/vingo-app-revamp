// Figma: R4 · 5 · Freebie Fridays (expanded) (184:1752) — yellow event header with the three 3D promo tabs.
import React from 'react';
import { Image, Pressable, StyleSheet, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Button, SearchBar, Text } from '../../components';
import { Icon } from '../../icons/Icon';
import { useTheme } from '../../theme';
import { useChrome } from '../../app/chrome';
import { eventAssets } from './assets';

/** Header tint gradient stops from the Figma frame fill (not yet a semantic token). */
export const EVENT_HEADER_GRADIENT = ['#FFE880', '#FFF0AB', '#FFFAE3'] as const;

const TABS = [
  { key: 'deals', label: 'Top Deals', icon: eventAssets.tag },
  { key: 'freebie', label: 'Freebie Fridays', icon: eventAssets.flame },
  { key: 'bids', label: 'Top Bids', icon: eventAssets.gavel },
] as const;

export function EventsHeader({ active = 'freebie' }: { active?: (typeof TABS)[number]['key'] }) {
  const { colors } = useTheme();
  const { top } = useChrome();
  return (
    <LinearGradient colors={EVENT_HEADER_GRADIENT} style={{ paddingTop: top }}>
      <View style={styles.topBar}>
        <View style={{ gap: 4 }}>
          <Image source={eventAssets.wordmark} style={styles.wordmark} resizeMode="contain" />
          <View style={styles.location}>
            <Icon name="pin" size={16} color={colors.iconPrimary} />
            <Text variant="bodyMediumStrong">Indiranagar, 560038</Text>
            <Icon name="chevron-down" size={16} color={colors.iconPrimary} />
          </View>
        </View>
        <Button label="Sign in" variant="Dark" size="Small" />
      </View>
      <View style={styles.search}>
        <SearchBar type="Home" placeholder="Search for iPhones" width={370} />
      </View>
      <View style={styles.tabs}>
        {TABS.map((t) => {
          const on = t.key === active;
          return (
            <Pressable key={t.key} style={styles.tab} accessibilityRole="tab" accessibilityState={{ selected: on }}>
              <Image source={t.icon} style={styles.tabIcon} />
              <View style={{ alignItems: 'center', gap: 8 }}>
                <Text variant={on ? 'bodySmallStrong' : 'bodySmall'} color={on ? 'textPrimary' : 'textSecondary'}>{t.label}</Text>
                <View style={[styles.underline, { backgroundColor: on ? colors.bgInverse : 'transparent' }]} />
              </View>
            </Pressable>
          );
        })}
      </View>
    </LinearGradient>
  );
}

const styles = StyleSheet.create({
  topBar: { height: 50, paddingHorizontal: 16, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  wordmark: { width: 74, height: 22 },
  location: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  search: { height: 76, alignItems: 'center', justifyContent: 'center' },
  tabs: { height: 96, flexDirection: 'row', justifyContent: 'space-between', paddingHorizontal: 16, paddingTop: 8 },
  tab: { width: 123, alignItems: 'center', gap: 2 },
  tabIcon: { width: 52, height: 52 },
  underline: { height: 2, alignSelf: 'stretch', borderRadius: 1 },
});
