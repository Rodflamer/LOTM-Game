# Traces the reference image into outline curves for scythe v6 (run with normal Python: numpy, scipy, Pillow).
# Dark metal = the handle (head, neck spikes, the black band along the blade's back, shaft, pommel); pink = blade.
# Writes trace.json: closed polylines in image pixels (x right, y down), outer outlines and holes per layer:
#   head0 (full silhouette), head1 (inset 4 px: raised plate), head2 (inset 9 px: top plate),
#   pom0, pom1 (pommel), plus the band mask's lower edge for the blade.
import json, math, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

REF = sys.argv[1] if len(sys.argv) > 1 else "reference.png"
HERE = os.path.dirname(os.path.abspath(__file__))
im = np.array(Image.open(REF).convert("RGB")).astype(int)
H, W = im.shape[:2]
v = im.max(2); mn = im.min(2)
obj = (mn < 215) | ((v - mn) > 45)
obj = nd.binary_opening(obj, iterations=1)
dark = nd.binary_closing((v < 120) & obj, structure=np.ones((3, 3)), iterations=3) & obj
pink = obj & ~dark
lab, n = nd.label(pink); sizes = nd.sum(pink, lab, range(1, n + 1)); big = 1 + int(np.argmax(sizes))
handle = dark | (pink & (lab != big))                        # small pink bits (gem, rim highlights) belong to the handle
handle = nd.binary_fill_holes(handle) & ~(nd.binary_fill_holes(handle) & ~nd.binary_closing(handle, iterations=1) & False) | handle
def keep_big(m, min_px):
    lab, n = nd.label(m)
    if n == 0: return m
    sizes = nd.sum(m, lab, range(1, n + 1)); keep = np.zeros(n + 1, bool); keep[1:] = sizes >= min_px
    return keep[lab]

yy, xx = np.mgrid[0:H, 0:W]
SH0, SH1 = np.array([262, 386]), np.array([586, 860]); d = (SH1 - SH0) / np.linalg.norm(SH1 - SH0)
along0 = (xx - SH0[0]) * d[0] + (yy - SH0[1]) * d[1]
along1 = (xx - SH1[0]) * d[0] + (yy - SH1[1]) * d[1]
head = handle & (along0 < 14)
# v7: the band must not cover the blade's tip - end it in a taper (longer along the spine, shorter below)
top_y = np.full(W, H, float)
cols = np.where(head.any(0))[0]
for x in cols: top_y[x] = np.where(head[:, x])[0].min()
BAND_END = 628
cut = (xx > 520) & (xx > BAND_END - 1.6 * (yy - top_y[None, :]))
head = head & ~cut
head = keep_big(head, 40)
pom = handle & (along1 > -10)

def march(mask, sigma=1.0):
    """Marching squares on a blurred mask at level 0.5 -> list of closed polylines (x, y) in pixels."""
    f = nd.gaussian_filter(np.pad(mask.astype(float), 2), sigma)
    segs = []
    h, w = f.shape
    def interp(p, q, a, b):
        t = 0.5 if b == a else (0.5 - a) / (b - a); return (p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)
    for y in range(h - 1):
        row0, row1 = f[y], f[y + 1]
        for x in range(w - 1):
            a, b, c, e = row0[x], row0[x + 1], row1[x + 1], row1[x]          # tl, tr, br, bl
            k = (a > 0.5) * 8 + (b > 0.5) * 4 + (c > 0.5) * 2 + (e > 0.5)
            if k == 0 or k == 15: continue
            T = interp((x, y), (x + 1, y), a, b); R = interp((x + 1, y), (x + 1, y + 1), b, c)
            B = interp((x, y + 1), (x + 1, y + 1), e, c); L = interp((x, y), (x, y + 1), a, e)
            table = {1: [(L, B)], 2: [(B, R)], 3: [(L, R)], 4: [(T, R)], 5: [(L, T), (B, R)], 6: [(T, B)], 7: [(L, T)],
                     8: [(T, L)], 9: [(T, B)], 10: [(T, R), (L, B)], 11: [(T, R)], 12: [(L, R)], 13: [(B, R)], 14: [(L, B)]}
            segs += table[k]
    key = lambda p: (round(p[0], 3), round(p[1], 3))
    adj = {}
    for i, (p, q) in enumerate(segs):
        adj.setdefault(key(p), []).append(i); adj.setdefault(key(q), []).append(i)
    used = [False] * len(segs); loops = []
    for i0 in range(len(segs)):
        if used[i0]: continue
        used[i0] = True; p, q = segs[i0]; loop = [p, q]; cur = q
        while True:
            nxt = [j for j in adj.get(key(cur), []) if not used[j]]
            if not nxt: break
            j = nxt[0]; used[j] = True; a2, b2 = segs[j]
            cur = b2 if key(a2) == key(cur) else a2
            if key(cur) == key(loop[0]): break
            loop.append(cur)
        if len(loop) > 8: loops.append([(x - 2, y - 2) for x, y in loop])
    return loops

