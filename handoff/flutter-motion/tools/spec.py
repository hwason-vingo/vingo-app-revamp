"""Writes ../motion-spec.json: every animation in the Freebie Friday flow, machine-readable.
Numbers come from the same modules that build the Lottie files, so the spec and the files can't drift apart."""
from __future__ import annotations

import json
import os

import rn

HERE = os.path.dirname(__file__)
OUT = os.path.join(HERE, '..', 'motion-spec.json')


def spring(name, s: rn.Spring, frm=0.0, to=1.0, rn_config=None):
    return {'type': 'spring', 'name': name, 'rn': rn_config, 'mass': 1, 'stiffness': round(s.stiffness, 4), 'damping': round(s.damping, 4),
            'dampingRatio': round(s.zeta, 4), 'settles_ms': round(s.settle_ms(frm, to)), 'rest_threshold': 0.001,
            'flutter': f'SpringDescription(mass: 1, stiffness: {round(s.stiffness, 4)}, damping: {round(s.damping, 4)})'}


def T(prop, keys, curve='easeInOutQuad', unit=None, note=None):
    d = {'property': prop, 'keys_ms': [[k, v] for k, v in keys], 'curve_per_segment': curve, 'extrapolate': 'clamp'}
    if unit:
        d['unit'] = unit
    if note:
        d['note'] = note
    return d


def anim(id_, name, start, dur, props, trigger='screen clock', loop=None, lottie=None, source=None, note=None):
    d = {'id': id_, 'name': name, 'trigger': trigger, 'start_ms': start, 'duration_ms': dur, 'properties': props}
    if loop:
        d['loop'] = loop
    if lottie:
        d['lottie'] = lottie
    if source:
        d['source'] = source
    if note:
        d['note'] = note
    return d


CURVES = {
    'linear': {'rn': 'Easing.linear', 'formula': 't', 'flutter': 'Curves.linear'},
    'easeInQuad': {'rn': 'Easing.in(Easing.quad)', 'formula': 't²', 'flutter': 'RnCurve(RnEasing.easeInQuad)'},
    'easeOutQuad': {'rn': 'Easing.out(Easing.quad)', 'formula': '1 − (1 − t)²', 'flutter': 'RnCurve(RnEasing.easeOutQuad)'},
    'easeInOutQuad': {'rn': 'Easing.inOut(Easing.quad)', 'formula': 't < .5 ? 2t² : 1 − 2(1 − t)²', 'flutter': 'RnCurve(RnEasing.easeInOutQuad)', 'note': 'default of motion.tsx kf()'},
    'easeInCubic': {'rn': 'Easing.in(Easing.cubic)', 'formula': 't³', 'flutter': 'RnCurve(RnEasing.easeInCubic)'},
    'easeOutCubic': {'rn': 'Easing.out(Easing.cubic)', 'formula': '1 − (1 − t)³', 'flutter': 'RnCurve(RnEasing.easeOutCubic)',
                     'note': 'default of fx.tsx useTimeline(). Not Flutter Curves.easeOutCubic (a bezier approximation).'},
    'easeInOutCubic': {'rn': 'Easing.inOut(Easing.cubic)', 'formula': 't < .5 ? 4t³ : 1 − 4(1 − t)³', 'flutter': 'RnCurve(RnEasing.easeInOutCubic)'},
    'easeInOutSine': {'rn': 'Easing.inOut(Easing.sin)', 'formula': '(1 − cos(πt)) / 2', 'flutter': 'RnCurve(RnEasing.easeInOutSine)'},
    'easeOutBack(1.3)': {'rn': 'Easing.out(Easing.back(1.3))', 'formula': '1 − b(1 − t), b(x) = x²(2.3x − 1.3)', 'flutter': 'RnCurve(RnEasing.easeOutBack(1.3))'},
    'easeOutBack(1.25)': {'rn': 'Easing.out(Easing.back(1.25))', 'formula': '1 − b(1 − t), b(x) = x²(2.25x − 1.25)', 'flutter': 'RnCurve(RnEasing.easeOutBack(1.25))'},
    'rnTimingDefault': {'rn': 'Animated.timing default = Easing.inOut(Easing.ease), ease = bezier(.42, 0, 1, 1)', 'flutter': 'RnCurve(RnEasing.timingDefault)'},
}

GW, MO, WP, BR = 'src/screens/events/win/GoldWin.tsx', 'src/screens/events/win/motion.tsx', 'src/screens/events/win/WonPayOverlay.tsx', 'src/screens/events/bidResult/BidResultScreen.tsx'

