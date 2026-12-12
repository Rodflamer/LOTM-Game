# Ember Crystal textures: colour (6 facet tone columns x a white-hot -> gold -> orange height gradient, bright facet rims)
# and an emissive mask (strong at the base and on the rims, softer toward the tips). v = 0 is the BOTTOM of the image
# (Blender UV convention; the glTF exporter flips it).
import numpy as np
from PIL import Image
import os
OUT = os.path.dirname(os.path.abspath(__file__))
W, H = 384, 512
TONES = [1.0, 0.84, 0.95, 0.78, 0.92, 0.87]
STOPS = [(0.0, (255, 248, 225)), (0.15, (255, 226, 130)), (0.42, (255, 176, 52)), (0.72, (246, 118, 28)), (1.0, (222, 78, 20))]
def grad(v):
    for (a, ca), (b, cb) in zip(STOPS, STOPS[1:]):
        if v <= b:
            k = (v - a) / (b - a)
            return np.array(ca) * (1 - k) + np.array(cb) * k
    return np.array(STOPS[-1][1])
col = np.zeros((H, W, 3)); emi = np.zeros((H, W))
cw = W / 6
for y in range(H):
    v = 1 - y / (H - 1)                      # bottom row = v 0 (base)
    g = grad(v)
    for x in range(W):
        j = int(x // cw); fx = (x % cw) / cw
        rim = max(0.0, 1 - min(fx, 1 - fx) / 0.07)          # bright facet edge
        tone = TONES[j] * (0.96 + 0.08 * fx)                  # slight sheen across each facet
        c = g * tone
        c = c * (1 - 0.55 * rim) + np.array([255, 246, 220]) * 0.55 * rim
        col[y, x] = c
        emi[y, x] = min(1, (1.0 - 0.45 * v) * (0.85 + 0.15 * tone) + 0.5 * rim)
Image.fromarray(np.clip(col, 0, 255).astype(np.uint8)).save(os.path.join(OUT, "fire_crystal_color.png"))
Image.fromarray((np.clip(emi, 0, 1) * 255).astype(np.uint8)).save(os.path.join(OUT, "fire_crystal_emissive.png"))
print("ok")
