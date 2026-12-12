"""Fireball v2 textures (2026-11-21): stylised cel / toon fire, the anime battlegrounds look.
Hard-edged colour bands (white core -> yellow -> orange -> red rim), designed silhouettes, no soft volumetric puffs.
Writes into this folder:
  toonflame_4x4.png  looping flame tongue (tip points UP = +V), for the orb body and the streak tail
  toonburst_4x4.png  one-shot spiky burst that grows, cools and breaks into chunks (impact hero)
  toonsmoke_4x4.png  one-shot dark cel smoke puff that erodes (sits UNDER the fire)
  toonring.png       thin broken shock ring
  toonspeck.png      a sharp diamond streak (for VelocityParallel specks/embers)
  toonglow.png       soft round glow (the subtle glow layer)
  toonscorch.png     dark scorch blotch with a hard ragged edge (ground mark)
Run: python make_toon_fire.py
"""
import numpy as np
from PIL import Image
import os

OUT = os.path.dirname(os.path.abspath(__file__))
N = 256          # frame size
rng = np.random.default_rng(7)


def periodic_noise(h, w, scale, seed):
    """fbm-ish noise that tiles in both axes (FFT with a power-law spectrum)."""
    r = np.random.default_rng(seed)
    fy = np.fft.fftfreq(h)[:, None]
    fx = np.fft.fftfreq(w)[None, :]
    f = np.sqrt(fx * fx + fy * fy)
    f[0, 0] = 1
    amp = 1 / (f ** 1.6) * np.exp(-(f * scale) ** 2 * 0)
    amp[f > 0.25] = 0
    ph = r.uniform(0, 2 * np.pi, (h, w))
    n = np.real(np.fft.ifft2(amp * np.exp(1j * ph)))
    n = (n - n.min()) / (n.max() - n.min())
    return n


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


AA = 0.018   # band edge softness: ~1-2 px antialias, still reads as a hard cel edge


def bands(F, stops):
    """stops: list of (threshold, rgb). F above threshold takes that colour; lowest threshold = alpha edge."""
    rgb = np.zeros(F.shape + (3,))
    a = smoothstep(stops[0][0] - AA, stops[0][0] + AA, F)
    rgb[:] = stops[0][1]
    for th, col in stops[1:]:
        m = smoothstep(th - AA, th + AA, F)[..., None]
        rgb = rgb * (1 - m) + np.array(col) * m
    return np.dstack([rgb, a * 255]).clip(0, 255).astype(np.uint8)


FIRE = [(0.0, (205, 40, 18)), (0.16, (255, 120, 24)), (0.36, (255, 214, 70)), (0.58, (255, 252, 228))]

yy, xx = np.mgrid[0:N, 0:N]
X = (xx + 0.5) / N * 2 - 1
Y = 1 - (yy + 0.5) / N * 2          # +Y up