pay = {
    'id': 'bid-won-pay', 'name': 'You won the bid! · pay-now overlay', 'figma': '1777:1923', 'source': WP,
    'trigger': 'Shown over the item page when the auction ends and you are the winner. Dismiss: CTA, scrim tap, or swipe down.',
    'lottie': {'screen': 'lottie/screens/ff_pay_now_overlay.json', 'markers': {'enter': [0, 1000], 'dismiss': [1000, 1220]}},
    'animations': [
        anim('pay.scrim.in', 'Scrim fade in', 0, 240, [{'property': 'opacity', 'from': 0, 'to': 1, 'curve': 'easeOutCubic'}], 'mount',
             lottie='lottie/elements/ff_pay_scrim.json', source=f'{WP}:32',
             note='Scrim = expo-blur (dark, intensity 30) + #161616 at 80 %. Flutter: BackdropFilter(ImageFilter.blur(sigmaX: 6, sigmaY: 6)) under the Lottie scrim.'),
        anim('pay.sheet.in', 'Sheet springs up', 0, 1433, [{'property': 'translateY', 'from': 520, 'to': 0, 'unit': 'px',
             'curve': spring('payIn', rn.Spring.physical(220, 20, 1), 520, 0, '{ stiffness: 220, damping: 20, mass: 1 }')}], 'mount', source=f'{WP}:33',
             note='Overshoots to −29 px at ~300 ms; within 0.03 px of rest by 1000 ms; RN stops it at 1433 ms.'),
        anim('pay.rings.in', 'Rings + highlight bloom', 120, 400, [{'property': 'opacity', 'from': 0, 'to': 1, 'curve': 'easeOutCubic'},
             {'property': 'scale', 'from': 0.9, 'to': 1, 'curve': 'easeOutCubic', 'origin': 'sheet centre'}], 'mount', lottie='lottie/elements/ff_pay_rings.json', source=f'{WP}:34,70'),
        anim('pay.haptic', 'Success haptic', 320, 0, [{'property': 'haptic', 'value': 'notification success', 'flutter': 'HapticFeedback.heavyImpact() (or a success pattern plugin)'}], 'mount', source=f'{WP}:36'),
        anim('pay.countdown', 'Countdown tick', 0, 1000, [{'property': 'text', 'value': 'hh:mm:ss to the pay-by deadline, recomputed every 1000 ms (no tween)'}],
             loop={'period_ms': 1000}, source='src/screens/events/win/shared.tsx:42-46'),
        anim('pay.dismiss', 'Dismiss', 0, 220, [{'property': 'translateY', 'from': 'current', 'to': 520, 'curve': 'easeInCubic', 'duration_ms': 220},
             {'property': 'scrim opacity', 'from': 1, 'to': 0, 'curve': 'rnTimingDefault', 'duration_ms': 200}],
             'CTA tap, scrim tap, or swipe released with dy > 110 px or vy > 1 px/ms', source=f'{WP}:41-43'),
        anim('pay.swipe', 'Swipe to dismiss', 0, None, [{'property': 'translateY', 'value': 'follows the finger, max(0, dy)'},
             {'property': 'translateY', 'on_release_short': spring('payBack', rn.Spring.physical(260, 20, 1), 110, 0, '{ stiffness: 260, damping: 20 }')}],
             'vertical drag (> 6 px, more vertical than horizontal)', source=f'{WP}:50-56'),
    ],
}

