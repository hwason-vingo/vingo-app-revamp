// Home header, Airbnb direction (Figma: Home page → "Home header · round 2" → 2 · Airbnb raised pills).
// Raised pills on a grey surface; the selected pill is pressed into the surface and its 3D icon
// plays a short micro-animation (flame flares, tag swings, gavel strikes), like Airbnb's tabs.
import React, { useEffect, useRef } from 'react';
import { Animated, Easing, Image, Platform, Pressable, ScrollView, StyleSheet, Text, View, ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useFonts } from 'expo-font';
import { PlusJakartaSans_800ExtraBold } from '@expo-google-fonts/plus-jakarta-sans/800ExtraBold';
import { router } from 'expo-router';
import { Icon } from './Icon';
import { useTopInset } from './chrome';
import { IMG, ImgKey } from '../data/images';
import { F } from '../theme/tokens';

const WEB = Platform.OS === 'web';
const NATIVE = !WEB;
const INK = '#1a1a1a';
const INK_2 = '#5e5e5e';

export type Promo = { key: string; label: string; img: ImgKey; motion: 'flare' | 'swing' | 'strike' };
export const PROMOS: Promo[] = [
  { key: 'freebie', label: 'Freebie Fridays', img: 'promo-freebie', motion: 'flare' },
  { key: 'deals', label: 'Top Deals', img: 'promo-deals', motion: 'swing' },
  { key: 'bids', label: 'Top Bids', img: 'promo-bids', motion: 'strike' },
];
export const HEADER_CATS = [
  { key: 'foryou', label: 'For You', icon: 'solid-foryou' },
  { key: 'gaming', label: 'Gaming', icon: 'solid-gaming' },
  { key: 'watches', label: 'Watches', icon: 'solid-watches' },
  { key: 'electronics', label: 'Electronics', icon: 'solid-electronics' },
  { key: 'collectibles', label: 'Collectibles', icon: 'solid-collectibles' },
];

export function AirbnbHeader({ promo, onPromo, cat, onCat }: { promo: number; onPromo: (i: number) => void; cat: number; onCat: (i: number) => void }) {
  const top = useTopInset();
  const [fontOk] = useFonts({ PlusJakartaSans_800ExtraBold });
  // keep the selected promo fully in view (scrolls the row, never the page)
  const promoRef = useRef<any>(null);
  const promoX = useRef<{ x: number; width: number }[]>([]);
  useEffect(() => {
    const l = promoX.current[promo];
    if (l) promoRef.current?.scrollTo({ x: Math.max(0, l.x - 16 - (promo === PROMOS.length - 1 ? 40 : 0)), animated: true });
  }, [promo]);
  return (
    <LinearGradient colors={['#f7f7f7', '#efefef']} style={{ paddingTop: top }}>
      {/* brand + location | sign in */}
      <View style={s.topBar}>
        <View style={{ gap: 6 }}>
          <Text style={[s.wordmark, !fontOk && { fontFamily: F.bold }]}>vingo</Text>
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

      {/* search */}
      <View style={{ paddingHorizontal: 16, paddingTop: 16 }}>
        <Pressable accessibilityRole="search" onPress={() => router.push('/search')} style={[s.search, raisedShadow(true)]}>
          <Icon name="search" size={20} color={INK} />
          <Text style={s.searchText}>Search for iPhones</Text>
        </Pressable>
      </View>

      {/* promo tabs */}
      <ScrollView ref={promoRef} horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 16, paddingTop: 16, paddingBottom: 6, gap: 10 }}>
        {PROMOS.map((p, i) => (
          <View key={p.key} onLayout={(e) => { promoX.current[i] = e.nativeEvent.layout; }}>
            <PromoPill promo={p} selected={i === promo} onPress={() => onPromo(i)} />
          </View>
        ))}
      </ScrollView>

      {/* categories */}
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 16, paddingTop: 8, paddingBottom: 16, gap: 8 }}>
        {HEADER_CATS.map((c, i) => <CatChip key={c.key} label={c.label} icon={c.icon} selected={i === cat} onPress={() => onCat(i)} />)}
      </ScrollView>
    </LinearGradient>
  );
}

