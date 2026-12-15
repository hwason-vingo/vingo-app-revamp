"""End of bid · Final · next in line / lost (src/screens/events/bidResult/BidResultScreen.tsx: Body direction='final',
HaloHero quiet, Copy at 1150; Figma "End of bid · Final · line" / "· lost").

Everything starts at mount (t = 0). Markers:
  entrance  0 → 2400        everything has landed (last Rise ends at 2390, springs settle by 2233)
  idle      2400 → 236400   loop forever: ring spin (26 s × 9), card float (3.6 s × 65), glow breathe (× 73)
The idle segment is 234 s so that all three loops line up again. The glow breathe period is 3205.5 ms here
(app: 3200 ms, 0.17 % slower) — the only way to make the three loops repeat together in one file.
"""
from __future__ import annotations

import math
import os

import rn
from draw import css_shadows, grad_stops, inset_raised, photo_cover, rrect, text_at, text_center
from icons import icon
from lottie import A, Doc, Node, Xf, ellipse, fill, gfill, group, gstroke, rect, rounded_rect_path, stroke
import glyphs

HERE = os.path.dirname(__file__)
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
W, H = 402, 874
CX, CY = 201, 262
CW, CH = 194, 274
CARD = (CX - CW / 2, CY - CH / 2)  # 104, 125
DROP = (107, 128, 188, 268)  # DropCard inside the 3 px metal rim
E = 2400
P = 234000
IDLE_END = E + P
DUR = IDLE_END
INK, INK2 = '#1A1A1A', '#5E5E5E'
GLOC = [0, 0.2, 0.46, 0.68, 1]

SILVER = dict(g=['#FFFFFF', '#D9D6D1', '#9E9A93', '#EDEBE7', '#8C8880'], lo='#8C8880', mid='#B3AEA6', glow='#FFFFFF')
ROSE = dict(g=['#FFE9DF', '#F3B9A1', '#B6604A', '#F7CAB8', '#8E4A36'], lo='#8E4A36', mid='#D98B70', glow='#FFC9B5')

OUT = {
    'line': dict(metal=SILVER, bg=['#EAE7E1', '#F4F2EE', '#FCFBF9'], pill_bg='#FFDA2A', pill_icon='clock', pill='#2 in line', pill_x=166.54, pill_tx=185.53,
                 eye='#2 IN LINE', eye_box=(154.73, 92.52), eye_x=167.73, eye_bg='#FFF4C2', eye_rim='rgba(255,218,42,0.45)', eye_tx='#8A6A00',
                 words=[('So ', 128.33, 47.83), ('close!', 176.16, 97.52)],
                 sub=[[('You’re ', 'Regular', INK2), ('next in line', 'SemiBold', INK), (' if the winner doesn’t pay', 'Regular', INK2)], [('within 24 hours.', 'Regular', INK2)]],
                 sub_x=[42.84, 142.73], cta='Got it', cta_x=179.5, link='Go Home'),
    'lost': dict(metal=ROSE, bg=['#FFCFC6', '#FFEEEA', '#FFFBFA'], pill_bg='#FFFFFF', pill_icon='gavel', pill='#7 of 93', pill_x=168.33, pill_tx=187.33,
                 eye='#7 OF 93', eye_box=(158.8, 84.39), eye_x=171.8, eye_bg='#FFE3DE', eye_rim='rgba(255,76,54,0.45)', eye_tx='#E0381F',
                 words=[('Not ', 102.06, 63.92), ('this ', 165.98, 62.31), ('time', 228.3, 71.64)],
                 sub=[[('The Datsun 240Z went for ', 'Regular', INK2), ('₹1,240', 'SemiBold', INK), ('. Next', 'Regular', INK2)], [('Freebie Friday drops in 6 days.', 'Regular', INK2)]],
                 sub_x=[55.64, 87.56], cta='Shop similar', cta_x=154.3, link='Set a reminder'),
}

out_cubic = rn.ease_out(rn.cubic)
BREATHE = P / 73  # 3205.48 ms (app 3200)


def timeline(delay, duration, easing=out_cubic):
    """fx.tsx useTimeline: 0→1 once after `delay` (default easing out cubic)."""
    return rn.timing(delay, duration, easing)


