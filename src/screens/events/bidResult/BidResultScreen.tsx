// Freebie Friday · end of bid. One composition (arch + home "Drops of this week" card + copy + CTA),
// four entrance motions × three outcomes. State colours follow the bid-flow nav states:
// green = won, yellow = next in line, red = lost. Figma: Events page, "End of bid · Pop / Flip / Ribbon / Holo".
import React, { useEffect, useState } from 'react';
import { Animated, Easing, Image, Pressable, StyleSheet, View, type ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Svg, { Circle, Defs, Ellipse, LinearGradient as SvgGradient, Path, Rect, Stop } from 'react-native-svg';
import { Text } from '../../../components';
import { Icon, type IconName } from '../../../icons/Icon';
import { ScreenFrame } from '../../../app/chrome';
import { fontFamily, fontFamilyExtraBold } from '../../../theme';
import { useNav } from '../../../app/nav';
import { eventAssets } from '../assets';
import { SimilarRail, SlideToPay } from './finalParts';
import { Confetti, Glow, Motes, ND, Rays, Sparkle, Y, useLoop, usePop, useTimeline } from './fx';

export type Outcome = 'won' | 'line' | 'lost';
export type Direction = 'pop' | 'flip' | 'ribbon' | 'holo' | 'pack' | 'spotlight' | 'reel' | 'stamp' | 'gilded' | 'medal' | 'halo' | 'podium' | 'final';

const W = 402;
const CX = 201;
const CY = 262;
const CW = 194; // drop card at 0.92 of the home card (211 × 298)
const CH = 274;

type Pal = { deep: string; mid: string; soft: string; eyeTx: string; bg: readonly [string, string, string]; pillBg: string; pillTx: string; icon: IconName; pill: string; eye: string; rb: string };
const PAL: Record<Outcome, Pal> = {
  won: { deep: '#07A866', mid: Y.g500, soft: '#DDF8EC', eyeTx: '#07A866', bg: ['#C6F3DE', '#EAFBF3', '#FBFEFC'], pillBg: Y.g500, pillTx: '#FFFFFF',
    icon: 'trophy', pill: 'Won at ₹836', eye: 'YOU WON', rb: 'WINNER' },
  line: { deep: '#C99700', mid: Y.y500, soft: '#FFF4C2', eyeTx: '#8A6A00', bg: ['#FFE690', '#FFF6D2', '#FFFDF6'], pillBg: Y.y500, pillTx: Y.ink,
    icon: 'clock', pill: '#2 in line', eye: '#2 IN LINE', rb: 'NEXT IN LINE' },
  lost: { deep: '#E0381F', mid: Y.r500, soft: '#FFE3DE', eyeTx: '#E0381F', bg: ['#FFCFC6', '#FFEEEA', '#FFFBFA'], pillBg: '#FFFFFF', pillTx: Y.ink,
    icon: 'gavel', pill: '#7 of 93', eye: '#7 OF 93', rb: 'NEXT TIME' },
};

type Run = [string, boolean];
const COPY: Record<Outcome, { title: string; sub: Run[]; chip: [IconName, string]; cta: string; link: string }> = {
  won: { title: 'You bagged it!', sub: [['You outbid ', false], ['92 collectors', true], [' for the Hot Wheels Datsun 240Z.', false]],
    chip: ['clock', 'Pay ₹836 within'], cta: 'Pay ₹836', link: 'View order' },
  line: { title: 'So close!', sub: [['You’re ', false], ['next in line', true], [' if the winner doesn’t pay within 24 hours.', false]],
    chip: ['bell', 'We’ll ping you the second it’s yours'], cta: 'Got it', link: 'Go Home' },
  lost: { title: 'Not this time', sub: [['The Datsun 240Z went for ', false], ['₹1,240', true], ['. You finished #7 of 93.', false]],
    chip: ['clock', 'Next Freebie Friday in 6 days'], cta: 'Set a reminder', link: 'Go Home' },
};

/** Final flow (Dev handoff "End of bid · Final"): golden win, quiet neutral next-in-line, red loss with similar listings. */
const FINAL_BG: Record<Outcome, readonly [string, string, string]> = {
  won: ['#FFE280', '#FFF4CC', '#FFFDF5'], line: ['#EAE7E1', '#F4F2EE', '#FCFBF9'], lost: PAL.lost.bg,
};
const FINAL_COPY: Partial<Record<Outcome, Partial<(typeof COPY)[Outcome]>>> = {
  lost: { sub: [['The Datsun 240Z went for ', false], ['₹1,240', true], ['. Next Freebie Friday drops in 6 days.', false]], cta: 'Shop similar', link: 'Set a reminder' },
};

/** When the copy starts, per motion (ms). */
const TEXT_AT: Record<Direction, number> = { pop: 1050, flip: 1450, ribbon: 1350, holo: 1150, pack: 1750, spotlight: 1450, reel: 1900, stamp: 1500,
  gilded: 1150, medal: 1500, halo: 1150, podium: 1350, final: 1150 };

export function BidResultScreen({ direction = 'pop', outcome = 'won' }: { direction?: Direction; outcome?: Outcome }) {
  const [run, setRun] = useState(0);
  return (
    <ScreenFrame statusBar="Dark" background="bgPrimary">
      <Body key={run} direction={direction} outcome={outcome} onReplay={() => setRun((r) => r + 1)} />
    </ScreenFrame>
  );
}

function Body({ direction, outcome, onReplay }: { direction: Direction; outcome: Outcome; onReplay: () => void }) {
  const p = PAL[outcome];
  const final = direction === 'final';
  return (
    <View style={{ flex: 1 }}>
      <LinearGradient colors={final ? FINAL_BG[outcome] : p.bg} locations={[0, 0.55, 1]} start={{ x: 0.1, y: 0 }} end={{ x: 0.8, y: 1 }} style={StyleSheet.absoluteFill} />
      <Pressable onPress={onReplay} style={[styles.abs, { left: 0, top: 0, width: W, height: 440 }]}>
        {direction === 'pop' && <PopHero outcome={outcome} />}
        {direction === 'flip' && <FlipHero outcome={outcome} />}
        {direction === 'ribbon' && <RibbonHero outcome={outcome} />}
        {direction === 'holo' && <HoloHero outcome={outcome} />}
        {direction === 'pack' && <PackHero outcome={outcome} />}
        {direction === 'spotlight' && <SpotlightHero outcome={outcome} />}
        {direction === 'reel' && <ReelHero outcome={outcome} />}
        {direction === 'stamp' && <StampHero outcome={outcome} />}
        {direction === 'gilded' && <GildedHero outcome={outcome} />}
        {direction === 'medal' && <MedalHero outcome={outcome} />}
        {direction === 'halo' && <HaloHero outcome={outcome} />}
        {direction === 'podium' && <PodiumHero outcome={outcome} />}
        {final && <HaloHero outcome={outcome} final />}
      </Pressable>
      <Copy outcome={outcome} at={TEXT_AT[direction]} final={final}
        metal={final ? (outcome === 'won' ? GOLD : undefined) : GOLD_SET.includes(direction) ? metalFor(outcome) : undefined} />
    </View>
  );
}

// ───────────────────────── copy ─────────────────────────
function Copy({ outcome, at, metal, final }: { outcome: Outcome; at: number; metal?: Metal; final?: boolean }) {
  const p = PAL[outcome];
  const c = { ...COPY[outcome], ...(final ? FINAL_COPY[outcome] : undefined) };
  const rail = final && outcome === 'lost';
  const nav = useNav();
  const slide = final && outcome === 'won';
  const eye = usePop(at, 6, 140);
  const eyeSheen = useTimeline(at + 420, 900, Easing.inOut(Easing.cubic));
  return (
    <>
      <View pointerEvents="box-none" style={[styles.abs, { left: 0, right: 0, top: 452, alignItems: 'center' }]}>
        <Animated.View style={{ flexDirection: 'row', alignItems: 'center', gap: 6, opacity: eye.interpolate({ inputRange: [0, 0.5], outputRange: [0, 1], extrapolate: 'clamp' }),
          transform: [{ scale: eye.interpolate({ inputRange: [0, 1], outputRange: [0.6, 1] }) }] }}>
          {metal && <Laurel m={metal} />}
          {metal ? (
            <View style={[styles.eyebrow, styles.eyeGold, { borderColor: metal.lo + '99', boxShadow: `0px 2px 6px ${metal.lo}40, inset 0px 1px 1px rgba(255,255,255,0.7)` } as ViewStyle]}>
              <LinearGradient colors={metal.g} locations={GLOC} start={{ x: 0, y: 0 }} end={{ x: 1, y: 0 }} style={StyleSheet.absoluteFill} />
              <Sheen t={eyeSheen} w={110} h={30} />
              <Text style={[styles.eyebrowTx, { color: metal.ink }]}>{p.eye}</Text>
            </View>
          ) : (
            <View style={[styles.eyebrow, { backgroundColor: p.soft, borderColor: p.mid + '73' }]}>
              <Text style={[styles.eyebrowTx, { color: p.eyeTx }]}>{p.eye}</Text>
            </View>
          )}
          {metal && <View style={{ transform: [{ scaleX: -1 }] }}><Laurel m={metal} /></View>}
        </Animated.View>
        <View style={styles.titleRow}>
          {c.title.split(' ').map((w, i, a) => <Word key={i} word={i < a.length - 1 ? w + ' ' : w} delay={at + 120 + i * 90} />)}
        </View>
        <Rise delay={at + 380}>
          <Text variant="bodyLarge" style={styles.sub}>
            {c.sub.map(([s, b], i) => <Text key={i} variant={b ? 'bodyLargeStrong' : 'bodyLarge'} style={{ color: b ? Y.ink : Y.ink2 }}>{s}</Text>)}
          </Text>
        </Rise>
        {!rail && <Rise delay={at + 520} style={{ marginTop: 18 }}>
          <View style={styles.chip}>
            <Icon name={c.chip[0]} size={16} color={slide ? GOLD.lo : p.eyeTx} />
            <Text variant="bodySmallStrong" style={{ color: Y.ink }}>{c.chip[1]}{outcome === 'won' ? <Countdown /> : null}</Text>
          </View>
        </Rise>}
      </View>
      {rail && <Rise delay={at + 560} style={[styles.abs, { left: 0, right: 0, top: 604 }]}><SimilarRail /></Rise>}
      <Rise delay={at + 680} dy={30} style={[styles.abs, { left: 20, right: 20, top: 744 }]}>
        {slide ? <SlideToPay label="Slide to pay ₹836" /> : (
          <Pressable onPress={rail ? () => nav.go('similar-listings') : undefined} style={({ pressed }) => [styles.btn, pressed && { transform: [{ scale: 0.98 }] }]}>
            <LinearGradient colors={GLOSS} locations={[0, 0.6]} style={[StyleSheet.absoluteFill, { borderRadius: 999 }]} />
            <Text variant="labelButton" style={{ color: Y.ink }}>{c.cta}</Text>
          </Pressable>
        )}
        <Pressable style={styles.link}><Text variant="labelButton" style={{ color: Y.ink }}>{c.link}</Text></Pressable>
      </Rise>
    </>
  );
}

/** Title word: drops in from below with a slight overshoot. */
function Word({ word, delay }: { word: string; delay: number }) {
  const t = usePop(delay, 7, 120);
  return (
    <Animated.Text style={[styles.title, { opacity: t.interpolate({ inputRange: [0, 0.6], outputRange: [0, 1], extrapolate: 'clamp' }),
      transform: [{ translateY: t.interpolate({ inputRange: [0, 1], outputRange: [26, 0] }) }, { scale: t.interpolate({ inputRange: [0, 1], outputRange: [0.85, 1] }) }] }]}>
      {word}
    </Animated.Text>
  );
}

function Rise({ delay, children, style, dy = 16 }: { delay: number; children: React.ReactNode; style?: ViewStyle | ViewStyle[]; dy?: number }) {
  const t = useTimeline(delay, 560);
  return (
    <Animated.View style={[style as ViewStyle, { opacity: t, transform: [{ translateY: t.interpolate({ inputRange: [0, 1], outputRange: [dy, 0] }) }] }]}>
      {children}
    </Animated.View>
  );
}

function Countdown() {
  const [s, setS] = useState(24 * 3600 - 19);
  useEffect(() => { const id = setInterval(() => setS((v) => v - 1), 1000); return () => clearInterval(id); }, []);
  const hh = String(Math.floor(s / 3600)).padStart(2, '0');
  const mm = String(Math.floor((s % 3600) / 60)).padStart(2, '0');
  const ss = String(s % 60).padStart(2, '0');
  return <Text variant="bodySmallStrong" style={{ color: Y.ink, fontVariant: ['tabular-nums'] }}>{` ${hh}:${mm}:${ss}`}</Text>;
}

// ───────────────────────── card pieces ─────────────────────────
/** The home "Drops of this week" card, ended state. */
function DropCard({ outcome, sheen, foil, rim, goldPill }: { outcome: Outcome; sheen?: Animated.Value; foil?: Animated.Value; rim?: boolean; goldPill?: boolean }) {
  const p = PAL[outcome];
  return (
    <View style={[styles.card, rim && styles.cardRim]}>
      <Image source={eventAssets.dropPhoto} style={styles.photo} resizeMode="cover" />
      <LinearGradient colors={['rgba(26,26,26,0.35)', 'rgba(26,26,26,0)', 'rgba(26,26,26,0)', 'rgba(26,26,26,0.94)']} locations={[0, 0.22, 0.42, 0.8]} style={StyleSheet.absoluteFill} />
      {foil && <Foil t={foil} />}
      <View style={styles.cardTop}>
        <View style={styles.darkChip}>
          <Icon name="clock" size={9} color="#FFFFFF" />
          <Text style={styles.chipTx}>Ended 8:15 PM</Text>
        </View>
        <View style={styles.darkDot}><Icon name="share" size={12} color="#FFFFFF" /></View>
      </View>
      <View style={styles.cardBottom}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 4 }}>
          <Icon name="sparkle" size={9} color="#FFFFFF" />
          <Text style={styles.chipTx}>Freebie Friday</Text>
        </View>
        <Text style={styles.cardTitle}>Hot Wheels Datsun 240Z</Text>
        <Text style={styles.cardMeta}>by <Text style={[styles.cardMeta, { fontFamily: fontFamily.Bold }]}>rahul.diecast</Text> · 93 bids</Text>
        <View style={[styles.cardPill, { backgroundColor: goldPill ? GOLD.mid : p.pillBg }, goldPill && styles.goldPill]}>
          {goldPill && <LinearGradient colors={GOLD.g} locations={GLOC} start={{ x: 0, y: 0 }} end={{ x: 1, y: 0 }} style={StyleSheet.absoluteFill} />}
          <View style={{ zIndex: 1 }}><Icon name={p.icon} size={13} color={goldPill ? '#402A00' : p.pillTx} /></View>
          <Text style={[styles.cardPillTx, { color: goldPill ? '#402A00' : p.pillTx, zIndex: 1 }]}>{p.pill}</Text>
        </View>
      </View>
      {sheen && <Sheen t={sheen} />}
    </View>
  );
}

