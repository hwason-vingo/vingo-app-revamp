// Freebie Friday · end of bid. Three motion directions × three outcomes (won / next in line / lost).
// Statics: one hero object, one short line, one action. Controls use the main-flow 3D construction
// (yellow + 32% gloss + inner highlight / inner shade), from Dev handoff "Bid flow · 14" (1553:33350).
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, PanResponder, Pressable, StyleSheet, View, type ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Text } from '../../../components';
import { Icon } from '../../../icons/Icon';
import { ScreenFrame, useChrome } from '../../../app/chrome';
import { fontFamily, fontFamilyExtraBold } from '../../../theme';
import { eventAssets } from '../assets';
import { Confetti, Glow, Motes, ND, Puffs, Rays, Sparkle, Streak, Y, useLoop, usePop, useTimeline } from './fx';

export type Outcome = 'won' | 'line' | 'lost';
export type Direction = 'unlock' | 'levelup' | 'spotlight';

const W = 402;
const RATIO = 0.715; // blister card w / h
const HERO_TOP = 104;
const HERO_H = 452;

const COPY: Record<Outcome, { title: string; sub: string }> = {
  won: { title: 'It’s yours.', sub: 'You beat 92 bidders.' },
  line: { title: 'You’re next in line.', sub: 'It’s yours if the winner doesn’t pay in 24h.' },
  lost: { title: 'Better luck next time.', sub: 'You finished #7 of 93.' },
};
const RANK: Record<Outcome, number> = { won: 1, line: 2, lost: 7 };

/** Palette per outcome: gold for the win, soft gold for #2, silver for the rest. */
const TONE = {
  won: { hi: '#FFF6C4', mid: '#FFDA2A', lo: '#C99A00', face: ['#FFFBE6', '#FFE97F'] as const, wash: '#FFF1A8', ray: Y.y500 },
  line: { hi: '#FFFBE6', mid: '#FFE97F', lo: '#D1B322', face: ['#FFFDF2', '#FFF4BF'] as const, wash: '#FFF7D1', ray: Y.y200 },
  lost: { hi: '#FFFFFF', mid: '#E4E4E4', lo: '#A9A9A9', face: ['#FAFAFA', '#ECECEC'] as const, wash: '#F1F1F1', ray: '#E0E0E0' },
};

/** When the copy/actions start, per direction (ms). */
const COPY_AT: Record<Direction, number> = { unlock: 1500, levelup: 1750, spotlight: 1050 };

export function BidResultScreen({ direction = 'unlock', outcome = 'won' }: { direction?: Direction; outcome?: Outcome }) {
  const [run, setRun] = useState(0);
  return (
    <ScreenFrame statusBar="Dark" background="bgPrimary">
      <Body key={run} direction={direction} outcome={outcome} onReplay={() => setRun((r) => r + 1)} />
    </ScreenFrame>
  );
}

function Body({ direction, outcome, onReplay }: { direction: Direction; outcome: Outcome; onReplay: () => void }) {
  const chrome = useChrome();
  const at = COPY_AT[direction];
  const tone = TONE[outcome];
  return (
    <View style={{ flex: 1 }}>
      {/* light from above */}
      <View pointerEvents="none" style={[styles.abs, { left: -199, top: -420, width: 800, height: 900 }]}>
        <Glow size={800} color={tone.wash} opacity={1} />
      </View>

      <Pressable onPress={onReplay} style={[styles.abs, { left: 0, top: HERO_TOP, width: W, height: HERO_H }]}>
        {direction === 'unlock' && <MedallionHero outcome={outcome} />}
        {direction === 'levelup' && <PedestalHero outcome={outcome} />}
        {direction === 'spotlight' && <CardHero outcome={outcome} />}
      </Pressable>

      <View style={[styles.close, { top: chrome.top - 6 }]}>
        <Icon name="close" size={20} color={Y.ink} />
      </View>

      <View style={[styles.abs, { left: 0, right: 0, top: HERO_TOP + HERO_H + 6, alignItems: 'center', paddingHorizontal: 32 }]}>
        <Title outcome={outcome} direction={direction} at={at} />
        <Fade delay={at + 140}>
          <Text variant="bodyLarge" style={styles.sub}>{COPY[outcome].sub}</Text>
        </Fade>
      </View>

      <Fade delay={at + 300} style={[styles.abs, { left: 20, right: 20, bottom: chrome.bottom + 10 }]}>
        <Actions outcome={outcome} />
      </Fade>
    </View>
  );
}

