// Figma: "Bids · live" 17:314 — tab content (Shell draws status bar + tab bar).
import React, { useState } from 'react';
import { Image, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { photos } from '../../assets/images';
import { useChrome } from '../../app/chrome';
import { useNav } from '../../app/nav';
import { Button, Chip, Text } from '../../components';
import { Icon } from '../../icons/Icon';
import { radius, useTheme } from '../../theme';
import { LIVE_BIDS, type BidFilter, type BidRow } from './data';

const FILTERS: { id: BidFilter; label: string }[] = [
  { id: 'Live', label: 'Live · 3' },
  { id: 'Won', label: 'Won · 1' },
  { id: 'Lost', label: 'Lost' },
  { id: 'Offers', label: 'Offers' },
];

export function BidsScreen() {
  const nav = useNav();
  const chrome = useChrome();
  const { colors } = useTheme();
  const [filter, setFilter] = useState<BidFilter>('Live');

  const row = (r: BidRow) => {
    const outbid = r.state === 'Outbid';
    return (
      <Pressable
        key={r.id}
        onPress={() => (r.id === 'camera' ? nav.go('won-tracking') : undefined)}
        style={[styles.row, { borderBottomColor: colors.borderSubtle }]}
      >
        <Image source={photos[r.image]} style={styles.thumb} />
        <View style={styles.texts}>
          <View style={styles.state}>
            <Icon name={outbid ? 'clock' : 'check'} size={14} color={outbid ? colors.iconLive : colors.textSuccess} />
            <Text variant="captionStrong" color={outbid ? 'textLive' : 'textSuccess'}>{r.state}</Text>
          </View>
          <Text variant="bodyMediumStrong">{r.title}</Text>
          <Text variant="bodySmall" color="textSecondary">{r.detail}</Text>
          <Text variant="captionRegular" color="textSecondary">{r.ends}</Text>
          {outbid ? <Button label="Raise" size="Small" onPress={() => nav.go('bid-sheet')} /> : null}
        </View>
      </Pressable>
    );
  };

  return (
    <ScrollView
      showsVerticalScrollIndicator={false}
      contentContainerStyle={{ paddingTop: chrome.top + 16, paddingBottom: chrome.tabBar + 24, paddingHorizontal: 24, gap: 20 }}
    >
      <Text variant="titleXL">Bids</Text>
      <View style={styles.chips}>
        {FILTERS.map((f) => (
          <Chip key={f.id} label={f.label} state={filter === f.id ? 'Selected' : 'Default'} onPress={() => setFilter(f.id)} />
        ))}
      </View>
      {filter === 'Live' ? (
        <>
          {LIVE_BIDS.map(row)}
          <View style={[styles.note, { backgroundColor: colors.bgSecondary }]}>
            <Icon name="sparkle" size={18} color={colors.iconBrand} />
            <Text variant="bodySmall" color="textSecondary" style={{ flex: 1, minWidth: 1 }}>
              Last-minute bids add 2 minutes to the clock, so nobody can snipe you.
            </Text>
          </View>
        </>
      ) : null}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  chips: { flexDirection: 'row', gap: 8 },
  row: { flexDirection: 'row', alignItems: 'center', gap: 14, paddingTop: 4, paddingBottom: 20, borderBottomWidth: 1 },
  thumb: { width: 88, height: 88, borderRadius: 14 },
  texts: { flex: 1, minWidth: 1, gap: 3, alignItems: 'flex-start' },
  state: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  note: { flexDirection: 'row', alignItems: 'center', gap: 10, paddingHorizontal: 16, paddingVertical: 12, borderRadius: radius.lg },
});
