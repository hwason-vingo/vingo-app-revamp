// Freebie Friday · end of bid. One composition (arch + home "Drops of this week" card + copy + CTA),
// four entrance motions × three outcomes. State colours follow the bid-flow nav states:
// green = won, yellow = next in line, red = lost. Figma: Events page, "End of bid · Pop / Flip / Ribbon / Holo".
import React, { useEffect, useState } from 'react';
import { Animated, Easing, Image, Pressable, StyleSheet, View, type ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Svg, { Path } from 'react-native-svg';
import { Text } from '../../../components';
import { Icon, type IconName } from '../../../icons/Icon';
import { ScreenFrame } from '../../../app/chrome';
import { fontFamily, fontFamilyExtraBold } from '../../../theme';
import { eventAssets } from '../assets';
import { Confetti, Glow, Rays, Sparkle, Y, useLoop, usePop, useTimeline } from './fx';

export type Outcome = 'won' | 'line' | 'lost';
export type Direction = 'pop' | 'flip' | 'ribbon' | 'holo';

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

/** When the copy starts, per motion (ms). */
const TEXT_AT: Record<Direction, number> = { pop: 1050, flip: 1450, ribbon: 1350, holo: 1150 };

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
  return (
    <View style={{ flex: 1 }}>
      <LinearGradient colors={p.bg} locations={[0, 0.55, 1]} start={{ x: 0.1, y: 0 }} end={{ x: 0.8, y: 1 }} style={StyleSheet.absoluteFill} />
      <Pressable onPress={onReplay} style={[styles.abs, { left: 0, top: 0, width: W, height: 440 }]}>
        {direction === 'pop' && <PopHero outcome={outcome} />}
        {direction === 'flip' && <FlipHero outcome={outcome} />}
        {direction === 'ribbon' && <RibbonHero outcome={outcome} />}
        {direction === 'holo' && <HoloHero outcome={outcome} />}
      </Pressable>
      <Copy outcome={outcome} at={TEXT_AT[direction]} />
    </View>
  );
}

// ───────────────────────── copy ─────────────────────────
function Copy({ outcome, at }: { outcome: Outcome; at: number }) {
  const p = PAL[outcome];
  const c = COPY[outcome];
  const eye = usePop(at, 6, 140);
  return (
    <>
      <View pointerEvents="box-none" style={[styles.abs, { left: 0, right: 0, top: 452, alignItems: 'center' }]}>
        <Animated.View style={[styles.eyebrow, { backgroundColor: p.soft, borderColor: p.mid + '73', opacity: eye.interpolate({ inputRange: [0, 0.5], outputRange: [0, 1], extrapolate: 'clamp' }),
          transform: [{ scale: eye.interpolate({ inputRange: [0, 1], outputRange: [0.6, 1] }) }] }]}>
          <Text style={[styles.eyebrowTx, { color: p.eyeTx }]}>{p.eye}</Text>
        </Animated.View>
        <View style={styles.titleRow}>
          {c.title.split(' ').map((w, i, a) => <Word key={i} word={i < a.length - 1 ? w + ' ' : w} delay={at + 120 + i * 90} />)}
        </View>
        <Rise delay={at + 380}>
          <Text variant="bodyLarge" style={styles.sub}>
            {c.sub.map(([s, b], i) => <Text key={i} variant={b ? 'bodyLargeStrong' : 'bodyLarge'} style={{ color: b ? Y.ink : Y.ink2 }}>{s}</Text>)}
          </Text>
        </Rise>
        <Rise delay={at + 520} style={{ marginTop: 18 }}>
          <View style={styles.chip}>
            <Icon name={c.chip[0]} size={16} color={p.eyeTx} />
            <Text variant="bodySmallStrong" style={{ color: Y.ink }}>{c.chip[1]}{outcome === 'won' ? <Countdown /> : null}</Text>
          </View>
        </Rise>
      </View>
      <Rise delay={at + 680} dy={30} style={[styles.abs, { left: 20, right: 20, top: 744 }]}>
        <Pressable style={({ pressed }) => [styles.btn, pressed && { transform: [{ scale: 0.98 }] }]}>
          <LinearGradient colors={GLOSS} locations={[0, 0.6]} style={[StyleSheet.absoluteFill, { borderRadius: 999 }]} />
          <Text variant="labelButton" style={{ color: Y.ink }}>{c.cta}</Text>
        </Pressable>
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
function DropCard({ outcome, sheen, foil }: { outcome: Outcome; sheen?: Animated.Value; foil?: Animated.Value }) {
  const p = PAL[outcome];
  return (
    <View style={styles.card}>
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
        <View style={[styles.cardPill, { backgroundColor: p.pillBg }]}>
          <Icon name={p.icon} size={13} color={p.pillTx} />
          <Text style={[styles.cardPillTx, { color: p.pillTx }]}>{p.pill}</Text>
        </View>
      </View>
      {sheen && <Sheen t={sheen} />}
    </View>
  );
}

/** Diagonal light band that sweeps across the card once per 0→1. */
function Sheen({ t }: { t: Animated.Value }) {
  const tx = t.interpolate({ inputRange: [0, 1], outputRange: [-150, CW + 90] });
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', top: -CH * 0.4, left: 0, width: 80, height: CH * 1.8, transform: [{ translateX: tx }, { rotate: '22deg' }] }}>
      <LinearGradient colors={['rgba(255,255,255,0)', 'rgba(255,255,255,0.55)', 'rgba(255,255,255,0)']} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={StyleSheet.absoluteFill} />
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
  floor: { width: 180, height: 22, borderRadius: 999, backgroundColor: 'rgba(26,26,26,0.14)', filter: 'blur(10px)' } as ViewStyle,
});
