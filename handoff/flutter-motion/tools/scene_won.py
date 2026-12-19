"""bid-won-bagged · "You bagged it!" (src/screens/events/win/GoldWin.tsx + motion.tsx, Figma 1690:1363).

One clock `t` (ms) drives the entrance, exactly like the app. Positions are the app's layout on the 402 × 874
design frame (u = 1). Markers:
  entrance        0 → 5670     play once (haptic at 1231, buttons interactive at 5270)
  idle            5670 → 117470 loop forever: star twinkle (2600 ms) × card sheen (4300 ms) repeat together every 111.8 s
  reduced_motion  one frame: the settled screen with stars at a steady 67.5 % (the app's reduced-motion state)
"""
from __future__ import annotations

import math
import os

import rn
from draw import css_shadows, gloss_button, gold_pill, grad_stops, rrect, text_at
from icons import icon, svg_to_shapes
from lottie import (A, Doc, Node, Xf, ellipse, fill, gfill, group, gstroke, loop_instances, rect, rounded_rect_path, stroke)

HERE = os.path.dirname(__file__)
W, H = 402, 874
END = 7900
READY_AT = 5270
LOOPS_AT = READY_AT + 400  # ambient loops start
TWINKLE = 2600  # 1300 up + 1300 down
SHEEN = 4300  # 3200 wait + 1100 sweep
IDLE = 111800  # lcm(2600, 4300): both loops line up again
IDLE_END = LOOPS_AT + IDLE
DUR = IDLE_END + 50

CX, CY = 201, 257  # card centre (container origin)
DROP = 96
CARD_W, CARD_H = 195, 275
CARD = (CX - CARD_W / 2, CY - CARD_H / 2)  # 103.5, 119.5
INNER = (CARD[0] + 3, CARD[1] + 3, CARD_W - 6, CARD_H - 6)  # 106.5, 122.5, 189, 269
FOIL = ['#FDF3C6', '#F2D778', '#D0A040', '#F5DF92', '#BE9138']
FOIL_AT = [0, 0.22, 0.5, 0.75, 1]
GOLD400, GOLD700 = '#E7B238', '#A06A08'
INK = '#1A1A1A'

