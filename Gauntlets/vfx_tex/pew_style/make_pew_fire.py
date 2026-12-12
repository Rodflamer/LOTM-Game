"""X-Gloves fire rework (2026-11-21): textures in the style of the user's chosen reference (Pew "Fire Moveset").
Bright additive hand-drawn-looking fire: white core -> butter -> gold -> thin orange edge, crisp silhouettes, detached
drops; thin tapered crescent strokes; long thin spark streaks; black wispy smoke strands; soft grey smoke; a tileable
flamethrower strip. All original, generated here. Run: python make_pew_fire.py
"""
import numpy as np
from PIL import Image
import os

OUT = os.path.dirname(os.path.abspath(__file__))
N = 256


def pnoise(h, w, seed, power=1.7, cut=0.3, aniso=1.0):
    """aniso > 1 stretches features vertically (tongues)"""
    r = np.random.default_rng(seed)
    fy = np.fft.fftfreq(h)[:, None] * aniso; fx = np.fft.fftfreq(w)[None, :]
    f = np.sqrt(fx * fx + fy * fy); f[0, 0] = 1
    amp = 1 / f ** power; amp[f > cut] = 0
    n = np.real(np.fft.ifft2(amp * np.exp(1j * r.uniform(0, 2 * np.pi, (h, w)))))
    return (n - n.min()) / (n.max() - n.min())


