// Home page — Figma page "Home page": search, feed tabs (Home / Events / Picks for you / New finds)
// and a category row beneath, with a header colour per feed tab.
import React, { useEffect, useMemo, useRef, useState } from 'react';
import { Animated, Image, Platform, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { router } from 'expo-router';
import { Screen } from '../components/Screen';
import { Icon } from '../components/Icon';
import { Badge, Button, Chip, CollectionTile, ListingCard, MomentCard, SectionHeader, T, TINT } from '../components/ui';
import { C, elevation, prim } from '../theme/tokens';
import { IMG } from '../data/images';
import { L, LISTINGS } from '../data/listings';
import { useTopInset } from '../components/chrome';

type Feed = { key: string; label: string; icon: string; grad: [string, string]; dark: boolean; suggestions: string[] };
const FEEDS: Feed[] = [
  { key: 'home', label: 'Home', icon: 'home', grad: ['#5a2ef5', '#8b6cff'], dark: true, suggestions: ['iPhone 15 Pro', 'Steel watches', 'Mirrorless cameras', 'Gaming consoles'] },
  { key: 'events', label: 'Events', icon: 'today', grad: ['#f5a524', '#ffe3a6'], dark: false, suggestions: ['Watch night auction', 'Sneaker Saturday', 'Camera swap meet'] },
  { key: 'picks', label: 'Picks for you', icon: 'sparkle', grad: ['#ff9db6', '#ffe9ef'], dark: false, suggestions: ['Mechanical watches', 'ANC headphones', 'Film cameras'] },
  { key: 'finds', label: 'New finds', icon: 'bolt', grad: ['#8fd9a8', '#e3f5ea'], dark: false, suggestions: ['Film cameras', 'MacBook Air', 'Handheld consoles'] },
];
const CATS = [
  { label: 'All', icon: 'cat-all', ids: [] as string[] },
  { label: 'Phones', icon: 'cat-phones', ids: ['phone'] },
  { label: 'Laptops', icon: 'cat-laptops', ids: ['laptop'] },
  { label: 'Watches', icon: 'cat-watches', ids: ['watch', 'watch2'] },
  { label: 'Cameras', icon: 'cat-cameras', ids: ['camera', 'camera2'] },
  { label: 'Audio', icon: 'cat-audio', ids: ['headphones'] },
  { label: 'Gaming', icon: 'cat-gaming', ids: ['console', 'console2'] },
  { label: 'Sneakers', icon: 'cat-sneakers', ids: ['sneakers'] },
  { label: 'Music', icon: 'cat-music', ids: ['guitar'] },
];

const open = (id: string) => router.push(`/listing/${id}`);
const NATIVE = Platform.OS !== 'web';

export default function Home() {
  const [feed, setFeed] = useState(0);
  const [cat, setCat] = useState(0);
  const f = FEEDS[feed];
  const top = useTopInset();
  const tabsRef = useRef<any>(null);
  const tabX = useRef<number[]>([]);

  const selectFeed = (i: number) => {
    setFeed(i);
    setCat(0);
    const x = tabX.current[i] ?? 0;
    tabsRef.current?.scrollTo({ x: Math.max(0, x - 16 - (i >= 2 ? 120 : 0)), animated: true });
  };

  const fg = f.dark ? '#ffffff' : C.text.primary;
  return (
    <Screen tab="explore" padTop={false} statusStyle={f.dark ? 'light' : 'dark'}>
      <LinearGradient colors={f.grad} style={{ paddingTop: top, paddingBottom: 6, gap: 14 }}>
        <View style={{ paddingHorizontal: 16, paddingTop: 6 }}>
          <HomeSearch suggestions={f.suggestions} />
        </View>
        <ScrollView ref={tabsRef} horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 16, gap: 8 }}>
          {FEEDS.map((t, i) => (
            <View key={t.key} onLayout={(e) => (tabX.current[i] = e.nativeEvent.layout.x)}>
              <FeedTab label={t.label} icon={t.icon} selected={i === feed} dark={f.dark} onPress={() => selectFeed(i)} />
            </View>
          ))}
        </ScrollView>
        <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 12, gap: 2 }}>
          {CATS.map((c, i) => (
            <SubCategory key={c.label} label={c.label} icon={c.icon} selected={i === cat} fg={fg} onPress={() => setCat(i)} />
          ))}
        </ScrollView>
      </LinearGradient>

      {cat !== 0 ? <CategoryResults label={CATS[cat].label} ids={CATS[cat].ids} onAll={() => setCat(0)} /> : feed === 0 ? <HomeFeed /> : feed === 1 ? <EventsFeed /> : feed === 2 ? <PicksFeed /> : <NewFindsFeed />}
    </Screen>
  );
}