STARS = [[-9, -188, 9], [-71, -157, 9], [134, -166, 11], [180, -154, 8], [57, -164, 6], [117, -120, 5], [163, -49, 7], [116, -68, 8], [-116, -68, 8], [-138, -62, 6], [-186, 70, 9], [172, 125, 8], [178, 160, 8], [21, 161, 7]]
GOLD_DOTS = [[-158, -186, 3], [-59, -184, 4], [-94, -166, 2.5], [-13, -168, 5], [170, -162, 4.5], [-131, -122, 4], [-171, -99, 2.5], [-181, -36, 4.5], [-112, -32, 4], [-183, 0, 5], [187, -44, 3.5], [189, 20, 3.5], [-150, 89, 3], [-121, 88, 2.5], [-120, 129, 4.5], [-102, 156, 2.5], [158, 7, 3]]
WHITE_DOTS = [[27, -199, 4.5], [-98, -184, 4.5], [18, -182, 3.5], [-161, -152, 3.5], [144, -144, 3.5], [168, -95, 4], [-163, -14, 4.5], [-160, 27, 4], [112, 39, 4], [154, 35, 3.5], [147, 51, 3.5], [-190, 72, 4], [133, 72, 2.5], [92, 162, 4.5], [134, -51, 3]]
STAR_D = 'M12 0C13 8 16 11 24 12C16 13 13 16 12 24C11 16 8 13 0 12C8 11 11 8 12 0Z'
RAY_ANGLES = [-38, 205, 20, 150, -80, 250, 98, -20, 185, 60]
LOGO = [  # VingoLogo.tsx (247 × 73)
    'M50.6094 2.10284C50.4373 1.8161 50.0646 1.64404 49.5198 1.64404H38.4517C37.5628 1.64404 36.9319 2.04547 36.5592 2.84834L21.9642 32.0097C21.6775 32.6979 21.276 33.0132 20.7885 33.0132C20.4158 33.0132 20.1291 32.6692 19.9284 32.0097L14.1075 2.84834C13.9355 2.07415 13.4194 1.64404 12.5305 1.64404H1.46237C0.602157 1.64404 0.0860216 1.98813 0 2.64763V3.36448L9.51974 51.2499C9.66309 52.024 10.1506 52.4542 11.0681 52.4542H24.5735C25.4624 52.4542 26.0932 52.0527 26.466 51.2499L50.4947 3.36448C50.7527 2.84834 50.8388 2.38958 50.6094 2.10284Z',
    'M71.0859 2.04548C70.8565 1.78741 70.5124 1.64404 70.0536 1.64404H58.8708C58.3832 1.64404 57.9815 1.78742 57.695 2.04548C57.3509 2.30354 57.1786 2.6763 57.1215 3.16376L49.8956 50.8771C49.8096 51.3645 49.8956 51.7373 50.125 51.9953C50.3544 52.2821 50.6985 52.3968 51.186 52.3968H62.3688C62.8276 52.3968 63.2005 52.2821 63.5158 51.9953C63.8599 51.7373 64.0317 51.3645 64.0893 50.8771L71.3152 3.16376C71.4011 2.6763 71.3152 2.30354 71.0859 2.04548Z',
    'M125.506 10.2082C124.589 7.14016 122.926 4.67421 120.488 2.78174C118.08 0.917931 114.983 0.000366211 111.284 0.000366211C105.664 0.000366211 100.761 1.4914 96.5742 4.58818C96.2018 4.84624 95.8289 4.96095 95.5136 4.96095C94.9401 4.96095 94.739 4.58818 94.8825 3.75664L94.9684 3.15449C95.0548 2.66703 94.9684 2.29427 94.739 2.03621C94.5096 1.77814 94.1655 1.63478 93.6784 1.63478H82.4957C82.0369 1.63478 81.6352 1.77814 81.3199 2.03621C81.0046 2.29427 80.8611 2.66703 80.7752 3.15449L73.5493 50.8678C73.4634 51.3552 73.5493 51.728 73.7499 51.9861C74.0081 52.2728 74.3522 52.3875 74.8109 52.3875H85.9937C86.4813 52.3875 86.8825 52.2728 87.1695 51.9861C87.4848 51.728 87.6854 51.3552 87.743 50.8678L91.4133 26.495C92.0151 22.4807 93.5637 19.2692 96.0871 16.7459C98.6104 14.2226 101.821 12.9609 105.779 12.9609C108.015 12.9609 109.678 13.6491 110.768 14.9394C111.829 16.2871 112.23 17.9502 111.915 19.9574L107.241 50.8392C107.155 51.3266 107.241 51.6994 107.47 51.9574C107.729 52.2442 108.044 52.3589 108.532 52.3589H119.714C120.202 52.3589 120.603 52.2442 120.89 51.9574C121.205 51.6994 121.406 51.3266 121.464 50.8392L126.137 19.9574C126.653 16.5165 126.453 13.2477 125.506 10.1796V10.2082Z',
    'M188.875 2.0306C188.646 1.77253 188.302 1.62917 187.815 1.62917H176.632C176.144 1.62917 175.743 1.77253 175.456 2.0306C175.141 2.28866 174.94 2.66143 174.883 3.14888L174.825 3.52165C174.739 4.15248 174.453 4.46788 173.965 4.46788C173.563 4.46788 173.191 4.32451 172.904 4.06644C169.348 1.3711 165.047 0.0234375 160.03 0.0234375C155.499 0.0234375 151.255 1.11303 147.327 3.34959C143.398 5.58618 140.073 8.71161 137.406 12.6973C134.739 16.7116 133.047 21.2134 132.273 26.2313C131.499 31.2493 131.815 35.6364 133.248 39.6507C134.624 43.6364 136.976 46.7618 140.273 49.0271C143.513 51.321 147.47 52.4393 152.087 52.4393C157.162 52.4393 161.865 51.0629 166.223 48.2816C166.596 48.0809 166.911 47.9948 167.198 47.9948C167.8 47.9948 168.03 48.3962 167.915 49.1991L167.686 50.6329C167.485 52.0092 166.739 53.4427 165.449 55.0202C164.159 56.5683 162.438 57.9159 160.23 59.034C158.022 60.1528 155.528 60.7262 152.66 60.7262C148.904 60.7262 146.123 60.1239 144.259 58.9194C142.424 57.7441 140.732 56.1954 139.27 54.3032C139.069 53.9015 138.753 53.7009 138.352 53.7009C138.094 53.7009 137.692 53.8444 137.205 54.1885L128.632 61.0986C128.173 61.4715 127.915 61.8156 127.858 62.2173C127.8 62.5609 127.915 62.9055 128.201 63.2208C129.951 65.6294 132.646 67.8087 136.23 69.8444C139.872 71.8802 144.718 72.8837 150.854 72.8837C156.503 72.8837 161.635 71.6796 166.194 69.271C170.754 66.8335 174.453 63.6796 177.234 59.7222C180.044 55.7366 181.793 51.5504 182.481 47.0486L189.105 3.17756C189.191 2.6901 189.105 2.31734 188.875 2.05928V2.0306ZM166.596 36.4966C164.072 38.9626 160.918 40.2529 157.219 40.2529C153.521 40.2529 150.768 38.9913 149.076 36.4966C147.385 33.9733 146.868 30.5611 147.528 26.2313C148.187 21.9016 149.793 18.4608 152.316 15.9661C154.782 13.4428 157.879 12.2098 161.463 12.2098C165.248 12.2098 168.03 13.4428 169.779 15.9088C171.528 18.3747 172.072 21.7869 171.413 26.2313C170.754 30.6758 169.148 34.002 166.596 36.4966Z',
    'M245.281 13.1847C243.619 9.05571 240.952 5.84423 237.224 3.52165C233.525 1.19907 229.052 0.0234375 223.833 0.0234375C218.615 0.0234375 213.884 1.14171 209.41 3.46429C204.909 5.75823 201.181 8.96966 198.256 13.07C195.274 17.1704 193.41 21.8156 192.636 26.9482C191.862 32.0808 192.321 36.726 193.955 40.855C195.618 44.9841 198.313 48.2529 202.098 50.5755C205.884 52.8981 210.414 54.0738 215.719 54.0738C221.024 54.0738 225.554 52.9554 229.998 50.6329C234.472 48.3389 238.142 45.1274 241.066 40.9984C244.02 36.8694 245.855 32.1955 246.629 26.9769C247.404 21.7582 246.973 17.3138 245.339 13.2134L245.281 13.1847ZM227.274 37.8156C224.55 40.5109 221.31 41.8586 217.525 41.8586C213.74 41.8586 210.672 40.5109 208.722 37.8156C206.801 35.1202 206.199 31.4787 206.887 26.9482C207.575 22.4177 209.239 19.0055 211.991 16.2529C214.772 13.5575 218.07 12.2098 222.027 12.2098C225.984 12.2098 228.765 13.5575 230.601 16.2242C232.493 18.8908 233.066 22.4751 232.378 26.9482C231.69 31.4213 229.969 35.1202 227.274 37.8156Z',
]

