"""Rin Kagune 1 surface maps (original): overlapping keeled scales, belly plates, two winding veins.
python make_maps.py -> textures/Scale_{Color,Height,Vein,Normal,Rough}.png   u = round the tendril (0 = dorsal), v = base (bottom) to tip (top)"""
import math, os
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, "textures"); os.makedirs(OUT, exist_ok=True)
W, H, L, R, NA = 1024, 4096, 6.6, .40, 13                           # NA scales round the tendril
sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def radius(s): return R * (.78 + .34 * sm(0, .12, s) * (1 - sm(.12, .5, s)) + .12 * np.sin(np.minimum(s, .6) / .6 * math.pi)) * (1 - .70 * sm(.38, 1, s) ** 1.25)
u = (np.arange(W) + .5) / W; s1 = (np.arange(H) + .5) / H
circ = 2 * math.pi * radius(s1) * .93; pitch = circ / NA * .80        # row spacing follows the taper, so scales keep their shape
rho1 = np.cumsum(L / H / pitch); print("rows", rho1[-1])
U, RHO = np.meshgrid(u, rho1); S = np.meshgrid(u, s1)[1]; ANG = (U * 2 * math.pi + math.pi) % (2 * math.pi) - math.pi   # -pi..pi, 0 = dorsal
REACH = 1.75
def scale(k, x, y):
    """inside, height, edge distance for a scale: free end towards the tip"""
    t = np.clip(y / REACH, 0, 1); w = .60 * np.sqrt(np.clip(1 - t ** 3.4, 0, 1)) * (1 - .06 * t); d = w - np.abs(x)
    h = .45 + .40 * t - .5 * x * x + .10 * np.exp(-(x / .075) ** 2) * sm(.1, .55, t) ; return (d > 0) & (y >= 0) & (y < REACH), h, d, t
rng = np.random.default_rng(4)
def layer(k):
    off = .5 * (k % 2); xx = U * NA + off; cell = np.floor(xx + .5); x = xx - cell; y = RHO - k
    ins, h, d, t = scale(k, x, y); rid = (np.sin((cell % NA) * 12.9898 + k * 78.233) * 43758.5453) % 1; return ins, h, d, t, rid
base = np.floor(RHO)
hgt = np.zeros_like(U); edge = np.zeros_like(U); tt = np.zeros_like(U); rid = np.zeros_like(U); done = np.zeros(U.shape, bool)
for dk in (1, 0):                                                     # the row nearer the base lies on top
    ins, h, d, t, r = layer(base - dk); m = ins & ~done
    hgt[m], edge[m], tt[m], rid[m] = h[m], d[m], t[m], r[m]; done |= m
# belly: broad cross plates, like a snake's underside
bel = sm(2.500, 2.515, np.abs(ANG)); yb = (RHO * .5) % 1; hb = .35 + .5 * yb - .08 * np.cos(ANG * 2); eb = np.minimum(yb, 1 - yb) * 1.2
hgt = hgt * (1 - bel) + hb * bel; edge = edge * (1 - bel) + eb * bel; edge = np.minimum(edge, np.abs(np.abs(ANG) - 2.507) * .9); tt = tt * (1 - bel) + yb * bel; rid = rid * (1 - bel) + .4 * bel
ton = sm(.78, .93, S)                                                  # the flat tip keeps its scales, finer and flatter
hgt = hgt * (1 - .35 * ton)
root = 1 - sm(.07, .15, S + .020 * np.sin(ANG * 5 + 1.3) + .009 * np.sin(ANG * 11))   # where it leaves the body: smooth flesh in strands, scales grow out of it
strand = .5 + .10 * np.sin(ANG * 13 + 2 * np.sin(S * 60)) + .05 * np.sin(ANG * 29 + 3 * np.sin(S * 40))
hgt = hgt * (1 - root) + strand * root; edge = edge * (1 - root) + .5 * root; tt = tt * (1 - root) + .35 * root
# two veins, one on each flank, winding; width swells and thins; they never meet
def vein(side, p):
    a = side * (1.42 + .34 * np.sin(2 * math.pi * 2.3 * S + p) + .19 * np.sin(2 * math.pi * 5.1 * S + 2.1 * p) + .08 * np.sin(2 * math.pi * 11.7 * S + 3.3 * p)); a = a * (1 - ton) + side * 1.50 * ton
    slope = np.abs(np.gradient(a[:, 0], s1)) * radius(s1) / L; cor = 1 / np.sqrt(1 + slope ** 2)
    d = np.abs(ANG - a) * radius(s1)[:, None] * cor[:, None]
    w = (.030 + .014 * np.sin(2 * math.pi * 3.7 * S + p * 1.7) + .006 * np.sin(2 * math.pi * 9.1 * S + p)) * (1 - .62 * sm(.35, 1, S)) * sm(.0, .05, S) * (1 - sm(.955, .995, S)); w = np.maximum(w, 1e-4)
    return np.clip(1 - d / w, 0, 1), np.exp(-(d / (w * 2.1)) ** 2) * (w > .002)