function Fade({ delay, children, style }: { delay: number; children: React.ReactNode; style?: ViewStyle | ViewStyle[] }) {
  const t = useTimeline(delay, 560);
  return (
    <Animated.View style={[style as any, { opacity: t, transform: [{ translateY: t.interpolate({ inputRange: [0, 1], outputRange: [14, 0] }) }] }]}>
      {children}
    </Animated.View>
  );
}

/** Title. In "Level up" it is the stretchy word: it warps in at the centre of the screen, then drops into place. */
function Title({ outcome, direction, at }: { outcome: Outcome; direction: Direction; at: number }) {
  const text = COPY[outcome].title;
  const fade = useTimeline(at, 560);
  const warp = useRef(new Animated.Value(direction === 'levelup' ? 0 : 1)).current;
  const drop = useTimeline(direction === 'levelup' ? 820 : 0, direction === 'levelup' ? 620 : 1, Easing.inOut(Easing.cubic));
  useEffect(() => {
    if (direction === 'levelup') Animated.spring(warp, { toValue: 1, friction: 3.2, tension: 70, useNativeDriver: ND }).start();
  }, [direction, warp]);
  if (direction !== 'levelup') {
    return (
      <Animated.Text style={[styles.title, outcome === 'lost' && { color: '#3A3A3A' }, { opacity: fade, transform: [{ translateY: fade.interpolate({ inputRange: [0, 1], outputRange: [16, 0] }) }] }]}>
        {text}
      </Animated.Text>
    );
  }
  return (
    <Animated.Text style={[styles.title, outcome === 'lost' && { color: '#3A3A3A' }, {
      opacity: warp.interpolate({ inputRange: [0, 0.12, 1], outputRange: [0, 1, 1] }),
      transform: [
        { translateY: drop.interpolate({ inputRange: [0, 1], outputRange: [-160, 0] }) },
        { scale: drop.interpolate({ inputRange: [0, 1], outputRange: [1.35, 1] }) },
        { scaleX: warp.interpolate({ inputRange: [0, 0.5, 0.8, 1], outputRange: [0.15, 1.22, 0.93, 1] }) },
        { scaleY: warp.interpolate({ inputRange: [0, 0.5, 0.8, 1], outputRange: [1.9, 0.8, 1.07, 1] }) },
        { skewX: warp.interpolate({ inputRange: [0, 0.5, 1], outputRange: ['-16deg', '7deg', '0deg'] }) },
      ] }]}>
      {text}
    </Animated.Text>
  );
}

// ───────────────────────── actions (main-flow 3D construction) ─────────────────────────
const RAISED = 'inset 0px 2px 2px rgba(255,255,255,0.6), inset 0px -4px 8px rgba(0,0,0,0.16)';
const GLOSS = ['rgba(255,255,255,0.32)', 'rgba(255,255,255,0)'] as const;

function Actions({ outcome }: { outcome: Outcome }) {
  if (outcome === 'won') {
    return (
      <View style={{ alignItems: 'center', gap: 14 }}>
        <PayClock />
        <Slide3D label="Slide to pay ₹836" />
      </View>
    );
  }
  return (
    <View style={{ gap: 6 }}>
      <Button3D label={outcome === 'line' ? 'Notify me' : 'Remind me next Friday'} icon="bell" />
      <Pressable style={styles.link}>
        <Text variant="labelButtonSmall" style={{ color: Y.ink2 }}>{outcome === 'line' ? 'Explore the next drop' : 'Browse similar'}</Text>
      </Pressable>
    </View>
  );
}

