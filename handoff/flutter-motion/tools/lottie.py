"""A small Lottie (Bodymovin 5.x) writer that only uses features the Flutter `lottie` package renders:
shape / image / precomp / null layers, rect / ellipse / path shapes, solid + gradient fills and strokes,
dashes, layer masks, markers. No expressions, no 3D layers, no effects, no text layers.

Animated values are functions of time in milliseconds. They are sampled at 240 Hz (plus any exact
breakpoints) and reduced to the fewest linear keyframes that stay within a tolerance of the exact curve,
so what plays in Lottie is the app's own curve to within ~0.05 px / 0.1 % (see `TOL`).
"""
from __future__ import annotations

import base64
import json
import math
from dataclasses import dataclass, field
from typing import Any, Callable, Sequence

FPS = 60
MS = 1000 / FPS
SAMPLE_MS = 1000 / 240

# max deviation from the exact curve, per property kind
TOL = {'pos': 0.05, 'scale': 0.1, 'rot': 0.05, 'opacity': 0.1, 'size': 0.05, 'generic': 0.05}

Val = Any  # float | tuple
Fn = Callable[[float], Val]


def frame(ms: float) -> float:
    return round(ms / MS, 3)


def hex_rgba(c: str) -> tuple[float, float, float, float]:
    c = c.strip()
    if c.startswith('rgba') or c.startswith('rgb'):
        nums = [float(x) for x in c[c.index('(') + 1:c.index(')')].split(',')]
        a = nums[3] if len(nums) > 3 else 1.0
        return nums[0] / 255, nums[1] / 255, nums[2] / 255, a
    h = c.lstrip('#')
    if len(h) == 3:
        h = ''.join(ch * 2 for ch in h)
    r, g, b = int(h[0:2], 16) / 255, int(h[2:4], 16) / 255, int(h[4:6], 16) / 255
    a = int(h[6:8], 16) / 255 if len(h) == 8 else 1.0
    return r, g, b, a


# ───────────────────────── animated properties ─────────────────────────
@dataclass
class Anim:
    fn: Fn
    t0: float = 0
    t1: float | None = None  # defaults to the comp duration
    breaks: Sequence[float] = ()
    kind: str = 'generic'


def A(fn: Fn, kind: str = 'generic', t0: float = 0, t1: float | None = None, breaks: Sequence[float] = ()) -> Anim:
    return Anim(fn, t0, t1, breaks, kind)


def _as_tuple(v: Val) -> tuple[float, ...]:
    return tuple(v) if isinstance(v, (tuple, list)) else (float(v),)


def _simplify(ts: list[float], vs: list[tuple[float, ...]], tol: float) -> list[int]:
    keep = {0, len(ts) - 1}
    stack = [(0, len(ts) - 1)]
    while stack:
        a, b = stack.pop()
        if b - a < 2:
            continue
        ta, tb = ts[a], ts[b]
        worst, wi = -1.0, -1
        for i in range(a + 1, b):
            r = (ts[i] - ta) / (tb - ta) if tb > ta else 0
            d = max(abs(vs[i][k] - (vs[a][k] + r * (vs[b][k] - vs[a][k]))) for k in range(len(vs[i])))
            if d > worst:
                worst, wi = d, i
        if worst > tol:
            keep.add(wi)
            stack += [(a, wi), (wi, b)]
    return sorted(keep)


def bake(anim: Anim, dur: float, scale: Callable[[tuple[float, ...]], list[float]] = list) -> dict:
    t1 = dur if anim.t1 is None else anim.t1
    ts = set()
    t = anim.t0
    while t < t1:
        ts.add(round(t, 4))
        t += SAMPLE_MS
    ts.add(round(t1, 4))
    for b in anim.breaks:
        if anim.t0 <= b <= t1:
            ts.add(round(b, 4))
    tl = sorted(ts)
    vs = [_as_tuple(anim.fn(t)) for t in tl]
    if all(max(abs(a - b) for a, b in zip(v, vs[0])) < 1e-9 for v in vs):
        return {'a': 0, 'k': scale(vs[0])}
    idx = _simplify(tl, vs, TOL.get(anim.kind, TOL['generic']))
    keys = []
    n = len(vs[0])
    for j, i in enumerate(idx):
        sv = scale(vs[i])
        sv = [round(x, 3) for x in sv] if isinstance(sv, list) else [round(sv, 3)]
        k = {'t': frame(tl[i]), 's': sv}
        if j < len(idx) - 1:
            k['i'] = {'x': 1, 'y': 1}  # linear segment (same for every dimension)
            k['o'] = {'x': 0, 'y': 0}
        keys.append(k)
    return {'a': 1, 'k': keys}