/** Diagonal light band that sweeps across the card once per 0→1. */
function Sheen({ t, w = CW, h = CH, strength = 0.55 }: { t: Animated.Value; w?: number; h?: number; strength?: number }) {
  const tx = t.interpolate({ inputRange: [0, 1], outputRange: [-150, w + 90] });
  const bw = Math.min(80, w * 0.45);
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', top: -h * 0.4, left: 0, width: bw, height: h * 1.8, transform: [{ translateX: tx }, { rotate: '22deg' }] }}>
      <LinearGradient colors={['rgba(255,255,255,0)', `rgba(255,255,255,${strength})`, 'rgba(255,255,255,0)']} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={StyleSheet.absoluteFill} />
    </Animated.View>
  );
}

/** Holographic foil: a rainbow film drifting across with the tilt. */
function Foil({ t }: { t: Animated.Value }) {
  const tx = t.interpolate({ inputRange: [0, 0.5, 1], outputRange: [-CW * 0.9, 0, -CW * 0.9] });
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', top: 0, bottom: 0, left: 0, width: CW * 2.2, opacity: 0.3, transform: [{ translateX: tx }] }}>
      <LinearGradient colors={['#FF8AD8', '#8AD8FF', '#9CFFB8', '#FFF08A', '#FF9E8A', '#FF8AD8', '#8AD8FF']} start={{ x: 0, y: 0.2 }} end={{ x: 1, y: 0.8 }} style={StyleSheet.absoluteFill} />
    </Animated.View>
  );
}

/** Card back: Vingo yellow with foil stripes and the wordmark. */
function CardBack() {
  return (
    <View style={styles.back}>
      <LinearGradient colors={['#FFE760', '#FFC800']} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
      {Array.from({ length: 9 }, (_, k) => (
        <View key={k} style={{ position: 'absolute', top: -CH * 0.5, left: -60 + k * 34, width: 14, height: CH * 2, backgroundColor: 'rgba(255,255,255,0.14)', transform: [{ rotate: '35deg' }] }} />
      ))}
      <View style={styles.backInner} />
      <Image source={eventAssets.wordmark} style={{ width: 120, height: (120 * 107) / 360, tintColor: Y.ink }} resizeMode="contain" />
    </View>
  );
}

/** Absolute box centred on (x, y). */
function At({ x, y, w, h, children, style }: { x: number; y: number; w: number; h: number; children?: React.ReactNode; style?: any }) {
  return <Animated.View pointerEvents="none" style={[{ position: 'absolute', left: x - w / 2, top: y - h / 2, width: w, height: h, alignItems: 'center', justifyContent: 'center' }, style]}>{children}</Animated.View>;
}

function Arch({ outcome, t, outline }: { outcome: Outcome; t: Animated.Value; outline?: boolean }) {
  const p = PAL[outcome];
  return (
    <Animated.View style={[styles.arch, outline && styles.archLine, { opacity: t, transform: [{ translateY: t.interpolate({ inputRange: [0, 1], outputRange: [40, 0] }) }, { scaleY: t.interpolate({ inputRange: [0, 1], outputRange: [0.7, 1] }) }] }]}>
      {!outline && <LinearGradient colors={[p.soft, p.mid + '8C']} style={StyleSheet.absoluteFill} />}
    </Animated.View>
  );
}

function RaysAt({ t, spin, color = '#FFFFFF', size = 680, count = 18, opacity = 0.5, y = 240 }: { t: Animated.Value; spin: Animated.Value; color?: string; size?: number; count?: number; opacity?: number; y?: number }) {
  return <At x={CX} y={y} w={size} h={size}><Rays size={size} color={color} count={count} opacity={opacity} spin={spin} appear={t} /></At>;
}

const CONF_COLORS: Record<Outcome, readonly string[]> = {
  won: [Y.g500, '#07A866', Y.y500, '#FFFFFF', Y.ink, '#5DB3FF'],
  line: [Y.y500, '#C99700', '#FFFFFF', Y.ink, '#5DB3FF'],
  lost: [Y.r500, '#FFFFFF'],
};

// ───────────────────────── 1 · Pop (ref: level-up confetti) ─────────────────────────
function PopHero({ outcome }: { outcome: Outcome }) {
  const rays = useTimeline(80, 700);
  const spin = useLoop(30000);
  const arch = useTimeline(150, 520, Easing.out(Easing.back(1.4)));
  const b2 = usePop(320, 6, 120);
  const b1 = usePop(420, 6, 120);
  const card = usePop(540, 5, 110);
  const sheen = useTimeline(980, 900, Easing.inOut(Easing.cubic));
  const back = (v: Animated.Value, dy: number, s: number, o: number) => ({ opacity: v.interpolate({ inputRange: [0, 1], outputRange: [0, o], extrapolate: 'clamp' }),
    transform: [{ translateY: v.interpolate({ inputRange: [0, 1], outputRange: [40, dy] }) }, { scale: v.interpolate({ inputRange: [0, 1], outputRange: [0.6, s] }) }] });
  return (
    <>
      <RaysAt t={rays} spin={spin} />
      <Arch outcome={outcome} t={arch} />
      <At x={CX} y={CY} w={CW} h={CH} style={back(b2, -30, 0.85, 0.55)}><CardBack /></At>
      <At x={CX} y={CY} w={CW} h={CH} style={back(b1, -15, 0.92, 0.9)}><CardBack /></At>
      <At x={CX} y={CY + 4} w={CW} h={CH} style={[styles.shadow, { opacity: card.interpolate({ inputRange: [0, 0.4], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ scale: card.interpolate({ inputRange: [0, 1], outputRange: [0.2, 1] }) }, { rotate: card.interpolate({ inputRange: [0, 1], outputRange: ['-10deg', '0deg'] }) }] }]}>
        <DropCard outcome={outcome} sheen={sheen} />
      </At>
      {outcome !== 'lost' && <Confetti cx={CX} cy={CY - 60} count={outcome === 'won' ? 44 : 22} power={outcome === 'won' ? 1.15 : 0.8} delay={640} colors={CONF_COLORS[outcome]} />}
      {outcome === 'lost' && <><Sparkle x={96} y={150} size={14} color="#FFFFFF" delay={900} /><Sparkle x={312} y={190} size={10} color="#FFFFFF" delay={1300} /></>}
    </>
  );
}

