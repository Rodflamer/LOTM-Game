# Practice 120: CLOSED SWEEP (a knot, a coiled rope ring, a halo, a bent ring). Parallel transport (119) has no twist,
# but on a non-planar closed path the carried normal does NOT come back to where it started (holonomy). Joining the
# last ring to the first then skews the seam quads. Fixes: (a) none, (b) spread the mismatch evenly along the length,
# (c) also re-index the seam ring to the nearest vertex. Measured: mismatch angle, worst quad skew, seam skew.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Trefoil": 1600}
n, K, R = 8, 100, 0.12

def trefoil(u):
    a = 2 * math.pi * u
    return Vector((math.sin(a) + 2 * math.sin(2 * a), math.cos(a) - 2 * math.cos(2 * a), -math.sin(3 * a))) * 0.3
def saddle(u):
    a = 2 * math.pi * u
    return Vector((math.cos(a), math.sin(a), 0.5 * math.cos(2 * a)))
def flat(u):
    a = 2 * math.pi * u
    return Vector((math.cos(a), math.sin(a), 0.0))

def build(fn, mode):
    P = [fn(i / K) for i in range(K)]
    T = [(P[(i + 1) % K] - P[i - 1]).normalized() for i in range(K)]
    N = [T[0].orthogonal().normalized()]
    for i in range(1, K + 1):
        q = T[(i - 1) % K].rotation_difference(T[i % K]); v = q @ N[-1]; v = (v - v.dot(T[i % K]) * T[i % K]).normalized(); N.append(v)
    closing = N[K]; start = N[0]
    mis = math.atan2(T[0].dot(start.cross(closing)), start.dot(closing))      # signed angle about T[0]
    shift = 0
    if mode != "none":
        from mathutils import Matrix
        for i in range(K):                                                    # rotate each ring back by its share
            N[i] = Matrix.Rotation(-mis * i / K, 3, T[i]) @ N[i]
    if mode == "reindex":                                                     # whole steps of 360/n absorbed by re-indexing
        steps = round(math.degrees(mis) / (360 / n)); rest = mis - math.radians(steps * 360 / n)
        N = [T[0].orthogonal().normalized()]
        for i in range(1, K):
            q = T[i - 1].rotation_difference(T[i]); v = q @ N[-1]; N.append((v - v.dot(T[i]) * T[i]).normalized())
        from mathutils import Matrix
        N = [Matrix.Rotation(-rest * i / K, 3, T[i]) @ N[i] for i in range(K)]; shift = steps
    bm = bmesh.new(); rings = []
    for i in range(K):
        b = T[i].cross(N[i])
        rings.append([bm.verts.new(P[i] + R * (math.cos(2 * math.pi * j / n) * N[i] + math.sin(2 * math.pi * j / n) * b)) for j in range(n)])
    for i in range(K):
        a, c = rings[i], rings[(i + 1) % K]; off = shift if i == K - 1 else 0
        for j in range(n):
            bm.faces.new((a[j], a[(j + 1) % n], c[(j + 1 + off) % n], c[(j + off) % n]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    worst = seam = 0.0
    for f in bm.faces:
        vs = [v.co for v in f.verts]
        s = max(abs(90 - math.degrees((vs[k - 1] - vs[k]).angle(vs[(k + 1) % 4] - vs[k]))) for k in range(4))
        worst = max(worst, s)
    for j in range(n):                                                       # seam quads: last ring -> first ring
        f = bm.faces[(K - 1) * n + j]; vs = [v.co for v in f.verts]
        seam = max(seam, max(abs(90 - math.degrees((vs[k - 1] - vs[k]).angle(vs[(k + 1) % 4] - vs[k]))) for k in range(4)))
    return bm, math.degrees(mis), worst, seam

for name, fn in (("flat", flat), ("saddle", saddle), ("trefoil", trefoil)):
    for mode in ("none", "spread", "reindex"):
        bm, mis, worst, seam = build(fn, mode)
        print("CLS %-7s %-7s | holonomy %7.1f deg | worst quad skew %5.1f | seam skew %5.1f" % (name, mode, mis, worst, seam))
        bm.free()

bm, *_ = build(trefoil, "reindex")
me = bpy.data.meshes.new("Trefoil"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Trefoil", me); bpy.context.scene.collection.objects.link(o)
