// Freebie Friday · shareable win card. After the winner pays, Vingo hands them a card to post.
// One share sheet (top bar, card, copy, share targets, CTA) × twelve card styles.
// Figma: Events page, "Share card · 01 Golden ticket" … "Share card · 12 Stats" (+ a 9:16 "· story" export under each).
import React, { useState } from 'react';
import { Animated, Easing, Image, Pressable, StyleSheet, Text as RNText, View, type TextStyle, type ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useFonts } from 'expo-font';
import Svg, { Circle, Defs, LinearGradient as SvgGradient, Mask, Path, Rect, Stop } from 'react-native-svg';
import { PlayfairDisplay_700Bold } from '@expo-google-fonts/playfair-display/700Bold';
import { PlayfairDisplay_700Bold_Italic } from '@expo-google-fonts/playfair-display/700Bold_Italic';
import { SpaceMono_400Regular } from '@expo-google-fonts/space-mono/400Regular';
import { SpaceMono_700Bold } from '@expo-google-fonts/space-mono/700Bold';
import { Caveat_700Bold } from '@expo-google-fonts/caveat/700Bold';
import { InstrumentSerif_400Regular } from '@expo-google-fonts/instrument-serif/400Regular';
import { InstrumentSerif_400Regular_Italic } from '@expo-google-fonts/instrument-serif/400Regular_Italic';
import { HomemadeApple_400Regular } from '@expo-google-fonts/homemade-apple/400Regular';
import { Text } from '../../../components';
import { Icon, type IconName } from '../../../icons/Icon';
import { ScreenFrame } from '../../../app/chrome';
import { avatars } from '../../../assets/images';
import { fontFamily, fontFamilyExtraBold } from '../../../theme';
import { eventAssets } from '../assets';
import { Glow, Rays, Rise, Sparkle, Y, useLoop, usePop, useTimeline } from '../bidResult/fx';

export type ShareStyle = 'ticket' | 'polaroid' | 'poster' | 'holo' | 'receipt' | 'magazine' | 'boarding' | 'certificate' | 'orbit' | 'stamp' | 'blackcard' | 'stats';

const FONTS = { PlayfairDisplay_700Bold, PlayfairDisplay_700Bold_Italic, SpaceMono_400Regular, SpaceMono_700Bold, Caveat_700Bold,
  InstrumentSerif_400Regular, InstrumentSerif_400Regular_Italic, HomemadeApple_400Regular };
const F = { pf: 'PlayfairDisplay_700Bold', pfi: 'PlayfairDisplay_700Bold_Italic', sm: 'SpaceMono_400Regular', smb: 'SpaceMono_700Bold', cv: 'Caveat_700Bold',
  is: 'InstrumentSerif_400Regular', isi: 'InstrumentSerif_400Regular_Italic', ha: 'HomemadeApple_400Regular',
  pjm: fontFamily.Medium, pjs: fontFamily.SemiBold, pjb: fontFamily.Bold, pjx: fontFamilyExtraBold } as const;

/** Gold foil (same stops as the end-of-bid gold set). */
const GOLD = { g: ['#FFF4C8', '#F8D467', '#C58A12', '#FCE08C', '#A06A08'] as const, loc: [0, 0.2, 0.46, 0.68, 1] as const, ink: '#5E4100', lo: '#A06A08', mid: '#E7B238', text: '#EBC35A' };
const HOLO = ['#FF9AD5', '#FFE39A', '#9AFFC9', '#8FD3FF', '#C9A8FF', '#FF9AD5', '#FFE39A'] as const;
const PHOTO = eventAssets.dropPhoto;
const PACK = eventAssets.pack;
const PACK_R = 554 / 396;

type Meta = { dark: boolean; bg: readonly [string, string, ...string[]]; cy: number; w: number; h: number; rot: number };
const META: Record<ShareStyle, Meta> = {
  ticket: { dark: false, bg: ['#FFEDB8', '#FFF8E4', '#FFFFFF'], cy: 342, w: 300, h: 452, rot: -4 },
  polaroid: { dark: false, bg: ['#F4F2EE', '#F4F2EE'], cy: 340, w: 330, h: 470, rot: 0 },
  poster: { dark: false, bg: ['#FFFFFF', '#F3F4F6'], cy: 340, w: 340, h: 456, rot: 0 },
  holo: { dark: true, bg: ['#1A1636', '#0D0C1C', '#07070F'], cy: 340, w: 290, h: 432, rot: 3 },
  receipt: { dark: false, bg: ['#CFF3E1', '#EAFBF3', '#FBFEFC'], cy: 338, w: 300, h: 480, rot: 2 },
  magazine: { dark: false, bg: ['#E9E6E0', '#F8F7F4'], cy: 340, w: 320, h: 460, rot: 0 },
  boarding: { dark: false, bg: ['#FFEC9A', '#FFF8D9', '#FFFFFF'], cy: 340, w: 296, h: 456, rot: 0 },
  certificate: { dark: true, bg: ['#14634A', '#0A3D2C', '#05211A'], cy: 340, w: 300, h: 424, rot: -2 },
  orbit: { dark: false, bg: ['#EEF1F8', '#FFFFFF'], cy: 326, w: 264, h: 436, rot: 0 },
  stamp: { dark: false, bg: ['#F4EBDC', '#FBF8F2'], cy: 338, w: 330, h: 450, rot: 0 },
  blackcard: { dark: true, bg: ['#1C1A16', '#0A0A0A', '#050505'], cy: 340, w: 264, h: 416, rot: -3 },
  stats: { dark: false, bg: ['#FFFFFF', '#F1F2F4'], cy: 340, w: 296, h: 456, rot: 0 },
};

export function ShareCardScreen({ variant = 'ticket' }: { variant?: ShareStyle }) {
  const [run, setRun] = useState(0);
  const [loaded] = useFonts(FONTS);
  const m = META[variant];
  return (
    <ScreenFrame statusBar={m.dark ? 'Light' : 'Dark'} background="bgPrimary">
      <LinearGradient colors={m.bg} start={{ x: 0.2, y: 0 }} end={{ x: 0.8, y: 1 }} style={StyleSheet.absoluteFill} />
      {loaded && <Body key={run} v={variant} onReplay={() => setRun((r) => r + 1)} />}
    </ScreenFrame>
  );
}

function Body({ v, onReplay }: { v: ShareStyle; onReplay: () => void }) {
  const m = META[v];
  const ink = m.dark ? '#FFFFFF' : Y.ink;
  return (
    <View style={{ flex: 1 }}>
      <Backdrop v={v} />
      <Pressable onPress={onReplay} style={[s.abs, { left: 201 - m.w / 2, top: m.cy - m.h / 2, width: m.w, height: m.h }]}>
        <CardIn w={m.w} h={m.h} rot={m.rot}>
          <Card v={v} />
        </CardIn>
      </Pressable>
      {/* top bar */}
      <View style={[s.abs, s.topBar]}>
        <Round dark={m.dark}><Icon name="close" size={20} color={ink} /></Round>
        <Text variant="titleSmall" style={{ color: ink }}>Share your win</Text>
        <Round dark={m.dark}><Glyph k="dl" c={ink} size={20} /></Round>
      </View>
      {/* copy */}
      <Rise delay={700} style={[s.abs, { left: 0, right: 0, top: 588, alignItems: 'center' }]}>
        <Text variant="titleMedium" style={{ color: ink }}>Flex your win</Text>
        <Text variant="bodySmall" style={{ color: m.dark ? 'rgba(255,255,255,0.72)' : Y.ink2, textAlign: 'center', width: 300, marginTop: 8 }}>
          Friends who join with your link get ₹100 off their first bid.
        </Text>
      </Rise>
      {/* share targets */}
      <View style={[s.abs, s.row]}>
        {TARGETS.map(([k, label], i) => (
          <Rise key={k} delay={820 + i * 60} style={{ width: 64, alignItems: 'center' }}>
            <Target k={k} dark={m.dark} />
            <Text variant="captionRegular" style={{ color: m.dark ? 'rgba(255,255,255,0.75)' : Y.ink2, marginTop: 6 }}>{label}</Text>
          </Rise>
        ))}
      </View>
      <Rise delay={1120} dy={30} style={[s.abs, { left: 20, right: 20, top: 782 }]}>
        <Pressable style={({ pressed }) => [s.btn, pressed && { transform: [{ scale: 0.98 }] }]}>
          <LinearGradient colors={['rgba(255,255,255,0.32)', 'rgba(255,255,255,0)']} locations={[0, 0.6]} style={[StyleSheet.absoluteFill, { borderRadius: 999 }]} />
          <Text variant="labelButton" style={{ color: Y.ink }}>Share to Story</Text>
        </Pressable>
      </Rise>
    </View>
  );
}