rays = [{'i': i, 'angle_deg': a, 'start_ms': 380 + i * 62} for i, a in enumerate([-38, 205, 20, 150, -80, 250, 98, -20, 185, 60])]
won = {
    'id': 'bid-won-bagged', 'name': 'You bagged it!', 'figma': '1690:1363', 'source': GW,
    'trigger': 'After payment succeeds. One linear clock t: 0 → 7900 ms. Buttons interactive at 5270; idle loops from 5670. Tap anywhere before 5270 to skip (t → 7900, loops start). Reduce motion: no entrance, end state, twinkle fixed at 0.5. Tap the card (when ready) to replay.',
    'layout_unit': 'u = min(h / 874, w / 390) × (h < 720 ? 0.92 : 1); every px below × u (u = 1 on the 402 × 874 frame)',
    'lottie': {'screen': 'lottie/screens/ff_bagged_it.json', 'markers': {'entrance': [0, 5670], 'idle': [5670, 117470], 'reduced_motion': [117470, 117520],
                                                                         'haptic_success': [1231, 1231], 'interactive': [5270, 5270]}},
    'animations': [
        anim('won.card', 'Card: drops face down, charges, flips, bounces, settles', 0, 4070, [
            T('translateY', [[0, -70], [530, 0], [1130, 0], [1260, -26], [1900, -32], [2110, -8], [2200, 10], [2300, -3], [2400, 0]], unit='px'),
            T('translateX (shake)', [[560 + i * 40, 0 if i in (0, 12) else (4 if i % 2 else -4)] for i in range(13)], 'linear', 'px'),
            T('rotate', [[0, 12], [180, -10], [360, 5], [530, 0], [1130, 0], [1260, -5], [1900, -2], [2110, 0]], unit='deg'),
            T('rotateY', [[1130, 0], [1230, 90], [1231, -90], [1360, 14], [1480, 0]], unit='deg', note='perspective 900. Back face (foil + logo) visible for t < 1231, front face (photo) from 1231.'),
            T('scaleX', [[0, 0.66], [530, 0.56], [1000, 0.52], [1130, 0.66], [1300, 1.24], [1420, 1.16], [2110, 1.1], [2200, 1.22], [2300, 1.11], [2400, 1.14], [3400, 1.14], [4070, 1]]),
            T('scaleY', [[0, 0.7], [530, 0.56], [1000, 0.5], [1130, 0.68], [1300, 1.18], [1420, 1.16], [2110, 1.2], [2200, 1.03], [2300, 1.17], [2400, 1.14], [3400, 1.14], [4070, 1]])],
            note='Transform order: perspective → translateY → translateX → rotate → rotateY → scaleX/scaleY, about the card centre (201, 257 + slide_up). '
                 'Phases: 0–530 drop + wobble · 560–1040 shake · 530–1130 squeeze (charge) · 1130–1480 flip · 1900–2400 bounce · 3400–4070 shrink with slide_up. '
                 'Flutter: BaggedItMotion.cardTransform(ms).', source=f'{GW}:224-237'),
        anim('won.rays', 'Rays pulled into the card', 380, 758, [
            {'property': 'per ray', 'rays': rays, 'shape': '34 × 8 bar, radius 4, #E9C25A, at card centre + 96 px (drop), rotated by angle',
             'tracks': [T('translateX (along the ray, from the card centre)', [['at', 135], ['at + 200', 40]], 'easeInQuad', 'px'), T('scaleX', [['at', 0.25], ['at + 110', 1.1], ['at + 200', 0.5]]),
                        {'property': 'opacity', 'value': '1 only during [at, at + 200)'}]}], lottie='lottie/elements/ff_bagged_rays.json', source=f'{MO}:24-38'),
        anim('won.wash', 'White floods to the gold wash', 1030, 100, [T('opacity', [[1030, 0], [1130, 1]], 'linear')], lottie='lottie/elements/ff_bagged_wash.json', source=f'{GW}:212',
             note='events/eob/won wash: #FFE280 → #FFF4CC @55 % → #FFFDF5, from (0.1, 0) to (0.8, 1).'),
        anim('won.haptic', 'Success haptic as the flip lands', 1231, 0, [{'property': 'haptic', 'value': 'notification success'}], source=f'{GW}:188'),
        anim('won.rings', 'Rings ripple out', 1160, 760, [{'property': 'per ring', 'rings': [
            {'start_ms': 1160, 'r': 134, 'stroke': 2.4, 'opacity': 1}, {'start_ms': 1230, 'r': 156, 'stroke': 1, 'opacity': 0.7},
            {'start_ms': 1300, 'r': 180, 'stroke': 1.8, 'opacity': 0.7, 'dash': [0.1, 7.44], 'cap': 'round'}],
            'tracks': [T('opacity', [['at', 0], ['at + 160', 1]], 'linear'), T('scale', [['at', 0.35], ['at + 420', 1.06], ['at + 620', 1]], 'easeOutQuad')],
            'gradient': 'vertical over the circle: gold/400 → gold/700 90 % @50 → gold/400 25 % @82 → 0'}], lottie='lottie/elements/ff_bagged_rings.json', source=f'{GW}:63-86'),
        anim('won.sparkles', 'Sparkle burst', 1135, 1185, [{'property': 'per sparkle', 'counts': {'gold dots': 17, 'white dots': 15, 'stars': 14},
            'tracks': [T('translate', [[1135, '0.25 × target'], ['land', 'target']], 'easeOutCubic', 'px'), T('scale', [[1135, 0.4], [1300, 2.1], ['land + 250', 1]]),
                       {'property': 'opacity', 'value': 'steps 0 → 1 at 1135'}],
            'land_ms': '1750 + (k % 5) × 80, k = i (gold), i + 2 (white), i + 1 (stars)', 'targets': 'GOLD_DOTS / WHITE_DOTS / STARS in GoldWin.tsx (px from the card centre)'}],
            lottie='lottie/elements/ff_bagged_sparkles.json', source=f'{GW}:31-60'),
        anim('won.card.sweep', 'Light sweep across the photo', 1400, 600, [T('translateX', [[1400, -117], [2000, 312]], unit='px', note='band 62.4 × 440, rotated 24°, white 0 → 34 % → 0, clipped to the photo window')],
             lottie='lottie/elements/ff_bagged_card_light.json (card-local)', source=f'{GW}:120'),
        anim('won.pill.roll', '"Highest bid" rolls out, "Won at" rolls in', 2430, 330, [
            T('Highest bid · translateY', [[2430, 0], [2560, 33]], 'easeInQuad', 'px'), T('Highest bid · opacity', [[2430, 1], [2560, 0]], 'linear'),
            T('Won at · translateY', [[2500, -33], [2650, 3], [2760, 0]], 'easeOutQuad', 'px')], source=f'{GW}:145-150'),
        anim('won.copy.headline', 'Eyebrow + headline fade in', 3200, 340, [T('opacity', [[3200, 0], [3540, 1]])], source=f'{GW}:245'),
        anim('won.slide_up', 'Everything slides up into place', 3400, 670, [T('translateY', [[3400, 96], [4070, 0]], unit='px',
            note='moves the card + rings + sparkles group AND the "YOU WON" pill + headline group (the card also shrinks 1.14 → 1, see won.card)')], source=f'{GW}:207,215,246'),
        anim('won.copy.details', 'Sub + paid chip fade in', 4200, 270, [T('opacity', [[4200, 0], [4470, 1]])], source=f'{GW}:249'),
        anim('won.shield.jump', 'Paid shield jumps and flips twice', 4500, 1060, [
            T('translateY', [[4500, 0], [4760, -22], [4900, -20], [5080, 0], [5230, -4], [5560, 0]], unit='px'),
            T('scale', [[4500, 1], [4700, 1.6], [4900, 1.5], [5080, 1], [5120, 0.85], [5230, 1]]),
            T('rotateX', [[4500, 0], [5060, 720]], unit='deg', note='perspective 300')], lottie='lottie/elements/ff_bagged_paid_icon.json', source=f'{GW}:255-258'),
        anim('won.chips', 'Chip burst as the shield lands', 5090, 520, [{'property': 'per chip (7)', 'formula': {
            'angle': 'i / 7 × 2π + 0.4', 'reach': '30 × [1, 0.78, 1.12][i % 3]', 'size': '9 × [1, 0.45, 0.7, 0.35][i % 4]', 'height': 'size × (i odd ? 1 : 0.6)',
            'colour': 'i % 3 == 0 ? #FFFFFF : #E2BC5C'},
            'tracks': [T('opacity', [[5089, 0], [5090, 1], [5402, 1], [5610, 0]], 'linear'), T('translate', [[5090, '0.35 × reach'], [5610, 'reach']], 'easeOutCubic', 'px'),
                       T('rotate', [[5090, 'i × 40'], [5610, 'i × 40 + 160']], unit='deg')]}], lottie='lottie/elements/ff_bagged_paid_icon.json', source=f'{MO}:41-67'),
        anim('won.buttons', 'Buttons fade in (interactive from 5270)', 5270, 300, [T('opacity', [[5270, 0], [5570, 1]])], source=f'{GW}:267'),
        anim('won.idle.twinkle', 'Star twinkle', 5670, 2600, [{'property': 'twinkle', 'keys': '0 → 1 (1300, easeInOutSine) → 0 (1300, easeInOutSine)',
            'mapping': 'odd stars opacity 1 → 0.35, even stars 0.35 → 1'}], loop={'period_ms': 2600, 'forever': True}, lottie='lottie/elements/ff_bagged_sparkles.json#twinkle_loop', source=f'{GW}:177'),
        anim('won.idle.sheen', 'Card sheen', 5670, 4300, [{'property': 'translateX', 'keys': 'wait 3200, then −0.6w → 1.6w over 1100 (easeInOutQuad), jump back'}],
             loop={'period_ms': 4300, 'forever': True}, lottie='lottie/elements/ff_bagged_card_light.json#sheen_loop', source=f'{GW}:178'),
    ],
}


