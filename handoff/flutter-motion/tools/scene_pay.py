"""bid-won-pay · "You won the bid!" pay-now overlay (src/screens/events/win/WonPayOverlay.tsx, Figma 1777:1923).
Positions are the app's settled layout on the 402 × 874 design frame."""
from __future__ import annotations

import rn
from draw import css_shadows, gloss_button, gold_pill, grad_stops, inset_top_highlight, rrect, text_at
from lottie import A, Doc, Node, Xf, ellipse, gfill, group, gstroke, rect, rounded_rect_path, stroke

W, H = 402, 874
SHEET = (12, 494, 378, 340)  # outer box (x, y, w, h)
PAD = (13, 495, 376, 338)  # inside the border: rings + wash fill this
RING_C = (202, 604)  # 189, 109 inside PAD
RINGS = [(150, 0.55, 1.5), (220, 0.4, 1), (290, 0.28, 1), (360, 0.18, 1), (430, 0.11, 1)]
GOLD400, GOLD700 = '#E7B238', '#A06A08'

SPRING_IN = rn.Spring.physical(220, 20, 1)
SPRING_BACK = rn.Spring.physical(260, 20, 1)
ENTER_MS = 1000  # spring settles at ~990 ms for 520 px (see spec)
DISMISS_MS = 220


def timeline():
    """All tracks of the overlay on one clock (ms). Enter at 0, dismiss starts at ENTER_MS."""
    y_in = SPRING_IN.fn(0, 520, 0)
    scrim_in = rn.timing(0, 240, rn.CURVES['easeOutCubic'])
    rings = rn.timing(120, 400, rn.CURVES['easeOutCubic'])
    d0 = ENTER_MS
    y_out = rn.timing(d0, 220, rn.CURVES['easeInCubic'], 0, 520)
    scrim_out = rn.timing(d0, 200, rn.DEFAULT_TIMING, 1, 0)

    def y(t):
        return y_in(t) if t < d0 else y_out(t)

    def scrim(t):
        return scrim_in(t) if t < d0 else scrim_out(t)

    return {'y': y, 'scrim': scrim, 'rings': rings, 'y_in_end': y_in.end_ms}


def sheet_content(dur):
    x, y, w, h = SHEET
    px, py, pw, ph = PAD
    items = []
    # Effect · Events/Won sheet (outer)
    items += css_shadows(x, y, w, h, 32, dur, '0px 24px 60px rgba(94,65,0,0.30), 0px 2px 8px rgba(0,0,0,0.10)', 'sheet shadow')
    # white rim (border 1.5) and the gold wash inside it
    items.append(rrect(x, y, w, h, 32, dur, color='#FFFFFF', name='sheet rim'))
    items.append(rrect(px, py, pw, ph, 31, dur, grad=(grad_stops(['#FFE280', '#FFF4CC', '#FFFDF5'], [0, 0.55, 1]), (0.5, 0), (0.5, 1)), name='sheet wash'))
    items.append(inset_top_highlight(px, py, pw, ph, 31, dur, 0.9, 0.5, 'sheet inner highlight'))
    return items


def rings_group(t, dur):
    cx, cy = RING_C
    items = []
    # white highlight behind the amount (r 150, radial)
    items.append(group([ellipse(300, 300, cx, cy), gfill([(0, '#FFFFFF', 0.85), (0.45, '#FFFFFF', 0.35), (1, '#FFFFFF', 0)], (cx, cy), (cx + 150, cy), radial=True)],
                       'highlight', dur))
    for i, (d, o, sw) in enumerate(RINGS):
        r = d / 2
        st = gstroke([(0, GOLD400, o), (0.3, GOLD700, o * 0.8), (0.6, GOLD700, 0)], (cx, cy - r), (cx, cy + r), sw, cap='butt')
        items.append(group([ellipse(d, d, cx, cy), st], f'ring {d}', dur))
    pivot = (PAD[0] + PAD[2] / 2, PAD[1] + PAD[3] / 2)
    return Node('rings + highlight', 'shape', items=items,
                xf=Xf(anchor=pivot, pos=pivot,
                      scale=A(lambda ms: (100 * (0.9 + 0.1 * t['rings'](ms)),) * 2, 'scale'),
                      opacity=A(lambda ms: 100 * t['rings'](ms), 'opacity')))


def foreground(dur):
    items = []
    items.append(rrect(183, 505, 36, 4, 2, dur, color='#000000', opacity=16, name='grabber'))
    items.append(gold_pill(155.7, 537, 90.58, dur))
    amount = [('₹836', 'Bold', '#A06A08')]
    items.append(group([text_at([('₹836', 'Bold', '#FFFFFF')], 56, 133.78, 569, dur, ls=-1.2, name='amount highlight', tnum=True)], 'amount highlight', dur, o=90))
    items.append(text_at(amount, 56, 133.78, 568, dur, ls=-1.2, name='amount', tnum=True))
    items.append(text_at([('You won the bid!', 'SemiBold', '#1A1A1A')], 24, 109.02, 647, dur, ls=-0.4, name='title'))
    items.append(text_at([('Pay within ', 'Medium', '#5E5E5E'), ('23:59:41', 'Bold', '#1A1A1A'), (' to make it yours. After', 'Medium', '#5E5E5E')],
                         14, 62.09, 686, dur, name='body line 1 (countdown)', tnum=True))
    items.append(text_at([('that, it goes to the next in line.', 'Medium', '#5E5E5E')], 14, 102.73, 706, dur, name='body line 2'))
    items.append(gloss_button(37, 753, 328, dur, 'Pay ₹836 now', name='cta · Pay now', label_x=147.23, label_top=770))
    return items


def build(out_path: str):
    t = timeline()
    dur = ENTER_MS + DISMISS_MS + 30
    doc = Doc('Freebie Friday · Pay now overlay', W, H, dur)
    scrim = Node('scrim', 'shape', items=[
        group([rect(W, H, 0, W / 2, H / 2), {'ty': 'fl', 'c': {'a': 0, 'k': [25 / 255, 25 / 255, 25 / 255, 1]}, 'o': {'a': 0, 'k': 30 * 0.78}, 'r': 1, 'nm': 'fill'}],
              'blur tint (expo-blur dark, intensity 30) — add BackdropFilter blur 6 in Flutter', dur),
        group([rect(W, H, 0, W / 2, H / 2), {'ty': 'fl', 'c': {'a': 0, 'k': [22 / 255, 22 / 255, 22 / 255, 1]}, 'o': {'a': 0, 'k': 80}, 'r': 1, 'nm': 'fill'}],
              'scrim #161616 80%', dur)],
                 xf=Xf(opacity=A(lambda ms: 100 * t['scrim'](ms), 'opacity')))
    clip = rounded_rect_path(PAD[0], PAD[1], PAD[2], PAD[3], 31)
    inner = Node('sheet clip', 'group', masks=[clip], children=[rings_group(t, dur), Node('content', 'shape', items=foreground(dur))])
    sheet = Node('sheet', 'group', xf=Xf(pos=A(lambda ms: (0, t['y'](ms)), 'pos')),
                 children=[Node('sheet body', 'shape', items=sheet_content(dur)), inner])
    doc.marker('enter', 0, ENTER_MS)
    doc.marker('dismiss', ENTER_MS, ENTER_MS + DISMISS_MS)
    doc.marker('haptic_success', 320, 320)
    doc.save([scrim, sheet], out_path)
    return t


if __name__ == '__main__':
    import sys
    tl = build(sys.argv[1])
    print('spring settles at', round(tl['y_in_end']), 'ms')
