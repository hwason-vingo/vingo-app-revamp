"""SVG path data → Lottie paths. Icons are read straight from src/icons/Icon.tsx (24 grid, 1.75 stroke)."""
from __future__ import annotations

import os
import re
from functools import lru_cache

from svgelements import Arc, Close, CubicBezier, Line, Move, Path, QuadraticBezier

from lottie import fill, group, path, stroke

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
STROKE_WIDTH = 1.75


@lru_cache(None)
def icon_paths() -> dict[str, list[tuple[str, str]]]:
    src = open(os.path.join(ROOT, 'src', 'icons', 'Icon.tsx')).read()
    out: dict[str, list[tuple[str, str]]] = {}
    for m in re.finditer(r"'([a-z0-9-]+)':\s*\[(.*?)\n  \]", src, re.S):
        out[m.group(1)] = re.findall(r"d:\s*'([^']+)',\s*mode:\s*'(stroke|fill)'", m.group(2))
    return out


def svg_to_shapes(d: str, scale: float = 1.0, ox: float = 0.0, oy: float = 0.0, name: str = 'path') -> list[dict]:
    p = Path(d)
    p.approximate_arcs_with_cubics()
    shapes = []
    cur: list | None = None
    closed = False

    def P(pt):
        return [ox + pt.x * scale, oy + pt.y * scale]

    def flush():
        nonlocal cur, closed
        if cur and len(cur) > 0:
            if closed and len(cur) > 1:
                f, l = cur[0], cur[-1]
                if abs(f[0][0] - l[0][0]) < 1e-6 and abs(f[0][1] - l[0][1]) < 1e-6:
                    f[1] = l[1]
                    cur.pop()
            shapes.append(path([v for v, _, _ in cur], [i for _, i, _ in cur], [o for _, _, o in cur], closed, name))
        cur, closed = None, False

    for seg in p:
        if isinstance(seg, Move):
            flush()
            cur = [[P(seg.end), [0, 0], [0, 0]]]
        elif isinstance(seg, Line):
            cur.append([P(seg.end), [0, 0], [0, 0]])
        elif isinstance(seg, QuadraticBezier):
            s0, c, e = P(seg.start), P(seg.control), P(seg.end)
            c1 = [s0[0] + 2 / 3 * (c[0] - s0[0]), s0[1] + 2 / 3 * (c[1] - s0[1])]
            c2 = [e[0] + 2 / 3 * (c[0] - e[0]), e[1] + 2 / 3 * (c[1] - e[1])]
            cur[-1][2] = [c1[0] - cur[-1][0][0], c1[1] - cur[-1][0][1]]
            cur.append([e, [c2[0] - e[0], c2[1] - e[1]], [0, 0]])
        elif isinstance(seg, CubicBezier):
            c1, c2, e = P(seg.control1), P(seg.control2), P(seg.end)
            cur[-1][2] = [c1[0] - cur[-1][0][0], c1[1] - cur[-1][0][1]]
            cur.append([e, [c2[0] - e[0], c2[1] - e[1]], [0, 0]])
        elif isinstance(seg, Close):
            if cur and seg.end is not None and seg.start is not None and (abs(seg.end.x - seg.start.x) > 1e-6 or abs(seg.end.y - seg.start.y) > 1e-6):
                cur.append([P(seg.end), [0, 0], [0, 0]])
            closed = True
            flush()
        elif isinstance(seg, Arc):  # already converted
            pass
    flush()
    return shapes


def icon(name: str, size: float, color: str, x: float, y: float, dur: float, filled: bool | None = None) -> dict:
    """Icon `name` at `size`, top-left at (x, y), as in <Icon name size color />."""
    s = size / 24
    items = []
    for i, (d, mode) in enumerate(icon_paths()[name]):
        shp = svg_to_shapes(d, s, x, y, f'{name} {i}')
        if mode == 'stroke' and not filled:
            items.append(group(shp + [stroke(color, STROKE_WIDTH)], f'{name} {i}', dur))  # <Icon> keeps 1.75 px on screen at any size
        else:
            items.append(group(shp + [fill(color)], f'{name} {i}', dur))
    return group(items, f'icon · {name}', dur)