def eob_screen(outcome):
    words = ['So', 'close!'] if outcome == 'line' else ['Not', 'this', 'time']
    a = [
        anim('eob.glow', 'Glow fades in and breathes', 60, 900, [{'property': 'opacity', 'from': 0, 'to': 1, 'curve': 'easeOutCubic'},
             {'property': 'scale', 'loop': 'useLoop(3200, delay 900, easeInOutSine) → [0, .5, 1] → [1, 1.06, 1]'}], 'mount', loop={'period_ms': 3200, 'starts_ms': 900, 'forever': True},
             lottie=f'lottie/elements/ff_eob_halo_{"next_in_line" if outcome == "line" else "lost"}.json', source=f'{BR}:831-832,842'),
        anim('eob.rings', 'Three rings bloom', 200, 1040, [{'property': 'per ring', 'rings': [
            {'start_ms': 200, 'r': 134, 'stroke': 2.5, 'opacity': 1}, {'start_ms': 320, 'r': 156, 'stroke': 1, 'opacity': 0.7},
            {'start_ms': 440, 'r': 180, 'stroke': 1.5, 'opacity': 0.8, 'dash': [1.5, 6]}],
            'tracks': [{'property': 't', 'curve': 'easeOutBack(1.3)', 'duration_ms': 800}, {'property': 'opacity', 'map': 't [0, 0.4] → [0, ring opacity] (clamp)'},
                       {'property': 'scale', 'map': 't [0, 1] → [0.55, 1] (overshoots with the curve)'}]}], 'mount', source=f'{BR}:833-835,843-846'),
        anim('eob.ring3.spin', 'Dashed ring spins', 0, 26000, [{'property': 'rotate', 'from': 0, 'to': 360, 'curve': 'linear'}], 'mount', loop={'period_ms': 26000, 'forever': True}, source=f'{BR}:836'),
        anim('eob.card.rise', 'Card rises into the glow', 380, 900, [{'property': 't', 'curve': 'easeOutBack(1.25)'},
             {'property': 'opacity', 'map': 't [0, 0.3] → [0, 1] (clamp)'}, {'property': 'translateY', 'map': 't → 140 · (1 − t) px'},
             {'property': 'scale', 'map': 't → 0.8 + 0.18 t'}], 'mount', source=f'{BR}:838,854-856'),
        anim('eob.card.float', 'Card floats', 1300, 3600, [{'property': 'translateY', 'loop': 'useLoop(3600, delay 1300, easeInOutSine) → [0, .5, 1] → [0, −6, 0] px (added to the rise)'}],
             'mount', loop={'period_ms': 3600, 'starts_ms': 1300, 'forever': True}, source=f'{BR}:839,855'),
        anim('eob.card.sheen', 'Sheen across the card', 1100, 900, [{'property': 'translateX', 'from': -150, 'to': 284, 'curve': 'easeInOutCubic',
             'band': '80 × 493, rotated 22°, white 0 → 55 % → 0, clipped to the card (188 × 268, r19)'}], 'mount', lottie='lottie/elements/ff_eob_card_sheen.json (card-local)', source=f'{BR}:213-221,840'),
        anim('eob.eyebrow.pop', f'Eyebrow pill pops ("{"#2 IN LINE" if outcome == "line" else "#7 OF 93"}")', 1150, 967, [
            {'property': 't', 'curve': spring('eyebrowPop', rn.Spring.origami(6, 140), 0, 1, '{ friction: 6, tension: 140 }')},
            {'property': 'opacity', 'map': 't [0, 0.5] → [0, 1] (clamp)'}, {'property': 'scale', 'map': 't → 0.6 + 0.4 t'}], 'mount', source=f'{BR}:101,106-107'),
        anim('eob.title.words', 'Title words pop in one by one', 1270, 783 + 90 * (len(words) - 1), [
            {'property': 't (per word)', 'starts_ms': [1150 + 120 + i * 90 for i in range(len(words))], 'words': words,
             'curve': spring('titleWord', rn.Spring.origami(7, 120), 0, 1, '{ friction: 7, tension: 120 }')},
            {'property': 'opacity', 'map': 't [0, 0.6] → [0, 1] (clamp)'}, {'property': 'translateY', 'map': 't → 26 · (1 − t) px'},
            {'property': 'scale', 'map': 't → 0.85 + 0.15 t'}], 'mount', source=f'{BR}:150-157'),
        anim('eob.sub.rise', 'Sub copy rises', 1530, 560, [{'property': 'opacity', 'from': 0, 'to': 1, 'curve': 'easeOutCubic'},
             {'property': 'translateY', 'from': 16, 'to': 0, 'curve': 'easeOutCubic'}], 'mount', source=f'{BR}:115,160-167'),
    ]
    if outcome == 'line':
        a.append(anim('eob.chip.rise', 'Info chip rises', 1670, 560, [{'property': 'opacity', 'from': 0, 'to': 1, 'curve': 'easeOutCubic'},
                      {'property': 'translateY', 'from': 16, 'to': 0, 'curve': 'easeOutCubic'}], 'mount', source=f'{BR}:120'))
    else:
        a.append(anim('eob.rail.rise', '"Still want one?" rail rises', 1710, 560, [{'property': 'opacity', 'from': 0, 'to': 1, 'curve': 'easeOutCubic'},
                      {'property': 'translateY', 'from': 16, 'to': 0, 'curve': 'easeOutCubic'}], 'mount', source=f'{BR}:127'))
    a.append(anim('eob.cta.rise', 'CTA + link rise', 1830, 560, [{'property': 'opacity', 'from': 0, 'to': 1, 'curve': 'easeOutCubic'},
                  {'property': 'translateY', 'from': 30, 'to': 0, 'curve': 'easeOutCubic'}], 'mount', source=f'{BR}:128'))
    f = 'ff_eob_next_in_line' if outcome == 'line' else 'ff_eob_lost'
    return {'id': f'bid-result-final-{outcome}', 'name': 'End of bid · next in line' if outcome == 'line' else 'End of bid · lost',
            'figma': '1690:1518' if outcome == 'line' else '1690:1628', 'source': BR,
            'trigger': 'Shown when the auction ends and you are not the winner. Everything starts at mount (t = 0). Tap the hero to replay.',
            'metal': 'SILVER (#FFFFFF … #8C8880, glow #FFFFFF)' if outcome == 'line' else 'ROSE (#FFE9DF … #8E4A36, glow #FFC9B5)',
            'lottie': {'screen': f'lottie/screens/{f}.json', 'markers': {'entrance': [0, 2400], 'idle': [2400, 236400]},
                       'note': 'idle = 234 s so the 26 s spin and 3.6 s float repeat exactly; the glow breathe runs at 3205.5 ms there (app 3200 ms). The halo element file is exact (208 s idle).'},
            'animations': a}