soft = rn.ease_in_out(rn.quad)
out_cubic = rn.ease_out(rn.cubic)
out_quad = rn.ease_out(rn.quad)
in_quad = rn.quad
lin = rn.linear


def kf(keys, easing=soft):
    return rn.kf(keys, easing)


def E(fn, kind='generic', t0=0, t1=LOOPS_AT):
    """An entrance track: sampled on [t0, t1], held after."""
    return A(fn, kind, t0, t1)


# ───────────────────────── tracks (motion.tsx / GoldWin.tsx, verbatim) ─────────────────────────
slide = kf([[3400, DROP], [4070, 0]])
card_ty = kf([[0, -70], [530, 0], [1130, 0], [1260, -26], [1900, -32], [2110, -8], [2200, 10], [2300, -3], [2400, 0]])
shake = kf([[560 + i * 40, 0 if i in (0, 12) else (4 if i % 2 else -4)] for i in range(13)], lin)
card_rot = kf([[0, 12], [180, -10], [360, 5], [530, 0], [1130, 0], [1260, -5], [1900, -2], [2110, 0]])
card_ry = kf([[1130, 0], [1230, 90], [1231, -90], [1360, 14], [1480, 0]])
card_sx = kf([[0, 0.66], [530, 0.56], [1000, 0.52], [1130, 0.66], [1300, 1.24], [1420, 1.16], [2110, 1.1], [2200, 1.22], [2300, 1.11], [2400, 1.14], [3400, 1.14], [4070, 1]])
card_sy = kf([[0, 0.7], [530, 0.56], [1000, 0.5], [1130, 0.68], [1300, 1.18], [1420, 1.16], [2110, 1.2], [2200, 1.03], [2300, 1.17], [2400, 1.14], [3400, 1.14], [4070, 1]])
CARD_BREAKS = [0, 180, 360, 530, 560, 1000, 1130, 1230, 1231, 1260, 1300, 1360, 1420, 1480, 1900, 2110, 2200, 2300, 2400, 3400, 4070] + [560 + i * 40 for i in range(13)]


