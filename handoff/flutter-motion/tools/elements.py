"""Element Lotties: the decorative, data-free parts of each screen, cut out so they can sit behind / on top of real
Flutter widgets (which carry the live price, name, photo and countdown). Every element runs on its screen's clock:
start it at the same moment as the screen (t = 0), unless its note says it lives inside a moving widget.

Each entry: file name → (doc name, canvas rect on the 402 × 874 design frame (x, y, w, h), duration, nodes, markers).
Rects marked "card-local" / "sheet-local" are in that widget's own coordinates instead.
"""
from __future__ import annotations

import os

import rn
import scene_eob as eob
import scene_pay as pay
import scene_won as won
from lottie import A, Doc, Node, Xf, group, loop_instances, rect, rounded_rect_path

OUT = os.path.join(os.path.dirname(__file__), '..', 'lottie', 'elements')


def crop(nodes, x0, y0):
    return [Node('element', 'group', children=nodes, xf=Xf(pos=(-x0, -y0)))]


def save(fname, title, rect_, dur, build_nodes, markers):
    x0, y0, w, h = rect_
    doc = Doc(title, w, h, dur)
    nodes = build_nodes(doc)
    for m in markers:
        doc.marker(*m)
    d = doc.save(crop(nodes, x0, y0), os.path.join(OUT, fname))
    print(f'{fname:40s} {w}×{h}  {dur:>7.0f} ms  {os.path.getsize(os.path.join(OUT, fname)) // 1024} KB')
    return d


# ───────────────────────── pay-now overlay ─────────────────────────
def pay_scrim(doc):
    t = pay.timeline()
    W, H = pay.W, pay.H
    tint = {'ty': 'fl', 'c': {'a': 0, 'k': [25 / 255, 25 / 255, 25 / 255, 1]}, 'o': {'a': 0, 'k': 30 * 0.78}, 'r': 1, 'nm': 'fill'}
    dark = {'ty': 'fl', 'c': {'a': 0, 'k': [22 / 255, 22 / 255, 22 / 255, 1]}, 'o': {'a': 0, 'k': 80}, 'r': 1, 'nm': 'fill'}
    return [Node('scrim (put a BackdropFilter blur σ 6 under it)', 'shape', items=[
        group([rect(W, H, 0, W / 2, H / 2), tint], 'blur tint', doc.dur), group([rect(W, H, 0, W / 2, H / 2), dark], 'scrim #161616 80%', doc.dur)],
        xf=Xf(opacity=A(lambda ms: 100 * t['scrim'](ms), 'opacity')))]


def pay_rings(doc):
    t = pay.timeline()
    clip = rounded_rect_path(pay.PAD[0], pay.PAD[1], pay.PAD[2], pay.PAD[3], 31)
    return [Node('rings (clipped to the sheet)', 'group', masks=[clip], children=[pay.rings_group(t, doc.dur)])]


# ───────────────────────── you bagged it ─────────────────────────
def won_twinkle(doc, end):
    ref = doc.define(Node('star twinkle · one period', 'group', children=[
        won.stars_static(lambda i: A(lambda ms, i=i: 100 * (1 - 0.65 * won.twinkle(won.LOOPS_AT + ms) if i % 2 else 0.35 + 0.65 * won.twinkle(won.LOOPS_AT + ms)),
                                     'opacity', 0, won.TWINKLE, (1300,)), 'stars', won.TWINKLE)]), won.TWINKLE)
    return loop_instances('star twinkle loop', ref, won.TWINKLE, won.LOOPS_AT, end, hold_last=True)


def won_card_light(doc):
    """card-local: the photo window (189 × 269) — the one-shot sweep at 1400 and the idle sheen every 4.3 s."""
    ix, iy, iw, ih = won.INNER
    w = won.CARD_W
    sweep1 = won.kf([[1400, -w * 0.6], [2000, w * 1.6]])
    sweep = Node('sweep · 1400→2000', 'shape', items=[won.sweep_group(sweep1, 'sweep', 1390, 2010)], ip=1390, op=2010)
    sheen_v = lambda ms: (0 if ms < 3200 else rn.ease_in_out(rn.quad)(min(1, (ms - 3200) / 1100)))
    ref = doc.define(Node('card sheen · one period', 'group', children=[
        Node('sheen sweep', 'shape', items=[won.sweep_group(lambda ms: -w * 0.6 + sheen_v(ms) * w * 2.2, 'sheen', 3190, won.SHEEN)])]), won.SHEEN)
    loop = loop_instances('card sheen loop', ref, won.SHEEN, won.LOOPS_AT, won.LOOPS_AT + won.SHEEN, hold_last=True)
    return [Node('photo window clip', 'group', masks=[rounded_rect_path(ix, iy, iw, ih, 23)], children=[sweep, *loop])]