function Button3D({ label, icon }: { label: string; icon?: 'bell' }) {
  return (
    <Pressable style={({ pressed }) => [styles.btn, pressed && { transform: [{ scale: 0.98 }] }]}>
      <LinearGradient colors={GLOSS} locations={[0, 0.6]} style={[StyleSheet.absoluteFill, { borderRadius: 999 }]} />
      {icon && <Icon name={icon} size={20} color={Y.ink} />}
      <Text variant="labelButton" style={{ color: Y.ink }}>{label}</Text>
    </Pressable>
  );
}

const KNOB = 52;
function Slide3D({ label }: { label: string }) {
  const x = useRef(new Animated.Value(0)).current;
  const [trackW, setTrackW] = useState(362);
  const max = trackW - KNOB - 8;
  const pan = useRef(PanResponder.create({
    onStartShouldSetPanResponder: () => true,
    onPanResponderMove: (_, g) => x.setValue(Math.max(0, Math.min(max, g.dx))),
    onPanResponderRelease: () => Animated.spring(x, { toValue: 0, friction: 6, useNativeDriver: false }).start(),
  })).current;
  const wave = useLoop(1600, 0, Easing.inOut(Easing.sin));
  return (
    <View style={[styles.slide]} onLayout={(e) => setTrackW(e.nativeEvent.layout.width)}>
      <LinearGradient colors={GLOSS} locations={[0, 0.6]} style={[StyleSheet.absoluteFill, { borderRadius: 999 }]} />
      <Animated.View {...pan.panHandlers} style={[styles.knob, { transform: [{ translateX: x }] }]}>
        <Icon name="arrow-right" size={22} color={Y.ink} />
      </Animated.View>
      <View pointerEvents="none" style={styles.slideLabel}>
        <Text variant="labelButton" style={{ color: Y.ink }}>{label}</Text>
      </View>
      <View pointerEvents="none" style={styles.chevrons}>
        {[0, 1, 2].map((i) => (
          <Animated.View key={i} style={{ opacity: wave.interpolate({ inputRange: [0, 0.33 * i + 0.01, 0.33 * i + 0.34, 1], outputRange: [0.25, 0.25, 1, 0.25], extrapolate: 'clamp' }) }}>
            <Icon name="chevron-right" size={16} color={Y.ink} />
          </Animated.View>
        ))}
      </View>
    </View>
  );
}

function PayClock() {
  const [s, setS] = useState(23 * 3600 + 59 * 60 + 12);
  useEffect(() => { const t = setInterval(() => setS((v) => Math.max(0, v - 1)), 1000); return () => clearInterval(t); }, []);
  const p = (n: number) => String(n).padStart(2, '0');
  return (
    <View style={styles.clock}>
      <Image source={eventAssets.stopwatch} style={{ width: 22, height: 22 }} resizeMode="contain" />
      <Text variant="bodySmallStrong" style={{ color: Y.ink }}>Pay in </Text>
      <Text variant="bodySmallStrong" style={{ color: Y.ink, fontVariant: ['tabular-nums'], marginLeft: -4 }}>
        {p(Math.floor(s / 3600))}:{p(Math.floor((s % 3600) / 60))}:{p(s % 60)}
      </Text>
    </View>
  );
}

// ───────────────────────── shared hero bits ─────────────────────────
function Product({ h, faded, style }: { h: number; faded?: boolean; style?: ViewStyle }) {
  return (
    <View style={[{ width: Math.round(h * RATIO), height: h }, style]}>
      <Image source={eventAssets.datsun} style={{ width: '100%', height: '100%', opacity: faded ? 0.55 : 1 }} resizeMode="contain" />
    </View>
  );
}

function Sparkles({ outcome, cx, cy, r, from = 1100 }: { outcome: Outcome; cx: number; cy: number; r: number; from?: number }) {
  if (outcome === 'lost') return null;
  const n = outcome === 'won' ? 6 : 3;
  return (
    <>
      {Array.from({ length: n }, (_, i) => {
        const a = (i / n) * Math.PI * 2 - 0.9;
        const rr = r * (1 + (i % 2) * 0.18);
        return <Sparkle key={i} x={cx + Math.cos(a) * rr} y={cy + Math.sin(a) * rr} size={9 + (i % 3) * 5} color={i % 2 ? '#FFFFFF' : Y.y500} delay={from + i * 260} period={1500 + (i % 3) * 400} />;
      })}
    </>
  );
}

