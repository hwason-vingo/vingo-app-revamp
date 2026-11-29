// Home header, Airbnb direction (Figma: Home page → "Home header · round 2" → 2 · Airbnb raised pills).
// Raised pills; the selected pill is pressed into the surface and its 3D icon plays a subtle cue
// (flame glows, tag wobbles, gavel taps). The bar takes the brand tint of the selected promo / category.
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Platform, Pressable, ScrollView, StyleSheet, Text, useWindowDimensions, View, ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { router } from 'expo-router';
import { Icon } from './Icon';
import { VingoLogo } from './VingoLogo';
import { useTopInset } from './chrome';
import { IMG, ImgKey } from '../data/images';
import { F } from '../theme/tokens';

const WEB = Platform.OS === 'web';
const NATIVE = !WEB;
const INK = '#1a1a1a';

// Brand tints (Figma primitives brand/*/200) — the bar fades from the tint to near-white.
export const TINTS = {
  yellow: '#ffe97f',
  pink: '#fdb9df',
  red: '#ff9486',
  purple: '#cbacf8',
  green: '#6ce2b4',
  blue: '#83cafe',
} as const;
type Tint = keyof typeof TINTS;

export type Promo = { key: string; label: string; img: ImgKey; motion: 'glow' | 'wobble' | 'tap'; tint: Tint };
export const PROMOS: Promo[] = [
  { key: 'deals', label: 'Top Deals', img: 'promo-deals', motion: 'wobble', tint: 'pink' },
  { key: 'freebie', label: 'Freebie Fridays', img: 'promo-freebie', motion: 'glow', tint: 'yellow' },
  { key: 'bids', label: 'Top Bids', img: 'promo-bids', motion: 'tap', tint: 'red' },
];
export const HEADER_CATS: { key: string; label: string; icon: string; tint?: Tint }[] = [
  { key: 'foryou', label: 'For You', icon: 'solid-foryou' },
  { key: 'gaming', label: 'Gaming', icon: 'solid-gaming', tint: 'purple' },
  { key: 'watches', label: 'Watches', icon: 'solid-watches', tint: 'green' },
  { key: 'electronics', label: 'Electronics', icon: 'solid-electronics', tint: 'blue' },
  { key: 'collectibles', label: 'Collectibles', icon: 'solid-collectibles', tint: 'yellow' },
];

/** Cross-fades the bar colour whenever the target tint changes. */
function useTint(target: string) {
  const [pair, setPair] = useState<[string, string]>([target, target]);
  const p = useRef(new Animated.Value(1)).current;
  const current = useRef(target);
  useEffect(() => {
    if (target === current.current) return;
    setPair([current.current, target]);
    current.current = target;
    p.setValue(0);
    Animated.timing(p, { toValue: 1, duration: 520, easing: Easing.inOut(Easing.cubic), useNativeDriver: false }).start();
  }, [target]);
  return p.interpolate({ inputRange: [0, 1], outputRange: pair });
}