// ---------------- header pieces ----------------
function HomeSearch({ suggestions }: { suggestions: string[] }) {
  const [i, setI] = useState(0);
  const anim = useRef(new Animated.Value(1)).current;
  useEffect(() => {
    setI(0);
    const id = setInterval(() => {
      Animated.timing(anim, { toValue: 0, duration: 180, useNativeDriver: NATIVE }).start(() => {
        setI((x) => (x + 1) % suggestions.length);
        Animated.timing(anim, { toValue: 1, duration: 220, useNativeDriver: NATIVE }).start();
      });
    }, 2600);
    return () => clearInterval(id);
  }, [suggestions]);
  return (
    <Pressable accessibilityRole="search" onPress={() => router.push('/search')} style={[hs.search, elevation.search]}>
      <Icon name="search" size={22} />
      <View style={{ flex: 1, flexDirection: 'row', overflow: 'hidden' }}>
        <T v="bodyLarge" c={C.text.secondary}>Search for </T>
        <Animated.Text numberOfLines={1} style={[{ fontFamily: 'PlusJakartaSans_400Regular', fontSize: 16, lineHeight: 24, color: C.text.secondary, flexShrink: 1 }, { opacity: anim, transform: [{ translateY: anim.interpolate({ inputRange: [0, 1], outputRange: [-6, 0] }) }] }]}>
          "{suggestions[i]}"
        </Animated.Text>
      </View>
    </Pressable>
  );
}

function FeedTab({ label, icon, selected, dark, onPress }: { label: string; icon: string; selected: boolean; dark: boolean; onPress: () => void }) {
  const bg = selected ? (dark ? '#ffffff' : C.bg.inverse) : dark ? prim.white16 : prim.white72;
  const fg = selected ? (dark ? C.text.primary : '#ffffff') : dark ? '#ffffff' : C.text.primary;
  return (
    <Pressable accessibilityRole="tab" accessibilityState={{ selected }} onPress={onPress} style={[hs.tab, { backgroundColor: bg }]}>
      <View style={hs.tabCircle}><Icon name={icon} size={16} /></View>
      <T v="bodyMediumStrong" c={fg}>{label}</T>
    </Pressable>
  );
}

function SubCategory({ label, icon, selected, fg, onPress }: { label: string; icon: string; selected: boolean; fg: string; onPress: () => void }) {
  return (
    <Pressable accessibilityRole="button" accessibilityState={{ selected }} onPress={onPress} style={[hs.sub, selected && [{ backgroundColor: '#fff' }, elevation.card]]}>
      <Icon name={icon} size={24} color={selected ? C.icon.primary : fg} />
      <T v={selected ? 'captionStrong' : 'caption'} c={selected ? C.text.primary : fg}>{label}</T>
    </Pressable>
  );
}

