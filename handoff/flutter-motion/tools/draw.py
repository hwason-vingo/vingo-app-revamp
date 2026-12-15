"""Drawing helpers that reproduce the app's React Native views as Lottie shapes."""
from __future__ import annotations

import math

from icons import icon, svg_to_shapes
from lottie import (A, Node, Xf, ellipse, fill, gfill, group, gstroke, hex_rgba, path, rect, rounded_rect_path, stroke)
import glyphs


def rrect(x, y, w, h, r, dur, color=None, grad=None, name='rect', stroke_=None, opacity=100):
    """A rounded rect (top-left x, y). `grad` = (stops, (sx, sy), (ex, ey)) in unit coords of the box (expo-linear-gradient)."""
    items = [rect(w, h, r, x + w / 2, y + h / 2)]
    if stroke_:
        items.append(stroke_)
    if grad:
        stops, (sx, sy), (ex, ey) = grad
        items.append(gfill(stops, (x + sx * w, y + sy * h), (x + ex * w, y + ey * h), opacity=opacity))
    elif color:
        items.append(fill(color, opacity))
    return group(items, name, dur)


def inset_raised(x, y, w, h, r, dur, name='raised (inset shadows)'):
    """CSS `inset 0 2px 2px rgba(255,255,255,0.6), inset 0 -4px 8px rgba(0,0,0,0.16)` on a pill: a white rim light along
    the top and a soft dark band along the bottom, drawn as vertical gradients clipped by the same rounded shape."""
    def phi(z):
        return 0.5 * math.erfc(-z / math.sqrt(2))
    top = [(d / h, '#FFFFFF', 0.6 * phi((2 - d) / 1.0)) for d in (0, 1, 2, 3, 4, 5)]
    bot = [(1 - d / h, '#000000', 0.16 * phi((4 - d) / 4.0)) for d in (16, 12, 8, 4, 2, 0)]
    items = [rrect(x, y, w, h, r, dur, grad=(top + [(5.5 / h, '#FFFFFF', 0)], (0.5, 0), (0.5, 1)), name='inset top light'),
             rrect(x, y, w, h, r, dur, grad=([(1 - 16.5 / h, '#000000', 0)] + bot, (0.5, 0), (0.5, 1)), name='inset bottom shade')]
    return group(items, name, dur)


def photo_cover(src, w, h, out, scale=2):
    """Crop + resize a photo exactly like resizeMode="cover" into a w × h box, saved at `scale`×."""
    from PIL import Image
    im = Image.open(src).convert('RGB')
    s = max(w / im.width, h / im.height)
    ox, oy = (im.width * s - w) / 2, (im.height * s - h) / 2
    box = (ox / s, oy / s, (ox + w) / s, (oy + h) / s)
    im.resize((round(w * scale), round(h * scale)), Image.LANCZOS, box=box).save(out, quality=88)
    return out


def grad_stops(colors, locs=None, opacities=None):
    n = len(colors)
    locs = locs or [i / (n - 1) for i in range(n)]
    opacities = opacities or [1.0] * n
    return [(l, c, o) for l, c, o in zip(locs, colors, opacities)]


# ───────────────────────── CSS box-shadow (outer) as stacked rounded rects ─────────────────────────
def _erfc(x):
    return math.erfc(x)


def shadow(x, y, w, h, r, dur, ox, oy, blur, color, alpha, spread=0, steps=10, name='shadow'):
    """Approximates `box-shadow: ox oy blur spread rgba(color, alpha)` around a rounded rect with `steps`
    concentric rounded rects (Lottie has no blur that the Flutter player renders reliably). Profile error < 2 % alpha."""
    sigma = max(blur / 2, 0.01)
    zs = [-2.2 + 5.4 * i / (steps - 1) for i in range(steps)]  # band edges in sigma units
    es = [z * sigma for z in zs]

    def target(d):
        return alpha * 0.5 * _erfc(d / (sigma * math.sqrt(2)))

    a = [0.0] * steps
    prod = 1.0
    for j in range(steps - 1, -1, -1):
        d = (es[j - 1] + es[j]) / 2 if j > 0 else es[0] - sigma
        t = min(target(d), 0.999)
        aj = 1 - (1 - t) / prod if prod > 0 else 0
        aj = max(0.0, min(1.0, aj))
        a[j] = aj
        prod *= (1 - aj)
    rgb = color
    items = []
    for j in range(steps - 1, -1, -1):  # bottom (largest) first
        e = es[j] + spread
        ww, hh = w + 2 * e, h + 2 * e
        if ww <= 0 or hh <= 0 or a[j] <= 0.0005:
            continue
        items.append(group([rect(ww, hh, max(0, r + e), x + w / 2 + ox, y + h / 2 + oy), fill(rgb, a[j] * 100)], f'{name} {j}', dur))
    return group(items, name, dur)


