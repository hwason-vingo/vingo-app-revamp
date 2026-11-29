// Freebie Fridays page — Figma: Events → "Freebie · Trips" (carousel) and "Freebie · Trips · detail".
// Tapping a card expands it in place into the full-screen detail (shared-element style), with the
// bid history and bid button staggering in. Bidding adds a live "Leading" card.
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, Platform, Pressable, ScrollView, StyleSheet, Text, useWindowDimensions, View, ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useFonts } from 'expo-font';
import { Manrope_500Medium, Manrope_700Bold } from '@expo-google-fonts/manrope';
import { Onest_600SemiBold } from '@expo-google-fonts/onest';
import { Icon } from './Icon';
import { PhoneStatusBar } from './chrome';
import { IMG, ImgKey } from '../data/images';
import { F } from '../theme/tokens';

const WEB = Platform.OS === 'web';
const NATIVE = !WEB;
const MAN_M = 'Manrope_500Medium', MAN_B = 'Manrope_700Bold', ONEST = 'Onest_600SemiBold';
const CW = 290, CH = 431, CH_SMALL = 399, GAP = 14, STEP = CW + GAP;

export type Trip = { key: string; img: any; title: string; dates: string; bids: number; label: string; price: number; sub: string; ends?: number; seller: string; meta: string };
export const TRIPS: Trip[] = [
  { key: 'camera', img: require('../../assets/img/ev-camera.jpg'), title: 'Mirrorless\ncamera', dates: 'Fri 29 Nov · 7:00–7:05 PM', bids: 14, label: 'Current bid', price: 347, sub: 'left', ends: 161, seller: 'Kabir', meta: 'Mirrorless body + 24-70 · Good · Indiranagar' },
  { key: 'watch', img: require('../../assets/img/ev-watch.jpg'), title: 'Steel\nautomatic', dates: 'Fri 29 Nov · 7:05–7:10 PM', bids: 0, label: 'Starts at', price: 1, sub: 'in 5 min', seller: 'Priya', meta: 'Steel automatic, green dial · Excellent · Koramangala' },
  { key: 'phone', img: require('../../assets/img/ev-phone.jpg'), title: 'iPhone\n15 Pro', dates: 'Fri 29 Nov · 7:10–7:15 PM', bids: 0, label: 'Starts at', price: 1, sub: 'in 10 min', seller: 'Arjun', meta: 'iPhone 15 Pro, 256 GB · Like new · Indiranagar' },
  { key: 'headphones', img: require('../../assets/img/ev-headphones.jpg'), title: 'Over-ear\nheadphones', dates: 'Fri 29 Nov · 7:15–7:20 PM', bids: 0, label: 'Starts at', price: 1, sub: 'in 15 min', seller: 'Meera', meta: 'Over-ear ANC headphones · Good · HSR Layout' },
];
export type Rect = { x: number; y: number; w: number; h: number };

function useClock(start?: number) {
  const [s, setS] = useState(start ?? 0);
  useEffect(() => { if (start == null) return; const id = setInterval(() => setS((v) => (v > 0 ? v - 1 : 0)), 1000); return () => clearInterval(id); }, []);
  return `${Math.floor(s / 60)}m ${String(s % 60).padStart(2, '0')}s`;
}
export function useTripFonts() { return useFonts({ Manrope_500Medium, Manrope_700Bold, Onest_600SemiBold })[0]; }

/** Diagonal white sheen that drifts across the photo. */
function Sheen({ w, h }: { w: number; h: number }) {
  const t = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    const l = Animated.loop(Animated.sequence([
      Animated.timing(t, { toValue: 1, duration: 2200, easing: Easing.inOut(Easing.quad), useNativeDriver: NATIVE }),
      Animated.delay(2400), Animated.timing(t, { toValue: 0, duration: 0, useNativeDriver: NATIVE }),
    ]));
    l.start(); return () => l.stop();
  }, []);
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', top: -h * 0.25, left: 0, width: 110, height: h * 1.6, transform: [{ translateX: t.interpolate({ inputRange: [0, 1], outputRange: [-200, w + 120] }) }, { rotate: '-22deg' }] }}>
      <LinearGradient start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} colors={['rgba(255,255,255,0)', 'rgba(255,255,255,0.38)', 'rgba(255,255,255,0)']} style={{ flex: 1 }} />
    </Animated.View>
  );
}

