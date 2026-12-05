import React from 'react';
import { Animated, Easing, Platform, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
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
const WEB = Platform.OS === 'web';
const NATIVE = !WEB;
const TAB_STEP = H.header.tab.width + H.header.tabRow.gap; // 78
const SEARCH_TERMS = ['iPhones', 'PS5 controller', 'Apple Watch', 'film cameras', 'AirPods Pro'];

// ---------- micro-animation vocabulary (subtle: ≤ ~3px / ~10°) ----------
type Cue = 'hop' | 'dance' | 'wobble' | 'pop' | 'bounce' | 'tilt' | 'flash' | 'sway' | 'tap' | 'step' | 'beat';
const TAB_CUE: Record<CategoryTab, Cue> = {
  'For You': 'hop', Gaming: 'dance', Watches: 'wobble', Electronics: 'pop', Collectibles: 'bounce',
  Phones: 'tilt', Laptops: 'pop', Cameras: 'flash', Audio: 'beat', Sneakers: 'step', Music: 'sway',
};
const CUE_ORIGIN: Record<Cue, string> = {
  hop: '50% 100%', dance: '50% 70%', wobble: '50% 10%', pop: '50% 60%', bounce: '50% 100%', tilt: '50% 90%',
  flash: '50% 50%', sway: '30% 90%', tap: '70% 75%', step: '20% 100%', beat: '50% 50%',
};
function cueTransform(c: Cue, v: Animated.Value): any[] {
  const k = (i: number[], o: (number | string)[]) => v.interpolate({ inputRange: i, outputRange: o as any });
  switch (c) {
    case 'hop': return [{ translateY: k([0, 0.35, 0.7, 1], [0, -3, 0.4, 0]) }, { scale: k([0, 0.35, 0.7, 1], [1, 1.07, 0.98, 1]) }];
    case 'dance': return [{ rotate: k([0, 0.2, 0.4, 0.6, 0.8, 1], ['0deg', '-10deg', '9deg', '-5deg', '2deg', '0deg']) }, { translateY: k([0, 0.2, 0.4, 0.6, 1], [0, -1.5, 0, -1, 0]) }];
    case 'wobble': return [{ rotate: k([0, 0.22, 0.46, 0.7, 0.88, 1], ['0deg', '11deg', '-8deg', '4deg', '-1.5deg', '0deg']) }];
    case 'pop': return [{ scale: k([0, 0.3, 0.62, 1], [1, 1.12, 0.97, 1]) }];
    case 'bounce': return [{ translateY: k([0, 0.25, 0.5, 0.72, 1], [0, -3.5, 0, -1.2, 0]) }, { scaleY: k([0, 0.25, 0.5, 0.58, 0.75, 1], [1, 1.04, 0.92, 0.98, 1.01, 1]) }];
    case 'tilt': return [{ rotate: k([0, 0.3, 0.6, 1], ['0deg', '-12deg', '4deg', '0deg']) }];
    case 'flash': return [{ scale: k([0, 0.15, 0.3, 1], [1, 0.9, 1.1, 1]) }];
    case 'beat': return [{ scale: k([0, 0.18, 0.32, 0.5, 0.7, 1], [1, 1.1, 1, 1.07, 1, 1]) }];
    case 'step': return [{ rotate: k([0, 0.3, 0.6, 1], ['0deg', '-10deg', '3deg', '0deg']) }, { translateX: k([0, 0.3, 0.6, 1], [0, 1.5, -0.5, 0]) }];
    case 'sway': return [{ rotate: k([0, 0.25, 0.5, 0.75, 1], ['0deg', '8deg', '-6deg', '3deg', '0deg']) }];
    case 'tap': return [{ rotate: k([0, 0.4, 0.55, 0.72, 1], ['0deg', '-22deg', '9deg', '-2deg', '0deg']) }];
  }
}
function useCue(selected: boolean, ms = 600) {
  const v = React.useRef(new Animated.Value(1)).current;
  const first = React.useRef(true);
  React.useEffect(() => {
    if (selected && !first.current) {
      v.setValue(0);
      Animated.timing(v, { toValue: 1, duration: ms, easing: Easing.bezier(0.33, 0, 0.2, 1), useNativeDriver: NATIVE }).start();
    }
    first.current = false;
  }, [selected]);
  return v;
}
function usePress(to = 0.95) {
  const s = React.useRef(new Animated.Value(1)).current;
  return {
    scale: s,
    onPressIn: () => Animated.spring(s, { toValue: to, useNativeDriver: NATIVE, speed: 40, bounciness: 0 }).start(),
    onPressOut: () => Animated.spring(s, { toValue: 1, useNativeDriver: NATIVE, speed: 16, bounciness: 7 }).start(),
  };
}

/** Header canvas colour: 250 ms ease-out cross-fade to the selected category's theme (Figma spec). */
function useThemeColor(target: string) {
  const [pair, setPair] = React.useState<[string, string]>([target, target]);
  const p = React.useRef(new Animated.Value(1)).current;
  const cur = React.useRef(target);
  React.useEffect(() => {
    if (target === cur.current) return;
    setPair([cur.current, target]);
    cur.current = target;
    p.setValue(0);
    Animated.timing(p, { toValue: 1, duration: 250, easing: Easing.out(Easing.quad), useNativeDriver: false }).start();
  }, [target]);
  return p.interpolate({ inputRange: [0, 1], outputRange: pair });
}

/** Search placeholder: trending terms roll up every few seconds (First Club style). */
function RollingSearch() {
  const [i, setI] = React.useState(0);
  const v = React.useRef(new Animated.Value(0)).current;
  React.useEffect(() => {
    const id = setInterval(() => {
      Animated.timing(v, { toValue: 1, duration: 320, easing: Easing.inOut(Easing.cubic), useNativeDriver: NATIVE }).start(() => {
        setI((x) => (x + 1) % SEARCH_TERMS.length);
        v.setValue(0);
      });
    }, 2800);
    return () => clearInterval(id);
  }, []);
  const next = (i + 1) % SEARCH_TERMS.length;
  const lineH = 20;
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center' }}>
      <Text style={styles.searchText}>Search for </Text>
      <View style={{ height: lineH, overflow: 'hidden' }}>
        <Animated.View style={{ transform: [{ translateY: v.interpolate({ inputRange: [0, 1], outputRange: [0, -lineH] }) }] }}>
          <Text style={[styles.searchText, { lineHeight: lineH }]}>{SEARCH_TERMS[i]}</Text>
          <Text style={[styles.searchText, { lineHeight: lineH }]}>{SEARCH_TERMS[next]}</Text>
        </Animated.View>
      </View>
    </View>
  );
}

