# Lightning Aura (H) textures - Unreal-style electric VFX: hot white cores with a blue-violet glow, all additive-ready
# (RGB = colour, A = intensity). Our own procedural art.
#   python make_lightning_tex.py
# Outputs (this folder):
#   bolt_flipbook.png   1024x1024  4x4 flipbook of branching bolts (left -> right), for crackle particles
#   beam_core.png       256x64     beam texture: white core + soft glow across the width (V), slight flicker along U
#   spark.png           32x128     vertical streak (VelocityParallel sparks)
#   glow.png            128x128    soft radial glow
#   ground_ring.png     1024x1024  electric ring for the ground under the player (zig-zag crackle ring + faint field)
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import os, math, random

HERE = os.path.dirname(os.path.abspath(__file__))
CORE = np.array([255, 255, 255]); GLOW = np.array([120, 160, 255])

def compose(core, glow, out, size=None):
    """core/glow: float 0..1 masks -> RGBA where the core is white and the glow blue-violet."""
    a = np.clip(core + glow, 0, 1)
    w = np.clip(core / np.maximum(a, 1e-4), 0, 1)[..., None]
    rgb = CORE * w + GLOW * (1 - w)
    img = Image.fromarray(np.concatenate([rgb, a[..., None] * 255], -1).astype(np.uint8), "RGBA")
    img.save(os.path.join(HERE, out))

def bolt_points(x0, y0, x1, y1, rough, depth, rnd):
    pts = [(x0, y0), (x1, y1)]
    disp = rough
    for _ in range(depth):
        new = [pts[0]]
        for (ax, ay), (bx, by) in zip(pts, pts[1:]):
            mx, my = (ax + bx) / 2, (ay + by) / 2
            dx, dy = bx - ax, by - ay
            L = math.hypot(dx, dy) or 1
            off = rnd.uniform(-disp, disp)
            new += [(mx - dy / L * off, my + dx / L * off), (bx, by)]
        pts = new; disp *= 0.55
    return pts

def draw_bolt(d, pts, width, val):
    for a, b in zip(pts, pts[1:]):
        d.line((a, b), fill=val, width=max(1, int(width)))

# ---------- bolt flipbook ----------
F, G = 256, 4
core_img = Image.new("L", (F * G, F * G), 0); dc = ImageDraw.Draw(core_img)
rnd = random.Random(3)
for k in range(G * G):
    ox, oy = (k % G) * F, (k // G) * F
    y0, y1 = oy + F / 2 + rnd.uniform(-30, 30), oy + F / 2 + rnd.uniform(-30, 30)
    main = bolt_points(ox + 8, y0, ox + F - 8, y1, 46, 6, rnd)
    draw_bolt(dc, main, 3, 255)
    for b in range(rnd.randint(1, 3)):                              # branches
        i = rnd.randint(8, len(main) - 12)
        bx, by = main[i]
        ang = rnd.uniform(-1.0, 1.0)
        L = rnd.uniform(40, 95)
        ex = min(ox + F - 6, bx + math.cos(ang) * L); ey = min(oy + F - 6, max(oy + 6, by + math.sin(ang) * L))
        draw_bolt(dc, bolt_points(bx, by, ex, ey, 18, 4, rnd), 2, 200)
core = np.asarray(core_img).astype(np.float32) / 255
glow = (np.asarray(core_img.filter(ImageFilter.GaussianBlur(4))).astype(np.float32) / 255 * 1.6 +
        np.asarray(core_img.filter(ImageFilter.GaussianBlur(12))).astype(np.float32) / 255 * 1.2)
compose(core, np.clip(glow, 0, 1) * 0.9, "bolt_flipbook.png")

# ---------- beam core ----------
BW, BH = 256, 64
v = np.linspace(-1, 1, BH)[:, None] * np.ones((1, BW))
fl = 0.85 + 0.15 * np.asarray(Image.fromarray((np.random.default_rng(5).random((1, 32)) * 255).astype(np.uint8)).resize((BW, 1), Image.BICUBIC)).astype(np.float32) / 255
core = np.exp(-(v / 0.09) ** 2) * fl
glow = (np.exp(-(v / 0.35) ** 2) * 0.55 + np.exp(-(v / 0.8) ** 2) * 0.2) * fl
compose(core, glow, "beam_core.png")

# ---------- spark streak ----------
SW, SH = 32, 128
x = np.linspace(-1, 1, SW)[None, :] * np.ones((SH, 1)); y = np.linspace(-1, 1, SH)[:, None] * np.ones((1, SW))
along = np.clip(1 - np.abs(y) ** 1.5, 0, 1)
core = np.exp(-(x / 0.12) ** 2) * along
glow = np.exp(-(x / 0.45) ** 2) * along * 0.5
compose(core, glow, "spark.png")

# ---------- soft glow ----------
S = 128
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
r = np.hypot(xx - S / 2, yy - S / 2) / (S / 2)
compose(np.exp(-(r / 0.18) ** 2) * 0.6, np.exp(-(r / 0.5) ** 2) * 0.7 * (r < 1), "glow.png")

# ---------- ground ring ----------
D = 1024; c = D / 2
ring = Image.new("L", (D, D), 0); dr = ImageDraw.Draw(ring); rnd = random.Random(8)
n = 220
pts = []
for i in range(n + 1):
    a = i / n * math.tau
    rr = c * (0.8 + rnd.uniform(-0.025, 0.025))
    pts.append((c + math.cos(a) * rr, c + math.sin(a) * rr))
draw_bolt(dr, pts, 3, 255)
for i in range(n + 1):                                              # a second, fainter jagged ring inside
    a = i / n * math.tau
    rr = c * (0.62 + rnd.uniform(-0.03, 0.03))
    pts[i] = (c + math.cos(a) * rr, c + math.sin(a) * rr)
draw_bolt(dr, pts, 2, 150)
for k in range(10):                                                 # crackles jumping between the rings / outwards
    a = rnd.uniform(0, math.tau)
    r0, r1 = c * rnd.uniform(0.55, 0.65), c * rnd.uniform(0.82, 0.95)
    draw_bolt(dr, bolt_points(c + math.cos(a) * r0, c + math.sin(a) * r0, c + math.cos(a + 0.1) * r1, c + math.sin(a + 0.1) * r1, 22, 4, rnd), 2, 220)
core = np.asarray(ring).astype(np.float32) / 255
yy, xx = np.mgrid[0:D, 0:D].astype(np.float32); rr_ = np.hypot(xx - c, yy - c) / c
field = np.exp(-((rr_ - 0.7) / 0.22) ** 2) * 0.18 * (rr_ < 0.98)
glow = np.asarray(ring.filter(ImageFilter.GaussianBlur(10))).astype(np.float32) / 255 * 1.5
compose(core, np.clip(glow + field, 0, 1), "ground_ring.png")

pv = Image.new("RGBA", (1400, 520), (10, 12, 24, 255))
for n_, (x0, sz) in [("bolt_flipbook.png", (10, 500)), ("ground_ring.png", (520, 500)), ("beam_core.png", (1030, (360, 90))),
                     ("spark.png", (1030, (40, 160))), ("glow.png", (1100, (160, 160)))]:
    im = Image.open(os.path.join(HERE, n_)).resize(sz if isinstance(sz, tuple) else (sz, sz))
    yoff = 10 if n_ not in ("spark.png", "glow.png") else 130
    pv.alpha_composite(im, (x0 if n_ != "glow.png" else 1100, yoff if n_ != "beam_core.png" else 10))
pv.convert("RGB").save(os.path.join(HERE, "lightning_tex_preview.png")); print("lightning textures written")