def rdp(pts, eps):
    if len(pts) < 3: return pts
    a, b = np.array(pts[0]), np.array(pts[-1]); ab = b - a; L = np.linalg.norm(ab) or 1e-9
    dmax, idx = 0, 0
    for i in range(1, len(pts) - 1):
        p = np.array(pts[i]); dd = abs(ab[0] * (a[1] - p[1]) - ab[1] * (a[0] - p[0])) / L
        if dd > dmax: dmax, idx = dd, i
    if dmax > eps: return rdp(pts[:idx + 1], eps)[:-1] + rdp(pts[idx:], eps)
    return [pts[0], pts[-1]]

def area(p): return 0.5 * sum(p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1] for i in range(len(p)))

def smooth_loop(lp, passes=2):
    """[1/4, 1/2, 1/4] smoothing on a closed loop: removes the pixel wobble; spike tips survive because they are long."""
    for _ in range(passes):
        n = len(lp); lp = [(0.25 * lp[i - 1][0] + 0.5 * lp[i][0] + 0.25 * lp[(i + 1) % n][0],
                            0.25 * lp[i - 1][1] + 0.5 * lp[i][1] + 0.25 * lp[(i + 1) % n][1]) for i in range(n)]
    return lp

def layer(mask, eps=0.8, min_area=25):
    out = []
    for lp in march(mask):
        lp = rdp(smooth_loop(lp[:-1] if lp[0] == lp[-1] else lp), eps)
        if abs(area(lp)) >= min_area: out.append([[round(x, 2), round(y, 2)] for x, y in lp])
    return out

res = {"size": [W, H]}
res["head0"] = layer(keep_big(head, 40))
res["head1"] = layer(keep_big(nd.binary_erosion(head, iterations=4), 60))
res["head2"] = layer(keep_big(nd.binary_erosion(head, iterations=9), 90))
res["pom0"] = layer(keep_big(pom, 30))
res["pom1"] = layer(keep_big(nd.binary_erosion(pom, iterations=3), 30))
# lower edge of the black band over the blade = where the blade becomes visible (per x column, x 200..735)
edge = {}
for x in range(180, W):
    col = np.where(handle[:, x])[0]
    pk = np.where(pink[:, x] & (lab[:, x] == big))[0]
    if len(col) and len(pk): edge[x] = int(pk.min())
res["band_lower"] = edge
blade_edge = {}
for x in range(150, W):
    pk = np.where(pink[:, x] & (lab[:, x] == big))[0]
    if len(pk) > 2: blade_edge[x] = int(pk.max())