// ───────────────────────── shell pieces ─────────────────────────
function Round({ dark, children }: { dark: boolean; children: React.ReactNode }) {
  return <View style={[s.round, dark ? { backgroundColor: 'rgba(255,255,255,0.12)' } : s.roundLight]}>{children}</View>;
}

export type GlyphKey = 'ig' | 'wa' | 'ln' | 'dl' | 'mo';
export const TARGETS: [GlyphKey, string][] = [['ig', 'Story'], ['wa', 'WhatsApp'], ['ln', 'Copy link'], ['dl', 'Save'], ['mo', 'More']];
export function Glyph({ k, c, size = 24 }: { k: GlyphKey; c: string; size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
      {k === 'dl' && <Path d="M12 4v11M7.5 10.5L12 15l4.5-4.5M5 19.5h14" stroke={c} strokeWidth={2.2} strokeLinecap="round" strokeLinejoin="round" />}
      {k === 'ig' && <><Rect x={3.5} y={3.5} width={17} height={17} rx={5} stroke={c} strokeWidth={2} /><Circle cx={12} cy={12} r={3.9} stroke={c} strokeWidth={2} /><Circle cx={16.9} cy={7.1} r={1.25} fill={c} /></>}
      {k === 'wa' && <><Path d="M12 3.4a8.6 8.6 0 0 0-7.4 13l-1.2 4.2 4.3-1.1A8.6 8.6 0 1 0 12 3.4z" stroke={c} strokeWidth={1.9} strokeLinejoin="round" />
        <Path d="M9.1 8.2c.3-.4.8-.4 1.1-.1l.8 1.5c.2.3.1.7-.1.9l-.5.6c.6 1.2 1.6 2.2 2.8 2.8l.6-.5c.3-.2.6-.3.9-.1l1.5.8c.3.3.3.8-.1 1.1-.6.6-1.5.9-2.4.6-2.4-.8-4.3-2.7-5.1-5.1-.3-.9 0-1.8.5-2.5z" fill={c} /></>}
      {k === 'ln' && <Path d="M10.2 13.8a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1.1 1.1M13.8 10.2a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1.1-1.1" stroke={c} strokeWidth={2.1} strokeLinecap="round" />}
      {k === 'mo' && [5.5, 12, 18.5].map((x) => <Circle key={x} cx={x} cy={12} r={1.9} fill={c} />)}
    </Svg>
  );
}
function Target({ k, dark }: { k: GlyphKey; dark: boolean }) {
  const brand = k === 'ig' || k === 'wa';
  return (
    <Pressable style={({ pressed }) => [s.target, !brand && (dark ? { backgroundColor: 'rgba(255,255,255,0.12)' } : s.targetLight), k === 'wa' && { backgroundColor: '#25D366' }, pressed && { transform: [{ scale: 0.94 }] }]}>
      {k === 'ig' && <LinearGradient colors={['#FEDA75', '#FA7E1E', '#D62976', '#7A3FD1']} locations={[0, 0.3, 0.62, 1]} start={{ x: 0.1, y: 1 }} end={{ x: 0.9, y: 0 }} style={[StyleSheet.absoluteFill, { borderRadius: 28 }]} />}
      <View style={{ zIndex: 1 }}><Glyph k={k} c={brand ? '#FFFFFF' : dark ? '#FFFFFF' : Y.ink} /></View>
    </Pressable>
  );
}

/** Card entrance: rises, untwists and settles, then floats. */
export function CardIn({ w, h, rot, children }: { w: number; h: number; rot: number; children: React.ReactNode }) {
  const t = usePop(120, 7, 60);
  const fl = useLoop(4200, 1400, Easing.inOut(Easing.sin));
  const ty = Animated.add(t.interpolate({ inputRange: [0, 1], outputRange: [70, 0] }), fl.interpolate({ inputRange: [0, 0.5, 1], outputRange: [0, -5, 0] }));
  return (
    <Animated.View style={{ width: w, height: h, opacity: t.interpolate({ inputRange: [0, 0.4], outputRange: [0, 1], extrapolate: 'clamp' }),
      transform: [{ translateY: ty }, { rotate: t.interpolate({ inputRange: [0, 1], outputRange: [`${rot + 9}deg`, `${rot}deg`] }) }, { scale: t.interpolate({ inputRange: [0, 1], outputRange: [0.84, 1] }) }] }}>
      {children}
    </Animated.View>
  );
}

/** One diagonal light sweep, then again every few seconds. Place inside a clipped view. */
export function Sweep({ w, h, delay = 900, strength = 0.45 }: { w: number; h: number; delay?: number; strength?: number }) {
  const t = useLoop(4200, delay, Easing.inOut(Easing.cubic));
  const tx = t.interpolate({ inputRange: [0, 0.4, 1], outputRange: [-160, w + 120, w + 120] });
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', top: -h * 0.3, left: 0, width: 90, height: h * 1.6, transform: [{ translateX: tx }, { rotate: '22deg' }] }}>
      <LinearGradient colors={['rgba(255,255,255,0)', `rgba(255,255,255,${strength})`, 'rgba(255,255,255,0)']} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={StyleSheet.absoluteFill} />
    </Animated.View>
  );
}

// ───────────────────────── small primitives ─────────────────────────
type TP = { children: React.ReactNode; f: string; size: number; c?: string; ls?: number; lh?: number; at?: [number, number]; w?: number; align?: TextStyle['textAlign']; op?: number; style?: TextStyle };
/** Text in card units. `ls` is Figma letter-spacing in percent. */
function T({ children, f, size, c = Y.ink, ls, lh, at, w, align, op, style }: TP) {
  return (
    <RNText style={[{ fontFamily: f, fontSize: size, color: c, letterSpacing: ls ? (size * ls) / 100 : undefined, lineHeight: lh, opacity: op, textAlign: align, width: w },
      at && { position: 'absolute', left: at[0], top: at[1] }, style]}>{children}</RNText>
  );
}
function Gold({ style, dir = 'diag', children }: { style?: ViewStyle; dir?: 'diag' | 'h'; children?: React.ReactNode }) {
  return (
    <View style={[{ overflow: 'hidden' }, style]}>
      <LinearGradient colors={GOLD.g} locations={GOLD.loc} start={dir === 'h' ? { x: 0, y: 0 } : { x: 0.15, y: 0 }} end={dir === 'h' ? { x: 1, y: 0 } : { x: 0.85, y: 1 }} style={StyleSheet.absoluteFill} />
      {children}
    </View>
  );
}
function Logo({ h, c, at, style }: { h: number; c: string; at?: [number, number]; style?: ViewStyle }) {
  return <Image source={eventAssets.wordmark} resizeMode="contain" style={[{ height: h * 1.35, width: (h * 1.35 * 360) / 107, tintColor: c }, at && { position: 'absolute', left: at[0], top: at[1] - h * 0.18 }, style as any]} />;
}
function Photo({ w, h, r = 0, style }: { w: number; h: number; r?: number; style?: ViewStyle }) {
  return <Image source={PHOTO} resizeMode="cover" style={[{ width: w, height: h, borderRadius: r }, style as any]} />;
}
function Pack({ h, cx, cy, rot = 0, shadow = 'rgba(0,0,0,0.35)' }: { h: number; cx: number; cy: number; rot?: number; shadow?: string }) {
  const w = h / PACK_R;
  return <Image source={PACK} resizeMode="contain" style={{ position: 'absolute', left: cx - w / 2, top: cy - h / 2, width: w, height: h, transform: [{ rotate: `${rot}deg` }], filter: `drop-shadow(0px 12px 14px ${shadow})` } as any} />;
}
function Bars({ w, h, c, seed = 11 }: { w: number; h: number; c: string; seed?: number }) {
  let r = seed;
  const rnd = () => { r = (r * 9301 + 49297) % 233280; return r / 233280; };
  const bars: [number, number][] = [];
  let x = 0;
  while (x < w - 2) { const bw = rnd() < 0.6 ? 1.2 : rnd() < 0.6 ? 2.4 : 3.4; if (x + bw > w) break; bars.push([x, bw]); x += bw + (rnd() < 0.5 ? 1.4 : 2.4); }
  return <Svg width={w} height={h}>{bars.map(([bx, bw], i) => <Rect key={i} x={bx} y={0} width={bw} height={h} fill={c} />)}</Svg>;
}
function Dash({ x, y, w, c, op = 0.5, d = '3,3' }: { x: number; y: number; w: number; c: string; op?: number; d?: string }) {
  return <Svg width={w} height={2} style={{ position: 'absolute', left: x, top: y }}><Path d={`M0 1 H${w}`} stroke={c} strokeOpacity={op} strokeDasharray={d} /></Svg>;
}
/** Twelve-point gold seal with a dashed inner ring. */
function Seal({ size, big, small, at, rot = 0 }: { size: number; big: string; small: string; at: [number, number]; rot?: number }) {
  const R = size / 2, n = 12;
  let d = '';
  for (let i = 0; i < n * 2; i++) { const a = (i / (n * 2)) * Math.PI * 2 - Math.PI / 2; const rr = i % 2 ? R * 0.86 : R; d += `${i ? 'L' : 'M'}${(R + Math.cos(a) * rr).toFixed(1)} ${(R + Math.sin(a) * rr).toFixed(1)} `; }
  return (
    <View style={{ position: 'absolute', left: at[0] - R, top: at[1] - R, width: size, height: size, alignItems: 'center', justifyContent: 'center', transform: [{ rotate: `${rot}deg` }], filter: 'drop-shadow(0px 6px 8px rgba(160,106,8,0.35))' } as any}>
      <Svg width={size} height={size} style={StyleSheet.absoluteFill}>
        <Defs><SvgGradient id={`seal${size}`} x1="0.15" y1="0" x2="0.85" y2="1">{GOLD.g.map((c, i) => <Stop key={i} offset={GOLD.loc[i]} stopColor={c} />)}</SvgGradient></Defs>
        <Path d={d + 'Z'} fill={`url(#seal${size})`} strokeLinejoin="round" />
        <Circle cx={R} cy={R} r={R * 0.74} stroke={GOLD.ink} strokeOpacity={0.45} strokeDasharray="2,2" fill="none" />
      </Svg>
      <T f={F.pjx} size={size * 0.22} c={GOLD.ink}>{big}</T>
      <T f={F.smb} size={size * 0.095} c={GOLD.ink} ls={10}>{small}</T>
    </View>
  );
}
function Spark({ pts, c = GOLD.mid }: { pts: [number, number, number][]; c?: string }) {
  return <>{pts.map(([x, y, sz], i) => <Sparkle key={i} x={x} y={y} size={sz * 2.4} color={c} delay={900 + i * 260} period={2000 + (i % 3) * 300} />)}</>;
}
/** Rounded rect with a semicircle notch on both sides at `ny`. */
function notched(w: number, h: number, r: number, ny: number, nr: number) {
  return `M${r} 0 H${w - r} A${r} ${r} 0 0 1 ${w} ${r} V${ny - nr} A${nr} ${nr} 0 0 0 ${w} ${ny + nr} V${h - r} A${r} ${r} 0 0 1 ${w - r} ${h} H${r} A${r} ${r} 0 0 1 0 ${h - r} V${ny + nr} A${nr} ${nr} 0 0 0 0 ${ny - nr} V${r} A${r} ${r} 0 0 1 ${r} 0 Z`;
}