micro = [
    anim('micro.press', 'Press feedback', 0, 0, [{'property': 'scale', 'value': 0.98, 'note': 'instant while pressed, no tween'}], 'press',
         source='src/screens/events/win/shared.tsx:85, BidResultScreen.tsx:139, finalParts.tsx:30, ProductCard.tsx:60',
         note='Gloss CTAs, result CTAs, rail items, product cards. Flutter: AnimatedScale(duration: Duration.zero) or Transform.scale in a GestureDetector.'),
    anim('micro.link', 'Link press', 0, 0, [{'property': 'opacity', 'value': 0.6}], 'press', source=f'{GW}:269', note='"View order"'),
    anim('micro.bottom_sheet', 'Bid sheet slides up', 0, 280, [{'property': 'translateY', 'from': 'sheet height (729)', 'to': 0, 'curve': 'easeOutCubic'}], 'mount',
         source='src/app/overlays.tsx:21', note='Scrim appears instantly (no fade).'),
    anim('micro.slide_to_confirm', 'Slide to place bid', 0, None, [
        {'property': 'thumb translateX', 'value': 'follows the finger, clamped 0 … max, max = track width − 52 (thumb) − 2 × PAD'},
        {'property': 'label opacity', 'map': 'x [0, 0.6 · max] → [1, 0] (clamp)'},
        {'property': 'on release ≥ 85 %', 'to': 'max', 'duration_ms': 120, 'curve': 'rnTimingDefault', 'then': 'onConfirm()'},
        {'property': 'on release < 85 %', 'to': 0, 'curve': spring('slideSnapBack', rn.Spring.bounciness(6), 200, 0, '{ bounciness: 6 }')},
        {'property': 'on gesture cancel', 'to': 0, 'curve': spring('default', rn.Spring.origami(), 200, 0, '{} (friction 7, tension 40)')}],
        'drag', source='src/components/SlideToConfirm.tsx:40-60'),
]

