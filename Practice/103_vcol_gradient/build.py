# Practice 103: VERTEX-COLOUR GRADIENTS need edge loops. A 2 m pillar gets fake ground AO by vertex colour:
#   c(h) = 1 - 0.6 * exp(-h / 0.2)      (dark at the floor, fading out over ~0.6 m)
# The GPU interpolates colour LINEARLY between loops, so the drawn ramp is a polyline. Error is counted in 8-bit
# levels (1 level = 1/255; ~2-3 levels starts to show as banding/kinks on a smooth surface).
# Loop placements: uniform, and adaptive (spacing ~ 1/sqrt|c''|, from the linear-interpolation error h^2/8*|c''|).
import bpy, bmesh, math

BUDGET = {"Pillar_adaptive": 200}
HGT, K = 2.0, 0.2

def c(h):
    return 1 - 0.6 * math.exp(-h / K)

def c2(h):
    return 0.6 / (K * K) * math.exp(-h / K)

def err(hs):
    worst = 0
    for a, b in zip(hs, hs[1:]):
        for k in range(1, 20):
            h = a + (b - a) * k / 20
            lin = c(a) + (c(b) - c(a)) * k / 20
            worst = max(worst, abs(lin - c(h)))
    return worst * 255

def uniform(n):
    return [HGT * i / n for i in range(n + 1)]

def adaptive(n):
    # equidistribute sqrt|c''| (plus a small floor so the top still gets a loop)
    fs = 400
    w = [math.sqrt(c2(HGT * i / fs)) + 1e-3 for i in range(fs + 1)]
    cum = [0.0]
    for i in range(fs):
        cum.append(cum[-1] + (w[i] + w[i + 1]) / 2)
    hs, j = [0.0], 0
    for k in range(1, n):
        t = cum[-1] * k / n
        while cum[j + 1] < t:
            j += 1
        hs.append(HGT * (j + (t - cum[j]) / (cum[j + 1] - cum[j])) / fs)
    return hs + [HGT]

for n in (2, 4, 6, 8, 12, 16):
    print("VCOL %2d segments | uniform: worst %5.1f levels | adaptive: worst %5.1f levels" % (n, err(uniform(n)), err(adaptive(n))))
for target in (3, 1):
    nu = next(n for n in range(1, 400) if err(uniform(n)) <= target)
    na = next(n for n in range(1, 400) if err(adaptive(n)) <= target)
    print("VCOL for <= %d levels: uniform needs %d segments, adaptive %d (x%.1f fewer); 8-sided pillar tris %d vs %d"
          % (target, nu, na, nu / na, nu * 16 + 16, na * 16 + 16))

# audit object: 8-sided pillar, adaptive loops for <= 3 levels, vertex colours written, capped (poked) ends
na = next(n for n in range(1, 400) if err(adaptive(n)) <= 3)
hs = adaptive(na)
bm = bmesh.new()
col = bm.loops.layers.color.new("AO")
rings = [[bm.verts.new((0.25 * math.cos(2 * math.pi * j / 8), 0.25 * math.sin(2 * math.pi * j / 8), h)) for j in range(8)] for h in hs]
for a, b in zip(rings, rings[1:]):
    for j in range(8):
        bm.faces.new((a[j], a[(j + 1) % 8], b[(j + 1) % 8], b[j]))
caps = [bm.faces.new(rings[0][::-1]), bm.faces.new(rings[-1])]
bmesh.ops.poke(bm, faces=caps)
for f in bm.faces:
    for l in f.loops:
        v = c(max(l.vert.co.z, 0))
        l[col] = (v, v, v, 1.0)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Pillar_adaptive"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Pillar_adaptive", me)
bpy.context.scene.collection.objects.link(o)
print("VCOL adaptive loop heights (m):", " ".join("%.2f" % h for h in hs))