res["blade_edge"] = blade_edge
from scipy.spatial import Delaunay
def heightfield(mask, grid=4.4, bspace=2.7, crease=None):
    """Mesh for a sharp-edged plate: boundary points (distance 0) + an interior grid, Delaunay-triangulated,
    each point carrying its distance to the outline in px (Blender turns distance into thickness)."""
    dist = nd.distance_transform_edt(np.pad(mask, 1))[1:-1, 1:-1]
    blur = nd.gaussian_filter(mask.astype(float), 1.0)
    pts, isb = [], []
    for lp in march(mask):
        lp = smooth_loop(lp[:-1] if lp[0] == lp[-1] else lp)
        per = sum(math.dist(lp[i], lp[(i + 1) % len(lp)]) for i in range(len(lp)))
        if per < 20: continue
        n = max(8, int(per / bspace)); acc = [0]
        for i in range(len(lp)): acc.append(acc[-1] + math.dist(lp[i], lp[(i + 1) % len(lp)]))
        j = 0
        for k in range(n):
            t = per * k / n
            while acc[j + 1] < t: j += 1
            a, b = lp[j], lp[(j + 1) % len(lp)]; f = (t - acc[j]) / ((acc[j + 1] - acc[j]) or 1)
            pts.append((a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f)); isb.append(1)
    if crease:   # vertices exactly on the bevel/top crease (distance = crease px), so the crease is a clean line
        for lp in march(dist >= crease):
            lp = smooth_loop(lp[:-1] if lp[0] == lp[-1] else lp)
            per = sum(math.dist(lp[i], lp[(i + 1) % len(lp)]) for i in range(len(lp)))
            if per < 15: continue
            n = max(6, int(per / bspace)); acc = [0]
            for i in range(len(lp)): acc.append(acc[-1] + math.dist(lp[i], lp[(i + 1) % len(lp)]))
            j = 0
            for k in range(n):
                t = per * k / n
                while acc[j + 1] < t: j += 1
                a, b = lp[j], lp[(j + 1) % len(lp)]; f = (t - acc[j]) / ((acc[j + 1] - acc[j]) or 1)
                pts.append((a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f)); isb.append(2)
    ys, xs = np.mgrid[0:mask.shape[0]:grid, 0:mask.shape[1]:grid]
    for x, y in zip(xs.ravel(), ys.ravel()):
        xi, yi = int(x), int(y)
        if mask[yi, xi] and dist[yi, xi] > grid * 0.6 and (not crease or abs(dist[yi, xi] - crease) > grid * 0.4):
            pts.append((x + (grid / 2 if (yi // int(grid)) % 2 else 0), y)); isb.append(0)
    P = np.array(pts); tri = Delaunay(P).simplices; keep = []
    for t in tri:
        c = P[t].mean(0); cx, cy = int(round(c[0])), int(round(c[1]))
        if 0 <= cx < mask.shape[1] and 0 <= cy < mask.shape[0] and blur[cy, cx] > 0.5:
            # drop slivers that bridge a notch: all three edges must be short
            e = max(np.linalg.norm(P[t[0]] - P[t[1]]), np.linalg.norm(P[t[1]] - P[t[2]]), np.linalg.norm(P[t[2]] - P[t[0]]))
            if e < grid * 2.6: keep.append([int(i) for i in t])
    d = [0.0 if b == 1 else (float(crease) if b == 2 else float(nd.map_coordinates(dist, [[p[1]], [p[0]]], order=1)[0])) for p, b in zip(pts, isb)]
    return {"pts": [[round(p[0], 2), round(p[1], 2)] for p in pts], "d": [round(v, 2) for v in d], "b": [1 if b == 1 else 0 for b in isb], "tris": keep}
res["hf_head"] = heightfield(nd.binary_fill_holes(keep_big(head, 40)), crease=6.0)
res["hf_pom"] = heightfield(keep_big(pom, 30), grid=3.0, bspace=2.0, crease=3.5)
print("hf_head", len(res["hf_head"]["pts"]), "pts", len(res["hf_head"]["tris"]), "tris; hf_pom", len(res["hf_pom"]["pts"]), len(res["hf_pom"]["tris"]))
json.dump(res, open(os.path.join(HERE, "trace.json"), "w"))
for k in ("head0", "head1", "head2", "pom0", "pom1"):
    print(k, len(res[k]), "loops", sum(len(l) for l in res[k]), "pts", [round(area(l)) for l in res[k]][:8])
# preview
pv = Image.new("RGB", (W, H), (255, 255, 255)); from PIL import ImageDraw; dr = ImageDraw.Draw(pv)
for k, colr in (("head0", (0, 0, 0)), ("head1", (200, 0, 60)), ("head2", (0, 120, 255)), ("pom0", (0, 0, 0)), ("pom1", (200, 0, 60))):
    for lp in res[k]: dr.line([tuple(p) for p in lp] + [tuple(lp[0])], fill=colr, width=1)
pv.save(os.path.join(HERE, "trace_preview.png"))
