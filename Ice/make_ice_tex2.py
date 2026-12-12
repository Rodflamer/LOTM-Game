# Texture for the Ice Stomp formation (v2, "magical glow" look).
# Each mesh face is mapped to ONE vertical stripe (U) so every facet gets its own tone -> low-poly crystal look;
# V runs base (0) -> tip (1): saturated cyan at the base, blown-out white toward the tips.
#   python make_ice_tex2.py  -> ice2_color.png, ice2_emissive.png
import numpy as np
from PIL import Image
import os

HERE = os.path.dirname(os.path.abspath(__file__))
STRIPES, W, H = 16, 256, 512
rng = np.random.default_rng(5)
v = np.linspace(1, 0, H)[:, None]                                  # row 0 = tip
stops = np.array([[0.0, 40, 170, 230], [0.3, 110, 220, 255], [0.65, 200, 245, 255], [1.0, 250, 255, 255]])
base = np.stack([np.interp(v, stops[:, 0], stops[:, c]) for c in (1, 2, 3)], -1)   # H x 1 x 3
tones = rng.uniform(0.72, 1.18, STRIPES)                             # per-facet brightness
tints = rng.uniform(-1, 1, STRIPES)                                  # per-facet hue nudge (cyan <-> white)
cols = []
for i in range(STRIPES):
    c = base * tones[i]
    c = c + np.array([30, 10, 0]) * max(tints[i], 0) - np.array([40, 0, 0]) * max(-tints[i], 0)
    cols.append(np.repeat(c, W // STRIPES, 1))
rgb = np.clip(np.concatenate(cols, 1), 0, 255)
Image.fromarray(rgb.astype(np.uint8), "RGB").save(os.path.join(HERE, "ice2_color.png"))
emis = np.clip(0.55 + 0.45 * v ** 0.8, 0, 1) * np.ones((1, W))
emis = emis * np.repeat(np.clip(tones, 0.8, 1.1)[None, :] / 1.1, W // STRIPES, 1)
Image.fromarray((emis * 255).astype(np.uint8), "L").save(os.path.join(HERE, "ice2_emissive.png"))
print("ice2 textures written", STRIPES)
