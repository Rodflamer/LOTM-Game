# Practice 76: BREAKING UP A TILING TEXTURE. A ground of 4 x 4 quads, one tile of a seamless (periodic) texture per quad.
# Ways to hide the repeat, each sampled to a 256 x 256 image (64 px per quad):
#   repeat  = correlation of the image with itself shifted by exactly one tile (1.00 = obvious grid, 0 = no repeat)
#   seams   = mean |jump| across quad borders / mean |jump| between neighbouring pixels inside a quad (1.00 = seamless)
import bpy, bmesh, math, random

BUDGET = {"Ground": 32}
T = 64
random.seed(7)

def periodic_noise(cells, seed):
    r = random.Random(seed)
    g = [[r.random() for _ in range(cells)] for _ in range(cells)]
    def f(u, v):                                   # u, v in tile units, periodic with period 1
        x, y = (u % 1) * cells, (v % 1) * cells
        i, j = int(x), int(y); fx, fy = x - i, y - j
        sx, sy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
        a, b = g[j % cells][i % cells], g[j % cells][(i + 1) % cells]
        c, d = g[(j + 1) % cells][i % cells], g[(j + 1) % cells][(i + 1) % cells]
        return (a * (1 - sx) + b * sx) * (1 - sy) + (c * (1 - sx) + d * sx) * sy
    return f

n1, n2, n3 = periodic_noise(4, 1), periodic_noise(9, 2), periodic_noise(23, 3)
tex = lambda u, v: 0.55 * n1(u, v) + 0.3 * n2(u, v) + 0.15 * n3(u, v)

def xform(kind, qi, qj):
    r = random.Random(qi * 31 + qj * 7 + {"rot90": 1, "flip": 2, "offset": 3}.get(kind, 0))
    if kind == "rot90":
        k = r.randrange(4)
        return lambda u, v: [(u, v), (1 - v, u), (1 - u, 1 - v), (v, 1 - u)][k]
    if kind == "flip":
        fx, fy = r.randrange(2), r.randrange(2)
        return lambda u, v: (1 - u if fx else u, 1 - v if fy else v)
    if kind == "offset":
        ox, oy = r.random(), r.random()
        return lambda u, v: (u + ox, v + oy)
    return lambda u, v: (u, v)

def render(kind):
    img = [[0.0] * (4 * T) for _ in range(4 * T)]
    xf = {(i, j): xform(kind if kind != "two_scale" else "plain", i, j) for i in range(4) for j in range(4)}
    for y in range(4 * T):
        for x in range(4 * T):
            qi, qj = x // T, y // T
            u, v = (x % T + 0.5) / T, (y % T + 0.5) / T
            uu, vv = xf[(qi, qj)](u, v)
            val = tex(uu, vv)
            if kind == "two_scale":                # second layer at a non-integer scale, world-space
                wx, wy = (x + 0.5) / T, (y + 0.5) / T
                val = 0.5 * val + 0.5 * tex(wx / 2.37 + 0.31, wy / 2.37 + 0.77)
            img[y][x] = val
    return img

def corr_shift(img, s):
    a, b = [], []
    for y in range(len(img)):
        for x in range(len(img) - s):
            a.append(img[y][x]); b.append(img[y][x + s])
    ma, mb = sum(a) / len(a), sum(b) / len(b)
    num = sum((p - ma) * (q - mb) for p, q in zip(a, b))
    den = math.sqrt(sum((p - ma) ** 2 for p in a) * sum((q - mb) ** 2 for q in b))
    return num / den

def seams(img):
    inner, border = [], []
    N = len(img)
    for y in range(N):
        for x in range(N - 1):
            d = abs(img[y][x + 1] - img[y][x])
            (border if (x + 1) % T == 0 else inner).append(d)
    return (sum(border) / len(border)) / (sum(inner) / len(inner))

for kind in ("plain", "offset", "flip", "rot90", "two_scale"):
    img = render(kind)
    print("TILE %-9s | repeat (1-tile shift) %+.2f | half-tile shift %+.2f | seams x%.1f" %
          (kind, corr_shift(img, T), corr_shift(img, T // 2), seams(img)))

# audit object: the 4x4 ground, one quad per tile, UVs 0..1 per quad (tiling), 32 tris
bm = bmesh.new()
uvl = bm.loops.layers.uv.new("UVMap")
vs = {}
for j in range(5):
    for i in range(5):
        vs[(i, j)] = bm.verts.new((i * 1.12, j * 1.12, 0))
for j in range(4):
    for i in range(4):
        f = bm.faces.new((vs[(i, j)], vs[(i + 1, j)], vs[(i + 1, j + 1)], vs[(i, j + 1)]))
        for l, c in zip(f.loops, ((0, 0), (1, 0), (1, 1), (0, 1))):
            l[uvl].uv = c
me = bpy.data.meshes.new("Ground"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Ground", me)
bpy.context.scene.collection.objects.link(o)
