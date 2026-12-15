// Figma: Dev handoff, "Similar listings · See all" (1718:1328). Opened from "See all" on the final "Not this time" screen.
import React, { useState } from 'react';
import { Image, Pressable, ScrollView, StyleSheet, View, type ImageSourcePropType } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Chip, ProductCard, Text, type ProductCondition } from '../../../components';
import { Icon } from '../../../icons/Icon';
import { useNav } from '../../../app/nav';
import { ScreenFrame, useChrome } from '../../../app/chrome';
import { radius, useTheme } from '../../../theme';
import { eventAssets } from '../assets';

type Item = { title: string; condition: ProductCondition; price: string; was: string; save: string; meta: string; img: ImageSourcePropType };
const ITEMS: Item[] = [
  { title: 'Supra Turbo ’89', condition: 'Sealed', price: '₹640', was: '₹800', save: 'Save ₹160', meta: '★ 4.9 · 1:64', img: eventAssets.similarSupra },
  { title: 'Laurel 2000SGX', condition: 'Like new', price: '₹720', was: '₹900', save: 'Save ₹180', meta: '★ 4.8 · 1:64', img: eventAssets.similarLaurel },
  { title: 'Skyline 2000GT ’72', condition: 'Sealed', price: '₹950', was: '₹1,200', save: 'Save ₹250', meta: '★ 5.0 · 1:64', img: eventAssets.similarSkyline },
  { title: 'RX-7 FC ’89', condition: 'Good', price: '₹780', was: '₹950', save: 'Save ₹170', meta: '★ 4.7 · 1:64', img: eventAssets.similarRx7 },
  { title: '911 S ’69', condition: 'Like new', price: '₹890', was: '₹1,100', save: 'Save ₹210', meta: '★ 4.9 · 1:64', img: eventAssets.similar911 },
  { title: 'Bluebird 510 ’70', condition: 'Fair', price: '₹560', was: '₹700', save: 'Save ₹140', meta: '★ 4.8 · 1:64', img: eventAssets.similarBluebird },
];
/** Home/Product card at 169: two columns, 16 gap, 24 side padding. */
const CARD_W = 169;
const FILTERS = ['All', '1:64', 'Sealed', 'Loose', 'Under ₹1,000', 'JDM'];

export function SimilarListingsScreen() {
  const nav = useNav();
  const chrome = useChrome();
  const { colors } = useTheme();
  const [filter, setFilter] = useState('All');
  const [saved, setSaved] = useState<Record<string, boolean>>({});
  const rows: Item[][] = [];
  for (let i = 0; i < ITEMS.length; i += 2) rows.push(ITEMS.slice(i, i + 2));

  return (
    <ScreenFrame statusBar="Dark">
      {/* soft blush carried over from the "Not this time" screen */}
      <LinearGradient pointerEvents="none" colors={['rgba(255,207,198,0.55)', 'rgba(255,207,198,0)']} style={styles.blush} />
      <ScrollView style={{ flex: 1 }} contentContainerStyle={{ paddingTop: chrome.top, paddingBottom: chrome.bottom + 24 }} showsVerticalScrollIndicator={false}>
        <View style={styles.header}>
          <Pressable accessibilityRole="button" accessibilityLabel="Back" hitSlop={12} onPress={() => nav.back()}>
            <Icon name="arrow-left" size={24} color={colors.iconPrimary} />
          </Pressable>
          <Pressable accessibilityRole="button" accessibilityLabel="Search" hitSlop={12} onPress={() => nav.go('search-results')}>
            <Icon name="search" size={24} color={colors.iconPrimary} />
          </Pressable>
        </View>

        <View style={styles.titleBlock}>
          <Text variant="titleLarge">Still want one?</Text>
          <Text variant="bodyMedium" color="textSecondary">Cars like the Datsun 240Z, ready to buy now.</Text>
        </View>

        <View style={[styles.context, { backgroundColor: colors.bgSecondary }]}>
          <Image source={eventAssets.dropPhoto} style={styles.thumb} />
          <View style={{ flex: 1, minWidth: 1, gap: 2 }}>
            <Text variant="bodySmallStrong" numberOfLines={1}>Datsun 240Z ’71 · 1:64</Text>
            <Text variant="captionRegular" color="textSecondary" numberOfLines={1}>Went for ₹1,240</Text>
          </View>
          <Pressable accessibilityRole="button" hitSlop={8} style={styles.inline}>
            <Icon name="bell" size={16} color={colors.iconPrimary} />
            <Text variant="labelButtonSmall">Remind me</Text>
          </Pressable>
        </View>

        <ScrollView horizontal showsHorizontalScrollIndicator={false} style={{ flexGrow: 0 }} contentContainerStyle={styles.chips}>
          {FILTERS.map((f) => (
            <Chip key={f} label={f} state={filter === f ? 'Selected' : 'Default'} onPress={() => setFilter(f)} />
          ))}
        </ScrollView>

        <View style={styles.countRow}>
          <Text variant="bodySmall" color="textSecondary">24 available now</Text>
          <Pressable accessibilityRole="button" hitSlop={8} style={styles.inline}>
            <Icon name="swap" size={16} color={colors.iconPrimary} />
            <Text variant="bodySmallStrong">Lowest price</Text>
          </Pressable>
        </View>

        <View style={styles.grid}>
          {rows.map((row, i) => (
            <View key={i} style={styles.gridRow}>
              {row.map((it) => (
                <ProductCard
                  key={it.title} width={CARD_W} source={it.img} title={it.title} condition={it.condition}
                  price={it.price} was={it.was} save={it.save} meta={it.meta}
                  wishlisted={!!saved[it.title]} onToggleWishlist={() => setSaved((s) => ({ ...s, [it.title]: !s[it.title] }))}
                  onPress={() => nav.go('product')}
                />
              ))}
            </View>
          ))}
        </View>
      </ScrollView>
    </ScreenFrame>
  );
}

const styles = StyleSheet.create({
  blush: { position: 'absolute', left: 0, right: 0, top: 0, height: 260 },
  header: { height: 56, paddingHorizontal: 24, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  titleBlock: { paddingHorizontal: 24, paddingTop: 8, gap: 6 },
  context: { marginTop: 16, marginHorizontal: 24, height: 64, borderRadius: radius.lg, paddingLeft: 10, paddingRight: 16, flexDirection: 'row', alignItems: 'center', gap: 12 },
  thumb: { width: 44, height: 44, borderRadius: 10 },
  inline: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  chips: { gap: 8, paddingHorizontal: 24, paddingTop: 20 },
  countRow: { marginTop: 20, paddingHorizontal: 24, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  grid: { marginTop: 16, paddingHorizontal: 24, gap: 20 },
  gridRow: { flexDirection: 'row', gap: 16 },
});