// ───────────────────────── 2 · Flip (ref: sport-card deck) ─────────────────────────
function FlipHero({ outcome }: { outcome: Outcome }) {
  const p = PAL[outcome];
  const rays = useTimeline(100, 700);
  const spin = useLoop(36000);
  const arch = useTimeline(120, 520, Easing.out(Easing.back(1.4)));
  const enter = useTimeline(120, 620, Easing.out(Easing.cubic));
  const fan = useTimeline(640, 620, Easing.out(Easing.back(1.6)));
  const flip = useTimeline(700, 760, Easing.inOut(Easing.cubic));
  const sheen = useTimeline(1400, 900, Easing.inOut(Easing.cubic));
  const side = (dir: 1 | -1) => ({ transform: [
    { translateY: enter.interpolate({ inputRange: [0, 1], outputRange: [420, 0] }) },
    { translateX: fan.interpolate({ inputRange: [0, 1], outputRange: [0, dir * 62] }) },
    { translateY: fan.interpolate({ inputRange: [0, 1], outputRange: [0, 14] }) },
    { rotate: fan.interpolate({ inputRange: [0, 1], outputRange: ['0deg', `${dir * 14}deg`] }) },
    { scale: 0.86 }] });
  const lift = flip.interpolate({ inputRange: [0, 0.5, 1], outputRange: [1, 1.08, 1] });
  return (
    <>
      <RaysAt t={rays} spin={spin} opacity={0.35} />
      <Arch outcome={outcome} t={arch} />
      <At x={CX} y={CY} w={CW} h={CH} style={[styles.shadowSoft, side(-1)]}><CardBack /></At>
      <At x={CX} y={CY} w={CW} h={CH} style={[styles.shadowSoft, side(1)]}><CardBack /></At>
      <At x={CX} y={CY} w={CW} h={CH} style={{ transform: [{ translateY: enter.interpolate({ inputRange: [0, 1], outputRange: [420, 0] }) }, { scale: lift },
        { rotate: flip.interpolate({ inputRange: [0, 1], outputRange: ['4deg', '-3deg'] }) }] }}>
        <Animated.View style={[styles.face, styles.shadow, { transform: [{ perspective: 900 }, { rotateY: flip.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '180deg'] }) }] }]}>
          <CardBack />
        </Animated.View>
        <Animated.View style={[styles.face, styles.shadow, { transform: [{ perspective: 900 }, { rotateY: flip.interpolate({ inputRange: [0, 1], outputRange: ['-180deg', '0deg'] }) }] }]}>
          <DropCard outcome={outcome} sheen={sheen} />
        </Animated.View>
      </At>
      <Sparkle x={74} y={128} size={22} color={Y.ink} delay={1300} period={2000} />
      <Sparkle x={334} y={150} size={12} color={p.deep} delay={1500} />
      <Sparkle x={342} y={354} size={16} color={Y.ink} delay={1700} period={2200} />
      <Sparkle x={64} y={372} size={10} color={p.deep} delay={1900} />
    </>
  );
}

// ───────────────────────── 3 · Ribbon (ref: badge build-up) ─────────────────────────
function RibbonHero({ outcome }: { outcome: Outcome }) {
  const p = PAL[outcome];
  const rays = useTimeline(60, 800);
  const spin = useLoop(22000);
  const flash = useTimeline(380, 700, Easing.out(Easing.quad));
  const card = usePop(300, 6, 90);
  const white = useTimeline(560, 520, Easing.in(Easing.quad));
  const band = usePop(1000, 6, 140);
  const tails = useTimeline(1180, 360, Easing.out(Easing.back(2)));
  const sheen = useTimeline(1250, 900, Easing.inOut(Easing.cubic));
  const tc = outcome === 'line' ? Y.ink : '#FFFFFF';
  return (
    <>
      <RaysAt t={rays} spin={spin} color={p.mid} size={760} count={22} opacity={outcome === 'line' ? 0.35 : 0.24} y={250} />
      <At x={CX} y={CY - 10} w={360} h={360} style={{ opacity: rays }}><Glow size={360} color="#FFFFFF" opacity={0.95} /></At>
      <At x={CX} y={CY - 6} w={CW} h={CH} style={[styles.shadow, { boxShadow: `0px 16px 30px ${p.deep}4D`, opacity: card.interpolate({ inputRange: [0, 0.3], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ scale: card.interpolate({ inputRange: [0, 1], outputRange: [0.5, 1] }) }] }]}>
        <DropCard outcome={outcome} sheen={sheen} />
        <Animated.View pointerEvents="none" style={[StyleSheet.absoluteFill, { borderRadius: 22, backgroundColor: '#FFFFFF', opacity: white.interpolate({ inputRange: [0, 1], outputRange: [1, 0] }) }]} />
      </At>
      <At x={CX} y={CY - 6} w={120} h={120} style={{ opacity: flash.interpolate({ inputRange: [0, 0.15, 1], outputRange: [0, 0.9, 0] }), transform: [{ scale: flash.interpolate({ inputRange: [0, 1], outputRange: [0.2, 4] }) }] }}>
        <View style={{ width: 120, height: 120, borderRadius: 60, backgroundColor: '#FFFFFF' }} />
      </At>
      <At x={CX} y={CY + 131} w={290} h={44}>
        {([-1, 1] as const).map((d) => (
          <Animated.View key={d} style={{ position: 'absolute', top: 10, left: d < 0 ? 0 : undefined, right: d > 0 ? 0 : undefined, opacity: tails,
            transform: [{ translateX: tails.interpolate({ inputRange: [0, 1], outputRange: [-d * 30, 0] }) }] }}>
            <Svg width={46} height={34} viewBox="0 0 46 34"><Path d={d < 0 ? 'M0 0 H46 V34 H0 L10 17 Z' : 'M0 0 H46 L36 17 L46 34 H0 Z'} fill={p.deep} /></Svg>
          </Animated.View>
        ))}
        <Animated.View style={[styles.band, { transform: [{ scaleX: band }] }]}>
          <LinearGradient colors={[p.soft, p.mid, p.deep]} locations={[0, 0.35, 1]} start={{ x: 0, y: 0 }} end={{ x: 0, y: 1 }} style={StyleSheet.absoluteFill} />
          <Animated.Text style={[styles.bandTx, { color: tc, opacity: tails }]}>{p.rb}</Animated.Text>
        </Animated.View>
      </At>
      {([[70, 140, 20, '#FFFFFF'], [336, 120, 14, '#FFFFFF'], [350, 300, 22, '#FFFFFF'], [56, 320, 12, p.deep], [300, 70, 10, p.deep], [110, 78, 8, '#FFFFFF']] as const).map(([x, y, s, c], i) => (
        <Sparkle key={i} x={x} y={y} size={s} color={c} delay={900 + i * 240} period={1800 + (i % 3) * 300} />
      ))}
    </>
  );
}

// ───────────────────────── 4 · Holo (ref: golden ticket tilt) ─────────────────────────
function HoloHero({ outcome }: { outcome: Outcome }) {
  const p = PAL[outcome];
  const lines = useTimeline(60, 900);
  const spin = useLoop(90000);
  const arch = useTimeline(200, 700);
  const enter = useTimeline(140, 1150, Easing.out(Easing.cubic));
  const sway = useLoop(4200, 1290, Easing.inOut(Easing.sin));
  const ry = Animated.add(enter.interpolate({ inputRange: [0, 1], outputRange: [-34, 0] }), sway.interpolate({ inputRange: [0, 0.5, 1], outputRange: [-8, 8, -8] }));
  const rx = Animated.add(enter.interpolate({ inputRange: [0, 1], outputRange: [38, 0] }), sway.interpolate({ inputRange: [0, 0.5, 1], outputRange: [6, -4, 6] }));
  return (
    <>
      <RaysAt t={lines} spin={spin} color={p.deep} size={1000} count={72} opacity={0.12} y={250} />
      <Arch outcome={outcome} t={arch} outline />
      <At x={CX} y={CY + 168} w={180} h={22} style={{ opacity: enter, transform: [{ scaleX: sway.interpolate({ inputRange: [0, 0.5, 1], outputRange: [1, 0.86, 1] }) }] }}>
        <View style={styles.floor} />
      </At>
      <At x={CX} y={CY + 6} w={CW} h={CH} style={{ opacity: enter.interpolate({ inputRange: [0, 0.3], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ perspective: 800 }, { translateY: enter.interpolate({ inputRange: [0, 1], outputRange: [70, 0] }) },
          { rotateX: rx.interpolate({ inputRange: [-90, 90], outputRange: ['-90deg', '90deg'] }) }, { rotateY: ry.interpolate({ inputRange: [-90, 90], outputRange: ['-90deg', '90deg'] }) },
          { rotate: '-4deg' }, { scale: enter.interpolate({ inputRange: [0, 1], outputRange: [0.85, 1] }) }] }}>
        <View style={[styles.shadow, { boxShadow: '0px 24px 40px rgba(26,26,26,0.3)' }]}>
          <DropCard outcome={outcome} sheen={sway} foil={sway} />
        </View>
      </At>
      {([[86, 138, 16], [322, 184, 22], [330, 120, 8], [76, 330, 10]] as const).map(([x, y, s], i) => (
        <Sparkle key={i} x={x} y={y} size={s} color="#FFFFFF" delay={1000 + i * 350} period={2000} />
      ))}
    </>
  );
}