RX = 'lib/vingo/bid/reactions.dart (main branch)'
reactions = [
    anim('reaction.float', 'Reaction float (one per tap)', 0, 1800, [
        {'property': 'translateY', 'formula': '−360 · (0.6t + 0.4 · (1 − (1 − t)²))', 'unit': 'dp', 'note': 't = elapsed / 1800, linear clock'},
        {'property': 'translateX', 'formula': 'drift · t^1.2 + wobble · (sin(2π · 1.1t + phase) − sin(phase)) + jitter', 'unit': 'dp',
         'random': 'drift −26…−8, wobble 4…7, phase 0…2π, jitter ±6 (per float)'},
        {'property': 'scale', 'formula': '0–160 ms: 0.6 → 1 easeOutBack(1.4); then 1 → 0.5 easeInOutQuad over the rest'},
        {'property': 'opacity', 'formula': '0–100 ms: 0 → 1 easeOutQuad; hold to 60 %; then → 0 easeInQuad'},
        {'property': 'rotate', 'formula': 'r0 + 6 · sin(2π · 0.9t + phase2)', 'unit': 'deg', 'random': 'r0 −10…10, phase2 0…2π'},
        {'property': 'shadow', 'value': '#00000040, blur 8, offset (0, 3)'}],
        'tap an emoji in the picker', lottie='lottie/reactions/ff_reaction_<emoji>.json (markers a, b, c: three fixed paths)',
        source=RX,
        note='46 dp emoji, drawn in front of the picker wash. Starts with its bottom-centre 6 dp above the reaction button\'s top-centre. Max 24 alive; the oldest goes first. Selection haptic per tap.'),
    anim('reaction.ambient', 'Other people\'s reactions', 0, 1800, [
        {'property': 'all', 'value': 'same as reaction.float, at 24 dp and 0.7 × the opacity'}],
        'live feed (demo: one every 350–1200 ms, 55 % 🔥)', lottie='same files, markers ambient_a, ambient_b, ambient_c',
        source=RX),
    anim('reaction.picker', 'Emoji picker opens / closes', 0, 1000, [
        {'property': 'progress v', 'from': 0, 'to': 1, 'curve': spring('pickerOpen', rn.Spring.physical(320, 24), 0, 1, 'stiffness 320, damping 24'),
         'close': '180 ms cubic(0.32, 0, 0.67, 0) back to 0'},
        {'property': 'pill opacity', 'formula': 'clamp(v)'},
        {'property': 'pill scale', 'formula': '0.4 + 0.6 · v', 'origin': 'right edge of the pill'},
        {'property': 'page wash (white)', 'formula': '0.62 · clamp(v)'},
        {'property': 'cells', 'value': 'each pops in 0.3 → 1 after 30 · (4 − i) + 40 ms (nearest the button first)',
         'curve': spring('cellIn', rn.Spring.physical(420, 16), 0.3, 1, 'stiffness 420, damping 16')},
        {'property': 'button glyph', 'value': '🔥 opacity 1 − 2v, scale 1 − 0.4v; + opacity 2v − 1, rotate −45° · v (reads as ×)'}],
        'tap the reaction button', lottie='lottie/reactions/ff_reaction_picker.json (markers open, close; 402 × 874 full screen)', source=RX,
        note='Stays open while you tap; closes after 4 s without a tap, on ×, or on a tap outside.'),
    anim('reaction.button.press', 'Reaction button press', 0, None, [
        {'property': 'scale', 'from': 1, 'to': 0.9, 'curve': spring('press', rn.Spring.physical(900, 60), 1, 0.9, 'stiffness 900, damping 60')},
        {'property': 'scale (release)', 'from': 0.9, 'to': 1, 'curve': spring('release', rn.Spring.physical(420, 18), 0.9, 1, 'stiffness 420, damping 18')}],
        'tap', source='lib/vingo/widgets/primitives.dart · Pressable'),
    anim('reaction.cell.pop', 'Picker emoji press', 0, None, [
        {'property': 'scale', 'from': 1, 'to': 1.25, 'curve': spring('press', rn.Spring.physical(900, 60), 1, 1.25, 'stiffness 900, damping 60')},
        {'property': 'scale (release)', 'from': 1.25, 'to': 1, 'curve': spring('release', rn.Spring.physical(420, 18), 1.25, 1, 'stiffness 420, damping 18')}],
        'tap', source='lib/vingo/widgets/primitives.dart · Pressable'),
]
for a in reactions:
    a['flutter'] = 'dart/reaction_float.dart · ' + {
        'reaction.float': 'ReactionLayer + ReactionLayerController.spawn (or ReactionLottieFloat)', 'reaction.ambient': 'ReactionLayerController.spawnAmbient',
        'reaction.picker': 'ReactionMotion.pickerOpenSpring / pickerOut / pickerOutCurve / pickerScaleFrom / washOpacity / cellInSpring',
        'reaction.button.press': 'ReactionMotion.pressScale, pressSpring, releaseSpring',
        'reaction.cell.pop': 'ReactionMotion.cellPop, pressSpring, releaseSpring'}[a['id']]