// ───────────────────────── backdrop per style ─────────────────────────
function Backdrop({ v }: { v: ShareStyle }) {
  const spin = useLoop(60000);
  const appear = useTimeline(200, 900);
  if (v === 'ticket') return (<>
    <View style={[s.abs, { left: 201 - 410, top: 330 - 410 }]}><Rays size={820} color="#F2C04A" count={22} opacity={0.3} spin={spin} appear={appear} /></View>
    <View style={[s.abs, { left: 201 - 220, top: 330 - 220 }]}><Glow size={440} color="#FFE08A" opacity={0.85} /></View>
    <Spark pts={[[56, 150, 9], [350, 178, 7], [336, 500, 10], [64, 520, 6]]} />
  </>);
  if (v === 'polaroid') return (<>
    <View style={[s.abs, { left: 120 - 170, top: 250 - 170 }]}><Glow size={340} color="#FFD25E" opacity={0.55} /></View>
    <View style={[s.abs, { left: 300 - 180, top: 430 - 180 }]}><Glow size={360} color="#8FE3BD" opacity={0.5} /></View>
    <Spark pts={[[46, 150, 7], [360, 140, 9], [352, 520, 6], [50, 500, 8]]} />
  </>);
  if (v === 'holo') return (<>
    <View style={[s.abs, { left: 170 - 230, top: 300 - 230 }]}><Glow size={460} color="#7C5CFF" opacity={0.5} /></View>
    <View style={[s.abs, { left: 260 - 190, top: 430 - 190 }]}><Glow size={380} color="#FF5CC8" opacity={0.32} /></View>
    <Sparkle x={50} y={150} size={20} color="#FFFFFF" delay={900} /><Sparkle x={356} y={170} size={15} color="#C9A8FF" delay={1200} />
    <Sparkle x={350} y={520} size={22} color="#8FD3FF" delay={1500} /><Sparkle x={58} y={530} size={15} color="#FF9AD5" delay={1800} />
  </>);
  if (v === 'certificate' || v === 'blackcard') return (<>
    {v === 'blackcard' && <View style={[s.abs, { left: 201 - 260, top: 280 - 260 }]}><Glow size={520} color="#E7B238" opacity={0.28} /></View>}
    <Spark pts={[[34, 140, 5], [370, 130, 4], [30, 300, 4], [372, 290, 6], [40, 470, 6], [366, 470, 5], [70, 540, 4], [330, 548, 4], [200, 96, 4], [24, 390, 3]]} />
  </>);
  if (v === 'orbit') return <Orbit cx={201} cy={300} />;
  if (v === 'poster' || v === 'magazine') return <Spark pts={[[44, 160, 7], [360, 520, 8]]} />;
  return <Spark pts={[[48, 160, 7], [358, 180, 9], [352, 520, 7], [54, 506, 6]]} />;
}

function Orbit({ cx, cy }: { cx: number; cy: number }) {
  const spin = useLoop(90000);
  const P: [number, number, keyof typeof avatars | null, number, string?][] = [[180, -20, 'priya', 36], [210, 145, 'meera', 32], [240, 40, 'kabir', 28],
    [240, -128, null, 10, Y.y500], [210, -150, null, 8, Y.g500], [180, 160, null, 9, '#5DB3FF'], [210, 20, null, 8, Y.y500], [240, 160, null, 7, Y.g500], [180, 195, null, 7, Y.y500], [240, -30, null, 8, '#5DB3FF']];
  return (
    <Animated.View pointerEvents="none" style={[s.abs, { left: cx - 240, top: cy - 240, width: 480, height: 480, transform: [{ rotate: spin.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '360deg'] }) }] }]}>
      <Svg width={480} height={480} style={StyleSheet.absoluteFill}>{[180, 210, 240].map((r) => <Circle key={r} cx={240} cy={240} r={r - 0.5} stroke="#C9D1E3" strokeOpacity={0.85} fill="none" />)}</Svg>
      {P.map(([r, deg, av, sz, col], i) => {
        const a = (deg * Math.PI) / 180, x = 240 + r * Math.cos(a), y = 240 + r * Math.sin(a);
        return av ? <Image key={i} source={avatars[av]} style={[s.orbAv, { left: x - sz / 2, top: y - sz / 2, width: sz, height: sz, borderRadius: sz }]} />
          : <View key={i} style={{ position: 'absolute', left: x - sz / 2, top: y - sz / 2, width: sz, height: sz, borderRadius: sz, backgroundColor: col }} />;
      })}
    </Animated.View>
  );
}

// ───────────────────────── the twelve cards ─────────────────────────
function Card({ v }: { v: ShareStyle }) {
  switch (v) {
    case 'ticket': return <Ticket />;
    case 'polaroid': return <Polaroids />;
    case 'poster': return <Poster />;
    case 'holo': return <Holo />;
    case 'receipt': return <Receipt />;
    case 'magazine': return <Magazine />;
    case 'boarding': return <Boarding />;
    case 'certificate': return <Certificate />;
    case 'orbit': return <OrbitCard />;
    case 'stamp': return <Stamp />;
    case 'blackcard': return <BlackCard />;
    case 'stats': return <Stats />;
  }
}