// ───────────────────────── 5 · Pack (foil pack rip) ─────────────────────────
const PACK_W = 236;
const PACK_H = 150;
const PACK_PATH = (() => {
  let d = 'M0 8';
  const n = Math.floor(PACK_W / 12);
  for (let i = 1; i <= n; i++) d += ` L${((i * PACK_W) / n).toFixed(1)} ${i % 2 ? ((i * 7) % 5) + 1 : ((i * 5) % 7) + 6}`;
  d += ` L${PACK_W} ${PACK_H - 6}`;
  const m = Math.floor(PACK_W / 8);
  for (let i = m; i >= 0; i--) d += ` L${((i * PACK_W) / m).toFixed(1)} ${i % 2 ? PACK_H : PACK_H - 6}`;
  return d + ' Z';
})();
const STRIP_PATH = (() => {
  let d = 'M0 6';
  for (let i = 1; i <= 10; i++) d += ` L${i * 12} ${i % 2 ? 0 : 6}`;
  d += ' L120 18';
  for (let i = 10; i >= 0; i--) d += ` L${i * 12} ${i % 2 ? 14 : 20}`;
  return d + ' Z';
})();
const FOIL = ['#FFE45C', '#FFF6B8', '#FFD21F', '#FFC400', '#FFF0A0', '#FFCF1A'];
function FoilFill({ id }: { id: string }) {
  return (
    <Defs>
      <SvgGradient id={id} x1="0" y1="0" x2="1" y2="0">
        {FOIL.map((c, i) => <Stop key={i} offset={i / (FOIL.length - 1)} stopColor={c} />)}
      </SvgGradient>
    </Defs>
  );
}

function PackHero({ outcome }: { outcome: Outcome }) {
  const rays = useTimeline(80, 700);
  const spin = useLoop(30000);
  const arch = useTimeline(120, 520, Easing.out(Easing.back(1.4)));
  const drop = usePop(200, 6, 110);
  const shake = useTimeline(760, 520, Easing.linear);
  const tear = useTimeline(1240, 560, Easing.out(Easing.cubic));
  const rise = useTimeline(1340, 760, Easing.out(Easing.back(1.3)));
  const sheen = useTimeline(1950, 900, Easing.inOut(Easing.cubic));
  const packTop = 288;
  return (
    <>
      <RaysAt t={rays} spin={spin} opacity={0.45} y={230} />
      <Arch outcome={outcome} t={arch} />
      {/* card rises out of the pack; clipped at the pack's lower edge */}
      <View pointerEvents="none" style={[styles.abs, { left: 0, top: 0, width: W, height: packTop + PACK_H - 20, overflow: 'hidden' }]}>
        <At x={CX} y={212} w={CW} h={CH} style={{ opacity: rise.interpolate({ inputRange: [0, 0.05], outputRange: [0, 1], extrapolate: 'clamp' }),
          transform: [{ translateY: rise.interpolate({ inputRange: [0, 1], outputRange: [200, 0] }) }, { rotate: rise.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '-4deg'] }) }, { scale: 0.86 }] }}>
          <View style={styles.shadow}><DropCard outcome={outcome} sheen={sheen} /></View>
        </At>
      </View>
      <At x={CX} y={packTop + PACK_H / 2} w={PACK_W} h={PACK_H} style={{ opacity: drop.interpolate({ inputRange: [0, 0.3], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ translateY: drop.interpolate({ inputRange: [0, 1], outputRange: [-420, 0] }) },
          { rotate: shake.interpolate({ inputRange: [0, 0.15, 0.3, 0.45, 0.6, 0.75, 1], outputRange: ['0deg', '-5deg', '5deg', '-4deg', '4deg', '-2deg', '0deg'] }) }] }}>
        <View style={styles.pack}>
          <Svg width={PACK_W} height={PACK_H} style={StyleSheet.absoluteFill}>
            <FoilFill id="packfoil" />
            <Path d={PACK_PATH} fill="url(#packfoil)" />
          </Svg>
          <View style={styles.crimp}>{Array.from({ length: 47 }, (_, i) => <View key={i} style={{ width: 2, height: 18, marginRight: 3, backgroundColor: i % 2 ? 'rgba(255,255,255,0.28)' : 'rgba(201,151,0,0.28)' }} />)}</View>
          <Image source={eventAssets.wordmark} style={{ width: 106, height: (106 * 107) / 360, tintColor: Y.ink, marginTop: 50 }} resizeMode="contain" />
          <Text style={styles.packTx}>FREEBIE FRIDAY</Text>
        </View>
        <Animated.View style={{ position: 'absolute', left: (PACK_W - 120) / 2, top: -6,
          transform: [{ translateX: tear.interpolate({ inputRange: [0, 1], outputRange: [0, 82] }) }, { translateY: tear.interpolate({ inputRange: [0, 1], outputRange: [0, -22] }) },
            { rotate: tear.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '24deg'] }) }] }}>
          <Svg width={120} height={20}><FoilFill id="stripfoil" /><Path d={STRIP_PATH} fill="url(#stripfoil)" /></Svg>
        </Animated.View>
      </At>
      {outcome !== 'lost' && <Confetti cx={CX} cy={250} count={outcome === 'won' ? 36 : 18} power={outcome === 'won' ? 1.1 : 0.75} delay={1420} colors={CONF_COLORS[outcome]} />}
    </>
  );
}

// ───────────────────────── 6 · Spotlight (stage beams) ─────────────────────────
function Beam({ side, t, sway }: { side: 1 | -1; t: Animated.Value; sway: Animated.Value }) {
  const id = side < 0 ? 'beamL' : 'beamR';
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', top: -20, left: side < 0 ? -10 : W + 10 - 250, width: 250, height: 440,
      opacity: t.interpolate({ inputRange: [0, 0.3, 0.45, 0.6, 1], outputRange: [0, 1, 0.35, 1, 1] }), transformOrigin: side < 0 ? 'top left' : 'top right',
      transform: [{ rotate: sway.interpolate({ inputRange: [0, 0.5, 1], outputRange: ['-2deg', '2deg', '-2deg'] }) }], filter: 'blur(8px)' } as any}>
      <Svg width={250} height={440}>
        <Defs>
          <SvgGradient id={id} x1="0" y1="0" x2="0" y2="1">
            <Stop offset="0" stopColor="#FFFFFF" stopOpacity={1} />
            <Stop offset="0.65" stopColor="#FFFFFF" stopOpacity={0.45} />
            <Stop offset="1" stopColor="#FFFFFF" stopOpacity={0} />
          </SvgGradient>
        </Defs>
        <Path d={side < 0 ? 'M0 0 L70 0 L250 440 L90 440 Z' : 'M250 0 L180 0 L0 440 L160 440 Z'} fill={`url(#${id})`} />
      </Svg>
    </Animated.View>
  );
}

function SpotlightHero({ outcome }: { outcome: Outcome }) {
  const p = PAL[outcome];
  const lights = useTimeline(700, 900, Easing.out(Easing.quad));
  const left = useTimeline(220, 520, Easing.linear);
  const right = useTimeline(480, 520, Easing.linear);
  const sway = useLoop(5200, 1000, Easing.inOut(Easing.sin));
  const floor = useTimeline(760, 700);
  const card = useTimeline(820, 900, Easing.out(Easing.back(1.2)));
  const float = useLoop(3600, 1800, Easing.inOut(Easing.sin));
  const sheen = useTimeline(1500, 900, Easing.inOut(Easing.cubic));
  return (
    <>
      <LinearGradient pointerEvents="none" colors={[p.deep + '57', p.deep + '14', p.deep + '00']} locations={[0, 0.75, 1]} style={[styles.abs, { left: 0, top: 0, width: W, height: 460 }]} />
      <Beam side={-1} t={left} sway={sway} />
      <Beam side={1} t={right} sway={sway} />
      <At x={CX} y={CY + 160} w={320} h={80} style={{ opacity: floor, transform: [{ scaleX: floor }] }}><Glow size={320} color="#FFFFFF" opacity={1} /></At>
      <At x={CX} y={CY - 6} w={CW} h={CH} style={[styles.shadow, { boxShadow: `0px 18px 34px ${p.deep}47`, opacity: card.interpolate({ inputRange: [0, 0.3], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ translateY: Animated.add(card.interpolate({ inputRange: [0, 1], outputRange: [130, 0] }), float.interpolate({ inputRange: [0, 0.5, 1], outputRange: [0, -5, 0] })) },
          { scale: card.interpolate({ inputRange: [0, 1], outputRange: [0.88, 1] }) }] }]}>
        <DropCard outcome={outcome} sheen={sheen} />
      </At>
      <Animated.View pointerEvents="none" style={[StyleSheet.absoluteFill, { opacity: lights.interpolate({ inputRange: [0, 1], outputRange: [1, 0] }), backgroundColor: 'rgba(26,26,26,0.45)' }]} />
      <View pointerEvents="none" style={[styles.abs, { left: 0, top: 60, width: W, height: 360 }]}><Motes w={W} h={360} color="#FFFFFF" /></View>
    </>
  );
}