def sheet(frames):
    S = Image.new("RGBA", (N * 4, N * 4), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        S.paste(Image.fromarray(f, "RGBA"), ((i % 4) * N, (i // 4) * N))
    return S


# ---------------- flame tongue (loops: noise scrolls exactly one period over 16 frames)
noiseA = periodic_noise(N, N, 1, 11)
noiseB = periodic_noise(N, N, 1, 12)
flames = []
for i in range(16):
    t = i / 16
    sh = int(round(t * N))
    nA = np.roll(noiseA, -sh, axis=0)          # rows scroll upward (flame rises)
    nB = np.roll(noiseB, -sh * 2 % N, axis=0)
    up = np.clip(Y + 0.35, 0, None)            # height above the base
    # tongue sway, looping
    xs = X + 0.10 * np.sin(Y * 5.5 - t * 2 * np.pi) * up + (nB - 0.5) * 0.22 * up
    wid = 0.50 * (1 - up / 1.25).clip(0.02, 1) ** 0.9
    ys = np.where(Y < -0.35, (Y + 0.35) / 0.48, up / 1.2)
    F = 1 - np.sqrt((xs / np.maximum(wid, 1e-3)) ** 2 * (Y >= -0.35) + (xs / 0.50) ** 2 * (Y < -0.35) + ys ** 2)
    F = F + (nA - 0.5) * (0.25 + 0.55 * up)    # ragged licking edges, more toward the tip
    F = F * 0.9
    flames.append(bands(F, FIRE))
sheet(flames).save(os.path.join(OUT, "toonflame_4x4.png"))

# ---------------- spiky burst (one shot)
R2 = np.sqrt(X * X + Y * Y)
TH = np.arctan2(Y, X)
spike_phase = rng.uniform(0, 2 * np.pi, 3)
bursts = []
nC = periodic_noise(N, N, 1, 21)
for i in range(16):
    t = i / 15
    R = 0.22 + 0.68 * (1 - (1 - min(t * 1.6, 1)) ** 3)           # ease-out growth, done by ~60%
    spikes = (0.55 * np.abs(np.sin(TH * 4 + spike_phase[0])) ** 3 + 0.35 * np.abs(np.sin(TH * 7 + spike_phase[1])) ** 4
              + 0.2 * np.sin(TH * 11 + spike_phase[2]))
    F = 1 - R2 / (R * (0.72 + 0.5 * spikes))
    F = F + (nC - 0.5) * 0.35
    # cool + break apart: thresholds climb, holes open from the centre outward
    F = F - (max(t - 0.25, 0) ** 1.3) * 1.05 - (nC < 0.35 + 0.5 * t) * max(t - 0.45, 0) * 1.4
    stops = [(0.0, (190, 34, 14)), (0.13, (255, 115, 22)), (0.30 + 0.25 * t, (255, 212, 66)), (0.48 + 0.6 * t, (255, 252, 230))]
    bursts.append(bands(F, stops))
sheet(bursts).save(os.path.join(OUT, "toonburst_4x4.png"))

# ---------------- dark cel smoke (one shot), a lighter top band for form
smokes = []
blobs = [(rng.uniform(-0.4, 0.4), rng.uniform(-0.3, 0.3), rng.uniform(0.38, 0.55)) for _ in range(7)]
nD = periodic_noise(N, N, 1, 31)
for i in range(16):
    t = i / 15
    g = 0.65 + 0.45 * (1 - (1 - t) ** 2)
    F = np.full(X.shape, -1.0)
    for bx, by, br in blobs:
        F = np.maximum(F, 1 - np.sqrt((X - bx * g) ** 2 + (Y - by * g - 0.15 * t) ** 2) / (br * g))
    F = F + (nD - 0.5) * 0.3 - (nD < 0.2 + 0.7 * t) * max(t - 0.35, 0) * 1.5 - t * 0.25
    top = smoothstep(-0.05, 0.25, Y - 0.1 * t + (nD - 0.5) * 0.3)
    rgb = np.where(top[..., None] > 0.5, np.array((78, 62, 58)), np.array((34, 26, 26)))
    a = smoothstep(-AA, AA, F) * 255
    smokes.append(np.dstack([rgb, a]).astype(np.uint8))
sheet(smokes).save(os.path.join(OUT, "toonsmoke_4x4.png"))

# ---------------- single images
def save(arr, name):
    Image.fromarray(arr, "RGBA").save(os.path.join(OUT, name))

# ring: thin, hard, slightly broken
ring_n = (np.sin(TH * 9) * 0.5 + 0.5) * 0.5 + nC * 0.5
F = 1 - np.abs(R2 - 0.84) / (0.022 + 0.022 * ring_n)
F = F - (ring_n < 0.22) * 0.8
a = smoothstep(-AA * 2, AA * 2, F)
save(np.dstack([np.full(X.shape + (3,), 255), a * 255]).astype(np.uint8), "toonring.png")

# speck: sharp diamond streak along V
F = 1 - (np.abs(X) / 0.16 + np.abs(Y) / 0.95)
core = smoothstep(0.35, 0.45, F)
rgb = np.dstack([np.full(X.shape, 255), 230 + 25 * core, 150 + 100 * core])
save(np.dstack([rgb, smoothstep(-AA, AA, F) * 255]).clip(0, 255).astype(np.uint8), "toonspeck.png")

# glow: soft radial (the one soft element - it is a glow, not a shape)
a = np.clip(1 - R2, 0, 1) ** 2.2
save(np.dstack([np.full(X.shape + (3,), 255), a * 255]).astype(np.uint8), "toonglow.png")

# scorch: dark blotch, ragged hard edge, darker centre
F = 1 - R2 / (0.78 + 0.18 * np.sin(TH * 6 + 1) * 0.5 + (nC - 0.5) * 0.5)
inner = smoothstep(0.35, 0.4, F)
rgb = np.dstack([18 + 20 * (1 - inner), 14 + 14 * (1 - inner), 12 + 10 * (1 - inner)])
save(np.dstack([rgb, smoothstep(-AA, AA, F) * (200 + 55 * inner)]).clip(0, 255).astype(np.uint8), "toonscorch.png")

# preview: everything on grey and black
prev = Image.new("RGBA", (N * 4 * 3 + 40, N * 4 + 300), (60, 60, 66, 255))
for k, nm in enumerate(["toonflame_4x4.png", "toonburst_4x4.png", "toonsmoke_4x4.png"]):
    im = Image.open(os.path.join(OUT, nm))
    bg = Image.new("RGBA", im.size, (110, 110, 118, 255) if k == 2 else (20, 20, 24, 255))
    prev.paste(Image.alpha_composite(bg, im), (k * (N * 4 + 20), 0))
for k, nm in enumerate(["toonring.png", "toonspeck.png", "toonglow.png", "toonscorch.png"]):
    im = Image.open(os.path.join(OUT, nm)).resize((280, 280))
    bg = Image.new("RGBA", im.size, (150, 140, 120, 255) if nm == "toonscorch.png" else (20, 20, 24, 255))
    prev.paste(Image.alpha_composite(bg, im), (k * 300, N * 4 + 10))
prev.convert("RGB").resize((prev.width // 2, prev.height // 2)).save(os.path.join(OUT, "toon_preview.jpg"), quality=88)
print("ok")
