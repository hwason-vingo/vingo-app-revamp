"""Reactions on the live-drop PDP, as Lottie files. Values are 1:1 with the app on `main`
(lib/vingo/bid/reactions.dart: ReactionMotion, ReactionPicker, _PickerEmoji, ReactionButton).

  ff_reaction_<emoji>.json   one float per tap. Markers:
                               a, b, c                  your tap: 46 pt, fully opaque, soft shadow
                               ambient_a, _b, _c        someone else's: 24 pt, 70 % opacity
                             Canvas 150 × 420 dp. Canvas point (76, 418) = the reaction button's top-centre.
  ff_reaction_picker.json    the picker over the PDP, full screen 402 × 874. Markers: open, close.

Run:  python3 tools/reactions.py     (writes lottie/reactions/)
"""
from __future__ import annotations

import math
import os

from PIL import Image, ImageFilter

import rn
from draw import css_shadows
from lottie import A, Doc, Node, Xf, ellipse, fill, group, path, rect, stroke

HERE = os.path.dirname(__file__)
OUT = os.path.join(HERE, '..', 'lottie', 'reactions')
EMOJI_DIR = os.path.join(HERE, 'emoji')
BAKED = os.path.join(HERE, 'emoji', 'baked')

# ───────────────────────── ReactionMotion (main) ─────────────────────────
DUR = 1800.0  # ms
RISE = 360.0  # dp
SIZE = 46.0  # dp box, your tap (glyph = 0.92 × box)
AMBIENT_SIZE = 24.0
AMBIENT_OPACITY = 0.7
PEAK = 100.0  # %
SPAWN_ABOVE = 6.0
GLYPH = 0.92
SHADOW = dict(alpha=0x40 / 255, blur_radius=8.0, dy=3.0)  # Shadow(Color(0x40000000), blurRadius 8, offset (0, 3))

W, H = 150, 420
ANCHOR = (76.0, 418.0)  # button top-centre on the canvas
O = (ANCHOR[0], ANCHOR[1] - SPAWN_ABOVE)

EMOJI = [('fire', 'fire.png', '🔥'), ('heart_eyes', 'heart-eyes.png', '😍'), ('wow', 'wow.png', '😮'),
         ('clap', 'clap.png', '👏'), ('money', 'money.png', '💸')]
