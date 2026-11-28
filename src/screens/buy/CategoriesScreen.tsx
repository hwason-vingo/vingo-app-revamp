// Figma: "Categories · hub" (15:399) — pushed from Explore; own back arrow + Tab Bar at the bottom.
import React from 'react';
import { Pressable, ScrollView, StyleSheet, View } from 'react-native';
import {
  CategoryTile, CollectionTile, MomentCard, SearchBar, SectionHeader, TabBar, Text,
} from '../../components';
import { Icon } from '../../icons/Icon';
import { useNav } from '../../app/nav';
import { FAKE_CHROME, ScreenFrame, useChrome } from '../../app/chrome';
import { useTheme } from '../../theme';
import { COLLECTIONS, HUB_CATEGORY_GROUPS, MOMENTS } from './data';

export function CategoriesScreen() {
  const nav = useNav();
  const { colors } = useTheme();
  const chrome = useChrome();
  const toResults = () => nav.go('search-results');

  return (
    <ScreenFrame statusBar="Dark" homeIndicator={false}>
      <ScrollView
        style={{ flex: 1 }}
        contentContainerStyle={{ paddingTop: chrome.top, paddingBottom: chrome.tabBar + 57 }}
        showsVerticalScrollIndicator={false}
      >
        <View style={styles.top}>
          <View style={styles.titleRow}>
            <Pressable accessibilityRole="button" accessibilityLabel="Back" hitSlop={10} onPress={() => nav.back()}>
              <Icon name="arrow-left" size={22} color={colors.iconPrimary} />
            </Pressable>
            <Text variant="titleLarge">All categories</Text>
          </View>
          <SearchBar type="Home" width="100%" onPress={toResults} />
        </View>

        <View style={[styles.block, { paddingTop: 24 }]}>
          <SectionHeader title="Shop by moment" subtitle="Start from the plan, we'll find the gear" onArrowPress={toResults} />
          <View style={styles.momentGrid}>
            {[MOMENTS.slice(0, 2), MOMENTS.slice(2)].map((row, i) => (
              <View key={i} style={styles.spread}>
                {row.map((m) => <MomentCard key={m} theme={m} width={171} onPress={toResults} />)}
              </View>
            ))}
          </View>
        </View>

        <View style={[styles.block, { paddingTop: 36 }]}>
          <SectionHeader title="Shop by category" subtitle="2,400+ re-verified listings in Bengaluru" onArrowPress={toResults} />
          {HUB_CATEGORY_GROUPS.map((g) => (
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

        <View style={[styles.block, { paddingTop: 36 }]}>
          <SectionHeader title="Collections near you" subtitle="Hand-picked bundles of real listings" onArrowPress={toResults} />
          {COLLECTIONS.map((row, i) => (
            <View key={i} style={styles.spread}>
              {row.map((c) => (
                <CollectionTile key={c.label} label={c.label} more={c.more} images={c.images} surface={c.surface} onPress={toResults} />
              ))}
            </View>
          ))}
        </View>
      </ScrollView>

      <View style={styles.tabBar}>
        <TabBar mode="Buying" active="explore" badges={{ bids: true }} showHomeIndicator={FAKE_CHROME} onTabPress={(id) => nav.goTab(id)} />
      </View>
    </ScreenFrame>
  );
}

const styles = StyleSheet.create({
  top: { paddingHorizontal: 24, paddingVertical: 8, gap: 16 },
  titleRow: { flexDirection: 'row', alignItems: 'center', gap: 16 },
  block: { paddingHorizontal: 24, gap: 14 },
  momentGrid: { gap: 12 },
  spread: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'flex-start' },
  tabBar: { position: 'absolute', left: 0, right: 0, bottom: 0 },
});