/** 01 · Golden ticket: gold foil, engraved frame, tear-off stub. */
function Ticket() {
  const ink = GOLD.ink;
  return (
    <View style={{ width: 300, height: 452, filter: 'drop-shadow(0px 20px 22px rgba(160,106,8,0.32))' } as any}>
      <Svg width={300} height={452} style={StyleSheet.absoluteFill}>
        <Defs><SvgGradient id="tk" x1="0.2" y1="0" x2="0.8" y2="1">{GOLD.g.map((c, i) => <Stop key={i} offset={GOLD.loc[i]} stopColor={c} />)}</SvgGradient></Defs>
        <Path d={notched(300, 452, 22, 336, 14)} fill="url(#tk)" />
        <Rect x={10.5} y={10.5} width={279} height={315} rx={14} stroke={ink} strokeOpacity={0.35} fill="none" />
        <Rect x={10.5} y={350.5} width={279} height={91} rx={14} stroke={ink} strokeOpacity={0.35} fill="none" />
        {Array.from({ length: 7 }, (_, i) => <Path key={i} d={'M20 ' + (214 + i * 14) + Array.from({ length: 26 }, (_, k) => ` L${20 + (k + 1) * 10} ${(214 + i * 14 + Math.sin((k + 1) * 0.7 + i * 0.9) * 3).toFixed(2)}`).join('')} stroke="#FFFFFF" strokeOpacity={0.28} strokeWidth={0.8} fill="none" />)}
        <Path d="M22 336 H278" stroke={ink} strokeOpacity={0.45} strokeDasharray="5,4" />
      </Svg>
      <Logo h={15} c={ink} at={[24, 22]} />
      <T f={F.smb} size={8.5} c={ink} ls={6} at={[0, 25]} w={276} align="right">FREEBIE FRIDAY Nº 49</T>
      <View style={[s.abs, { left: 24, top: 46, width: 252, height: 160, borderRadius: 14, overflow: 'hidden', borderWidth: 2, borderColor: 'rgba(255,255,255,0.85)' }]}>
        <Photo w={252} h={160} style={{ position: 'absolute', left: -2, top: -2 }} />
        <Sweep w={252} h={160} />
      </View>
      <T f={F.pf} size={26} c={ink} ls={2} at={[0, 212]} w={300} align="center">GOLDEN TICKET</T>
      <T f={F.pjs} size={11.5} c={ink} op={0.78} at={[0, 249]} w={300} align="center">Hot Wheels Datsun 240Z · won by @arjun.r</T>
      {[['WON AT', '₹836'], ['BIDDERS', '93'], ['DATE', '11.12.26']].map(([l, val], i) => (
        <View key={l} style={[s.abs, { left: 20 + i * 88, top: 276, width: 84, alignItems: 'center' }, i > 0 && { borderLeftWidth: 1, borderLeftColor: 'rgba(94,65,0,0.25)' }]}>
          <T f={F.smb} size={8} c={ink} op={0.62} ls={10}>{l}</T>
          <T f={F.pjx} size={15} c={ink}>{val}</T>
        </View>
      ))}
      <T f={F.pjx} size={19} c={ink} ls={8} at={[26, 362]}>ADMIT ONE</T>
      <T f={F.smb} size={8.5} c={ink} op={0.8} ls={4} at={[26, 393]}>WINNER · @arjun.r</T>
      <T f={F.sm} size={8.5} c={ink} op={0.7} ls={4} at={[26, 408]}>FRI 11 DEC 2026 · 8:15 PM</T>
      <View style={[s.abs, { left: 192, top: 364 }]}><Bars w={82} h={40} c={ink} seed={17} /></View>
      <T f={F.sm} size={7} c={ink} op={0.7} at={[192, 409]} w={82} align="center">0049 · 001 · 093</T>
    </View>
  );
}

/** 02 · Polaroids: a taped instant photo over a second shot, gold seal sticker. */
function Polaroids() {
  return (
    <View style={{ width: 330, height: 470 }}>
      <View style={[s.pol, { left: 200 - 131, top: 196 - 168, width: 262, height: 336, transform: [{ rotate: '8deg' }] }]}>
        <LinearGradient colors={['#FFE566', '#FFC81A']} style={{ width: 234, height: 250 }}>
          <Pack h={215} cx={117} cy={129} rot={6} shadow="rgba(94,65,0,0.3)" />
        </LinearGradient>
        <T f={F.cv} size={26} c="#7A7A7A" style={{ marginTop: 12, marginLeft: 4 }}>fri, 8:15 pm</T>
      </View>
      <View style={[s.pol, { left: 150 - 135, top: 250 - 174, width: 270, height: 348, transform: [{ rotate: '-4deg' }] }]}>
        <View style={{ width: 242, height: 262, overflow: 'hidden' }}>
          <Photo w={242} h={262} />
          <T f={F.smb} size={15} c="#FF8A1F" at={[10, 232]} style={{ textShadowColor: '#FF6A00', textShadowRadius: 5 }}>'26 12 11</T>
          <Sweep w={242} h={262} strength={0.35} />
        </View>
        <T f={F.cv} size={32} c="#2A2A2A" style={{ marginTop: 10, marginLeft: 4 }}>mine for ₹836 !</T>
      </View>
      <Gold dir="h" style={{ position: 'absolute', left: 146 - 48, top: 74 - 13, width: 96, height: 26, opacity: 0.88, transform: [{ rotate: '-8deg' }] }} />
      <Seal size={76} big="1ST" small="OF 93" at={[262, 372]} rot={12} />
    </View>
  );
}

/** 03 · Poster: full-bleed story card on a stacked deck (ref: discover cards). */
function Poster() {
  return (
    <View style={{ width: 340, height: 456 }}>
      <LinearGradient colors={['#BDF3DB', '#8BE3BC']} style={[s.abs, { left: 100, top: 34, width: 250, height: 388, borderRadius: 24 }]} />
      <LinearGradient colors={['#0ACE82', '#058A55']} style={[s.abs, { left: 62, top: 18, width: 268, height: 420, borderRadius: 26, boxShadow: '0px 8px 20px rgba(0,0,0,0.12)' } as ViewStyle]} />
      <View style={[s.abs, s.poster]}>
        <Photo w={290} h={456} />
        <LinearGradient colors={['rgba(0,0,0,0.5)', 'rgba(0,0,0,0)']} style={[s.abs, { left: 0, top: 0, width: 290, height: 120 }]} />
        <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(0,0,0,0.62)', 'rgba(0,0,0,0.88)']} locations={[0, 0.55, 1]} style={[s.abs, { left: 0, top: 196, width: 290, height: 260 }]} />
        <Logo h={18} c="#FFFFFF" at={[20, 22]} />
        <View style={[s.abs, s.glassChip, { right: 20, top: 22 }]}><T f={F.pjb} size={9.5} c="#FFFFFF" ls={8}>FREEBIE FRIDAY</T></View>
        <T f={F.pjx} size={50} c="#FFFFFF" ls={-4} at={[20, 296]}>Won it.</T>
        <T f={F.pjs} size={15} c="#FFFFFF" op={0.88} at={[20, 362]}>Hot Wheels Datsun 240Z</T>
        <View style={[s.abs, { left: 20, top: 396, flexDirection: 'row', alignItems: 'center', gap: 10 }]}>
          <Gold dir="h" style={s.goldPill}><T f={F.pjx} size={14} c={GOLD.ink}>₹836</T></Gold>
          <T f={F.pjs} size={12} c="#FFFFFF" op={0.8}>Beat 92 collectors · 11 Dec</T>
        </View>
        <Sweep w={290} h={456} strength={0.3} />
      </View>
    </View>
  );
}

