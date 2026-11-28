// 07 You won — Figma frame 13:348 (Onboarding page).
// (Figma draws the frame at 30% opacity as a transition state; this is its resting state.)
import React, { useEffect, useRef } from 'react';
import { Animated, Image, Platform, StyleSheet, useWindowDimensions, View } from 'react-native';
import Svg, { Defs, Ellipse, RadialGradient, Rect, Stop } from 'react-native-svg';
import { router, useLocalSearchParams } from 'expo-router';
import { StatusBar } from 'expo-status-bar';
import { Button, T } from '../../components/ui';
import { HomeIndicator, PhoneStatusBar, useMode } from '../../components/chrome';
import { Ico, TextLink, onboarding, useBottomGap } from '../../components/onboardingParts';
import { C, prim } from '../../theme/tokens';
import { IMG } from '../../data/images';

const inr = (n: number) => '₹' + n.toLocaleString('en-IN');
// Confetti: [x, y, Figma rotation (ccw°), colour]
const CONFETTI: [number, number, number, string][] = [
  [60, 150, 0, C.bg.brand], [320, 130, 30, C.bg.live], [90, 300, 60, C.surface.sun], [300, 320, -20, C.bg.brand],
  [40, 230, 15, C.surface.mint], [350, 240, 45, C.bg.live], [200, 110, -35, C.bg.inverse], [150, 350, 10, C.surface.peach],
];
const NATIVE = Platform.OS !== 'web';

export default function Won() {
  const { price, max } = useLocalSearchParams<{ price?: string; max?: string }>();
  const paid = Number(price) || 2700;
  const cap = Number(max) || 3000;
  const { width } = useWindowDimensions();
  const ox = Math.max(0, (Math.min(width, 600) - 402) / 2);
  const pb = useBottomGap(30);
  const cardW = width - 48;
  const gx = cardW - 34; // glow centre: 210 + 110 on the 354pt card
  const { setMode } = useMode();
  const drop = useRef(new Animated.Value(0)).current;
  const pop = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    Animated.parallel([
      Animated.timing(drop, { toValue: 1, duration: 900, useNativeDriver: NATIVE }),
      Animated.spring(pop, { toValue: 1, friction: 6, tension: 80, useNativeDriver: NATIVE }),
    ]).start();
  }, []);

  return (
    <View style={{ flex: 1, backgroundColor: C.bg.primary }}>
      <StatusBar style="dark" />
      <Animated.View pointerEvents="none" style={[StyleSheet.absoluteFill, { opacity: drop, transform: [{ translateY: drop.interpolate({ inputRange: [0, 1], outputRange: [-40, 0] }) }] }]}>
        <Svg width={402} height={400} style={{ marginLeft: ox }}>
          {CONFETTI.map(([x, y, r, c], i) => <Rect key={i} width={10} height={18} rx={3} fill={c} transform={`translate(${x} ${y}) rotate(${-r})`} />)}
        </Svg>
      </Animated.View>
      <Animated.View style={[s.hero, { left: ox + 111, transform: [{ scale: pop.interpolate({ inputRange: [0, 1], outputRange: [0.85, 1] }) }] }]}>
        <Image source={IMG['3d-headphones']} resizeMode="contain" style={[{ position: 'absolute', left: 20, top: 12, width: 140, height: 158 }, !NATIVE && ({ mixBlendMode: 'multiply' } as any)]} />
      </Animated.View>
      <View style={s.copy}>
        <T v="titleXL" style={{ textAlign: 'center', alignSelf: 'stretch' }} accessibilityRole="header">You won it for {inr(paid)}</T>
        <T v="bodyMedium" c={C.text.secondary} style={{ textAlign: 'center', width: 330, maxWidth: '100%' }}>
          Your max was {inr(cap)}, but Vingo only bid what it took to stay ahead. That's proxy bidding, and it works the same on every real auction.
        </T>
      </View>

      <View style={{ flex: 1, justifyContent: 'flex-end', paddingHorizontal: 24, paddingBottom: pb }}>
        <View style={s.credit}>
          <Svg width={cardW} height={132} style={StyleSheet.absoluteFill}>
            <Defs>
              {/* Brand ellipse (220×220 at 210,-60) with a 60pt layer blur */}
              <RadialGradient id="glow" cx={gx} cy={50} r={170} gradientUnits="userSpaceOnUse">
                <Stop offset="0" stopColor={prim.iris600} stopOpacity={1} />
                <Stop offset="0.45" stopColor={prim.iris600} stopOpacity={0.92} />
                <Stop offset="0.65" stopColor={prim.iris600} stopOpacity={0.5} />
                <Stop offset="0.85" stopColor={prim.iris600} stopOpacity={0.12} />
                <Stop offset="1" stopColor={prim.iris600} stopOpacity={0} />
              </RadialGradient>
            </Defs>
            <Ellipse cx={gx} cy={50} rx={170} ry={170} fill="url(#glow)" />
          </Svg>
          <T v="displayLarge" c={C.text.inverse}>₹200</T>
          <T v="bodySmallStrong" c={C.text.inverse} style={{ marginTop: 8 }}>First-bid credit · added to your wallet</T>
          <T v="caption" c={C.text.tertiary} style={{ marginTop: 4 }}>Use it on any auction in the next 14 days</T>
          <View style={{ position: 'absolute', right: 24, top: 24 }}><Ico name="verified" size={28} color={C.icon.inverse} /></View>
        </View>
        <Button label="Start exploring" variant="primary" style={{ marginTop: 50 }} onPress={() => router.replace('/home')} />
        <TextLink
          label="I'm here to sell instead"
          style={{ marginTop: 22 }}
          onPress={() => { onboarding.intent = 'sell'; setMode('selling'); router.replace('/selling/today'); }}
        />
      </View>
      <PhoneStatusBar style="dark" />
      <HomeIndicator />
    </View>
  );
}

const s = StyleSheet.create({
  hero: { position: 'absolute', top: 150, width: 180, height: 180, borderRadius: 90, backgroundColor: C.surface.sun },
  copy: { position: 'absolute', top: 356, left: 24, right: 24, alignItems: 'center', gap: 10 },
  credit: { height: 132, borderRadius: 20, backgroundColor: C.bg.inverse, overflow: 'hidden', padding: 24 },
});
