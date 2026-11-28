// Figma: "Search · results" (15:597) — results list with filter chips, floating sort pill and Tab Bar.
import React, { useState } from 'react';
import { Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { Chip, ListingCard, SearchBar, TabBar, Text } from '../../components';
import { Icon } from '../../icons/Icon';
import { useNav } from '../../app/nav';
import { FAKE_CHROME, ScreenFrame, useChrome } from '../../app/chrome';
import { shadow, useTheme } from '../../theme';
import { SEARCH_CHIPS } from './data';

export function SearchResultsScreen() {
  const nav = useNav();
  const { colors } = useTheme();
  const chrome = useChrome();
  const [selected, setSelected] = useState<string[]>(['Auctions']);
  const [saved, setSaved] = useState<Record<string, boolean>>({});
  const toggle = (label: string) =>
    setSelected((s) => (s.includes(label) ? s.filter((x) => x !== label) : [...s, label]));
  const goProduct = () => nav.go('product');

  return (
    <ScreenFrame statusBar="Dark" homeIndicator={false}>
      <ScrollView
        style={{ flex: 1 }}
        contentContainerStyle={{ paddingTop: chrome.top, paddingBottom: chrome.tabBar + 100 }}
        showsVerticalScrollIndicator={false}
      >
        <View style={styles.search}>
          <SearchBar type="Results" width="100%" onPress={() => nav.back()} />
        </View>
        <ScrollView
          horizontal
          showsHorizontalScrollIndicator={false}
          style={[styles.chipsScroll, { borderBottomColor: colors.borderSubtle }]}
          contentContainerStyle={styles.chips}
        >
          {SEARCH_CHIPS.map((c) => (
            <Chip key={c} label={c} state={selected.includes(c) ? 'Selected' : 'Default'} onPress={() => toggle(c)} />
          ))}
        </ScrollView>

        <View style={styles.list}>
          <Text variant="bodySmall" color="textSecondary">184 iPhones near you · ending soonest first</Text>
          <ListingCard
            size="Full" type="Auction" image="phone" title="iPhone 15 Pro, 256 GB"
            meta="Like new · battery 96% · Indiranagar, 3 km" price="₹56,500" priceNote="current bid · 11 bids"
            countdown="38m" rating="4.92 (52)" saved={!!saved.a} onToggleSave={() => setSaved((s) => ({ ...s, a: !s.a }))}
            style={styles.card} onPress={goProduct}
          />
          <ListingCard
            size="Full" type="Buy now" image="phone" title="iPhone 15, 128 GB, blue"
            meta="Excellent · with box · HSR Layout, 6 km" price="₹49,900" priceNote="Buy now · 31% below new"
            rating="4.92 (52)" saved={!!saved.b} onToggleSave={() => setSaved((s) => ({ ...s, b: !s.b }))}
            style={styles.card} onPress={goProduct}
          />
        </View>
      </ScrollView>

      <View pointerEvents="box-none" style={[styles.sortWrap, { bottom: chrome.tabBar + 24 }]}>
        <Pressable style={[styles.sort, { backgroundColor: colors.bgInverse }, shadow('floating')]}>
          <Icon name="swap" size={18} color={colors.iconInverse} />
          <Text variant="labelButtonSmall" color="textInverse">Sort: ending soonest</Text>
        </Pressable>
      </View>

      <View style={styles.tabBar}>
        <TabBar mode="Buying" active="explore" badges={{ bids: true }} showHomeIndicator={FAKE_CHROME} onTabPress={(id) => nav.goTab(id)} />
      </View>
    </ScreenFrame>
  );
}

const styles = StyleSheet.create({
  search: { paddingTop: 8, paddingBottom: 16, paddingHorizontal: 24 },
  chipsScroll: { flexGrow: 0, borderBottomWidth: 1 },
  chips: { gap: 8, paddingHorizontal: 24, paddingBottom: 14 },
  list: { paddingTop: 16, paddingHorizontal: 24, gap: 24 },
  card: { width: '100%' },
  sortWrap: { position: 'absolute', left: 0, right: 0, alignItems: 'center' },
  sort: {
    flexDirection: 'row', alignItems: 'center', gap: 8, borderRadius: 999,
    paddingLeft: 18, paddingRight: 20, paddingVertical: 13,
  },
  tabBar: { position: 'absolute', left: 0, right: 0, bottom: 0 },
});
