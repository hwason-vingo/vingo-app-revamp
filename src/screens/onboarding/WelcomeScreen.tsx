// 01 · Welcome — concave cylinder ("drum") carousel + copy. Ported from the onboarding prototype.
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Image, PanResponder, Pressable, StyleSheet, Text, View, ViewStyle } from 'react-native';
import { router } from 'expo-router';
import { SvgXml } from 'react-native-svg';
import { HomeIndicator, PhoneStatusBar } from '../../components/chrome';
import { VINGO_LOGO } from './logo';
import { FadeUp, OB, PHOTO, PhotoKey, PillButton, T, WEB } from './parts';

const ITEMS: PhotoKey[] = ['console', 'phone', 'watch', 'camera', 'laptop', 'headphones'];
const N = ITEMS.length;
const STEP = 68; // degrees between neighbouring cards
const R = 230; // drum radius
const P = 900; // perspective
const CARD_W = 271;
const CARD_H = 344;
const K = 90, C = 19; // spring: critically damped, long smooth settle
const AUTO_EVERY = 1300, RESUME_AFTER = 3500, DRAG_PX = 230;

const mod = (a: number, n: number) => ((a % n) + n) % n;

/**
 * The prototype places each card with `translateZ(R) rotateY(-θ) translateZ(-R)` under a 900px
 * perspective. React Native has no translateZ, so the same projection is done by hand:
 * the card centre lands at (R·sinθ, R·(1−cosθ)) and depth becomes a perspective scale.
 */
function cardTransform(theta: number) {
  const rad = (theta * Math.PI) / 180;
  const z = R * (1 - Math.cos(rad));
  const k = P / (P - z);
  return [{ perspective: P }, { translateX: R * Math.sin(rad) * k }, { scale: k }, { rotateY: `${-theta}deg` }];
}

function Drum() {
  const st = useRef({ pos: 0, vel: 0, target: 0, dragging: false, lastInteract: -1e9, lastAdvance: 0, startPos: 0, samples: [] as [number, number][] }).current;
  const [, tick] = useState(0);

  useEffect(() => {
    let raf = 0, last = Date.now();
    st.lastAdvance = last;
    const loop = () => {
      const t = Date.now();
      const dt = Math.min(0.033, (t - last) / 1000);
      last = t;
      if (!st.dragging) {
        for (let k = 0; k < 4; k++) { const h = dt / 4; st.vel += (K * (st.target - st.pos) - C * st.vel) * h; st.pos += st.vel * h; }
        const idle = t - st.lastInteract > RESUME_AFTER;
        if (idle && t - st.lastAdvance > AUTO_EVERY && Math.abs(st.pos - st.target) < 0.01) { st.target += 1; st.lastAdvance = t; }
        if (!idle) st.lastAdvance = t;
      }
      tick((n) => (n + 1) % 1e6);
      raf = requestAnimationFrame(loop);
    };
    raf = requestAnimationFrame(loop);
    return () => cancelAnimationFrame(raf);
  }, []);

  const pan = useRef(PanResponder.create({
    onStartShouldSetPanResponder: () => true,
    onMoveShouldSetPanResponder: (_, g) => Math.abs(g.dx) > 4,
    onPanResponderGrant: () => { st.dragging = true; st.startPos = st.pos; st.vel = 0; st.samples = [[Date.now(), st.pos]]; st.lastInteract = Date.now(); },
    onPanResponderMove: (_, g) => { st.pos = st.startPos - g.dx / DRAG_PX; st.samples.push([Date.now(), st.pos]); if (st.samples.length > 6) st.samples.shift(); },
    onPanResponderRelease: () => release(),
    onPanResponderTerminate: () => release(),
  })).current;
  const release = () => {
    st.dragging = false; st.lastInteract = Date.now();
    const [t0, p0] = st.samples[0], [t1, p1] = st.samples[st.samples.length - 1];
    st.vel = t1 - t0 > 0 ? (p1 - p0) / ((t1 - t0) / 1000) : 0;
    st.target = Math.round(st.pos + st.vel * 0.18);
  };

  const speed = Math.abs(st.vel);
  const cards = ITEMS.map((k, i) => {
    let off = i - st.pos; off -= N * Math.round(off / N);
    const theta = off * STEP, a = Math.abs(theta);
    return { k, theta, a };
  }).sort((x, y) => y.a - x.a); // far cards first, centre card on top

  return (
    <View style={s.stage} {...pan.panHandlers}>
      {cards.map(({ k, theta, a }) => {
        const side = Math.min(1, a / STEP);
        const blur = Math.min(12, speed * 3.5) * 0.35 + side * 1.2;
        return (
          <View key={k} style={[s.card, { opacity: a > 88 ? 0 : 1, transform: cardTransform(theta) as any }, WEB && blur > 0.05 ? ({ filter: `blur(${blur.toFixed(2)}px)` } as ViewStyle) : null]}>
            <Image source={PHOTO[k]} style={{ width: CARD_W, height: CARD_H }} resizeMode="cover" />
            <View style={[StyleSheet.absoluteFill, { backgroundColor: '#fff', opacity: side * 0.42 }]} />
            <View style={s.rim} pointerEvents="none" />
          </View>
        );
      })}
    </View>
  );
}

export function WelcomeScreen() {
  return (
    <View style={s.root}>
      <PhoneStatusBar />
      <Drum />
      <View style={s.copy}>
        <FadeUp d={0}><SvgXml xml={VINGO_LOGO} width={120} height={36} /></FadeUp>
        <FadeUp d={1} style={{ marginTop: 12 }}><Text style={T.xl}>{'Pre-owned. Re-verified.\nAt your door tomorrow.'}</Text></FadeUp>
        <FadeUp d={2} style={{ marginTop: 12, width: 340 }}>
          <Text style={[T.bm, T.sec]}>Bid, buy or sell phones, watches, cameras and more with people near you. Vingo checks every item before it ships.</Text>
        </FadeUp>
      </View>
      <FadeUp d={3} style={s.cta}><PillButton label="Continue with phone" onPress={() => router.push('/onboarding/login')} /></FadeUp>
      <FadeUp d={4} style={s.browse}>
        <Pressable onPress={() => router.replace('/home')} hitSlop={10}>
          <Text style={[T.bss, T.u, { textAlign: 'center' }]}>Browse first</Text>
        </Pressable>
      </FadeUp>
      <HomeIndicator color={OB.text} />
    </View>
  );
}

const s = StyleSheet.create({
  root: { flex: 1, backgroundColor: OB.bg, overflow: 'hidden' },
  stage: { position: 'absolute', left: 0, right: 0, top: 104, height: CARD_H },
  card: {
    position: 'absolute', left: '50%', marginLeft: -CARD_W / 2, top: 0, width: CARD_W, height: CARD_H, borderRadius: 36, overflow: 'hidden', backfaceVisibility: 'hidden', backgroundColor: OB.bgSecondary,
    ...(WEB ? ({ boxShadow: '0 18px 36px -20px rgba(26,26,26,.35)' } as object) : { shadowColor: '#1a1a1a', shadowOpacity: 0.25, shadowRadius: 18, shadowOffset: { width: 0, height: 18 } }),
  },
  rim: { ...StyleSheet.absoluteFill, borderRadius: 36, borderWidth: 1, borderColor: 'rgba(255,255,255,0.28)' },
  copy: { position: 'absolute', left: 24, right: 24, top: 500 },
  cta: { position: 'absolute', left: 24, right: 24, top: 712 },
  browse: { position: 'absolute', left: 24, right: 24, top: 790 },
});