v1, g1 = vein(1, .6); v2, g2 = vein(-1, 2.9); vn = np.maximum(v1, v2); gl = np.maximum(g1, g2)
hgt = hgt * (1 - .55 * gl) + .62 * np.sqrt(vn) + .0                    # sunk among the scales, the vein itself raised
gap = 1 - sm(0, .085, edge)                                            # dark line under every free edge
rim = sm(.0, .05, edge) * (1 - sm(.05, .17, edge)) * sm(.35, .9, tt)   # lit edge of the free end
grain = rng.normal(0, 1, (H // 4, W // 4)); grain = np.asarray(Image.fromarray(grain.astype("f4")).resize((W, H), Image.BICUBIC))
deep, body, lit = np.array([46, 4, 12.]), np.array([150, 12, 30.]), np.array([232, 44, 62.])
g = np.clip(.12 + .75 * tt + .22 * (rid - .5) + .03 * grain, 0, 1)[..., None]
col = deep * (1 - g) + body * g; col = col * (1 - rim[..., None] * .75) + lit * rim[..., None] * .75
bc = np.array([176, 30, 46.]) * (.62 + .38 * yb[..., None]); col = col * (1 - bel[..., None] * .55) + bc * bel[..., None] * .55
col *= (1 - .86 * gap * (1 - vn))[..., None]; col *= (1 - .55 * gl * (1 - np.minimum(1, vn * 2)))[..., None]
col = col * (1 - .42 * ton[..., None]) + np.array([74, 5, 16.]) * .42 * ton[..., None]
rf = np.array([112, 8, 22.]) * (.72 + .5 * (strand - .4))[..., None]; col = col * (1 - root[..., None]) + rf * root[..., None]
dors = sm(.0, .9, np.abs(ANG))[..., None]; col *= .80 + .20 * dors
vc = np.array([255, 10, 24.]); k = np.clip(vn * 2.2, 0, 1)[..., None]; col = col * (1 - k) + vc * k
save = lambda n, a: Image.fromarray(np.clip(a, 0, 255).astype("u1")[::-1]).save(os.path.join(OUT, n + ".png"))
save("Scale_Color", col); save("Scale_Height", hgt / 1.5 * 255); save("Scale_Vein", np.clip(vn * 1.8, 0, 1) * 255); save("Scale_Rough", (.44 + .25 * gap + .12 * (rid - .5) - .12 * root) * 255)
# ---------------------------------------------------------------- game set: 1024, two strips side by side (s 0..SPLIT, SPLIT..1), padded
SPLIT, N, PAD = .45, 1024, .008
hh = hgt / 1.5 * .034                                                  # studs
dv = np.gradient(hh, axis=0) / (L / H); du = (np.roll(hh, -1, 1) - np.roll(hh, 1, 1)) / 2 / (circ[:, None] / W)
du *= np.clip(circ / circ.max() * 1.6, .35, 1)[:, None]                # calmer where the scales get tiny
nrm = np.dstack([-du, -dv, np.ones_like(du)]); nrm /= np.linalg.norm(nrm, axis=2, keepdims=True)
maps = {"Color": col, "Normal": (nrm * .5 + .5) * 255, "Rough": np.repeat((.44 + .25 * gap + .12 * (rid - .5) - .12 * root)[..., None] * 255, 3, 2), "Emit": np.repeat((np.clip(vn * 1.8, 0, 1) * 255)[..., None], 3, 2)}
M2 = N * 2; px = (np.arange(M2) + .5) / M2; X, Y = np.meshgrid(px, px)
left = X < .5; xx = np.where(left, X, X - .5) * 2; uu = (xx - 2 * PAD) / (1 - 4 * PAD); vv = np.clip((Y - PAD) / (1 - 2 * PAD), 0, 1)
ss = np.where(left, vv * SPLIT, SPLIT + vv * (1 - SPLIT)); ui = (np.floor(uu * W).astype(int)) % W; si = np.clip((ss * H).astype(int), 0, H - 1)
from PIL import ImageFilter
for k, m in maps.items():
    soft = np.asarray(Image.fromarray(np.clip(m, 0, 255).astype("u1")).filter(ImageFilter.BoxBlur(.6))).astype(float)
    im = Image.fromarray(soft[si, ui].astype("u1")[::-1]).resize((N, N), Image.LANCZOS); im.save(os.path.join(OUT, "Rin_" + k + ".png"))