function PhotoLayer({ t, w, h, big }: { t: Trip; w: number; h: number; big?: boolean }) {
  return (
    <View style={[StyleSheet.absoluteFill, { overflow: 'hidden', alignItems: 'center' }]}>
      <Image source={t.img} style={{ width: Math.max(w, 402), height: Math.max(h, 874) * (big ? 1 : 0.5) }} resizeMode="cover" />
      <LinearGradient colors={['rgba(0,0,0,0.6)', 'rgba(0,0,0,0)']} style={{ position: 'absolute', top: 0, left: 0, right: 0, height: big ? 440 : 180 }} />
      <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(0,0,0,0.7)']} style={{ position: 'absolute', bottom: 0, left: 0, right: 0, height: big ? 380 : 170 }} />
      <Sheen w={w} h={h} />
    </View>
  );
}

export function TitleBlock({ t }: { t: Trip }) {
  return (
    <View style={{ gap: 6 }}>
      <Text style={s.title}>{t.title}</Text>
      <Text style={s.dates}>{t.dates}</Text>
    </View>
  );
}

// ---------------- carousel page ----------------
export function FreebieTrips({ onOpen }: { onOpen: (i: number, r: Rect) => void }) {
  const fonts = useTripFonts();
  const x = useRef(new Animated.Value(0)).current;
  const refs = useRef<any[]>([]);
  const appear = useRef(new Animated.Value(0)).current;
  useEffect(() => { Animated.timing(appear, { toValue: 1, duration: 420, easing: Easing.out(Easing.cubic), useNativeDriver: NATIVE }).start(); }, []);
  if (!fonts) return <View style={{ height: 520 }} />;
  const open = (i: number) => refs.current[i]?.measureInWindow((px: number, py: number, w: number, h: number) => onOpen(i, { x: px, y: py, w, h }));
  return (
    <Animated.View style={{ marginTop: -44, opacity: appear, transform: [{ translateY: appear.interpolate({ inputRange: [0, 1], outputRange: [14, 0] }) }] }}>
      <Text style={s.label}>FREEBIE FRIDAY</Text>
      <Animated.ScrollView
        horizontal showsHorizontalScrollIndicator={false} snapToInterval={STEP} decelerationRate="fast"
        contentContainerStyle={{ paddingLeft: 24, paddingRight: 88, paddingTop: 14, paddingBottom: 30, gap: GAP, alignItems: 'center' }}
        onScroll={Animated.event([{ nativeEvent: { contentOffset: { x } } }], { useNativeDriver: false })} scrollEventThrottle={16}
        style={WEB ? ({ scrollSnapType: 'x mandatory', scrollPaddingLeft: 24 } as any) : undefined}
      >
        {TRIPS.map((t, i) => {
          const r = [(i - 1) * STEP, i * STEP, (i + 1) * STEP];
          const height = x.interpolate({ inputRange: r, outputRange: [CH_SMALL, CH, CH_SMALL], extrapolate: 'clamp' });
          const opacity = x.interpolate({ inputRange: r, outputRange: [0.85, 1, 0.85], extrapolate: 'clamp' });
          return (
            <Animated.View key={t.key} style={[{ width: CW, height, opacity }, WEB && ({ scrollSnapAlign: 'start' } as any)]}>
              <Pressable ref={(el) => { refs.current[i] = el; }} onPress={() => open(i)} style={({ pressed }) => [s.card, i === 0 && s.cardShadow, pressed && { transform: [{ scale: 0.98 }] }]}>
                <TripCard t={t} />
              </Pressable>
            </Animated.View>
          );
        })}
      </Animated.ScrollView>
    </Animated.View>
  );
}

