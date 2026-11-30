"""1) Key the flat #A875F4 background out of generated parts (with colour decontamination so
glassy/translucent edges re-composite exactly onto the purple screen).
2) Split the Figma box composite (box + 5 items) into separate PNGs by alpha connected components."""
import os, numpy as np
from PIL import Image
from collections import deque
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GEN, SRC, OUT = f'{ROOT}/art/gen', f'{ROOT}/art/src', f'{ROOT}/art/parts'
os.makedirs(OUT, exist_ok=True)

def key(name, t0=16, t1=70):
    im = np.asarray(Image.open(f'{GEN}/{name}_raw.png').convert('RGB')).astype(np.float32)
    h, w, _ = im.shape
    border = np.concatenate([im[:8].reshape(-1,3), im[-8:].reshape(-1,3), im[:, :8].reshape(-1,3), im[:, -8:].reshape(-1,3)])
    bg = np.median(border, axis=0)
    d = np.sqrt(((im - bg) ** 2).sum(-1))
    a = np.clip((d - t0) / (t1 - t0), 0, 1)
    a = a * a * (3 - 2 * a)                                   # smoothstep
    safe = np.maximum(a, 1e-3)[..., None]
    fg = np.clip((im - (1 - safe) * bg) / safe, 0, 255)       # un-mix the background from edge pixels
    out = np.dstack([fg, a * 255]).astype(np.uint8)
    img = Image.fromarray(out, 'RGBA'); bb = img.getchannel('A').point(lambda v: 255 if v > 6 else 0).getbbox()
    img = img.crop(bb); img.save(f'{OUT}/{name}.png', optimize=True)
    print(name, 'bg', bg.round(), '->', img.size)

for n in ['shield', 'badge', 'magnifier', 'podium', 'van', 'parcel', 'house']: key(n)

# --- split the box composite ---
im = Image.open(f'{SRC}/box.png').convert('RGBA'); A = np.asarray(im)[:, :, 3] > 20
h, w = A.shape; lab = np.zeros((h, w), np.int32); n = 0; comps = []
for y in range(h):
    for x in range(w):
        if A[y, x] and not lab[y, x]:
            n += 1; q = deque([(y, x)]); lab[y, x] = n; cnt = 0; x0 = x1 = x; y0 = y1 = y
            while q:
                cy, cx = q.popleft(); cnt += 1; x0 = min(x0, cx); x1 = max(x1, cx); y0 = min(y0, cy); y1 = max(y1, cy)
                for dy, dx in ((1,0),(-1,0),(0,1),(0,-1)):
                    ny, nx = cy + dy, cx + dx
                    if 0 <= ny < h and 0 <= nx < w and A[ny, nx] and not lab[ny, nx]: lab[ny, nx] = n; q.append((ny, nx))
            if cnt > 400: comps.append((n, x0, y0, x1, y1))
names = {}
for (i, x0, y0, x1, y1) in comps:
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    if y0 > 450: nm = 'box'
    elif cx > 540 and cy > 250: nm = 'guitar'
    elif cx > 500: nm = 'headphones'
    elif cx < 200 and cy < 200: nm = 'watch'
    elif cy > 300: nm = 'camera'
    else: nm = 'phone'
    # dilate the component mask by 2px so soft edges are kept
    m = (lab == i)
    from PIL import ImageFilter
    mi = Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))
    piece = Image.new('RGBA', im.size); piece.paste(im, (0, 0), mi)
    piece = piece.crop((max(0, x0 - 3), max(0, y0 - 3), min(w, x1 + 4), min(h, y1 + 4)))
    piece.save(f'{OUT}/box_{nm}.png', optimize=True); print('box part', nm, piece.size, 'at', (x0, y0))