const PROMO_CUE: Cue[] = ['wobble', 'flash', 'bounce']; // tag swings · bolt flickers · calendar hops

function PromoPill({ p, i, selected, onPress }: { p: (typeof PROMOS)[number]; i: number; selected: boolean; onPress: () => void }) {
  const press = usePress(0.95);
  const cue = useCue(selected, 620);
  const c = PROMO_CUE[i];
  return (
    <Animated.View style={{ transform: [{ scale: press.scale }] }}>
      <Pressable accessibilityRole="tab" accessibilityLabel={p.label} accessibilityState={{ selected }} onPress={onPress} onPressIn={press.onPressIn} onPressOut={press.onPressOut}
        style={[styles.pill, selected ? styles.pillSelected : styles.pillDefault, WEB && ({ transitionProperty: 'background-color, box-shadow, border-color', transitionDuration: '220ms', transitionTimingFunction: 'ease-out' } as any)]}>
        <Animated.Image source={p.image} style={[styles.pillIcon, { transformOrigin: CUE_ORIGIN[c] } as any, { transform: cueTransform(c, cue) }]} resizeMode="contain" />
        <Text style={[styles.pillText, { fontFamily: selected ? F.pjs.semibold : F.pjs.regular }]}>{p.label}</Text>
      </Pressable>
    </Animated.View>
  );
}

function CategoryTabItem({ c, selected, onPress }: { c: CategoryTab; selected: boolean; onPress: () => void }) {
  const press = usePress(0.93);
  const cue = useCue(selected, 640);
  const k = TAB_CUE[c];
  return (
    <Animated.View style={{ transform: [{ scale: press.scale }] }}>
      <Pressable accessibilityRole="tab" accessibilityState={{ selected }} accessibilityLabel={c} onPress={onPress} onPressIn={press.onPressIn} onPressOut={press.onPressOut} style={styles.tab}>
        <Animated.View style={[{ transformOrigin: CUE_ORIGIN[k] } as any, { transform: cueTransform(k, cue) }]}>
          <HomeIcon name={TAB_ICON[c]} size={H.header.tab.icon} />
        </Animated.View>
        <Text numberOfLines={1} style={[styles.tabText, { fontFamily: selected ? F.pjs.semibold : F.pjs.medium }]}>{c}</Text>
      </Pressable>
    </Animated.View>
  );
}

