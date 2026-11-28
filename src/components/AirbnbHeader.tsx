// Home header, Airbnb direction (Figma: Home page → "Home header · round 2" → 2 · Airbnb raised pills).
// Raised pills; the selected pill is pressed into the surface and its 3D icon plays a subtle cue
// (flame glows, tag wobbles, gavel taps). The bar takes the brand tint of the selected promo / category.
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Platform, Pressable, ScrollView, StyleSheet, Text, View, ViewStyle } from 'react-native';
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
  { key: 'freebie', label: 'Freebie Fridays', img: 'promo-freebie', motion: 'glow', tint: 'yellow' },
  { key: 'deals', label: 'Top Deals', img: 'promo-deals', motion: 'wobble', tint: 'pink' },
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

  // keep the selected promo fully in view (scrolls the row, never the page)
  const promoRef = useRef<any>(null);
  const promoX = useRef<{ x: number; width: number }[]>([]);
  useEffect(() => {
    const l = promoX.current[promo];
    if (l) promoRef.current?.scrollTo({ x: Math.max(0, l.x - 16 - (promo === PROMOS.length - 1 ? 40 : 0)), animated: true });
  }, [promo]);

  return (
    <Animated.View style={[s.bar, { backgroundColor: bg }]}>
      {/* the tint is strongest under the status bar and melts toward white at the feed */}
      <LinearGradient pointerEvents="none" colors={['rgba(255,255,255,0)', 'rgba(255,255,255,0.35)', 'rgba(255,255,255,0.78)']} locations={[0, 0.45, 1]} style={StyleSheet.absoluteFill} />
      <View style={{ paddingTop: top }}>
        <View style={s.topBar}>
          <View style={{ gap: 6 }}>
            <VingoLogo width={74} color={INK} />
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

        <ScrollView ref={promoRef} horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 16, paddingTop: 16, paddingBottom: 6, gap: 10 }}>
          {PROMOS.map((p, i) => (
            <View key={p.key} onLayout={(e) => { promoX.current[i] = e.nativeEvent.layout; }}>
              <PromoPill promo={p} selected={i === promo} onPress={() => onPromo(i)} />
            </View>
          ))}
        </ScrollView>

        <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 16, paddingTop: 8, paddingBottom: 18, gap: 8 }}>
          {HEADER_CATS.map((c, i) => <CatChip key={c.key} label={c.label} icon={c.icon} selected={i === cat} onPress={() => onCat(i)} />)}
        </ScrollView>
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
const webTransition = WEB ? ({ transitionProperty: 'box-shadow, background-color', transitionDuration: '260ms', transitionTimingFunction: 'cubic-bezier(.2,.8,.2,1)' } as ViewStyle) : {};

