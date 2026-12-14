// Shared motion pieces for the end-of-bid result screens (Freebie Friday).
import React, { useEffect, useMemo, useRef } from 'react';
import { Animated, Easing, Platform, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import Svg, { Defs, G, Path, RadialGradient, Stop, Circle } from 'react-native-svg';
import { LinearGradient } from 'expo-linear-gradient';

export const ND = Platform.OS !== 'web';

/** Figma brand tokens (variables in the Vingo file). The app theme still carries the older purple brand. */
export const Y = {
  y100: '#FFF4BF', y200: '#FFE97F', y500: '#FFDA2A', y600: '#D1B322', y700: '#997400',
  g500: '#0ACE82', r500: '#FF4C36',
  ink: '#1A1A1A', ink2: '#5E5E5E', ink3: '#8C8C8C', line: '#D1D1D1',
  bg: '#FFFFFF', bg2: '#F2F2F2', bg3: '#E8E8E8',
} as const;

/** Timing helper: a 0→1 value that runs once after `delay`, with an easing. */
export function useTimeline(delay: number, duration: number, easing = Easing.out(Easing.cubic)) {
  const v = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    const a = Animated.timing(v, { toValue: 1, duration, delay, easing, useNativeDriver: ND });
    a.start();
    return () => a.stop();
    // run once on mount: parents re-render (live countdown) and must not restart the timeline
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  return v;
}

/** Spring 0→1 after `delay`. */
export function usePop(delay: number, friction = 5, tension = 120) {
  const v = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    const t = setTimeout(() => Animated.spring(v, { toValue: 1, friction, tension, useNativeDriver: ND }).start(), delay);
    return () => clearTimeout(t);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  return v;
}

/** Endless 0→1 loop. */
export function useLoop(duration: number, delay = 0, easing = Easing.linear) {
  const v = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    let loop: Animated.CompositeAnimation | undefined;
    const t = setTimeout(() => {
      loop = Animated.loop(Animated.timing(v, { toValue: 1, duration, easing, useNativeDriver: ND }));
      loop.start();
    }, delay);
    return () => { clearTimeout(t); loop?.stop(); };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  return v;
}

/** Fade + rise in. */
export function Rise({ delay, children, style, dy = 18 }: { delay: number; children: React.ReactNode; style?: StyleProp<ViewStyle>; dy?: number }) {
  const t = useTimeline(delay, 520);
  return (
    <Animated.View style={[style, { opacity: t, transform: [{ translateY: t.interpolate({ inputRange: [0, 1], outputRange: [dy, 0] }) }] }]}>
      {children}
    </Animated.View>
  );
}

// ───────────────────────── sunburst rays ─────────────────────────
export function Rays({ size, color = Y.y500, count = 14, opacity = 0.55, spin, appear }: {
  size: number; color?: string; count?: number; opacity?: number; spin?: Animated.Value; appear?: Animated.Value;
}) {
  const r = size / 2;
  const paths = useMemo(() => {
    const out: string[] = [];
    const w = (Math.PI * 2) / count / 2.4;
    for (let i = 0; i < count; i++) {
      const a = (i / count) * Math.PI * 2;
      const x1 = r + Math.cos(a - w) * r, y1 = r + Math.sin(a - w) * r;
      const x2 = r + Math.cos(a + w) * r, y2 = r + Math.sin(a + w) * r;
      out.push(`M${r},${r} L${x1.toFixed(1)},${y1.toFixed(1)} A${r},${r} 0 0 1 ${x2.toFixed(1)},${y2.toFixed(1)} Z`);
    }
    return out;
  }, [count, r]);
  const rot = spin ? spin.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '360deg'] }) : '0deg';
  const sc = appear ? appear.interpolate({ inputRange: [0, 1], outputRange: [0.4, 1] }) : 1;
  return (
    <Animated.View pointerEvents="none" style={{ width: size, height: size, opacity: appear ?? 1, transform: [{ rotate: rot as any }, { scale: sc as any }] }}>
      <Svg width={size} height={size}>
        <Defs>
          <RadialGradient id="rayfade" cx="50%" cy="50%" r="50%">
            <Stop offset="0" stopColor={color} stopOpacity={opacity} />
            <Stop offset="0.55" stopColor={color} stopOpacity={opacity * 0.45} />
            <Stop offset="1" stopColor={color} stopOpacity={0} />
          </RadialGradient>
        </Defs>
        <G>{paths.map((d, i) => <Path key={i} d={d} fill="url(#rayfade)" />)}</G>
      </Svg>
    </Animated.View>
  );
}

