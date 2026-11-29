"""'Welcome to Vingo' splash overlay as Lottie JSON (transparent, 402x874, 2.8s @60fps).
Logo = official Vingo wordmark (Figma Logo/Wordmark), text = Plus Jakarta Sans converted to vector shapes,
so the file plays in any Lottie player with no font dependency. Tagline from the Cover page."""
import json, math, re
from fontTools.ttLib import TTFont
from fontTools.pens.recordingPen import RecordingPen
from fontTools.pens.basePen import decomposeQuadraticSegment

import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # prototypes/onboarding
FONTS = os.environ.get('FONTS_DIR', os.path.join(ROOT, 'node_modules/@fontsource/plus-jakarta-sans/files'))
FR, OP, W, H = 60, 168, 402, 874
WHITE, YELLOW = [1,1,1,1], [1, 218/255, 42/255, 1]
PILLAR = {'People.':[1,76/255,54/255,1], 'Possibilities.':[251/255,139/255,201/255,1], 'Progress.':[49/255,167/255,254/255,1]}  # pillar/people, access, progress

static = lambda v: {"a":0,"k":v}
def ease_out(t): return 1 - (1 - t) ** 3
def ease_back(t, s=1.9): t -= 1; return 1 + (s + 1) * t**3 + s * t**2
def track(t0, dur, a, b, fn=ease_out, dims=None, step=2):
    """Sampled keyframes from value a→b between frames t0..t0+dur (held outside)."""
    ks = []
    frames = sorted(set([0] + list(range(int(t0), int(t0 + dur) + 1, step)) + [int(t0 + dur), OP]))
    for f in frames:
        u = min(1, max(0, (f - t0) / dur)); e = fn(u)
        v = [ai + (bi - ai) * e for ai, bi in zip(a, b)] if isinstance(a, list) else a + (b - a) * e
        k = {"t": f, "s": [round(x, 3) for x in (v if isinstance(v, list) else [v])]}
        if f != OP: k["i"] = {"x":[1],"y":[1]}; k["o"] = {"x":[0],"y":[0]}
        ks.append(k)
    return {"a":1, "k":ks}

def contour_to_lottie(pts):  # pts: list of (x,y, in_tangent, out_tangent) absolute
    return {"c": True, "v": [[round(p[0],3), round(p[1],3)] for p in pts],
            "i": [[round(p[2][0],3), round(p[2][1],3)] for p in pts], "o": [[round(p[3][0],3), round(p[3][1],3)] for p in pts]}

# ---------- SVG path (M C L H V Z absolute, multi-subpath) -> contours ----------
def svg_contours(d, sx, sy, ox, oy):
    toks = re.findall(r'[MCLHVZ]|-?\d*\.?\d+(?:e-?\d+)?', d); k = 0; cmd = None; cur = (0,0); cs = []; c = None
    T = lambda x, y: (ox + x * sx, oy + y * sy)
    def num(): nonlocal k; v = float(toks[k]); k += 1; return v
    while k < len(toks):
        if toks[k].isalpha(): cmd = toks[k]; k += 1
        if cmd == 'Z':
            if c and len(c) > 1 and abs(c[-1]['p'][0]-c[0]['p'][0]) < 1e-3 and abs(c[-1]['p'][1]-c[0]['p'][1]) < 1e-3:
                c[0]['i'] = c[-1]['i']; c.pop()
            if c: cs.append(c); c = None
            continue
        if cmd == 'M': cur = (num(), num()); c = [{'p': cur, 'i': (0,0), 'o': (0,0)}]; continue
        if cmd == 'C':
            x1,y1,x2,y2,x,y = num(),num(),num(),num(),num(),num()
            c[-1]['o'] = (x1-cur[0], y1-cur[1]); c.append({'p': (x,y), 'i': (x2-x, y2-y), 'o': (0,0)}); cur = (x,y)
        elif cmd in 'LHV':
            if cmd == 'L': p = (num(), num())
            elif cmd == 'H': p = (num(), cur[1])
            else: p = (cur[0], num())
            c.append({'p': p, 'i': (0,0), 'o': (0,0)}); cur = p
    out = []
    for c in cs:
        out.append(contour_to_lottie([(*T(*n['p']), (n['i'][0]*sx, n['i'][1]*sy), (n['o'][0]*sx, n['o'][1]*sy)) for n in c]))
    return out

