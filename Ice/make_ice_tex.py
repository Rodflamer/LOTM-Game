# Ice textures for the Ice Stomp spikes (cylindrical UVs: U = around, 6 facets; V = base -> tip) and the ground cracks.
#   python make_ice_tex.py   -> ice_color.png (RGB), ice_emissive.png (L), ice_cracks.png (RGBA), ice_tex_preview.png
import numpy as np
from PIL import Image, ImageFilter, ImageDraw
import os, math, random

HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 512, 1024                     # U across, V down the image (row 0 = tip, last row = base)
rng = np.random.default_rng(7)

def smooth_noise(w, h, cell, seed):
    r = np.random.default_rng(seed).random((h // cell + 2, w // cell + 2))
    img = Image.fromarray((r * 255).astype(np.uint8)).resize((w + 2 * cell, h + 2 * cell), Image.BICUBIC)
    return np.asarray(img).astype(np.float32)[cell:cell + h, cell:cell + w] / 255

v = np.linspace(1, 0, H)[:, None] * np.ones((1, W))            # 1 at the tip (top row), 0 at the base
u = np.ones((H, 1)) * np.linspace(0, 1, W)[None, :]
# colour ramp up the spike: deep blue -> blue -> cyan -> pale -> white tip
stops = np.array([[0.0, 18, 50, 170], [0.25, 40, 110, 235], [0.55, 110, 190, 255], [0.8, 190, 230, 255], [1.0, 245, 252, 255]])
rgb = np.stack([np.interp(v, stops[:, 0], stops[:, c]) for c in (1, 2, 3)], -1)
# frost streaks: noise stretched along V (ice grain runs up the crystal), brightening and darkening
streak = smooth_noise(W, H, 6, 1) * 0.6 + smooth_noise(W, H, 24, 2) * 0.4
streak = np.asarray(Image.fromarray((streak * 255).astype(np.uint8)).resize((W, H // 8)).resize((W, H), Image.BICUBIC)).astype(np.float32) / 255
rgb *= (0.78 + 0.45 * streak)[..., None]
# inner cracks: thin bright veins
cracks = Image.new("L", (W, H), 0); d = ImageDraw.Draw(cracks); r = random.Random(4)
for _ in range(70):
    x, y = r.uniform(0, W), r.uniform(0, H)
    for _ in range(r.randint(3, 7)):
        nx, ny = x + r.uniform(-40, 40), y + r.uniform(-120, 60)
        d.line((x, y, nx, ny), fill=r.randint(120, 255), width=r.choice((1, 1, 2)))
        x, y = nx, ny
veins = np.asarray(cracks.filter(ImageFilter.GaussianBlur(0.8))).astype(np.float32) / 255
rgb = rgb + veins[..., None] * np.array([120, 150, 120])
# darker facet edges (the outlined edges in the reference): dark blue lines at each 1/6 boundary
edge_dist = np.abs(((u * 6) + 0.5) % 1 - 0.5)                  # 0 at a facet boundary
edge = np.clip(1 - edge_dist / 0.035, 0, 1) ** 1.5
rgb = rgb * (1 - 0.55 * edge[..., None]) + edge[..., None] * np.array([10, 30, 110]) * 0.55
rgb = np.clip(rgb, 0, 255)
Image.fromarray(rgb.astype(np.uint8), "RGB").save(os.path.join(HERE, "ice_color.png"))
# emissive mask: brighter toward the tip, plus the veins
emis = np.clip(0.35 + 0.55 * v ** 1.3 + 0.6 * veins - 0.4 * edge, 0, 1)
Image.fromarray((emis * 255).astype(np.uint8), "L").save(os.path.join(HERE, "ice_emissive.png"))

# ground cracks: glowing branching fractures on transparent, 1024 x 512 (long axis = the attack direction)
CW, CH = 1024, 512
crk = Image.new("L", (CW, CH), 0); d = ImageDraw.Draw(crk); r = random.Random(11)
def branch(x, y, ang, length, width, depth):
    for _ in range(int(length / 14)):
        ang += r.uniform(-0.45, 0.45)
        nx, ny = x + math.cos(ang) * 14, y + math.sin(ang) * 14
        d.line((x, y, nx, ny), fill=255, width=max(1, int(width)))
        if depth > 0 and r.random() < 0.12:
            branch(nx, ny, ang + r.choice((-1, 1)) * r.uniform(0.6, 1.2), length * 0.45, width * 0.7, depth - 1)
        x, y = nx, ny
        width *= 0.985
for k in range(6):                                              # main fractures running along the length
    branch(0, CH / 2 + r.uniform(-60, 60), r.uniform(-0.25, 0.25), CW * r.uniform(0.7, 1.1), 5, 3)
for k in range(30):                                             # short side cracks
    branch(r.uniform(0, CW), r.uniform(CH * 0.2, CH * 0.8), r.uniform(0, math.tau), r.uniform(40, 140), 2.5, 1)
core = np.asarray(crk).astype(np.float32) / 255
glow = np.asarray(crk.filter(ImageFilter.GaussianBlur(6))).astype(np.float32) / 255
yy = np.abs(np.linspace(-1, 1, CH))[:, None] * np.ones((1, CW))
fade = np.clip(1.2 - yy ** 2 * 1.2, 0, 1)                      # fade out toward the long edges
a = np.clip(core + glow * 1.6, 0, 1) * fade
col = np.stack([90 + 165 * core, 170 + 85 * core, np.full_like(core, 255)], -1)
Image.fromarray(np.concatenate([col, (a * 255)[..., None]], -1).astype(np.uint8), "RGBA").save(os.path.join(HERE, "ice_cracks.png"))

# preview
pv = Image.new("RGB", (W + CW // 2 + 20, H // 2), (10, 12, 30))
pv.paste(Image.open(os.path.join(HERE, "ice_color.png")).resize((W // 2, H // 2)), (0, 0))
pv.paste(Image.open(os.path.join(HERE, "ice_emissive.png")).convert("RGB").resize((W // 2, H // 2)), (W // 2, 0))
c = Image.open(os.path.join(HERE, "ice_cracks.png")).resize((CW // 2, CH // 2))
pv.paste(c, (W + 20, 0), c)
pv.save(os.path.join(HERE, "ice_tex_preview.png")); print("ice textures written")