// ───────────────────────── 7 · Reel (slot window) ─────────────────────────
const PITCH = CH * 0.92 + 24;
function ReelHero({ outcome }: { outcome: Outcome }) {
  const p = PAL[outcome];
  const win = useTimeline(80, 520, Easing.out(Easing.back(1.3)));
  const reel = useTimeline(260, 1500, Easing.bezier(0.2, 0.7, 0.25, 1.06));
  const land = usePop(1720, 5, 160);
  const rays = useTimeline(1700, 700);
  const spin = useLoop(30000);
  const sheen = useTimeline(1800, 900, Easing.inOut(Easing.cubic));
  const N = 7;
  const blur = reel.interpolate({ inputRange: [0, 0.15, 0.8, 1], outputRange: [0, 7, 3, 0] });
  const items = [-1, ...Array.from({ length: N }, (_, k) => k + 1)];
  return (
    <>
      <RaysAt t={rays} spin={spin} opacity={0.4} />
      <Animated.View style={[styles.reel, { opacity: win, transform: [{ scale: win.interpolate({ inputRange: [0, 1], outputRange: [0.9, 1] }) }] }]}>
        <LinearGradient colors={[p.soft, p.mid + '8C']} style={StyleSheet.absoluteFill} />
        <Animated.View style={{ position: 'absolute', left: 0, top: 0, width: 270, height: 344, transform: [{ translateY: reel.interpolate({ inputRange: [0, 1], outputRange: [-N * PITCH, 0] }) }],
          ...(ND ? {} : { filter: blur.interpolate({ inputRange: [0, 10], outputRange: ['blur(0px)', 'blur(10px)'] }) }) } as any}>
          {items.map((k) => (
            <View key={k} style={{ position: 'absolute', left: (270 - CW) / 2, top: 46 + k * PITCH - (CH - CH * 0.92) / 2, width: CW, height: CH, transform: [{ scale: 0.92 }], opacity: 0.85 }}>
              <CardBack />
            </View>
          ))}
          <Animated.View style={{ position: 'absolute', left: (270 - CW) / 2, top: 46 - (CH - CH * 0.92) / 2, width: CW, height: CH,
            transform: [{ scale: land.interpolate({ inputRange: [0, 0.5, 1], outputRange: [0.92, 0.98, 0.92] }) }] }}>
            <View style={styles.shadowSoft}><DropCard outcome={outcome} sheen={sheen} /></View>
          </Animated.View>
        </Animated.View>
      </Animated.View>
      {([[60, 150, 14, '#FFFFFF'], [344, 190, 18, '#FFFFFF'], [330, 110, 8, p.deep], [70, 360, 10, p.deep]] as const).map(([x, y, s, c], i) => (
        <Sparkle key={i} x={x} y={y} size={s} color={c} delay={1800 + i * 220} period={1900} />
      ))}
      {outcome === 'won' && <Confetti cx={CX} cy={140} count={28} power={0.9} delay={1760} colors={CONF_COLORS.won} />}
    </>
  );
}

// ───────────────────────── 8 · Stamp (seal slams on) ─────────────────────────
const SEAL: Record<Outcome, string> = { won: 'WON', line: '#2', lost: '#7' };
function StampHero({ outcome }: { outcome: Outcome }) {
  const p = PAL[outcome];
  const rays = useTimeline(80, 700);
  const spin = useLoop(30000);
  const arch = useTimeline(120, 520, Easing.out(Easing.back(1.4)));
  const card = usePop(260, 6, 110);
  const slam = useTimeline(1000, 260, Easing.in(Easing.quad));
  const hit = useTimeline(1260, 460, Easing.linear);
  const ink = useTimeline(1260, 520, Easing.out(Easing.cubic));
  const sheen = useTimeline(1500, 900, Easing.inOut(Easing.cubic));
  const tc = outcome === 'line' ? Y.ink : '#FFFFFF';
  const sx = CX + 94;
  const sy = CY - 112;
  const shake = hit.interpolate({ inputRange: [0, 0.15, 0.35, 0.55, 0.75, 1], outputRange: [0, -7, 6, -4, 2, 0] });
  return (
    <>
      <RaysAt t={rays} spin={spin} opacity={0.45} />
      <Arch outcome={outcome} t={arch} />
      <At x={CX - 8} y={CY + 4} w={CW} h={CH} style={[styles.shadow, { opacity: card.interpolate({ inputRange: [0, 0.3], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ translateX: shake }, { scale: card.interpolate({ inputRange: [0, 1], outputRange: [0.4, 1] }) }, { rotate: '-3deg' }] }]}>
        <DropCard outcome={outcome} sheen={sheen} />
      </At>
      <At x={sx} y={sy} w={108} h={108} style={{ opacity: hit.interpolate({ inputRange: [0, 0.01, 1], outputRange: [0, 0.8, 0] }), transform: [{ scale: hit.interpolate({ inputRange: [0, 1], outputRange: [1, 2.2] }) }] }}>
        <View style={{ width: 108, height: 108, borderRadius: 54, borderWidth: 3, borderColor: p.mid }} />
      </At>
      {([[-62, -30, 5], [58, 44, 4], [-48, 52, 3], [66, -40, 3], [4, -64, 4], [-70, 8, 2.5]] as const).map(([dx, dy, r], i) => (
        <Animated.View key={i} pointerEvents="none" style={{ position: 'absolute', left: sx - r, top: sy - r, width: r * 2, height: r * 2, borderRadius: r, backgroundColor: p.mid, opacity: ink.interpolate({ inputRange: [0, 0.1, 1], outputRange: [0, 0.85, 0.8] }),
          transform: [{ translateX: ink.interpolate({ inputRange: [0, 1], outputRange: [dx * 0.4, dx] }) }, { translateY: ink.interpolate({ inputRange: [0, 1], outputRange: [dy * 0.4, dy] }) }] }} />
      ))}
      <At x={sx} y={sy} w={108} h={108} style={{ opacity: slam.interpolate({ inputRange: [0, 0.4], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ scale: Animated.add(slam.interpolate({ inputRange: [0, 1], outputRange: [2.6, 1] }), hit.interpolate({ inputRange: [0, 0.2, 0.5, 1], outputRange: [0, -0.07, 0.02, 0] })) },
          { rotate: slam.interpolate({ inputRange: [0, 1], outputRange: ['-34deg', '-14deg'] }) }] }}>
        <View style={[styles.seal, { boxShadow: `0px 6px 14px ${p.deep}59, inset 0px 2px 3px rgba(255,255,255,0.45), inset 0px -3px 6px rgba(0,0,0,0.15)` } as ViewStyle]}>
          <LinearGradient colors={[p.mid, p.deep]} start={{ x: 0.3, y: 0.2 }} end={{ x: 0.8, y: 1 }} style={StyleSheet.absoluteFill} />
          <View style={[styles.sealRing, { borderColor: tc }]} />
          <Text style={[styles.sealSmall, { color: tc, marginTop: 4 }]}>FREEBIE FRIDAY</Text>
          <Text style={[styles.sealBig, { color: tc, fontSize: outcome === 'won' ? 28 : 32 }]}>{SEAL[outcome]}</Text>
          <Text style={[styles.sealSmall, { color: tc, letterSpacing: 0.6 }]}>13 · 12 · 26</Text>
        </View>
      </At>
    </>
  );
}

// ───────────────────────── gold set (9–12) ─────────────────────────
// Metal accents on the same composition: gold for won / next in line, rose gold for lost.
type Metal = { g: readonly [string, string, string, string, string]; ink: string; hi: string; lo: string; mid: string; glow: string };
const GOLD: Metal = { g: ['#FFF4C8', '#F8D467', '#C58A12', '#FCE08C', '#A06A08'], ink: '#5E4100', hi: '#FFF4C8', lo: '#A06A08', mid: '#E7B238', glow: '#FFD966' };
const ROSE: Metal = { g: ['#FFE9DF', '#F3B9A1', '#B6604A', '#F7CAB8', '#8E4A36'], ink: '#6E2C1C', hi: '#FFE9DF', lo: '#8E4A36', mid: '#D98B70', glow: '#FFC9B5' };
/** Final flow, next in line: a quiet silver instead of gold. */
const SILVER: Metal = { g: ['#FFFFFF', '#D9D6D1', '#9E9A93', '#EDEBE7', '#8C8880'], ink: '#4A4741', hi: '#FFFFFF', lo: '#8C8880', mid: '#B3AEA6', glow: '#FFFFFF' };
const GLOC = [0, 0.2, 0.46, 0.68, 1] as const;
const GOLD_SET: Direction[] = ['gilded', 'medal', 'halo', 'podium'];
const metalFor = (o: Outcome) => (o === 'lost' ? ROSE : GOLD);
const goldConf = (o: Outcome, m: Metal) => [m.mid, m.lo, m.hi, '#F8D467', m.mid, PAL[o].mid, '#FFFFFF'] as const;

/** Five-leaf laurel sprig (left side; mirror with scaleX -1). */
function Laurel({ m, size = 22 }: { m: Metal; size?: number }) {
  const leaves = Array.from({ length: 5 }, (_, i) => { const a = 96 + i * 31; const th = (a * Math.PI) / 180; return { x: 14 + 9 * Math.cos(th), y: 10 + 9 * Math.sin(th), r: a - 38 }; });
  return (
    <Svg width={size} height={size} viewBox="0 0 22 22">
      <Defs><SvgGradient id="laurel" x1="0" y1="0" x2="1" y2="1">{m.g.map((c, i) => <Stop key={i} offset={GLOC[i]} stopColor={c} />)}</SvgGradient></Defs>
      {leaves.map((l, i) => <Ellipse key={i} cx={l.x} cy={l.y} rx={1.7} ry={3.9} fill="url(#laurel)" transform={`rotate(${l.r} ${l.x} ${l.y})`} />)}
    </Svg>
  );
}

