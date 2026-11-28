/**
 * Figma "Home header · round 2" (145:766) — option "2 · Airbnb raised pills", tint follows the
 * selected promo / category (frames 149:899, 149:968, 149:1041, 149:1114, 149:1192, 149:1269).
 *
 *   top bar    wordmark + location, "Sign in"
 *   search     white pill 60px with Elevation/2 Search
 *   promo tabs raised pills (Default) / pressed-in (Selected, plays a short 3D-icon bounce)
 *   categories chips (Selected = inverse fill)
 */
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Svg, { Path } from 'react-native-svg';
import { homeArt, type Art } from '../../components/homeArt';
import { Button, HomeSearch, Text } from '../../components';
import { Icon } from '../../icons/Icon';
import { lightColors, radius, shadow } from '../../theme';
import { useNav } from '../../app/nav';

export type PromoId = 'freebie' | 'deals' | 'bids';
export type HeaderCategory = 'For You' | 'Gaming' | 'Watches' | 'Electronics' | 'Collectibles';

type Tint = readonly [string, string, string];
const TINTS: Record<string, Tint> = {
  freebie: ['#ffe97f', '#fff1ac', '#fffae3'],
  deals: ['#fdb9df', '#fed1ea', '#fff0f8'],
  bids: ['#ff9486', '#ffb9b0', '#ffe7e4'],
  Gaming: ['#cbacf8', '#ddc9fa', '#f4edfd'],
  Watches: ['#6ce2b4', '#9fecce', '#dff9ee'],
  Electronics: ['#83cafe', '#aeddfe', '#e4f3ff'],
};

const PROMOS: { id: PromoId; label: string; img: number }[] = [
  { id: 'freebie', label: 'Freebie Fridays', img: require('../../../assets/home/promo-freebie.png') },
  { id: 'deals', label: 'Top Deals', img: require('../../../assets/home/promo-deals.png') },
  { id: 'bids', label: 'Top Bids', img: require('../../../assets/home/promo-bids.png') },
];
const CATEGORIES: { id: HeaderCategory; art: keyof typeof homeArt }[] = [
  { id: 'For You', art: 'catForYou' },
  { id: 'Gaming', art: 'catGaming' },
  { id: 'Watches', art: 'catWatches' },
  { id: 'Electronics', art: 'catElectronics' },
  { id: 'Collectibles', art: 'catCollectibles' },
];

function ArtSvg({ art, width, height, fill }: { art: Art; width: number; height: number; fill: string }) {
  return (
    <Svg width={width} height={height} viewBox={`0 0 ${art.w} ${art.h}`}>
      {art.paths.map((p, i) => (
        <Path key={i} d={p.d} fill={p.fixed ?? fill} fillRule={p.evenodd ? 'evenodd' : undefined} />
      ))}
    </Svg>
  );
}

function PromoTab({ label, img, selected, onPress }: { label: string; img: number; selected: boolean; onPress: () => void }) {
  const bounce = useRef(new Animated.Value(0)).current;
  const first = useRef(true);
  useEffect(() => {
    if (first.current) { first.current = false; return; }
    if (!selected) return;
    // short 3D-icon animation on select (Figma: "In the app the selected tab also plays a short 3D-icon animation")
    bounce.setValue(0);
    Animated.timing(bounce, { toValue: 1, duration: 520, easing: Easing.out(Easing.cubic), useNativeDriver: true }).start();
  }, [selected, bounce]);
  const scale = bounce.interpolate({ inputRange: [0, 0.35, 0.7, 1], outputRange: [1, 1.3, 0.94, 1] });
  const rotate = bounce.interpolate({ inputRange: [0, 0.35, 0.7, 1], outputRange: ['0deg', '-14deg', '6deg', '0deg'] });
  return (
    <Pressable
      accessibilityRole="tab"
      accessibilityState={{ selected }}
      onPress={onPress}
      style={[styles.tab, selected ? styles.tabSelected : [styles.tabDefault, shadow('card')]]}
    >
      {selected && <LinearGradient pointerEvents="none" colors={['rgba(0,0,0,0.12)', 'rgba(0,0,0,0)']} style={[StyleSheet.absoluteFill, { borderRadius: 999 }]} />}
      <Animated.View style={{ width: 28, height: 28, transform: [{ scale }, { rotate }] }}>
        <Image source={img} resizeMode="contain" style={{ width: 28, height: 28 }} />
      </Animated.View>
      <Text variant={selected ? 'bodyMediumStrong' : 'bodyMedium'} style={{ color: lightColors.textPrimary }}>{label}</Text>
    </Pressable>
  );
}