function TripCard({ t }: { t: Trip }) {
  const clock = useClock(t.ends);
  const pulse = useRef(new Animated.Value(1)).current;
  useEffect(() => {
    if (!t.bids) return;
    const l = Animated.loop(Animated.sequence([
      Animated.timing(pulse, { toValue: 1.08, duration: 600, easing: Easing.inOut(Easing.sin), useNativeDriver: NATIVE }),
      Animated.timing(pulse, { toValue: 1, duration: 600, easing: Easing.inOut(Easing.sin), useNativeDriver: NATIVE }),
      Animated.delay(1400),
    ]));
    l.start(); return () => l.stop();
  }, []);
  return (
    <View style={{ flex: 1, borderRadius: 28, overflow: 'hidden' }}>
      <PhotoLayer t={t} w={CW} h={CH} />
      <View style={{ position: 'absolute', left: 20, top: 22, right: 20 }}><TitleBlock t={t} /></View>
      <View style={s.bottomRow}>
        <View style={{ flexDirection: 'row', gap: 6 }}>
          <View style={[s.badge, { backgroundColor: '#1a1a1a' }]}><Icon name="gavel" size={18} color="#fff" /></View>
          <Animated.View style={[s.badge, { backgroundColor: '#ff4c36', transform: [{ scale: pulse }] }]}>
            <Text style={s.badgeNum}>{t.bids}</Text>
            <Text style={s.badgeBids}>BIDS</Text>
          </Animated.View>
        </View>
        <View style={{ alignItems: 'flex-end' }}>
          <Text style={s.curLabel}>{t.label}</Text>
          <Text style={s.price}>₹{t.price}</Text>
          <Text style={s.sub}>{t.ends != null ? `${t.seller} · ${clock} ${t.sub}` : t.sub}</Text>
        </View>
      </View>
    </View>
  );
}

// ---------------- detail (expands from the tapped card) ----------------
type Bid = { n: number; price: number; who: string; avatar: ImgKey; at: string; state: 'Leading' | 'Outbid' };
const START_BIDS: Bid[] = [
  { n: 14, price: 347, who: 'Kabir', avatar: 'kabir', at: '7:02 PM', state: 'Leading' },
  { n: 13, price: 342, who: 'Priya', avatar: 'priya', at: '7:02 PM', state: 'Outbid' },
  { n: 12, price: 330, who: 'Arjun', avatar: 'arjun', at: '7:01 PM', state: 'Outbid' },
];