def prop(v: Val | Anim, dur: float, scale: Callable[[tuple[float, ...]], list[float]] = list) -> dict:
    if isinstance(v, Anim):
        return bake(v, dur, scale)
    return {'a': 0, 'k': scale(_as_tuple(v))}


# ───────────────────────── shapes ─────────────────────────
def rect(w: float, h: float, r: float = 0, cx: float = 0, cy: float = 0) -> dict:
    return {'ty': 'rc', 'd': 1, 's': {'a': 0, 'k': [w, h]}, 'p': {'a': 0, 'k': [cx, cy]}, 'r': {'a': 0, 'k': r}, 'nm': 'rect'}


def ellipse(w: float, h: float, cx: float = 0, cy: float = 0) -> dict:
    return {'ty': 'el', 'd': 1, 's': {'a': 0, 'k': [w, h]}, 'p': {'a': 0, 'k': [cx, cy]}, 'nm': 'ellipse'}


def path(v: list, i: list, o: list, closed: bool = True, name: str = 'path') -> dict:
    return {'ty': 'sh', 'd': 1, 'ks': {'a': 0, 'k': {'i': i, 'o': o, 'v': v, 'c': closed}}, 'nm': name}


def rounded_rect_path(x: float, y: float, w: float, h: float, r: float) -> dict:
    """Rounded rect as a clockwise bezier path (masks, clips). `i`/`o` are tangents relative to each vertex."""
    r = min(r, w / 2, h / 2)
    k = 0.5522847498 * r
    v = [[x + r, y], [x + w - r, y], [x + w, y + r], [x + w, y + h - r], [x + w - r, y + h], [x + r, y + h], [x, y + h - r], [x, y + r]]
    i = [[-k, 0], [0, 0], [0, -k], [0, 0], [k, 0], [0, 0], [0, k], [0, 0]]
    o = [[0, 0], [k, 0], [0, 0], [0, k], [0, 0], [-k, 0], [0, 0], [0, -k]]
    return {'i': i, 'o': o, 'v': v, 'c': True}


def fill(color: str, opacity: float = 100) -> dict:
    r, g, b, a = hex_rgba(color)
    return {'ty': 'fl', 'c': {'a': 0, 'k': [r, g, b, 1]}, 'o': {'a': 0, 'k': opacity * a}, 'r': 1, 'nm': 'fill'}


def _grad_k(stops: Sequence[tuple[float, str, float]]) -> list[float]:
    """stops: (offset, color, opacity 0..1)."""
    cs: list[float] = []
    os_: list[float] = []
    for off, col, op in stops:
        r, g, b, a = hex_rgba(col)
        cs += [off, r, g, b]
        os_ += [off, op * a]
    return cs + os_


def gfill(stops, start, end, radial: bool = False, opacity: float = 100) -> dict:
    return {'ty': 'gf', 'o': {'a': 0, 'k': opacity}, 'r': 1, 't': 2 if radial else 1,
            's': {'a': 0, 'k': list(start)}, 'e': {'a': 0, 'k': list(end)},
            'h': {'a': 0, 'k': 0}, 'a': {'a': 0, 'k': 0},
            'g': {'p': len(stops), 'k': {'a': 0, 'k': _grad_k(stops)}}, 'nm': 'gradient fill'}


def stroke(color: str, width: float, opacity: float = 100, cap: str = 'round', dash: tuple[float, float] | None = None) -> dict:
    r, g, b, a = hex_rgba(color)
    s = {'ty': 'st', 'c': {'a': 0, 'k': [r, g, b, 1]}, 'o': {'a': 0, 'k': opacity * a}, 'w': {'a': 0, 'k': width},
         'lc': {'butt': 1, 'round': 2, 'square': 3}[cap], 'lj': 2 if cap == 'round' else 1, 'ml': 4, 'nm': 'stroke'}
    if dash:
        s['d'] = [{'n': 'd', 'nm': 'dash', 'v': {'a': 0, 'k': dash[0]}}, {'n': 'g', 'nm': 'gap', 'v': {'a': 0, 'k': dash[1]}},
                  {'n': 'o', 'nm': 'offset', 'v': {'a': 0, 'k': 0}}]
    return s


