# Practice 78: HOW MANY TEXELS DOES A BAKED BEVEL NEED? A 45-degree chamfer baked into a normal map (41a, 57a) is a
# band of tilted normals w texels wide. Sampled bilinearly (and through mips at distance), it is low-pass filtered:
# a thin band loses its tilt, so the edge highlight fades. 1D cross-section: flat | chamfer (normal tilted 45 deg) | flat,
# chamfer centre at a random sub-texel offset (averaged over 16 offsets). Light at 45 deg so the chamfer is the bright
# band (N.L = 1 on the chamfer, 0.71 on the flat).
#   peak    = brightest reconstructed N.L above the flat, as a share of the true +0.29 (100% = full highlight)
#   width   = highlight width at half its own peak, in texels (true = w)
# then the mip level at which it falls under 50% peak, i.e. the distance where the edge stops reading.
import bpy, bmesh, math

BUDGET = {"Plate_lowpoly": 12}
L = (math.sin(math.radians(45)), math.cos(math.radians(45)))       # light in the cross-section plane (x, z)

def true_normal(x, c, w):
    return (math.sin(math.radians(45)), math.cos(math.radians(45))) if abs(x - c) <= w / 2 else (0.0, 1.0)

def bake(N, c, w, ss=16):
    tex = []
    for i in range(N):                 # box-filtered bake (Cycles averages samples over each texel)
        sx = sz = 0.0
        for k in range(ss):
            n = true_normal(i + (k + 0.5) / ss, c, w)
            sx += n[0]; sz += n[1]
        l = math.hypot(sx, sz)
        tex.append((sx / l, sz / l))
    return tex

def mip(tex):
    out = []
    for i in range(0, len(tex) - 1, 2):
        x = tex[i][0] + tex[i + 1][0]; z = tex[i][1] + tex[i + 1][1]
        l = math.hypot(x, z); out.append((x / l, z / l))
    return out

def sample(tex, u):                    # bilinear (1D linear) at texel coordinate u, then renormalise (like a shader)
    p = u - 0.5; i = math.floor(p); f = p - i
    a = tex[max(0, min(len(tex) - 1, i))]; b = tex[max(0, min(len(tex) - 1, i + 1))]
    x = a[0] * (1 - f) + b[0] * f; z = a[1] * (1 - f) + b[1] * f
    l = math.hypot(x, z); return (x / l, z / l)

def measure(tex, scale):
    flat = L[1]; true_rise = 1.0 - flat
    vals = []
    n = len(tex)
    for k in range(n * 8):
        u = (k + 0.5) / 8
        s = sample(tex, u)
        vals.append(s[0] * L[0] + s[1] * L[1] - flat)
    pk = max(vals)
    half = [v for v in vals if v >= pk / 2]
    return pk / true_rise, len(half) / 8 * scale

print("BEVEL chamfer w texels | peak at mip0 | width mip0 (true = w) | peak mip1 | mip2 | mip3 | first mip under 50%")
for w in (0.5, 1, 2, 3, 4, 8):
    pk0 = wd0 = 0.0; pks = [0.0, 0.0, 0.0]
    R = 16
    for r in range(R):
        c = 32 + r / R
        tex = bake(64, c, w)
        p, wd = measure(tex, 1); pk0 += p / R; wd0 += wd / R
        m = tex
        for lvl in range(3):
            m = mip(m)
            p2, _ = measure(m, 2 ** (lvl + 1)); pks[lvl] += p2 / R
    seq = [pk0] + pks
    first = next((i for i, v in enumerate(seq) if v < 0.5), None)
    print("BEVEL %4.1f | %3.0f%% | %4.1f | %3.0f%% | %3.0f%% | %3.0f%% | %s" %
          (w, 100 * pk0, wd0, 100 * pks[0], 100 * pks[1], 100 * pks[2], "mip%d" % first if first is not None else ">mip3"))

# audit object: the low-poly plate such a bevel is baked onto (a box, 12 tris)
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1.0)
bmesh.ops.scale(bm, vec=(0.6, 0.6, 0.05), verts=bm.verts)
me = bpy.data.meshes.new("Plate_lowpoly"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Plate_lowpoly", me)
bpy.context.scene.collection.objects.link(o)