/** 04 · Holo trading card: rainbow foil frame, stats, rarity. */
function Holo() {
  const foil = useLoop(5200, 600, Easing.inOut(Easing.sin));
  const rows = [['WINNING BID', '₹836'], ['COLLECTORS BEATEN', '92'], ['OPENING BID', '₹1']];
  return (
    <View style={{ width: 290, height: 432, borderRadius: 20, overflow: 'hidden', boxShadow: '0px 24px 50px rgba(0,0,0,0.5), 0px 0px 40px rgba(138,107,255,0.45)' } as ViewStyle}>
      <Animated.View style={{ position: 'absolute', left: -150, top: -150, width: 590, height: 732, transform: [{ rotate: foil.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '40deg'] }) }] }}>
        <LinearGradient colors={HOLO} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
      </Animated.View>
      <View style={s.holoFace}>
        <LinearGradient colors={['#1B1A33', '#0E0E1E']} style={StyleSheet.absoluteFill} />
        <T f={F.pjx} size={17} c="#FFFFFF" ls={2} at={[14, 12]}>DATSUN 240Z</T>
        <T f={F.smb} size={8.5} c={GOLD.mid} ls={6} at={[0, 19]} w={256} align="right">★ LEGENDARY</T>
        <View style={[s.abs, { left: 14, top: 42, width: 242, height: 170, borderRadius: 10, overflow: 'hidden', borderWidth: 2, borderColor: GOLD.mid }]}>
          <Photo w={242} h={170} style={{ position: 'absolute', left: -2, top: -2 }} />
          <Animated.View style={{ position: 'absolute', left: -60, top: -40, width: 360, height: 250, opacity: 0.35, mixBlendMode: 'overlay', transform: [{ translateX: foil.interpolate({ inputRange: [0, 1], outputRange: [-40, 40] }) }] } as any}>
            <LinearGradient colors={HOLO} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
          </Animated.View>
          <Sweep w={242} h={170} />
        </View>
        <Gold dir="h" style={{ position: 'absolute', left: 14, top: 222, width: 242, height: 22, borderRadius: 6, alignItems: 'center', justifyContent: 'center' }}>
          <T f={F.smb} size={8.5} c={GOLD.ink} ls={10}>FREEBIE FRIDAY · WINNER</T>
        </Gold>
        {rows.map(([l, val], i) => (
          <View key={l} style={[s.abs, s.holoRow, { top: 256 + i * 30 }, i < 2 && { borderBottomWidth: 1, borderBottomColor: 'rgba(255,255,255,0.1)' }]}>
            <T f={F.sm} size={9} c="#FFFFFF" op={0.6} ls={6}>{l}</T>
            <T f={F.pjx} size={15} c="#FFFFFF">{val}</T>
          </View>
        ))}
        <T f={F.isi} size={14} c="#FFFFFF" op={0.72} at={[0, 348]} w={270} align="center">“Pink, perfect, and finally mine.”</T>
        <T f={F.sm} size={8} c="#FFFFFF" op={0.55} at={[16, 384]}>001/093</T>
        <T f={F.pjb} size={9} c={GOLD.mid} at={[0, 382]} w={270} align="center">★★★★★</T>
        <T f={F.sm} size={8} c="#FFFFFF" op={0.55} at={[0, 384]} w={254} align="right">VINGO · FF49</T>
      </View>
      <Sweep w={290} h={432} strength={0.22} delay={1300} />
    </View>
  );
}

/** 05 · Receipt: thermal-paper slip with a PAID gold seal. */
function Receipt() {
  const ink = '#1C1C1C';
  let d = 'M0 6 Q0 0 6 0 L274 0 Q280 0 280 6 L280 462';
  for (let k = 0; k < 20; k++) { const x0 = 280 - k * 14; d += ` L${x0 - 7} 470 L${x0 - 14} 462`; }
  const rows = [['OPENING BID', '₹1'], ['BIDS PLACED', '6'], ['COLLECTORS', '93'], ['YOUR RANK', '#1'], ['DROP LENGTH', '15:00']];
  return (
    <View style={{ width: 300, height: 480 }}>
      <View style={[s.abs, { left: 10, top: 4, width: 280, height: 470, filter: 'drop-shadow(0px 18px 18px rgba(11,94,59,0.16))' } as any]}>
        <Svg width={280} height={470} style={StyleSheet.absoluteFill}>
          <Defs><SvgGradient id="rc" x1="0" y1="0" x2="0" y2="1"><Stop offset="0" stopColor="#FFFFFF" /><Stop offset="1" stopColor="#FBF8F0" /></SvgGradient></Defs>
          <Path d={d + ' Z'} fill="url(#rc)" />
        </Svg>
        <Logo h={18} c={ink} style={{ alignSelf: 'center', marginTop: 18 }} />
        <T f={F.smb} size={10} c={ink} ls={8} at={[0, 50]} w={280} align="center">FREEBIE FRIDAY · Nº 49</T>
        <T f={F.sm} size={9.5} c={ink} op={0.65} at={[0, 66]} w={280} align="center">FRI 11 DEC 2026     20:15</T>
        <Dash x={20} y={88} w={240} c={ink} />
        <Pack h={62} cx={46} cy={128} rot={-6} shadow="rgba(0,0,0,0.15)" />
        <T f={F.smb} size={11} c={ink} lh={15} at={[72, 104]}>{'1× HOT WHEELS\n   DATSUN 240Z'}</T>
        <T f={F.sm} size={9} c={ink} op={0.6} at={[72, 136]}>{'   MINT · SEALED'}</T>
        <Dash x={20} y={168} w={240} c={ink} />
        {rows.map(([l, val], i) => (
          <View key={l} style={[s.abs, { left: 20, width: 240, top: 180 + i * 20, flexDirection: 'row', justifyContent: 'space-between' }]}>
            <T f={F.sm} size={10} c={ink} op={0.8}>{l}</T>
            <T f={val.includes('₹') ? F.pjb : F.smb} size={10} c={ink}>{val}</T>
          </View>
        ))}
        <Dash x={20} y={286} w={240} c={ink} />
        <View style={[s.abs, { left: 20, width: 240, top: 292, flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }]}>
          <T f={F.smb} size={11} c={ink} ls={4}>WINNING BID</T>
          <T f={F.pjx} size={28} c={ink}>₹836</T>
        </View>
        <Dash x={20} y={334} w={240} c={ink} /><Dash x={20} y={338} w={240} c={ink} />
        <View style={[s.abs, { left: 50, top: 352 }]}><Bars w={180} h={34} c={ink} seed={23} /></View>
        <T f={F.sm} size={8} c={ink} op={0.6} at={[0, 390]} w={280} align="center">*0049-0001-0093*</T>
        <T f={F.smb} size={10} c={ink} ls={4} at={[0, 412]} w={280} align="center">THANK YOU, COLLECTOR ✦</T>
        <T f={F.sm} size={9} c={ink} op={0.55} at={[0, 428]} w={280} align="center">SEE YOU NEXT FRIDAY</T>
      </View>
      <Seal size={86} big="PAID" small="WINNER" at={[270, 140]} rot={14} />
    </View>
  );
}

/** 06 · Magazine: "VINGO" cover issue, the pack as cover star in front of the masthead. */
function Magazine() {
  return (
    <View style={{ width: 320, height: 460 }}>
      <LinearGradient colors={['#FFE566', '#FFC81A']} style={[s.abs, s.issue, { left: 52, top: 15, transform: [{ rotate: '7deg' }] }]}>
        <T f={F.pf} size={70} c={Y.ink} ls={-2} at={[0, 16]} w={280} align="center">VINGO</T>
      </LinearGradient>
      <View style={[s.abs, s.cover, { transform: [{ rotate: '-2deg' }] }]}>
        <LinearGradient colors={['#14614A', '#0A3B2B', '#062419']} locations={[0, 0.6, 1]} start={{ x: 0.5, y: 0.1 }} end={{ x: 0.5, y: 1 }} style={StyleSheet.absoluteFill} />
        <T f={F.smb} size={7.5} c="#FFFFFF" op={0.85} ls={16} at={[14, 12]}>THE FREEBIE FRIDAY ISSUE</T>
        <T f={F.smb} size={7.5} c="#FFFFFF" op={0.85} ls={10} at={[0, 12]} w={272} align="right">Nº 49 · DEC 2026</T>
        <T f={F.pf} size={76} c="#FFFFFF" ls={-2} at={[0, 16]} w={286} align="center">VINGO</T>
        <View style={[s.abs, { left: -7, top: 110 }]}><Glow size={300} color="#FFE08A" opacity={0.5} /></View>
        <Pack h={262} cx={143} cy={214} rot={-7} shadow="rgba(0,0,0,0.45)" />
        <T f={F.pjx} size={9.5} c={Y.y500} ls={12} lh={13} at={[14, 118]} style={{ textShadowColor: 'rgba(0,0,0,0.5)', textShadowRadius: 4 }}>{'COLLECTOR\nOF THE WEEK'}</T>
        <LinearGradient colors={['rgba(6,36,25,0)', 'rgba(6,36,25,0.85)', '#062419']} locations={[0, 0.5, 1]} style={[s.abs, { left: 0, top: 300, width: 286, height: 130 }]} />
        <T f={F.pfi} size={34} c="#FFFFFF" ls={-1} at={[14, 336]}>The ₹836 coup.</T>
        <T f={F.pjs} size={10.5} c="#FFFFFF" op={0.8} lh={14} w={180} at={[14, 384]}>How @arjun.r beat 92 collectors to the pink Datsun 240Z</T>
        <View style={[s.abs, { left: 218, top: 378, width: 54, height: 40, borderRadius: 2, backgroundColor: '#FFFFFF', alignItems: 'center', paddingTop: 5 }]}>
          <Bars w={44} h={22} c="#111111" seed={31} /><T f={F.sm} size={5.5} c="#111111">49  261211</T>
        </View>
        <Sweep w={286} h={430} strength={0.18} />
      </View>
      <Seal size={72} big="WON" small="IT!" at={[256, 176]} rot={14} />
    </View>
  );
}