def twinkle(ms):
    """0 until the loops start, then 0→1→0 (easeInOutSine, 1300 + 1300)."""
    if ms <= LOOPS_AT:
        return 0.0
    p = (ms - LOOPS_AT) % TWINKLE
    e = rn.ease_in_out(rn.sin_)
    return e(p / 1300) if p < 1300 else 1 - e((p - 1300) / 1300)


# ───────────────────────── layers ─────────────────────────
def background():
    wash = group([rect(W, H, 0, W / 2, H / 2), gfill(grad_stops(['#FFE280', '#FFF4CC', '#FFFDF5'], [0, 0.55, 1]), (0.1 * W, 0), (0.8 * W, H))], 'events/eob/won wash', DUR)
    return [Node('white', 'shape', items=[group([rect(W, H, 0, W / 2, H / 2), fill('#FFFFFF')], 'white', DUR)]),
            Node('wash · floods in 1030→1130', 'shape', items=[wash], xf=Xf(opacity=E(lambda ms: 100 * kf([[1030, 0], [1130, 1]], lin)(ms), 'opacity', 1000, 1200)))]


def rays():
    items = []
    for i, deg in enumerate(RAY_ANGLES):
        at = 380 + i * 62
        tx = kf([[at, 135], [at + 200, 40]], in_quad)
        sx = kf([[at, 0.25], [at + 110, 1.1], [at + 200, 0.5]])
        op = rn.during(at, at + 200)
        bar = group([rect(34, 8, 4, 0, 0), fill('#E9C25A')], f'ray {i + 1} bar', DUR,
                    p=A(lambda ms, tx=tx: (17 + tx(ms), 0), 'pos', at - 2, at + 202),
                    s=A(lambda ms, sx=sx: (100 * sx(ms), 100), 'scale', at - 2, at + 202, (at, at + 110, at + 200)),
                    o=A(lambda ms, op=op: 100 * op(ms), 'opacity', at - 2, at + 202, (at - 1, at, at + 199, at + 200)))
        items.append(group([bar], f'ray {i + 1} · {deg}° · {at}–{at + 200} ms', DUR, p=(CX, CY + DROP), r=deg))
    return Node('rays · pulled into the card 380→1138', 'shape', items=items)


def rings():
    items = []
    for at, r, w, op, dash in [(1160, 134, 2.4, 100, None), (1230, 156, 1, 70, None), (1300, 180, 1.8, 70, (0.1, 7.44))]:
        st = gstroke([(0, GOLD400, 1), (0.5, GOLD700, 0.9), (0.82, GOLD400, 0.25), (1, GOLD400, 0)], (CX, CY - r), (CX, CY + r), w, op,
                     cap='round' if dash else 'butt', dash=dash)
        if dash:  # SVG dashes start at 3 o'clock; Lottie ellipses start at 12 o'clock
            st['d'][2]['v']['k'] = round(7.54 - (2 * math.pi * r / 4) % 7.54, 4)
        o = kf([[at, 0], [at + 160, 1]], lin)
        s = kf([[at, 0.35], [at + 420, 1.06], [at + 620, 1]], out_quad)
        items.append(group([ellipse(2 * r, 2 * r, CX, CY), st], f'ring r{r} · {at} ms', DUR, a=(CX, CY), p=(CX, CY),
                           s=A(lambda ms, s=s: (100 * s(ms),) * 2, 'scale', at, at + 620, (at + 420,)),
                           o=A(lambda ms, o=o: 100 * o(ms), 'opacity', at, at + 160)))
    return Node('rings · ripple out 1160 / 1230 / 1300', 'shape', items=items,
                xf=Xf(pos=E(lambda ms: (0, slide(ms)), 'pos', 3400, 4070)))


def sparkle_xf(p, i):
    x, y, size = p
    land = 1750 + (i % 5) * 80
    fx = kf([[1135, x * 0.25], [land, x]], out_cubic)
    fy = kf([[1135, y * 0.25], [land, y]], out_cubic)
    sc = kf([[1135, 0.4], [1300, 2.1], [land + 250, 1]])
    return dict(p=A(lambda ms: (CX + fx(ms), CY + fy(ms)), 'pos', 1135, land),
                s=A(lambda ms: (100 * sc(ms),) * 2, 'scale', 1135, land + 250, (1300,)))