def ss(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


# white core -> butter -> gold -> orange (thin edge)
RAMP = [(0.00, (232, 96, 18)), (0.18, (255, 160, 36)), (0.38, (255, 214, 96)), (0.62, (255, 246, 196)), (1.0, (255, 255, 246))]


def ramp(t):
    t = np.clip(t, 0, 1)
    out = np.zeros(t.shape + (3,))
    for (t0, c0), (t1, c1) in zip(RAMP[:-1], RAMP[1:]):
        m = (t >= t0) & (t <= t1)
        k = ((t - t0) / (t1 - t0))[m][:, None]
        out[m] = np.array(c0) * (1 - k) + np.array(c1) * k
    return out


def fire_rgba(F, edge=0.0, soft=0.035, heat=0.55):
    """F: field, >edge is fire. Colour from how far inside; alpha crisp edge."""
    a = ss(edge - soft, edge + soft, F)
    rgb = ramp((F - edge) / heat)
    return np.dstack([rgb, a * 255]).clip(0, 255).astype(np.uint8)


def sheet(frames, n=N):
    S = Image.new("RGBA", (n * 4, n * 4), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        S.paste(Image.fromarray(f, "RGBA"), ((i % 4) * n, (i // 4) * n))
    return S


yy, xx = np.mgrid[0:N, 0:N]
X = (xx + 0.5) / N * 2 - 1
Y = 1 - (yy + 0.5) / N * 2

# ---------- 1. pewflame_4x4: looping flame clump with tongues + detached drops (rises; loops by scrolling noise one period)
nA = pnoise(N, N, 101, 1.4, 0.3, 3.5); nB = pnoise(N, N, 102, 1.9, 0.12)
frames = []
for i in range(16):
    t = i / 16
    a = np.roll(nA, -int(round(t * N)), axis=0)          # fine detail rising one period
    b = np.roll(nB, -int(round(t * N * 2)) % N, axis=0)  # big shapes rising faster
    up = np.clip(Y + 0.55, 0, None)
    xs = X + (b - 0.5) * 0.35 * up + 0.06 * np.sin(Y * 7 - t * 2 * np.pi * 2) * up
    wid = 0.62 * np.clip(1 - up / 1.5, 0.05, 1) ** 0.8
    env = 1 - np.sqrt((xs / wid) ** 2 + np.where(Y < -0.55, ((Y + 0.55) / 0.35) ** 2, (up / 1.45) ** 2))
    F = env * 0.85 + (a - 0.5) * (0.45 + 1.1 * up) + (b - 0.5) * 0.25
    frames.append(fire_rgba(F, edge=0.0, soft=0.025, heat=0.95))
sheet(frames).save(os.path.join(OUT, "pewflame_4x4.png"))

# ---------- 2. pewburst_4x4: one-shot lumpy fire burst: pops, swells, cools and tears apart
R2 = np.sqrt(X * X + Y * Y); TH = np.arctan2(Y, X)
rng = np.random.default_rng(5)
lobes = [(0, 0, 0.5)] + [(0.38 * np.cos(k * 0.785 + rng.uniform(-0.3, 0.3)), 0.34 * np.sin(k * 0.785 + rng.uniform(-0.3, 0.3)), rng.uniform(0.22, 0.34)) for k in range(8)]
nC = pnoise(N, N, 103, 1.3, 0.35)
frames = []
for i in range(16):
    t = i / 15
    g = 0.35 + 0.75 * (1 - (1 - min(t * 1.7, 1)) ** 3)
    F = np.full(X.shape, -1.0)
    for lx, ly, lr in lobes:
        F = np.maximum(F, 1 - np.sqrt((X - lx * g) ** 2 + (Y - ly * g - 0.12 * t) ** 2) / (lr * g))
    F = F * 0.8 + (nC - 0.5) * (0.7 + 0.4 * t) + (np.roll(nA, 40, 1) - 0.5) * 0.35
    F = F - max(t - 0.3, 0) ** 1.2 * 0.9 - (nC < 0.25 + 0.6 * t) * max(t - 0.45, 0) * 1.6
    frames.append(fire_rgba(F, 0.0, 0.025, 0.95 - 0.45 * t))
sheet(frames).save(os.path.join(OUT, "pewburst_4x4.png"))


def save(arr, name):
    Image.fromarray(arr.clip(0, 255).astype(np.uint8), "RGBA").save(os.path.join(OUT, name))


# ---------- 3. crescent.png: thin tapered arc, white core line + soft glow edge (tint gold with Color)
r0 = 0.78
ang = np.degrees(TH)
span = np.clip(1 - np.abs(ang - 90) / 80, 0, 1)            # arc over the top, 160 deg, thick in the middle
thick = 0.075 * np.sin(span * np.pi / 2) ** 1.2
d = np.abs(R2 - r0)
core = ss(0.0, 1.0, 1 - d / np.maximum(thick * 0.45, 1e-4))
body = ss(0.0, 1.0, 1 - d / np.maximum(thick, 1e-4))
glow = np.clip(1 - d / np.maximum(thick * 2.2, 1e-4), 0, 1) ** 2 * 0.45
A = np.clip(np.maximum(body, glow) * (span > 0), 0, 1)
save(np.dstack([np.full(X.shape, 255.0), 235 + 20 * core, 190 + 65 * core, A * 255]), "crescent.png")

# ---------- 4. streak.png: long thin spark (vertical), tapered both ends
prof = np.clip(1 - np.abs(Y) / 0.97, 0, 1) ** 0.8
w = 0.035 * prof + 0.003
core = ss(0, 1, 1 - np.abs(X) / np.maximum(w * 0.5, 1e-4))
A = np.maximum(ss(0, 1, 1 - np.abs(X) / w), np.clip(1 - np.abs(X) / (w * 3), 0, 1) ** 2 * 0.35) * (prof > 0)
save(np.dstack([np.full(X.shape, 255.0), 240 + 15 * core, 200 + 55 * core, A * 255]), "streak.png")

# ---------- 5. wisp_4x4: black curling smoke strands (one shot): appear, curl, thin out
frames = []
strands = [(rng.uniform(-0.5, 0.5), rng.uniform(0.6, 1.2), rng.uniform(0, 6.28), rng.uniform(0.03, 0.06)) for _ in range(5)]
for i in range(16):
    t = i / 15
    A = np.zeros(X.shape)
    for sx, freq, ph, wd in strands:
        cx = sx * (1 + 0.4 * t) + 0.3 * np.sin(Y * 3.2 * freq + ph + t * 2.5) * (0.6 + 0.6 * t)
        life = np.clip(1 - np.abs(Y - (-0.1 + 0.3 * t)) / (0.85 + 0.1 * t), 0, 1) ** 0.6
        ww = wd * (1.4 - t) * life
        A = np.maximum(A, ss(0, 1, 1 - np.abs(X - cx) / np.maximum(ww, 1e-4)) * (life > 0))
    A = A * (1 - ss(0.65, 1.0, t))
    save_frame = np.dstack([np.full(X.shape, 14.0), np.full(X.shape, 11.0), np.full(X.shape, 10.0), A * 230])
    frames.append(save_frame.clip(0, 255).astype(np.uint8))
sheet(frames).save(os.path.join(OUT, "wisp_4x4.png"))

# ---------- 6. smoke_4x4: soft grey puff (one shot), lighter top, erodes; tint with Color
frames = []
nD = pnoise(N, N, 104, 1.8, 0.2)
blobs = [(rng.uniform(-0.35, 0.35), rng.uniform(-0.3, 0.3), rng.uniform(0.42, 0.6)) for _ in range(7)]
for i in range(16):
    t = i / 15
    g = 0.6 + 0.5 * (1 - (1 - t) ** 2)
    F = np.full(X.shape, -1.0)
    for bx, by, br in blobs:
        F = np.maximum(F, 1 - np.sqrt((X - bx * g) ** 2 + (Y - by * g - 0.15 * t) ** 2) / (br * g))
    F = F + (nD - 0.5) * 0.4 - t * 0.35
    A = ss(-0.05, 0.35, F) * (0.85 - 0.3 * t)
    shade = 150 + 80 * ss(-0.4, 0.5, Y + (nD - 0.5) * 0.4)
    frames.append(np.dstack([shade, shade * 0.98, shade * 0.95, A * 255]).clip(0, 255).astype(np.uint8))
sheet(frames).save(os.path.join(OUT, "smoke_4x4.png"))

# ---------- 7. firestrip.png: tileable (in X) flamethrower strip: strands streaming along X, hot centre band
H, W = 128, 512
sy, sx_ = np.mgrid[0:H, 0:W]
v = (sy + 0.5) / H * 2 - 1
nE = pnoise(H * 2, W, 105, 1.4, 0.3)[:H]
nF = pnoise(H * 2, W, 106, 2.0, 0.08)[:H]
stretch = np.roll(nE, 0, axis=1)
F = (1 - np.abs(v + (nF - 0.5) * 0.5) / 0.9) * 0.9 + (stretch - 0.5) * 0.9
save(fire_rgba(F, 0.05, 0.04, 1.0).astype(float), "firestrip.png")

# preview on dark
prev = Image.new("RGBA", (1024 * 2 + 20, 1024 + 300), (18, 18, 22, 255))
for k, nm in enumerate(["pewflame_4x4.png", "pewburst_4x4.png"]):
    im = Image.open(os.path.join(OUT, nm)); prev.alpha_composite(im, (k * 1044, 0))
x = 0
for nm in ["crescent.png", "streak.png", "wisp_4x4.png", "smoke_4x4.png", "firestrip.png"]:
    im = Image.open(os.path.join(OUT, nm))
    if nm == "smoke_4x4.png":
        bg = Image.new("RGBA", im.size, (90, 70, 60, 255)); im = Image.alpha_composite(bg, im)
    if nm == "wisp_4x4.png":
        bg = Image.new("RGBA", im.size, (200, 170, 120, 255)); im = Image.alpha_composite(bg, im)
    im = im.resize((int(280 * im.width / im.height), 280)) if nm == "firestrip.png" else im.resize((280, 280))
    prev.alpha_composite(im, (x, 1034)); x += im.width + 10
prev.convert("RGB").resize((prev.width // 2, prev.height // 2)).save(os.path.join(OUT, "pew_preview.jpg"), quality=88)
print("ok")