/** 07 · Boarding pass: photo header with bold route type, QR stub (ref: trips card). */
function Boarding() {
  const lab = (t: string, x: number, y: number) => <T f={F.smb} size={8} c={Y.ink3} ls={8} at={[x, y]}>{t}</T>;
  const val = (t: string, x: number, y: number, c: string = Y.ink) => <T f={F.pjb} size={13.5} c={c} at={[x, y]}>{t}</T>;
  return (
    <View style={{ width: 296, height: 456, filter: 'drop-shadow(0px 18px 20px rgba(138,106,0,0.18))' } as any}>
      <Svg width={296} height={456} style={StyleSheet.absoluteFill}><Path d={notched(296, 456, 24, 360, 13)} fill="#FFFFFF" /></Svg>
      <View style={[s.abs, { left: 8, top: 8, width: 280, height: 200, borderRadius: 18, overflow: 'hidden' }]}>
        <Photo w={280} h={200} />
        <LinearGradient colors={['rgba(0,0,0,0.78)', 'rgba(0,0,0,0.45)', 'rgba(0,0,0,0)', 'rgba(0,0,0,0.35)']} locations={[0, 0.42, 0.62, 1]} style={StyleSheet.absoluteFill} />
        <T f={F.pjx} size={34} c="#FFFFFF" ls={4} lh={34} at={[14, 14]}>{'DATSUN\n240Z'}</T>
        <T f={F.pjb} size={11} c="#FFFFFF" op={0.92} ls={6} at={[14, 88]}>11 DEC → YOUR SHELF</T>
        <Gold style={{ position: 'absolute', left: 12, top: 152, width: 38, height: 38, borderRadius: 19, borderWidth: 2, borderColor: '#FFFFFF', alignItems: 'center', justifyContent: 'center' }}><Icon name="trophy" size={18} color={Y.ink} /></Gold>
        <View style={[s.abs, { left: 56, top: 152, width: 38, height: 38, borderRadius: 19, borderWidth: 2, borderColor: '#FFFFFF', backgroundColor: '#FF6B8A', alignItems: 'center', justifyContent: 'center' }]}>
          <T f={F.pjx} size={12} c="#FFFFFF" lh={13}>93</T><T f={F.pjb} size={6} c="#FFFFFF" ls={6}>BIDS</T>
        </View>
        <Sweep w={280} h={200} strength={0.3} />
      </View>
      <T f={F.pjx} size={30} c={Y.ink} at={[22, 220]}>FRI</T><T f={F.pjm} size={10} c={Y.ink3} at={[22, 260]}>Freebie Friday</T>
      <T f={F.pjx} size={30} c={Y.ink} at={[0, 220]} w={274} align="right">ARJ</T><T f={F.pjm} size={10} c={Y.ink3} at={[0, 260]} w={274} align="right">Arjun’s shelf</T>
      <Dash x={96} y={241} w={104} c={Y.ink} op={0.3} />
      <View style={[s.abs, { left: 133, top: 227, width: 30, height: 30, borderRadius: 15, backgroundColor: Y.y500, alignItems: 'center', justifyContent: 'center' }]}><Icon name="truck" size={16} color={Y.ink} /></View>
      {lab('WINNER', 22, 290)}{val('Arjun R.', 22, 303)}{lab('SEAT', 114, 290)}{val('1 of 93', 114, 303)}{lab('FARE', 206, 290)}{val('₹836', 206, 303)}
      <Dash x={22} y={359} w={252} c={Y.ink} op={0.25} d="5,4" />
      {lab('BOARDING', 22, 380)}{val('Fri · 8:15 PM', 22, 393)}{lab('GATE', 22, 416)}{val('Your door', 22, 429)}
      {lab('CLASS', 120, 380)}{val('Gold', 120, 393, GOLD.lo)}{lab('FLIGHT', 120, 416)}{val('FF-049', 120, 429)}
      <View style={[s.abs, { left: 206, top: 378 }]}><QR mod={3.2} c={Y.ink} /></View>
    </View>
  );
}
function QR({ mod, c, seed = 9 }: { mod: number; c: string; seed?: number }) {
  const N = 21;
  let r = seed;
  const rnd = () => { r = (r * 9301 + 49297) % 233280; return r / 233280; };
  const fin = (x: number, y: number) => (x < 7 && y < 7) || (x >= N - 7 && y < 7) || (x < 7 && y >= N - 7);
  const fv = (x: number, y: number) => { const lx = x >= N - 7 ? x - (N - 7) : x, ly = y >= N - 7 ? y - (N - 7) : y; return lx === 0 || lx === 6 || ly === 0 || ly === 6 || (lx >= 2 && lx <= 4 && ly >= 2 && ly <= 4); };
  let d = '';
  for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
    const sep = (x === 7 || y === 7 || x === N - 8 || y === N - 8) && ((x <= 7 && y <= 7) || (x >= N - 8 && y <= 7) || (x <= 7 && y >= N - 8));
    const on = fin(x, y) ? fv(x, y) : sep ? false : rnd() < 0.5;
    if (on) d += `M${x * mod} ${y * mod}h${mod}v${mod}h-${mod}Z`;
  }
  return <Svg width={N * mod} height={N * mod}><Path d={d} fill={c} /></Svg>;
}

/** 08 · Certificate of victory on cream paper, gold rules and seal. */
function Certificate() {
  const corner = (x: number, y: number) => <Gold key={`${x}${y}`} style={{ position: 'absolute', left: x - 4.5, top: y - 4.5, width: 9, height: 9, transform: [{ rotate: '45deg' }] }} />;
  return (
    <View style={[s.paper]}>
      <LinearGradient colors={['#FFFCF2', '#F5ECD6']} style={StyleSheet.absoluteFill} />
      <View style={[s.abs, { left: 10, top: 10, width: 280, height: 404, borderRadius: 3, borderWidth: 3, borderColor: GOLD.mid }]} />
      <View style={[s.abs, { left: 17, top: 17, width: 266, height: 390, borderRadius: 2, borderWidth: 0.8, borderColor: 'rgba(160,106,8,0.55)' }]} />
      {corner(17, 17)}{corner(283, 17)}{corner(17, 407)}{corner(283, 407)}
      <Logo h={15} c="#3B2A00" style={{ position: 'absolute', alignSelf: 'center', top: 30 }} />
      <T f={F.pfi} size={40} c="#2C2000" at={[0, 56]} w={300} align="center">Certificate</T>
      <T f={F.pjb} size={10} c={GOLD.lo} ls={40} at={[0, 110]} w={300} align="center">OF VICTORY</T>
      <View style={[s.abs, { left: 84, top: 137, width: 54, height: 1, backgroundColor: 'rgba(160,106,8,0.6)' }]} />
      <View style={[s.abs, { left: 162, top: 137, width: 54, height: 1, backgroundColor: 'rgba(160,106,8,0.6)' }]} />
      <T f={F.isi} size={15} c="#6B5A3A" at={[0, 148]} w={300} align="center">This certifies that</T>
      <T f={F.ha} size={22} c="#1F1A10" at={[0, 170]} w={300} align="center">Arjun R.</T>
      <View style={[s.abs, { left: 65, top: 218, width: 170, height: 1, backgroundColor: 'rgba(160,106,8,0.5)' }]} />
      <T f={F.is} size={14.5} c="#3B3222" lh={18} at={[40, 228]} w={220} align="center">won the Hot Wheels Datsun 240Z at Freebie Friday Nº 49, outbidding 92 fellow collectors.</T>
      <View style={[s.abs, { left: 133, top: 340, width: 18, height: 46, backgroundColor: '#07A866', transform: [{ rotate: '14deg' }] }]} />
      <View style={[s.abs, { left: 151, top: 340, width: 18, height: 46, backgroundColor: '#058A55', transform: [{ rotate: '-14deg' }] }]} />
      <Seal size={84} big="1ST" small="OF 93" at={[150, 332]} />
      <T f={F.ha} size={12} c="#1F1A10" at={[38, 330]}>Vingo</T>
      <View style={[s.abs, { left: 34, top: 360, width: 72, height: 1, backgroundColor: 'rgba(160,106,8,0.6)' }]} />
      <T f={F.smb} size={7} c="#6B5A3A" ls={10} at={[34, 365]}>DROP HOST</T>
      <T f={F.pjb} size={10.5} c="#1F1A10" at={[194, 342]}>11 · 12 · 2026</T>
      <View style={[s.abs, { left: 194, top: 360, width: 72, height: 1, backgroundColor: 'rgba(160,106,8,0.6)' }]} />
      <T f={F.smb} size={7} c="#6B5A3A" ls={10} at={[194, 365]}>DATE</T>
      <Sweep w={300} h={424} strength={0.25} delay={1200} />
    </View>
  );
}

