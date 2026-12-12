# Ice Stomp v7 textures.
#   python make_ice_tex5.py
#  frozen_floor.png  (512, tileable)  - top of the frozen-floor plates: pale glassy ice, white frost patches, fine cracks
#  ice_impact.png    (1024 RGBA)      - the stomp impact: an angular shattered-ice crack burst (straight segments with
#                                       sharp kinks + broken polygon rings), white lines with a soft blue glow, matching
#                                       the faceted crystals (replaces the teal lightning-style frost disk)
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import os, math, random

HERE = os.path.dirname(os.path.abspath(__file__))
def save(a, name, mode):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(os.path.join(HERE, name))

def pnoise(n, cells, seed):
    """Tileable smooth noise: a random grid tiled 3x3, upscaled, centre crop."""
    g = np.random.default_rng(seed).random((cells, cells))
    t = np.tile(g, (3, 3))
    im = Image.fromarray((t * 255).astype(np.uint8)).resize((n * 3, n * 3), Image.BICUBIC)
    return np.asarray(im).astype(np.float32)[n:2 * n, n:2 * n] / 255

# ---------- frozen floor (tileable) ----------
N = 512
frost = pnoise(N, 8, 1) * 0.35 + pnoise(N, 32, 2) * 0.35 + pnoise(N, 128, 3) * 0.3
base = np.array([118, 172, 222]); pale = np.array([214, 236, 252])
col = base + (pale - base) * np.clip((frost - 0.42) * 1.3, 0, 1)[..., None] * 0.8
crk = Image.new("L", (N, N), 0); d = ImageDraw.Draw(crk); r = random.Random(4)
for k in range(26):
    x, y, a = r.uniform(0, N), r.uniform(0, N), r.uniform(0, math.tau)
    for s in range(r.randint(2, 5)):
        L = r.uniform(25, 70)
        nx, ny = x + math.cos(a) * L, y + math.sin(a) * L
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                d.line((x + ox, y + oy, nx + ox, ny + oy), fill=r.randint(140, 230), width=1)
        x, y, a = nx, ny, a + r.uniform(-0.7, 0.7)
crk = np.asarray(crk.filter(ImageFilter.GaussianBlur(0.6))).astype(np.float32) / 255
col = col * (1 - 0.7 * crk[..., None]) + np.array([240, 250, 255]) * 0.7 * crk[..., None]
save(col, "frozen_floor.png", "RGB")
emis = np.clip(0.18 + 0.35 * np.clip((frost - 0.45) * 2, 0, 1) + 0.6 * crk, 0, 1)
save(emis * 255, "frozen_floor_emissive.png", "L")

# ---------- shattered-ice impact ----------
D = 1024; c = D / 2
lines = Image.new("L", (D, D), 0); dl = ImageDraw.Draw(lines); r = random.Random(17)
def crack(x, y, a, length, w, depth):
    walked = 0
    while walked < length:
        seg = r.uniform(34, 70)
        nx, ny = x + math.cos(a) * seg, y + math.sin(a) * seg
        if math.hypot(nx - c, ny - c) > c * 0.94: break
        dl.line((x, y, nx, ny), fill=255, width=max(1, int(w)))
        if depth > 0 and r.random() < 0.12:
            crack(nx, ny, a + r.choice((-1, 1)) * r.uniform(0.5, 0.95), length * 0.35, w * 0.65, depth - 1)
        x, y, walked = nx, ny, walked + seg
        a += r.uniform(-0.2, 0.2)                       # sharp kinks: straight segments, angular turns
        w *= 0.9
spokes = 13
angs = [k / spokes * math.tau + r.uniform(-0.18, 0.18) for k in range(spokes)]
for a in angs:
    crack(c + math.cos(a) * 14, c + math.sin(a) * 14, a, c * r.uniform(0.6, 0.9), 8, 1)
# broken polygon rings between the spokes (like shattered glass)
for rad, keep in ((0.18, 1.0), (0.34, 0.92), (0.52, 0.8), (0.72, 0.6)):
    pts = [(c + math.cos(a) * c * rad * r.uniform(0.9, 1.1), c + math.sin(a) * c * rad * r.uniform(0.9, 1.1)) for a in angs]
    for k in range(spokes):
        if r.random() < keep:
            dl.line((pts[k], pts[(k + 1) % spokes]), fill=230, width=5 if rad < 0.4 else 3)
core = np.asarray(lines).astype(np.float32) / 255
glow = np.asarray(lines.filter(ImageFilter.GaussianBlur(9))).astype(np.float32) / 255
yy, xx = np.mgrid[0:D, 0:D].astype(np.float32)
rr = np.hypot(xx - c, yy - c) / c
burst = np.exp(-(rr / 0.16) ** 2) * 0.9 + np.exp(-(rr / 0.42) ** 2) * 0.25      # bright frosty centre
fade = np.clip((1 - rr) / 0.25, 0, 1)
alpha = np.clip(core + glow * 1.3 + burst, 0, 1) * fade
colr = np.stack([150 + 105 * np.maximum(core, burst), 205 + 50 * np.maximum(core, burst), np.full_like(core, 255)], -1)
save(np.concatenate([colr, alpha[..., None] * 255], -1), "ice_impact.png", "RGBA")

pv = Image.new("RGB", (1100, 520), (14, 18, 30))
pv.paste(Image.open(os.path.join(HERE, "frozen_floor.png")).resize((500, 500)), (10, 10))
im = Image.open(os.path.join(HERE, "ice_impact.png")).resize((500, 500)); pv.paste(im, (560, 10), im)
pv.save(os.path.join(HERE, "ice_tex5_preview.png")); print("tex5 written")
