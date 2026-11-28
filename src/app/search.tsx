// Buy page — "Search · results" (Figma 15:597): results search bar, filter chips,
// full-width listing cards and a floating sort pill.
import React, { useMemo, useState } from 'react';
import { Pressable, ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { Screen } from '../components/Screen';
import { Icon } from '../components/Icon';
import { Chip, Listing, ListingCard, SearchBar, T } from '../components/ui';
import { C, elevation } from '../theme/tokens';

type Result = Listing & { auction: boolean; mins: number; km: number; amount: number; likeNew: boolean };
const RESULTS: Result[] = [
  { id: 'phone', img: 'phone', title: 'iPhone 15 Pro, 256 GB', rating: '4.92 (52)', meta: 'Like new · battery 96% · Indiranagar, 3 km', price: '₹56,500', note: 'current bid · 11 bids', live: 'LIVE · 38m', auction: true, mins: 38, km: 3, amount: 56500, likeNew: true },
  { id: 'phone', img: 'phone', title: 'iPhone 15, 128 GB, blue', rating: '4.92 (52)', meta: 'Excellent · with box · HSR Layout, 6 km', price: '₹49,900', note: 'Buy now · 31% below new', auction: false, mins: 9999, km: 6, amount: 49900, likeNew: false },
  { id: 'phone', img: 'phone', title: 'iPhone 15 Pro Max, 512 GB', rating: '4.88 (31)', meta: 'Like new · battery 98% · Koramangala, 4 km', price: '₹68,000', note: 'current bid · 17 bids', live: 'LIVE · 1h 52m', auction: true, mins: 112, km: 4, amount: 68000, likeNew: true },
  { id: 'phone', img: 'phone', title: 'iPhone 15, 256 GB, black', rating: '4.95 (64)', meta: 'Like new · AppleCare · Jayanagar, 5 km', price: '₹58,500', note: 'Buy now · 24% below new', auction: false, mins: 9999, km: 5, amount: 58500, likeNew: true },
];
const FILTERS = ['Auctions', 'Buy now', 'Under ₹70k', 'Like new', 'Within 5 km'] as const;
const SORTS = ['ending soonest', 'lowest price', 'nearest first'] as const;

export default function Search() {
  const { q } = useLocalSearchParams<{ q?: string }>();
  const [on, setOn] = useState<Record<string, boolean>>({ Auctions: true });
  const [sort, setSort] = useState(0);
  const toggle = (f: string) => setOn((o) => {
    const n = { ...o, [f]: !o[f] };
    // Auctions / Buy now are mutually exclusive
    if (f === 'Auctions' && n[f]) n['Buy now'] = false;
    if (f === 'Buy now' && n[f]) n.Auctions = false;
    return n;
  });

  const items = useMemo(() => {
    let r = RESULTS.filter((x) => (on.Auctions ? x.auction : true) && (on['Buy now'] ? !x.auction : true) && (on['Under ₹70k'] ? x.amount < 70000 : true) && (on['Like new'] ? x.likeNew : true) && (on['Within 5 km'] ? x.km <= 5 : true));
    // keep the Figma order (one auction, then a buy-now card) for the default view
    if (on.Auctions && Object.values(on).filter(Boolean).length === 1) r = [RESULTS[0], RESULTS[1], RESULTS[2], RESULTS[3]];
    const key = sort === 0 ? (x: Result) => x.mins : sort === 1 ? (x: Result) => x.amount : (x: Result) => x.km;
    return sort === 0 ? r : [...r].sort((a, b) => key(a) - key(b));
  }, [on, sort]);

  const title = q || 'iPhone 15 Pro';
  const count = q ? `${q.length * 13 + 41} results near you` : '184 iPhones near you';
  return (
    <Screen
      tab="explore"
      overlay={
        <Pressable accessibilityLabel="Sort" onPress={() => setSort((s) => (s + 1) % SORTS.length)} style={[{ position: 'absolute', bottom: 107, alignSelf: 'center', height: 44, flexDirection: 'row', alignItems: 'center', gap: 8, paddingLeft: 18, paddingRight: 20, borderRadius: 999, backgroundColor: C.bg.inverse }, elevation.floating]}>
          <Icon name="swap" size={18} color={C.icon.inverse} />
          <T v="labelButtonSmall" c={C.text.inverse}>Sort: {SORTS[sort]}</T>
        </Pressable>
      }
    >
      <View style={{ paddingTop: 8, paddingHorizontal: 24, paddingBottom: 16 }}>
        <SearchBar kind="results" title={title} subtitle="Under ₹70k · Like new · 5 km" onPress={() => router.canGoBack() && router.back()} onFilter={() => setOn({})} />
      </View>
      <View style={{ borderBottomWidth: 1, borderBottomColor: C.border.subtle, paddingBottom: 14 }}>
        <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 24, gap: 8 }}>
          {FILTERS.map((f) => <Chip key={f} label={f} selected={!!on[f]} onPress={() => toggle(f)} />)}
        </ScrollView>
      </View>
      <View style={{ paddingTop: 16, paddingHorizontal: 24, gap: 24 }}>
        <T v="bodySmall" c={C.text.secondary}>{count} · {SORTS[sort]}{sort === 0 ? ' first' : ''}</T>
        {items.map((it, i) => <ListingCard key={it.title + i} item={it} size="full" onPress={() => router.push(`/listing/${it.id}`)} />)}
        {items.length === 0 ? <T v="bodyMedium" c={C.text.secondary}>No matches — try removing a filter.</T> : null}
      </View>
    </Screen>
  );
}