export function TripDetail({ index, from, onClosed }: { index: number; from: Rect; onClosed: () => void }) {
  const t = TRIPS[index];
  const win = useWindowDimensions();
  const host = useRef<any>(null);
  const [origin, setOrigin] = useState<{ x: number; y: number } | null>(null);
  const e = useRef(new Animated.Value(0)).current; // card → full screen
  const ui = useRef(new Animated.Value(0)).current; // detail chrome
  const [bids, setBids] = useState<Bid[]>(t.bids ? START_BIDS : []);
  const [price, setPrice] = useState(t.price);
  const fresh = useRef(new Animated.Value(1)).current;

  useEffect(() => {
    if (!origin) return;
    Animated.sequence([
      Animated.timing(e, { toValue: 1, duration: 460, easing: Easing.bezier(0.2, 0.8, 0.2, 1), useNativeDriver: false }),
      Animated.timing(ui, { toValue: 1, duration: 380, easing: Easing.out(Easing.cubic), useNativeDriver: false }),
    ]).start();
  }, [origin]);
  const close = () => {
    Animated.sequence([
      Animated.timing(ui, { toValue: 0, duration: 160, useNativeDriver: false }),
      Animated.timing(e, { toValue: 0, duration: 380, easing: Easing.bezier(0.4, 0, 0.2, 1), useNativeDriver: false }),
    ]).start(onClosed);
  };
  const bid = () => {
    const next = price < 5 ? price + 1 : price + 5;
    setPrice(next);
    setBids((b) => [{ n: (b[0]?.n ?? 0) + 1, price: next, who: 'You', avatar: 'arjun', at: 'now', state: 'Leading' }, ...b.map((x) => ({ ...x, state: 'Outbid' as const }))]);
    fresh.setValue(0);
    Animated.spring(fresh, { toValue: 1, useNativeDriver: false, speed: 12, bounciness: 8 }).start();
  };

  const W = Math.min(win.width, 430), H = win.height;
  const fx = origin ? from.x - origin.x : 0, fy = origin ? from.y - origin.y : 0;
  const lerp = (a: number, b: number) => e.interpolate({ inputRange: [0, 1], outputRange: [a, b] });
  const rise = (d: number) => ({ opacity: ui, transform: [{ translateY: ui.interpolate({ inputRange: [0, 1], outputRange: [d, 0] }) }] });
  return (
    <View ref={host} style={StyleSheet.absoluteFill} pointerEvents="box-none" onLayout={() => host.current?.measureInWindow((x: number, y: number) => setOrigin({ x, y }))}>
      {origin ? (
        <Animated.View style={{ position: 'absolute', left: lerp(fx, 0), top: lerp(fy, 0), width: lerp(from.w, W), height: lerp(from.h, H), borderRadius: lerp(28, 0), overflow: 'hidden', backgroundColor: '#1a1a1a' }}>
          <PhotoLayer t={t} w={W} h={H} big />
          <Animated.View style={{ position: 'absolute', left: lerp(20, 24), top: lerp(22, 118) }}><TitleBlock t={t} /></Animated.View>
          <Animated.View style={[{ position: 'absolute', left: 0, right: 0, top: 0 }, { opacity: ui }]}><PhoneStatusBar style="light" absolute={false} /></Animated.View>
          <Animated.View style={[{ position: 'absolute', left: 16, top: 66 }, rise(-8)]}>
            <Pressable accessibilityLabel="Back" onPress={close} style={s.back}><Icon name="arrow-left" size={20} color="#1a1a1a" /></Pressable>
          </Animated.View>
          <Animated.View style={[{ position: 'absolute', right: 16, top: 70, flexDirection: 'row' }, rise(-8)]}>
            {(['priya', 'kabir', 'meera'] as const).map((a, i) => <Image key={a} source={IMG[a]} style={[s.ava28, { marginLeft: i ? -8 : 0 }]} />)}
          </Animated.View>
          <Animated.View style={[{ position: 'absolute', left: 0, right: 0, top: 290 }, rise(24)]}>
            <Text style={[s.label, { color: 'rgba(255,255,255,0.9)', marginHorizontal: 24 }]}>BIDS</Text>
            {bids.length ? (
              <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 24, paddingTop: 10, gap: 12 }}>
                {bids.map((b, i) => (
                  <Animated.View key={b.n} style={i === 0 && b.who === 'You' ? { opacity: fresh, transform: [{ translateX: fresh.interpolate({ inputRange: [0, 1], outputRange: [-40, 0] }) }, { scale: fresh.interpolate({ inputRange: [0, 1], outputRange: [0.9, 1] }) }] } : null}>
                    <View style={s.bidCard}>
                      <Text style={s.bidN}>BID {b.n}</Text>
                      <Text style={s.bidPrice}>₹{b.price}</Text>
                      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 6 }}><Image source={IMG[b.avatar]} style={s.ava22} /><Text style={s.bidWho}>{b.who}</Text></View>
                      <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
                        <Text style={s.bidAt}>{b.at}</Text>
                        <Text style={[s.bidState, { color: b.state === 'Leading' ? '#00681c' : '#8c8c8c' }]}>{b.state}</Text>
                      </View>
                    </View>
                  </Animated.View>
                ))}
              </ScrollView>
            ) : (
              <Text style={[s.dates, { marginHorizontal: 24, marginTop: 10, textTransform: 'none' }]}>No bids yet — bidding opens {t.sub}. Be the first at ₹1.</Text>
            )}
          </Animated.View>
          <Animated.View style={[{ position: 'absolute', left: 24, right: 24, bottom: 34, gap: 16 }, rise(30)]}>
            <Text style={s.metaLine}>{t.meta}</Text>
            <Pressable accessibilityLabel="Place bid" onPress={bid} style={({ pressed }) => [s.bidBtn, pressed && { transform: [{ scale: 0.98 }] }]}>
              <Text style={s.bidBtnText}>Bid ₹{price < 5 ? price + 1 : price + 5}</Text>
            </Pressable>
          </Animated.View>
        </Animated.View>
      ) : null}
    </View>
  );
}