/** Small 3D rank coin. */
function RankCoin({ outcome, size = 56, value }: { outcome: Outcome; size?: number; value?: number | string }) {
  const t = TONE[outcome];
  return (
    <View style={{ width: size, height: size, borderRadius: size / 2, overflow: 'hidden', borderWidth: 3, borderColor: '#FFFFFF',
      boxShadow: `0px 6px 14px rgba(120,90,0,${outcome === 'lost' ? 0.12 : 0.28})` } as ViewStyle}>
      <LinearGradient colors={[t.hi, t.mid, t.lo]} start={{ x: 0.2, y: 0 }} end={{ x: 0.8, y: 1 }} style={StyleSheet.absoluteFill} />
      <View style={[StyleSheet.absoluteFill, { borderRadius: size / 2, boxShadow: RAISED, alignItems: 'center', justifyContent: 'center' } as ViewStyle]}>
        <Text style={{ fontFamily: fontFamilyExtraBold, fontSize: size * 0.36, color: Y.ink, letterSpacing: -0.5 }}>#{value ?? RANK[outcome]}</Text>
      </View>
    </View>
  );
}

// ───────────────────────── A · Medallion (motion: badge unlock) ─────────────────────────
// dot → medallion pops → product rises out of a smoke puff → white flash → rays, streaks, sparkles → rank coin drops in
const MED = 288, FACE = 244;
function MedallionHero({ outcome }: { outcome: Outcome }) {
  const t = TONE[outcome];
  const cx = W / 2, cy = 214;
  const dot = useTimeline(0, 260);
  const pop = usePop(180, 5, 105);
  const rise = useTimeline(560, 700, Easing.out(Easing.back(1.3)));
  const flash = useTimeline(1060, 440, Easing.out(Easing.quad));
  const rays = useTimeline(1100, 800);
  const spin = useLoop(40000);
  const float = useLoop(3600, 1700, Easing.inOut(Easing.sin));
  const sheen = useLoop(3800, 1500, Easing.inOut(Easing.quad));
  const coin = usePop(1350, 4, 140);
  const ph = 206;
  return (
    <View style={StyleSheet.absoluteFill}>
      {outcome !== 'lost' && (
        <View style={[styles.abs, { left: cx - 230, top: cy - 230 }]}>
          <Rays size={460} spin={spin} appear={rays} count={18} color={t.ray} opacity={outcome === 'won' ? 0.42 : 0.5} />
        </View>
      )}
      <Animated.View style={[styles.abs, { left: cx - 6, top: cy - 6, width: 12, height: 12, borderRadius: 6, backgroundColor: Y.y500,
        opacity: dot.interpolate({ inputRange: [0, 0.5, 1], outputRange: [0, 1, 0] }), transform: [{ scale: dot.interpolate({ inputRange: [0, 1], outputRange: [0.4, 3] }) }] }]} />
      <Animated.View style={[styles.abs, { left: cx - MED / 2, top: cy - MED / 2, transform: [{ translateY: float.interpolate({ inputRange: [0, 0.5, 1], outputRange: [0, -6, 0] }) }, { scale: pop }] }]}>
        {/* bezel */}
        <View style={[styles.medal, { boxShadow: `0px 24px 48px rgba(150,110,0,${outcome === 'lost' ? 0.14 : 0.3}), 0px 4px 10px rgba(150,110,0,0.12)` } as ViewStyle]}>
          <LinearGradient colors={[t.hi, t.mid, t.lo, t.mid]} locations={[0, 0.35, 0.75, 1]} start={{ x: 0.15, y: 0 }} end={{ x: 0.85, y: 1 }} style={StyleSheet.absoluteFill} />
          <View style={[StyleSheet.absoluteFill, { borderRadius: MED / 2, boxShadow: 'inset 0px 3px 3px rgba(255,255,255,0.8), inset 0px -6px 12px rgba(0,0,0,0.18)' } as ViewStyle]} />
          {/* recessed face */}
          <View style={styles.face}>
            <LinearGradient colors={t.face} start={{ x: 0.5, y: 0 }} end={{ x: 0.5, y: 1 }} style={StyleSheet.absoluteFill} />
            <Animated.View style={{ position: 'absolute', left: (FACE - ph * RATIO) / 2, top: 22,
              transform: [{ translateY: rise.interpolate({ inputRange: [0, 1], outputRange: [FACE, 0] }) }, { rotate: rise.interpolate({ inputRange: [0, 1], outputRange: ['-8deg', '0deg'] }) }] }}>
              <Product h={ph} faded={outcome === 'lost'} />
            </Animated.View>
            <Animated.View pointerEvents="none" style={{ position: 'absolute', top: -60, left: 0, width: 70, height: FACE + 120,
              transform: [{ translateX: sheen.interpolate({ inputRange: [0, 0.55, 1], outputRange: [-120, FACE + 60, FACE + 60] }) }, { rotate: '22deg' }] }}>
              <LinearGradient colors={['rgba(255,255,255,0)', 'rgba(255,255,255,0.6)', 'rgba(255,255,255,0)']} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={StyleSheet.absoluteFill} />
            </Animated.View>
            {outcome !== 'lost' && <Animated.View style={[StyleSheet.absoluteFill, { backgroundColor: '#FFFFFF', opacity: flash.interpolate({ inputRange: [0, 0.25, 1], outputRange: [0, 0.95, 0] }) }]} />}
            <View pointerEvents="none" style={[StyleSheet.absoluteFill, { borderRadius: FACE / 2, boxShadow: 'inset 0px 8px 16px rgba(120,90,0,0.28), inset 0px -2px 3px rgba(255,255,255,0.7)' } as ViewStyle]} />
          </View>
        </View>
        <Animated.View style={{ position: 'absolute', left: MED / 2 - 30, top: MED - 34, transform: [{ scale: coin }] }}>
          <RankCoin outcome={outcome} size={60} />
        </Animated.View>
      </Animated.View>
      <Puffs cx={cx} cy={cy + FACE / 2 - 10} start={620} spread={90} />
      {outcome === 'won' && <>
        <Streak x={24} y={70} len={100} delay={1200} />
        <Streak x={268} y={300} len={80} delay={1800} period={2600} />
        <Streak x={300} y={40} len={70} delay={2400} period={3000} />
      </>}
      <Sparkles outcome={outcome} cx={cx} cy={cy} r={176} />
    </View>
  );
}

