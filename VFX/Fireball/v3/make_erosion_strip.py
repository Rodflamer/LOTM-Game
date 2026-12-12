"""Eroding fire STRIP (2026-11-22) for beams (flamethrower streams, ribbons): the Fireball v3 erosion look as a
tileable band. Along the strip (u, wraps) the flame band wobbles; Voronoi cells eat holes into it, more at the
edges than the core; colours baked (gold-white core line, orange body, red eroded edges). 1024 x 256, RGBA.
"""
import numpy as np
from PIL import Image
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter

W, H = 1024, 256
OUT = __file__.rsplit("\\", 1)[0] if "\\" in __file__ else "."
rng = np.random.default_rng(5)
u = np.arange(W) / W
v = np.arange(H) / (H - 1)
U, V = np.meshgrid(u, v)

def tile_noise(scale, seed):
    r = np.random.default_rng(seed).random((H, W))
    return gaussian_filter(r, scale, mode="wrap")

# band half-width wobbling along u (tileable: sums of whole-period sines)
wob = (0.30 + 0.05 * np.sin(2 * np.pi * (3 * U + 0.2)) + 0.04 * np.sin(2 * np.pi * (7 * U + 0.6))
       + 0.03 * np.sin(2 * np.pi * (13 * U + 0.1)))
off = 0.03 * np.sin(2 * np.pi * (2 * U + 0.4)) + 0.02 * np.sin(2 * np.pi * (5 * U))
d = np.abs(V - 0.5 - off) / wob                      # 0 at the centre line, 1 at the band edge
band = np.clip(1 - d ** 1.6, 0, 1)
n = tile_noise(10, 3); n = (n - n.min()) / (n.max() - n.min())
band *= 0.7 + 0.3 * n

# tileable Voronoi (periodic in u; v padded), cells about 32 px
gx, gy = 32, 8
pts = (np.stack(np.mgrid[0:gx, 0:gy], -1).reshape(-1, 2) + 0.5 + (rng.random((gx * gy, 2)) - 0.5) * 0.8) / np.array([gx, gy])
pts = np.concatenate([pts + np.array([dx, dy]) for dx in (-1, 0, 1) for dy in (-1, 0, 1)])
P = np.stack([U.ravel(), V.ravel()], -1)
scale = np.array([W / H, 1.0])                       # measure in square pixels
dist, _ = cKDTree(pts * scale).query(P * scale)
vor = dist.reshape(H, W); vor = vor / vor.max()

# erosion stronger toward the edges of the band (the core line stays whole)
power = 0.25 + 3.2 * np.clip(d, 0, 1) ** 1.5
a = np.clip(band * np.clip(0.1 + vor / 0.55, 0, 1.6) ** power, 0, 1)
a = np.clip((a - 0.06) / 0.94, 0, 1); a = a * a * (3 - 2 * a)

stops = [(0.00, (150, 25, 5)), (0.25, (235, 70, 15)), (0.50, (255, 140, 35)), (0.75, (255, 205, 90)), (1.00, (255, 248, 225))]
heat = np.clip(a * (0.95 - 0.55 * np.clip(d, 0, 1)) * (0.85 + 0.15 * n), 0, 1)
rgb = np.zeros((H, W, 3))
for (t0, c0), (t1, c1) in zip(stops, stops[1:]):
    sel = (heat >= t0) & (heat <= t1)
    k = ((heat - t0) / (t1 - t0))[sel][:, None]
    rgb[sel] = np.array(c0) * (1 - k) + np.array(c1) * k
img = np.dstack([rgb, a * 255]).astype(np.uint8)
Image.fromarray(img, "RGBA").save(OUT + "/erosion_strip.png")
bg = np.full((H, W, 3), 40.0)
prev = np.clip(bg + rgb * a[..., None], 0, 255).astype(np.uint8)
Image.fromarray(np.concatenate([prev, prev], 1)).save(OUT + "/erosion_strip_preview.png")   # two tiles: check the seam
print("ok")
