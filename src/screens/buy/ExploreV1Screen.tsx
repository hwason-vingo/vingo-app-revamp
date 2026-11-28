// Figma: "Explore · home (full scroll)" (15:82) — older Explore frame, kept as a gallery reference.
import React, { useState } from 'react';
import { ScrollView, StyleSheet, View } from 'react-native';
import { objects3d } from '../../assets/images';
import {
  CategoryTab, CategoryTile, CollectionTile, ListingCard, MomentCard, SearchBar, SectionHeader, Text,
} from '../../components';
import { useNav } from '../../app/nav';
import { useChrome } from '../../app/chrome';
import { useTheme } from '../../theme';
import { TrustCard } from './TrustCard';
import {
  ENDING_SOON, EXPLORE_CATEGORY_GROUPS, EXPLORE_TABS, FRESH, MOMENTS, SHELVES,
} from './data';

export function ExploreV1Screen() {
  const nav = useNav();
  const { colors } = useTheme();
  const chrome = useChrome();
  const [tab, setTab] = useState('all');
  const toCategories = () => nav.go('categories');
  const toResults = () => nav.go('search-results');

  return (
    <ScrollView
      style={{ flex: 1, backgroundColor: colors.bgPrimary }}
      contentContainerStyle={{ paddingTop: chrome.top, paddingBottom: chrome.tabBar }}
      showsVerticalScrollIndicator={false}
    >
      <View style={styles.search}>
        <SearchBar type="Home" width="100%" onPress={toResults} />
      </View>

      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        style={[styles.tabsScroll, { borderBottomColor: colors.borderSubtle }]}
        contentContainerStyle={styles.tabsRow}
      >
        {EXPLORE_TABS.map((t) => (
          <CategoryTab
            key={t.key}
            label={t.label}
            icon={t.icon ? objects3d[t.icon] : undefined}
            state={tab === t.key ? 'Selected' : 'Default'}
            style={!t.icon ? { paddingLeft: 18, paddingRight: 18 } : undefined}
            onPress={() => setTab(t.key)}
          />
        ))}
      </ScrollView>

      <View style={[styles.head, { paddingTop: 28 }]}>
        <SectionHeader title="Ending soon near you" subtitle="Live auctions in Bengaluru, closing in the next 3 hours" onArrowPress={toCategories} />
      </View>
      <Rail>
        {ENDING_SOON.map((l) => (
          <ListingCard key={l.key} size="Rail" type={l.type} title={l.title} meta={l.meta} price={l.price}
            priceNote={l.priceNote} image={l.image} countdown={l.countdown} onPress={() => nav.go('product')} />
        ))}
      </Rail>

      <View style={[styles.head, { paddingTop: 36 }]}>
        <SectionHeader title="Shop by moment" subtitle="Picked for what you're planning, not just what it is" onArrowPress={toCategories} />
      </View>
      <Rail>
        {MOMENTS.map((m) => <MomentCard key={m} theme={m} onPress={toResults} />)}
      </Rail>

      <View style={[styles.head, { paddingTop: 36 }]}>
        <SectionHeader title="Fresh near you" subtitle="Listed in the last 24 hours within 5 km" onArrowPress={toCategories} />
      </View>
      <Rail>
        {FRESH.map((l) => (
          <ListingCard key={l.key} size="Rail" type={l.type} title={l.title} meta={l.meta} price={l.price}
            priceNote={l.priceNote} image={l.image} onPress={() => nav.go('product')} />
        ))}
      </Rail>

      <View style={styles.block}>
        <SectionHeader title="Shop by category" showSubtitle={false} onArrowPress={toCategories} />
        {EXPLORE_CATEGORY_GROUPS.map((g) => (
          <React.Fragment key={g.title}>
            <Text variant="bodyMediumStrong" color="textSecondary">{g.title}</Text>
            <View style={styles.spread}>
              {g.items.map((c) => (
                <CategoryTile key={c.label} size="Small" label={c.label} object={c.object} surface={c.surface} onPress={toResults} />
              ))}
            </View>
          </React.Fragment>
        ))}
      </View>

      <View style={styles.block}>
        <SectionHeader title="Your shelves" showSubtitle={false} onArrowPress={toCategories} />
        <View style={styles.spread}>
          {SHELVES.map((s) => (
            <CollectionTile key={s.label} label={s.label} more={s.more} images={s.images} surface={s.surface} onPress={toResults} />
          ))}
        </View>
      </View>

      <View style={[styles.block, { paddingBottom: 140 - 83 }]}>
        <TrustCard />
      </View>
    </ScrollView>
  );
}

function Rail({ children }: { children: React.ReactNode }) {
  return (
    <ScrollView horizontal showsHorizontalScrollIndicator={false} style={styles.railScroll} contentContainerStyle={styles.rail}>
      {children}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  search: { paddingTop: 8, paddingBottom: 16, paddingHorizontal: 24 },
  tabsScroll: { flexGrow: 0, borderBottomWidth: 1, overflow: 'visible' },
  tabsRow: { gap: 8, paddingHorizontal: 24, paddingTop: 4, paddingBottom: 14 },
  head: { paddingHorizontal: 24, paddingBottom: 16 },
  railScroll: { flexGrow: 0 },
  rail: { gap: 12, paddingHorizontal: 24, alignItems: 'flex-start' },
  block: { paddingTop: 36, paddingHorizontal: 24, gap: 14 },
  spread: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'flex-start' },
});
