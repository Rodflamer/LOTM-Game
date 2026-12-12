"""Black blood shapes (original): torn radial burst, one-sided spray, running drips. White on alpha, tinted black in Roblox."""
import numpy as np, os, math
from PIL import Image, ImageFilter
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "textures"); N = 1024
Y, X = np.mgrid[0:N, 0:N]; X = (X + .5) / N * 2 - 1; Y = (Y + .5) / N * 2 - 1
def rag(seed, n=6):
    r = np.random.default_rng(seed); th = np.arctan2(Y, X); f = np.zeros_like(X)
    for k in range(2, 2 + n * 3): f += r.normal() / k ** .8 * np.sin(k * th + r.uniform(0, 6.28))
    return f
def spine(m, a, r0, L, w, tip, gap, bend, r):
    c, s = math.cos(a), math.sin(a); u = X * c + Y * s; v = -X * s + Y * c; v = v - bend * np.clip(u - r0, 0, 2) ** 2
    t = np.clip((u - r0 * .5) / (L - r0 * .5), 0, 1); hw = w * (1 - t) ** 1.7 + .0045 + .006 * np.sin(u * 38 + r.uniform(0, 6)) * (1 - t)
    m |= (np.abs(v) < hw) & (u > r0 * .4) & (u < L)
    uu = (u - L - gap) / (tip * 2.6); taper = np.where(uu < 0, .55, 1.0); m |= (uu ** 2 + (v / (tip * taper)) ** 2) < 1
def finish(m, name):
    im = Image.fromarray((m * 255).astype("u1")).filter(ImageFilter.GaussianBlur(7)); a = np.asarray(im).astype(float) / 255; a = np.clip((a - .40) / .10, 0, 1)
    a *= np.clip((1 - np.maximum(np.abs(X), np.abs(Y))) / .03, 0, 1); o = np.dstack([np.full((N, N, 3), 255.), a * 255]).astype("u1"); Image.fromarray(o).resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, name + ".png"))
r = np.random.default_rng(11); R = np.hypot(X, Y)
m = R < .20 * (1 + .55 * rag(3) / 2.2)
for i in range(34): spine(m, r.uniform(0, 6.28), .16, r.uniform(.34, .93) ** 1.1, r.uniform(.018, .060), r.uniform(.006, .020), r.choice([0, 0, .03, .07]), r.uniform(-.25, .25), r)
finish(m, "Splat_Burst")
r = np.random.default_rng(5); m = np.hypot((X + .58) / 1.9, Y) < .085 * (1 + .5 * rag(8) / 2); XX = X.copy(); X = X + .62
for i in range(30): spine(m, r.normal(0, .42), .12, r.uniform(.45, 1.52), r.uniform(.014, .052), r.uniform(.006, .019), r.choice([0, .03, .08, .14]), r.uniform(-.14, .14), r)
X = XX; finish(m, "Splat_Spray")
r = np.random.default_rng(9); m = (np.abs(Y + .80 - .05 * np.sin(X * 7) - .03 * np.sin(X * 19)) < .10 * (1 - X ** 2))
for i in range(17):
    x0 = r.uniform(-.8, .8); L = r.uniform(-.45, .82); w = r.uniform(.012, .034); xc = x0 + .012 * np.sin(Y * 9 + i); t = np.clip((Y + .85) / (L + .85), 0, 1)
    m |= (np.abs(X - xc) < w * (1 - .55 * t)) & (Y > -.85) & (Y < L); m |= ((X - xc) / (w * .95)) ** 2 + ((Y - L) / (w * 2.6)) ** 2 < 1
finish(m, "Splat_Drip")