def loop(delay, period, easing=rn.linear):
    return rn.loop(delay, period, easing)


def lerp3(v, a, b, c):
    """interpolate [0, 0.5, 1] → [a, b, c] (linear, extend)."""
    return a + (b - a) * v * 2 if v < 0.5 else b + (c - b) * (v - 0.5) * 2


def clamp01(x):
    return max(0.0, min(1.0, x))


# ───────────────────────── tracks (HaloHero + Copy, verbatim) ─────────────────────────
glow = timeline(60, 900)
breathe = loop(900, BREATHE, rn.ease_in_out(rn.sin_))
r_t = [timeline(200, 800, rn.ease_out(rn.back(1.3))), timeline(320, 800, rn.ease_out(rn.back(1.3))), timeline(440, 800, rn.ease_out(rn.back(1.3)))]
spin = loop(0, 26000)
card_t = timeline(380, 900, rn.ease_out(rn.back(1.25)))
float_ = loop(1300, 3600, rn.ease_in_out(rn.sin_))
sheen_t = timeline(1100, 900, rn.ease_in_out(rn.cubic))
AT = 1150
eye_pop = rn.Spring.origami(6, 140).fn(AT)


def word_pop(i):
    return rn.Spring.origami(7, 120).fn(AT + 120 + i * 90)


def rise(delay, dy=16):
    t = timeline(delay, 560)
    return t, dy


# ───────────────────────── pieces ─────────────────────────
def background(o):
    return Node('background', 'shape', items=[group([rect(W, H, 0, W / 2, H / 2), gfill(grad_stops(o['bg'], [0, 0.55, 1]), (0.1 * W, 0), (0.8 * W, H))], 'final bg', DUR)])


def glow_layer(m):
    g = group([ellipse(420, 420, CX, CY), gfill([(0, m['glow'], 0.8), (1, m['glow'], 0)], (CX, CY), (CX + 210, CY), radial=True)], 'glow', DUR)
    return Node('glow · fade in 60→960, breathe ×1.06 every 3.2 s', 'shape', items=[g],
                xf=Xf(anchor=(CX, CY), pos=(CX, CY), opacity=A(lambda ms: 100 * glow(ms), 'opacity', 0, 960),
                      scale=A(lambda ms: (100 * lerp3(breathe(ms), 1, 1.06, 1),) * 2, 'scale', 0, DUR, [900 + k * BREATHE for k in range(80)])))


def ring_layer(m, k):
    r, w, op, dash = [(134, 2.5, 1, None), (156, 1, 0.7, None), (180, 1.5, 0.8, (1.5, 6))][k]
    t = r_t[k]
    st = gstroke([(0, m['mid'], 1), (0.5, m['lo'], 0.9), (0.82, m['mid'], 0.25), (1, m['mid'], 0)], (CX, CY - r), (CX, CY + r), w, 100, cap='butt', dash=dash)
    if dash:  # SVG dashes start at 3 o'clock; Lottie ellipses at 12 o'clock
        st['d'][2]['v']['k'] = round(7.5 - (2 * math.pi * r / 4) % 7.5, 4)
    xf = Xf(anchor=(CX, CY), pos=(CX, CY),
            opacity=A(lambda ms: 100 * op * clamp01(t(ms) / 0.4), 'opacity', 0, 1300),
            scale=A(lambda ms: (100 * (0.55 + 0.45 * t(ms)),) * 2, 'scale', 0, 1300))
    if k == 2:
        xf.rot = A(lambda ms: 360 * (ms / 26000), 'rot', 0, DUR, [26000 * j for j in range(10)])
    return Node(f'ring r{r}' + (' · spins once per 26 s' if k == 2 else ''), 'shape', items=[group([ellipse(2 * r, 2 * r, CX, CY), st], f'ring r{r}', DUR)], xf=xf)


