// Freebie Fridays page — Figma: Events → "Freebie · Collectible" (carousel) and "· collection" (grid).
// Collectible-style drop cards with a holographic sheen, live countdown, bid / save / follow micro-interactions,
// and an animated list ↔ grid switch.
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, Platform, Pressable, ScrollView, StyleSheet, Text, View, ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useFonts } from 'expo-font';
import { Manrope_500Medium, Manrope_700Bold } from '@expo-google-fonts/manrope';
import { Onest_600SemiBold } from '@expo-google-fonts/onest';
import { Icon } from './Icon';
import { IMG, ImgKey } from '../data/images';
import { F } from '../theme/tokens';

const WEB = Platform.OS === 'web';
const NATIVE = !WEB;
const CARD_W = 330, CARD_H = 450, GAP = 14, STEP = CARD_W + GAP, SIDE = 36;
const MAN_M = 'Manrope_500Medium', MAN_B = 'Manrope_700Bold', ONEST = 'Onest_600SemiBold';

type Drop = { key: string; img: any; seller: string; avatar: ImgKey; rating: string; title: string; ends?: number; starts?: string; bids: number; price: number };
const DROPS: Drop[] = [
  { key: 'camera', img: require('../../assets/img/ev-camera.jpg'), seller: 'Kabir Shah', avatar: 'kabir', rating: '4.9', title: 'Mirrorless\nCamera', ends: 152, bids: 14, price: 347 },
  { key: 'watch', img: require('../../assets/img/ev-watch.jpg'), seller: 'Priya Nair', avatar: 'priya', rating: '4.8', title: 'Steel\nAutomatic', starts: '7:05 PM', bids: 0, price: 1 },
  { key: 'phone', img: require('../../assets/img/ev-phone.jpg'), seller: 'Arjun Mehta', avatar: 'arjun', rating: '4.9', title: 'iPhone\n15 Pro', starts: '7:10 PM', bids: 0, price: 1 },
  { key: 'headphones', img: require('../../assets/img/ev-headphones.jpg'), seller: 'Meera Rao', avatar: 'meera', rating: '4.7', title: 'Over-ear\nHeadphones', starts: '7:15 PM', bids: 0, price: 1 },
];
const shadow = (web: string, n: ViewStyle): ViewStyle => (WEB ? ({ boxShadow: web } as ViewStyle) : n);

export function FreebieCollectible() {
  const [fonts] = useFonts({ Manrope_500Medium, Manrope_700Bold, Onest_600SemiBold });
  const [view, setView] = useState<'list' | 'grid'>('list');
  const knob = useRef(new Animated.Value(0)).current;
  const listRef = useRef<any>(null);
  const [jumpTo, setJumpTo] = useState<number | null>(null);

  const setMode = (m: 'list' | 'grid') => {
    setView(m);
    Animated.spring(knob, { toValue: m === 'list' ? 0 : 1, useNativeDriver: NATIVE, speed: 18, bounciness: 7 }).start();
  };
  if (!fonts) return <View style={{ height: 560 }} />;
  return (
    <View style={{ marginTop: -44 }}>
      <View style={s.toolbar}>
        <Text style={s.toolbarText}>TODAY’S DROPS · {DROPS.length}</Text>
        <View style={s.switch}>
          <Animated.View style={[s.knob, { transform: [{ translateX: knob.interpolate({ inputRange: [0, 1], outputRange: [0, 32] }) }] }]} />
          <Pressable accessibilityLabel="List view" onPress={() => setMode('list')} style={s.seg}><Icon name="listings" size={14} color={view === 'list' ? '#1a1a1a' : '#8c8c8c'} /></Pressable>
          <Pressable accessibilityLabel="Grid view" onPress={() => setMode('grid')} style={s.seg}><Icon name="grid" size={14} color={view === 'grid' ? '#1a1a1a' : '#8c8c8c'} /></Pressable>
        </View>
      </View>
      {view === 'list' ? (
        <Carousel listRef={listRef} start={jumpTo ?? 0} />
      ) : (
        <Grid onOpen={(i) => { setJumpTo(i); setMode('list'); }} />
      )}
    </View>
  );
}