/** 09 · Orbit: social card with the winner up top and bidders orbiting (ref: rings + avatars). */
function OrbitCard() {
  const btn = (k: IconName, sz: number, gold?: boolean) => gold
    ? <Gold key={k} style={{ width: sz, height: sz, borderRadius: sz / 2, alignItems: 'center', justifyContent: 'center', boxShadow: '0px 4px 12px rgba(160,106,8,0.4)' } as ViewStyle}><Icon name={k} size={24} color={Y.ink} /></Gold>
    : <View key={k} style={{ width: sz, height: sz, borderRadius: sz / 2, backgroundColor: 'rgba(255,255,255,0.2)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.5)', alignItems: 'center', justifyContent: 'center' }}><Icon name={k} size={18} color="#FFFFFF" /></View>;
  return (
    <View style={{ width: 264, height: 436 }}>
      <View style={s.orbCard}>
        <Photo w={264} h={376} />
        <LinearGradient colors={['rgba(0,0,0,0.72)', 'rgba(0,0,0,0.4)', 'rgba(0,0,0,0)']} locations={[0, 0.6, 1]} style={[s.abs, { left: 0, top: 0, width: 264, height: 190 }]} />
        <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(0,0,0,0.6)']} style={[s.abs, { left: 0, top: 246, width: 264, height: 130 }]} />
        <Image source={avatars.arjun} style={[s.abs, { left: 14, top: 14, width: 32, height: 32, borderRadius: 16, borderWidth: 2, borderColor: '#FFFFFF' }]} />
        <T f={F.pjb} size={12.5} c="#FFFFFF" at={[54, 14]}>Arjun R.</T>
        <T f={F.pjm} size={10} c="#FFFFFF" op={0.8} at={[54, 31]}>won this Friday</T>
        <View style={[s.abs, s.glassChip, { right: 14, top: 19, borderColor: 'rgba(255,255,255,0.6)' }]}><T f={F.pjs} size={10} c="#FFFFFF">+ Follow</T></View>
        <T f={F.pf} size={30} c="#FFFFFF" at={[0, 62]} w={264} align="center">Datsun 240Z</T>
        <T f={F.pjs} size={11} c="#FFFFFF" op={0.88} at={[0, 106]} w={264} align="center">Won at ₹836 · Freebie Friday</T>
        <View style={[s.abs, { left: 0, right: 0, top: 307, flexDirection: 'row', justifyContent: 'center', alignItems: 'center', gap: 12 }]}>
          {btn('heart', 40)}{btn('trophy', 54, true)}{btn('share', 40)}
        </View>
        <Sweep w={264} h={376} strength={0.25} />
      </View>
      <View style={[s.abs, { left: 58, top: 392, flexDirection: 'row', alignItems: 'center' }]}>
        {(['priya', 'meera', 'kabir'] as const).map((a, i) => <Image key={a} source={avatars[a]} style={[s.stackAv, { marginLeft: i ? -8 : 0 }]} />)}
        <View style={[s.stackAv, { marginLeft: -8, backgroundColor: Y.ink, alignItems: 'center', justifyContent: 'center' }]}><T f={F.pjb} size={8.5} c="#FFFFFF">+89</T></View>
        <T f={F.pjs} size={12} c="#5C6477" style={{ marginLeft: 8 }}>92 collectors bid</T>
      </View>
    </View>
  );
}

/** 10 · Stamp: perforated postage stamp on an airmail envelope, inked postmark. */
function Stamp() {
  const SW = 210, SH = 262, ink = '#22314F';
  const holes: [number, number][] = [];
  for (let x = 8; x <= SW - 8; x += 14) holes.push([x, 0], [x, SH]);
  for (let y = 8; y <= SH - 8; y += 14) holes.push([0, y], [SW, y]);
  const stripes = ['#0ACE82', '#FFFFFF', '#FFDA2A', '#FFFFFF'];
  return (
    <View style={{ width: 330, height: 450 }}>
      <View style={[s.abs, s.env, { transform: [{ rotate: '-5deg' }] }]}>
        <View style={{ position: 'absolute', left: -300, top: -300, width: 900, height: 1000, flexDirection: 'row', transform: [{ rotate: '45deg' }] }}>
          {Array.from({ length: 56 }, (_, i) => <View key={i} style={{ width: 17, height: 1000, backgroundColor: stripes[i % 4] }} />)}
        </View>
        <View style={[s.abs, { left: 10, top: 10, right: 10, bottom: 10, borderRadius: 2, backgroundColor: '#FFFDF8' }]} />
        <T f={F.cv} size={21} c="#2B3A55" lh={24} at={[118, 304]}>{'Arjun R.\nTop shelf, Mumbai'}</T>
        <Gold dir="h" style={{ position: 'absolute', left: 26, top: 350, width: 84, height: 24, borderRadius: 4, alignItems: 'center', justifyContent: 'center' }}><T f={F.smb} size={8} c={GOLD.ink} ls={8}>FIRST CLASS</T></Gold>
      </View>
      <View style={[s.abs, { left: 196 - SW / 2, top: 182 - SH / 2, width: SW, height: SH, transform: [{ rotate: '4deg' }], filter: 'drop-shadow(0px 8px 9px rgba(58,42,16,0.22))' } as any]}>
        <Svg width={SW} height={SH} style={StyleSheet.absoluteFill}>
          <Defs><Mask id="perf" x="0" y="0" width={SW} height={SH}><Rect width={SW} height={SH} fill="#FFFFFF" />{holes.map(([x, y], i) => <Circle key={i} cx={x} cy={y} r={5} fill="#000000" />)}</Mask></Defs>
          <Rect width={SW} height={SH} fill="#FFFFFF" mask="url(#perf)" />
        </Svg>
        <View style={[s.abs, { left: 14, top: 14, width: SW - 28, height: SH - 28, overflow: 'hidden' }]}>
          <Photo w={SW - 28} h={SH - 28} />
          <LinearGradient colors={['rgba(0,0,0,0.55)', 'rgba(0,0,0,0)']} style={[s.abs, { left: 0, top: 0, right: 0, height: 60 }]} />
          <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(0,0,0,0.75)']} style={[s.abs, { left: 0, bottom: 0, right: 0, height: 70 }]} />
          <T f={F.pjx} size={24} c="#FFFFFF" at={[0, 6]} w={SW - 38} align="right">₹836</T>
          <T f={F.smb} size={11} c="#FFFFFF" ls={24} at={[10, SH - 28 - 40]}>VINGO POST</T>
          <T f={F.smb} size={7} c="#FFFFFF" op={0.8} ls={12} at={[10, SH - 28 - 20]}>FREEBIE FRIDAY · INDIA</T>
          <Sweep w={SW - 28} h={SH - 28} strength={0.3} />
        </View>
      </View>
      <View style={[s.abs, { left: 150 - 125, top: 300 - 55, width: 250, height: 110, opacity: 0.82, transform: [{ rotate: '-10deg' }] }]}>
        <Svg width={250} height={110} style={StyleSheet.absoluteFill}>
          <Circle cx={55} cy={55} r={51} stroke={ink} strokeWidth={2.2} fill="none" />
          <Circle cx={55} cy={55} r={42} stroke={ink} strokeWidth={1} fill="none" />
          {[0, 1, 2, 3].map((i) => <Path key={i} d={'M112 ' + (28 + i * 16) + Array.from({ length: 28 }, (_, k) => ` L${112 + (k + 1) * 5} ${(28 + i * 16 + Math.sin((k + 1) * 0.55) * 4).toFixed(2)}`).join('')} stroke={ink} strokeWidth={2} fill="none" />)}
        </Svg>
        <View style={[s.abs, { left: 3, top: 24, width: 104, alignItems: 'center' }]}>
          <T f={F.smb} size={8.5} c={ink} ls={14}>MUMBAI</T><T f={F.pjx} size={13} c={ink}>11 DEC 26</T><T f={F.smb} size={8} c={ink} ls={14}>WINNER</T>
        </View>
      </View>
    </View>
  );
}

