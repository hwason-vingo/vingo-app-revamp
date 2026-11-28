/**
 * Figma page "Home page" (43:2): Home · Home 46:607, Home · Events 48:265,
 * Home · Picks for you 48:544, Home · New finds 49:643. Content-only tab screen.
 */
import React, { useEffect, useRef, useState } from 'react';
import { Image, ScrollView, StyleSheet, View, type ScrollViewInstance } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { objects3d } from '../../assets/images';
import { useChrome } from '../../app/chrome';
import { useNav } from '../../app/nav';
import {
  Badge, Button, Chip, CollectionTile, HomeCategory, HomeSearch, HomeTab, ListingCard, MomentCard,
  SectionHeader, Text, type ListingCardProps,
} from '../../components';
import { Icon } from '../../icons/Icon';
import { ThemeProvider, darkColors, lightColors, radius, useTheme, type ColorTokens } from '../../theme';
import * as data from './data';
import type { FeedId } from './data';

export interface ExploreScreenProps {
  initialFeed?: FeedId;
}

type Card = (typeof data.endingSoon)[number];

export function ExploreScreen({ initialFeed = 'home' }: ExploreScreenProps) {
  const { colors } = useTheme();
  const chrome = useChrome();
  const [feed, setFeed] = useState<FeedId>(initialFeed);
  useEffect(() => setFeed(initialFeed), [initialFeed]);

  return (
    <View style={[styles.fill, { backgroundColor: colors.bgPrimary }]}>
      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingBottom: chrome.tabBar + 37 }}>
        <Header feed={feed} onFeed={setFeed} top={chrome.top} />
        {feed === 'home' && <HomeFeed />}
        {feed === 'events' && <EventsFeed />}
        {feed === 'picks' && <PicksFeed />}
        {feed === 'new' && <NewFeed />}
      </ScrollView>
    </View>
  );
}

/* ───────────────────────── Header ───────────────────────── */

function Header({ feed, onFeed, top }: { feed: FeedId; onFeed: (f: FeedId) => void; top: number }) {
  const nav = useNav();
  const [category, setCategory] = useState<string>('All');
  const tabsRef = useRef<ScrollViewInstance>(null);
  const [tabsW, setTabsW] = useState(0);
  const [contentW, setContentW] = useState(0);
  const theme = data.feedHeader[feed];

  // Figma scrolls the feed tab row to its end for Picks / New finds.
  useEffect(() => {
    const toEnd = feed === 'picks' || feed === 'new';
    tabsRef.current?.scrollTo({ x: toEnd ? Math.max(0, contentW - tabsW) : 0, animated: false });
  }, [feed, contentW, tabsW]);

  return (
    <ThemeProvider initial={theme.dark ? 'dark' : 'light'}>
      <LinearGradient colors={theme.gradient ?? [lightColors.bgBrand, darkColors.borderBrand]} style={[styles.header, { paddingTop: top }]}>
        <View style={styles.searchWrap}>
          <HomeSearch placeholder={`Search for "${theme.search}"`} style={{ flex: 1, width: undefined }} onPress={() => nav.go('search-results')} />
        </View>
        <ScrollView
          ref={tabsRef}
          horizontal
          showsHorizontalScrollIndicator={false}
          onLayout={(e) => setTabsW(e.nativeEvent.layout.width)}
          onContentSizeChange={(w) => setContentW(w)}
          style={styles.tabsRow}
          contentContainerStyle={styles.feedTabs}
        >
          {data.feedTabs.map((t) => (
            <HomeTab
              key={t.id}
              label={t.label}
              state={feed === t.id ? 'Selected' : 'Default'}
              icon={<Icon name={t.icon} size={16} color={lightColors.iconPrimary} />}
              onPress={() => onFeed(t.id)}
            />
          ))}
        </ScrollView>
        <ScrollView horizontal showsHorizontalScrollIndicator={false} style={styles.catRow} contentContainerStyle={styles.categories}>
          {data.categories.map((c) => (
            <HomeCategory key={c} category={c} selected={category === c} onPress={() => setCategory(c)} />
          ))}
        </ScrollView>
      </LinearGradient>
    </ThemeProvider>
  );
}

/* ───────────────────────── Shared pieces ───────────────────────── */

function Section({ title, subtitle, top, bottom = 14 }: { title: string; subtitle: string; top: number; bottom?: number }) {
  const nav = useNav();
  return (
    <View style={{ paddingTop: top, paddingBottom: bottom, paddingHorizontal: 24 }}>
      <SectionHeader title={title} subtitle={subtitle} onArrowPress={() => nav.go('categories')} />
    </View>
  );
}

function ListingFromData({ item }: { item: Card }) {
  const nav = useNav();
  return <ListingCard {...(item as ListingCardProps)} onPress={() => nav.go('product')} />;
}

function Rail({ items }: { items: readonly Card[] }) {
  return (
    <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.rail}>
      {items.map((it) => (
        <ListingFromData key={it.title} item={it} />
      ))}
    </ScrollView>
  );
}