export function AirbnbHeader({ promo, onPromo, cat, onCat }: { promo: number; onPromo: (i: number) => void; cat: number; onCat: (i: number) => void }) {
  const top = useTopInset();
  const tint = TINTS[HEADER_CATS[cat].tint ?? PROMOS[promo].tint];
  const bg = useTint(tint);

  // Top Deals = compact pills + categories. Freebie Fridays / Top Bids = big-icon tabs, categories fold away.
  const expanded = promo !== 0;
  const x = useRef(new Animated.Value(expanded ? 1 : 0)).current;
  useEffect(() => {
    Animated.timing(x, { toValue: expanded ? 1 : 0, duration: 460, easing: Easing.bezier(0.2, 0.8, 0.2, 1), useNativeDriver: false }).start();
    if (expanded) promoRef.current?.scrollTo({ x: 0, animated: true });
  }, [expanded]);
  const win = useWindowDimensions();
  const rowW = Math.min(win.width, 430) - 32;
  const [labelW, setLabelW] = useState<number[]>([]);
  const [catStyle, setCatStyle] = useState<'small' | 'stacked'>(() => (WEB && typeof window !== 'undefined' && /cats=stacked/.test(window.location.search) ? 'stacked' : 'small'));
  const promoRef = useRef<any>(null);

  return (
    <Animated.View style={[s.bar, { backgroundColor: bg }]}>
      {/* the tint is strongest under the status bar and melts toward white at the feed */}
      {/* tint is strongest under the status bar and dissolves into the white page below the last row (no hard edge) */}
      <LinearGradient pointerEvents="none" colors={['rgba(255,255,255,0)', 'rgba(255,255,255,0.3)', 'rgba(255,255,255,0.55)', 'rgba(255,255,255,0.86)', '#ffffff']} locations={[0, 0.45, 0.7, 0.88, 1]} style={StyleSheet.absoluteFill} />
      <View style={{ paddingTop: top }}>
        <View style={s.topBar}>
          <View style={{ gap: 6 }}>
            <Pressable onPress={() => setCatStyle((v) => (v === 'small' ? 'stacked' : 'small'))} accessibilityLabel="vingo" hitSlop={6}><VingoLogo width={74} color={INK} /></Pressable>
            <Pressable style={s.loc} hitSlop={6}>
              <Icon name="solid-pin" size={16} color={INK} />
              <Text style={s.locText}>Indiranagar, 560038</Text>
              <Icon name="chevron-down" size={16} color={INK} />
            </Pressable>
          </View>
          <Pressable onPress={() => router.push('/onboarding/login')} style={({ pressed }) => [s.signIn, pressed && { opacity: 0.85 }]}>
            <Text style={s.signInText}>Sign in</Text>
          </Pressable>
        </View>

        <View style={{ paddingHorizontal: 16, paddingTop: 16 }}>
          <Pressable accessibilityRole="search" onPress={() => router.push('/search')} style={[s.search, raisedShadow(true)]}>
            <Icon name="search" size={20} color={INK} />
            <Text style={s.searchText}>Search for iPhones</Text>
          </Pressable>
        </View>

        {/* hidden measurers: natural label widths for the compact pills */}
        <View style={{ position: 'absolute', opacity: 0, flexDirection: 'row' }} pointerEvents="none">
          {PROMOS.map((p, i) => (
            <Text key={p.key} style={[s.pillText, { fontFamily: F.semibold }]} onLayout={(e) => { const w = e.nativeEvent.layout.width; setLabelW((prev) => { const n = [...prev]; n[i] = w; return n; }); }}>{p.label}</Text>
          ))}
        </View>

        <ScrollView ref={promoRef} horizontal scrollEnabled={!expanded} showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 16, paddingTop: 16, paddingBottom: 22 }} style={{ marginBottom: -16 }}>
          {labelW.length === PROMOS.length
            ? PROMOS.map((p, i) => <PromoItem key={p.key} promo={p} index={i} selected={i === promo} x={x} labelW={labelW[i]} expandedW={rowW / PROMOS.length} onPress={() => onPromo(i)} />)
            : null}
        </ScrollView>
        <Animated.View pointerEvents="none" style={{ height: 1, marginTop: -8, marginBottom: 7, zIndex: -1, backgroundColor: 'rgba(0,0,0,0.08)', opacity: x }} />

        {/* categories only belong to Freebie Fridays: fold away for Top Deals / Top Bids */}
        <Animated.View pointerEvents={expanded ? 'none' : 'auto'} style={{ height: x.interpolate({ inputRange: [0, 1], outputRange: [catStyle === 'stacked' ? 98 : 64, 14] }), opacity: x.interpolate({ inputRange: [0, 0.5, 1], outputRange: [1, 0, 0] }), overflow: 'hidden' }}>
          {catStyle === 'stacked' ? (
            <View style={{ flexDirection: 'row', justifyContent: 'space-between', paddingHorizontal: 10, paddingTop: 14, paddingBottom: 16 }}>
              {HEADER_CATS.map((c, i) => <CatTile key={c.key} label={c.label} icon={c.icon} selected={i === cat} onPress={() => onCat(i)} />)}
            </View>
          ) : (
            <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 16, paddingTop: 14, paddingBottom: 20, gap: 6 }}>
              {HEADER_CATS.map((c, i) => <CatChip key={c.key} label={c.label} icon={c.icon} selected={i === cat} onPress={() => onCat(i)} />)}
            </ScrollView>
          )}
        </Animated.View>
        <View style={{ height: 28 }} />
      </View>
    </Animated.View>
  );
}