// ---------------- shared content helpers ----------------
function Head({ title, sub, top = 32, onPress }: { title: string; sub?: string; top?: number; onPress?: () => void }) {
  return (
    <View style={{ paddingHorizontal: 24, paddingTop: top, paddingBottom: 14 }}>
      <SectionHeader title={title} subtitle={sub} onPress={onPress ?? (() => router.push('/categories'))} />
    </View>
  );
}
function Rail({ ids }: { ids: string[] }) {
  return (
    <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 24, gap: 12 }}>
      {L(...ids).map((it, i) => <ListingCard key={it.id + i} item={it} onPress={() => open(it.id)} />)}
    </ScrollView>
  );
}
function Strip({ bg, icon, title, sub, link, onLink }: { bg: string; icon: string; title: string; sub?: string; link?: string; onLink?: () => void }) {
  return (
    <View style={{ paddingHorizontal: 24, paddingTop: 20 }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 12, paddingHorizontal: 16, paddingVertical: 14, borderRadius: 16, backgroundColor: bg }}>
        <Icon name={icon} size={20} />
        <View style={{ flex: 1, gap: 2 }}>
          <T v={sub ? 'bodySmallStrong' : 'bodySmall'}>{title}</T>
          {sub ? <T v="caption" c={C.text.secondary}>{sub}</T> : null}
        </View>
        {link ? <Pressable onPress={onLink} hitSlop={8}><T v="bodySmallStrong" c={C.text.brand}>{link}</T></Pressable> : null}
      </View>
    </View>
  );
}
function Grid({ ids }: { ids: string[] }) {
  const items = L(...ids);
  const rows: (typeof items)[] = [];
  for (let i = 0; i < items.length; i += 2) rows.push(items.slice(i, i + 2));
  return (
    <View style={{ paddingHorizontal: 24, gap: 20 }}>
      {rows.map((r, i) => (
        <View key={i} style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
          {r.map((it) => <ListingCard key={it.id} item={it} onPress={() => open(it.id)} />)}
        </View>
      ))}
    </View>
  );
}

// ---------------- Home feed ----------------
function HomeFeed() {
  const [page, setPage] = useState(0);
  return (
    <View>
      <View style={{ paddingHorizontal: 24, paddingTop: 20, gap: 12 }}>
        <Pressable onPress={() => router.push('/categories')} style={hf.banner}>
          <View style={{ flex: 1, gap: 6 }}>
            <T v="captionBadge" c={C.text.brand}>VINGO DAYS · TILL SUNDAY</T>
            <T v="titleSmall">Re-verified phones, up to 30% below new</T>
            <View style={{ paddingTop: 6, alignSelf: 'flex-start' }}>
              <Button label="Shop the drop" variant="dark" size="small" onPress={() => router.push('/search')} />
            </View>
          </View>
          <Image source={IMG['3d-phone']} style={{ width: 112, height: 126, mixBlendMode: 'multiply' } as any} resizeMode="contain" />
        </Pressable>
        <View style={{ flexDirection: 'row', justifyContent: 'center', gap: 6 }}>
          {[0, 1, 2, 3, 4].map((i) => (
            <Pressable key={i} onPress={() => setPage(i)} hitSlop={6} style={{ width: i === page ? 16 : 6, height: 6, borderRadius: 3, backgroundColor: i === page ? C.bg.brand : C.border.default }} />
          ))}
        </View>
      </View>
      <Head title="Ending soon near you" sub="Live auctions in Bengaluru, closing in the next 3 hours" top={24} />
      <Rail ids={['watch', 'camera', 'console']} />
      <Head title="Shop by moment" sub="Picked for what you’re planning, not just what it is" />
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 24, gap: 12 }}>
        {(['Student budget', 'Creator kit', 'Game night', 'Gift it'] as const).map((m) => <MomentCard key={m} theme={m} onPress={() => router.push('/categories')} />)}
      </ScrollView>
      <Head title="Fresh near you" sub="Listed in the last 24 hours within 5 km" />
      <Rail ids={['phone', 'sneakers', 'headphones']} />
    </View>
  );
}

