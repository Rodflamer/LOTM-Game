"""Fireball v3 (2026-11-22): the stylised-fire recipe from the two Gabriel Aguiar tutorials
(Unity VFX Graph "Stylized Fire" + UE5 Niagara "Stylized Fire"):

  one soft flame-silhouette texture (white, feathered edges, a few grey patches rubbed out)
  x a Voronoi noise raised to a power that is animated over each particle's life
  = the flame erodes into cells: a little eroded at birth, whole at ~10 % of its life, then eaten away.

Roblox has no custom shaders, so the erosion is BAKED into a 4x4 flipbook (16 frames over the life, OneShot).
The fire colour is baked in too (a gradient map: dense = white-gold, mid = orange, thin = deep red), so the
particle Color stays white and LightEmission 1 adds it up like the videos' HDR orange. The same flipbook drawn
BLACK (Color = black, LightEmission 0) is the smoke, exactly as both videos reuse the flame texture for smoke.

Output: erosion_flame_4x4.png (1024x1024 RGBA) + preview_sheet.png
"""
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.spatial import cKDTree

RNG = np.random.default_rng(7)
CELL = 256
N = 16
OUT = __file__.rsplit("\\", 1)[0] if "\\" in __file__ else "."

yy, xx = np.mgrid[0:CELL, 0:CELL] / (CELL - 1)          # x right, y DOWN (image space)


def flame_mask():
    """A three-tongue flame: round belly + a tall middle tongue + two shorter side tongues, feathered."""
    def ellipse(cx, cy, rx, ry, ang=0.0):
        c, s = np.cos(ang), np.sin(ang)
        dx, dy = xx - cx, yy - cy
        u = (dx * c + dy * s) / rx
        v = (-dx * s + dy * c) / ry
        return u * u + v * v                              # < 1 inside
    def tongue(cx, top, base, w, lean):
        # tapered tongue: width shrinks to a point at the top; leans sideways with height
        t = np.clip((base - yy) / (base - top), 0, 1)     # 0 at the base, 1 at the tip
        centre = cx + lean * t ** 1.6
        half = w * (1 - t) ** 0.85
        inside = (np.abs(xx - centre) < half) & (yy <= base) & (yy >= top)
        return inside.astype(float)
    # a teardrop: round belly low, one tall leaning tongue, a smaller lick either side growing out of the body
    body = (ellipse(0.5, 0.70, 0.24, 0.24) < 1).astype(float)
    m = np.maximum(body, tongue(0.50, 0.05, 0.74, 0.215, 0.07))
    m = np.maximum(m, tongue(0.37, 0.30, 0.66, 0.10, -0.06))
    m = np.maximum(m, tongue(0.63, 0.36, 0.66, 0.09, 0.05))
    m = gaussian_filter(m, CELL * 0.035)                  # "feather 50 px" on a 2048 canvas, scaled
    m = np.clip(m * 1.25, 0, 1)
    # "erase at 50 % a few strokes": low-frequency grey patches
    rub = gaussian_filter(RNG.random((CELL, CELL)), CELL * 0.08)
    rub = (rub - rub.min()) / (rub.max() - rub.min())
    m *= 0.62 + 0.38 * rub
    return m / m.max()


def voronoi(frame, density=6, speed=0.9):
    """F1 cellular distance, normalised 0..1 (0 at the moving feature points, 1 at the cell walls).
    Tiles (wraps) so the cells are seamless; the points circle (the shader's animated angle offset)."""
    g = density
    base = (np.stack(np.mgrid[0:g, 0:g], -1).reshape(-1, 2) + 0.5) / g
    jit = RNG_V.random((g * g, 2)) - 0.5
    ph = RNG_V.random(g * g) * np.pi * 2
    ang = ph + frame / N * np.pi * 2 * speed
    pts = base + (jit * 0.55 + 0.22 * np.stack([np.cos(ang), np.sin(ang)], -1)) / g
    pts = np.concatenate([pts + np.array([dx, dy]) for dx in (-1, 0, 1) for dy in (-1, 0, 1)])
    d, _ = cKDTree(pts).query(np.stack([xx.ravel(), yy.ravel()], -1))
    d = d.reshape(CELL, CELL)
    return d / d.max()                                    # no clipping: the cell walls must erode away too


def power_curve(t):
    """The dissolve power over life (Unity: 0 -> 30 on a curve; UE: 7 -> 1 at 0.1 -> 7).
    Starts a little eroded, whole at ~0.1, then eaten away with an ease-in."""
    if t < 0.1:
        return 1.6 - (1.6 - 0.3) * (t / 0.1)
    k = (t - 0.1) / 0.9
    return 0.3 + 9 * k ** 1.8


def gradient(a):
    """Baked fire colour: thin = deep red, mid = orange, dense = gold to white-hot."""
    stops = [(0.00, (150, 25, 5)), (0.25, (235, 70, 15)), (0.50, (255, 140, 35)),
             (0.75, (255, 205, 90)), (1.00, (255, 248, 225))]
    out = np.zeros(a.shape + (3,))
    for (t0, c0), (t1, c1) in zip(stops, stops[1:]):
        sel = (a >= t0) & (a <= t1)
        k = ((a - t0) / (t1 - t0))[sel][:, None]
        out[sel] = np.array(c0) * (1 - k) + np.array(c1) * k
    return out


RNG_V = np.random.default_rng(11)
mask = flame_mask()
sheet = np.zeros((CELL * 4, CELL * 4, 4), np.uint8)
grey = np.zeros((CELL * 4, CELL * 4, 4), np.uint8)
for f in range(N):
    RNG_V = np.random.default_rng(11)                     # same cells every frame, only their phase moves
    t = f / (N - 1)
    v = 0.12 + 0.88 * voronoi(f) / 0.62                   # holes faint at birth; walls ~1.6 so they can stay a while
    a = np.clip(mask * np.clip(v, 0, 1.6) ** power_curve(t), 0, 1)
    a = np.clip((a - 0.05) / 0.95, 0, 1)
    a = a * a * (3 - 2 * a)                               # smoothstep: crisper stylised cell edges
    a *= min(1, 0.55 + t * 9) * (1 - t ** 3)              # fades in over the first frames, out at the very end
    heat = a * (1 - 0.55 * t)                             # what is left late in life cools: gold -> orange -> red
    rgb = gradient(np.clip(heat * 0.95, 0, 1))
    r, c = divmod(f, 4)
    sheet[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL, :3] = rgb.astype(np.uint8)
    sheet[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL, 3] = (a * 255).astype(np.uint8)
    # tintable copy (2026-11-22): the same erosion in grey (dense = white, thin = mid grey) for coloured fire (ParticleEmitter.Color)
    g = (255 * (0.42 + 0.58 * np.clip(heat * 1.1, 0, 1))).astype(np.uint8)
    grey[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL, 0] = g
    grey[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL, 1] = g
    grey[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL, 2] = g
    grey[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL, 3] = (a * 255).astype(np.uint8)

Image.fromarray(sheet, "RGBA").save(OUT + "/erosion_flame_4x4.png")
Image.fromarray(grey, "RGBA").save(OUT + "/erosion_flame_grey_4x4.png")
# preview: additive over dark grey, the way it renders
bg = np.full((CELL * 4, CELL * 4, 3), 40.0)
al = sheet[..., 3:4] / 255.0
prev = np.clip(bg + sheet[..., :3] * al, 0, 255).astype(np.uint8)
Image.fromarray(prev).save(OUT + "/preview_sheet.png")
print("ok", sheet.shape)