spec_only = [
    {'id': 'spec.live_rows', 'name': 'Live position rows', 'status': 'In the Figma motion spec only (not built in the prototype)',
     'spec': 'Rows fade + slide in 200 ms when your position changes.'},
    {'id': 'spec.slide_haptic', 'name': 'Slide-to-bid haptic', 'status': 'Figma spec only', 'spec': 'Light haptic on confirm; spring back when released short.'},
    {'id': 'spec.navigation', 'name': 'Screen transitions', 'status': 'Prototype cuts between screens', 'spec': 'Use the platform default page transition; overlays animate themselves as above.'},
]

legacy = {
    'note': 'Older Events-tab prototype (FreebieCollectibleScreen, Figma 229:719). Not part of the final Dev handoff flow; listed for completeness.',
    'source': 'src/screens/events/FreebieCollectibleScreen.tsx',
    'animations': [
        {'name': 'Card sheen loop', 'spec': 'translateX −1.1w → 1.1w over 1600 ms easeInOutCubic, then 1600 ms pause, forever (band 0.5w × 1.6h, rotated 20°)', 'source': ':61-63, CollectibleCard.tsx:34-44'},
        {'name': 'Price pop on a new bid', 'spec': 'scale → 1.18 over 140 ms easeOutQuad, then spring to 1',
         'spring': spring('pricePop', rn.Spring.origami(4, 160), 1.18, 1, '{ friction: 4, tension: 160 }'), 'source': ':50-51'},
        {'name': 'Carousel snap', 'spring': spring('carousel', rn.Spring.origami(8, 60), 0, 1, '{ friction: 8, tension: 60 }'),
         'spec': 'neighbours: tilt ±14°, scale 0.93, translateY 16, opacity 0.75', 'source': ':79'},
        {'name': 'Card ↔ grid toggle', 'spec': '520 ms cubic-bezier(0.2, 0.8, 0.2, 1); card view opacity [0, .5] → [1, 0], scale 1 → 0.55', 'source': ':102,104-105'},
        {'name': 'Expand card', 'spring': spring('expand', rn.Spring.origami(9, 48), 0, 1, '{ friction: 9, tension: 48 }'), 'source': ':114'},
        {'name': 'Collapse card', 'spring': spring('collapse', rn.Spring.origami(10, 60), 1, 0, '{ friction: 10, tension: 60, restDisplacementThreshold: 0.01 }'), 'source': ':117'},
    ],
}