def star_shape(size, name):
    return svg_to_shapes(STAR_D, size / 24, -size / 2, -size / 2, name)


def sparkles():
    """Dots and stars burst out of the card at 1135 and land 1750–2070. Flying stars hold their pre-loop opacity
    (odd 100 %, even 35 %) and hand over to the twinkle loop at 5670."""
    dots, stars = [], []
    for i, p in enumerate(GOLD_DOTS):
        dots.append(group([ellipse(p[2], p[2]), fill('#E2BC5C')], f'gold dot {i + 1}', DUR, **sparkle_xf(p, i)))
    for i, p in enumerate(WHITE_DOTS):
        dots.append(group([ellipse(p[2], p[2]), fill('#FFFFFF')], f'white dot {i + 1}', DUR, **sparkle_xf(p, i + 2)))
    for i, p in enumerate(STARS):
        stars.append(group(star_shape(p[2], f'star {i + 1}') + [fill('#C2933A', 100 if i % 2 else 35)], f'star {i + 1}', DUR, **sparkle_xf(p, i + 1)))
    slide_xf = lambda: Xf(pos=E(lambda ms: (0, slide(ms)), 'pos', 3400, 4070))
    return [Node('sparkle dots · burst 1135, land 1750–2070', 'shape', items=dots, ip=1134.5, xf=slide_xf()),
            Node('sparkle stars · burst 1135, land 1750–2070', 'shape', items=stars, ip=1134.5, op=LOOPS_AT, xf=slide_xf())]


def stars_static(opacity_fn, name, dur):
    items = []
    for i, (x, y, size) in enumerate(STARS):
        o = opacity_fn(i)
        items.append(group(star_shape(size, f'star {i + 1}') + [fill('#C2933A')], f'star {i + 1}', dur, p=(CX + x, CY + y), o=o))
    return Node(name, 'shape', items=items)


def card_back():
    x, y = CARD
    items = css_shadows(x, y, CARD_W, CARD_H, 26, DUR, '0px 12px 28px rgba(150,105,20,0.28)', 'back shadow')
    items.append(rrect(x, y, CARD_W, CARD_H, 26, DUR, grad=(grad_stops(FOIL, FOIL_AT), (0, 0), (1, 1)), name='foil'))
    items.append(group([rect(175 - 1.5, 255 - 1.5, 18 - 0.75, CX, CY), stroke('rgba(122,85,24,0.45)', 1.5)], 'inset border', DUR))
    lw = 96
    lh = lw * 73 / 247
    shapes = []
    for k, d in enumerate(LOGO):
        shapes += svg_to_shapes(d, lw / 247, CX - lw / 2, CY - lh / 2, f'logo {k}')
    items.append(group(shapes + [fill('#7A5518')], 'vingo logo', DUR))
    return Node('card back · face down until 1231', 'shape', items=items, op=1231)


def sweep_group(tx_fn, name, t0, t1):
    """Diagonal light sweep: 0.32w × 1.6h band, rotated 24°, moving along x (left -0.3w, top -0.3h of the photo box)."""
    bw, bh = CARD_W * 0.32, CARD_H * 1.6
    ix, iy = INNER[0], INNER[1]
    c = (ix - CARD_W * 0.3 + bw / 2, iy - CARD_H * 0.3 + bh / 2)
    g = gfill([(0, '#FFFFFF', 0), (0.5, '#FFFFFF', 0.34), (1, '#FFFFFF', 0)], (-bw / 2, 0), (bw / 2, 0))
    return group([rect(bw, bh, 0, 0, 0), g], name, DUR, p=A(lambda ms: (c[0] + tx_fn(ms), c[1]), 'pos', t0, t1), r=24)


