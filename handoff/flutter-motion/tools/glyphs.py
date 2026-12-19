"""Text → vector outlines with the app's own font (Plus Jakarta Sans), shaped by HarfBuzz (kerning, ligatures),
so text in the Lottie files looks exactly like the app without needing fonts at runtime.

Vertical placement follows the CSS line box the app renders on web: the font's hhea ascent + descent is
centred in `line_height`, and the baseline sits `ascent` below the top of that content area.
"""
from __future__ import annotations

import os
from functools import lru_cache

import uharfbuzz as hb
from fontTools.pens.basePen import BasePen
from fontTools.ttLib import TTFont

from lottie import fill, group, path

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
FONT_DIR = os.path.join(ROOT, 'node_modules', '@expo-google-fonts', 'plus-jakarta-sans')
WEIGHTS = {'Regular': '400Regular', 'Medium': '500Medium', 'SemiBold': '600SemiBold', 'Bold': '700Bold', 'ExtraBold': '800ExtraBold'}


@lru_cache(None)
def font(weight: str):
    d = WEIGHTS[weight]
    p = os.path.join(FONT_DIR, d, f'PlusJakartaSans_{d}.ttf')
    blob = hb.Blob.from_file_path(p)
    face = hb.Face(blob)
    hbf = hb.Font(face)
    tt = TTFont(p)
    upm = tt['head'].unitsPerEm
    hhea = tt['hhea']
    return hbf, tt, upm, hhea.ascent, -hhea.descent


class _Pen(BasePen):
    def __init__(self, glyphset, s, ox, oy):
        super().__init__(glyphset)
        self.s, self.ox, self.oy = s, ox, oy
        self.contours: list[list] = []
        self.cur: list | None = None

    def P(self, pt):
        return [self.ox + pt[0] * self.s, self.oy - pt[1] * self.s]

    def _moveTo(self, pt):
        self.cur = [[self.P(pt), [0, 0], [0, 0]]]  # vertex, in, out

    def _lineTo(self, pt):
        self.cur.append([self.P(pt), [0, 0], [0, 0]])

    def _curveToOne(self, p1, p2, p3):
        a, b, c = self.P(p1), self.P(p2), self.P(p3)
        prev = self.cur[-1]
        prev[2] = [a[0] - prev[0][0], a[1] - prev[0][1]]
        self.cur.append([c, [b[0] - c[0], b[1] - c[1]], [0, 0]])

    def _closePath(self):
        if self.cur and len(self.cur) > 1:
            first, last = self.cur[0], self.cur[-1]
            if abs(first[0][0] - last[0][0]) < 1e-6 and abs(first[0][1] - last[0][1]) < 1e-6:
                first[1] = last[1]
                self.cur.pop()
        if self.cur:
            self.contours.append(self.cur)
        self.cur = None

    _endPath = _closePath


def measure(text: str, weight: str, size: float, letter_spacing: float = 0) -> float:
    hbf, tt, upm, asc, desc = font(weight)
    buf = hb.Buffer()
    buf.add_str(text)
    buf.guess_segment_properties()
    hb.shape(hbf, buf, {'kern': True, 'liga': True})
    s = size / upm
    return sum(p.x_advance for p in buf.glyph_positions) * s + letter_spacing * len(buf.glyph_infos)


def run_paths(text: str, weight: str, size: float, x: float, baseline: float, letter_spacing: float = 0, tnum: bool = False):
    hbf, tt, upm, asc, desc = font(weight)
    buf = hb.Buffer()
    buf.add_str(text)
    buf.guess_segment_properties()
    feats = {'kern': True, 'liga': True}
    if tnum:
        feats['tnum'] = True
    hb.shape(hbf, buf, feats)
    s = size / upm
    gs = tt.getGlyphSet()
    order = tt.getGlyphOrder()
    shapes = []
    pen_x = x
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        name = order[info.codepoint]
        pen = _Pen(gs, s, pen_x + pos.x_offset * s, baseline - pos.y_offset * s)
        gs[name].draw(pen)
        for c in pen.contours:
            shapes.append(path([v for v, _, _ in c], [i for _, i, _ in c], [o for _, _, o in c], True, f'glyph {name}'))
        pen_x += pos.x_advance * s + letter_spacing
    return shapes, pen_x - x


def baseline_for(weight: str, size: float, line_height: float, top: float) -> float:
    hbf, tt, upm, asc, desc = font(weight)
    s = size / upm
    return top + (line_height - (asc + desc) * s) / 2 + asc * s


def text_line(runs, size: float, line_height: float, top: float, dur: float, *, x: float = 0, width: float | None = None,
              align: str = 'left', letter_spacing: float = 0, name: str = 'text', tnum: bool = False) -> dict:
    """One line of mixed-weight runs [(text, weight, color)] as a Lottie group of filled outline groups.
    With `width`, align is 'left' | 'center' | 'right' inside [x, x + width]. Baseline uses the first run's weight."""
    total = sum(measure(t, w, size, letter_spacing) for t, w, _ in runs)
    if width is not None and align == 'center':
        cx = x + (width - total) / 2
    elif width is not None and align == 'right':
        cx = x + width - total
    else:
        cx = x
    base = baseline_for(runs[0][1], size, line_height, top)
    groups = []
    for t, w, col in runs:
        shapes, adv = run_paths(t, w, size, cx, base, letter_spacing, tnum)
        groups.append(group(shapes + [fill(col)], f'{name} · {t.strip()[:24]}', dur))
        cx += adv
    return group(groups, name, dur)


def text_block(lines, size: float, line_height: float, top: float, dur: float, **kw) -> list[dict]:
    """Several lines (each a list of runs), stacked by line height."""
    return [text_line(runs, size, line_height, top + i * line_height, dur, name=f"{kw.get('name', 'text')} · line {i + 1}",
                      **{k: v for k, v in kw.items() if k != 'name'}) for i, runs in enumerate(lines)]
