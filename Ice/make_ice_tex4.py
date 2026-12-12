# Ice Stomp v5 textures: OPAQUE, high-contrast faceted crystal (reads clearly in daylight + the place's orange grade).
#   python make_ice_tex4.py
# Blade UVs (make_ice_blades.py): U = around the crystal, one 1/6 band per facet; V = base (0) -> tip (1).
# Outputs: crystal_color.png, crystal_emissive.png, crystal_rough.png, frost_path.png (RGBA ground frost, wedge-shaped)
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import os, math, random

HERE = os.path.dirname(os.path.abspath(__file__))
def save(a, name, mode):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), mode).save(os.path.join(HERE, name))
def noise(w, h, cell, seed):
    r = np.random.default_rng(seed).random((h // cell + 3, w // cell + 3))
    img = Image.fromarray((r * 255).astype(np.uint8)).resize((w + 3 * cell, h + 3 * cell), Image.BICUBIC)
    return np.asarray(img).astype(np.float32)[cell:cell + h, cell:cell + w] / 255

W, H, F = 576, 1024, 6
v = np.linspace(1, 0, H)[:, None] * np.ones((1, W))                 # 1 = tip
u = np.ones((H, 1)) * np.linspace(0, 1, W, endpoint=False)[None, :]
facet = np.floor(u * F).astype(int)
fu = u * F - facet                                                    # 0..1 across each facet
# value contrast between facets: alternating light / dark faces like cut crystal
shade = np.array([1.0, 0.78, 0.93, 1.04, 0.72, 0.88])[facet]
# colour ramp: saturated deep blue body -> cyan -> pale -> white tip
stops = np.array([[0.0, 22, 62, 165], [0.35, 45, 120, 225], [0.65, 110, 195, 255], [0.88, 205, 238, 255], [1.0, 245, 252, 255]])
col = np.stack([np.interp(v, stops[:, 0], stops[:, c]) for c in (1, 2, 3)], -1) * shade[..., None]
# inner frost: sparse diagonal white streaks inside each face
st = noise(W, H // 20, 3, 4)
st = np.asarray(Image.fromarray((st * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)).astype(np.float32) / 255
st = np.roll(st, 0, 0)
streak = np.clip((st - 0.68) * 4.5, 0, 1) * (0.4 + 0.6 * v)
col = col * (1 - 0.6 * streak[..., None]) + np.array([230, 245, 255]) * 0.6 * streak[..., None]
# a darker core band down the middle of each face (depth), brighter toward the facet edges
depth = np.exp(-((fu - 0.5) / 0.22) ** 2) * 0.18
col = col * (1 - depth[..., None])
# bright edge lines at every facet boundary (the crisp white rims of the reference)
edge = np.clip(1 - np.minimum(fu, 1 - fu) / 0.045, 0, 1) ** 1.4
col = col * (1 - 0.9 * edge[..., None]) + np.array([225, 245, 255]) * 0.9 * edge[..., None]
save(col, "crystal_color.png", "RGB")
emis = np.clip(0.12 + 0.95 * edge + 0.55 * streak + 0.7 * np.clip((v - 0.75) / 0.25, 0, 1), 0, 1)
save(emis * 255, "crystal_emissive.png", "L")
rough = 0.12 + 0.25 * streak + 0.1 * edge
save(rough * 255, "crystal_rough.png", "L")

# frost on the ground along the path: wedge (narrow at the foot, wide at the end), soft frost + fine cracks
PW, PH = 1024, 512                                                    # X = along the path (0 = foot), Y = across
xx = np.linspace(0, 1, PW)[None, :] * np.ones((PH, 1))
yy = np.linspace(-1, 1, PH)[:, None] * np.ones((1, PW))
half = 0.08 + 0.85 * xx ** 1.05
inside = np.clip(1 - (np.abs(yy) / half) ** 2.2, 0, 1)
frost = noise(PW, PH, 16, 31) * 0.6 + noise(PW, PH, 4, 32) * 0.4
crk = Image.new("L", (PW, PH), 0); d = ImageDraw.Draw(crk); rnd = random.Random(33)
for k in range(9):
    x, y, a = 0.0, PH / 2 + rnd.uniform(-10, 10), rnd.uniform(-0.25, 0.25)
    while x < PW:
        a += rnd.uniform(-0.3, 0.3); a = max(-0.6, min(0.6, a))
        nx, ny = x + 14, y + math.tan(a) * 14
        d.line((x, y, nx, ny), fill=200, width=2); x, y = nx, ny
crk = np.asarray(crk.filter(ImageFilter.GaussianBlur(1.2))).astype(np.float32) / 255
alpha = inside * (0.35 + 0.35 * frost) + crk * inside * 0.6
alpha *= np.clip(xx / 0.04, 0, 1) * np.clip((1 - xx) / 0.06, 0, 1)
pc = np.stack([200 + 50 * crk, 232 + 23 * crk, np.full_like(crk, 255)], -1)
save(np.concatenate([pc, alpha[..., None] * 255], -1), "frost_path.png", "RGBA")

pv = Image.new("RGB", (1180, 540), (14, 18, 30))
pv.paste(Image.open(os.path.join(HERE, "crystal_color.png")).resize((288, 512)), (10, 10))
pv.paste(Image.open(os.path.join(HERE, "crystal_emissive.png")).convert("RGB").resize((288, 512)), (308, 10))
fp = Image.open(os.path.join(HERE, "frost_path.png")).resize((560, 280)); pv.paste(fp, (610, 10), fp)
pv.save(os.path.join(HERE, "ice_tex4_preview.png")); print("tex4 written")
