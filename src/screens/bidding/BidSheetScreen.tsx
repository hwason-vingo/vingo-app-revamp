// Figma: "Bid sheet · set max bid" 17:237 — BottomSheet 402x729 over the product page.
import React, { useState } from 'react';
import { Image, ScrollView, StyleSheet, View } from 'react-native';
import { photos } from '../../assets/images';
import { useChrome } from '../../app/chrome';
import { useNav } from '../../app/nav';
import { BottomSheet } from '../../app/overlays';
import { BidStepper, Chip, SheetHeader, SlideToConfirm, Text } from '../../components';
import { Icon } from '../../icons/Icon';
import { radius, useTheme } from '../../theme';
import { AUCTION, increment, nextMin, rupees } from './data';

export function BidSheetScreen() {
  const nav = useNav();
  const { colors } = useTheme();
  const chrome = useChrome();
  const cur = AUCTION.currentBid;
  const min = nextMin(cur);
  const step = increment(cur);
  // Suggestions: next minimum, +1 step, +3 steps.
  const picks = [min, min + step, min + 3 * step];
  const [max, setMax] = useState(picks[1]);

  const plus = () => setMax((v) => v + increment(v));
  const minus = () => setMax((v) => Math.max(min, v - increment(v - 1)));

  return (
    <View style={styles.layer}>
    <BottomSheet height={729} onDismiss={nav.closeLayer}>
      <SheetHeader title="Place a bid" onClose={nav.closeLayer} />
      <ScrollView contentContainerStyle={[styles.body, { paddingBottom: 40 + (chrome.fake ? 0 : chrome.bottom) }]} showsVerticalScrollIndicator={false}>
        <View style={styles.item}>
          <Image source={photos.watch} style={styles.thumb} />
          <View style={{ gap: 2 }}>
            <Text variant="bodyMediumStrong">{AUCTION.title}</Text>
            <Text variant="bodySmall" color="textSecondary">Current bid {rupees(cur)} · {AUCTION.bids} bids</Text>
            <Text variant="captionStrong" color="textLive">Ends in 2h 14m</Text>
          </View>
        </View>
        <View style={{ height: 1, backgroundColor: colors.borderSubtle }} />
        <BidStepper
          amount={rupees(max)}
          onMinus={minus}
          onPlus={plus}
          minusDisabled={max <= min}
          style={{ width: '100%' }}
        />
        <View style={styles.chips}>
          {picks.map((p) => (
            <Chip key={p} label={rupees(p)} state={p === max ? 'Selected' : 'Default'} onPress={() => setMax(p)} />
          ))}
        </View>
        <View style={[styles.note, { backgroundColor: colors.bgBrandSubtle }]}>
          <Icon name="sparkle" size={20} color={colors.iconBrand} />
          <Text variant="bodySmall" style={{ flex: 1, minWidth: 1 }}>
            Vingo bids for you, {rupees(increment(min))} at a time, up to {rupees(max)}. If nobody bids higher you could win at {rupees(min)}.
          </Text>
        </View>
        <View style={{ gap: 8, alignSelf: 'stretch' }}>
          <Row label="Item, if you win" value={`up to ${rupees(max)}`} />
          <Row label="Vingo verification" value="Free" />
          <Row label="Delivery tomorrow" value="Free" />
          <Row label="You pay at most" value={rupees(max)} strong />
        </View>
        <SlideToConfirm label="Slide to place bid" onConfirm={() => nav.goTab('bids')} style={{ width: '100%' }} />
        <Text variant="captionRegular" color="textSecondary" style={{ textAlign: 'center' }}>
          Bids are binding. You can raise your max any time before the auction ends.
        </Text>
      </ScrollView>
    </BottomSheet>
    </View>
  );
}

function Row({ label, value, strong }: { label: string; value: string; strong?: boolean }) {
  return (
    <View style={styles.row}>
      <Text variant={strong ? 'bodyMediumStrong' : 'bodyMedium'} color={strong ? 'textPrimary' : 'textSecondary'}>{label}</Text>
      <Text variant={strong ? 'bodyMediumStrong' : 'bodyMedium'}>{value}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  layer: { ...StyleSheet.absoluteFill, zIndex: 10 },
  body: { paddingTop: 8, paddingHorizontal: 24, gap: 20 },
  item: { flexDirection: 'row', alignItems: 'center', gap: 14 },
  thumb: { width: 56, height: 56, borderRadius: radius.md },
  chips: { flexDirection: 'row', justifyContent: 'center', gap: 8 },
  note: { flexDirection: 'row', gap: 12, alignItems: 'flex-start', paddingHorizontal: 16, paddingVertical: 14, borderRadius: radius.lg },
  row: { flexDirection: 'row', justifyContent: 'space-between' },
});