// ---------- raised / pressed surfaces (translucent so they pick up the bar tint) ----------
function raisedShadow(strong = false): ViewStyle {
  if (WEB) return { boxShadow: strong ? '0 2px 6px rgba(0,0,0,0.05), 0 6px 20px rgba(0,0,0,0.08)' : 'inset 0 1.5px 1px rgba(255,255,255,0.9), 0 1px 2px rgba(0,0,0,0.05), 0 3px 8px rgba(0,0,0,0.08)' } as ViewStyle;
  return { shadowColor: '#000', shadowOpacity: strong ? 0.1 : 0.08, shadowRadius: strong ? 12 : 6, shadowOffset: { width: 0, height: strong ? 6 : 3 }, elevation: strong ? 5 : 3 };
}
function pressedShadow(): ViewStyle {
  if (WEB) return { boxShadow: 'inset 0 2px 5px rgba(0,0,0,0.14), inset 0 -1px 2px rgba(0,0,0,0.04), 0 1px 0 rgba(255,255,255,0.7)' } as ViewStyle;
  return { shadowOpacity: 0, elevation: 0, borderWidth: 1, borderColor: 'rgba(0,0,0,0.06)' };
}
// Selected promo: embossed — lifted plate with a white inner highlight along the top edge.
function embossed(): ViewStyle {
  if (WEB) return { boxShadow: 'inset 0 2px 0 rgba(255,255,255,1), inset 0 -2px 4px rgba(0,0,0,0.06), 0 1px 1px rgba(0,0,0,0.07), 0 6px 14px rgba(0,0,0,0.12)' } as ViewStyle;
  return { shadowColor: '#000', shadowOpacity: 0.14, shadowRadius: 8, shadowOffset: { width: 0, height: 5 }, elevation: 5, borderTopWidth: 1.5, borderTopColor: '#ffffff' };
}
// Selected category: debossed — sunk into the bar with a dark inner shadow and a light lip below.
function debossed(): ViewStyle {
  if (WEB) return { boxShadow: 'inset 0 2px 4px rgba(0,0,0,0.22), inset 0 1px 1px rgba(0,0,0,0.12), 0 1px 0 rgba(255,255,255,0.8)' } as ViewStyle;
  return { borderTopWidth: 2, borderTopColor: 'rgba(0,0,0,0.18)', borderBottomColor: 'rgba(255,255,255,0.8)' };
}
const webTransition = WEB ? ({ transitionProperty: 'box-shadow, background-color', transitionDuration: '260ms', transitionTimingFunction: 'cubic-bezier(.2,.8,.2,1)' } as ViewStyle) : {};

