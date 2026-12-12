# Practice 124: A TAPERING BRANCH (tree limb, horn, tail, tentacle tip). Radius 0.2 -> 0.02 over length 2, 20 rings.
# Chord (silhouette) error of an n-sided ring = r(1 - cos(pi/n)): a thin tip needs far fewer sides than the base.
# (a) constant n = 12; (b) halving 12 -> 6 -> 3 where the error allows (2-to-1 reduction rows: 1 tri + 1 quad per
# upper segment); (c) constant 6. Measured: tris, worst ring error, worst error RELATIVE to r, poles, shading angle.
import bpy, bmesh, math

BUDGET = {"Branch_reduced": 400}
K, L = 20, 2.0
def rad(i): return 0.2 * (0.02 / 0.2) ** (i / (K - 1))          # exponential taper
def err(r, n): return r * (1 - math.cos(math.pi / n))

def build(plan):                                                 # plan(i, r) -> n for ring i
    bm = bmesh.new(); rings = []; ns = []
    for i in range(K):
        r = rad(i); n = plan(i, r); ns.append(n); z = L * i / (K - 1)
        rings.append([bm.verts.new((r * math.cos(2 * math.pi * j / n), r * math.sin(2 * math.pi * j / n), z)) for j in range(n)])
    tri_rows = 0
    for a, b in zip(rings, rings[1:]):
        na, nb = len(a), len(b)
        if na == nb:
            for j in range(na): bm.faces.new((a[j], a[(j + 1) % na], b[(j + 1) % nb], b[j]))
        else:                                                    # na == 2*nb
            tri_rows += 1
            for j in range(nb):
                bm.faces.new((a[2 * j], a[2 * j + 1], b[j]))
                bm.faces.new((a[2 * j + 1], a[(2 * j + 2) % na], b[(j + 1) % nb], b[j]))
    tip = bm.verts.new((0, 0, L + 0.02))
    for j in range(len(rings[-1])): bm.faces.new((rings[-1][j], rings[-1][(j + 1) % len(rings[-1])], tip))
    base = bm.verts.new((0, 0, 0))
    for j in range(len(rings[0])): bm.faces.new((rings[0][(j + 1) % len(rings[0])], rings[0][j], base))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    tb = bm.copy(); bmesh.ops.triangulate(tb, faces=tb.faces[:]); tris = len(tb.faces); tb.free()
    worst = max(err(rad(i), ns[i]) for i in range(K)); rel = max(err(rad(i), ns[i]) / rad(i) for i in range(K))
    poles = sum(1 for v in bm.verts if len(v.link_edges) not in (4,) and v not in (tip, base))
    return bm, tris, worst, rel, poles, ns

TOL = err(0.2, 12)                                               # the base's own error is the budget everywhere
def halving(i, r):
    n = 12
    while n > 3 and err(r, n // 2) <= TOL: n //= 2
    return n
plans = {"const12": lambda i, r: 12, "halving": halving, "const6": lambda i, r: 6}
for name, p in plans.items():
    bm, tris, worst, rel, poles, ns = build(p)
    print("TPR %-8s tris %4d | worst abs error %.4f (base budget %.4f) | worst error/r %.3f | odd-valence verts %d | sides %s" %
          (name, tris, worst, TOL, rel, poles, ns))
    if name != "halving": bm.free()
    else: keep = bm
me = bpy.data.meshes.new("Branch_reduced"); keep.to_mesh(me); keep.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Branch_reduced", me); bpy.context.scene.collection.objects.link(o)