// ---------------- carousel ----------------
function Carousel({ listRef, start }: { listRef: any; start: number }) {
  const x = useRef(new Animated.Value(start * STEP)).current;
  const appear = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    Animated.timing(appear, { toValue: 1, duration: 420, easing: Easing.out(Easing.cubic), useNativeDriver: NATIVE }).start();
    if (start) setTimeout(() => listRef.current?.scrollTo({ x: start * STEP, animated: false }), 0);
  }, []);
  return (
    <Animated.View style={{ opacity: appear, transform: [{ translateY: appear.interpolate({ inputRange: [0, 1], outputRange: [14, 0] }) }] }}>
      <Animated.ScrollView
        ref={listRef}
        horizontal
        showsHorizontalScrollIndicator={false}
        snapToInterval={STEP}
        decelerationRate="fast"
        contentContainerStyle={{ paddingHorizontal: SIDE, paddingTop: 12, paddingBottom: 28, gap: GAP, alignItems: 'center' }}
        onScroll={Animated.event([{ nativeEvent: { contentOffset: { x } } }], { useNativeDriver: false })}
        scrollEventThrottle={16}
        style={WEB ? ({ scrollSnapType: 'x mandatory' } as any) : undefined}
      >
        {DROPS.map((d, i) => {
          const r = [(i - 1) * STEP, i * STEP, (i + 1) * STEP];
          const scale = x.interpolate({ inputRange: r, outputRange: [422 / 450, 1, 422 / 450], extrapolate: 'clamp' });
          const opacity = x.interpolate({ inputRange: r, outputRange: [0.7, 1, 0.7], extrapolate: 'clamp' });
          return (
            <Animated.View key={d.key} style={[{ width: CARD_W, height: CARD_H, opacity, transform: [{ scale }] }, WEB && ({ scrollSnapAlign: 'center' } as any)]}>
              <BigCard d={d} />
            </Animated.View>
          );
        })}
      </Animated.ScrollView>
    </Animated.View>
  );
}

function useCountdown(start?: number) {
  const [s, setS] = useState(start ?? 0);
  useEffect(() => { if (start == null) return; const id = setInterval(() => setS((v) => (v > 0 ? v - 1 : 0)), 1000); return () => clearInterval(id); }, []);
  return `${String(Math.floor(s / 60)).padStart(2, '0')}:${String(s % 60).padStart(2, '0')}`;
}

/** Holographic band that sweeps diagonally across a card every few seconds. */
function Holo({ w, h }: { w: number; h: number }) {
  const t = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    const loop = Animated.loop(Animated.sequence([
      Animated.timing(t, { toValue: 1, duration: 1800, easing: Easing.inOut(Easing.quad), useNativeDriver: NATIVE }),
      Animated.delay(2600),
      Animated.timing(t, { toValue: 0, duration: 0, useNativeDriver: NATIVE }),
    ]));
    loop.start(); return () => loop.stop();
  }, []);
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', top: -h * 0.25, left: 0, width: w * 1.4, height: h * 1.5, transform: [{ translateX: t.interpolate({ inputRange: [0, 1], outputRange: [-w * 1.4, w * 1.1] }) }, { rotate: '-22deg' }] }}>
      <LinearGradient start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} colors={['rgba(255,255,255,0)', 'rgba(255,211,230,0.35)', 'rgba(255,255,255,0.45)', 'rgba(207,226,255,0.35)', 'rgba(255,255,255,0)']} locations={[0.3, 0.42, 0.5, 0.58, 0.7]} style={{ flex: 1 }} />
    </Animated.View>
  );
}