// ───────────────────────── B · Pedestal (motion: level up) ─────────────────────────
// title warps in at the centre and drops → product slams onto the pedestal → rays fan out → rank on the plinth ticks down
function PedestalHero({ outcome }: { outcome: Outcome }) {
  const t = TONE[outcome];
  const cx = W / 2;
  const PW = 236, TOPY = 330; // pedestal width, y of its top face centre
  const ped = usePop(900, 6, 90);
  const slam = useTimeline(1080, 520, Easing.bezier(0.5, 0, 0.75, 0));
  const squash = useRef(new Animated.Value(0)).current;
  const rays = useTimeline(1350, 900);
  const spin = useLoop(32000);
  const float = useLoop(3400, 2100, Easing.inOut(Easing.sin));
  const rank = useTicker(outcome === 'won' ? 6 : outcome === 'line' ? 7 : 7, RANK[outcome], 1700);
  const rankPop = useRef(new Animated.Value(1)).current;
  useEffect(() => {
    const k = setTimeout(() => Animated.sequence([
      Animated.timing(squash, { toValue: 1, duration: 90, useNativeDriver: ND }),
      Animated.spring(squash, { toValue: 0, friction: 3.5, tension: 220, useNativeDriver: ND }),
    ]).start(), 1600);
    return () => clearTimeout(k);
  }, [squash]);
  useEffect(() => {
    rankPop.setValue(1.3);
    Animated.spring(rankPop, { toValue: 1, friction: 4, tension: 200, useNativeDriver: ND }).start();
  }, [rank, rankPop]);
  const ph = 236, pw = Math.round(ph * RATIO);
  return (
    <View style={StyleSheet.absoluteFill}>
      {outcome !== 'lost' && (
        <View style={[styles.abs, { left: cx - 240, top: 190 - 240 }]}>
          <Rays size={480} spin={spin} appear={rays} count={16} color={t.ray} opacity={0.45} />
        </View>
      )}
      {/* pedestal */}
      <Animated.View style={[styles.abs, { left: cx - PW / 2, top: TOPY - 26, width: PW, transform: [{ scale: ped }] }]}>
        {/* cylinder: body + bottom ellipse share one horizontal metal gradient */}
        <View style={{ marginTop: 26, height: 96, boxShadow: `0px 30px 36px rgba(120,90,0,${outcome === 'lost' ? 0.1 : 0.2})`, borderBottomLeftRadius: 40, borderBottomRightRadius: 40 } as ViewStyle}>
          <View style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 52, borderRadius: 999, overflow: 'hidden' }}>
            <LinearGradient colors={[t.lo, t.mid, t.hi, t.mid, t.lo]} locations={[0, 0.25, 0.5, 0.75, 1]} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={StyleSheet.absoluteFill} />
          </View>
          <View style={{ position: 'absolute', left: 0, right: 0, top: 0, bottom: 26, overflow: 'hidden' }}>
            <LinearGradient colors={[t.lo, t.mid, t.hi, t.mid, t.lo]} locations={[0, 0.25, 0.5, 0.75, 1]} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={StyleSheet.absoluteFill} />
          </View>
          <View style={styles.plinthText}>
            <Animated.Text style={[styles.plinthRank, { transform: [{ scale: rankPop }] }]}>#{rank}</Animated.Text>
            <Text variant="captionStrong" style={{ color: 'rgba(26,26,26,0.6)', letterSpacing: 1 }}>OF 93</Text>
          </View>
        </View>
        <View style={[styles.pedTop, { width: PW }]}>
          <LinearGradient colors={[t.hi, t.mid]} start={{ x: 0.5, y: 0 }} end={{ x: 0.5, y: 1 }} style={StyleSheet.absoluteFill} />
          <View style={[StyleSheet.absoluteFill, { borderRadius: PW, boxShadow: 'inset 0px 2px 2px rgba(255,255,255,0.9), inset 0px -3px 6px rgba(0,0,0,0.12)' } as ViewStyle]} />
          <View style={styles.contact} />
        </View>
      </Animated.View>
      {/* product slams in */}
      <Animated.View style={[styles.abs, { left: cx - pw / 2, top: TOPY - ph + 4,
        opacity: slam.interpolate({ inputRange: [0, 0.1, 1], outputRange: [0, 1, 1] }),
        transform: [
          { translateY: slam.interpolate({ inputRange: [0, 1], outputRange: [-360, 0] }) },
          { translateY: float.interpolate({ inputRange: [0, 0.5, 1], outputRange: [0, -6, 0] }) },
          { scaleY: squash.interpolate({ inputRange: [0, 1], outputRange: [1, 0.9] }) },
          { scaleX: squash.interpolate({ inputRange: [0, 1], outputRange: [1, 1.06] }) },
        ] }]}>
        <View style={{ boxShadow: '0px 18px 26px rgba(0,0,0,0.16)', borderRadius: 12 } as ViewStyle}>
          <Product h={ph} faded={outcome === 'lost'} />
        </View>
      </Animated.View>
      <Puffs cx={cx} cy={TOPY + 4} start={1590} spread={130} />
      <Sparkles outcome={outcome} cx={cx} cy={200} r={180} from={1700} />
    </View>
  );
}

