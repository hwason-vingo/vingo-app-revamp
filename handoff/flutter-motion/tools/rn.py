"""Exact ports of the React Native Animated maths the app uses (react-native 0.8x, Libraries/Animated).

Everything the Lottie files and motion-spec.json contain is evaluated with these functions, so the
exported curves are the same numbers the app computes on device. Times are in milliseconds.
"""
from __future__ import annotations

import math
from dataclasses import dataclass
from typing import Callable, Sequence

Curve = Callable[[float], float]


# ───────────────────────── Easing (Libraries/Animated/Easing.js) ─────────────────────────
def linear(t: float) -> float:
    return t


def quad(t: float) -> float:
    return t * t


def cubic(t: float) -> float:
    return t * t * t


def sin_(t: float) -> float:
    return 1 - math.cos(t * math.pi / 2)


def back(s: float = 1.70158) -> Curve:
    return lambda t: t * t * ((s + 1) * t - s)


def bezier(x1: float, y1: float, x2: float, y2: float) -> Curve:
    """CSS cubic-bezier, solved like Libraries/Animated/bezier.js (Newton + bisection)."""

    def a(a1, a2):
        return 1.0 - 3.0 * a2 + 3.0 * a1

    def b(a1, a2):
        return 3.0 * a2 - 6.0 * a1

    def c(a1):
        return 3.0 * a1

    def calc(t, a1, a2):
        return ((a(a1, a2) * t + b(a1, a2)) * t + c(a1)) * t

    def slope(t, a1, a2):
        return 3.0 * a(a1, a2) * t * t + 2.0 * b(a1, a2) * t + c(a1)

    def t_for_x(x):
        t = x
        for _ in range(8):
            s = slope(t, x1, x2)
            if abs(s) < 1e-7:
                break
            t -= (calc(t, x1, x2) - x) / s
        lo, hi = 0.0, 1.0
        if not (0 <= t <= 1) or abs(calc(t, x1, x2) - x) > 1e-7:
            t = x
            for _ in range(60):
                v = calc(t, x1, x2)
                if abs(v - x) < 1e-9:
                    break
                if v < x:
                    lo = t
                else:
                    hi = t
                t = (lo + hi) / 2
        return t

    def f(x):
        if x <= 0:
            return 0.0
        if x >= 1:
            return 1.0
        return calc(t_for_x(x), y1, y2)

    return f


def ease_in(f: Curve) -> Curve:
    return f


def ease_out(f: Curve) -> Curve:
    return lambda t: 1 - f(1 - t)


def ease_in_out(f: Curve) -> Curve:
    return lambda t: f(t * 2) / 2 if t < 0.5 else 1 - f((1 - t) * 2) / 2


EASE = bezier(0.42, 0, 1, 1)  # Easing.ease
DEFAULT_TIMING = ease_in_out(EASE)  # Animated.timing default easing

# Named curves used in the app → (python curve, Flutter equivalent, cubic-bezier approximation or None)
CURVES: dict[str, Curve] = {
    'linear': linear,
    'easeInQuad': quad,
    'easeOutQuad': ease_out(quad),
    'easeInOutQuad': ease_in_out(quad),
    'easeInCubic': cubic,
    'easeOutCubic': ease_out(cubic),
    'easeInOutCubic': ease_in_out(cubic),
    'easeInOutSine': ease_in_out(sin_),
    'easeOutBack(1.3)': ease_out(back(1.3)),
    'easeOutBack(1.25)': ease_out(back(1.25)),
    'cubicBezier(0.2,0.8,0.2,1)': bezier(0.2, 0.8, 0.2, 1),
    'rnDefaultTiming': DEFAULT_TIMING,
}


# ───────────────────────── interpolate (AnimatedInterpolation.js) ─────────────────────────
def interpolate(x: float, inp: Sequence[float], out: Sequence[float], easing: Curve = linear,
                extrapolate: str = 'extend') -> float:
    """Piecewise interpolation; `easing` applies to each segment, like RN."""
    i = 1
    while i < len(inp) - 1 and inp[i] < x:
        i += 1
    i -= 1
    a, b = inp[i], inp[i + 1]
    oa, ob = out[i], out[i + 1]
    r = x
    if r < a and extrapolate == 'clamp':
        r = a
    if r > b and extrapolate == 'clamp':
        r = b
    if a == b:
        return oa if x <= a else ob
    r = (r - a) / (b - a)
    r = easing(r)
    return oa + r * (ob - oa)


def kf(keys: Sequence[tuple[float, float]], easing: Curve = ease_in_out(quad)) -> Callable[[float], float]:
    """motion.tsx `kf`: keyframes on the clock, clamped, eased per segment (default easeInOutQuad)."""
    inp = [k[0] for k in keys]
    out = [k[1] for k in keys]
    return lambda t: interpolate(t, inp, out, easing, 'clamp')


def during(start: float, end: float | None = None, END: float = 7900) -> Callable[[float], float]:
    """motion.tsx `during`: 1 between two moments, with 1 ms linear edges."""
    keys: list[tuple[float, float]] = []
    if start > 0:
        keys.append((start - 1, 0))
    keys.append((start, 1))
    if end:
        keys += [(end - 1, 1), (end, 0)]
    else:
        keys.append((END, 1))
    return kf(keys, linear)


# ───────────────────────── springs (SpringConfig.js + SpringAnimation.js) ─────────────────────────
def stiffness_from_origami(o: float) -> float:
    return (o - 30) * 3.62 + 194 if o else 0


def damping_from_origami(o: float) -> float:
    return (o - 8) * 3 + 25 if o else 0