def card_layer(o, doc):
    m = o['metal']
    x, y = CARD
    dx, dy, dw, dh = DROP
    items = css_shadows(x, y, CW, CH, 22, DUR, f'0px 18px 40px {m["lo"]}59', 'card shadow')  # m.lo at 0x59 = 35 %
    items.append(rrect(x, y, CW, CH, 22, DUR, grad=(grad_stops(m['g'], GLOC), (0, 0), (1, 1)), name='metal rim'))
    frame = Node('rim', 'shape', items=items)

    photo_path = photo_cover(os.path.join(ROOT, 'assets/images/photo-datsun-drop.jpg'), dw, dh, os.path.join(HERE, 'eob_photo.jpg'))
    doc.image_asset('item_photo', photo_path, dw * 2, dh * 2)
    photo = Node('item photo (replace: asset "item_photo")', 'image', image='item_photo', xf=Xf(pos=(dx, dy), scale=(50, 50)))
    shade = Node('photo shade', 'shape', items=[rrect(dx, dy, dw, dh, 0, DUR, grad=(
        [(0, INK, 0.35), (0.22, INK, 0), (0.42, INK, 0), (0.8, INK, 0.94), (1, INK, 0.94)], (0.5, 0), (0.5, 1)), name='shade')])
    chip_fill, chip_rim = 'rgba(26,26,26,0.85)', 'rgba(255,255,255,0.25)'
    top = [rrect(116, 138.5, 91.09, 21, 10.5, DUR, color=chip_fill, name='ended chip'),
           group([rect(90.09, 20, 10, 116 + 91.09 / 2, 149), stroke(chip_rim, 1)], 'ended chip rim', DUR),
           icon('clock', 9, '#FFFFFF', 125, 144.5, DUR),
           text_at([('Ended 8:15 PM', 'Bold', '#FFFFFF')], 8.5, 138, 143.5, DUR, name='Ended 8:15 PM'),
           group([ellipse(24, 24, 274, 149), fill(chip_fill)], 'share dot', DUR),
           group([ellipse(23, 23, 274, 149), stroke(chip_rim, 1)], 'share dot rim', DUR),
           icon('share', 12, '#FFFFFF', 268, 143, DUR),
           icon('sparkle', 9, '#FFFFFF', 119, 268, DUR),
           text_at([('Freebie Friday', 'Bold', '#FFFFFF')], 8.5, 132, 267, DUR, name='Freebie Friday'),
           text_at([('Hot Wheels Datsun', 'SemiBold', '#FFFFFF')], 15.5, 119, 281.98, DUR, ls=-0.2, name='item name line 1'),
           text_at([('240Z', 'SemiBold', '#FFFFFF')], 15.5, 119, 300.98, DUR, ls=-0.2, name='item name line 2'),
           text_at([('by ', 'Medium', 'rgba(255,255,255,0.9)'), ('rahul.diecast', 'Bold', 'rgba(255,255,255,0.9)'), (' · 93 bids', 'Medium', 'rgba(255,255,255,0.9)')], 10, 119, 324, DUR, name='seller · bids'),
           rrect(119, 350, 164, 34, 17, DUR, color=o['pill_bg'], name='result pill'),
           icon(o['pill_icon'], 13, INK, o['pill_x'], 360.5, DUR),
           text_at([(o['pill'], 'SemiBold', INK)], 11.5, o['pill_tx'], 359, DUR, name='result')]
    info = Node('chips + info', 'shape', items=top)
    # Sheen: 80 × 493 band, rotated 22°, top −0.4 h, sweeping x −150 → w + 90 (1100→2000, easeInOutCubic)
    c = (dx + 40, dy - CH * 0.4 + CH * 0.9)
    band = group([rect(80, CH * 1.8, 0, 0, 0), gfill([(0, '#FFFFFF', 0), (0.5, '#FFFFFF', 0.55), (1, '#FFFFFF', 0)], (-40, 0), (40, 0))], 'sheen band', DUR,
                 p=A(lambda ms: (c[0] - 150 + sheen_t(ms) * (CW + 240), c[1]), 'pos', 1090, 2010), r=22)
    sheen = Node('sheen · 1100→2000', 'shape', items=[band], ip=1090, op=2010)
    clip = Node('drop card (clipped r19)', 'group', masks=[rounded_rect_path(dx, dy, dw, dh, 19)],
                children=[Node('card bg', 'shape', items=[rrect(dx, dy, dw, dh, 0, DUR, color=INK)]), photo, shade, info, sheen])

    def pos(ms):
        return (CX, CY + 140 * (1 - card_t(ms)) + lerp3(float_(ms), 0, -6, 0))
    return Node('card · rise 380→1280 (easeOutBack 1.25), float ±6 every 3.6 s', 'group', children=[frame, clip],
                xf=Xf(anchor=(CX, CY), pos=A(pos, 'pos', 0, DUR, [1300 + k * 3600 for k in range(70)]),
                      scale=A(lambda ms: (100 * (0.8 + 0.18 * card_t(ms)),) * 2, 'scale', 0, 1300),
                      opacity=A(lambda ms: 100 * clamp01(card_t(ms) / 0.3), 'opacity', 0, 1300)))


