"""Reaction floats: one Lottie per emoji. Each file is what plays when someone taps that emoji in the picker.

A float is one small, half-see-through emoji that rises from the reaction button and fades (the same maths as
src/screens/events/reactions/motion.ts in the app). Each file holds three slightly different paths, as markers
'a', 'b' and 'c', so a fast run of taps doesn't look like a copy-paste stack. Pick one at random per tap.

Canvas 96 × 300 dp. Canvas point (64, 292) = the reaction button's top-centre; the float starts 6 dp above it.
Run:  python3 tools/reactions.py     (writes lottie/reactions/ff_reaction_*.json)
"""
from __future__ import annotations

import math
import os

from lottie import A, Doc, Node, Xf

HERE = os.path.dirname(__file__)
OUT = os.path.join(HERE, '..', 'lottie', 'reactions')

DUR = 1400.0  # ms, one float
RISE = 260.0  # dp
SIZE = 24.0  # dp, emoji on screen
PEAK = 85.0  # %, peak opacity
W, H = 96, 300
ANCHOR = (64.0, 292.0)  # button top-centre
SPAWN = (ANCHOR[0], ANCHOR[1] - 6.0)  # bottom-centre of the emoji at t = 0
IMG = 96  # px, embedded image (4× the 24 dp size)

EMOJI = [  # file key, image, glyph
    ('fire', 'fire.png', '🔥'),
    ('heart_eyes', 'heart-eyes.png', '😍'),
    ('wow', 'wow.png', '😮'),
    ('clap', 'clap.png', '👏'),
    ('money', 'money.png', '💸'),
]
# Three paths: drift (dp, + right), wobble (dp), phase (rad), base tilt r0 (deg), tilt phase (rad)
VARIANTS = {
    'a': dict(drift=-18.0, wobble=5.0, phase=0.0, r0=-6.0, phase2=1.0),
    'b': dict(drift=-8.0, wobble=6.0, phase=2.1, r0=8.0, phase2=3.3),
    'c': dict(drift=-26.0, wobble=4.0, phase=4.2, r0=-2.0, phase2=5.1),
}

TAU = math.pi * 2


def ease_out_back(x, s=1.4):
    return 1 + (s + 1) * (x - 1) ** 3 + s * (x - 1) ** 2


def ease_in_out(x):
    return 2 * x * x if x < 0.5 else 1 - (-2 * x + 2) ** 2 / 2


def fx(t, v):
    return v['drift'] * t ** 1.2 + v['wobble'] * (math.sin(TAU * 1.1 * t + v['phase']) - math.sin(v['phase']))


def fy(t):
    return -RISE * (0.6 * t + 0.4 * (1 - (1 - t) ** 2))


def fscale(t):
    ms = t * DUR
    if ms < 120:
        return 0.5 + 0.5 * ease_out_back(ms / 120)
    if t < 0.6:
        return 1.0
    return 1 - 0.15 * ease_in_out((t - 0.6) / 0.4)


def fopacity(t):
    ms = t * DUR
    if ms < 100:
        return PEAK * (1 - (1 - ms / 100) ** 2)
    if t < 0.45:
        return PEAK
    k = min(1.0, (t - 0.45) / 0.55)
    return PEAK * (1 - k * k)


def frot(t, v):
    return v['r0'] + 6 * math.sin(TAU * 0.9 * t + v['phase2'])


def float_node(name, aid, v, t0):
    """One float, living from t0 to t0 + DUR (ms) on the file's timeline."""
    lt = lambda ms: min(1.0, max(0.0, (ms - t0) / DUR))  # noqa: E731
    k = SIZE / IMG * 100  # image px → dp, in %
    cx, cy = SPAWN[0], SPAWN[1] - SIZE / 2  # the image's centre at t = 0
    win = dict(t0=t0, t1=t0 + DUR, breaks=(t0 + 100, t0 + 120, t0 + 0.45 * DUR, t0 + 0.6 * DUR))
    return Node(name, 'image', image=aid, ip=t0, op=t0 + DUR, xf=Xf(
        anchor=(IMG / 2, IMG / 2),
        pos=A(lambda ms: (cx + fx(lt(ms), v), cy + fy(lt(ms))), 'pos', **win),
        scale=A(lambda ms: (k * fscale(lt(ms)), k * fscale(lt(ms))), 'scale', **win),
        rot=A(lambda ms: frot(lt(ms), v), 'rot', **win),
        opacity=A(lambda ms: fopacity(lt(ms)), 'opacity', **win),
    ))


def build(key, img, glyph):
    doc = Doc(f'Reaction float · {glyph}', W, H, DUR * len(VARIANTS))
    aid = doc.image_asset(f'emoji_{key}', os.path.join(HERE, 'emoji', img), IMG, IMG)
    nodes = []
    for i, (m, v) in enumerate(VARIANTS.items()):
        t0 = i * DUR
        doc.marker(m, t0, t0 + DUR)
        nodes.append(float_node(f'{glyph} float {m} (replace: asset "{aid}")', aid, v, t0))
    path = os.path.join(OUT, f'ff_reaction_{key}.json')
    doc.save(nodes, path)
    print(f'ff_reaction_{key}.json  {W}×{H}  3 × {DUR:.0f} ms  {os.path.getsize(path) // 1024} KB')


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for e in EMOJI:
        build(*e)