/**
 * Home/Header (Figma 928:1162). Canvas colour follows the selected category tab (header/theme/*),
 * with a white fade on top. Positions mirror Figma (y measured from the 47px status bar).
 * Motion: canvas colour cross-fade (250 ms), the white selection tile glides between tabs,
 * the picked icon plays a small cue, the tab bar auto-scrolls, and the search term rolls.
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
  const idx = CATEGORY_TABS.indexOf(category);
  const bg = useThemeColor(H.header.theme[category]);

  // the white tile slides to the selected tab (springy, slight stretch while moving)
  const tile = React.useRef(new Animated.Value(idx)).current;
  const stretch = React.useRef(new Animated.Value(0)).current;
  const tabsRef = React.useRef<any>(null);
  const scrollX = React.useRef(0);
  React.useEffect(() => {
    Animated.parallel([
      Animated.spring(tile, { toValue: idx, useNativeDriver: NATIVE, speed: 14, bounciness: 6 }),
      Animated.sequence([
        Animated.timing(stretch, { toValue: 1, duration: 110, easing: Easing.out(Easing.quad), useNativeDriver: NATIVE }),
        Animated.spring(stretch, { toValue: 0, useNativeDriver: NATIVE, speed: 12, bounciness: 8 }),
      ]),
    ]).start();
    // auto-scroll so the selected tab (and a peek of its neighbour) stays fully visible
    const x = H.header.tabRow.paddingX + idx * TAB_STEP;
    const view = 402;
    if (x - TAB_STEP < scrollX.current) tabsRef.current?.scrollTo({ x: Math.max(0, x - TAB_STEP), animated: true });
    else if (x + H.header.tab.width + TAB_STEP > scrollX.current + view) tabsRef.current?.scrollTo({ x: x + H.header.tab.width + TAB_STEP - view, animated: true });
  }, [idx]);

  return (
    <View style={{ height: H.header.height + dy, backgroundColor: '#FFFFFF', overflow: 'hidden' }}>
      <Animated.View style={[styles.canvas, { height: H.header.canvas + dy, backgroundColor: bg }]}>
        <LinearGradient
          colors={H.header.fade.colors}
          locations={H.header.fade.locations}
          style={StyleSheet.absoluteFill}
          pointerEvents="none"
        />
      </Animated.View>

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
        <Pressable accessibilityRole="button" style={({ pressed }) => [styles.signIn, pressed && { transform: [{ scale: 0.96 }] }]}>
          <Text style={styles.signInText}>Sign in</Text>
        </Pressable>
      </View>

      {/* Search · y115 */}
      <Pressable accessibilityRole="search" style={({ pressed }) => [styles.search, { top: 115 + dy }, pressed && { transform: [{ scale: 0.985 }] }]}>
        <HomeIcon name="search" size={20} />
        <RollingSearch />
      </Pressable>

      {/* Promo row · y173 */}
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        style={[styles.promoRow, { top: 173 + dy }]}
        contentContainerStyle={styles.promoContent}
      >
        {PROMOS.map((p, i) => <PromoPill key={p.label} p={p} i={i} selected={i === promo} onPress={() => setPromo(i)} />)}
      </ScrollView>

      {/* Category tab bar · y245 */}
      <ScrollView
        ref={tabsRef}
        horizontal
        showsHorizontalScrollIndicator={false}
        onScroll={(e) => { scrollX.current = e.nativeEvent.contentOffset.x; }}
        scrollEventThrottle={16}
        style={[styles.tabBar, { top: 245 + dy }]}
        contentContainerStyle={styles.tabContent}
      >
        <Animated.View
          pointerEvents="none"
          style={[styles.tile, {
            transform: [
              { translateX: tile.interpolate({ inputRange: [0, CATEGORY_TABS.length - 1], outputRange: [0, (CATEGORY_TABS.length - 1) * TAB_STEP] }) },
              { scaleX: stretch.interpolate({ inputRange: [0, 1], outputRange: [1, 1.08] }) },
              { scaleY: stretch.interpolate({ inputRange: [0, 1], outputRange: [1, 0.96] }) },
            ],
          }]}
        />
        {CATEGORY_TABS.map((c) => <CategoryTabItem key={c} c={c} selected={c === category} onPress={() => onCategory(c)} />)}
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
  tile: { position: 'absolute', left: H.header.tabRow.paddingX, top: H.header.tabRow.paddingTop, width: tab.width, height: tab.height, borderRadius: tab.radius, backgroundColor: tab.selectedBg, boxShadow: tab.shadow },
  // Labels may run wider than the 72px tab ("Collectibles"), as in Figma — let them overflow centred.
  tabText: t(F.pjs.medium, 12, tab.fg, { lineHeight: 16, width: 84, textAlign: 'center' }),
});