// ---------------- Events feed ----------------
function useCountdown(startSec: number) {
  const [s, setS] = useState(startSec);
  useEffect(() => { const id = setInterval(() => setS((x) => (x > 0 ? x - 1 : 0)), 1000); return () => clearInterval(id); }, []);
  const p = (n: number) => String(n).padStart(2, '0');
  return [p(Math.floor(s / 3600)), p(Math.floor((s % 3600) / 60)), p(s % 60)];
}
function EventsFeed() {
  const [h, m, sec] = useCountdown(2 * 3600 + 14 * 60 + 36);
  const [reminded, setReminded] = useState<Record<string, boolean>>({});
  const toggle = (k: string) => setReminded((r) => ({ ...r, [k]: !r[k] }));
  const EVENTS = [
    { d: 'SAT', n: '30', tint: TINT.sun, title: 'Sneaker Saturday', meta: '40 verified pairs · bidding opens 11 AM' },
    { d: 'SUN', n: '01', tint: TINT.sky, title: 'Camera swap meet', meta: 'Koramangala hub · trade in your old kit' },
    { d: 'WED', n: '04', tint: TINT.mint, title: 'Retro gaming drop', meta: 'Consoles & cartridges · live at 7 PM' },
  ];
  return (
    <View>
      <View style={{ paddingHorizontal: 24, paddingTop: 20 }}>
        <View style={ev.card}>
          <Badge label="LIVE TONIGHT · 8 PM" kind="live" />
          <T v="titleLarge" c="#fff" style={{ width: 200 }}>Watch night auction</T>
          <T v="bodySmall" c={C.text.tertiary} style={{ width: 200 }}>38 re-verified watches · opening bids from ₹4,000</T>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8, paddingTop: 6 }}>
            {[[h, 'hrs'], [m, 'min'], [sec, 'sec']].map(([v, u]) => (
              <View key={u} style={ev.time}>
                <T v="titleSmall" c="#fff">{v}</T>
                <T v="caption" c={C.text.tertiary}>{u}</T>
              </View>
            ))}
            <View style={{ flex: 1 }} />
            <Button label={reminded.hero ? 'Reminder set' : 'Remind me'} variant="primary" size="small" onPress={() => toggle('hero')} />
          </View>
          <Image source={IMG['3d-watch']} style={ev.watch} resizeMode="cover" />
        </View>
      </View>
      <Head title="Live now" sub="Auctions you can still win tonight" top={28} />
      <Rail ids={['camera', 'watch', 'console']} />
      <Head title="Upcoming events" sub="Drops and swap meets in Bengaluru" />
      <View style={{ paddingHorizontal: 24 }}>
        {EVENTS.map((e, i) => (
          <View key={e.title} style={[ev.row, i < EVENTS.length - 1 && { borderBottomWidth: 1, borderBottomColor: C.border.subtle }]}>
            <View style={[ev.date, { backgroundColor: e.tint }]}>
              <T v="captionBadge" c={C.text.secondary}>{e.d}</T>
              <T v="titleSmall">{e.n}</T>
            </View>
            <View style={{ flex: 1, gap: 2 }}>
              <T v="bodyMediumStrong">{e.title}</T>
              <T v="caption" c={C.text.secondary}>{e.meta}</T>
            </View>
            <Button label={reminded[e.title] ? 'Set ✓' : 'Remind me'} variant={reminded[e.title] ? 'dark' : 'secondary'} size="small" onPress={() => toggle(e.title)} />
          </View>
        ))}
      </View>
    </View>
  );
}

// ---------------- Picks for you ----------------
function PicksFeed() {
  return (
    <View>
      <Strip bg={C.bg.brandSubtle} icon="sparkle" title="Picked from your interests: watches, cameras and audio" link="Edit" onLink={() => router.push('/onboarding/interests')} />
      <Head title="Because you watched" sub="Similar to Steel automatic, green dial" top={28} />
      <Rail ids={['watch2', 'watch', 'camera2']} />
      <Head title="Under your budget" sub="Everything here is under ₹30k" />
      <Rail ids={['headphones', 'sneakers', 'guitar']} />
      <Head title="Your shelves" sub="Saved searches and things you keep coming back to" />
      <View style={{ paddingHorizontal: 24, flexDirection: 'row', justifyContent: 'space-between' }}>
        <CollectionTile label="Watching for you" more="+6 more" imgs={['camera', 'console']} onPress={() => router.push('/watchlist')} />
        <CollectionTile label="Recently viewed" more="+12 more" imgs={['laptop', 'phone']} tint="iris" />
        <CollectionTile label="Saved searches" more="3 alerts on" imgs={['console', 'camera']} tint="mint" onPress={() => router.push('/search')} />
      </View>
    </View>
  );
}

