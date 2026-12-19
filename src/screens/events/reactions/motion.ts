/**
 * Reaction float: one emoji that rises from the reaction button and fades.
 * Small, half-see-through and quick, so a room full of people tapping reads as a soft stream
 * beside the button. Nothing covers the page.
 *
 * Same maths as the Flutter handoff (handoff/flutter-motion: tools/reactions.py, dart/reaction_float.dart).
 * Units: pt and ms. t = progress 0 → 1 over DURATION.
 */
import { emoji, type EmojiName } from '../../../assets/images';

export const REACTION = {
  /** One float, spawn to gone. */
  duration: 1400,
  /** How far it rises (pt). */
  rise: 260,
  /** Emoji size for your own taps (pt). */
  size: 24,
  /** Emoji size and opacity factor for other people's reactions. */
  ambientSize: 20,
  ambientOpacity: 0.75,
  /** Peak opacity. */
  peak: 0.85,
  /** Spawn point: this far above the button's top edge, centred, with ± jitter on x. */
  spawnAbove: 6,
  jitterX: 6,
  /** Cap on floats alive at once; the oldest goes first. */
  maxAlive: 14,
  /** Other people's reactions: one every 350–1200 ms. */
  ambientEvery: [350, 1200] as const,
  /** Picker closes after this long without a tap. */
  pickerIdle: 4000,
} as const;

export type ReactionKind = EmojiName;
export const REACTIONS: { kind: ReactionKind; glyph: string; label: string }[] = [
  { kind: 'fire', glyph: '🔥', label: 'Fire' },
  { kind: 'heartEyes', glyph: '😍', label: 'Love it' },
  { kind: 'wow', glyph: '😮', label: 'Wow' },
  { kind: 'clap', glyph: '👏', label: 'Clap' },
  { kind: 'money', glyph: '💸', label: 'Money' },
];
export const reactionImage = (k: ReactionKind) => emoji[k];

/** Per-float randomness. Every float takes a slightly different path. */
export interface FloatParams {
  drift: number; // pt, total sideways drift (negative = left, away from the screen edge)
  wobble: number; // pt, sine sway amplitude
  phase: number; // rad
  r0: number; // deg, base tilt
  phase2: number; // rad, tilt sway phase
  jitter: number; // pt, spawn x offset
}
const rnd = (a: number, b: number) => a + Math.random() * (b - a);
export function randomParams(): FloatParams {
  return { drift: rnd(-26, -8), wobble: rnd(4, 7), phase: rnd(0, Math.PI * 2), r0: rnd(-10, 10), phase2: rnd(0, Math.PI * 2), jitter: rnd(-REACTION.jitterX, REACTION.jitterX) };
}

const TAU = Math.PI * 2;
const clamp01 = (v: number) => Math.min(1, Math.max(0, v));
const easeOutBack = (x: number, s = 1.4) => 1 + (s + 1) * (x - 1) ** 3 + s * (x - 1) ** 2;
const easeOutQuad = (x: number) => 1 - (1 - x) ** 2;
const easeInQuad = (x: number) => x * x;
const easeInOut = (x: number) => (x < 0.5 ? 2 * x * x : 1 - (-2 * x + 2) ** 2 / 2);

/** Position relative to the spawn point (pt). y is up-negative. */
export function floatX(t: number, p: FloatParams) {
  return p.drift * t ** 1.2 + p.wobble * (Math.sin(TAU * 1.1 * t + p.phase) - Math.sin(p.phase));
}
export function floatY(t: number) {
  return -REACTION.rise * (0.6 * t + 0.4 * (1 - (1 - t) ** 2));
}
/** 0.5 → 1 with a small overshoot in the first 120 ms, holds, then settles to 0.85 over the last 40 %. */
export function floatScale(t: number) {
  const ms = t * REACTION.duration;
  if (ms < 120) return 0.5 + 0.5 * easeOutBack(ms / 120);
  if (t < 0.6) return 1;
  return 1 - 0.15 * easeInOut((t - 0.6) / 0.4);
}
/** 0 → peak in 100 ms, holds to 45 %, then eases out to 0. */
export function floatOpacity(t: number, peak: number = REACTION.peak) {
  const ms = t * REACTION.duration;
  if (ms < 100) return peak * easeOutQuad(ms / 100);
  if (t < 0.45) return peak;
  return peak * (1 - easeInQuad(clamp01((t - 0.45) / 0.55)));
}
/** Tilt in degrees: a base tilt plus a slow sway. */
export function floatRotation(t: number, p: FloatParams) {
  return p.r0 + 6 * Math.sin(TAU * 0.9 * t + p.phase2);
}

/** Sample a curve for Animated.interpolate (native driver friendly). */
export const SAMPLES = 36;
export const SAMPLE_T: number[] = (() => {
  // dense in the first 120 ms where the pop-in happens, even after
  const head = [0, 0.015, 0.03, 0.045, 0.06, 0.075, 0.0857];
  const rest = Array.from({ length: SAMPLES - head.length }, (_, i) => 0.1 + (0.9 * i) / (SAMPLES - head.length - 1));
  return [...head, ...rest];
})();
export const sample = (fn: (t: number) => number) => SAMPLE_T.map(fn);