function PromoItem({ promo, index, selected, x, labelW, expandedW, onPress }: { promo: Promo; index: number; selected: boolean; x: Animated.Value; labelW: number; expandedW: number; onPress: () => void }) {
  const press = useRef(new Animated.Value(1)).current;
  const t = useRef(new Animated.Value(0)).current; // one-shot cue
  const glow = useRef(new Animated.Value(selected ? 1 : 0)).current; // flame glow while selected
  const first = useRef(true);

  useEffect(() => {
    if (promo.motion === 'glow') {
      glow.stopAnimation();
      if (selected) {
        Animated.timing(glow, { toValue: 1, duration: 320, useNativeDriver: NATIVE }).start(() =>
          Animated.loop(Animated.sequence([
            Animated.timing(glow, { toValue: 0.55, duration: 900, easing: Easing.inOut(Easing.sin), useNativeDriver: NATIVE }),
            Animated.timing(glow, { toValue: 1, duration: 900, easing: Easing.inOut(Easing.sin), useNativeDriver: NATIVE }),
          ])).start());
      } else Animated.timing(glow, { toValue: 0, duration: 220, useNativeDriver: NATIVE }).start();
    }
    if (selected && !first.current) {
      t.setValue(0);
      Animated.sequence([Animated.delay(220), Animated.timing(t, { toValue: 1, duration: promo.motion === 'tap' ? 520 : 700, easing: Easing.out(Easing.quad), useNativeDriver: NATIVE })]).start();
    }
    first.current = false;
  }, [selected]);

  const cue =
    promo.motion === 'glow'
      ? [{ scale: glow.interpolate({ inputRange: [0, 1], outputRange: [1, 1.04] }) }]
      : promo.motion === 'wobble'
      ? [{ rotate: t.interpolate({ inputRange: [0, 0.18, 0.4, 0.62, 0.82, 1], outputRange: ['0deg', '-10deg', '7deg', '-4deg', '1.5deg', '0deg'] }) }]
      : [
          { rotate: t.interpolate({ inputRange: [0, 0.4, 0.55, 0.72, 1], outputRange: ['0deg', '-20deg', '8deg', '-2deg', '0deg'] }) },
          { translateY: t.interpolate({ inputRange: [0, 0.5, 0.56, 0.7, 1], outputRange: [0, 0, 1.2, 0, 0] }) },
        ];
  const origin = promo.motion === 'wobble' ? '50% 12%' : promo.motion === 'tap' ? '70% 75%' : '50% 60%';

  // geometry: compact pill (icon left of label) → tall tab (big icon over label)
  const compactW = 8 + 28 + 6 + labelW + 16;
  const r = (a: number, b: number) => x.interpolate({ inputRange: [0, 1], outputRange: [a, b] });
  const iconSize = r(28, 52);
  const lw = labelW;
  return (
    <Animated.View style={{ width: r(compactW, expandedW), height: r(42, 86), marginRight: index < PROMOS.length - 1 ? r(10, 0) : 0, transform: [{ scale: press }] }}>
      <Pressable
        accessibilityRole="tab"
        accessibilityState={{ selected }}
        accessibilityLabel={promo.label}
        onPress={onPress}
        onPressIn={() => Animated.spring(press, { toValue: 0.96, useNativeDriver: false, speed: 40, bounciness: 0 }).start()}
        onPressOut={() => Animated.spring(press, { toValue: 1, useNativeDriver: false, speed: 16, bounciness: 6 }).start()}
        style={StyleSheet.absoluteFill}
      >
        {/* pill surface (compact only): flat when idle, embossed when selected */}
        <Animated.View
          pointerEvents="none"
          style={[StyleSheet.absoluteFill, s.pillSurface, selected ? [{ backgroundColor: 'rgba(255,255,255,0.97)', borderColor: 'rgba(255,255,255,1)' }, embossed()] : null, webTransition, { opacity: r(1, 0) }]}
        />
        {/* icon */}
        <Animated.View style={{ position: 'absolute', width: iconSize, height: iconSize, left: r(8, (expandedW - 52) / 2), top: r(7, 2), alignItems: 'center', justifyContent: 'center' }}>
          {promo.motion === 'glow' ? <Animated.View pointerEvents="none" style={[s.glow, { width: iconSize, height: iconSize, opacity: glow }]} /> : null}
          <Animated.Image source={IMG[promo.img]} resizeMode="contain" style={[{ width: iconSize, height: iconSize, transformOrigin: origin } as any, { transform: cue }]} />
        </Animated.View>
        {/* label */}
        <Animated.Text
          numberOfLines={1}
          style={[s.pillText, { position: 'absolute', width: lw + 4, left: r(42, (expandedW - lw) / 2), top: r(11, 60) }, selected ? { fontFamily: F.semibold, color: INK } : { color: INK }]}
        >
          {promo.label}
        </Animated.Text>
        {/* underline (expanded only) */}
        <Animated.View pointerEvents="none" style={{ position: 'absolute', bottom: 0, height: 2, borderRadius: 1, backgroundColor: INK, width: lw, left: (expandedW - lw) / 2, opacity: selected ? x : 0 }} />
      </Pressable>
    </Animated.View>
  );
}