/** Soft radial glow. */
export function Glow({ size, color = Y.y500, opacity = 0.6 }: { size: number; color?: string; opacity?: number }) {
  return (
    <Svg width={size} height={size} pointerEvents="none">
      <Defs>
        <RadialGradient id={`glow${size}`} cx="50%" cy="50%" r="50%">
          <Stop offset="0" stopColor={color} stopOpacity={opacity} />
          <Stop offset="1" stopColor={color} stopOpacity={0} />
        </RadialGradient>
      </Defs>
      <Circle cx={size / 2} cy={size / 2} r={size / 2} fill={`url(#glow${size})`} />
    </Svg>
  );
}

// ───────────────────────── sparkles ─────────────────────────
const STAR = 'M12 0 C13 7 17 11 24 12 C17 13 13 17 12 24 C11 17 7 13 0 12 C7 11 11 7 12 0 Z';
export function Sparkle({ x, y, size, color, delay, period = 1600 }: { x: number; y: number; size: number; color: string; delay: number; period?: number }) {
  const t = useLoop(period, delay, Easing.inOut(Easing.sin));
  const s = t.interpolate({ inputRange: [0, 0.35, 0.7, 1], outputRange: [0, 1, 0.6, 0] });
  const rot = t.interpolate({ inputRange: [0, 1], outputRange: ['0deg', '90deg'] });
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', left: x - size / 2, top: y - size / 2, width: size, height: size, opacity: s, transform: [{ scale: s }, { rotate: rot }] }}>
      <Svg width={size} height={size} viewBox="0 0 24 24"><Path d={STAR} fill={color} /></Svg>
    </Animated.View>
  );
}

/** Thin light streaks that shoot across diagonally (ref: badge unlock). */
export function Streak({ x, y, len, delay, period = 2200, color = Y.y500 }: { x: number; y: number; len: number; delay: number; period?: number; color?: string }) {
  const t = useLoop(period, delay, Easing.out(Easing.quad));
  const tx = t.interpolate({ inputRange: [0, 1], outputRange: [-60, 90] });
  const op = t.interpolate({ inputRange: [0, 0.15, 0.6, 1], outputRange: [0, 1, 0.5, 0] });
  return (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', left: x, top: y, width: len, height: 2, opacity: op, transform: [{ rotate: '-38deg' }, { translateX: tx }] }}>
      <LinearGradient colors={['rgba(255,218,42,0)', color, 'rgba(255,255,255,0.9)']} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={StyleSheet.absoluteFill} />
    </Animated.View>
  );
}

// ───────────────────────── smoke puffs ─────────────────────────
export function Puffs({ cx, cy, start, spread = 70 }: { cx: number; cy: number; start: number; spread?: number }) {
  const P = [[-1, 0.9, 30], [-0.5, 1.1, 38], [0, 1.25, 44], [0.5, 1.1, 38], [1, 0.9, 30]];
  return (
    <>
      {P.map(([dx, k, s], i) => <Puff key={i} x={cx + dx * spread * 0.55} y={cy} size={s} k={k} delay={start + i * 40} />)}
    </>
  );
}
function Puff({ x, y, size, k, delay }: { x: number; y: number; size: number; k: number; delay: number }) {
  const t = useTimeline(delay, 900, Easing.out(Easing.quad));
  const sc = t.interpolate({ inputRange: [0, 0.3, 1], outputRange: [0.2, k, k * 1.35] });
  const op = t.interpolate({ inputRange: [0, 0.2, 0.7, 1], outputRange: [0, 0.95, 0.6, 0] });
  const ty = t.interpolate({ inputRange: [0, 1], outputRange: [0, -14] });
  return <Animated.View pointerEvents="none" style={{ position: 'absolute', left: x - size / 2, top: y - size / 2, width: size, height: size, borderRadius: size, backgroundColor: '#FFFFFF', opacity: op, transform: [{ translateY: ty }, { scale: sc }] }} />;
}