# ---------- font glyphs -> contours ----------
class Font:
    def __init__(self, path):
        self.f = TTFont(path); self.gs = self.f.getGlyphSet(); self.cmap = self.f.getBestCmap(); self.upm = self.f['head'].unitsPerEm; self.hmtx = self.f['hmtx']
    def width(self, s, size): return sum(self.hmtx[self.cmap[ord(ch)]][0] for ch in s) * size / self.upm
    def glyph(self, ch, size, x0, base):
        name = self.cmap[ord(ch)]; pen = RecordingPen(); self.gs[name].draw(pen); sc = size / self.upm
        P = lambda p: (x0 + p[0] * sc, base - p[1] * sc)
        contours = []; cur = None; start = None
        for op, args in pen.value:
            if op == 'moveTo': cur = [{'p': P(args[0]), 'i': (0,0), 'o': (0,0)}]; start = args[0]; last = args[0]
            elif op == 'lineTo': cur.append({'p': P(args[0]), 'i': (0,0), 'o': (0,0)}); last = args[0]
            elif op == 'qCurveTo':
                pts = list(args)
                if pts[-1] is None:  # closed all-off-curve contour
                    pts = pts[:-1]; pts.append(((pts[-1][0]+pts[0][0])/2, (pts[-1][1]+pts[0][1])/2))
                for (c1, p1) in decomposeQuadraticSegment(pts):
                    a, cq, b = P(last), P(c1), P(p1)
                    o = ((cq[0]-a[0])*2/3, (cq[1]-a[1])*2/3); i = ((cq[0]-b[0])*2/3, (cq[1]-b[1])*2/3)
                    cur[-1]['o'] = o; cur.append({'p': b, 'i': i, 'o': (0,0)}); last = p1
            elif op == 'curveTo':
                c1, c2, p1 = args; a, b = P(last), P(p1); q1, q2 = P(c1), P(c2)
                cur[-1]['o'] = (q1[0]-a[0], q1[1]-a[1]); cur.append({'p': b, 'i': (q2[0]-b[0], q2[1]-b[1]), 'o': (0,0)}); last = p1
            elif op in ('closePath', 'endPath'):
                if len(cur) > 1 and abs(cur[-1]['p'][0]-cur[0]['p'][0]) < 1e-3 and abs(cur[-1]['p'][1]-cur[0]['p'][1]) < 1e-3:
                    cur[0]['i'] = cur[-1]['i']; cur.pop()
                contours.append(contour_to_lottie([(*n['p'], n['i'], n['o']) for n in cur])); cur = None
        return contours, self.hmtx[name][0] * sc

def shape_group(contours, color, nm):
    it = [{"ty":"sh","nm":f"c{j}","ks":static(c)} for j, c in enumerate(contours)]
    it += [{"ty":"fl","c":static(color),"o":static(100),"r":1,"nm":"fill"},
           {"ty":"tr","p":static([0,0]),"a":static([0,0]),"s":static([100,100]),"r":static(0),"o":static(100),"sk":static(0),"sa":static(0)}]
    return {"ty":"gr","nm":nm,"it":it}

def layer(ind, nm, shapes, p, o, s=static([100,100,100]), a=(0,0)):
    return {"ddd":0,"ind":ind,"ty":4,"nm":nm,"sr":1,"ao":0,"ip":0,"op":OP,"st":0,"bm":0,
            "ks":{"o":o,"r":static(0),"p":p,"a":static([a[0],a[1],0]),"s":s},"shapes":shapes}