// Subtle one-shot cue for the selected category icon — stays within a few px of its place.
type CatMotion = 'hop' | 'dance' | 'wobble' | 'pop' | 'bounce';
const CAT_MOTION: Record<string, CatMotion> = {
  'solid-foryou': 'hop',
  'solid-gaming': 'dance',
  'solid-watches': 'wobble',
  'solid-electronics': 'pop',
  'solid-collectibles': 'bounce',
};
function catTransform(m: CatMotion, t: Animated.Value) {
  const k = (input: number[], output: (number | string)[]) => t.interpolate({ inputRange: input, outputRange: output as any });
  switch (m) {
    case 'hop':
      return [{ translateY: k([0, 0.35, 0.7, 1], [0, -2.5, 0.4, 0]) }, { scale: k([0, 0.35, 0.7, 1], [1, 1.06, 0.98, 1]) }];
    case 'dance':
      return [
        { rotate: k([0, 0.2, 0.4, 0.6, 0.8, 1], ['0deg', '-9deg', '8deg', '-5deg', '2deg', '0deg']) },
        { translateY: k([0, 0.2, 0.4, 0.6, 0.8, 1], [0, -1.5, 0, -1, 0, 0]) },
      ];
    case 'wobble':
      return [{ rotate: k([0, 0.22, 0.46, 0.7, 0.88, 1], ['0deg', '10deg', '-7deg', '4deg', '-1.5deg', '0deg']) }];
    case 'pop':
      return [{ scale: k([0, 0.3, 0.62, 1], [1, 1.1, 0.97, 1]) }, { rotate: k([0, 0.3, 0.62, 1], ['0deg', '-4deg', '1deg', '0deg']) }];
    case 'bounce':
      return [
        { translateY: k([0, 0.25, 0.5, 0.72, 1], [0, -3, 0, -1.2, 0]) },
        { scaleY: k([0, 0.25, 0.5, 0.56, 0.72, 1], [1, 1.03, 0.94, 0.98, 1.01, 1]) },
      ];
  }
}
const CAT_ORIGIN: Record<CatMotion, string> = { hop: '50% 100%', dance: '50% 70%', wobble: '50% 8%', pop: '50% 60%', bounce: '50% 100%' };

function CatChip({ label, icon, selected, onPress }: { label: string; icon: string; selected: boolean; onPress: () => void }) {
  const press = useRef(new Animated.Value(1)).current;
  const t = useRef(new Animated.Value(1)).current;
  const first = useRef(true);
  const motion = CAT_MOTION[icon] ?? 'hop';
  useEffect(() => {
    if (selected && !first.current) {
      t.setValue(0);
      Animated.timing(t, { toValue: 1, duration: motion === 'dance' || motion === 'wobble' ? 720 : 560, easing: Easing.bezier(0.33, 0, 0.2, 1), useNativeDriver: NATIVE }).start();
    }
    first.current = false;
  }, [selected]);
  return (
    <Animated.View style={{ transform: [{ scale: press }] }}>
      <Pressable
        accessibilityRole="button"
        accessibilityState={{ selected }}
        onPress={onPress}
        onPressIn={() => Animated.spring(press, { toValue: 0.96, useNativeDriver: NATIVE, speed: 40, bounciness: 0 }).start()}
        onPressOut={() => Animated.spring(press, { toValue: 1, useNativeDriver: NATIVE, speed: 16, bounciness: 6 }).start()}
        style={[s.chip, selected ? [{ backgroundColor: 'rgba(0,0,0,0.09)', borderColor: 'rgba(0,0,0,0.05)' }, debossed()] : null, WEB && ({ transitionProperty: 'background-color, border-color, box-shadow', transitionDuration: '220ms' } as ViewStyle)]}
      >
        <Animated.View style={[{ transformOrigin: CAT_ORIGIN[motion] } as any, { transform: catTransform(motion, t) }]}>
          <Icon name={icon} size={14} color={INK} />
        </Animated.View>
        <Text style={[s.chipText, { color: INK }, selected && { fontFamily: F.semibold }]}>{label}</Text>
      </Pressable>
    </Animated.View>
  );
}