/** Metallic gradient plate (bezel, rim). */
function Metallic({ m, style, children, angle = 'diag' }: { m: Metal; style?: any; children?: React.ReactNode; angle?: 'diag' | 'h' }) {
  return (
    <View style={[{ overflow: 'hidden' }, style]}>
      <LinearGradient colors={m.g} locations={GLOC} start={{ x: 0, y: 0 }} end={angle === 'h' ? { x: 1, y: 0 } : { x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
      {children}
    </View>
  );
}

/** Drop card on a thin gold rim. */
function RimCard({ outcome, m, sheen, goldPill }: { outcome: Outcome; m: Metal; sheen?: Animated.Value; goldPill?: boolean }) {
  return (
    <Metallic m={m} style={{ width: CW, height: CH, borderRadius: 22, padding: 3 }}>
      <DropCard outcome={outcome} sheen={sheen} rim goldPill={goldPill} />
    </Metallic>
  );
}

/** Twinkling gold dust, kept clear of the card. */
function GoldDust({ m, count, seed = 3 }: { m: Metal; count: number; seed?: number }) {
  const pts = React.useMemo(() => {
    let r = seed; const rnd = () => { r = (r * 9301 + 49297) % 233280; return r / 233280; };
    const out: { x: number; y: number; s: number; d: number; c: string }[] = [];
    while (out.length < count) {
      const x = 16 + rnd() * 370, y = 70 + rnd() * 360;
      if (x > CX - 120 && x < CX + 120 && y > CY - 160 && y < CY + 170) continue;
      out.push({ x, y, s: 4 + rnd() * 7, d: 300 + rnd() * 1800, c: rnd() < 0.7 ? m.mid : '#FFFFFF' });
    }
    return out;
  }, [count, seed, m]);
  return <>{pts.map((p, i) => <Sparkle key={i} x={p.x} y={p.y} size={p.s} color={p.c} delay={p.d} period={1400 + (i % 5) * 260} />)}</>;
}

/** Arch line with a gold stroke that fades towards the bottom. */
function GoldArch({ m, w, h, top, weight, fill, id }: { m: Metal; w: number; h: number; top: number; weight: number; fill?: boolean; id: string }) {
  const r = w / 2 - weight;
  const d = `M${weight} ${h} L${weight} ${w / 2} A${r} ${r} 0 0 1 ${w - weight} ${w / 2} L${w - weight} ${h}`;
  return (
    <View pointerEvents="none" style={{ position: 'absolute', left: CX - w / 2, top, width: w, height: h }}>
      <Svg width={w} height={h}>
        <Defs>
          <SvgGradient id={id} x1="0" y1="0" x2="0" y2="1">
            <Stop offset="0" stopColor={m.lo} /><Stop offset="0.35" stopColor={m.mid} /><Stop offset="0.7" stopColor={m.mid} stopOpacity={0.5} /><Stop offset="1" stopColor={m.mid} stopOpacity={0} />
          </SvgGradient>
          <SvgGradient id={id + 'f'} x1="0" y1="0" x2="0" y2="1">
            <Stop offset="0" stopColor="#FFFFFF" stopOpacity={0.45} /><Stop offset="0.7" stopColor="#FFFFFF" stopOpacity={0.2} /><Stop offset="1" stopColor="#FFFFFF" stopOpacity={0} />
          </SvgGradient>
        </Defs>
        {fill && <Path d={d + ' Z'} fill={`url(#${id}f)`} />}
        <Path d={d} stroke={`url(#${id})`} strokeWidth={weight} fill="none" />
      </Svg>
    </View>
  );
}

// 9 · Gilded — the card is set into a gold bezel; light runs round the frame.
function GildedHero({ outcome }: { outcome: Outcome }) {
  const m = metalFor(outcome);
  const rays = useTimeline(80, 800);
  const spin = useLoop(40000);
  const glow = useTimeline(120, 900);
  const arch = useTimeline(200, 700, Easing.out(Easing.cubic));
  const frame = usePop(340, 6, 110);
  const rimRun = useTimeline(760, 1100, Easing.inOut(Easing.cubic));
  const sheen = useTimeline(1000, 900, Easing.inOut(Easing.cubic));
  const BW = CW + 16, BH = CH + 16;
  return (
    <>
      <RaysAt t={rays} spin={spin} color={m.mid} size={820} count={40} opacity={outcome === 'lost' ? 0.16 : 0.22} y={CY} />
      <At x={CX} y={CY} w={380} h={380} style={{ opacity: glow }}><Glow size={380} color={m.glow} opacity={0.6} /></At>
      <Animated.View style={[StyleSheet.absoluteFill, { opacity: arch, transform: [{ translateY: arch.interpolate({ inputRange: [0, 1], outputRange: [30, 0] }) }] }]}>
        <View style={[StyleSheet.absoluteFill, { opacity: 0.7 }]}><GoldArch m={m} w={284} h={330} top={CY - 180} weight={1} id="gaO" /></View>
        <GoldArch m={m} w={256} h={310} top={CY - 158} weight={2} fill id="gaI" />
      </Animated.View>
      <At x={CX} y={CY + 2} w={BW} h={BH} style={{ opacity: frame.interpolate({ inputRange: [0, 0.3], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ translateY: frame.interpolate({ inputRange: [0, 1], outputRange: [60, 0] }) }, { scale: frame.interpolate({ inputRange: [0, 1], outputRange: [0.7, 0.94] }) }] }}>
        <Metallic m={m} style={[styles.bezel, { boxShadow: `0px 14px 30px ${m.lo}59, inset 0px 1.5px 1px rgba(255,255,255,0.75), inset 0px -1.5px 2px ${m.lo}80` }]}>
          <Sheen t={rimRun} w={BW} h={BH} strength={0.9} />
          <View style={[styles.bezelLine, { borderColor: m.lo + '8C' }]} />
          <View style={{ position: 'absolute', left: 8, top: 8 }}><DropCard outcome={outcome} sheen={sheen} /></View>
        </Metallic>
      </At>
      {([[64, 132, 22], [338, 116, 30], [350, 336, 18], [60, 350, 26], [116, 84, 12], [296, 404, 12]] as const).map(([x, y, s], i) => (
        <Sparkle key={i} x={x} y={y} size={s} color={i % 2 ? m.mid : m.lo} delay={900 + i * 180} period={2000} />
      ))}
      {outcome !== 'lost' && <GoldDust m={m} count={outcome === 'won' ? 22 : 12} seed={9} />}
    </>
  );
}

/** Rosette medal with ribbon tails. */
const rosette = (R: number, n = 22, k = 0.84) => {
  let d = '';
  for (let i = 0; i < n * 2; i++) { const a = -Math.PI / 2 + (i * Math.PI) / n; const r = i % 2 ? R * k : R; d += `${i ? 'L' : 'M'}${(R + Math.cos(a) * r).toFixed(1)} ${(R + Math.sin(a) * r).toFixed(1)} `; }
  return d + 'Z';
};
const MEDAL: Record<Outcome, string> = { won: '1ST', line: '2ND', lost: '7TH' };
function Medal({ outcome, m, shine }: { outcome: Outcome; m: Metal; shine: Animated.Value }) {
  const p = PAL[outcome];
  const R = 40, dr = R * 0.76;
  return (
    <View style={{ width: R * 2, height: R * 2 + 50, alignItems: 'center' }}>
      {([-1, 1] as const).map((sd) => (
        <View key={sd} style={{ position: 'absolute', left: R - 12 + sd * 15, top: R * 0.95 - 29 + 24, width: 24, height: 58, transform: [{ rotate: `${-sd * 18}deg` }] }}>
          <Svg width={24} height={58}>
            <Defs><SvgGradient id={`tail${sd}`} x1="0" y1="0" x2="1" y2="0"><Stop offset="0" stopColor={p.mid} /><Stop offset="1" stopColor={p.deep} /></SvgGradient></Defs>
            <Path d="M0 0 L24 0 L24 58 L12 48 L0 58 Z" fill={`url(#tail${sd})`} />
            <Rect x={9.5} y={0} width={5} height={50} fill="#FFFFFF" fillOpacity={0.35} />
          </Svg>
        </View>
      ))}
      <View style={{ width: R * 2, height: R * 2, ...(ND ? {} : { filter: `drop-shadow(0px 5px 7px ${m.lo}73)` }) } as ViewStyle}>
        <Svg width={R * 2} height={R * 2}>
          <Defs><SvgGradient id="rose" x1="0" y1="0" x2="1" y2="1">{m.g.map((c, i) => <Stop key={i} offset={GLOC[i]} stopColor={c} />)}</SvgGradient></Defs>
          <Path d={rosette(R)} fill="url(#rose)" />
        </Svg>
        <View style={{ position: 'absolute', left: R - dr, top: R - dr, width: dr * 2, height: dr * 2, borderRadius: dr, overflow: 'hidden', borderWidth: 1.5, borderColor: m.hi + 'E6', alignItems: 'center', justifyContent: 'center',
          boxShadow: `inset 0px -2px 4px ${m.lo}73, inset 0px 2px 2px rgba(255,255,255,0.8)` } as ViewStyle}>
          <LinearGradient colors={[...m.g].reverse() as unknown as Metal['g']} locations={GLOC} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
          <View style={{ position: 'absolute', left: 5, top: 5, right: 5, bottom: 5, borderRadius: dr, borderWidth: 1, borderStyle: 'dashed', borderColor: m.lo + '8C' }} />
          <Sheen t={shine} w={dr * 2} h={dr * 2} strength={0.8} />
          <Text style={[styles.medalBig, { color: m.ink }]}>{MEDAL[outcome]}</Text>
          <Text style={[styles.medalSmall, { color: m.ink }]}>FREEBIE FRI</Text>
        </View>
      </View>
    </View>
  );
}

// 10 · Medal — stacked deck fans out, then a gold rosette drops onto the corner and swings.
function MedalHero({ outcome }: { outcome: Outcome }) {
  const m = metalFor(outcome);
  const rays = useTimeline(80, 700);
  const spin = useLoop(34000);
  const arch = useTimeline(120, 520, Easing.out(Easing.back(1.4)));
  const enter = useTimeline(120, 620, Easing.out(Easing.cubic));
  const fan = useTimeline(560, 600, Easing.out(Easing.back(1.6)));
  const card = usePop(420, 6, 110);
  const drop = usePop(1000, 4, 90);
  const swing = useLoop(3200, 1500, Easing.inOut(Easing.sin));
  const shine = useTimeline(1500, 900, Easing.inOut(Easing.cubic));
  const sheen = useTimeline(900, 900, Easing.inOut(Easing.cubic));
  const side = (dir: 1 | -1) => ({ transform: [
    { translateY: enter.interpolate({ inputRange: [0, 1], outputRange: [420, 16] }) },
    { translateX: fan.interpolate({ inputRange: [0, 1], outputRange: [0, dir * 58] }) },
    { rotate: fan.interpolate({ inputRange: [0, 1], outputRange: ['0deg', `${dir * 12}deg`] }) },
    { scale: 0.87 }] });
  const mx = CX + 88, my = CY - 104;
  return (
    <>
      <RaysAt t={rays} spin={spin} opacity={0.45} />
      <Arch outcome={outcome} t={arch} />
      <At x={CX} y={CY} w={CW} h={CH} style={[styles.shadowSoft, side(-1)]}><CardBack /></At>
      <At x={CX} y={CY} w={CW} h={CH} style={[styles.shadowSoft, side(1)]}><CardBack /></At>
      <At x={CX - 6} y={CY + 2} w={CW} h={CH} style={[styles.shadow, { opacity: card.interpolate({ inputRange: [0, 0.3], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ translateY: card.interpolate({ inputRange: [0, 1], outputRange: [80, 0] }) }, { scale: card.interpolate({ inputRange: [0, 1], outputRange: [0.6, 0.98] }) }, { rotate: '-3deg' }] }]}>
        <RimCard outcome={outcome} m={m} sheen={sheen} />
      </At>
      {outcome !== 'lost' && <Confetti cx={mx} cy={my} count={outcome === 'won' ? 36 : 18} power={outcome === 'won' ? 1 : 0.7} delay={1080} colors={goldConf(outcome, m)} />}
      <At x={mx} y={my + 25} w={80} h={130} style={{ opacity: drop.interpolate({ inputRange: [0, 0.2], outputRange: [0, 1], extrapolate: 'clamp' }), transformOrigin: 'top center',
        transform: [{ translateY: drop.interpolate({ inputRange: [0, 1], outputRange: [-140, 0] }) }, { scale: drop.interpolate({ inputRange: [0, 1], outputRange: [1.6, 1] }) },
          { rotate: Animated.add(drop.interpolate({ inputRange: [0, 1], outputRange: [-40, 0] }), swing.interpolate({ inputRange: [0, 0.5, 1], outputRange: [-4, 4, -4] })).interpolate({ inputRange: [-90, 90], outputRange: ['-90deg', '90deg'] }) }] } as any}>
        <Medal outcome={outcome} m={m} shine={shine} />
      </At>
      {([[70, 124, 22], [346, 320, 18], [58, 360, 26]] as const).map(([x, y, s], i) => <Sparkle key={i} x={x} y={y} size={s} color={m.mid} delay={1300 + i * 240} period={2100} />)}
    </>
  );
}

/** Ring with a gold stroke fading towards the bottom. */
function HaloRing({ m, r, w, dash, id }: { m: Metal; r: number; w: number; dash?: string; id: string }) {
  return (
    <Svg width={r * 2 + w} height={r * 2 + w}>
      <Defs>
        <SvgGradient id={id} x1="0" y1="0" x2="0" y2="1">
          <Stop offset="0" stopColor={m.mid} /><Stop offset="0.5" stopColor={m.lo} stopOpacity={0.9} /><Stop offset="0.82" stopColor={m.mid} stopOpacity={0.25} /><Stop offset="1" stopColor={m.mid} stopOpacity={0} />
        </SvgGradient>
      </Defs>
      <Circle cx={r + w / 2} cy={r + w / 2} r={r} stroke={`url(#${id})`} strokeWidth={w} strokeDasharray={dash} fill="none" />
    </Svg>
  );
}

// 11 · Halo — gold rings ripple out, a spark orbits, the card rises into the glow.
function HaloHero({ outcome, final }: { outcome: Outcome; final?: boolean }) {
  const m = final && outcome === 'line' ? SILVER : metalFor(outcome);
  const quiet = final && outcome !== 'won'; // only the win sparkles
  const glow = useTimeline(60, 900);
  const breathe = useLoop(3200, 900, Easing.inOut(Easing.sin));
  const r1 = useTimeline(200, 800, Easing.out(Easing.back(1.3)));
  const r2 = useTimeline(320, 800, Easing.out(Easing.back(1.3)));
  const r3 = useTimeline(440, 800, Easing.out(Easing.back(1.3)));
  const turn = useLoop(26000);
  const orbit = useLoop(5200, 900);
  const card = useTimeline(380, 900, Easing.out(Easing.back(1.25)));
  const float = useLoop(3600, 1300, Easing.inOut(Easing.sin));
  const sheen = useTimeline(1100, 900, Easing.inOut(Easing.cubic));
  const ring = (t: Animated.Value, op: number) => ({ opacity: t.interpolate({ inputRange: [0, 0.4], outputRange: [0, op], extrapolate: 'clamp' }), transform: [{ scale: t.interpolate({ inputRange: [0, 1], outputRange: [0.55, 1] }) }] });
  return (
    <>
      <At x={CX} y={CY} w={420} h={420} style={{ opacity: glow, transform: [{ scale: breathe.interpolate({ inputRange: [0, 0.5, 1], outputRange: [1, 1.06, 1] }) }] }}><Glow size={420} color={m.glow} opacity={0.8} /></At>
      <At x={CX} y={CY} w={272} h={272} style={ring(r1, 1)}><HaloRing m={m} r={134} w={2.5} id="hr1" /></At>
      <At x={CX} y={CY} w={314} h={314} style={ring(r2, 0.7)}><HaloRing m={m} r={156} w={1} id="hr2" /></At>
      <At x={CX} y={CY} w={364} h={364} style={[ring(r3, 0.8), { transform: [...ring(r3, 0.8).transform, { rotate: turn.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '360deg'] }) }] }]}>
        <HaloRing m={m} r={180} w={1.5} dash="1.5 6" id="hr3" />
      </At>
      {!quiet && <At x={CX} y={CY} w={268} h={268} style={{ opacity: r1, transform: [{ rotate: orbit.interpolate({ inputRange: [0, 1], outputRange: ['-120deg', '240deg'] }) }] }}>
        <View style={{ position: 'absolute', left: 134 - 6, top: -6, width: 12, height: 12, borderRadius: 6, backgroundColor: '#FFFFFF', boxShadow: `0px 0px 10px 4px ${m.glow}` } as ViewStyle} />
      </At>}
      {!quiet && ([-150, -30, -100] as const).map((a, i) => (
        <Sparkle key={i} x={CX + 134 * Math.cos((a * Math.PI) / 180)} y={CY + 134 * Math.sin((a * Math.PI) / 180)} size={a === -100 ? 20 : 14} color={m.mid} delay={800 + i * 260} period={1900} />
      ))}
      {!quiet && <GoldDust m={m} count={outcome === 'lost' ? 8 : outcome === 'line' ? 14 : 24} seed={21} />}
      <At x={CX} y={CY} w={CW} h={CH} style={{ boxShadow: `0px 18px 40px ${m.lo}59`, borderRadius: 22, opacity: card.interpolate({ inputRange: [0, 0.3], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ translateY: Animated.add(card.interpolate({ inputRange: [0, 1], outputRange: [140, 0] }), float.interpolate({ inputRange: [0, 0.5, 1], outputRange: [0, -6, 0] })) },
          { scale: card.interpolate({ inputRange: [0, 1], outputRange: [0.8, 0.98] }) }] } as any}>
        <RimCard outcome={outcome} m={m} sheen={sheen} goldPill={final && outcome === 'won'} />
      </At>
    </>
  );
}