def card_front(doc):
    x, y = CARD
    ix, iy, iw, ih = INNER
    frame_items = css_shadows(x, y, CARD_W, CARD_H, 26, DUR, '0px 18px 40px rgba(160,106,8,0.35)', 'hero shadow')
    frame_items.append(rrect(x, y, CARD_W, CARD_H, 26, DUR, grad=([(0, '#FFF6CF', 1), (0.5, '#DDB654', 1), (1, '#8F5F1C', 1)], (0, 0.1), (1, 0.9)), name='gold frame'))
    frame = Node('frame', 'shape', items=frame_items)

    photo = Node('item photo (replace: asset "item_photo")', 'image', image='item_photo', size=(378, 538), xf=Xf(pos=(ix, iy), scale=(50, 50)))
    shade = Node('photo shade', 'shape', items=[rrect(ix, iy, iw, ih, 0, DUR, grad=(
        [(0, '#000000', 0.35), (0.2, '#000000', 0), (0.46, '#000000', 0), (0.68, '#24201E', 0.85), (0.85, '#262220', 1), (1, '#262220', 1)], (0.5, 0), (0.5, 1)), name='shade')])
    w = CARD_W
    sweep1 = kf([[1400, -w * 0.6], [2000, w * 1.6]])
    sweep = Node('sweep · 1400→2000', 'shape', items=[sweep_group(sweep1, 'sweep', 1390, 2010)], ip=1390, op=2010)

    # chips
    chip_items = [rrect(115.5, 132.5, 84.98, 21, 10.5, DUR, color=INK, name='ended chip', stroke_=None),
                  group([rect(84.98 - 0.75, 21 - 0.75, 10.125, 115.5 + 84.98 / 2, 132.5 + 10.5), stroke('rgba(255,255,255,0.85)', 0.75)], 'ended chip rim', DUR),
                  icon('clock', 9, '#FFFFFF', 123.25, 138.5, DUR),
                  text_at([('Ended ', 'SemiBold', '#FFFFFF'), ('8:15 PM', 'SemiBold', '#FFFFFF')], 8, 136.5, 138, DUR, name='ended text'),
                  rrect(262.5, 131.5, 24, 24, 12, DUR, color=INK, name='share chip'),
                  group([ellipse(23.25, 23.25, 274.5, 143.5), stroke('rgba(255,255,255,0.85)', 0.75)], 'share chip rim', DUR),
                  icon('share', 11, '#FFFFFF', 269, 138, DUR)]
    info = [icon('sparkle', 8, '#FFFFFF', 119.5, 266.19, DUR),
            text_at([('Freebie Friday', 'Medium', 'rgba(255,255,255,0.9)')], 8, 131.5, 265.19, DUR, name='Freebie Friday'),
            text_at([('Hot Wheels Datsun', 'SemiBold', '#FFFFFF')], 15.5, 119.5, 278.19, DUR, ls=-0.3, name='item name line 1'),
            text_at([('240Z', 'SemiBold', '#FFFFFF')], 15.5, 119.5, 296.59, DUR, ls=-0.3, name='item name line 2'),
            text_at([('by ', 'Medium', 'rgba(255,255,255,0.75)'), ('rahul.diecast', 'Bold', '#FFFFFF')], 10, 119.5, 321, DUR, name='seller'),
            icon('verified', 10, '#FFFFFF', 200.56, 322.25, DUR),
            text_at([('· 93 bids', 'Medium', 'rgba(255,255,255,0.75)')], 10, 213.56, 321, DUR, name='bids')]
    top = Node('chips + info', 'shape', items=chip_items + info)

    # the result pill: "Highest bid" rolls out, "Won at" rolls in
    px, py, pw, ph = 119.5, 342.5, 163, 33
    pill_bg = Node('result pill', 'shape', items=[
        rrect(px, py, pw, ph, ph / 2, DUR, grad=(grad_stops(FOIL, FOIL_AT), (0, 0.5), (1, 0.5)), name='foil'),
        group([rect(pw - 1, ph - 1, ph / 2 - 0.5, px + pw / 2, py + ph / 2), stroke('#FBEDB4', 1)], 'rim', DUR)])
    out_y = kf([[2430, 0], [2560, 33]], in_quad)
    out_o = kf([[2430, 1], [2560, 0]], lin)
    in_y = kf([[2500, -33], [2650, 3], [2760, 0]], out_quad)
    highest = Node('"Highest bid" rolls out 2430→2560', 'shape',
                   items=[text_at([('Highest bid ₹836', 'SemiBold', '#3A2A08')], 10.5, 157.88, 352.44, DUR, name='Highest bid')],
                   xf=Xf(pos=E(lambda ms: (0, out_y(ms)), 'pos', 2430, 2560), opacity=E(lambda ms: 100 * out_o(ms), 'opacity', 2430, 2560)))
    won = Node('"Won at" rolls in 2500→2760', 'shape',
               items=[icon('trophy', 11, '#3A2A08', 161.66, 353.5, DUR), text_at([('Won at ₹836', 'SemiBold', '#3A2A08')], 10.5, 176.66, 352.44, DUR, name='Won at')],
               xf=Xf(pos=E(lambda ms: (0, in_y(ms)), 'pos', 2500, 2760, )))
    roll = Node('pill roll (clipped)', 'group', masks=[rounded_rect_path(px + 1, py + 1, pw - 2, ph - 2, ph / 2 - 1)], children=[highest, won])

    # idle sheen, one 4300 ms period per instance
    sheen_v = lambda ms: (0 if ms < 3200 else rn.ease_in_out(rn.quad)(min(1, (ms - 3200) / 1100)))
    sheen_tx = lambda ms: -w * 0.6 + sheen_v(ms) * (w * 1.6 + w * 0.6)
    sheen_ref = doc.define(Node('card sheen · one period', 'group', children=[
        Node('sheen sweep', 'shape', items=[sweep_group(sheen_tx, 'sheen', 3190, SHEEN)])]), SHEEN)
    sheen = loop_instances('card sheen loop', sheen_ref, SHEEN, LOOPS_AT, IDLE_END)

    clip = Node('photo window (clipped r23)', 'group', masks=[rounded_rect_path(ix, iy, iw, ih, 23)],
                children=[Node('photo bg', 'shape', items=[rrect(ix, iy, iw, ih, 0, DUR, color='#262220')]), photo, shade, sweep, *sheen, top, pill_bg, roll])
    return Node('card front · from 1231', 'group', children=[frame, clip], ip=1231)