def eyebrow(o):
    x, w = o['eye_box']
    items = [rrect(x, 452, w, 26, 13, DUR, color=o['eye_bg'], name='eyebrow bg'),
             group([rect(w - 1, 25, 12.5, x + w / 2, 465), stroke(o['eye_rim'], 1)], 'eyebrow rim', DUR),
             text_at([(o['eye'], 'Bold', o['eye_tx'])], 11, o['eye_x'], 458, DUR, ls=1.1, name='eyebrow label')]
    c = (x + w / 2, 465)
    return Node('eyebrow · pop at 1150 (spring friction 6, tension 140)', 'shape', items=items,
                xf=Xf(anchor=c, pos=c, opacity=A(lambda ms: 100 * clamp01(eye_pop(ms) / 0.5), 'opacity', AT, AT + 1000),
                      scale=A(lambda ms: (100 * (0.6 + 0.4 * eye_pop(ms)),) * 2, 'scale', AT, AT + 1000)))


def words(o):
    out = []
    for i, (wd, x, w) in enumerate(o['words']):
        sp = word_pop(i)
        c = (x + w / 2, 490 + 41 / 2)
        out.append(Node(f'title word "{wd.strip()}" · pop at {AT + 120 + i * 90} (spring friction 7, tension 120)', 'shape',
                        items=[text_at([(wd, 'Bold', INK)], 34, x, 489, DUR, ls=-0.8, name=wd.strip())],
                        xf=Xf(anchor=c, pos=A(lambda ms, sp=sp, c=c: (c[0], c[1] + 26 * (1 - sp(ms))), 'pos', AT, AT + 1200),
                              scale=A(lambda ms, sp=sp: (100 * (0.85 + 0.15 * sp(ms)),) * 2, 'scale', AT, AT + 1200),
                              opacity=A(lambda ms, sp=sp: 100 * clamp01(sp(ms) / 0.6), 'opacity', AT, AT + 1200))))
    return out


def rise_node(name, items, delay, dy=16):
    t = timeline(delay, 560)
    return Node(f'{name} · rise {delay}→{delay + 560}', 'shape', items=items,
                xf=Xf(pos=A(lambda ms: (0, dy * (1 - t(ms))), 'pos', delay, delay + 560), opacity=A(lambda ms: 100 * t(ms), 'opacity', delay, delay + 560)))


def sub(o):
    items = [text_at(o['sub'][0], 16, o['sub_x'][0], 540, DUR, name='sub line 1'), text_at(o['sub'][1], 16, o['sub_x'][1], 564, DUR, name='sub line 2')]
    return rise_node('sub', items, AT + 380)


def chip_line():
    x, y, w, h = 63.7, 605, 274.59, 36
    items = css_shadows(x, y, w, h, 18, DUR, '0px 2px 8px rgba(0,0,0,0.05)', 'chip shadow')
    items += [rrect(x, y, w, h, 18, DUR, color='rgba(255,255,255,0.75)', name='chip'),
              group([rect(w - 1, h - 1, 17.5, x + w / 2, y + h / 2), stroke('#FFFFFF', 1)], 'chip rim', DUR),
              icon('bell', 16, '#8A6A00', 78.7, 615, DUR),
              text_at([('We’ll ping you the second it’s yours', 'SemiBold', INK)], 13, 102.7, 615, DUR, name='chip text')]
    return rise_node('info chip', items, AT + 520)