function BigCard({ d }: { d: Drop }) {
  const clock = useCountdown(d.ends);
  const [price, setPrice] = useState(d.price);
  const [bids, setBids] = useState(d.bids);
  const [saved, setSaved] = useState(false);
  const [following, setFollowing] = useState(false);
  const gavel = useRef(new Animated.Value(0)).current;
  const pop = useRef(new Animated.Value(1)).current;
  const heart = useRef(new Animated.Value(1)).current;

  const bid = () => {
    gavel.setValue(0);
    Animated.timing(gavel, { toValue: 1, duration: 480, easing: Easing.out(Easing.quad), useNativeDriver: NATIVE }).start();
    setTimeout(() => {
      setPrice((p) => (p < 5 ? p + 1 : p + 5)); setBids((b) => b + 1);
      pop.setValue(1.18); Animated.spring(pop, { toValue: 1, useNativeDriver: NATIVE, speed: 14, bounciness: 12 }).start();
    }, 230);
  };
  const toggleSave = () => {
    setSaved((v) => !v);
    heart.setValue(0.7); Animated.spring(heart, { toValue: 1, useNativeDriver: NATIVE, speed: 16, bounciness: 16 }).start();
  };

  return (
    <View style={[s.face, shadow('0 24px 40px rgba(0,0,0,0.18)', { shadowColor: '#000', shadowOpacity: 0.2, shadowRadius: 20, shadowOffset: { width: 0, height: 16 }, elevation: 10 })]}>
      <View style={[StyleSheet.absoluteFill, { borderRadius: 26, overflow: 'hidden', alignItems: 'center' }]}>
        <Image source={d.img} style={{ width: CARD_W, height: CARD_H }} resizeMode="cover" />
        <LinearGradient colors={['rgba(0,0,0,0.62)', 'rgba(0,0,0,0)']} style={{ position: 'absolute', top: 0, left: 0, right: 0, height: 210 }} />
        <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(0,0,0,0.78)']} style={{ position: 'absolute', bottom: 0, left: 0, right: 0, height: 230 }} />
        <Holo w={CARD_W} h={CARD_H} />
      </View>
      {/* seller */}
      <View style={s.seller}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
          <Image source={IMG[d.avatar]} style={s.avatar} />
          <View>
            <Text style={s.sellerName}>{d.seller}</Text>
            <Text style={s.sellerSub}>Seller · ★ {d.rating}</Text>
          </View>
        </View>
        <Pressable onPress={() => setFollowing((v) => !v)} style={[s.follow, following && { backgroundColor: '#fff', borderColor: '#fff' }, WEB && ({ transitionProperty: 'background-color', transitionDuration: '200ms' } as any)]}>
          <Icon name={following ? 'check' : 'plus'} size={12} color={following ? '#1a1a1a' : '#fff'} strokeWidth={2} />
          <Text style={[s.followText, following && { color: '#1a1a1a' }]}>{following ? 'Following' : 'Follow'}</Text>
        </Pressable>
      </View>
      {/* title */}
      <View style={s.titleBox}>
        <Text style={s.title}>{d.title}</Text>
        <Text style={s.when}>{d.ends != null ? `Ends in ${clock}` : `Starts ${d.starts}`}</Text>
      </View>
      {/* bottom */}
      <View style={s.bottom}>
        <View style={{ alignItems: 'center' }}>
          <Text style={s.label}>{bids > 0 ? `Current bid · ${bids} bids` : 'Starting bid'}</Text>
          <Animated.Text style={[s.price, { transform: [{ scale: pop }] }]}>₹{price.toLocaleString('en-IN')}</Animated.Text>
        </View>
        <View style={s.controls}>
          <Pressable accessibilityLabel="Save" onPress={toggleSave} style={s.ghost}>
            <Animated.View style={{ transform: [{ scale: heart }] }}><Icon name={saved ? 'heart-filled' : 'heart'} size={18} color={saved ? '#ff4c36' : '#fff'} /></Animated.View>
          </Pressable>
          <Pressable accessibilityLabel={`Bid on ${d.title.replace('\n', ' ')}`} onPress={bid} style={({ pressed }) => [s.bidBtn, pressed && { transform: [{ scale: 0.94 }] }]}>
            <Animated.View style={[{ transformOrigin: '70% 75%' } as any, { transform: [{ rotate: gavel.interpolate({ inputRange: [0, 0.4, 0.55, 0.72, 1], outputRange: ['0deg', '-24deg', '10deg', '-3deg', '0deg'] }) }] }]}>
              <Icon name="gavel" size={24} color="#1a1a1a" />
            </Animated.View>
          </Pressable>
          <Pressable accessibilityLabel="Share" style={s.ghost}><Icon name="share" size={18} color="#fff" /></Pressable>
        </View>
      </View>
    </View>
  );
}

// ---------------- grid ----------------
function Grid({ onOpen }: { onOpen: (i: number) => void }) {
  const anims = useRef(DROPS.map(() => new Animated.Value(0))).current;
  useEffect(() => {
    Animated.stagger(70, anims.map((a) => Animated.spring(a, { toValue: 1, useNativeDriver: NATIVE, speed: 12, bounciness: 6 }))).start();
  }, []);
  return (
    <View style={s.grid}>
      {DROPS.map((d, i) => (
        <Animated.View key={d.key} style={{ opacity: anims[i], transform: [{ translateY: anims[i].interpolate({ inputRange: [0, 1], outputRange: [18, 0] }) }, { scale: anims[i].interpolate({ inputRange: [0, 1], outputRange: [0.94, 1] }) }] }}>
          <Pressable onPress={() => onOpen(i)} style={({ pressed }) => [s.small, shadow('0 12px 24px rgba(0,0,0,0.14)', { shadowColor: '#000', shadowOpacity: 0.16, shadowRadius: 12, shadowOffset: { width: 0, height: 8 }, elevation: 6 }), pressed && { transform: [{ scale: 0.97 }] }]}>
            <View style={[StyleSheet.absoluteFill, { borderRadius: 18, overflow: 'hidden', alignItems: 'center' }]}>
              <Image source={d.img} style={{ width: 171, height: 240 }} resizeMode="cover" />
              <LinearGradient colors={['rgba(0,0,0,0.62)', 'rgba(0,0,0,0)']} style={{ position: 'absolute', top: 0, left: 0, right: 0, height: 120 }} />
              <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(0,0,0,0.78)']} style={{ position: 'absolute', bottom: 0, left: 0, right: 0, height: 120 }} />
              <Holo w={171} h={240} />
            </View>
            <View style={s.smallTitleBox}>
              <Text style={s.smallTitle}>{d.title}</Text>
              <Text style={s.smallWhen}>{d.ends != null ? 'Ends in 02:32' : `Starts ${d.starts}`}</Text>
            </View>
            <View style={s.smallBottom}>
              <Text style={s.label}>{d.bids > 0 ? `Current bid · ${d.bids} bids` : 'Starting bid'}</Text>
              <Text style={s.smallPrice}>₹{d.price}</Text>
            </View>
          </Pressable>
        </Animated.View>
      ))}
    </View>
  );
}