// ---------- raised / pressed surfaces ----------
function raisedShadow(strong = false): ViewStyle {
  if (WEB) return { boxShadow: strong ? '0 2px 6px rgba(0,0,0,0.06), 0 6px 20px rgba(0,0,0,0.10)' : 'inset 0 1.5px 1px rgba(255,255,255,1), 0 1px 2px rgba(0,0,0,0.06), 0 3px 8px rgba(0,0,0,0.10)' } as ViewStyle;
  return { shadowColor: '#000', shadowOpacity: strong ? 0.12 : 0.1, shadowRadius: strong ? 12 : 6, shadowOffset: { width: 0, height: strong ? 6 : 3 }, elevation: strong ? 5 : 3 };
}
function pressedShadow(): ViewStyle {
  if (WEB) return { boxShadow: 'inset 0 2px 5px rgba(0,0,0,0.16), inset 0 -1px 2px rgba(0,0,0,0.06), 0 1px 0 rgba(255,255,255,0.9)' } as ViewStyle;
  return { shadowOpacity: 0, elevation: 0, borderWidth: 1, borderColor: 'rgba(0,0,0,0.06)' };
}
const webTransition = WEB ? ({ transitionProperty: 'box-shadow, background-color', transitionDuration: '260ms', transitionTimingFunction: 'cubic-bezier(.2,.8,.2,1)' } as ViewStyle) : {};

function PromoPill({ promo, selected, onPress }: { promo: Promo; selected: boolean; onPress: () => void }) {
  const press = useRef(new Animated.Value(1)).current; // pill scale on touch
  const t = useRef(new Animated.Value(selected ? 1 : 0)).current; // icon micro-animation progress
  const rest = useRef(new Animated.Value(selected ? 1 : 0)).current; // selected resting lift
  const first = useRef(true);

  useEffect(() => {
    Animated.spring(rest, { toValue: selected ? 1 : 0, useNativeDriver: NATIVE, friction: 6, tension: 120 }).start();
    if (selected && !first.current) {
      t.setValue(0);
      Animated.timing(t, { toValue: 1, duration: promo.motion === 'strike' ? 760 : 820, easing: Easing.out(Easing.quad), useNativeDriver: NATIVE }).start();
    }
    first.current = false;
  }, [selected]);

  const steps = [0, 0.2, 0.42, 0.62, 0.82, 1];
  const iconTransform =
    promo.motion === 'flare'
      ? [
          { translateY: t.interpolate({ inputRange: steps, outputRange: [0, -7, 1, -3, 0, 0] }) },
          { scale: t.interpolate({ inputRange: steps, outputRange: [1, 1.38, 0.9, 1.14, 0.98, 1] }) },
          { rotate: t.interpolate({ inputRange: steps, outputRange: ['0deg', '-9deg', '7deg', '-4deg', '2deg', '0deg'] }) },
        ]
      : promo.motion === 'swing'
      ? [
          { translateY: t.interpolate({ inputRange: [0, 0.15, 1], outputRange: [0, -3, 0] }) },
          { rotate: t.interpolate({ inputRange: steps, outputRange: ['0deg', '-30deg', '22deg', '-12deg', '5deg', '0deg'] }) },
          { scale: t.interpolate({ inputRange: [0, 0.2, 1], outputRange: [1, 1.18, 1] }) },
        ]
      : [
          { rotate: t.interpolate({ inputRange: [0, 0.32, 0.46, 0.6, 0.78, 1], outputRange: ['0deg', '-28deg', '14deg', '-5deg', '2deg', '0deg'] }) },
          { scaleY: t.interpolate({ inputRange: [0, 0.44, 0.5, 0.6, 1], outputRange: [1, 1.05, 0.86, 1.04, 1] }) },
          { scale: t.interpolate({ inputRange: [0, 0.3, 1], outputRange: [1, 1.2, 1] }) },
        ];
  const origin = promo.motion === 'swing' ? 'top' : promo.motion === 'strike' ? '65% 70%' : 'bottom';
  // impact ring for the gavel / spark for the flame
  const ring = t.interpolate({ inputRange: [0, 0.46, 0.5, 0.9, 1], outputRange: [0, 0, 1, 0, 0] });

  return (
    <Animated.View style={{ transform: [{ scale: press }] }}>
      <Pressable
        accessibilityRole="tab"
        accessibilityState={{ selected }}
        accessibilityLabel={promo.label}
        onPress={onPress}
        onPressIn={() => Animated.spring(press, { toValue: 0.94, useNativeDriver: NATIVE, speed: 40, bounciness: 0 }).start()}
        onPressOut={() => Animated.spring(press, { toValue: 1, useNativeDriver: NATIVE, speed: 14, bounciness: 10 }).start()}
        style={[s.pill, selected ? [{ backgroundColor: '#e4e4e4' }, pressedShadow()] : [{ backgroundColor: '#fbfbfb' }, raisedShadow()], webTransition]}
      >
        <View style={{ width: 30, height: 30, alignItems: 'center', justifyContent: 'center' }}>
          {promo.motion !== 'swing' ? (
            <Animated.View pointerEvents="none" style={[s.ring, { opacity: ring, transform: [{ scale: ring.interpolate({ inputRange: [0, 1], outputRange: [1.6, 0.8] }) }] }]} />
          ) : null}
          <Animated.Image
            source={IMG[promo.img]}
            resizeMode="contain"
            style={[
              { width: 30, height: 30, transformOrigin: origin } as any,
              { transform: [...iconTransform, { scale: rest.interpolate({ inputRange: [0, 1], outputRange: [1, 1.06] }) }] },
            ]}
          />
        </View>
        <Text style={[s.pillText, selected && { fontFamily: F.semibold }]}>{promo.label}</Text>
      </Pressable>
    </Animated.View>
  );
}

