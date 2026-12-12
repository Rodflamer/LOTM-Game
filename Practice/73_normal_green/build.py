# Practice 73: NORMAL MAP GREEN CHANNEL (OpenGL +Y vs DirectX -Y). A tangent-space normal map stores the slope of a
# height field. OpenGL style (Blender, and what Roblox's SurfaceAppearance expects per its docs) stores +dh/dv as
# "up" in green; DirectX style (Substance's default export, Unreal) stores it flipped. Reading one as the other
# negates only the green channel. Measured on a rivet panel height field (8 domed rivets + 2 grooves), 128 x 128:
#   angle error      = angle between the correct normal and the misread one (mean / worst)
#   shading match    = correlation of N.L with the correct N.L, for light from the SIDE (+U) and from ABOVE (+V)
#   inverted pixels  = share of sloped pixels whose brightness moves the WRONG way relative to flat (bump reads as dent)
import bpy, bmesh, math, os

BUDGET = {"Panel": 2}
N = 128
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")
os.makedirs(OUT, exist_ok=True)

def height(u, v):
    h = 0.0
    for cx in (0.2, 0.4, 0.6, 0.8):
        for cy in (0.15, 0.85):
            r2 = ((u - cx) ** 2 + (v - cy) ** 2) / 0.05 ** 2
            if r2 < 1:
                h += 0.05 * math.sqrt(1 - r2)                              # domed rivet
    for gy in (0.4, 0.6):
        d = abs(v - gy) / 0.02
        if d < 1:
            h -= 0.01 * (1 + math.cos(math.pi * d)) / 2                     # rounded groove
    return h

H = [[height((i + 0.5) / N, (j + 0.5) / N) for i in range(N)] for j in range(N)]
def normal(i, j):
    du = (H[j][min(i + 1, N - 1)] - H[j][max(i - 1, 0)]) * N / 2
    dv = (H[min(j + 1, N - 1)][i] - H[max(j - 1, 0)][i]) * N / 2
    x, y, z = -du, -dv, 1.0
    l = math.sqrt(x * x + y * y + z * z)
    return (x / l, y / l, z / l)

GL = [[normal(i, j) for i in range(N)] for j in range(N)]
MIS = [[(n[0], -n[1], n[2]) for n in row] for row in GL]                 # DirectX map read as OpenGL

def corr(a, b):
    ma, mb = sum(a) / len(a), sum(b) / len(b)
    sa = math.sqrt(sum((x - ma) ** 2 for x in a)); sb = math.sqrt(sum((x - mb) ** 2 for x in b))
    return sum((x - ma) * (y - mb) for x, y in zip(a, b)) / max(sa * sb, 1e-12)

errs = []
for j in range(N):
    for i in range(N):
        g, m = GL[j][i], MIS[j][i]
        d = max(-1, min(1, sum(p * q for p, q in zip(g, m))))
        errs.append(math.degrees(math.acos(d)))
sloped = [e for e in errs if e > 0.5]
print("GREEN angle error: mean %.1f deg over sloped pixels (%.0f%% of map), worst %.1f deg" %
      (sum(sloped) / max(len(sloped), 1), 100 * len(sloped) / len(errs), max(errs)))
for name, L in (("side light +U", (0.7071, 0.0, 0.7071)), ("top light +V", (0.0, 0.7071, 0.7071)),
                ("diagonal +U+V", (0.5, 0.5, 0.7071))):
    flat = L[2]
    a = [sum(p * q for p, q in zip(GL[j][i], L)) for j in range(N) for i in range(N)]
    b = [sum(p * q for p, q in zip(MIS[j][i], L)) for j in range(N) for i in range(N)]
    s = [(x, y) for x, y in zip(a, b) if abs(x - flat) > 0.01]
    inv = sum(1 for x, y in s if (x - flat) * (y - flat) < 0)
    print("GREEN %-14s shading match %+.2f | inverted pixels %3.0f%% of lit-changed pixels" %
          (name, corr(a, b), 100 * inv / max(len(s), 1)))

# save both maps so the difference can be seen (row 0 of the image = v 0, Blender convention)
for tag, M in (("opengl", GL), ("directx", MIS)):
    img = bpy.data.images.new("nm_" + tag, N, N)
    px = []
    for j in range(N):
        for i in range(N):
            n = M[j][i]
            px += [n[0] * 0.5 + 0.5, n[1] * 0.5 + 0.5, n[2] * 0.5 + 0.5, 1.0]
    img.pixels = px
    img.filepath_raw = os.path.join(OUT, "normal_%s.png" % tag); img.file_format = "PNG"; img.save()

# audit object: the panel the map goes on (one quad, UV 0..1)
bm = bmesh.new()
vs = [bm.verts.new(c) for c in ((0, 0, 0), (1, 0, 0), (1, 1, 0), (0, 1, 0))]
f = bm.faces.new(vs)
uv = bm.loops.layers.uv.new("UVMap")
for l, c in zip(f.loops, ((0, 0), (1, 0), (1, 1), (0, 1))):
    l[uv].uv = c
me = bpy.data.meshes.new("Panel"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Panel", me)
bpy.context.scene.collection.objects.link(o)