def gstroke(stops, start, end, width: float, opacity: float = 100, cap: str = 'round', dash: tuple[float, float] | None = None) -> dict:
    s = gfill(stops, start, end, False, opacity)
    s.update({'ty': 'gs', 'w': {'a': 0, 'k': width}, 'lc': {'butt': 1, 'round': 2, 'square': 3}[cap], 'lj': 2, 'ml': 4, 'nm': 'gradient stroke'})
    del s['r']
    if dash:
        s['d'] = [{'n': 'd', 'nm': 'dash', 'v': {'a': 0, 'k': dash[0]}}, {'n': 'g', 'nm': 'gap', 'v': {'a': 0, 'k': dash[1]}},
                  {'n': 'o', 'nm': 'offset', 'v': {'a': 0, 'k': 0}}]
    return s


def tr(dur: float, p=(0, 0), a=(0, 0), s=(100, 100), r=0, o=100) -> dict:
    return {'ty': 'tr', 'p': prop(p, dur), 'a': prop(a, dur), 's': prop(s, dur), 'r': prop(r, dur), 'o': prop(o, dur),
            'sk': {'a': 0, 'k': 0}, 'sa': {'a': 0, 'k': 0}, 'nm': 'transform'}


def group(items: list, name: str, dur: float, **t) -> dict:
    """A shape group. Lists of sub-groups are given bottom → top (like JSX) and reversed here, because Lottie
    draws the first item on top. Lists of primitives + fill/stroke keep Lottie order (styles apply to shapes above them)."""
    if items and all(i.get('ty') == 'gr' for i in items):
        items = list(reversed(items))
    return {'ty': 'gr', 'nm': name, 'np': len(items), 'it': items + [tr(dur, **t)]}


# ───────────────────────── scene graph ─────────────────────────
@dataclass
class Xf:
    """Transform: x' = pos + R(rot) · S(scale) · (x − anchor). Each field static or Anim."""
    pos: Any = (0, 0)
    anchor: Any = (0, 0)
    scale: Any = (100, 100)
    rot: Any = 0
    opacity: Any = 100


@dataclass
class Node:
    name: str
    kind: str  # 'group' | 'shape' | 'image'
    children: list['Node'] = field(default_factory=list)  # group: bottom → top
    items: list = field(default_factory=list)  # shape: Lottie shape items (bottom → top)
    xf: Xf = field(default_factory=Xf)
    masks: list[dict] = field(default_factory=list)  # bezier dicts in this node's local space
    image: str | None = None  # asset id
    size: tuple[float, float] = (0, 0)  # image size
    ip: float | None = None
    op: float | None = None
    st: float = 0  # time offset for precomp instances (ms)
    ref: str | None = None  # reuse an existing precomp asset


M = 2000  # precomp margin: local (0, 0) sits at (M, M) so nothing negative is clipped


