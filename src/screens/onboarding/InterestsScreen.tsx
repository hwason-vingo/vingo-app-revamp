// 03 · Pick what you're into — tile grid with pop/check micro-interactions; "More" expands in place.
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { router } from 'expo-router';
import { LinearGradient } from 'expo-linear-gradient';
import { SvgXml } from 'react-native-svg';
import { HomeIndicator, PhoneStatusBar } from '../../components/chrome';
import { EASE, FadeUp, ICON, NATIVE, OB, PHOTO, PhotoKey, PillButton, SPRING, T } from './parts';

type Tile = { k: PhotoKey; l: string; x: number; y: number; sel?: boolean };
// Positions from Figma "C · 03 Pick interests"
const TILES: Tile[] = [
  { k: 'phone', l: 'Phones', x: 24, y: 208, sel: true }, { k: 'laptop', l: 'Laptops', x: 146, y: 208 }, { k: 'watch', l: 'Watches', x: 268, y: 208, sel: true },
  { k: 'console', l: 'Gaming', x: 24, y: 354 }, { k: 'camera', l: 'Cameras', x: 146, y: 354, sel: true }, { k: 'headphones', l: 'Audio', x: 268, y: 354, sel: true },
  { k: 'sneakers', l: 'Sneakers', x: 24, y: 500 }, { k: 'guitar', l: 'Music', x: 146, y: 500 },
];
// "More" reveals the rest of the catalogue
const XTILES: Tile[] = [
  { k: 'collectibles', l: 'Collectibles', x: 268, y: 500 },
  { k: 'kids', l: 'Kids & Baby', x: 24, y: 646 }, { k: 'art', l: 'Art & Handmade', x: 146, y: 646 }, { k: 'pets', l: 'Pets', x: 268, y: 646 },
  { k: 'tablets', l: 'Tablets', x: 24, y: 792 }, { k: 'morefinds', l: 'More finds', x: 146, y: 792 },
];
const SIZE = 110;
const easeIO = (u: number) => (u < 0.5 ? 4 * u * u * u : 1 - Math.pow(-2 * u + 2, 3) / 2);

/** One tile: spring entrance, inset border + check badge when selected, pop on tap. */
function TileView({ t, selected, onToggle, show, delay }: { t: Tile; selected: boolean; onToggle: () => void; show: boolean; delay: number }) {
  const enter = useRef(new Animated.Value(0)).current;
  const pop = useRef(new Animated.Value(1)).current;
  const check = useRef(new Animated.Value(0)).current;
  const first = useRef(true);

  useEffect(() => {
    Animated.timing(enter, { toValue: show ? 1 : 0, duration: show ? 550 : 250, delay: show ? delay : 0, easing: show ? SPRING : EASE, useNativeDriver: NATIVE }).start();
  }, [show]);
  useEffect(() => {
    // badges land after the tiles on entry, then follow taps immediately
    const d = first.current ? delay + 280 : 0;
    first.current = false;
    Animated.timing(check, { toValue: selected ? 1 : 0, duration: 350, delay: d, easing: SPRING, useNativeDriver: NATIVE }).start();
  }, [selected]);

  const tap = () => {
    pop.setValue(0.92);
    Animated.timing(pop, { toValue: 1, duration: 450, easing: SPRING, useNativeDriver: NATIVE }).start();
    onToggle();
  };
  const opacity = enter.interpolate({ inputRange: [0, 0.6, 1], outputRange: [0, 1, 1], extrapolate: 'clamp' });
  const scale = enter.interpolate({ inputRange: [0, 1], outputRange: [0.86, 1] });
  return (
    <>
      <Animated.View pointerEvents={show ? 'auto' : 'none'} style={[s.tile, { left: t.x, top: t.y, opacity, transform: [{ scale: Animated.multiply(scale, pop) }] }]}>
        <Pressable onPress={tap} style={StyleSheet.absoluteFill}>
          <Image source={PHOTO[t.k]} style={{ width: SIZE, height: SIZE }} resizeMode="cover" />
          {selected ? <View style={s.selBorder} pointerEvents="none" /> : null}
        </Pressable>
      </Animated.View>
      <Animated.View pointerEvents="none" style={[s.check, { left: t.x + 82, top: t.y + 6, opacity: Animated.multiply(check.interpolate({ inputRange: [0, 0.3, 1], outputRange: [0, 1, 1], extrapolate: 'clamp' }), opacity), transform: [{ scale: check }] }]}>
        <SvgXml xml={ICON.check} width={12} height={12} />
      </Animated.View>
      <Animated.Text numberOfLines={1} pointerEvents="none" style={[T.bms, s.lbl, { left: t.x - 20, top: t.y + 118, opacity, transform: [{ translateY: enter.interpolate({ inputRange: [0, 1], outputRange: [10, 0] }) }] }]}>{t.l}</Animated.Text>
    </>
  );
}