export function HomeHeader({ top }: { top: number }) {
  const nav = useNav();
  const [promo, setPromo] = useState<PromoId>('freebie');
  const [category, setCategory] = useState<HeaderCategory>('For You');
  const tint = TINTS[category] ?? TINTS[promo];

  return (
    <LinearGradient colors={[...tint]} locations={[0, 0.45, 1]} style={[styles.header, { paddingTop: top }]}>
      {/* top bar */}
      <View style={styles.topBar}>
        <View style={{ gap: 6 }}>
          <ArtSvg art={homeArt.wordmark} width={72} height={21.28} fill={lightColors.textPrimary} />
          <View style={styles.location}>
            <ArtSvg art={homeArt.pinSolid} width={16} height={16} fill={lightColors.textPrimary} />
            <Text variant="bodyMediumStrong" style={{ color: lightColors.textPrimary }}>Indiranagar, 560038</Text>
            <Icon name="chevron-down" size={16} color={lightColors.iconPrimary} />
          </View>
        </View>
        <Button label="Sign in" variant="Dark" size="Small" onPress={() => nav.go('login-c')} />
      </View>

      {/* search */}
      <View style={styles.searchWrap}>
        <HomeSearch
          placeholder="Search for iPhones"
          onPress={() => nav.go('search-results')}
          style={{ flex: 1, width: undefined, height: 60, justifyContent: 'center' }}
        />
      </View>

      {/* promo tabs */}
      <View style={styles.promoRow}>
        {PROMOS.map((p) => (
          <PromoTab
            key={p.id}
            label={p.label}
            img={p.img}
            selected={promo === p.id}
            onPress={() => { setPromo(p.id); setCategory('For You'); }}
          />
        ))}
      </View>

      {/* categories */}
      <ScrollView horizontal showsHorizontalScrollIndicator={false} style={{ overflow: 'visible' }} contentContainerStyle={styles.catRow}>
        {CATEGORIES.map((c) => {
          const on = category === c.id;
          const art = homeArt[c.art];
          return (
            <Pressable
              key={c.id}
              accessibilityRole="button"
              accessibilityState={{ selected: on }}
              onPress={() => setCategory(c.id)}
              style={[styles.chip, on ? { backgroundColor: lightColors.bgInverse } : styles.chipOff]}
            >
              <ArtSvg art={art} width={18} height={18} fill={on ? '#FFFFFF' : lightColors.iconPrimary} />
              <Text variant="labelChip" style={{ color: on ? lightColors.textInverse : lightColors.textPrimary }}>{c.id}</Text>
            </Pressable>
          );
        })}
      </ScrollView>
    </LinearGradient>
  );
}

const styles = StyleSheet.create({
  header: { borderBottomLeftRadius: 24, borderBottomRightRadius: 24, overflow: 'hidden' },
  topBar: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingTop: 2, paddingHorizontal: 16 },
  location: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  searchWrap: { paddingTop: 16, paddingHorizontal: 16, flexDirection: 'row' },
  promoRow: { flexDirection: 'row', gap: 10, paddingTop: 16, paddingBottom: 4, paddingHorizontal: 16 },
  tab: { height: 42, flexDirection: 'row', alignItems: 'center', gap: 6, paddingLeft: 8, paddingRight: 16, borderRadius: 999 },
  tabDefault: { backgroundColor: 'rgba(255,255,255,0.86)' },
  tabSelected: { backgroundColor: 'rgba(0,0,0,0.07)', overflow: 'hidden' },
  catRow: { flexDirection: 'row', gap: 8, paddingTop: 12, paddingBottom: 16, paddingHorizontal: 16 },
  chip: { height: 36, flexDirection: 'row', alignItems: 'center', gap: 6, paddingLeft: 10, paddingRight: 14, borderRadius: radius.full },
  chipOff: { backgroundColor: 'rgba(255,255,255,0.88)', borderWidth: 1, borderColor: 'rgba(0,0,0,0.08)' },
});