VARIANTS = {  # FloatPath: drift, wobble, phase, r0, phase2 (random per float in the app; three fixed picks here)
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
    """Pops in at the button (0.6 → 1 in 160 ms), then shrinks steadily to half as it climbs."""
    ms = t * DUR
    if ms < 160:
        return 0.6 + 0.4 * ease_out_back(ms / 160)
    return 1 - 0.5 * ease_in_out(min(1.0, max(0.0, (ms - 160) / (DUR - 160))))


def fopacity(t, top):
    ms = t * DUR
    if ms < 100:
        k = ms / 100
        return top * (1 - (1 - k) ** 2)
    if t < 0.6:
        return top
    k = min(1.0, (t - 0.6) / 0.4)
    return top * (1 - k * k)


def frot(t, v):
    return v['r0'] + 6 * math.sin(TAU * 0.9 * t + v['phase2'])


# ───────────────────────── images ─────────────────────────
PX = 4  # px per dp in the embedded images
PAD = 14.0  # dp around the glyph for the shadow


def baked(img):
    """Emoji glyph (SIZE × 0.92) with the app's text shadow baked in, on a (glyph + 2·PAD) square."""
    os.makedirs(BAKED, exist_ok=True)
    out = os.path.join(BAKED, img)
    g = round(SIZE * GLYPH * PX)
    box = round((SIZE * GLYPH + 2 * PAD) * PX)
    art = Image.open(os.path.join(EMOJI_DIR, img)).convert('RGBA')  # Noto Color Emoji, 216 px
    art = art.resize((g, g), Image.LANCZOS)
    canvas = Image.new('RGBA', (box, box), (0, 0, 0, 0))
    off = (box - g) // 2
    a = Image.new('L', (box, box), 0)
    a.paste(art.getchannel('A'), (off, off + round(SHADOW['dy'] * PX)))
    sigma = (SHADOW['blur_radius'] * 0.57735 + 0.5) * PX  # Flutter: blurRadius → sigma
    a = a.filter(ImageFilter.GaussianBlur(sigma)).point(lambda v: round(v * SHADOW['alpha']))
    canvas.putalpha(a)
    canvas.alpha_composite(art, (off, off))
    canvas.save(out, optimize=True)
    return out, box


def plain(img, dp):
    os.makedirs(BAKED, exist_ok=True)
    out = os.path.join(BAKED, f'{dp:g}_{img}')
    art = Image.open(os.path.join(EMOJI_DIR, img)).convert('RGBA').resize((round(dp * PX), round(dp * PX)), Image.LANCZOS)
    art.save(out, optimize=True)
    return out


# ───────────────────────── floats ─────────────────────────
def float_node(name, aid, box_px, v, t0, size, top):
    lt = lambda ms: min(1.0, max(0.0, (ms - t0) / DUR))  # noqa: E731
    k = 100 / PX * size / SIZE  # % so the glyph is size × 0.92 dp
    win = dict(t0=t0, t1=t0 + DUR, breaks=(t0 + 100, t0 + 160, t0 + 0.6 * DUR))
    # Flutter: the size × size box's top-left is (o.x − size/2 + x, o.y − size + y); scale + tilt about its centre.
    return Node(name, 'image', image=aid, ip=t0, op=t0 + DUR, xf=Xf(
        anchor=(box_px / 2, box_px / 2),
        pos=A(lambda ms: (O[0] + fx(lt(ms), v), O[1] - size / 2 + fy(lt(ms))), 'pos', **win),
        scale=A(lambda ms: (k * fscale(lt(ms)),) * 2, 'scale', **win),
        rot=A(lambda ms: frot(lt(ms), v), 'rot', **win),
        opacity=A(lambda ms: fopacity(lt(ms), top), 'opacity', **win),
    ))


def build_float(key, img, glyph):
    segs = [(m, SIZE, PEAK) for m in VARIANTS] + [(f'ambient_{m}', AMBIENT_SIZE, PEAK * AMBIENT_OPACITY) for m in VARIANTS]
    doc = Doc(f'Reaction float · {glyph}', W, H, DUR * len(segs))
    p, box = baked(img)
    aid = doc.image_asset(f'emoji_{key}', p, box, box)
    nodes = []
    for i, (m, size, top) in enumerate(segs):
        t0 = i * DUR
        doc.marker(m, t0, t0 + DUR)
        nodes.append(float_node(f'{glyph} {m} (replace: asset "{aid}")', aid, box, VARIANTS[m[-1]], t0, size, top))
    path_ = os.path.join(OUT, f'ff_reaction_{key}.json')
    doc.save(nodes, path_)
    print(f'ff_reaction_{key}.json  {W}×{H}  6 × {DUR:.0f} ms  {os.path.getsize(path_) // 1024} KB')


# ───────────────────────── picker (ReactionPicker) ─────────────────────────
PW, PH_ = 402, 874
BTN = (338.0, 376.0, 48.0)  # reaction button rect (Figma 338, 376)
PILL = (BTN[0] - 8 - 242, BTN[1] + 24 - 25, 242.0, 50.0)  # 8 left of the button, centred on it
CELL0 = PILL[0] + 6 + 22  # first 44 cell centre; cells 44 + 2 gap
OPEN = rn.Spring.physical(320, 24)  # picker: SpringDescription(mass 1, stiffness 320, damping 24), 0 → 1
CELL = rn.Spring.physical(420, 16)  # each emoji: 0.3 → 1, after 30·(4 − i) + 40 ms
CLOSE_MS = 180.0
CLOSE = rn.bezier(0.32, 0, 0.67, 0)
T_OPEN = 0.0
T_CLOSE = 1000.0
P_DUR = T_CLOSE + CLOSE_MS + 20
SCRIM = 0.62
INK = '#1A1A1A'
BORDER = '#D1D1D1'
FLOATING = '0px 12px 40px rgba(0,0,0,0.16), 0px 4px 12px rgba(0,0,0,0.1)'


def v_at(ms):
    """Picker controller value: spring to 1 on open (may overshoot), then 180 ms ease-in back to 0 from 1000 ms."""
    if ms < T_CLOSE:
        return OPEN.position(ms - T_OPEN, 0, 1)[0]
    v1 = OPEN.position(T_CLOSE - T_OPEN, 0, 1)[0]
    k = min(1.0, (ms - T_CLOSE) / CLOSE_MS)
    return v1 * (1 - CLOSE(k))


def clamp01(x):
    return min(1.0, max(0.0, x))


def build_picker():
    doc = Doc('Reaction picker', PW, PH_, P_DUR)
    doc.marker('open', 0, T_CLOSE)
    doc.marker('close', T_CLOSE, T_CLOSE + CLOSE_MS)
    brk = (T_CLOSE,)
    nodes = []
    # white 62 % wash (tap-to-close area)
    nodes.append(Node('wash · white 62 %', 'shape', items=[group([rect(PW, PH_, 0, PW / 2, PH_ / 2), fill('#FFFFFF')], 'wash', P_DUR)],
                      xf=Xf(opacity=A(lambda ms: 100 * SCRIM * clamp01(v_at(ms)), 'opacity', breaks=brk))))
    # pill, scaled 0.4 + 0.6 v about its centre-right
    x, y, w, h = PILL
    pill_items = css_shadows(x, y, w, h, h / 2, P_DUR, FLOATING, 'pill shadow')
    pill_items.append(group([rect(w, h, h / 2, x + w / 2, y + h / 2), fill('#FFFFFF')], 'pill', P_DUR))
    pill_items.append(group([rect(w - 1, h - 1, (h - 1) / 2, x + w / 2, y + h / 2), stroke(BORDER, 1)], 'pill border', P_DUR))
    cells = []
    for i, (key, img, glyph) in enumerate(EMOJI):
        aid = doc.image_asset(f'cell_{key}', plain(img, 26), round(26 * PX), round(26 * PX))
        cx, cy = CELL0 + i * 46, y + h / 2
        delay = 30 * (4 - i) + 40
        cs = (lambda d: (lambda ms: 0.3 if ms < d else CELL.position(ms - d, 0.3, 1)[0]))(delay)
        cells.append(Node(f'{glyph} cell', 'image', image=aid, xf=Xf(
            anchor=(26 * PX / 2, 26 * PX / 2), pos=(cx, cy),
            scale=A((lambda f: lambda ms: (100 / PX * f(ms),) * 2)(cs), 'scale', breaks=(delay,)))))
    pivot = (x + w, y + h / 2)
    nodes.append(Node('picker', 'group', children=[Node('pill', 'shape', items=pill_items)] + cells, xf=Xf(
        anchor=pivot, pos=pivot,
        scale=A(lambda ms: ((0.4 + 0.6 * v_at(ms)) * 100,) * 2, 'scale', breaks=brk),
        opacity=A(lambda ms: 100 * clamp01(v_at(ms)), 'opacity', breaks=brk))))
    # reaction button: 🔥 → × (the plus icon turned 45°)
    bx, by, bs = BTN
    c = (bx + bs / 2, by + bs / 2)
    btn = css_shadows(bx, by, bs, bs, bs / 2, P_DUR, FLOATING, 'button shadow')
    btn += [group([ellipse(bs, bs, *c), fill('#FFFFFF')], 'button', P_DUR),
            group([ellipse(bs - 1, bs - 1, *c), stroke(BORDER, 1)], 'button border', P_DUR)]
    nodes.append(Node('reaction button', 'shape', items=btn))
    fire = doc.image_asset('button_fire', plain('fire.png', 22), round(22 * PX), round(22 * PX))
    nodes.append(Node('🔥 (fades out)', 'image', image=fire, xf=Xf(
        anchor=(22 * PX / 2, 22 * PX / 2), pos=c,
        scale=A(lambda ms: ((1 - 0.4 * clamp01(v_at(ms))) * 100 / PX,) * 2, 'scale', breaks=brk),
        opacity=A(lambda ms: 100 * clamp01(1 - 2 * clamp01(v_at(ms))), 'opacity', breaks=brk))))
    plus = [group([path([[0, -5.25], [0, 5.25]], [[0, 0], [0, 0]], [[0, 0], [0, 0]], closed=False),
                   path([[-5.25, 0], [5.25, 0]], [[0, 0], [0, 0]], [[0, 0], [0, 0]], closed=False),
                   stroke(INK, 1.75)], 'plus 18', P_DUR)]
    nodes.append(Node('× (plus, turned)', 'shape', items=plus, xf=Xf(
        pos=c, rot=A(lambda ms: -45 * clamp01(v_at(ms)), 'rot', breaks=brk),
        opacity=A(lambda ms: 100 * clamp01(2 * clamp01(v_at(ms)) - 1), 'opacity', breaks=brk))))
    p = os.path.join(OUT, 'ff_reaction_picker.json')
    doc.save(nodes, p)
    print(f'ff_reaction_picker.json  {PW}×{PH_}  open 0–{T_CLOSE:.0f} · close {T_CLOSE:.0f}–{T_CLOSE + CLOSE_MS:.0f} ms  {os.path.getsize(p) // 1024} KB')


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for e in EMOJI:
        build_float(*e)
    build_picker()