// ---------------- New finds ----------------
function NewFindsFeed() {
  const [filter, setFilter] = useState(0);
  const FILTERS = ['Just listed', 'Under ₹10k', 'Within 3 km', 'Vingo verified'];
  const ids = useMemo(() => {
    const all = ['phone', 'camera2', 'laptop', 'sneakers', 'console2', 'guitar'];
    if (filter === 1) return all.filter((id) => parseInt(LISTINGS[id].price.replace(/[^0-9]/g, ''), 10) < 10000);
    if (filter === 2) return ['phone', 'sneakers', 'console2', 'guitar'];
    return all;
  }, [filter]);
  return (
    <View>
      <Strip bg={C.bg.successSubtle} icon="bolt" title="128 new listings near you since yesterday" sub="Updated 2 min ago · within 5 km" />
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 24, paddingTop: 16, gap: 8 }}>
        {FILTERS.map((l, i) => <Chip key={l} label={l} selected={i === filter} onPress={() => setFilter(i)} />)}
      </ScrollView>
      <Head title="Listed in the last 24 hours" sub="Fresh, re-verified and within 5 km" top={24} />
      <Grid ids={ids} />
    </View>
  );
}

// ---------------- Category filter results ----------------
function CategoryResults({ label, ids, onAll }: { label: string; ids: string[]; onAll: () => void }) {
  return (
    <View>
      <Head title={label} sub={`${ids.length * 23 + 11} re-verified listings near you`} top={24} onPress={() => router.push('/categories')} />
      {ids.length ? <Grid ids={ids} /> : null}
      <View style={{ paddingHorizontal: 24, paddingTop: 24 }}>
        <Button label="Back to all categories" variant="tertiary" size="medium" onPress={onAll} />
      </View>
    </View>
  );
}

const hs = StyleSheet.create({
  search: { height: 52, borderRadius: 999, backgroundColor: '#fff', flexDirection: 'row', alignItems: 'center', paddingHorizontal: 18, gap: 12 },
  tab: { height: 42, borderRadius: 999, flexDirection: 'row', alignItems: 'center', paddingLeft: 4, paddingRight: 14, gap: 6 },
  tabCircle: { width: 30, height: 30, borderRadius: 15, backgroundColor: '#fff', alignItems: 'center', justifyContent: 'center' },
  sub: { width: 72, paddingVertical: 10, paddingHorizontal: 4, gap: 6, borderRadius: 16, alignItems: 'center' },
});
const hf = StyleSheet.create({
  banner: { flexDirection: 'row', alignItems: 'center', gap: 4, paddingLeft: 20, paddingRight: 8, paddingVertical: 18, borderRadius: 20, backgroundColor: C.surface.iris },
});
const ev = StyleSheet.create({
  card: { padding: 20, gap: 10, borderRadius: 20, backgroundColor: C.bg.inverse, overflow: 'hidden' },
  time: { width: 50, height: 52, borderRadius: 12, backgroundColor: prim.white16, alignItems: 'center', justifyContent: 'center' },
  watch: { position: 'absolute', left: 234, top: 20, width: 100, height: 112, borderRadius: 16, backgroundColor: '#ffffff' },
  row: { flexDirection: 'row', alignItems: 'center', gap: 14, paddingVertical: 14 },
  date: { width: 52, height: 56, borderRadius: 16, alignItems: 'center', justifyContent: 'center' },
});