function CatTile({ label, icon, selected, onPress }: { label: string; icon: string; selected: boolean; onPress: () => void }) {
  const press = useRef(new Animated.Value(1)).current;
  const t = useRef(new Animated.Value(1)).current;
  const first = useRef(true);
  const motion = CAT_MOTION[icon] ?? 'hop';
  useEffect(() => {
    if (selected && !first.current) {
      t.setValue(0);
      Animated.timing(t, { toValue: 1, duration: motion === 'dance' || motion === 'wobble' ? 720 : 560, easing: Easing.bezier(0.33, 0, 0.2, 1), useNativeDriver: NATIVE }).start();
    }
    first.current = false;
  }, [selected]);
  return (
    <Animated.View style={{ transform: [{ scale: press }] }}>
      <Pressable
        accessibilityRole="button"
        accessibilityState={{ selected }}
        onPress={onPress}
        onPressIn={() => Animated.spring(press, { toValue: 0.95, useNativeDriver: NATIVE, speed: 40, bounciness: 0 }).start()}
        onPressOut={() => Animated.spring(press, { toValue: 1, useNativeDriver: NATIVE, speed: 16, bounciness: 6 }).start()}
        style={[s.tile, selected ? [{ backgroundColor: 'rgba(0,0,0,0.08)' }, debossed()] : null, WEB && ({ transitionProperty: 'background-color, box-shadow', transitionDuration: '220ms' } as ViewStyle)]}
      >
        <Animated.View style={[{ transformOrigin: CAT_ORIGIN[motion] } as any, { transform: catTransform(motion, t) }]}>
          <Icon name={icon} size={22} color={INK} />
        </Animated.View>
        <Text style={[s.tileText, selected && { fontFamily: F.semibold }]}>{label}</Text>
      </Pressable>
    </Animated.View>
  );
}

const s = StyleSheet.create({
  bar: { overflow: 'hidden' },
  topBar: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 16, paddingTop: 4 },
  loc: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  locText: { fontFamily: F.semibold, fontSize: 14, lineHeight: 20, color: INK },
  signIn: { height: 36, paddingHorizontal: 16, borderRadius: 999, backgroundColor: INK, alignItems: 'center', justifyContent: 'center' },
  signInText: { fontFamily: F.semibold, fontSize: 14, lineHeight: 18, color: '#ffffff' },
  search: { height: 58, borderRadius: 999, backgroundColor: '#ffffff', flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 8 },
  searchText: { fontFamily: F.semibold, fontSize: 14, lineHeight: 20, color: INK },
  pillSurface: { borderRadius: 999, borderWidth: 1, borderColor: 'rgba(255,255,255,0.7)', backgroundColor: 'rgba(255,255,255,0.5)' },
  pill: { height: 42, borderRadius: 999, flexDirection: 'row', alignItems: 'center', gap: 6, paddingLeft: 8, paddingRight: 16 },
  pillText: { fontFamily: F.regular, fontSize: 14, lineHeight: 20, color: INK },
  glow: { position: 'absolute', borderRadius: 999, backgroundColor: 'rgba(255,150,30,0.55)', ...(WEB ? ({ filter: 'blur(7px)' } as ViewStyle) : { shadowColor: '#ff9a1e', shadowOpacity: 0.9, shadowRadius: 10, shadowOffset: { width: 0, height: 0 } }) },
  chip: { height: 30, borderRadius: 999, borderWidth: 1, borderColor: 'rgba(0,0,0,0.08)', backgroundColor: 'rgba(255,255,255,0.88)', flexDirection: 'row', alignItems: 'center', gap: 5, paddingLeft: 9, paddingRight: 12 },
  chipText: { fontFamily: F.medium, fontSize: 12, lineHeight: 16 },
  tile: { width: 72, paddingTop: 8, paddingBottom: 8, borderRadius: 16, alignItems: 'center', gap: 5 },
  tileText: { fontFamily: F.medium, fontSize: 12, lineHeight: 16, color: INK },
});