doc = {
    'name': 'Vingo · Freebie Friday · motion spec',
    'generated_from': 'the React Native prototype in this repo (exact values, not eyeballed)',
    'conventions': {
        'time': 'milliseconds from the moment each screen / overlay mounts (its own clock)',
        'units': 'logical px on the 402 × 874 design frame; angles in degrees; opacity 0…1',
        'keys_ms': '[[ms, value], …] interpolated per segment with curve_per_segment, clamped (RN interpolate / motion.tsx kf)',
        'transforms': 'about the element centre, in RN order (translate → rotate → rotateY/X → scale)',
        'springs': 'RN Animated.spring physics; Flutter SpringDescription(mass: 1, stiffness, damping) with Tolerance(0.001, 0.001) is identical',
    },
    'curves': CURVES,
    'screens': [pay, won, eob_screen('line'), eob_screen('lost')],
    'micro_interactions': micro,
    'reactions': reactions,
    'spec_only': spec_only,
    'legacy_events_tab_prototype': legacy,
}

FLUTTER = {
    'pay.scrim.in': 'PayNowMotion.scrim(ms)', 'pay.sheet.in': 'PayNowMotion.sheetY(ms)', 'pay.rings.in': 'PayNowMotion.rings(ms), ringsScale(ms)',
    'pay.haptic': 'PayNowMotion.hapticSuccessAtMs', 'pay.dismiss': 'PayNowMotion.dismissY(ms, from), dismissScrim(ms)',
    'pay.swipe': 'PayNowMotion.swipeDismissDistance / swipeDismissVelocity, RnSpring.payBack',
    'won.card': 'BaggedItMotion.cardTransform(ms), showBack(ms)', 'won.rays': 'BaggedItMotion.rayAngles, rayTx(i), rayScaleX(i)',
    'won.wash': 'BaggedItMotion.washOpacity', 'won.haptic': 'BaggedItMotion.hapticSuccessAtMs',
    'won.rings': 'BaggedItMotion.ringStarts, ringOpacity(at), ringScale(at)', 'won.sparkles': 'BaggedItMotion.sparkleFly / sparkleScale / sparkleVisible',
    'won.card.sweep': 'BaggedItMotion.sweepTx', 'won.pill.roll': 'BaggedItMotion.highestTy, highestOpacity, wonAtTy',
    'won.copy.headline': 'BaggedItMotion.headlineOpacity', 'won.slide_up': 'BaggedItMotion.slideUp', 'won.copy.details': 'BaggedItMotion.detailsOpacity',
    'won.shield.jump': 'BaggedItMotion.shieldTy, shieldScale, shieldRotXDeg', 'won.chips': 'BaggedItMotion.chipsAt, chipsLife',
    'won.buttons': 'BaggedItMotion.buttonsOpacity', 'won.idle.twinkle': 'BaggedItMotion.twinkle(msSinceLoops)', 'won.idle.sheen': 'BaggedItMotion.sheen(msSinceLoops)',
    'eob.glow': 'EndOfBidMotion.glowOpacity(ms), glowScale(ms)', 'eob.rings': 'EndOfBidMotion.ring / ringOpacity / ringScale (ms, k)',
    'eob.ring3.spin': 'EndOfBidMotion.ring3TurnDeg(ms)', 'eob.card.rise': 'EndOfBidMotion.card / cardOpacity / cardScale (ms)',
    'eob.card.float': 'EndOfBidMotion.cardTy(ms) (rise + float)', 'eob.card.sheen': 'EndOfBidMotion.sheenTx(ms)',
    'eob.eyebrow.pop': 'EndOfBidMotion.eyebrow(ms)', 'eob.title.words': 'EndOfBidMotion.word(ms, i)',
    'eob.sub.rise': 'EndOfBidMotion.rise(ms, 380)', 'eob.chip.rise': 'EndOfBidMotion.rise(ms, 520)', 'eob.rail.rise': 'EndOfBidMotion.rise(ms, 560)',
    'eob.cta.rise': 'EndOfBidMotion.rise(ms, 680), translateY 30 · (1 − t)',
    'micro.press': 'MicroMotion.pressScale', 'micro.link': 'MicroMotion.linkPressedOpacity', 'micro.bottom_sheet': 'MicroMotion.bottomSheetIn, bottomSheetCurve',
    'micro.slide_to_confirm': 'MicroMotion.slideThreshold, slideFinish, slideFinishCurve, slideLabelOpacity, RnSpring.slideSnapBack / defaultSpring',
}
for sc in doc['screens']:
    for a in sc['animations']:
        if a['id'] in FLUTTER:
            a['flutter'] = 'dart/vingo_motion.dart · ' + FLUTTER[a['id']]
for a in micro:
    a['flutter'] = 'dart/vingo_motion.dart · ' + FLUTTER[a['id']]

if __name__ == '__main__':
    with open(OUT, 'w') as f:
        json.dump(doc, f, indent=1, ensure_ascii=False)
    n = sum(len(s['animations']) for s in doc['screens']) + len(micro) + len(reactions)
    print('wrote', os.path.relpath(OUT), n, 'animations')