/** Gold display plinth. */
function Pedestal({ m, w = 236, h = 52 }: { m: Metal; w?: number; h?: number }) {
  const eh = w * 0.15;
  const cyl = [[0, m.lo], [0.12, m.mid], [0.3, m.hi], [0.5, m.mid], [0.78, m.lo], [1, m.mid]] as const;
  return (
    <View style={{ width: w, height: h + eh, alignItems: 'center' }}>
      <Svg width={w} height={h + eh} style={StyleSheet.absoluteFill}>
        <Defs>
          <SvgGradient id="cyl" x1="0" y1="0" x2="1" y2="0">{cyl.map(([o, c], i) => <Stop key={i} offset={o} stopColor={c} />)}</SvgGradient>
          <SvgGradient id="ptop" x1="0.2" y1="0" x2="0.8" y2="1"><Stop offset="0" stopColor={m.hi} /><Stop offset="0.5" stopColor={m.mid} /><Stop offset="1" stopColor={m.lo} /></SvgGradient>
          <SvgGradient id="ptop2" x1="0" y1="0" x2="0" y2="1"><Stop offset="0" stopColor={m.mid} /><Stop offset="1" stopColor={m.hi} /></SvgGradient>
        </Defs>
        <Ellipse cx={w / 2} cy={eh / 2 + h} rx={w / 2} ry={eh / 2} fill="url(#cyl)" />
        <Rect x={0} y={eh / 2} width={w} height={h} fill="url(#cyl)" />
        <Rect x={0} y={eh / 2 + h - 8} width={w} height={2} fill={m.hi} fillOpacity={0.8} />
        <Ellipse cx={w / 2} cy={eh / 2} rx={w / 2 - 0.75} ry={eh / 2 - 0.75} fill="url(#ptop)" stroke={m.hi} strokeWidth={1.5} />
        <Ellipse cx={w / 2} cy={eh / 2 + 4 - 4} rx={(w - 26) / 2} ry={(eh - 8) / 2} fill="url(#ptop2)" fillOpacity={0.8} />
      </Svg>
      <Text style={[styles.plate, { color: m.ink, top: eh / 2 + h / 2 - 5 }]}>FREEBIE FRIDAY  ·  DEC 11</Text>
    </View>
  );
}

