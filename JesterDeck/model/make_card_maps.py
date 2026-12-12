# Card atlases for the Blender card mesh (2026-11-20).
# Atlas = [face | back], each half 512x820 (card ratio 0.625). Maps per kind:
#   Color      card art; the transparent rounded-corner pixels become the gilded red EDGE colour (the mesh edge samples there)
#   Normal     red ink slightly embossed + fine paper grain (OpenGL convention, like Blender's bakes)
#   Roughness  paper 0.78, ink 0.28 (glossy foil), edge 0.3
#   Metalness  paper 0, ink 0.55 (red foil), edge 0.8
import os
import numpy as np
from PIL import Image, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.join(HERE, "..", "art")
OUT = os.path.join(HERE, "maps")
W, H = 512, 820
EDGE = np.array([150, 14, 24], float)

def load(n):
    im = Image.open(os.path.join(ART, f"card_{n}.png")).convert("RGBA").resize((W, H), Image.LANCZOS)
    return np.asarray(im).astype(float)

rng = np.random.default_rng(7)
grain = np.asarray(Image.fromarray((rng.random((H, 2 * W)) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))).astype(float) / 255
back = load("back")
for kind in ["hearts", "diamonds", "spades", "clubs", "joker", "back"]:
    face = load(kind)
    atlas = np.concatenate([face, back], axis=1)                         # H x 2W x 4
    a = atlas[..., 3:4] / 255
    rgb = atlas[..., :3] * a + EDGE * (1 - a)
    ink = np.clip((atlas[..., 0] - atlas[..., 1]) / 160, 0, 1) * a[..., 0]
    edge = 1 - a[..., 0]
    Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).save(os.path.join(OUT, f"{kind}_Color.png"))
    rough = 0.78 * (1 - ink) + 0.28 * ink
    rough = rough * (1 - edge) + 0.3 * edge + (grain - 0.5) * 0.06
    Image.fromarray((np.clip(rough, 0, 1) * 255).astype(np.uint8)).convert("RGB").save(os.path.join(OUT, f"{kind}_Roughness.png"))
    metal = np.clip(ink * 0.55 + edge * 0.8, 0, 1)
    Image.fromarray((metal * 255).astype(np.uint8)).convert("RGB").save(os.path.join(OUT, f"{kind}_Metalness.png"))
    hgt = np.asarray(Image.fromarray((ink * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))).astype(float) / 255
    hgt = hgt * 1.0 + grain * 0.12
    gy, gx = np.gradient(hgt)
    s = 3.0
    nx, ny, nz = -gx * s, gy * s, np.ones_like(hgt)
    l = np.sqrt(nx * nx + ny * ny + nz * nz)
    n = np.stack([nx / l, ny / l, nz / l], -1)
    Image.fromarray(((n * 0.5 + 0.5) * 255).astype(np.uint8)).save(os.path.join(OUT, f"{kind}_Normal.png"))
print("ok", W * 2, H)
