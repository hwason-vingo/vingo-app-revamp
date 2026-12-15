// Keyframe helpers for the "You bagged it!" entrance. The whole entrance runs off one clock, `t`,
// counted in milliseconds from 0 to END (Figma Dev handoff, section 06 · "You bagged it · motion spec").
import React from 'react';
import { Animated, Easing, View } from 'react-native';

/** When the buttons appear and the screen becomes interactive. */
export const READY_AT = 5270;
/** Where the clock stops. Every keyframe must be at or before this. */
export const END = 7900;

export type Key = [ms: number, value: number];
const soft = Easing.inOut(Easing.quad);

/** Keyframes on the clock; the easing applies to each segment. */
export const kf = (t: Animated.Value, keys: Key[], easing: (n: number) => number = soft) =>
  t.interpolate({ inputRange: keys.map((k) => k[0]), outputRange: keys.map((k) => k[1]), easing, extrapolate: 'clamp' });
export const turn = (t: Animated.Value, keys: Key[]) =>
  t.interpolate({ inputRange: keys.map((k) => k[0]), outputRange: keys.map((k) => `${k[1]}deg`), easing: soft, extrapolate: 'clamp' });
/** Visible only between two moments. */
export const during = (t: Animated.Value, from: number, to?: number) =>
  kf(t, [...(from > 0 ? ([[from - 1, 0]] as Key[]) : []), [from, 1], ...(to ? ([[to - 1, 1], [to, 0]] as Key[]) : [[END, 1] as Key])], Easing.linear);

/** Rays pulled into the card while it charges. */
export function Rays({ t, cx, cy, u, color = '#E9C25A' }: { t: Animated.Value; cx: number; cy: number; u: number; color?: string }) {
  return (
    <>
      {[-38, 205, 20, 150, -80, 250, 98, -20, 185, 60].map((deg, i) => {
        const at = 380 + i * 62;
        return (
          <View key={i} style={{ position: 'absolute', left: cx, top: cy, width: 0, height: 0, transform: [{ rotate: `${deg}deg` }] }}>
            <Animated.View style={{ position: 'absolute', left: 0, top: -4 * u, width: 34 * u, height: 8 * u, borderRadius: 4 * u, backgroundColor: color, opacity: during(t, at, at + 200),
              transform: [{ translateX: kf(t, [[at, 135 * u], [at + 200, 40 * u]], Easing.in(Easing.quad)) }, { scaleX: kf(t, [[at, 0.25], [at + 110, 1.1], [at + 200, 0.5]]) }] }} />
          </View>
        );
      })}
    </>
  );
}

/** Chips thrown out from a point: the small burst when the paid icon lands. */
export function Chips({ t, at, life, cx, cy, reach, size, count, colors = ['#FFFFFF', '#E2BC5C'] }:
  { colors?: [string, string]; t: Animated.Value; at: number; life: number; cx: number; cy: number; reach: number; size: number; count: number }) {
  const out = Easing.out(Easing.cubic);
  return (
    <>
      {Array.from({ length: count }, (_, i) => {
        const a = (i / count) * Math.PI * 2 + 0.4;
        const d = reach * [1, 0.78, 1.12][i % 3];
        const s = size * [1, 0.45, 0.7, 0.35][i % 4];
        return (
          <Animated.View
            key={i}
            style={{
              position: 'absolute', left: cx - s / 2, top: cy - s / 2, width: s, height: s * (i % 2 ? 1 : 0.6), borderRadius: s * 0.25, backgroundColor: colors[i % 3 ? 1 : 0],
              opacity: kf(t, [[at - 1, 0], [at, 1], [at + life * 0.6, 1], [at + life, 0]], Easing.linear),
              transform: [
                { translateX: kf(t, [[at, Math.cos(a) * d * 0.35], [at + life, Math.cos(a) * d]], out) },
                { translateY: kf(t, [[at, Math.sin(a) * d * 0.35], [at + life, Math.sin(a) * d]], out) },
                { rotate: turn(t, [[at, i * 40], [at + life, i * 40 + 160]]) },
              ],
            }}
          />
        );
      })}
    </>
  );
}