// ───────────────────────── confetti (with gravity) ─────────────────────────
const CONF = [Y.y500, Y.g500, Y.r500, '#5A8CFF', '#FF8CC8', Y.y200];
export function Confetti({ cx, cy, count = 34, delay = 0, power = 1, colors = CONF }: { cx: number; cy: number; count?: number; delay?: number; power?: number; colors?: readonly string[] }) {
  const parts = useMemo(() => Array.from({ length: count }, (_, i) => {
    const a = -Math.PI / 2 + ((i / count) - 0.5) * Math.PI * 1.7 + ((i * 37) % 10) / 40;
    const v = (150 + ((i * 53) % 110)) * power;
    return { vx: Math.cos(a) * v, vy: Math.sin(a) * v, w: 6 + (i % 3) * 2, h: 10 + (i % 2) * 5, c: colors[i % colors.length], spin: (i % 2 ? 1 : -1) * (360 + (i * 47) % 540), round: i % 5 === 0 };
  }), [count, power, colors]);
  return <>{parts.map((p, i) => <Bit key={i} p={p} cx={cx} cy={cy} delay={delay + (i % 6) * 18} />)}</>;
}
function Bit({ p, cx, cy, delay }: { p: any; cx: number; cy: number; delay: number }) {
  const t = useTimeline(delay, 1900, Easing.linear);
  const G = 420;
  const steps = [0, 0.2, 0.4, 0.6, 0.8, 1];
  const tx = t.interpolate({ inputRange: steps, outputRange: steps.map((s) => p.vx * (1 - Math.pow(1 - s, 2)) * 1.1) });
  const ty = t.interpolate({ inputRange: steps, outputRange: steps.map((s) => p.vy * s * 1.4 + G * s * s) });
  const rot = t.interpolate({ inputRange: [0, 1], outputRange: ['0deg', `${p.spin}deg`] });
  const op = t.interpolate({ inputRange: [0, 0.05, 0.75, 1], outputRange: [0, 1, 1, 0] });
  return <Animated.View pointerEvents="none" style={{ position: 'absolute', left: cx, top: cy, width: p.round ? p.w + 2 : p.w, height: p.round ? p.w + 2 : p.h, borderRadius: p.round ? 10 : 2, backgroundColor: p.c, opacity: op, transform: [{ translateX: tx }, { translateY: ty }, { rotate: rot }] }} />;
}

/** Slow floating motes (in-line state). */
export function Motes({ w, h, color = Y.y500 }: { w: number; h: number; color?: string }) {
  const M = useMemo(() => Array.from({ length: 10 }, (_, i) => ({ x: (i * 71) % w, s: 4 + (i % 3) * 3, d: i * 380, p: 4200 + (i % 4) * 700 })), [w]);
  return <>{M.map((m, i) => <Mote key={i} {...m} h={h} color={color} />)}</>;
}
function Mote({ x, s, d, p, h, color }: { x: number; s: number; d: number; p: number; h: number; color: string }) {
  const t = useLoop(p, d);
  const ty = t.interpolate({ inputRange: [0, 1], outputRange: [h, h * 0.15] });
  const op = t.interpolate({ inputRange: [0, 0.2, 0.8, 1], outputRange: [0, 0.8, 0.5, 0] });
  return <Animated.View pointerEvents="none" style={{ position: 'absolute', left: x, top: 0, width: s, height: s, borderRadius: s, backgroundColor: color, opacity: op, transform: [{ translateY: ty }] }} />;
}
