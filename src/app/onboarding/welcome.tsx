// 01 Welcome — Figma frame 13:2 (Onboarding page).
import React from 'react';
import { Image, StyleSheet, Text, useWindowDimensions, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { StatusBar } from 'expo-status-bar';
import { router } from 'expo-router';
import { useFonts } from 'expo-font';
import { PlusJakartaSans_800ExtraBold } from '@expo-google-fonts/plus-jakarta-sans/800ExtraBold';
import { Button, T } from '../../components/ui';
import { HomeIndicator, PhoneStatusBar } from '../../components/chrome';
import { TextLink, useBottomGap } from '../../components/onboardingParts';
import { C } from '../../theme/tokens';
import { IMG, ImgKey } from '../../data/images';

type Tile = { img: ImgKey; price: string; live?: boolean };
// Three staggered columns (x = 12 / 142 / 272, first tile y = -40 / -96 / -40, 150 tall, 10 gap)
const COLS: { x: number; y: number; tiles: Tile[] }[] = [
  { x: 12, y: -40, tiles: [{ img: 'phone', price: '₹62,000' }, { img: 'camera', price: '₹54,000' }, { img: 'guitar', price: '₹8,900' }] },
  { x: 142, y: -96, tiles: [{ img: 'watch', price: '₹48,500', live: true }, { img: 'console', price: '₹31,500' }, { img: 'sneakers', price: '₹4,200' }] },
  { x: 272, y: -40, tiles: [{ img: 'headphones', price: '₹2,600', live: true }, { img: 'laptop', price: '₹71,000' }, { img: 'phone', price: '₹62,000' }] },
];

export default function Welcome() {
  const [fontLoaded] = useFonts({ PlusJakartaSans_800ExtraBold });
  const { width } = useWindowDimensions();
  const ox = Math.max(0, (Math.min(width, 600) - 402) / 2);
  const pb = useBottomGap(30); // "Browse first" baseline sits 64pt above the bottom edge
  return (
    <View style={{ flex: 1, backgroundColor: C.bg.primary, overflow: 'hidden' }}>
      <StatusBar style="dark" />
      <View pointerEvents="none" style={StyleSheet.absoluteFill}>
        {COLS.map((col) => col.tiles.map((t, i) => (
          <View key={col.x + '-' + i} style={[st.tile, { left: ox + col.x, top: col.y + i * 160 }]}>
            <Image source={IMG[t.img]} style={{ width: 118, height: 150 }} resizeMode="cover" />
            <View style={[st.price, { backgroundColor: t.live ? C.bg.live : C.bg.primary }]}>
              <T v="captionBadge" c={t.live ? C.text.onBrand : C.text.primary}>{t.price}</T>
            </View>
          </View>
        )))}
        <LinearGradient colors={['rgba(255,255,255,0)', '#ffffff', '#ffffff']} locations={[0, 0.75, 1]} style={st.fade} />
        <View style={[st.fill, { top: 500 }]} />
      </View>

      <View style={{ flex: 1, justifyContent: 'flex-end', paddingHorizontal: 24, paddingBottom: pb }}>
        <View style={{ gap: 12 }}>
          <Text style={[st.wordmark, fontLoaded ? null : { fontWeight: '800' }]} accessibilityRole="header">vingo</Text>
          <T v="titleXL">{'Pre-owned. Re-verified.\nAt your door tomorrow.'}</T>
          <T v="bodyMedium" c={C.text.secondary} style={{ maxWidth: 340 }}>
            Bid, buy or sell phones, watches, cameras and more with people near you. Vingo checks every item before it ships.
          </T>
        </View>
        <Button label="Continue with phone" variant="dark" style={{ marginTop: 24 }} onPress={() => router.push('/onboarding/login')} />
        <TextLink label="Browse first" style={{ marginTop: 22 }} onPress={() => router.replace('/home')} />
      </View>

      <PhoneStatusBar style="dark" />
      <HomeIndicator />
    </View>
  );
}

const st = StyleSheet.create({
  tile: { position: 'absolute', width: 118, height: 150, borderRadius: 16, overflow: 'hidden' },
  price: { position: 'absolute', left: 8, top: 120, height: 22, paddingHorizontal: 8, paddingVertical: 4, borderRadius: 999, justifyContent: 'center' },
  fade: { position: 'absolute', left: 0, right: 0, top: 250, height: 250 },
  fill: { position: 'absolute', left: 0, right: 0, bottom: 0, backgroundColor: '#ffffff' },
  wordmark: { fontFamily: 'PlusJakartaSans_800ExtraBold', fontSize: 36, lineHeight: 40, letterSpacing: -1.5, color: C.text.brand, alignSelf: 'flex-start' },
});
