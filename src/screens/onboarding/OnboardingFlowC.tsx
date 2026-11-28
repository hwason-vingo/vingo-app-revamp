/**
 * Variant-C onboarding as ONE continuous flow, with the Figma prototype's Smart Animate transitions
 * (notes Note/1→2 47:705, Note/2→3 47:711, Note/3→4 47:717 — "SMART ANIMATE · 700ms"):
 *
 *   1→2  Grid → strip  the carousel card shrinks into a 64px strip under the header; prices fade,
 *                      the copy cross-fades into the form.
 *   2→3  Strip → grid  the strip expands into the interest grid; tiles keep their photos, gain labels
 *                      and selection rings.
 *   3→4  Grid → pins   the tiles shrink into round pins on the map; picks land inside the radius,
 *                      the rest stay faint outside it.
 *
 * Mechanics: one Animated value `p` (0..3 = step). The 8 photo tiles are a shared layer whose
 * geometry is interpolated from per-step layouts, so a tile is the *same* view on every screen.
 * The four screens (WelcomeScreenC … AreaScreenC) render embedded (no background / chrome / tiles)
 * and cross-fade on top. Opening a single step from the gallery just starts with p = that step,
 * which is pixel-identical to the static Figma frame.
 */
import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { Animated, Easing, Image, StyleSheet, View } from 'react-native';
import { useNav } from '../../app/nav';
import { EmbeddedProvider, ScreenFrame } from '../../app/chrome';
import type { ScreenId } from '../../app/ids';
import { photos, type PhotoName } from '../../assets/images';
import { Icon } from '../../icons/Icon';
import { Text } from '../../components';
import { useTheme } from '../../theme';
import { INTERESTS, INTERESTS_PICKED_DEFAULT } from './data';
import { FlowContext } from './flowContext';
import { usePos } from './parts';
import { AreaScreenC } from './AreaScreen';
import { InterestsScreenC } from './InterestsScreen';
import { LoginScreenC } from './LoginScreen';
import { CENTER, SIDE, WelcomeScreenC } from './WelcomeScreenC';

const DURATION = 700;
const PHOTO = 400;
const STEP_OF: Record<string, number> = { 'welcome-c': 0, 'login-c': 1, 'interests-c': 2, 'area-c': 3 };

/** Strip order = Figma 150:2389 / 46:396…: phone, watch, headphones, camera, console, laptop, guitar, sneakers. */
const STRIP: PhotoName[] = ['phone', 'watch', 'headphones', 'camera', 'console', 'laptop', 'guitar', 'sneakers'];
const GRID_INDEX: Record<string, number> = Object.fromEntries(INTERESTS.map((it, i) => [it.photo, i]));
const INTEREST_OF: Record<string, string> = Object.fromEntries(INTERESTS.map((it) => [it.photo, it.key]));

/** Map pin slots (Figma 41:182: 4 × 44px inside the radius, 4 × 32px outside; extra slots for >4 picks). */
const IN_SLOTS = [[238, 292], [112, 318], [268, 404], [118, 418], [160, 300], [218, 440], [196, 330], [150, 380]];
const OUT_SLOTS = [[322, 262], [48, 250], [330, 470], [52, 470], [30, 330], [340, 380], [200, 262], [250, 490]];

interface Geo { x: number; y: number; w: number; h: number; r: number; o: number; bw: number }

