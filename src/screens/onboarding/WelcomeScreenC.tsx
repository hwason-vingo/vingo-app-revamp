// Figma "C · 01 Welcome" 72:1892 (434 × 906 frame with a carousel card). The older copy 41:176 is the
// masonry wall (same as 01 Welcome, "Browse first" at 13px) — ignored; 72:1892 is the current one.
// The frame has a 40px corner radius + card shadow because it is drawn as a device; that is the
// phone frame's job here, so it is not reproduced.
import React from 'react';
import { Image, StyleSheet, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useNav } from '../../app/nav';
import { ScreenFrame, useEmbedded } from '../../app/chrome';
import { useStepNav } from './flowContext';
import { Button, Text } from '../../components';
import { photos } from '../../assets/images';
import { fontFamilyExtraBold, useTheme } from '../../theme';
import { BottomBlock, TextLink } from './parts';

interface CardSpec { left: number; top: number; w: number; h: number; r: number; pillFont: number; pillPadX: number; pillPadY: number; pillInset: number }
export const CENTER: CardSpec = { left: 51.2, top: 81, w: 299.72, h: 381, r: 40.64, pillFont: 27.94, pillPadX: 20.32, pillPadY: 10.16, pillInset: 20.32 };
export const SIDE = { w: 252.4, h: 320.84, r: 34.22, pillFont: 23.53, pillPadX: 17.11, pillPadY: 8.56, pillInset: 17.11, top: 121.1 };
const CARDS: CardSpec[] = [
  CENTER,
  { ...SIDE, left: 375.58 },
  { ...SIDE, left: -226 },
];

export function WelcomeScreenC() {
  const nav = useNav();
  const step = useStepNav();
  const embedded = useEmbedded();
  const { colors } = useTheme();
  return (
    <ScreenFrame statusBar="Dark" background="bgPrimary">
      <LinearGradient colors={[colors.bgBrandSubtle, colors.bgPrimary]} style={StyleSheet.absoluteFill} pointerEvents="none" />
      {!embedded && <View pointerEvents="none" style={StyleSheet.absoluteFill}>
        {CARDS.map((c, i) => (
          <View key={i} style={{ position: 'absolute', left: c.left, top: c.top, width: c.w, height: c.h, borderRadius: c.r, overflow: 'hidden' }}>
            <Image source={photos.console} resizeMode="cover" style={[StyleSheet.absoluteFill, { width: '100%', height: '100%' }]} />
            {i > 0 && <View pointerEvents="none" style={[StyleSheet.absoluteFill, { backgroundColor: colors.bgBrandSubtle, opacity: 0.3 }]} />}
            <View style={{ position: 'absolute', left: c.pillInset, bottom: c.pillInset, paddingHorizontal: c.pillPadX, paddingVertical: c.pillPadY, borderRadius: 999, backgroundColor: colors.bgPrimary }}>
              <Text variant="captionBadge" style={{ fontSize: c.pillFont, lineHeight: c.pillFont * 1.273, letterSpacing: c.pillFont * 0.0091 }}>₹31,500</Text>
            </View>
          </View>
        ))}
      </View>}

      <BottomBlock bottomEdge={808}>
        <View style={{ gap: 12 }}>
          <Text variant="displayLarge" color="textBrand" style={{ fontFamily: fontFamilyExtraBold, fontSize: 36, lineHeight: 40, letterSpacing: -1.5 }}>vingo</Text>
          <Text variant="titleXL">{'Pre-owned. Re-verified.\nAt your door tomorrow.'}</Text>
          <Text variant="bodyMedium" color="textSecondary" style={{ width: 340 }}>
            Bid, buy or sell phones, watches, cameras and more with people near you. Vingo checks every item before it ships.
          </Text>
        </View>
        <Button label="Continue with phone" variant="Dark" fullWidth style={{ marginTop: 24 }} onPress={() => step('login-c')} />
        <View style={{ alignSelf: 'center', marginTop: 22 }}>
          <TextLink variant="bodySmallStrong" label="Browse first" onPress={() => nav.go('explore')} />
        </View>
      </BottomBlock>
    </ScreenFrame>
  );
}
