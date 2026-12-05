import React from 'react';
import { Image, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import type { HomeIconName } from './icons';
import { homeImages } from './assets';
import { HomeIcon } from './primitives';
import { CATEGORY_TABS, F, H, t, type CategoryTab } from './tokens';

const TAB_ICON: Record<CategoryTab, HomeIconName> = {
  'For You': 'tabForYou', Gaming: 'tabGaming', Watches: 'tabWatches', Electronics: 'tabElectronics', Collectibles: 'tabCollectibles',
  Phones: 'tabPhones', Laptops: 'tabLaptops', Cameras: 'tabCameras', Audio: 'tabAudio', Sneakers: 'tabSneakers', Music: 'tabMusic',
};

const PROMOS = [
  { label: 'Top Deals', image: homeImages.promo.topDeals },
  { label: 'Deals', image: homeImages.promo.deals },
  { label: 'Coming soon', image: homeImages.promo.comingSoon },
] as const;

const FIGMA_STATUS = H.header.statusBar; // 47

/**
 * Home/Header (Figma 928:1162). Canvas colour follows the selected category tab (header/theme/*),
 * with a white fade on top. Positions mirror Figma (y measured from the 47px status bar).
 */
export function Header({
  top,
  category,
  onCategory,
}: {
  top: number;
  category: CategoryTab;
  onCategory: (c: CategoryTab) => void;
}) {
  const [promo, setPromo] = React.useState(0);
  const dy = top - FIGMA_STATUS;
  return (
    <View style={{ height: H.header.height + dy, backgroundColor: '#FFFFFF', overflow: 'hidden' }}>
      <View style={[styles.canvas, { height: H.header.canvas + dy, backgroundColor: H.header.theme[category] }]}>
        <LinearGradient
          colors={H.header.fade.colors}
          locations={H.header.fade.locations}
          style={StyleSheet.absoluteFill}
          pointerEvents="none"
        />
      </View>

      {/* Top bar · y47 */}
      <View style={[styles.topBar, { top }]}>
        <View>
          <HomeIcon name="logo" width={74} height={21.891} />
          <View style={styles.location}>
            <HomeIcon name="pin" size={16} />
            <Text style={styles.locationText}>Indiranagar, 560038</Text>
            <HomeIcon name="chevronDown" size={16} />
          </View>
        </View>
        <Pressable accessibilityRole="button" style={styles.signIn}>
          <Text style={styles.signInText}>Sign in</Text>
        </Pressable>
      </View>

      {/* Search · y115 */}
      <Pressable accessibilityRole="search" style={[styles.search, { top: 115 + dy }]}>
        <HomeIcon name="search" size={20} />
        <Text style={styles.searchText}>Search for iPhones</Text>
      </Pressable>

      {/* Promo row · y173 */}
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        style={[styles.promoRow, { top: 173 + dy }]}
        contentContainerStyle={styles.promoContent}
      >
        {PROMOS.map((p, i) => {
          const selected = i === promo;
          return (
            <Pressable key={p.label} onPress={() => setPromo(i)} style={[styles.pill, selected ? styles.pillSelected : styles.pillDefault]}>
              <Image source={p.image} style={styles.pillIcon} resizeMode="contain" />
              <Text style={[styles.pillText, { fontFamily: selected ? F.pjs.semibold : F.pjs.regular }]}>{p.label}</Text>
            </Pressable>
          );
        })}
      </ScrollView>

      {/* Category tab bar · y245 */}
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        style={[styles.tabBar, { top: 245 + dy }]}
        contentContainerStyle={styles.tabContent}
      >
        {CATEGORY_TABS.map((c) => {
          const selected = c === category;
          return (
            <Pressable
              key={c}
              accessibilityRole="tab"
              accessibilityState={{ selected }}
              onPress={() => onCategory(c)}
              style={[styles.tab, selected && styles.tabSelected]}
            >
              <HomeIcon name={TAB_ICON[c]} size={H.header.tab.icon} />
              <Text numberOfLines={1} style={[styles.tabText, { fontFamily: selected ? F.pjs.semibold : F.pjs.medium }]}>{c}</Text>
            </Pressable>
          );
        })}
      </ScrollView>
    </View>
  );
}

const { pill, tab } = H.header;

const styles = StyleSheet.create({
  canvas: { position: 'absolute', top: 0, left: 0, right: 0, overflow: 'hidden' },
  topBar: {
    position: 'absolute', left: 0, right: 0, height: H.header.topBar.height,
    paddingTop: H.header.topBar.paddingTop, paddingHorizontal: H.header.topBar.paddingX,
    flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between',
  },
  location: { flexDirection: 'row', alignItems: 'center', gap: 4, paddingTop: 6 },
  locationText: t(F.pjs.semibold, 14, H.header.fg, { lineHeight: 20 }),
  signIn: { height: H.header.signIn.height, paddingHorizontal: H.header.signIn.paddingX, borderRadius: 999, backgroundColor: H.header.signIn.bg, justifyContent: 'center' },
  signInText: t(F.pjs.semibold, 14, H.header.signIn.fg),
  search: {
    position: 'absolute', left: H.header.search.marginX, right: H.header.search.marginX, height: H.header.search.height,
    borderRadius: 999, backgroundColor: H.header.search.bg, flexDirection: 'row', alignItems: 'center', justifyContent: 'center',
    gap: H.header.search.gap, boxShadow: H.header.search.shadow,
  },
  searchText: t(F.pjs.semibold, 14, H.header.search.fg),
  promoRow: { position: 'absolute', left: 0, right: 0, height: 80 },
  promoContent: { gap: H.header.pillRow.gap, paddingHorizontal: H.header.pillRow.paddingX, paddingTop: H.header.pillRow.paddingTop, paddingBottom: H.header.pillRow.paddingBottom, alignItems: 'flex-start' },
  pill: { height: pill.height, flexDirection: 'row', alignItems: 'center', gap: pill.gap, paddingLeft: pill.paddingLeft, paddingRight: pill.paddingRight, borderRadius: 999 },
  pillSelected: { backgroundColor: pill.selectedBg, borderWidth: 1, borderColor: '#FFFFFF', boxShadow: pill.shadow },
  pillDefault: { backgroundColor: pill.defaultBg },
  pillIcon: { width: pill.icon, height: pill.icon },
  pillText: t(F.pjs.regular, 14, pill.fg, { lineHeight: 20 }),
  tabBar: { position: 'absolute', left: 0, right: 0, height: 89 },
  tabContent: { gap: H.header.tabRow.gap, paddingHorizontal: H.header.tabRow.paddingX, paddingTop: H.header.tabRow.paddingTop, paddingBottom: H.header.tabRow.paddingBottom, alignItems: 'flex-start' },
  tab: { width: tab.width, height: tab.height, paddingVertical: tab.paddingY, gap: tab.gap, alignItems: 'center', borderRadius: tab.radius },
  tabSelected: { backgroundColor: tab.selectedBg, boxShadow: tab.shadow },
  // Labels may run wider than the 72px tab ("Collectibles"), as in Figma — let them overflow centred.
  tabText: t(F.pjs.medium, 12, tab.fg, { lineHeight: 16, width: 84, textAlign: 'center' }),
});