function Strip({ surface, icon, children }: { surface: keyof ColorTokens; icon: 'sparkle' | 'bolt'; children: React.ReactNode }) {
  const { colors } = useTheme();
  return (
    <View style={{ paddingTop: 20, paddingHorizontal: 24 }}>
      <View style={[styles.strip, { backgroundColor: colors[surface] }]}>
        <Icon name={icon} size={20} color={colors.iconPrimary} />
        {children}
      </View>
    </View>
  );
}

/* ───────────────────────── Home ───────────────────────── */

function HomeFeed() {
  const nav = useNav();
  const { colors } = useTheme();
  return (
    <View>
      <View style={styles.promoWrap}>
        <View style={[styles.promo, { backgroundColor: colors.surfaceIris }]}>
          <View style={styles.promoCopy}>
            <Text variant="captionBadge" color="textBrand">VINGO DAYS · TILL SUNDAY</Text>
            <Text variant="titleSmall">Re-verified phones, up to 30% below new</Text>
            <View style={{ paddingTop: 6 }}>
              <Button label="Shop the drop" variant="Dark" size="Small" />
            </View>
          </View>
          <View style={styles.promoImg}>
            <Image source={objects3d.phone} resizeMode="contain" style={{ width: 112, height: 126 }} />
          </View>
        </View>
        <View style={styles.pager}>
          {[0, 1, 2, 3, 4].map((i) => (
            <View
              key={i}
              style={{
                height: 6,
                width: i === 0 ? 16 : 6,
                borderRadius: 3,
                backgroundColor: i === 0 ? colors.bgBrand : colors.borderDefault,
              }}
            />
          ))}
        </View>
      </View>

      <Section top={24} title="Ending soon near you" subtitle="Live auctions in Bengaluru, closing in the next 3 hours" />
      <Rail items={data.endingSoon} />

      <Section top={32} title="Shop by moment" subtitle="Picked for what you’re planning, not just what it is" />
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.rail}>
        {data.moments.map((m) => (
          <MomentCard key={m} theme={m} onPress={() => nav.go('categories')} />
        ))}
      </ScrollView>

      <Section top={32} title="Fresh near you" subtitle="Listed in the last 24 hours within 5 km" />
      <Rail items={data.freshNearYou} />
      <View style={{ height: 2 }} />
    </View>
  );
}

/* ───────────────────────── Events ───────────────────────── */

const pad2 = (n: number) => String(n).padStart(2, '0');

function EventsFeed() {
  const { colors } = useTheme();
  const endsAt = useRef(Date.now() + data.HERO_COUNTDOWN_MS).current;
  const [now, setNow] = useState(() => Date.now());
  useEffect(() => {
    const id = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(id);
  }, []);
  const left = Math.max(0, Math.floor((endsAt - now) / 1000));
  const parts = [
    { v: pad2(Math.floor(left / 3600)), u: 'hrs' },
    { v: pad2(Math.floor((left % 3600) / 60)), u: 'min' },
    { v: pad2(left % 60), u: 'sec' },
  ];

  return (
    <View>
      <View style={{ paddingTop: 20, paddingHorizontal: 24 }}>
        <View style={[styles.hero, { backgroundColor: colors.bgInverse }]}>
          <Badge type="Live" label="LIVE TONIGHT · 8 PM" />
          <Text variant="titleLarge" color="textInverse" style={{ width: 200 }}>Watch night auction</Text>
          <Text variant="bodySmall" style={{ width: 200, color: lightColors.textTertiary }}>
            38 re-verified watches · opening bids from ₹4,000
          </Text>
          <View style={styles.countdown}>
            {parts.map((p) => (
              <View key={p.u} style={[styles.timeBox, { backgroundColor: darkColors.bgGlass }]}>
                <Text variant="titleSmall" color="textInverse">{p.v}</Text>
                <Text variant="captionRegular" style={{ color: lightColors.textTertiary }}>{p.u}</Text>
              </View>
            ))}
            <View style={{ flex: 1 }} />
            <Button label="Remind me" variant="Primary" size="Small" style={{ alignSelf: 'center' }} />
          </View>
          <Image source={objects3d.watch} resizeMode="cover" style={styles.heroImg} />
        </View>
      </View>

      <Section top={28} title="Live now" subtitle="Auctions you can still win tonight" />
      <Rail items={data.liveNow} />

      <Section top={32} title="Upcoming events" subtitle="Drops and swap meets in Bengaluru" />
      <View style={{ paddingHorizontal: 24 }}>
        {data.upcomingEvents.map((e, i) => (
          <View
            key={e.title}
            style={[
              styles.eventRow,
              i < data.upcomingEvents.length - 1 && { borderBottomWidth: 1, borderBottomColor: colors.borderSubtle },
            ]}
          >
            <View style={[styles.dateTile, { backgroundColor: colors[e.surface] }]}>
              <Text variant="captionBadge" color="textSecondary">{e.dow}</Text>
              <Text variant="titleSmall">{e.day}</Text>
            </View>
            <View style={{ flex: 1, minWidth: 1, gap: 2 }}>
              <Text variant="bodyMediumStrong" numberOfLines={1}>{e.title}</Text>
              <Text variant="captionRegular" color="textSecondary">{e.sub}</Text>
            </View>
            <Button label="Remind me" variant="Secondary" size="Small" style={{ alignSelf: 'center' }} />
          </View>
        ))}
      </View>
    </View>
  );
}

