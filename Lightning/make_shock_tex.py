# Lightning Aura - bolt texture frames (the "strength" threshold of the tutorials, pre-baked; see the client header).
#   python make_shock_tex.py  -> shock2_f1.png ... shock2_f6.png (128 x 1024 RGBA, bolt runs top -> bottom) + preview
# v2 fixes (frozen test arcs looked like flat tape):
#   * the hard step applies only to the bolt CORE (white, thin) - its width shrinks frame by frame like step(strength)
#   * the glow around it is SOFT (gaussian alpha, not stepped) and saturated blue, fading out over the frames
#     (Unity gets this glow from HDR + strong bloom; Roblox's bloom is weak, so it has to live in the texture)
#   * the bolt: ~10 big irregular angular kinks per tile + finer jitter (hand-drawn look), not a regular zig-zag
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import os, math, random

HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 128, 1024
CORE = np.array([240, 250, 255]); GLOW = np.array([70, 175, 255])
# per frame: core half-width (px) and glow strength - 1 = fullest ... 6 = a thread, almost gone
FRAMES = [(2.6, 1.0), (2.1, 0.85), (1.7, 0.7), (1.3, 0.5), (0.9, 0.32), (0.55, 0.15)]
rnd = random.Random(31)

# the path: big irregular kinks (periodic so it tiles), then a finer jitter between them
pts = []
y = 0
while y < H:
    pts.append([y, rnd.uniform(-40, 40)])
    y += rnd.randint(40, 95)
pts.append([H, pts[0][1]])
fine = []
for (y0, x0), (y1, x1) in zip(pts, pts[1:]):
    n = max(2, int((y1 - y0) / 18))
    for k in range(n):
        t = k / n
        j = rnd.uniform(-7, 7) if k else 0
        fine.append((x0 + (x1 - x0) * t + j, y0 + (y1 - y0) * t))
fine.append((pts[-1][1], H))

# distance to the path, measured on 3 stacked tiles so it wraps
S = 4                                                     # supersample for smooth distances
big = Image.new("L", (W * S, H * 3 * S), 0); d = ImageDraw.Draw(big)
for t in range(3):
    d.line([((W / 2 + x) * S, (yy + t * H) * S) for x, yy in fine], fill=255, width=S)
    for _ in range(4):                                    # a few short forks
        i = rnd.randint(1, len(fine) - 2)
        x, yy = fine[i]
        a = rnd.uniform(0.5, 1.2) * rnd.choice((-1, 1))
        L = rnd.uniform(10, 26)
        d.line([((W / 2 + x) * S, (yy + t * H) * S), ((W / 2 + x + math.sin(a) * L) * S, (yy + t * H + math.cos(a) * L * 0.5) * S)],
               fill=180, width=S)
mask = np.asarray(big.resize((W, H * 3), Image.BILINEAR)).astype(np.float32) / 255
mask = mask[H:2 * H]
blur = lambda r: np.asarray(Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r))).astype(np.float32) / 255
core_field = blur(1.5); core_field /= core_field.max()    # ~ closeness to the line, 0..1
g1 = blur(4); g2 = blur(11)
glow_field = np.clip(g1 / g1.max() * 1.3, 0, 1) * 0.75 + np.clip(g2 / g2.max() * 1.4, 0, 1) * 0.35

for i, (cw, gs) in enumerate(FRAMES):
    # hard step on the core: thinner as the "strength" rises
    thr = {2.6: 0.12, 2.1: 0.22, 1.7: 0.33, 1.3: 0.45, 0.9: 0.6, 0.55: 0.75}[cw]
    core = (core_field > thr).astype(np.float32)
    glow = glow_field * gs
    a = np.clip(core + glow, 0, 1)
    w = core[..., None]
    rgb = CORE * w + GLOW * (1 - w)
    Image.fromarray(np.concatenate([rgb, a[..., None] * 255], -1).astype(np.uint8), "RGBA").save(
        os.path.join(HERE, "shock2_f%d.png" % (i + 1)))
pv = Image.new("RGB", (6 * 138, 520), (8, 10, 20))
for i in range(6):
    im = Image.open(os.path.join(HERE, "shock2_f%d.png" % (i + 1))).crop((0, 0, W, 512))
    pv.paste(im, (i * 138, 4), im)
pv.save(os.path.join(HERE, "shock2_preview.png")); print("shock2 frames written")