semi = Font(f'{FONTS}/plus-jakarta-sans-latin-600-normal.woff')
bold = Font(f'{FONTS}/plus-jakarta-sans-latin-700-normal.woff')
layers = []

# 1) "Welcome to"
txt, size, base = "Welcome to", 20, 300
x = (W - semi.width(txt, size)) / 2; cont = []
for ch in txt:
    if ch == ' ': x += semi.hmtx[semi.cmap[32]][0] * size / semi.upm; continue
    c, adv = semi.glyph(ch, size, x, base); cont += c; x += adv
layers.append(layer(0, "Welcome to", [shape_group(cont, WHITE, "text")], track(6, 30, [0,18,0], [0,0,0]), track(6, 22, 0, 100)))

# 2) Vingo wordmark (white on photo, per brand rules), letter by letter
LOGO = open(f'{ROOT}/carousel/vingo-logo.svg').read()
paths = re.findall(r' d="([^"]+)"', LOGO)
LW = 216; sc = LW / 120; lx = (W - LW) / 2; ly = 318
for i, d in enumerate(paths):
    t0 = 20 + i * 5
    # each letter springs up from below with a little overshoot
    cx = lx + [12, 29, 48, 77, 106][i] * sc; cy = ly + 30 * sc
    layers.append(layer(0, f"Logo letter {i+1}", [shape_group(svg_contours(d, sc, sc, lx, ly), WHITE, "letter")],
        track(t0, 36, [cx, cy + 46, 0], [cx, cy, 0], ease_back), track(t0, 12, 0, 100),
        s=track(t0, 36, [86,86,100], [100,100,100], ease_back), a=(cx, cy)))

# 3) brand-yellow accent stroke draws under the logo
ay = ly + 36 * sc + 16
accent = {"ty":"gr","nm":"accent","it":[
    {"ty":"sh","nm":"line","ks":static({"c":False,"v":[[W/2-58,ay],[W/2+58,ay]],"i":[[0,0],[0,0]],"o":[[0,0],[0,0]]})},
    {"ty":"st","c":static(YELLOW),"o":static(100),"w":static(5),"lc":2,"lj":2,"nm":"stroke"},
    {"ty":"tm","s":track(64, 30, 50, 0),"e":track(64, 30, 50, 100),"o":static(0),"m":1,"nm":"trim"},
    {"ty":"tr","p":static([0,0]),"a":static([0,0]),"s":static([100,100]),"r":static(0),"o":static(100),"sk":static(0),"sa":static(0)}]}
layers.append(layer(0, "Accent", [accent], static([0,0,0]), static(100)))

# 4) tagline: People. Possibilities. Progress. — each full stop in its pillar colour
words, size, base = ["People.", "Possibilities.", "Progress."], 17, ay + 46
space = bold.hmtx[bold.cmap[32]][0] * size / bold.upm
x = (W - sum(bold.width(w, size) for w in words) - space * 2) / 2
for wi, w in enumerate(words):
    body, dot = [], []
    for ch in w:
        c, adv = bold.glyph(ch, size, x, base); (dot if ch == '.' else body).extend(c); x += adv
    x += space
    t0 = 84 + wi * 12
    layers.append(layer(0, f"Tagline {w}", [shape_group(dot, PILLAR[w], "stop"), shape_group(body, WHITE, "word")],
        track(t0, 30, [0,14,0], [0,0,0]), track(t0, 20, 0, 100)))

for i, L in enumerate(layers, start=1): L["ind"] = i
anim = {"v":"5.9.0","fr":FR,"ip":0,"op":OP,"w":W,"h":H,"nm":"Vingo · Welcome splash","ddd":0,"assets":[],"layers":layers,"markers":[]}
out = f'{ROOT}/splash/welcome-splash.json'
json.dump(anim, open(out,'w'), separators=(',',':'))
print(out, round(len(open(out).read())/1024), 'KB', len(layers), 'layers')