function PromoPill({ promo, selected, onPress }: { promo: Promo; selected: boolean; onPress: () => void }) {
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
      Animated.timing(t, { toValue: 1, duration: promo.motion === 'tap' ? 520 : 700, easing: Easing.out(Easing.quad), useNativeDriver: NATIVE }).start();
    }
    first.current = false;
  }, [selected]);

  const iconTransform =
    promo.motion === 'glow'
      ? [{ scale: glow.interpolate({ inputRange: [0, 1], outputRange: [1, 1.04] }) }]
      : promo.motion === 'wobble'
      ? [{ rotate: t.interpolate({ inputRange: [0, 0.18, 0.4, 0.62, 0.82, 1], outputRange: ['0deg', '-10deg', '7deg', '-4deg', '1.5deg', '0deg'] }) }]
      : [
          // raise slightly, smash down once, settle
          { rotate: t.interpolate({ inputRange: [0, 0.4, 0.55, 0.72, 1], outputRange: ['0deg', '-20deg', '8deg', '-2deg', '0deg'] }) },
          { translateY: t.interpolate({ inputRange: [0, 0.5, 0.56, 0.7, 1], outputRange: [0, 0, 1.2, 0, 0] }) },
        ];
  const origin = promo.motion === 'wobble' ? '50% 12%' : promo.motion === 'tap' ? '70% 75%' : '50% 60%';

  return (
    <Animated.View style={{ transform: [{ scale: press }] }}>
      <Pressable
        accessibilityRole="tab"
        accessibilityState={{ selected }}
        accessibilityLabel={promo.label}
        onPress={onPress}
        onPressIn={() => Animated.spring(press, { toValue: 0.96, useNativeDriver: NATIVE, speed: 40, bounciness: 0 }).start()}
        onPressOut={() => Animated.spring(press, { toValue: 1, useNativeDriver: NATIVE, speed: 16, bounciness: 6 }).start()}
        style={[s.pill, selected ? [{ backgroundColor: 'rgba(0,0,0,0.07)' }, pressedShadow()] : [{ backgroundColor: 'rgba(255,255,255,0.86)' }, raisedShadow()], webTransition]}
      >
        <View style={{ width: 30, height: 30, alignItems: 'center', justifyContent: 'center' }}>
          {promo.motion === 'glow' ? <Animated.View pointerEvents="none" style={[s.glow, { opacity: glow }]} /> : null}
          <Animated.Image source={IMG[promo.img]} resizeMode="contain" style={[{ width: 28, height: 28, transformOrigin: origin } as any, { transform: iconTransform }]} />
        </View>
        <Text style={[s.pillText, selected && { fontFamily: F.semibold }]}>{promo.label}</Text>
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
        style={[s.chip, selected ? { backgroundColor: INK, borderColor: INK } : null, WEB && ({ transitionProperty: 'background-color, border-color', transitionDuration: '200ms' } as ViewStyle)]}
      >
        <Animated.View style={[{ transformOrigin: CAT_ORIGIN[motion] } as any, { transform: catTransform(motion, t) }]}>
          <Icon name={icon} size={18} color={selected ? '#ffffff' : INK} />
        </Animated.View>
        <Text style={[s.chipText, { color: selected ? '#ffffff' : INK }]}>{label}</Text>
      </Pressable>
    </Animated.View>
  );
}

const s = StyleSheet.create({
  bar: { borderBottomLeftRadius: 24, borderBottomRightRadius: 24, overflow: 'hidden' },
  topBar: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 16, paddingTop: 4 },
  loc: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  locText: { fontFamily: F.semibold, fontSize: 14, lineHeight: 20, color: INK },
  signIn: { height: 36, paddingHorizontal: 16, borderRadius: 999, backgroundColor: INK, alignItems: 'center', justifyContent: 'center' },
  signInText: { fontFamily: F.semibold, fontSize: 14, lineHeight: 18, color: '#ffffff' },
  search: { height: 58, borderRadius: 999, backgroundColor: '#ffffff', flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 8 },
  searchText: { fontFamily: F.semibold, fontSize: 14, lineHeight: 20, color: INK },
  pill: { height: 42, borderRadius: 999, flexDirection: 'row', alignItems: 'center', gap: 6, paddingLeft: 8, paddingRight: 16 },
  pillText: { fontFamily: F.regular, fontSize: 14, lineHeight: 20, color: INK },
  glow: { position: 'absolute', width: 30, height: 30, borderRadius: 15, backgroundColor: 'rgba(255,150,30,0.55)', ...(WEB ? ({ filter: 'blur(7px)' } as ViewStyle) : { shadowColor: '#ff9a1e', shadowOpacity: 0.9, shadowRadius: 10, shadowOffset: { width: 0, height: 0 } }) },
  chip: { height: 36, borderRadius: 999, borderWidth: 1, borderColor: 'rgba(0,0,0,0.08)', backgroundColor: 'rgba(255,255,255,0.88)', flexDirection: 'row', alignItems: 'center', gap: 6, paddingLeft: 10, paddingRight: 14 },
  chipText: { fontFamily: F.medium, fontSize: 14, lineHeight: 18 },
});
