"""Seamless concrete tile for the Roblox MaterialVariant (Color, Normal OpenGL, Roughness), 512 px. Tiles because every field is periodic (FFT)."""
import numpy as np, os
from PIL import Image
N = 512; rng = np.random.default_rng(7); H = os.path.dirname(os.path.abspath(__file__))
k = np.fft.fftfreq(N)[:, None] ** 2 + np.fft.fftfreq(N)[None, :] ** 2
def field(scale, power=1.0):
    f = np.fft.fft2(rng.normal(size=(N, N))) * np.exp(-k * (N / scale) ** 2) ; x = np.real(np.fft.ifft2(f)); x = (x - x.mean()) / x.std(); return x
mott = field(6) * .6 + field(20) * .3 + field(80) * .25
grit = rng.normal(size=(N, N)); grit = np.real(np.fft.ifft2(np.fft.fft2(grit) * np.exp(-k * (N / 220) ** 2))); grit = (grit - grit.mean()) / grit.std()
def spots(n, r0, r1):
    m = np.zeros((N, N)); yy, xx = np.mgrid[0:N, 0:N]
    for _ in range(n):
        cx, cy, r = rng.uniform(0, N), rng.uniform(0, N), rng.uniform(r0, r1)
        dx = (xx - cx + N / 2) % N - N / 2; dy = (yy - cy + N / 2) % N - N / 2
        m = np.maximum(m, np.clip(1 - np.hypot(dx * rng.uniform(.7, 1.3), dy) / r, 0, 1))
    return m
pores = spots(420, .8, 2.2); chips = spots(9, 3, 7) * np.clip(field(60) + .5, 0, 1)
h = .25 * mott * .1 + .05 * grit - 1.0 * (pores > .2) * pores - .8 * np.clip(chips * 2, 0, 1)
v = .54 + .035 * mott + .025 * grit
v = v * (1 - .45 * (pores > .25)) + .06 * np.clip(chips * 2, 0, 1)
col = np.stack([v, v * .995, v * .975], 2)
Image.fromarray((np.clip(col, 0, 1) ** (1) * 255).astype("uint8")).save(os.path.join(H, "textures", "Concrete_Color.png"))
gy, gx = np.gradient(np.pad(h, 1, mode="wrap"))[0][1:-1, 1:-1], np.gradient(np.pad(h, 1, mode="wrap"))[1][1:-1, 1:-1]
s = 2.2; nx, ny, nz = -gx * s, gy * s, np.ones_like(h); l = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2)
Image.fromarray((np.stack([nx / l, ny / l, nz / l], 2) * .5 + .5).clip(0, 1).__mul__(255).astype("uint8")).save(os.path.join(H, "textures", "Concrete_Normal.png"))
r = .78 + .05 * mott - .12 * np.clip(chips * 2, 0, 1) + .08 * (pores > .25)
Image.fromarray((np.clip(r, 0, 1) * 255).astype("uint8")).save(os.path.join(H, "textures", "Concrete_Rough.png"))
t = Image.open(os.path.join(H, "textures", "Concrete_Color.png")); w = Image.new("RGB", (N * 2, N * 2))
for i in range(4): w.paste(t, (i % 2 * N, i // 2 * N))
w.save(os.path.join(H, "renders", "_tile2x2.jpg")); print("ok")
