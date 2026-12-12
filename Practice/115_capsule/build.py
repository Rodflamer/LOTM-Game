# Practice 115: A CAPSULE (pill, potion bottle end, rounded limb, bullet). Cylinder of n sides + two hemispheres of m rings.
# How many rings for n sides? Measured against the true capsule (r 0.5, cylinder length 1): the worst surface error
# (deepest point of the true shape not covered: sampled densely, nearest distance to the mesh), where it is (side or
# cap), tris, worst triangle angle (the pole fan).
import bpy, bmesh, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree

R, Lc = 0.5, 1.0
BUDGET = {"Capsule_16x4": 256}

def capsule(n, m):
    bm = bmesh.new()
    rings = []
    # ring list from bottom pole to top pole: bottom hemisphere rings, then top hemisphere rings
    for k in range(1, m + 1):                      # bottom cap: latitude from -90 (pole) to 0 (equator)
        a = -math.pi / 2 + math.pi / 2 * k / m
        rings.append((R * math.cos(a), -Lc / 2 + R * math.sin(a)))
    for k in range(0, m):                          # top cap: equator to just below the pole
        a = math.pi / 2 * k / m
        rings.append((R * math.cos(a), Lc / 2 + R * math.sin(a)))
    vs = [[bm.verts.new((r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n), z)) for i in range(n)] for r, z in rings]
    bot = bm.verts.new((0, 0, -Lc / 2 - R)); top = bm.verts.new((0, 0, Lc / 2 + R))
    for j in range(len(vs) - 1):
        for i in range(n):
            bm.faces.new((vs[j][i], vs[j][(i + 1) % n], vs[j + 1][(i + 1) % n], vs[j + 1][i]))
    for i in range(n):
        bm.faces.new((vs[0][(i + 1) % n], vs[0][i], bot))
        bm.faces.new((vs[-1][i], vs[-1][(i + 1) % n], top))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def true_pts(K=60):
    pts = []
    for a in range(K + 1):                          # caps
        lat = math.pi / 2 * a / K
        for b in range(4 * K):
            lon = 2 * math.pi * b / (4 * K)
            for sgn in (-1, 1):
                pts.append((Vector((R * math.cos(lat) * math.cos(lon), R * math.cos(lat) * math.sin(lon), sgn * (Lc / 2 + R * math.sin(lat)))), "cap"))
    for b in range(4 * K):                          # side (mid line)
        lon = 2 * math.pi * b / (4 * K)
        pts.append((Vector((R * math.cos(lon), R * math.sin(lon), 0)), "side"))
    return pts

PTS = true_pts()

def measure(bm):
    t = BVHTree.FromBMesh(bm)
    worst = {"cap": 0.0, "side": 0.0}
    for p, w in PTS:
        worst[w] = max(worst[w], t.find_nearest(p)[3])
    tb = bm.copy(); bmesh.ops.triangulate(tb, faces=tb.faces[:])
    mn = 180.0
    for f in tb.faces:
        c = [v.co for v in f.verts]
        for k in range(3):
            mn = min(mn, math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k])))
    tris = len(tb.faces); tb.free()
    return worst, tris, mn

for n in (8, 12, 16, 24):
    for m in (1, 2, 3, 4, 6, 8):
        if m > n // 2:
            continue
        bm = capsule(n, m)
        w, tris, mn = measure(bm)
        flag = "<- balanced" if abs(w["cap"] - w["side"]) <= 0.25 * max(w["cap"], w["side"]) else ""
        print("CAPS n%2d m%d tris %4d | error side %.4f cap %.4f (x r: %.3f / %.3f) | worst angle %5.1f %s" %
              (n, m, tris, w["side"], w["cap"], w["side"] / R, w["cap"] / R, mn, flag))
        bm.free()

bm = capsule(16, 4)
me = bpy.data.meshes.new("Capsule_16x4"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Capsule_16x4", me); bpy.context.scene.collection.objects.link(o)