function CatChip({ label, icon, selected, onPress }: { label: string; icon: string; selected: boolean; onPress: () => void }) {
  const press = useRef(new Animated.Value(1)).current;
  return (
    <Animated.View style={{ transform: [{ scale: press }] }}>
      <Pressable
        accessibilityRole="button"
        accessibilityState={{ selected }}
        onPress={onPress}
        onPressIn={() => Animated.spring(press, { toValue: 0.95, useNativeDriver: NATIVE, speed: 40, bounciness: 0 }).start()}
        onPressOut={() => Animated.spring(press, { toValue: 1, useNativeDriver: NATIVE, speed: 14, bounciness: 8 }).start()}
        style={[s.chip, selected ? { backgroundColor: INK, borderColor: INK } : null, WEB && ({ transitionProperty: 'background-color, border-color', transitionDuration: '200ms' } as ViewStyle)]}
      >
        <Icon name={icon} size={18} color={selected ? '#ffffff' : INK} />
        <Text style={[s.chipText, { color: selected ? '#ffffff' : INK }]}>{label}</Text>
      </Pressable>
    </Animated.View>
  );
}

const s = StyleSheet.create({
  topBar: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 16, paddingTop: 2 },
  wordmark: { fontFamily: 'PlusJakartaSans_800ExtraBold', fontSize: 26, lineHeight: 28, letterSpacing: -1, color: INK, fontStyle: 'italic', transform: [{ skewX: '-6deg' }] },
  loc: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  locText: { fontFamily: F.semibold, fontSize: 14, lineHeight: 20, color: INK },
  signIn: { height: 36, paddingHorizontal: 16, borderRadius: 999, backgroundColor: INK, alignItems: 'center', justifyContent: 'center' },
  signInText: { fontFamily: F.semibold, fontSize: 14, lineHeight: 18, color: '#ffffff' },
  search: { height: 58, borderRadius: 999, backgroundColor: '#ffffff', flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 8 },
  searchText: { fontFamily: F.semibold, fontSize: 14, lineHeight: 20, color: INK },
  pill: { height: 42, borderRadius: 999, flexDirection: 'row', alignItems: 'center', gap: 6, paddingLeft: 8, paddingRight: 16 },
  pillText: { fontFamily: F.regular, fontSize: 14, lineHeight: 20, color: INK },
  ring: { position: 'absolute', width: 30, height: 30, borderRadius: 15, borderWidth: 2, borderColor: 'rgba(255,160,40,0.55)' },
  chip: { height: 36, borderRadius: 999, borderWidth: 1, borderColor: '#d1d1d1', backgroundColor: '#ffffff', flexDirection: 'row', alignItems: 'center', gap: 6, paddingLeft: 10, paddingRight: 14 },
  chipText: { fontFamily: F.medium, fontSize: 14, lineHeight: 18 },
});
export { INK_2 };