def rail(doc):
    items = [text_at([('Still want one?', 'Bold', INK)], 16, 20, 603, DUR, name='Still want one?'),
             text_at([('See all', 'Bold', 'rgba(26,26,26,0.6)')], 13, 341.27, 606, DUR, name='See all')]
    nodes = []
    for k, (img, name, meta, price) in enumerate([('photo-similar-supra.jpg', 'Supra Turbo ’89', 'Sealed · 1:64', '₹640'),
                                                  ('photo-similar-laurel.jpg', 'Laurel 2000SGX', 'Loose · 1:64', '₹720')]):
        x = 20 + k * 210
        items += css_shadows(x, 634, 200, 80, 18, DUR, '0px 6px 20px rgba(140,38,26,0.08)', f'item {k + 1} shadow')
        items += [rrect(x, 634, 200, 80, 18, DUR, color='rgba(255,255,255,0.78)', name=f'item {k + 1}'),
                  group([rect(199, 79, 17.5, x + 100, 674), stroke('rgba(255,255,255,0.95)', 1)], f'item {k + 1} rim', DUR),
                  rrect(x + 11, 644, 60, 60, 12, DUR, color='#F1EEEA', name=f'item {k + 1} photo bg'),
                  text_at([(name, 'SemiBold', INK)], 13, x + 81, 647.5, DUR, name=f'item {k + 1} name'),
                  text_at([(meta, 'Medium', INK2)], 11, x + 81, 666.5, DUR, name=f'item {k + 1} meta'),
                  text_at([(price, 'Bold', INK)], 14, x + 81, 682.5, DUR, name=f'item {k + 1} price')]
        p = photo_cover(os.path.join(ROOT, 'assets/images', img), 60, 60, os.path.join(HERE, f'rail_{k}.jpg'))
        doc.image_asset(f'similar_{k + 1}', p, 120, 120)
        nodes.append(Node(f'similar {k + 1} photo (clipped r12)', 'group', masks=[rounded_rect_path(x + 11, 644, 60, 60, 12)],
                          children=[Node(f'similar {k + 1} photo', 'image', image=f'similar_{k + 1}', xf=Xf(pos=(x + 11, 644), scale=(50, 50)))]))
    t = timeline(AT + 560, 560)
    return Node(f'similar rail · rise {AT + 560}→{AT + 1120}', 'group', children=[Node('rail', 'shape', items=items), *nodes],
                xf=Xf(pos=A(lambda ms: (0, 16 * (1 - t(ms))), 'pos', AT + 560, AT + 1120), opacity=A(lambda ms: 100 * t(ms), 'opacity', AT + 560, AT + 1120)))


def cta(o):
    x, y, w, h = 20, 744, 362, 56
    items = [rrect(x, y, w, h, 28, DUR, color='#FFDA2A', name='cta fill'),
             inset_raised(x, y, w, h, 28, DUR),
             rrect(x, y, w, h, 28, DUR, grad=([(0, '#FFFFFF', 0.32), (0.6, '#FFFFFF', 0.0)], (0.5, 0), (0.5, 1)), name='cta gloss'),
             text_at([(o['cta'], 'SemiBold', INK)], 16, o['cta_x'], 761, DUR, name='cta label'),
             text_center([(o['link'], 'SemiBold', INK)], 16, 201, 817, DUR, name='link')]
    return rise_node('cta + link', items, AT + 680, 30)


def build(outcome: str, out_path: str):
    o = OUT[outcome]
    m = o['metal']
    doc = Doc(f'Freebie Friday · End of bid · {"next in line" if outcome == "line" else "lost"}', W, H, DUR)
    root = [background(o), glow_layer(m), ring_layer(m, 0), ring_layer(m, 1), ring_layer(m, 2), card_layer(o, doc), eyebrow(o), *words(o), sub(o)]
    root.append(chip_line() if outcome == 'line' else rail(doc))
    root.append(cta(o))
    doc.marker('entrance', 0, E)
    doc.marker('idle', E, IDLE_END)
    return doc.save(root, out_path)


if __name__ == '__main__':
    import sys
    d = build(sys.argv[1], sys.argv[2])
    print(sys.argv[1], 'layers', len(d['layers']), os.path.getsize(sys.argv[2]) // 1024, 'KB')