export function OnboardingFlowC({ initialStep = 0 }: { initialStep?: number }) {
  const nav = useNav();
  const { colors } = useTheme();
  const { y } = usePos();
  const p = useRef(new Animated.Value(initialStep)).current;
  const [step, setStep] = useState(initialStep);
  const [picked, setPicked] = useState<string[]>(INTERESTS_PICKED_DEFAULT);

  useEffect(() => {
    setStep(initialStep);
    p.setValue(initialStep);
  }, [initialStep, p]);

  const goStep = useCallback((id: ScreenId) => {
    const to = STEP_OF[id];
    if (to === undefined) return nav.go(id);
    setStep(to);
    Animated.timing(p, { toValue: to, duration: DURATION, easing: Easing.inOut(Easing.cubic), useNativeDriver: false }).start();
  }, [nav, p]);
  const toggle = useCallback((k: string) => setPicked((s) => (s.includes(k) ? s.filter((x) => x !== k) : [...s, k])), []);
  const ctx = useMemo(() => ({ goStep, picked, toggle }), [goStep, picked, toggle]);

  /** Layout of tile `photo` at each step. Index = step (0 welcome, 1 login, 2 interests, 3 area). */
  const layouts = (photo: PhotoName): Geo[] => {
    const si = STRIP.indexOf(photo);
    const gi = GRID_INDEX[photo];
    const isLead = photo === 'console';
    const welcome: Geo = isLead
      ? { x: CENTER.left, y: CENTER.top, w: CENTER.w, h: CENTER.h, r: CENTER.r, o: 1, bw: 0 }
      : { x: CENTER.left + CENTER.w / 2 - 32, y: CENTER.top + CENTER.h / 2 - 32, w: 64, h: 64, r: 16, o: 0, bw: 0 };
    // login: the strip has slid off to the right (Figma 46:396 guitar x=456, 46:399 sneakers x=528)
    const login: Geo = { x: 24 + 72 * si + 402, y: y(128), w: 64, h: 64, r: 16, o: 0, bw: 0 };
    const grid: Geo = { x: 24 + 122 * (gi % 3), y: y(208 + 146 * Math.floor(gi / 3)), w: 110, h: 110, r: 20, o: 1, bw: 0 };
    const key = INTEREST_OF[photo];
    const on = picked.includes(key);
    const slots = on ? IN_SLOTS : OUT_SLOTS;
    const rank = STRIP.filter((ph) => picked.includes(INTEREST_OF[ph]) === on).indexOf(photo);
    const [sx, sy] = slots[Math.min(rank, slots.length - 1)];
    const size = on ? 44 : 32;
    const pin: Geo = { x: sx, y: y(sy), w: size, h: size, r: size / 2, o: on ? 1 : 0.75, bw: 3 };
    return [welcome, login, grid, pin];
  };

  const stripMid = (photo: PhotoName): Geo => ({
    x: 24 + 72 * STRIP.indexOf(photo), y: y(128), w: 64, h: 64, r: 16, o: 1, bw: 0,
  });

  const tile = (photo: PhotoName) => {
    const L = layouts(photo);
    // keyframes: shrink into the strip at 0.55 of 1→2; the strip comes back in at 1.3 of 2→3
    const inRange = [0, 0.55, 1, 1.3, 2, 3];
    const frames: Geo[] = [L[0], stripMid(photo), L[1], stripMid(photo), L[2], L[3]];
    const f = (k: keyof Geo) => p.interpolate({ inputRange: inRange, outputRange: frames.map((g) => g[k]), extrapolate: 'clamp' });
    // RN-web ignores animated / % sizes on <Image>, so the photo is a fixed PHOTO² square that is
    // centred and scaled to "cover" the animated tile box (works the same on iOS).
    const imgScale = p.interpolate({ inputRange: inRange, outputRange: frames.map((g) => Math.max(g.w, g.h) / PHOTO), extrapolate: 'clamp' });
    const imgX = p.interpolate({ inputRange: inRange, outputRange: frames.map((g) => (g.w - PHOTO) / 2), extrapolate: 'clamp' });
    const imgY = p.interpolate({ inputRange: inRange, outputRange: frames.map((g) => (g.h - PHOTO) / 2), extrapolate: 'clamp' });
    const lead = photo === 'console';
    const ringOpacity = p.interpolate({ inputRange: [1.6, 2, 2.4], outputRange: [0, 1, 0], extrapolate: 'clamp' });
    const priceOpacity = p.interpolate({ inputRange: [0, 0.35], outputRange: [1, 0], extrapolate: 'clamp' });
    const on = picked.includes(INTEREST_OF[photo]);
    return (
      <Animated.View
        key={photo}
        pointerEvents="none"
        style={[
          { position: 'absolute', left: f('x'), top: f('y'), width: f('w'), height: f('h'), borderRadius: f('r'), opacity: f('o'), overflow: 'hidden', borderColor: colors.bgPrimary, borderWidth: f('bw') },
        ]}
      >
        <Animated.View style={{ position: 'absolute', left: imgX, top: imgY, width: PHOTO, height: PHOTO, transform: [{ scale: imgScale }] }}>
          <Image source={photos[photo]} resizeMode="cover" style={{ width: PHOTO, height: PHOTO }} />
        </Animated.View>
        {lead && (
          <Animated.View style={{ position: 'absolute', left: CENTER.pillInset, bottom: CENTER.pillInset, paddingHorizontal: CENTER.pillPadX, paddingVertical: CENTER.pillPadY, borderRadius: 999, backgroundColor: colors.bgPrimary, opacity: priceOpacity }}>
            <Text variant="captionBadge" style={{ fontSize: CENTER.pillFont, lineHeight: CENTER.pillFont * 1.273, letterSpacing: CENTER.pillFont * 0.0091 }}>₹31,500</Text>
          </Animated.View>
        )}
        {on && (
          <Animated.View pointerEvents="none" style={[StyleSheet.absoluteFill, { opacity: ringOpacity, borderRadius: 20, borderWidth: 2.5, borderColor: colors.borderBrand }]} />
        )}
      </Animated.View>
    );
  };

  /** Selection check badges sit above the tile layer (they must not be clipped by the tile). */
  const checks = INTERESTS.filter((it) => picked.includes(it.key)).map((it) => {
    const gi = GRID_INDEX[it.photo];
    const opacity = p.interpolate({ inputRange: [1.6, 2, 2.4], outputRange: [0, 1, 0], extrapolate: 'clamp' });
    return (
      <Animated.View key={it.key} pointerEvents="none" style={{ position: 'absolute', left: 24 + 122 * (gi % 3) + 82, top: y(208 + 146 * Math.floor(gi / 3)) + 6, width: 22, height: 22, borderRadius: 11, backgroundColor: colors.bgInverse, alignItems: 'center', justifyContent: 'center', opacity }}>
        <Icon name="check" size={12} color={colors.iconInverse} />
      </Animated.View>
    );
  });

  // side carousel cards (welcome only): slide away + fade while the centre card shrinks
  const sideCard = (left: number, dir: -1 | 1) => (
    <Animated.View
      key={left}
      pointerEvents="none"
      style={{
        position: 'absolute', left, top: SIDE.top, width: SIDE.w, height: SIDE.h, borderRadius: SIDE.r, overflow: 'hidden',
        opacity: p.interpolate({ inputRange: [0, 0.45], outputRange: [1, 0], extrapolate: 'clamp' }),
        transform: [{ translateX: p.interpolate({ inputRange: [0, 0.45], outputRange: [0, dir * 60], extrapolate: 'clamp' }) }],
      }}
    >
      <Image source={photos.console} resizeMode="cover" style={{ width: SIDE.w, height: SIDE.h }} />
      <View pointerEvents="none" style={[StyleSheet.absoluteFill, { backgroundColor: colors.bgBrandSubtle, opacity: 0.3 }]} />
      <View style={{ position: 'absolute', left: SIDE.pillInset, bottom: SIDE.pillInset, paddingHorizontal: SIDE.pillPadX, paddingVertical: SIDE.pillPadY, borderRadius: 999, backgroundColor: colors.bgPrimary }}>
        <Text variant="captionBadge" style={{ fontSize: SIDE.pillFont, lineHeight: SIDE.pillFont * 1.273, letterSpacing: SIDE.pillFont * 0.0091 }}>₹31,500</Text>
      </View>
    </Animated.View>
  );

  const layerOpacity = (k: number) =>
    p.interpolate({ inputRange: [k - 0.6, k - 0.1, k + 0.1, k + 0.6], outputRange: [0, 1, 1, 0], extrapolate: 'clamp' });
  const Layers = [WelcomeScreenC, LoginScreenC, InterestsScreenC, AreaScreenC];

  return (
    <FlowContext.Provider value={ctx}>
      <ScreenFrame statusBar="Dark">
        <EmbeddedProvider value>
          {Layers.map((Screen, k) => (
            <Animated.View key={k} pointerEvents={step === k ? 'auto' : 'none'} style={[StyleSheet.absoluteFill, { opacity: layerOpacity(k), zIndex: step === k ? 2 : 1 }]}>
              <Screen />
            </Animated.View>
          ))}
        </EmbeddedProvider>
        {/* shared tile layer: above the screens, never intercepts touches */}
        <View pointerEvents="none" style={[StyleSheet.absoluteFill, { zIndex: 3 }]}>
          {sideCard(-226, -1)}
          {sideCard(375.58, 1)}
          {STRIP.map(tile)}
          {checks}
        </View>
      </ScreenFrame>
    </FlowContext.Provider>
  );
}
