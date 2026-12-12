# Ice Stomp v4 textures, after references of glossy glass-ice blades (pale blue-white, frosted white veins inside,
# bright white rims), a snowy mound base, a round frost disk with glowing teal cracks, and a white impact flash.
#   python make_ice_tex3.py
# Blade UVs (make_ice_formation.py): U = around the blade (0 / 0.5 / 1 = the two sharp edges), V = base (0) -> tip (1).
# Outputs (all in this folder):
#   ice3_color.png  ice3_rough.png  ice3_normal.png  ice3_emissive.png   - SurfaceAppearance for the blades
#   snow_color.png                                                       - the mound
#   frost_disk.png   (RGBA)  - round ground frost with glowing cracks, under the stomp
#   ice_flare.png    (RGBA)  - white starburst for the impact flash
#   ice_streak.png   (RGBA)  - a curved light streak (the arcs around the flash)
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

# ---------------- blades ----------------
W, H = 512, 1024
v = np.linspace(1, 0, H)[:, None] * np.ones((1, W))            # 1 = tip (top row)
u = np.ones((H, 1)) * np.linspace(0, 1, W)[None, :]
# frosted veins: long white streaks running up the blade (stretched noise), slightly diagonal
st = noise(W, H // 28, 3, 1) * 0.65 + noise(W, H // 28, 10, 2) * 0.35
st = np.asarray(Image.fromarray((st * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)).astype(np.float32) / 255
st = np.roll(st, 0, 1)
veins = np.clip((st - 0.55) * 3.2, 0, 1)                        # sparse bright streaks
cloud = noise(W, H, 64, 3)                                       # big soft depth patches
# rims: distance to the nearest sharp edge (u = 0, 0.5, 1)
ed = np.minimum(np.abs(u - 0.5), np.minimum(u, 1 - u))
rim = np.clip(1 - ed / 0.06, 0, 1) ** 1.6
# colour: pale glass blue -> near white at the tip; deeper blue patches; white veins and rims
deep = np.array([118, 178, 228]); pale = np.array([196, 230, 250]); white = np.array([246, 252, 255])
base = deep * (1 - v[..., None]) * 0.55 + pale * (0.45 + 0.55 * v[..., None])
base = base * (0.86 + 0.22 * cloud[..., None])
col = base * (1 - 0.75 * veins[..., None]) + white * 0.75 * veins[..., None]
col = col * (1 - 0.85 * rim[..., None]) + white * 0.85 * rim[..., None]
tipglow = np.clip((v - 0.75) / 0.25, 0, 1)[..., None]
col = col * (1 - 0.5 * tipglow) + white * 0.5 * tipglow
save(col, "ice3_color.png", "RGB")
# roughness: glossy glass, frosted veins rougher
rough = 0.08 + 0.45 * veins + 0.06 * cloud
save(rough * 255, "ice3_rough.png", "L")
# normal map (OpenGL, +Y up) from a height made of the veins + a little cloud
hgt = veins * 0.6 + cloud * 0.4
hb = np.asarray(Image.fromarray((hgt * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.5))).astype(np.float32) / 255
dx = np.gradient(hb, axis=1) * 6; dy = np.gradient(hb, axis=0) * 6
n = np.stack([-dx, dy, np.ones_like(dx)], -1)
n /= np.linalg.norm(n, axis=-1, keepdims=True)
save((n * 0.5 + 0.5) * 255, "ice3_normal.png", "RGB")
# emissive mask: soft overall glow, bright rims + veins + tips
emis = np.clip(0.28 + 0.6 * rim + 0.45 * veins + 0.35 * tipglow[..., 0], 0, 1)
save(emis * 255, "ice3_emissive.png", "L")

# ---------------- snow mound ----------------
S = 512
sn = noise(S, S, 8, 11) * 0.5 + noise(S, S, 32, 12) * 0.5
snow = np.stack([228 + 20 * sn, 240 + 14 * sn, 252 + 3 * sn], -1)
sparkle = (np.random.default_rng(13).random((S, S)) > 0.997).astype(np.float32)
snow = snow * (1 - sparkle[..., None]) + 255 * sparkle[..., None]
save(snow, "snow_color.png", "RGB")

# ---------------- frost disk ----------------
D = 1024; c = D / 2
yy, xx = np.mgrid[0:D, 0:D].astype(np.float32)
rr = np.hypot(xx - c, yy - c) / c                                 # 0 centre .. 1 edge
crk = Image.new("L", (D, D), 0); d = ImageDraw.Draw(crk); rnd = random.Random(21)
def branch(x, y, ang, length, width, depth):
    step = 12
    for _ in range(int(length / step)):
        ang += rnd.uniform(-0.35, 0.35)
        nx, ny = x + math.cos(ang) * step, y + math.sin(ang) * step
        if math.hypot(nx - c, ny - c) > c * 0.93: break
        d.line((x, y, nx, ny), fill=255, width=max(1, int(width)))
        if depth > 0 and rnd.random() < 0.1:
            branch(nx, ny, ang + rnd.choice((-1, 1)) * rnd.uniform(0.5, 1.1), length * 0.5, width * 0.7, depth - 1)
        x, y = nx, ny; width *= 0.975
for k in range(14):                                                # cracks radiating from the stomp
    a = k / 14 * math.tau + rnd.uniform(-0.15, 0.15)
    branch(c + math.cos(a) * 18, c + math.sin(a) * 18, a, c * rnd.uniform(0.7, 0.95), 7, 3)
core = np.asarray(crk).astype(np.float32) / 255
glow = np.asarray(crk.filter(ImageFilter.GaussianBlur(7))).astype(np.float32) / 255
frost = noise(D, D, 24, 22) * 0.5 + noise(D, D, 6, 23) * 0.5
ring = np.clip(1 - np.abs(rr - 0.9) / 0.07, 0, 1) ** 1.5          # bright frosted rim
fill = np.clip(1 - rr, 0, 1) ** 0.6 * (0.18 + 0.2 * frost)       # faint frosted floor, strongest at the centre
alpha = np.clip(core + glow * 1.4 + ring * (0.55 + 0.4 * frost) + fill, 0, 1) * (rr < 0.98)
colr = np.stack([60 + 195 * core + 120 * ring, 210 + 45 * core + 30 * ring, 230 + 25 * np.maximum(core, ring)], -1)
colr = np.clip(colr, 0, 255)
save(np.concatenate([colr, alpha[..., None] * 255], -1), "frost_disk.png", "RGBA")

# ---------------- impact flare (white starburst) ----------------
F = 512; c = F / 2
yy, xx = np.mgrid[0:F, 0:F].astype(np.float32)
dx, dy = (xx - c) / c, (yy - c) / c
r = np.hypot(dx, dy) + 1e-6; th = np.arctan2(dy, dx)
bloom = np.exp(-(r / 0.16) ** 2) + 0.45 * np.exp(-(r / 0.42) ** 2)
rays = np.zeros_like(r)
for k, (ang, ln, wd) in enumerate([(0, 1.0, 0.018), (math.pi / 2, 0.85, 0.016), (math.pi / 4, 0.5, 0.012), (-math.pi / 4, 0.55, 0.012)]):
    dist = np.abs(np.sin(th - ang)) * r                           # distance to the ray line (both directions)
    rays += np.exp(-(dist / wd) ** 2) * np.clip(1 - r / ln, 0, 1) ** 1.5
a = np.clip(bloom + rays, 0, 1)
save(np.concatenate([np.full((F, F, 3), 255.0), a[..., None] * 255], -1), "ice_flare.png", "RGBA")

# ---------------- light streak arc ----------------
im = Image.new("L", (512, 256), 0); d = ImageDraw.Draw(im)
for k in range(5):
    w = 9 - k * 1.6
    d.arc((40, 40 + k * 3, 470, 440 - k * 3), 200, 340, fill=int(255 - k * 30), width=max(1, int(w)))
g = im.filter(ImageFilter.GaussianBlur(3))
a = np.clip(np.asarray(im).astype(np.float32) / 255 + np.asarray(g).astype(np.float32) / 255 * 1.2, 0, 1)
xs = np.linspace(0, 1, 512)[None, :]
a = a * np.clip(np.sin(xs * math.pi) * 1.4, 0, 1)                # taper both ends
save(np.concatenate([np.full((256, 512, 3), 255.0), a[..., None] * 255], -1), "ice_streak.png", "RGBA")

# preview sheet
pv = Image.new("RGB", (1280, 520), (12, 16, 28))
for i, (n, sz) in enumerate([("ice3_color.png", (160, 320)), ("ice3_emissive.png", (160, 320)), ("ice3_normal.png", (160, 320)),
                              ("snow_color.png", (200, 200)), ("frost_disk.png", (300, 300)), ("ice_flare.png", (200, 200))]):
    im = Image.open(os.path.join(HERE, n)).convert("RGBA").resize(sz)
    x = [10, 180, 350, 520, 730, 1040][i]
    pv.paste(im, (x, 10), im)
st = Image.open(os.path.join(HERE, "ice_streak.png")).resize((300, 150)); pv.paste(st, (730, 340), st)
pv.save(os.path.join(HERE, "ice_tex3_preview.png")); print("ice tex3 written")