const s = StyleSheet.create({
  toolbar: { height: 28, marginHorizontal: 24, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  toolbarText: { fontFamily: MAN_B, fontSize: 12, lineHeight: 17, letterSpacing: 0.96, color: '#5e5e5e' },
  switch: { width: 66, height: 28, borderRadius: 999, backgroundColor: '#f2f2f2', padding: 2, flexDirection: 'row', gap: 2 },
  knob: { position: 'absolute', left: 2, top: 2, width: 30, height: 24, borderRadius: 999, backgroundColor: '#fff', ...(WEB ? ({ boxShadow: '0 1px 2px rgba(0,0,0,0.08), 0 4px 16px rgba(0,0,0,0.08)' } as any) : { elevation: 2 }) },
  seg: { width: 30, height: 24, alignItems: 'center', justifyContent: 'center' },
  face: { width: CARD_W, height: CARD_H, borderRadius: 26, backgroundColor: '#2a2a2a' },
  seller: { position: 'absolute', left: 14, right: 14, top: 14, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  avatar: { width: 32, height: 32, borderRadius: 16, borderWidth: 1.5, borderColor: '#fff' },
  sellerName: { fontFamily: MAN_B, fontSize: 13, lineHeight: 18, color: '#fff' },
  sellerSub: { fontFamily: MAN_M, fontSize: 12, lineHeight: 17, color: 'rgba(255,255,255,0.8)' },
  follow: { flexDirection: 'row', alignItems: 'center', gap: 4, paddingVertical: 5, paddingLeft: 10, paddingRight: 12, borderRadius: 999, borderWidth: 1, borderColor: 'rgba(255,255,255,0.85)' },
  followText: { fontFamily: MAN_B, fontSize: 12, lineHeight: 17, color: '#fff' },
  titleBox: { position: 'absolute', left: 26, right: 26, top: 72, alignItems: 'center', gap: 6 },
  title: { fontFamily: F.semibold, fontSize: 28, lineHeight: 34, letterSpacing: -0.56, color: '#fff', textAlign: 'center' },
  when: { fontFamily: MAN_B, fontSize: 12, lineHeight: 17, color: 'rgba(255,255,255,0.85)' },
  bottom: { position: 'absolute', left: 20, right: 20, bottom: 18, alignItems: 'center', gap: 14 },
  label: { fontFamily: MAN_M, fontSize: 12, lineHeight: 17, color: 'rgba(255,255,255,0.8)' },
  price: { fontFamily: F.semibold, fontSize: 24, lineHeight: 29, letterSpacing: -0.48, color: '#fff' },
  controls: { flexDirection: 'row', alignItems: 'center', gap: 28 },
  ghost: { width: 40, height: 40, borderRadius: 20, backgroundColor: 'rgba(255,255,255,0.22)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.45)', alignItems: 'center', justifyContent: 'center' },
  bidBtn: { width: 60, height: 60, borderRadius: 30, backgroundColor: '#fff', alignItems: 'center', justifyContent: 'center', ...(WEB ? ({ boxShadow: '0 6px 16px rgba(0,0,0,0.25)' } as any) : { elevation: 6 }) },
  grid: { flexDirection: 'row', flexWrap: 'wrap', justifyContent: 'space-between', rowGap: 12, paddingHorizontal: 24, paddingTop: 12, paddingBottom: 24 },
  small: { width: 171, height: 240, borderRadius: 18, backgroundColor: '#2a2a2a' },
  smallTitleBox: { position: 'absolute', left: 12, right: 12, top: 16, alignItems: 'center', gap: 6 },
  smallTitle: { fontFamily: ONEST, fontSize: 18, lineHeight: 22, color: '#fff', textAlign: 'center' },
  smallWhen: { fontFamily: MAN_M, fontSize: 12, lineHeight: 17, color: 'rgba(255,255,255,0.85)' },
  smallBottom: { position: 'absolute', left: 12, right: 12, bottom: 12, alignItems: 'center' },
  smallPrice: { fontFamily: F.bold, fontSize: 18, lineHeight: 22, letterSpacing: -0.36, color: '#fff' },
});