const s = StyleSheet.create({
  label: { fontFamily: MAN_B, fontSize: 12, lineHeight: 17, letterSpacing: 0.96, color: '#1a1a1a', marginHorizontal: 24 },
  card: { flex: 1, borderRadius: 28, borderWidth: 1.5, borderColor: 'rgba(255,255,255,0.35)', backgroundColor: '#2a2a2a' },
  cardShadow: WEB ? ({ boxShadow: '0 4px 12px rgba(0,0,0,0.10), 0 12px 40px rgba(0,0,0,0.16)' } as ViewStyle) : { shadowColor: '#000', shadowOpacity: 0.2, shadowRadius: 20, shadowOffset: { width: 0, height: 12 }, elevation: 10 },
  title: { fontFamily: F.semibold, fontSize: 28, lineHeight: 34, letterSpacing: -0.56, color: '#fff', textTransform: 'uppercase' },
  dates: { fontFamily: MAN_B, fontSize: 12, lineHeight: 17, letterSpacing: 0.48, color: 'rgba(255,255,255,0.85)', textTransform: 'uppercase' },
  bottomRow: { position: 'absolute', left: 16, right: 16, bottom: 16, flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
  badge: { width: 42, height: 42, borderRadius: 21, alignItems: 'center', justifyContent: 'center' },
  badgeNum: { fontFamily: MAN_B, fontSize: 13, lineHeight: 14, color: '#fff' },
  badgeBids: { fontFamily: ONEST, fontSize: 8, lineHeight: 10, color: '#fff' },
  curLabel: { fontFamily: ONEST, fontSize: 11, lineHeight: 13, letterSpacing: 0.66, color: 'rgba(255,255,255,0.8)' },
  price: { fontFamily: F.semibold, fontSize: 20, lineHeight: 24, letterSpacing: -0.4, color: '#fff' },
  sub: { fontFamily: MAN_B, fontSize: 12, lineHeight: 17, color: 'rgba(255,255,255,0.85)' },
  back: { width: 36, height: 36, borderRadius: 18, backgroundColor: 'rgba(255,255,255,0.72)', alignItems: 'center', justifyContent: 'center' },
  ava28: { width: 28, height: 28, borderRadius: 14, borderWidth: 2, borderColor: '#fff' },
  ava22: { width: 22, height: 22, borderRadius: 11 },
  bidCard: { width: 150, borderRadius: 16, backgroundColor: '#fff', padding: 14, gap: 10 },
  bidN: { fontFamily: ONEST, fontSize: 11, lineHeight: 13, color: '#5e5e5e' },
  bidPrice: { fontFamily: F.semibold, fontSize: 24, lineHeight: 29, letterSpacing: -0.48, color: '#1a1a1a' },
  bidWho: { fontFamily: MAN_B, fontSize: 13, lineHeight: 18, color: '#1a1a1a' },
  bidAt: { fontFamily: MAN_M, fontSize: 12, lineHeight: 17, color: '#5e5e5e' },
  bidState: { fontFamily: MAN_B, fontSize: 12, lineHeight: 17 },
  metaLine: { fontFamily: MAN_B, fontSize: 12, lineHeight: 17, color: 'rgba(255,255,255,0.9)' },
  bidBtn: { height: 56, borderRadius: 999, backgroundColor: '#fff', alignItems: 'center', justifyContent: 'center' },
  bidBtnText: { fontFamily: F.semibold, fontSize: 16, lineHeight: 20, color: '#1a1a1a' },
});