def from_bounciness_and_speed(bounciness: float, speed: float) -> tuple[float, float]:
    def normalize(v, s, e):
        return (v - s) / (e - s)

    def project_normal(n, s, e):
        return s + n * (e - s)

    def lin(t, s, e):
        return t * e + (1 - t) * s

    def quad_out(t, s, e):
        return lin(2 * t - t * t, s, e)

    def b3f1(x):
        return 0.0007 * x ** 3 - 0.031 * x ** 2 + 0.64 * x + 1.28

    def b3f2(x):
        return 0.000044 * x ** 3 - 0.006 * x ** 2 + 0.36 * x + 2

    def b3f3(x):
        return 0.00000045 * x ** 3 - 0.000332 * x ** 2 + 0.1078 * x + 5.84

    def b3_nobounce(tension):
        if tension <= 18:
            return b3f1(tension)
        if tension <= 44:
            return b3f2(tension)
        return b3f3(tension)

    b = normalize(bounciness / 1.7, 0, 20)
    b = project_normal(b, 0, 0.8)
    s = normalize(speed / 1.7, 0, 20)
    bouncy_tension = project_normal(s, 0.5, 200)
    bouncy_friction = quad_out(b, b3_nobounce(bouncy_tension), 0.01)
    return stiffness_from_origami(bouncy_tension), damping_from_origami(bouncy_friction)


@dataclass
class Spring:
    """A RN Animated.spring, resolved to stiffness / damping / mass."""
    stiffness: float
    damping: float
    mass: float = 1.0
    source: str = ''  # how it was written in the app, e.g. "friction 7, tension 120"
    rest_displacement: float = 0.001
    rest_speed: float = 0.001

    @staticmethod
    def origami(friction: float = 7, tension: float = 40) -> 'Spring':
        return Spring(stiffness_from_origami(tension), damping_from_origami(friction), 1,
                      f'friction {friction}, tension {tension}')

    @staticmethod
    def bounciness(bounciness: float = 8, speed: float = 12) -> 'Spring':
        k, c = from_bounciness_and_speed(bounciness, speed)
        return Spring(k, c, 1, f'bounciness {bounciness}, speed {speed}')

    @staticmethod
    def physical(stiffness: float = 100, damping: float = 10, mass: float = 1) -> 'Spring':
        return Spring(stiffness, damping, mass, f'stiffness {stiffness}, damping {damping}, mass {mass}')

    @property
    def zeta(self) -> float:
        return self.damping / (2 * math.sqrt(self.stiffness * self.mass))

    def position(self, t_ms: float, frm: float, to: float, v0: float = 0.0) -> tuple[float, float]:
        """Analytic solution used by SpringAnimation.onUpdate. Returns (position, velocity)."""
        t = max(0.0, t_ms) / 1000
        c, m, k = self.damping, self.mass, self.stiffness
        v = -v0
        x0 = to - frm
        zeta = c / (2 * math.sqrt(k * m))
        w0 = math.sqrt(k / m)
        w1 = w0 * math.sqrt(1.0 - zeta * zeta) if zeta < 1 else 0
        if zeta < 1:
            env = math.exp(-zeta * w0 * t)
            pos = to - env * ((v + zeta * w0 * x0) / w1 * math.sin(w1 * t) + x0 * math.cos(w1 * t))
            vel = zeta * w0 * env * (math.sin(w1 * t) * (v + zeta * w0 * x0) / w1 + x0 * math.cos(w1 * t)) - env * (
                math.cos(w1 * t) * (v + zeta * w0 * x0) - w1 * x0 * math.sin(w1 * t))
        else:
            env = math.exp(-w0 * t)
            pos = to - env * (x0 + (v + w0 * x0) * t)
            vel = env * (v * (t * w0 - 1) + t * x0 * (w0 * w0))
        return pos, vel

    def settle_ms(self, frm: float, to: float, frame_ms: float = 1000 / 60) -> float:
        """When RN stops the spring: |v| <= restSpeed and |x - to| <= restDisplacement (checked per frame)."""
        t = 0.0
        while t < 20000:
            t += frame_ms
            p, v = self.position(t, frm, to)
            if abs(v) <= self.rest_speed and abs(to - p) <= self.rest_displacement:
                return t
        return t

    def fn(self, start_ms: float, frm: float = 0, to: float = 1) -> Callable[[float], float]:
        """Value over the clock: `frm` before start, spring after, snapped to `to` once RN would stop it."""
        end = start_ms + self.settle_ms(frm, to)

        def f(t: float) -> float:
            if t <= start_ms:
                return frm
            if t >= end:
                return to
            return self.position(t - start_ms, frm, to)[0]

        f.end_ms = end  # type: ignore[attr-defined]
        return f


def timing(start_ms: float, duration: float, easing: Curve, frm: float = 0, to: float = 1) -> Callable[[float], float]:
    """Animated.timing from `frm` to `to` starting at `start_ms` (delay already added)."""

    def f(t: float) -> float:
        if t <= start_ms:
            return frm
        if t >= start_ms + duration:
            return to
        return frm + easing((t - start_ms) / duration) * (to - frm)

    f.end_ms = start_ms + duration  # type: ignore[attr-defined]
    return f


def loop(start_ms: float, period: float, easing: Curve = linear) -> Callable[[float], float]:
    """fx.tsx useLoop: 0→1 over `period` with `easing`, restarting at 0, first run at `start_ms`."""

    def f(t: float) -> float:
        if t <= start_ms:
            return 0.0
        return easing(((t - start_ms) % period) / period)

    return f