function useTicker(from: number, to: number, delay: number) {
  const [n, setN] = useState(from);
  useEffect(() => {
    if (from === to) return;
    let cur = from; let iv: ReturnType<typeof setInterval> | undefined;
    const k = setTimeout(() => { iv = setInterval(() => { cur += cur > to ? -1 : 1; setN(cur); if (cur === to && iv) clearInterval(iv); }, 140); }, delay);
    return () => { clearTimeout(k); if (iv) clearInterval(iv); };
  }, [from, to, delay]);
  return n;
}

// ───────────────────────── C · Collector card (builds on iteration 02) ─────────────────────────
// foil card flips in with depth → 3D object pops onto its corner → confetti / motes → idle tilt + foil sheen
function CardHero({ outcome }: { outcome: Outcome }) {
  const t = TONE[outcome];
  const cx = W / 2, cy = 222;
  const CW = 236, CH = 330;
  const flip = useTimeline(80, 900, Easing.out(Easing.back(1.15)));
  const obj = usePop(720, 4, 110);
  const float = useLoop(3800, 1000, Easing.inOut(Easing.sin));
  const sheen = useLoop(3200, 1200, Easing.inOut(Easing.quad));
  const hourFlip = useLoop(2800, 1500, Easing.inOut(Easing.cubic));
  const icon = outcome === 'won' ? eventAssets.trophy : outcome === 'line' ? eventAssets.hourglass : eventAssets.stopwatch;
  const ph = 250;
  return (
    <View style={StyleSheet.absoluteFill}>
      {outcome === 'line' && <View style={[styles.abs, { left: 0, top: 0, width: W, height: HERO_H }]}><Motes w={W} h={HERO_H} /></View>}
      <Animated.View style={[styles.abs, { left: cx - CW / 2, top: cy - CH / 2,
        opacity: flip.interpolate({ inputRange: [0, 0.15, 1], outputRange: [0, 1, 1] }),
        transform: [
          { perspective: 1000 },
          { translateY: float.interpolate({ inputRange: [0, 0.5, 1], outputRange: [0, -8, 0] }) },
          { rotateY: flip.interpolate({ inputRange: [0, 1], outputRange: ['-100deg', '0deg'] }) },
          { rotateZ: float.interpolate({ inputRange: [0, 0.5, 1], outputRange: ['-4deg', '-2deg', '-4deg'] }) },
          { scale: flip.interpolate({ inputRange: [0, 1], outputRange: [0.55, 1] }) },
        ] }]}>
        <View style={[styles.card, { width: CW, height: CH, boxShadow: `0px 30px 50px rgba(120,90,0,${outcome === 'lost' ? 0.12 : 0.26}), 0px 6px 14px rgba(0,0,0,0.08)` } as ViewStyle]}>
          {/* foil frame */}
          <LinearGradient colors={[t.hi, t.mid, t.lo, t.hi, t.mid]} locations={[0, 0.3, 0.55, 0.8, 1]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
          <View style={[StyleSheet.absoluteFill, { borderRadius: 26, boxShadow: 'inset 0px 2px 2px rgba(255,255,255,0.85), inset 0px -4px 8px rgba(0,0,0,0.16)' } as ViewStyle]} />
          {/* window */}
          <View style={styles.window}>
            <LinearGradient colors={['#FFFFFF', outcome === 'lost' ? '#F2F2F2' : '#FFF6CC']} start={{ x: 0.5, y: 0 }} end={{ x: 0.5, y: 1 }} style={StyleSheet.absoluteFill} />
            <View style={{ position: 'absolute', left: (CW - 24 - ph * RATIO) / 2, top: 14 }}><Product h={ph} faded={outcome === 'lost'} /></View>
            <View pointerEvents="none" style={[StyleSheet.absoluteFill, { borderRadius: 18, boxShadow: 'inset 0px 3px 8px rgba(120,90,0,0.2)' } as ViewStyle]} />
          </View>
          <Animated.View pointerEvents="none" style={{ position: 'absolute', top: -80, left: 0, width: 80, height: CH + 160,
            transform: [{ translateX: sheen.interpolate({ inputRange: [0, 0.6, 1], outputRange: [-140, CW + 80, CW + 80] }) }, { rotate: '20deg' }] }}>
            <LinearGradient colors={['rgba(255,255,255,0)', 'rgba(255,255,255,0.65)', 'rgba(255,255,255,0)']} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={StyleSheet.absoluteFill} />
          </Animated.View>
        </View>
        <View style={{ position: 'absolute', left: -18, top: -16 }}><RankCoin outcome={outcome} size={58} /></View>
      </Animated.View>
      <Animated.View style={[styles.abs, { left: cx + CW / 2 - 70, top: cy + CH / 2 - 100, width: 116, height: 116,
        transform: [{ scale: obj }, { rotate: obj.interpolate({ inputRange: [0, 1], outputRange: ['-40deg', '6deg'] }) }] }]}>
        <Animated.Image source={icon} resizeMode="contain" style={{ width: '100%', height: '100%',
          transform: outcome === 'line' ? [{ rotate: hourFlip.interpolate({ inputRange: [0, 0.7, 0.85, 1], outputRange: ['0deg', '0deg', '180deg', '180deg'] }) }] : [] }} />
      </Animated.View>
      {outcome === 'won' && <Confetti cx={cx} cy={cy - 30} count={40} delay={760} />}
      {outcome === 'won' && <Confetti cx={cx} cy={cy - 30} count={18} delay={1100} power={0.7} />}
      <Sparkles outcome={outcome} cx={cx} cy={cy} r={200} from={1000} />
    </View>
  );
}

const styles = StyleSheet.create({
  abs: { position: 'absolute' },
  close: { position: 'absolute', left: 16, width: 40, height: 40, borderRadius: 20, backgroundColor: '#FFFFFF', alignItems: 'center', justifyContent: 'center',
    boxShadow: '0px 2px 8px rgba(0,0,0,0.08)' } as ViewStyle,
  title: { fontFamily: fontFamily.Bold, fontSize: 34, lineHeight: 40, letterSpacing: -1.1, color: Y.ink, textAlign: 'center' },
  sub: { color: Y.ink2, textAlign: 'center', marginTop: 8 },
  // actions
  btn: { height: 58, borderRadius: 999, backgroundColor: Y.y500, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 8, overflow: 'hidden', boxShadow: RAISED } as ViewStyle,
  link: { height: 44, alignItems: 'center', justifyContent: 'center' },
  slide: { height: 60, borderRadius: 999, backgroundColor: Y.y500, justifyContent: 'center', alignSelf: 'stretch', overflow: 'hidden', boxShadow: RAISED } as ViewStyle,
  knob: { position: 'absolute', left: 4, width: KNOB, height: KNOB, borderRadius: KNOB / 2, backgroundColor: '#FFFFFF', alignItems: 'center', justifyContent: 'center', zIndex: 2,
    boxShadow: '0px 2px 6px rgba(120,90,0,0.18)' } as ViewStyle,
  slideLabel: { position: 'absolute', left: KNOB + 8, right: 52, top: 0, bottom: 0, alignItems: 'center', justifyContent: 'center' },
  chevrons: { position: 'absolute', right: 18, top: 0, bottom: 0, flexDirection: 'row', alignItems: 'center', gap: -6 },
  clock: { flexDirection: 'row', alignItems: 'center', gap: 6, height: 36, paddingLeft: 8, paddingRight: 14, borderRadius: 18, backgroundColor: '#FFFFFF',
    boxShadow: '0px 2px 8px rgba(0,0,0,0.08), inset 0px -2px 4px rgba(0,0,0,0.04)' } as ViewStyle,
  // medallion
  medal: { width: MED, height: MED, borderRadius: MED / 2, overflow: 'hidden', alignItems: 'center', justifyContent: 'center' },
  face: { width: FACE, height: FACE, borderRadius: FACE / 2, overflow: 'hidden' },
  // pedestal
  pedTop: { position: 'absolute', top: 0, height: 52, borderRadius: 999, overflow: 'hidden', alignItems: 'center', justifyContent: 'center' },
  contact: { width: 160, height: 16, borderRadius: 999, backgroundColor: 'rgba(90,60,0,0.2)', marginTop: -4 },
  plinthText: { position: 'absolute', left: 0, right: 0, top: 26, bottom: 10, alignItems: 'center', justifyContent: 'center', flexDirection: 'row', gap: 6 },
  plinthRank: { fontFamily: fontFamilyExtraBold, fontSize: 26, color: Y.ink, letterSpacing: -0.6 },
  // card
  card: { borderRadius: 26, overflow: 'hidden', padding: 12 },
  window: { flex: 1, borderRadius: 18, overflow: 'hidden' },
});