export function InterestsScreen() {
  const [sel, setSel] = useState<Record<string, boolean>>(() => Object.fromEntries(TILES.map((t) => [t.k, !!t.sel])));
  const [open, setOpen] = useState(false);
  const scroller = useRef<any>(null);
  const y = useRef(0);
  const moreFade = useRef(new Animated.Value(1)).current;
  const progress = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    Animated.timing(progress, { toValue: 1, duration: 800, delay: 250, easing: EASE, useNativeDriver: NATIVE }).start();
  }, []);

  const scrollTo = (to: number, dur: number, delay: number) => {
    setTimeout(() => {
      const from = y.current, t0 = Date.now();
      const step = () => {
        const u = Math.min(1, (Date.now() - t0) / dur);
        scroller.current?.scrollTo({ y: from + (to - from) * easeIO(u), animated: false });
        if (u < 1) requestAnimationFrame(step);
      };
      requestAnimationFrame(step);
    }, delay);
  };
  const setMore = (o: boolean) => {
    setOpen(o);
    Animated.timing(moreFade, { toValue: o ? 0 : 1, duration: o ? 200 : 350, delay: o ? 0 : 200, easing: EASE, useNativeDriver: NATIVE }).start();
    scrollTo(o ? 270 : 0, o ? 750 : 600, o ? 260 : 0);
  };
  const count = Object.values(sel).filter(Boolean).length;
  const toggle = (k: string) => setSel((m) => ({ ...m, [k]: !m[k] }));

  return (
    <View style={s.root}>
      <ScrollView ref={scroller} style={StyleSheet.absoluteFill} showsVerticalScrollIndicator={false} scrollEventThrottle={16} onScroll={(e) => { y.current = e.nativeEvent.contentOffset.y; }}
        contentContainerStyle={{ height: open ? 1000 + 116 : 758 + 116 }}>
        <FadeUp d={0} style={[s.abs, { top: 120 }]}><Text style={T.xl}>Pick what you're into</Text></FadeUp>
        <FadeUp d={1} style={[s.abs, { top: 160 }]}><Text style={[T.bm, T.sec]}>We'll put these first on Explore. Choose 3 or more.</Text></FadeUp>

        {TILES.map((t, i) => <TileView key={t.k} t={t} show delay={(i + 2) * 45 + 160} selected={!!sel[t.k]} onToggle={() => toggle(t.k)} />)}

        {/* More tile — fades away as the extra categories pop in */}
        <FadeUp d={10} style={{ position: 'absolute', left: 268, top: 500, width: SIZE, height: SIZE }}>
          <Animated.View pointerEvents={open ? 'none' : 'auto'} style={{ opacity: moreFade, transform: [{ scale: moreFade.interpolate({ inputRange: [0, 1], outputRange: [0.8, 1] }) }] }}>
            <Pressable onPress={() => setMore(true)}>
              <View style={s.moreTile}><SvgXml xml={ICON.more} width={24} height={24} /></View>
              <Text style={[T.bms, s.moreLbl]}>More</Text>
            </Pressable>
          </Animated.View>
        </FadeUp>

        {XTILES.map((t, i) => <TileView key={t.k} t={t} show={open} delay={i * 60 + 230} selected={!!sel[t.k]} onToggle={() => toggle(t.k)} />)}
        {open ? (
          <FadeUp d={0} from={10} style={{ position: 'absolute', left: 0, right: 0, top: 944, alignItems: 'center' }}>
            <Pressable onPress={() => setMore(false)} hitSlop={10}><Text style={[T.bms, T.u]}>Show less</Text></Pressable>
          </FadeUp>
        ) : null}
      </ScrollView>

      {/* pinned top band */}
      <LinearGradient pointerEvents="none" colors={['#fff', '#fff', 'rgba(255,255,255,0)']} locations={[0, 0.88, 1]} style={s.topband} />
      <PhoneStatusBar />
      <Pressable onPress={() => (router.canGoBack() ? router.back() : router.replace('/onboarding/login'))} style={s.back} hitSlop={8} accessibilityLabel="Back">
        <SvgXml xml={ICON.back} width={22} height={22} />
      </Pressable>
      <View style={s.progress}>
        <Animated.View style={[s.progressFill, { transform: [{ translateX: progress.interpolate({ inputRange: [0, 1], outputRange: [-258, 0] }) }] }]} />
      </View>
      <Pressable onPress={() => router.replace('/onboarding/splash')} style={s.skip} hitSlop={8}><Text style={[T.bss, T.u]}>Skip</Text></Pressable>

      <View style={s.footer}>
        <Text style={[T.bms, { position: 'absolute', left: 24, top: 22 }]}>{count} picked</Text>
        <PillButton label="Continue" style={{ position: 'absolute', right: 24, top: 4 }} onPress={() => router.replace('/onboarding/splash')} />
        <HomeIndicator color={OB.text} />
      </View>
    </View>
  );
}

const s = StyleSheet.create({
  root: { flex: 1, backgroundColor: OB.bg },
  abs: { position: 'absolute', left: 24, right: 24 },
  tile: { position: 'absolute', width: SIZE, height: SIZE, borderRadius: 20, overflow: 'hidden', backgroundColor: OB.bgSecondary },
  selBorder: { ...StyleSheet.absoluteFill, borderRadius: 20, borderWidth: 2.5, borderColor: OB.text },
  check: { position: 'absolute', width: 22, height: 22, borderRadius: 11, backgroundColor: OB.text, alignItems: 'center', justifyContent: 'center', zIndex: 2 },
  lbl: { position: 'absolute', width: SIZE + 40, textAlign: 'center' }, // single line, may overhang the tile like the prototype's nowrap
  moreTile: { width: SIZE, height: SIZE, borderRadius: 20, backgroundColor: OB.bgSecondary, alignItems: 'center', justifyContent: 'center' },
  moreLbl: { position: 'absolute', top: 118, width: SIZE, textAlign: 'center' },
  topband: { position: 'absolute', left: 0, right: 0, top: 0, height: 106 },
  back: { position: 'absolute', left: 20, top: 70, width: 30, height: 30, alignItems: 'center', justifyContent: 'center' },
  progress: { position: 'absolute', left: 72, top: 84, width: 258, height: 4, borderRadius: 2, backgroundColor: OB.borderSubtle, overflow: 'hidden' },
  progressFill: { width: 258, height: 4, borderRadius: 2, backgroundColor: OB.text },
  skip: { position: 'absolute', right: 24, top: 73 },
  footer: { position: 'absolute', left: 0, right: 0, bottom: 0, height: 116, backgroundColor: '#fff', borderTopWidth: 1, borderTopColor: OB.borderSubtle },
});