def css_shadows(x, y, w, h, r, dur, spec: str, name='shadow'):
    """Parse 'Xpx Ypx Bpx rgba(...), ...' (outer shadows only) into stacked approximations, bottom → top."""
    parts = []
    depth = 0
    cur = ''
    for ch in spec:
        if ch == '(':
            depth += 1
        if ch == ')':
            depth -= 1
        if ch == ',' and depth == 0:
            parts.append(cur.strip())
            cur = ''
        else:
            cur += ch
    if cur.strip():
        parts.append(cur.strip())
    out = []
    for k, p in enumerate(parts):
        if p.startswith('inset'):
            continue
        col = p[p.index('rgba'):] if 'rgba' in p else p.split()[-1]
        nums = [float(v.replace('px', '')) for v in p[:p.index('rgba')].split()] if 'rgba' in p else [float(v.replace('px', '')) for v in p.split()[:-1]]
        ox, oy, blur = nums[0], nums[1], nums[2] if len(nums) > 2 else 0
        spread = nums[3] if len(nums) > 3 else 0
        r_, g_, b_, a_ = hex_rgba(col)
        hexc = '#%02X%02X%02X' % (round(r_ * 255), round(g_ * 255), round(b_ * 255))
        out.append(shadow(x, y, w, h, r, dur, ox, oy, blur, hexc, a_, spread, name=f'{name} {k}'))
    return out


def inset_top_highlight(x, y, w, h, r, dur, alpha, depth=1.0, name='inset highlight'):
    """CSS `inset 0 1px Bpx rgba(255,255,255,a)`: a white line along the inner top edge, fading out by `depth` px.
    Drawn as a 1 px stroke on the inner edge whose gradient is only opaque at the top."""
    f = min(1.0, (depth + 1) / h)
    st = gstroke([(0, '#FFFFFF', alpha), (f, '#FFFFFF', 0.0), (1, '#FFFFFF', 0.0)], (x, y), (x, y + h), 1)
    return group([rect(w - 1, h - 1, max(0, r - 0.5), x + w / 2, y + h / 2 + 0.5), st], name, dur)


# ───────────────────────── text ─────────────────────────
def text_at(runs, size, x, content_top, dur, ls=0.0, name='text', tnum=False):
    """Runs [(text, weight, color)] starting at x, with the CSS content-area top at `content_top` (as measured in the app)."""
    hbf, tt, upm, asc, desc = glyphs.font(runs[0][1])
    base = content_top + round(asc * size / upm)  # the app's text engine rounds the ascent to whole px
    cx = x
    groups = []
    for t, w, col in runs:
        shapes, adv = glyphs.run_paths(t, w, size, cx, base, ls, tnum)
        if shapes:
            groups.append(group(shapes + [fill(col)], f'{name} · {t.strip()[:28]}', dur))
        cx += adv
    return group(groups, name, dur)


def text_center(runs, size, cx, content_top, dur, ls=0.0, name='text', tnum=False):
    total = sum(glyphs.measure(t, w, size, ls) for t, w, _ in runs)
    return text_at(runs, size, cx - total / 2, content_top, dur, ls, name, tnum)


# ───────────────────────── win pieces (src/screens/events/win/shared.tsx) ─────────────────────────
PILL = ['#FFF4C8', '#F8D467', '#C58A12', '#FCE08C', '#A06A08']
PILL_AT = [0, 0.2, 0.46, 0.68, 1]