// 12 · Podium — a gold plinth rises, the card lands on it with a bump and a gold burst.
function PodiumHero({ outcome }: { outcome: Outcome }) {
  const m = metalFor(outcome);
  const rays = useTimeline(500, 800);
  const spin = useLoop(32000);
  const glow = useTimeline(600, 800);
  const ped = useTimeline(80, 620, Easing.out(Easing.back(1.2)));
  const fall = useTimeline(520, 420, Easing.in(Easing.quad));
  const land = useTimeline(940, 520, Easing.linear);
  const sheen = useTimeline(1200, 900, Easing.inOut(Easing.cubic));
  const PW = 236, EH = PW * 0.15, TOP = 350;
  const squash = land.interpolate({ inputRange: [0, 0.18, 0.45, 0.7, 1], outputRange: [0, 1, -0.4, 0.15, 0] });
  return (
    <>
      <RaysAt t={rays} spin={spin} y={210} size={760} count={20} opacity={0.5} />
      <At x={CX} y={210} w={340} h={340} style={{ opacity: glow }}><Glow size={340} color={m.glow} opacity={0.65} /></At>
      <Animated.View style={{ position: 'absolute', left: CX - PW / 2, top: TOP - EH / 2, opacity: ped.interpolate({ inputRange: [0, 0.3], outputRange: [0, 1], extrapolate: 'clamp' }),
        transform: [{ translateY: Animated.add(ped.interpolate({ inputRange: [0, 1], outputRange: [120, 0] }), squash.interpolate({ inputRange: [-1, 1], outputRange: [-2, 5] })) }] }}>
        <View style={[styles.pedShadow, { width: PW * 1.25, left: -PW * 0.125, top: 52 + EH * 0.2 }]} />
        <Pedestal m={m} w={PW} h={52} />
      </Animated.View>
      {outcome !== 'lost' && <Confetti cx={CX} cy={TOP - 30} count={outcome === 'won' ? 40 : 20} power={outcome === 'won' ? 1.1 : 0.75} delay={960} colors={goldConf(outcome, m)} />}
      <At x={CX} y={222} w={CW} h={CH} style={[styles.shadow, { opacity: fall.interpolate({ inputRange: [0, 0.15], outputRange: [0, 1], extrapolate: 'clamp' }), transformOrigin: 'bottom center',
        transform: [{ translateY: Animated.add(fall.interpolate({ inputRange: [0, 1], outputRange: [-360, 0] }), squash.interpolate({ inputRange: [-1, 1], outputRange: [-8, 5] })) },
          { scaleY: squash.interpolate({ inputRange: [-1, 1], outputRange: [0.885, 0.84] }) }, { scaleX: squash.interpolate({ inputRange: [-1, 1], outputRange: [0.855, 0.9] }) }] } as any]}>
        <RimCard outcome={outcome} m={m} sheen={sheen} />
      </At>
      {outcome === 'lost' && ([[80, 130, 20], [326, 110, 26], [340, 300, 16]] as const).map(([x, y, s], i) => <Sparkle key={i} x={x} y={y} size={s} color={m.mid} delay={1100 + i * 220} period={2000} />)}
      {([[62, 250, 24], [344, 200, 18]] as const).map(([x, y, s], i) => <Sparkle key={'s' + i} x={x} y={y} size={s} color={m.mid} delay={1200 + i * 300} period={2200} />)}
    </>
  );
}

const RAISED = 'inset 0px 2px 2px rgba(255,255,255,0.6), inset 0px -4px 8px rgba(0,0,0,0.16)';
const GLOSS = ['rgba(255,255,255,0.32)', 'rgba(255,255,255,0)'] as const;

const styles = StyleSheet.create({
  abs: { position: 'absolute' },
  // copy
  eyebrow: { paddingHorizontal: 12, paddingVertical: 5, borderRadius: 999, borderWidth: 1 },
  eyebrowTx: { fontFamily: fontFamily.Bold, fontSize: 11, lineHeight: 14, letterSpacing: 1.1 },
  titleRow: { flexDirection: 'row', justifyContent: 'center', marginTop: 12, paddingHorizontal: 20 },
  title: { fontFamily: fontFamily.Bold, fontSize: 34, lineHeight: 41, letterSpacing: -0.8, color: Y.ink },
  sub: { textAlign: 'center', marginTop: 8, paddingHorizontal: 41, color: Y.ink2 },
  chip: { flexDirection: 'row', alignItems: 'center', gap: 8, paddingLeft: 14, paddingRight: 16, height: 36, borderRadius: 999, backgroundColor: 'rgba(255,255,255,0.75)',
    borderWidth: 1, borderColor: '#FFFFFF', boxShadow: '0px 2px 8px rgba(0,0,0,0.05)' } as ViewStyle,
  btn: { height: 56, borderRadius: 999, backgroundColor: Y.y500, alignItems: 'center', justifyContent: 'center', overflow: 'hidden', boxShadow: RAISED } as ViewStyle,
  link: { height: 44, marginTop: 6, alignItems: 'center', justifyContent: 'center' },
  // hero
  arch: { position: 'absolute', left: 81, top: 100, width: 240, height: 270, borderTopLeftRadius: 120, borderTopRightRadius: 120, borderBottomLeftRadius: 24, borderBottomRightRadius: 24,
    overflow: 'hidden', boxShadow: 'inset 0px 3px 6px rgba(255,255,255,0.7)' } as ViewStyle,
  archLine: { backgroundColor: 'rgba(255,255,255,0.28)', borderWidth: 1.5, borderColor: 'rgba(255,255,255,0.9)' },
  card: { width: CW, height: CH, borderRadius: 22, overflow: 'hidden', backgroundColor: Y.ink, borderWidth: 3, borderColor: 'rgba(255,255,255,0.88)' },
  shadow: { borderRadius: 22, boxShadow: '0px 16px 30px rgba(26,26,26,0.22)' } as ViewStyle,
  shadowSoft: { borderRadius: 22, boxShadow: '0px 10px 24px rgba(138,106,0,0.22)' } as ViewStyle,
  face: { position: 'absolute', left: 0, top: 0, width: CW, height: CH, backfaceVisibility: 'hidden' },
  back: { width: CW, height: CH, borderRadius: 22, alignItems: 'center', justifyContent: 'center', overflow: 'hidden', borderWidth: 3, borderColor: 'rgba(255,255,255,0.9)' },
  backInner: { position: 'absolute', left: 8, top: 8, right: 8, bottom: 8, borderRadius: 16, borderWidth: 1.5, borderColor: 'rgba(255,255,255,0.8)' },
  photo: { position: 'absolute', left: 0, top: 0, width: CW - 6, height: CH - 6 },
  cardTop: { position: 'absolute', left: 9, right: 9, top: 9, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  darkChip: { flexDirection: 'row', alignItems: 'center', gap: 4, height: 21, paddingHorizontal: 8, borderRadius: 999, backgroundColor: 'rgba(26,26,26,0.85)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.25)' },
  darkDot: { width: 24, height: 24, borderRadius: 12, backgroundColor: 'rgba(26,26,26,0.85)', alignItems: 'center', justifyContent: 'center', borderWidth: 1, borderColor: 'rgba(255,255,255,0.25)' },
  chipTx: { fontFamily: fontFamily.Bold, fontSize: 8.5, lineHeight: 11, color: '#FFFFFF' },
  cardBottom: { position: 'absolute', left: 12, right: 12, bottom: 12, gap: 4 },
  cardTitle: { fontFamily: fontFamily.SemiBold, fontSize: 15.5, lineHeight: 19, letterSpacing: -0.2, color: '#FFFFFF' },
  cardMeta: { fontFamily: fontFamily.Medium, fontSize: 10, lineHeight: 14, color: 'rgba(255,255,255,0.9)' },
  cardPill: { marginTop: 6, height: 34, borderRadius: 999, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 6 },
  cardPillTx: { fontFamily: fontFamily.SemiBold, fontSize: 11.5, lineHeight: 14 },
  band: { position: 'absolute', left: 23, right: 23, top: 0, height: 34, borderRadius: 5, overflow: 'hidden', alignItems: 'center', justifyContent: 'center',
    boxShadow: 'inset 0px 2px 2px rgba(255,255,255,0.6), 0px 4px 10px rgba(0,0,0,0.18)' } as ViewStyle,
  bandTx: { fontFamily: fontFamilyExtraBold, fontSize: 14, letterSpacing: 1.7 },
  pack: { width: PACK_W, height: PACK_H, alignItems: 'center', ...(ND ? {} : { filter: 'drop-shadow(0px 12px 12px rgba(138,106,0,0.28))' }) } as ViewStyle,
  crimp: { position: 'absolute', left: 0, right: 0, bottom: 6, height: 18, flexDirection: 'row', overflow: 'hidden' },
  packTx: { marginTop: 6, fontFamily: fontFamilyExtraBold, fontSize: 10, letterSpacing: 1.4, color: 'rgba(26,26,26,0.7)' },
  reel: { position: 'absolute', left: CX - 135, top: 90, width: 270, height: 344, borderTopLeftRadius: 135, borderTopRightRadius: 135, borderBottomLeftRadius: 28, borderBottomRightRadius: 28,
    overflow: 'hidden', boxShadow: 'inset 0px 3px 6px rgba(255,255,255,0.7)' } as ViewStyle,
  seal: { width: 108, height: 108, borderRadius: 54, overflow: 'hidden', alignItems: 'center', justifyContent: 'center' },
  sealRing: { position: 'absolute', left: 9, top: 9, width: 90, height: 90, borderRadius: 45, borderWidth: 1.5, borderStyle: 'dashed', opacity: 0.85 },
  sealSmall: { fontFamily: fontFamilyExtraBold, fontSize: 7, lineHeight: 9, letterSpacing: 1 },
  sealBig: { fontFamily: fontFamilyExtraBold, lineHeight: 36, letterSpacing: -0.6 },
  cardRim: { width: CW - 6, height: CH - 6, borderRadius: 19, borderWidth: 0 },
  eyeGold: { overflow: 'hidden', borderWidth: 1 },
  goldPill: { overflow: 'hidden', borderWidth: 1, borderColor: 'rgba(255,248,220,0.8)' },
  bezel: { width: CW + 16, height: CH + 16, borderRadius: 30 } as ViewStyle,
  bezelLine: { position: 'absolute', left: 3, top: 3, right: 3, bottom: 3, borderRadius: 27, borderWidth: 1 },
  medalBig: { fontFamily: fontFamilyExtraBold, fontSize: 20, lineHeight: 22, letterSpacing: -0.4, marginTop: -2 },
  medalSmall: { fontFamily: fontFamilyExtraBold, fontSize: 6.5, lineHeight: 8, letterSpacing: 0.9, opacity: 0.8 },
  plate: { position: 'absolute', left: 0, right: 0, textAlign: 'center', fontFamily: fontFamilyExtraBold, fontSize: 8, lineHeight: 10, letterSpacing: 1.8, opacity: 0.8 },
  pedShadow: { position: 'absolute', height: 46, borderRadius: 999, backgroundColor: 'rgba(26,26,26,0.16)', filter: 'blur(10px)' } as ViewStyle,
  floor: { width: 180, height: 22, borderRadius: 999, backgroundColor: 'rgba(26,26,26,0.14)', filter: 'blur(10px)' } as ViewStyle,
});