class Doc:
    def __init__(self, name: str, w: float, h: float, dur_ms: float):
        self.name, self.w, self.h, self.dur = name, w, h, dur_ms
        self.assets: list[dict] = []
        self.markers: list[dict] = []
        self._ids = 0
        self.images: dict[str, dict] = {}

    def image_asset(self, aid: str, path_: str, w: int, h: int) -> str:
        if aid not in self.images:
            mime = 'image/png' if path_.endswith('.png') else 'image/jpeg'
            with open(path_, 'rb') as f:
                data = base64.b64encode(f.read()).decode()
            self.images[aid] = {'id': aid, 'w': w, 'h': h, 'u': '', 'p': f'data:{mime};base64,{data}', 'e': 1, 'nm': aid}
        return aid

    def marker(self, name: str, start_ms: float, end_ms: float):
        self.markers.append({'tm': frame(start_ms), 'cm': name, 'dr': round(frame(end_ms) - frame(start_ms), 4)})

    def _ks(self, xf: Xf, offset=(0.0, 0.0), dur: float | None = None, parent=(0.0, 0.0)) -> dict:
        d = self.dur if dur is None else dur
        ox, oy = offset
        px, py = parent
        return {'o': prop(xf.opacity, d, lambda v: v[0]),
                'r': prop(xf.rot, d, lambda v: v[0]),
                'p': prop(xf.pos, d, lambda v: [v[0] + px, v[1] + py, 0]),
                'a': prop(xf.anchor, d, lambda v: [v[0] + ox, v[1] + oy, 0]),
                's': prop(xf.scale, d, lambda v: [v[0], v[1], 100])}

    def _layers(self, nodes: list[Node], offset=(0.0, 0.0), dur: float | None = None) -> list[dict]:
        d = self.dur if dur is None else dur
        out = []
        for n in reversed(nodes):  # Lottie: first layer is on top
            self._ids += 1
            ip = frame(n.ip) if n.ip is not None else 0
            op = frame(n.op) if n.op is not None else frame(d) + 1  # +1: still drawn on the comp's last frame
            L: dict[str, Any] = {'ddd': 0, 'ind': self._ids, 'nm': n.name, 'sr': 1, 'ao': 0, 'ip': ip, 'op': op,
                                 'st': frame(n.st), 'bm': 0}
            if n.kind == 'shape':
                L['ty'] = 4
                L['ks'] = self._ks(n.xf, (0, 0), d, offset)
                L['shapes'] = list(reversed(n.items))
                lo = (0, 0)
            elif n.kind == 'image':
                L['ty'] = 2
                L['refId'] = n.image
                L['ks'] = self._ks(n.xf, (0, 0), d, offset)
                lo = (0, 0)
            else:
                L['ty'] = 0
                if n.ref:
                    L['refId'] = n.ref
                else:
                    aid = f'comp_{len(self.assets)}_{n.name}'
                    asset = {'id': aid, 'nm': n.name, 'fr': FPS, 'layers': []}
                    self.assets.append(asset)
                    asset['layers'] = self._layers(n.children, (M, M), d)
                    L['refId'] = aid
                L['w'] = 2 * M
                L['h'] = 2 * M
                L['ks'] = self._ks(n.xf, (M, M), d, offset)
                lo = (M, M)
            if n.masks:
                L['hasMask'] = True
                L['masksProperties'] = [{'inv': False, 'mode': 'a', 'nm': f'mask {i}', 'o': {'a': 0, 'k': 100}, 'x': {'a': 0, 'k': 0},
                                         'pt': {'a': 0, 'k': _shift_path(m, lo)}} for i, m in enumerate(n.masks)]
            out.append(L)
        return out

    def define(self, node: Node, dur: float | None = None) -> str:
        """Register a group as a reusable precomp asset and return its id (for looping instances).
        `dur` = the precomp's own length (e.g. one loop period)."""
        aid = f'comp_{len(self.assets)}_{node.name}'
        asset = {'id': aid, 'nm': node.name, 'fr': FPS, 'layers': []}
        self.assets.append(asset)
        asset['layers'] = self._layers(node.children, (M, M), dur)
        return aid

    def build(self, root: list[Node]) -> dict:
        layers = self._layers(root)
        doc = {'v': '5.12.1', 'fr': FPS, 'ip': 0, 'op': frame(self.dur), 'w': self.w, 'h': self.h, 'nm': self.name, 'ddd': 0,
               'assets': list(self.images.values()) + self.assets, 'layers': layers, 'markers': self.markers}
        return doc

    def save(self, root: list[Node], path_: str) -> dict:
        doc = _compact(self.build(root))
        with open(path_, 'w') as f:
            json.dump(doc, f, separators=(',', ':'), ensure_ascii=False)
        return doc


def _compact(o):
    """Round every float to 3 decimals (0.001 px / 0.001 frame / 0.03 % colour) to keep files small."""
    if isinstance(o, float):
        r = round(o, 3)
        return int(r) if r == int(r) else r
    if isinstance(o, list):
        return [_compact(v) for v in o]
    if isinstance(o, dict):
        return {k: _compact(v) for k, v in o.items()}
    return o


def _shift_path(m: dict, off) -> dict:
    ox, oy = off
    return {'i': m['i'], 'o': m['o'], 'v': [[x + ox, y + oy] for x, y in m['v']], 'c': m.get('c', True)}


def loop_instances(name: str, ref: str, period: float, start: float, end: float, xf: Xf | None = None,
                   phase: float = 0, hold_last: bool = False) -> list[Node]:
    """Sequential instances of a looping precomp, so a loop plays seamlessly from `start` to `end`.
    `phase` = how far into the loop the first instance already is at `start`."""
    out = []
    t = start - phase
    k = 0
    while t < end:
        out.append(Node(f'{name} · {k + 1}', 'group', ref=ref, xf=xf or Xf(), ip=max(t, start), op=min(t + period, end), st=t))
        t += period
        k += 1
    if hold_last and out:  # keep the final frame drawn when `end` is the comp's last frame
        out[-1].op = end + MS
    return out