def laurel(x, y, dur, flip=False, name='laurel'):
    """<Laurel /> 17 × 23 at top-left (x, y)."""
    items = []
    stem = svg_to_shapes('M4.5 1.5C0.5 8 2.5 17.5 14.5 21', 1, 0, 0, 'stem')
    items.append(group(stem + [stroke(PILL[2], 1, cap='round')], 'stem', dur))
    for i, (lx, ly, r) in enumerate([[3.4, 4, -70], [2.4, 8, -82], [2.8, 12, -105], [4.6, 15.6, -125], [7.6, 18.6, -145], [11.2, 20.4, -160]]):
        leaf = group(svg_to_shapes('M0 0C1.5 -2.4 4 -2.4 5 0C4 1.2 1.5 1.4 0 0Z', 1, 0, 0, 'leaf') + [fill(PILL[1])], 'leaf', dur)
        vein = group(svg_to_shapes('M0 0C1.2 2.2 3.4 2.6 4.6 1.4', 1, 0, 0, 'vein') + [fill(PILL[2])], 'vein', dur)
        items.append(group([leaf, vein], f'leaf {i + 1}', dur, p=(lx, ly), r=r))
    # mirror about the centre of the 17-wide box
    if flip:
        return group(items, name, dur, p=(x + 17, y), s=(-100, 100))
    return group(items, name, dur, p=(x, y))


def gold_pill(x, y, w, dur, label='YOU WON', name='eyebrow · YOU WON'):
    """GoldPill row: laurel (17) · 10 · pill (w × 25) · 10 · laurel. (x, y) = pill top-left."""
    h = 25
    items = []
    items += css_shadows(x, y, w, h, h / 2, dur, '0px 2px 6px rgba(160,106,8,0.25)', 'pill shadow')
    items.append(rrect(x, y, w, h, h / 2, dur, color='#A06A08', opacity=60, name='pill rim'))  # 1px rim (60 %)
    items.append(rrect(x + 1, y + 1, w - 2, h - 2, (h - 2) / 2, dur, grad=(grad_stops(PILL, PILL_AT), (0, 0), (1, 0)), name='pill metal'))
    # inset 0 1 1 rgba(255,255,255,0.7): a soft top highlight inside the rim
    items.append(inset_top_highlight(x + 1, y + 1, w - 2, h - 2, (h - 2) / 2, dur, 0.7, 1.5))
    items.append(text_center([(label, 'SemiBold', '#5E4100')], 11, x + w / 2, y + (h - 13.86) / 2, dur, ls=1.1, name='pill label'))
    items.append(laurel(x - 10 - 17, y + 1, dur, name='laurel left'))
    items.append(laurel(x + w + 10, y + 1, dur, flip=True, name='laurel right'))
    return group(items, name, dur)


BAR_SHADOW = '0px 2px 6px rgba(26,26,26,0.06), 0px 10px 28px rgba(26,26,26,0.12)'


def gloss_button(x, y, w, dur, label, icon_name=None, name='cta', shadow_spec=BAR_SHADOW, label_x=None, label_top=None):
    """GlossButton: 56 tall, #FFDA2A, white gloss 32 % → 0 at 60 %, label SemiBold 16/20 #1A1A1A, optional 18 icon (gap 8)."""
    h = 56
    items = css_shadows(x, y, w, h, h / 2, dur, shadow_spec, 'cta shadow') if shadow_spec else []
    items.append(rrect(x, y, w, h, h / 2, dur, color='#FFDA2A', name='cta fill'))
    items.append(rrect(x, y, w, h, h / 2, dur, grad=([(0, '#FFFFFF', 0.32), (0.6, '#FFFFFF', 0.0)], (0.5, 0), (0.5, 1)), name='cta gloss'))
    lw = glyphs.measure(label, 'SemiBold', 16)
    total = lw + ((18 + 8) if icon_name else 0)
    lx = x + (w - total) / 2 if label_x is None else label_x
    if icon_name:
        items.append(icon(icon_name, 18, '#1A1A1A', lx, y + (h - 18) / 2, dur))
        lx += 26
    top = y + (h - 16 * 1.26) / 2 if label_top is None else label_top
    items.append(text_at([(label, 'SemiBold', '#1A1A1A')], 16, lx, top, dur, name='cta label'))
    return group(items, name, dur)