def card(doc):
    def xf_scale(ms):
        c = math.cos(math.radians(card_ry(ms)))
        return (100 * card_sx(ms) * c, 100 * card_sy(ms))
    return Node('card · charge, shake, flip (rotateY as scaleX·cos), settle', 'group', children=[card_back(), card_front(doc)],
                xf=Xf(anchor=(CX, CY),
                      pos=E(lambda ms: (CX + shake(ms), CY + slide(ms) + card_ty(ms)), 'pos', 0, 4070),
                      rot=E(lambda ms: card_rot(ms), 'rot', 0, 2110),
                      scale=A(xf_scale, 'scale', 0, 4070, CARD_BREAKS)))


def headline_block():
    items = [gold_pill(155.7, 449, 90.58, DUR),
             text_at([('You bagged it!', 'Bold', INK)], 34, 86.13, 482, DUR, ls=-0.7, name='headline')]
    o = kf([[3200, 0], [3540, 1]])
    return Node('eyebrow + headline · fade 3200→3540, slide up 3400→4070', 'shape', items=items,
                xf=Xf(pos=E(lambda ms: (0, slide(ms)), 'pos', 3400, 4070), opacity=E(lambda ms: 100 * o(ms), 'opacity', 3200, 3540)))


def chips_burst(at=5090, life=520, cx=103.02, cy=616, reach=30, size=9, count=7):
    items = []
    for i in range(count):
        a = (i / count) * math.pi * 2 + 0.4
        d = reach * [1, 0.78, 1.12][i % 3]
        s = size * [1, 0.45, 0.7, 0.35][i % 4]
        h = s * (1 if i % 2 else 0.6)
        col = '#FFFFFF' if i % 3 == 0 else '#E2BC5C'
        o = kf([[at - 1, 0], [at, 1], [at + life * 0.6, 1], [at + life, 0]], lin)
        x = kf([[at, math.cos(a) * d * 0.35], [at + life, math.cos(a) * d]], out_cubic)
        y = kf([[at, math.sin(a) * d * 0.35], [at + life, math.sin(a) * d]], out_cubic)
        r = kf([[at, i * 40], [at + life, i * 40 + 160]])
        c0 = (cx, cy - s / 2 + h / 2)  # box centre (height can be 0.6 s, top stays at cy - s/2)
        items.append(group([rect(s, h, s * 0.25, 0, 0), fill(col)], f'chip {i + 1}', DUR,
                           p=A(lambda ms, x=x, y=y, c0=c0: (c0[0] + x(ms), c0[1] + y(ms)), 'pos', at - 2, at + life),
                           r=A(lambda ms, r=r: r(ms), 'rot', at - 2, at + life),
                           o=A(lambda ms, o=o: 100 * o(ms), 'opacity', at - 2, at + life, (at - 1, at, at + life * 0.6))))
    return items