/** 11 · Black card: brushed metal "Winners Club" card with gold foil. */
function BlackCard() {
  return (
    <View style={s.metal}>
      <LinearGradient colors={['#2E2E2E', '#121212', '#1E1E1E']} locations={[0, 0.45, 1]} start={{ x: 0.2, y: 0 }} end={{ x: 0.8, y: 1 }} style={StyleSheet.absoluteFill} />
      {Array.from({ length: 70 }, (_, i) => <View key={i} style={{ position: 'absolute', left: 0, right: 0, top: i * 6, height: 0.6, backgroundColor: `rgba(255,255,255,${i % 2 ? 0.018 : 0.03})` }} />)}
      <View style={[s.abs, { left: 7, top: 72 }]}><Glow size={250} color="#E7B238" opacity={0.35} /></View>
      <Logo h={18} c={GOLD.text} at={[22, 24]} />
      <T f={F.smb} size={8} c={GOLD.mid} ls={24} at={[0, 29]} w={242} align="right">WINNERS CLUB</T>
      <Gold style={{ position: 'absolute', left: 22, top: 64, width: 42, height: 32, borderRadius: 6 }}>
        {[[0, 10, 14, 1], [0, 21, 14, 1], [28, 10, 14, 1], [28, 21, 14, 1], [14, 0, 1, 32], [27, 0, 1, 32]].map(([x, y, w, h], i) => <View key={i} style={{ position: 'absolute', left: x, top: y, width: w, height: h, backgroundColor: 'rgba(160,106,8,0.8)' }} />)}
      </Gold>
      <Pack h={196} cx={140} cy={200} rot={-8} shadow="rgba(0,0,0,0.6)" />
      <T f={F.pjs} size={15} c={GOLD.text} ls={18} at={[22, 316]}>ARJUN R.</T>
      <T f={F.sm} size={7.5} c={GOLD.mid} op={0.75} ls={6} at={[22, 342]}>MEMBER Nº 001 · SINCE DEC 2026</T>
      <T f={F.sm} size={7.5} c={GOLD.mid} op={0.75} ls={6} at={[22, 384]}>FREEBIE FRIDAY Nº 49</T>
      <T f={F.smb} size={7} c={GOLD.mid} op={0.75} ls={10} at={[0, 356]} w={242} align="right">WINNING BID</T>
      <T f={F.pjx} size={26} c={GOLD.text} at={[0, 364]} w={242} align="right">₹836</T>
      <Sweep w={264} h={416} strength={0.14} delay={1100} />
    </View>
  );
}

/** 12 · Stats: wrapped-style rank card, big #1 and three numbers. */
function Stats() {
  const tiles: [string, string, boolean][] = [['6', 'bids placed', false], ['₹836', 'winning bid', true], ['15m', 'to win', false]];
  return (
    <View style={s.stats}>
      <LinearGradient colors={['#FFE566', '#FFD21A']} style={[s.abs, { left: 0, top: 0, width: 296, height: 246 }]} />
      <T f={F.smb} size={8.5} c={Y.ink} ls={14} at={[22, 24]}>MY FREEBIE FRIDAY</T>
      <Logo h={15} c={Y.ink} style={{ position: 'absolute', right: 22, top: 19 }} />
      <T f={F.pjx} size={112} c={Y.ink} ls={-6} at={[12, 36]}>#1</T>
      <T f={F.pjb} size={15} c={Y.ink} at={[22, 202]}>out of 93 collectors</T>
      <Pack h={176} cx={258} cy={128} rot={10} shadow="rgba(94,65,0,0.35)" />
      <View style={[s.abs, { left: 18, top: 290, flexDirection: 'row', gap: 8 }]}>
        {tiles.map(([n, l, g]) => (
          <View key={l} style={s.tile}>
            <T f={F.pjx} size={n.length > 3 ? 19 : 24} c={g ? GOLD.text : '#FFFFFF'}>{n}</T>
            <T f={F.pjs} size={10} c="#FFFFFF" op={0.6} style={{ marginTop: 8 }}>{l}</T>
          </View>
        ))}
      </View>
      <T f={F.pjs} size={12} c="#FFFFFF" op={0.75} at={[22, 394]}>Outbid 92 collectors in 15 minutes.</T>
      <T f={F.smb} size={8} c={GOLD.mid} ls={8} at={[22, 420]}>Next drop · Friday 8 PM</T>
      <Sweep w={296} h={456} strength={0.2} />
    </View>
  );
}

const RAISED = 'inset 0px 2px 2px rgba(255,255,255,0.6), inset 0px -4px 8px rgba(0,0,0,0.16)';
const s = StyleSheet.create({
  abs: { position: 'absolute' },
  topBar: { left: 20, right: 20, top: 60, height: 40, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  round: { width: 40, height: 40, borderRadius: 20, alignItems: 'center', justifyContent: 'center' },
  roundLight: { backgroundColor: 'rgba(255,255,255,0.92)', boxShadow: '0px 2px 8px rgba(0,0,0,0.07)' } as ViewStyle,
  row: { left: 16, right: 16, top: 676, flexDirection: 'row', justifyContent: 'space-between' },
  target: { width: 56, height: 56, borderRadius: 28, alignItems: 'center', justifyContent: 'center', overflow: 'hidden' },
  targetLight: { backgroundColor: '#FFFFFF', borderWidth: 1, borderColor: 'rgba(0,0,0,0.07)', boxShadow: '0px 2px 6px rgba(0,0,0,0.05)' } as ViewStyle,
  btn: { height: 56, borderRadius: 999, backgroundColor: Y.y500, alignItems: 'center', justifyContent: 'center', overflow: 'hidden', boxShadow: RAISED } as ViewStyle,
  goldPill: { height: 28, paddingHorizontal: 12, borderRadius: 999, alignItems: 'center', justifyContent: 'center' },
  glassChip: { paddingHorizontal: 10, paddingVertical: 5, borderRadius: 999, backgroundColor: 'rgba(255,255,255,0.18)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.35)' },
  pol: { position: 'absolute', padding: 14, paddingBottom: 0, borderRadius: 4, backgroundColor: '#FFFFFF', boxShadow: '0px 14px 30px rgba(58,42,16,0.16), 0px 1px 3px rgba(0,0,0,0.06)' } as ViewStyle,
  poster: { left: 0, top: 0, width: 290, height: 456, borderRadius: 28, overflow: 'hidden', backgroundColor: '#111111', boxShadow: '0px 24px 48px rgba(0,0,0,0.28)' } as ViewStyle,
  holoFace: { position: 'absolute', left: 10, top: 10, width: 270, height: 412, borderRadius: 14, overflow: 'hidden', borderWidth: 1.5, borderColor: GOLD.mid },
  holoRow: { left: 16, width: 238, height: 28, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  issue: { width: 280, height: 418, borderRadius: 6, overflow: 'hidden', boxShadow: '0px 12px 30px rgba(0,0,0,0.14)' } as ViewStyle,
  cover: { left: 7, top: 9, width: 286, height: 430, borderRadius: 6, overflow: 'hidden', boxShadow: '0px 20px 44px rgba(0,0,0,0.26)' } as ViewStyle,
  paper: { width: 300, height: 424, borderRadius: 6, overflow: 'hidden', boxShadow: '0px 24px 50px rgba(0,0,0,0.45)' } as ViewStyle,
  orbCard: { width: 264, height: 376, borderRadius: 24, overflow: 'hidden', backgroundColor: '#111111', boxShadow: '0px 22px 44px rgba(42,53,80,0.28)' } as ViewStyle,
  orbAv: { position: 'absolute', borderWidth: 2, borderColor: '#FFFFFF', boxShadow: '0px 4px 10px rgba(42,53,80,0.2)' } as any,
  stackAv: { width: 26, height: 26, borderRadius: 13, borderWidth: 2, borderColor: '#FFFFFF' },
  env: { left: 15, top: 30, width: 300, height: 392, borderRadius: 6, overflow: 'hidden', backgroundColor: '#FFFFFF', boxShadow: '0px 14px 34px rgba(107,78,30,0.16)' } as ViewStyle,
  metal: { width: 264, height: 416, borderRadius: 22, overflow: 'hidden', borderWidth: 1, borderColor: GOLD.mid, boxShadow: '0px 30px 60px rgba(0,0,0,0.65), 0px 0px 44px rgba(231,178,56,0.16)' } as ViewStyle,
  stats: { width: 296, height: 456, borderRadius: 28, overflow: 'hidden', backgroundColor: '#141414', boxShadow: '0px 24px 48px rgba(0,0,0,0.26)' } as ViewStyle,
  tile: { width: 78, height: 86, borderRadius: 16, paddingLeft: 12, paddingTop: 16, backgroundColor: 'rgba(255,255,255,0.07)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.08)' },
});