def won_paid_icon(doc):
    """The shield jump (4500→5560) and the chip burst (5090→5610) of the paid chip."""
    import math
    from icons import icon
    ty = won.kf([[4500, 0], [4760, -22], [4900, -20], [5080, 0], [5230, -4], [5560, 0]])
    sc = won.kf([[4500, 1], [4700, 1.6], [4900, 1.5], [5080, 1], [5120, 0.85], [5230, 1]])
    rx = won.kf([[4500, 0], [5060, 720]])
    shield = group([icon('shield', 16, won.GOLD700, -8, -8, doc.dur)], 'shield', doc.dur,
                   p=A(lambda ms: (103.02, 616 + ty(ms)), 'pos', 4490, 5560, (4760, 4900, 5080, 5230)),
                   s=A(lambda ms: (100 * sc(ms), 100 * sc(ms) * math.cos(math.radians(rx(ms)))), 'scale', 4490, 5240, (4700, 4900, 5060, 5080, 5120, 5230)))
    return [Node('chips + shield', 'shape', items=won.chips_burst() + [shield])]


# ───────────────────────── end of bid (line / lost) ─────────────────────────
def eob_halo(outcome, idle):
    """Glow + three rings: entrance, then the ring spin (26 s) and the glow breathe (3.2 s), exact (208 s = 8 spins = 65 breaths)."""
    def build(doc):
        m = eob.OUT[outcome]['metal']
        breathe = rn.loop(900, 3200, rn.ease_in_out(rn.sin_))
        g = eob.glow_layer(m)
        g.xf.scale = A(lambda ms: (100 * eob.lerp3(breathe(ms), 1, 1.06, 1),) * 2, 'scale', 0, doc.dur, [900 + k * 3200 for k in range(80)])
        return [g, eob.ring_layer(m, 0), eob.ring_layer(m, 1), eob.ring_layer(m, 2)]
    return build


def eob_card_sheen(doc):
    """card-local: the drop card (188 × 268, r19) — one diagonal sheen 1100→2000."""
    from lottie import gfill
    dx, dy, dw, dh = eob.DROP
    c = (dx + 40, dy - eob.CH * 0.4 + eob.CH * 0.9)
    band = group([rect(80, eob.CH * 1.8, 0, 0, 0), gfill([(0, '#FFFFFF', 0), (0.5, '#FFFFFF', 0.55), (1, '#FFFFFF', 0)], (-40, 0), (40, 0))], 'sheen band', doc.dur,
                 p=A(lambda ms: (c[0] - 150 + eob.sheen_t(ms) * (eob.CW + 240), c[1]), 'pos', 1090, 2010), r=22)
    return [Node('drop card clip (r19)', 'group', masks=[rounded_rect_path(dx, dy, dw, dh, 19)],
                 children=[Node('sheen · 1100→2000', 'shape', items=[band], ip=1090, op=2010)])]


def main():
    os.makedirs(OUT, exist_ok=True)
    full = (0, 0, 402, 874)
    save('ff_pay_scrim.json', 'Pay now · scrim', full, pay.ENTER_MS + pay.DISMISS_MS, pay_scrim,
         [('enter', 0, pay.ENTER_MS), ('dismiss', pay.ENTER_MS, pay.ENTER_MS + pay.DISMISS_MS)])
    save('ff_pay_rings.json', 'Pay now · rings + highlight (sheet-local)', pay.PAD, 600, pay_rings, [('enter', 0, 520)])

    save('ff_bagged_wash.json', 'You bagged it · gold wash flood', full, 1200, lambda d: won.background()[1:], [('flood', 1030, 1130)])
    save('ff_bagged_rays.json', 'You bagged it · rays', (21, 173, 360, 360), 1200, lambda d: [won.rays()], [('rays', 380, 1138)])
    save('ff_bagged_rings.json', 'You bagged it · ring ripple', (1, 57, 400, 496), 4100, lambda d: [won.rings()], [('ripple', 1160, 1920), ('slide_up', 3400, 4070)])
    end = won.LOOPS_AT + won.TWINKLE
    save('ff_bagged_sparkles.json', 'You bagged it · sparkles + twinkle', (0, 50, 402, 470), end,
         lambda d: [*won.sparkles(), *won_twinkle(d, end)], [('entrance', 0, won.LOOPS_AT), ('twinkle_loop', won.LOOPS_AT, end)])
    save('ff_bagged_card_light.json', 'You bagged it · card sweep + sheen loop (card-local)', won.INNER, won.LOOPS_AT + won.SHEEN, won_card_light,
         [('entrance', 0, won.LOOPS_AT), ('sheen_loop', won.LOOPS_AT, won.LOOPS_AT + won.SHEEN)])
    save('ff_bagged_paid_icon.json', 'You bagged it · shield jump + chip burst', (63, 566, 80, 90), 5700, won_paid_icon, [('jump', 4500, 5610)])

    for o in ('line', 'lost'):
        dur = eob.E + 208000
        save(f'ff_eob_halo_{"next_in_line" if o == "line" else "lost"}.json', f'End of bid · halo · {o}', (-29, 32, 460, 460), dur, eob_halo(o, True),
             [('entrance', 0, eob.E), ('idle', eob.E, dur)])
    save('ff_eob_card_sheen.json', 'End of bid · card sheen (card-local)', eob.DROP, 2100, eob_card_sheen, [('sheen', 1100, 2000)])


if __name__ == '__main__':
    main()