def details_block():
    sub = [text_at([('You outbid ', 'Medium', '#5E5E5E'), ('92 collectors', 'Bold', INK), (' for the Hot', 'Medium', '#5E5E5E')], 16, 65.84, 530, DUR, name='sub line 1'),
           text_at([('Wheels Datsun 240Z.', 'Medium', '#5E5E5E')], 16, 120.09, 554, DUR, name='sub line 2')]
    cx, cy, cw, ch = 80.02, 597, 241.97, 38
    chip = css_shadows(cx, cy, cw, ch, 19, DUR, '0px 2px 8px rgba(0,0,0,0.05)', 'paid chip shadow')
    chip.append(rrect(cx, cy, cw, ch, 19, DUR, color='rgba(255,255,255,0.75)', name='paid chip'))
    chip.append(group([rect(cw - 1, ch - 1, 18.5, cx + cw / 2, cy + ch / 2), stroke('#FFFFFF', 1)], 'paid chip rim', DUR))
    chip += chips_burst()
    ty = kf([[4500, 0], [4760, -22], [4900, -20], [5080, 0], [5230, -4], [5560, 0]])
    sc = kf([[4500, 1], [4700, 1.6], [4900, 1.5], [5080, 1], [5120, 0.85], [5230, 1]])
    rx = kf([[4500, 0], [5060, 720]])
    shield = group([icon('shield', 16, GOLD700, -8, -8, DUR)], 'shield · jump + 2 flips 4500→5560 (rotateX as scaleY·cos)', DUR,
                   p=A(lambda ms: (103.02, 616 + ty(ms)), 'pos', 4490, 5560, (4760, 4900, 5080, 5230)),
                   s=A(lambda ms: (100 * sc(ms), 100 * sc(ms) * math.cos(math.radians(rx(ms)))), 'scale', 4490, 5240, (4700, 4900, 5060, 5080, 5120, 5230)))
    chip.append(shield)
    chip.append(text_at([('₹836 paid · arriving tomorrow', 'Bold', INK)], 13, 119.02, 608, DUR, name='paid text', tnum=True))
    o = kf([[4200, 0], [4470, 1]])
    return Node('sub + paid chip · fade 4200→4470, shield jump 4500, chips 5090', 'shape', items=sub + chip,
                xf=Xf(opacity=E(lambda ms: 100 * o(ms), 'opacity', 4200, 4470)))


def buttons():
    items = [gloss_button(20, 741, 362, DUR, 'Share your victory', icon_name='share', name='cta · Share your victory', label_x=118.58, label_top=758),
             text_at([('View order', 'SemiBold', INK)], 16, 159.16, 812, DUR, name='View order')]
    o = kf([[READY_AT, 0], [5570, 1]])
    return Node('buttons · fade 5270→5570', 'shape', items=items, xf=Xf(opacity=E(lambda ms: 100 * o(ms), 'opacity', READY_AT, 5570)))


def build(out_path: str):
    doc = Doc('Freebie Friday · You bagged it', W, H, DUR)
    doc.image_asset('item_photo', os.path.join(HERE, 'card_photo.jpg'), 378, 538)
    # idle twinkle, one 2600 ms period per instance
    tw_ref = doc.define(Node('star twinkle · one period', 'group', children=[
        stars_static(lambda i: A(lambda ms, i=i: 100 * (1 - 0.65 * twinkle(LOOPS_AT + ms) if i % 2 else 0.35 + 0.65 * twinkle(LOOPS_AT + ms)), 'opacity', 0, TWINKLE, (1300,)),
                     'stars', TWINKLE)]), TWINKLE)
    twinkles = loop_instances('star twinkle loop', tw_ref, TWINKLE, LOOPS_AT, IDLE_END)
    still = stars_static(lambda i: 67.5, 'stars · reduced motion (twinkle 0.5)', DUR)
    still.ip = IDLE_END
    root = [*background(), rays(), rings(), *sparkles(), *twinkles, still, card(doc), headline_block(), details_block(), buttons()]
    doc.marker('entrance', 0, LOOPS_AT)
    doc.marker('idle', LOOPS_AT, IDLE_END)
    doc.marker('reduced_motion', IDLE_END, DUR)
    doc.marker('haptic_success', 1231, 1231)
    doc.marker('interactive', READY_AT, READY_AT)
    return doc.save(root, out_path)


if __name__ == '__main__':
    import sys
    d = build(sys.argv[1])
    print('layers', len(d['layers']), 'assets', len(d['assets']), 'size', os.path.getsize(sys.argv[1]) // 1024, 'KB')
