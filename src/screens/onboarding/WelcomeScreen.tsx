// Figma "01 Welcome" 13:2 — live listing wall (3 auto-scrolling columns) + copy + CTA.
import React, { useEffect, useRef } from 'react';
import { Animated, AccessibilityInfo, Easing, Image, Platform, StyleSheet, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useNav } from '../../app/nav';
import { ScreenFrame } from '../../app/chrome';
import { Button, Text } from '../../components';
import { photos } from '../../assets/images';
import { fontFamilyExtraBold, radius, spacing, useTheme } from '../../theme';
import { WALL_COLUMNS, type WallColumn } from './data';
import { BottomBlock, TextLink, transparent } from './parts';

const TILE_W = 118;
const TILE_H = 150;
const STRIDE = TILE_H + 10;       // 160
const CYCLE = STRIDE * 3;          // 3 distinct tiles per column
/** Set false to freeze the wall (used for pixel comparison against the Figma frame). */
const ANIMATE = true;

/** One column of price-tagged photos drifting vertically in a seamless loop. */
function WallColumnView({ col, direction, seconds, still }: { col: WallColumn; direction: 1 | -1; seconds: number; still: boolean }) {
  const { colors } = useTheme();
  const t = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    if (still) return;
    const loop = Animated.loop(
      Animated.timing(t, { toValue: 1, duration: seconds * 1000, easing: Easing.linear, useNativeDriver: Platform.OS !== 'web' }),
    );
    loop.start();
    return () => loop.stop();
  }, [t, seconds, still]);
  const translateY = t.interpolate({ inputRange: [0, 1], outputRange: [0, direction * CYCLE] });
  const idx = [-3, -2, -1, 0, 1, 2, 3, 4, 5, 6];
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', left: col.x, top: col.y0, width: TILE_W, transform: [{ translateY }] }}>
      {idx.map((i) => {
        const tile = col.tiles[((i % 3) + 3) % 3];
        return (
          <View key={i} style={[styles.tile, { top: i * STRIDE }]}>
            <Image source={photos[tile.photo]} style={[StyleSheet.absoluteFill, { width: '100%', height: '100%' }]} resizeMode="cover" />
            <View style={[styles.price, { backgroundColor: tile.live ? colors.bgLive : colors.bgPrimary }]}>
              <Text variant="captionBadge" color={tile.live ? 'textOnBrand' : 'textPrimary'}>{tile.price}</Text>
            </View>
          </View>
        );
      })}
    </Animated.View>
  );
}

export function WelcomeScreen() {
  const nav = useNav();
  const { colors } = useTheme();
  const [still, setStill] = React.useState(!ANIMATE);
  useEffect(() => {
    AccessibilityInfo.isReduceMotionEnabled?.().then((v) => v && setStill(true)).catch(() => {});
  }, []);
  return (
    <ScreenFrame statusBar="Dark">
      {/* listing wall, clipped to the top 500px (Figma frame is not clipped, the fade hides the rest) */}
      <View style={styles.wall} pointerEvents="none">
        <WallColumnView col={WALL_COLUMNS[0]} direction={1} seconds={32} still={still} />
        <WallColumnView col={WALL_COLUMNS[1]} direction={-1} seconds={40} still={still} />
        <WallColumnView col={WALL_COLUMNS[2]} direction={1} seconds={36} still={still} />
      </View>
      <LinearGradient
        pointerEvents="none"
        colors={[transparent(colors.bgPrimary), colors.bgPrimary, colors.bgPrimary]}
        locations={[0, 0.75, 1]}
        style={styles.fade}
      />

      <BottomBlock bottomEdge={810} style={{ alignItems: 'flex-start' }}>
        <View style={{ gap: 12 }}>
          <Text variant="displayLarge" color="textBrand" style={styles.wordmark}>vingo</Text>
          <Text variant="titleXL">{'Pre-owned. Re-verified.\nAt your door tomorrow.'}</Text>
          <Text variant="bodyMedium" color="textSecondary" style={{ width: 340 }}>
            Bid, buy or sell phones, watches, cameras and more with people near you. Vingo checks every item before it ships.
          </Text>
        </View>
        <Button label="Continue with phone" variant="Dark" fullWidth style={{ marginTop: 24 }} onPress={() => nav.go('login')} />
        <View style={{ alignSelf: 'center', marginTop: 22 }}>
          <TextLink label="Browse first" onPress={() => nav.go('explore')} />
        </View>
      </BottomBlock>
    </ScreenFrame>
  );
}

const styles = StyleSheet.create({
  wall: { position: 'absolute', left: 0, right: 0, top: 0, height: 500, overflow: 'hidden' },
  fade: { position: 'absolute', left: 0, right: 0, top: 250, height: 250 },
  tile: { position: 'absolute', left: 0, width: TILE_W, height: TILE_H, borderRadius: radius.lg, overflow: 'hidden' },
  price: {
    position: 'absolute', left: 8, bottom: 8, paddingHorizontal: spacing[8], paddingVertical: spacing[4],
    borderRadius: radius.full, justifyContent: 'center',
  },
  wordmark: { fontFamily: fontFamilyExtraBold, fontSize: 36, lineHeight: 40, letterSpacing: -1.5 },
});