/* ───────────────────────── Picks for you ───────────────────────── */

function PicksFeed() {
  const nav = useNav();
  return (
    <View>
      <Strip surface="bgBrandSubtle" icon="sparkle">
        <Text variant="bodySmall" style={{ flex: 1, minWidth: 1 }}>Picked from your interests: watches, cameras and audio</Text>
        <Text variant="bodySmallStrong" color="textBrand">Edit</Text>
      </Strip>

      <Section top={28} title="Because you watched" subtitle="Similar to Steel automatic, green dial" />
      <Rail items={data.becauseYouWatched} />

      <Section top={32} title="Under your budget" subtitle="Everything here is under ₹30k" />
      <Rail items={data.underBudget} />

      <Section top={32} title="Your shelves" subtitle="Saved searches and things you keep coming back to" />
      <View style={styles.shelves}>
        {data.shelves.map((s) => (
          <CollectionTile key={s.label} label={s.label} more={s.more} onPress={() => nav.go('categories')} />
        ))}
      </View>
    </View>
  );
}

/* ───────────────────────── New finds ───────────────────────── */

function NewFeed() {
  const nav = useNav();
  const [chip, setChip] = useState<string>(data.filterChips[0]);
  const rows: Card[][] = [];
  for (let i = 0; i < data.newFindsGrid.length; i += 2) rows.push(data.newFindsGrid.slice(i, i + 2));
  return (
    <View>
      <Strip surface="bgSuccessSubtle" icon="bolt">
        <View style={{ flex: 1, minWidth: 1, gap: 2 }}>
          <Text variant="bodySmallStrong">128 new listings near you since yesterday</Text>
          <Text variant="captionRegular" color="textSecondary">Updated 2 min ago · within 5 km</Text>
        </View>
      </Strip>

      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.filters}>
        {data.filterChips.map((c) => (
          <Chip key={c} label={c} state={chip === c ? 'Selected' : 'Default'} onPress={() => setChip(c)} />
        ))}
      </ScrollView>

      <Section top={24} title="Listed in the last 24 hours" subtitle="Fresh, re-verified and within 5 km" />
      <View style={styles.grid}>
        {rows.map((row, i) => (
          <View key={i} style={styles.gridRow}>
            {row.map((it) => (
              <ListingCard key={it.title} {...(it as ListingCardProps)} onPress={() => nav.go('product')} />
            ))}
          </View>
        ))}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1 },
  header: { gap: 14, paddingBottom: 6 },
  searchWrap: { paddingTop: 6, paddingHorizontal: 16, flexDirection: 'row' },
  tabsRow: { flexGrow: 0, flexShrink: 0, height: 42 },
  catRow: { flexGrow: 0, flexShrink: 0, height: 60 },
  feedTabs: { gap: 8, paddingHorizontal: 16 },
  categories: { gap: 2, paddingHorizontal: 12 },
  rail: { gap: 12, paddingHorizontal: 24, alignItems: 'flex-start' },
  promoWrap: { paddingTop: 20, paddingHorizontal: 24, gap: 12 },
  promo: {
    flexDirection: 'row', alignItems: 'center', gap: 4, paddingLeft: 20, paddingRight: 8, paddingVertical: 18,
    borderRadius: radius.xl, overflow: 'hidden',
  },
  promoCopy: { flex: 1, minWidth: 1, gap: 6, alignItems: 'flex-start' },
  promoImg: { width: 112, height: 126, overflow: 'hidden', mixBlendMode: 'multiply' },
  pager: { flexDirection: 'row', gap: 6, justifyContent: 'center', alignItems: 'center' },
  hero: { borderRadius: radius.xl, padding: 20, gap: 10, overflow: 'hidden', height: 296 },
  countdown: { flexDirection: 'row', alignItems: 'center', gap: 8, paddingTop: 6, height: 106 },
  timeBox: { width: 50, height: 52, borderRadius: 12, alignItems: 'center', justifyContent: 'center' },
  heroImg: { position: 'absolute', left: 234, top: 20, width: 100, height: 112, borderRadius: 16 },
  eventRow: { flexDirection: 'row', alignItems: 'center', gap: 14, paddingVertical: 14 },
  dateTile: { width: 52, height: 56, borderRadius: radius.lg, alignItems: 'center', justifyContent: 'center' },
  strip: { flexDirection: 'row', alignItems: 'center', gap: 12, paddingHorizontal: 16, paddingVertical: 14, borderRadius: radius.lg },
  shelves: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'flex-start', paddingHorizontal: 24 },
  filters: { gap: 8, paddingHorizontal: 24, paddingTop: 16 },
  grid: { paddingHorizontal: 24, gap: 20 },
  gridRow: { flexDirection: 'row', justifyContent: 'space-between' },
});
