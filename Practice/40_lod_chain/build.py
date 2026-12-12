# Practice 40: LOD CHAIN by screen error. A tree stump (tapered trunk, 3 root flares, cut top) at full detail is
# collapse-decimated to several ratios. For each LOD: tris, and the two-way max surface deviation (Hausdorff, via
# BVH nearest) converted to SCREEN PIXELS at a viewing distance (px/stud ~ 780 / distance, from 34a's 52 px/stud
# at 15 studs). Rule tested: an LOD is safe at a distance once its error is under 1 px there.
import bpy, bmesh, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree

BUDGET = {"Stump": 2000}

def stump():
    bm = bmesh.new()
    SEG, RINGS, H = 32, 12, 0.9
    rings = []
    for i in range(RINGS + 1):
        z = H * i / RINGS
        ring = []
        for j in range(SEG):
            a = 2 * math.pi * j / SEG
            r = 0.32 - 0.06 * (z / H)
            flare = sum(max(0.0, math.cos(a - k * 2.1)) ** 6 for k in range(3)) * 0.22 * math.exp(-z * 9)
            bark = 0.012 * math.sin(a * 11 + z * 7)
            rr = r + flare + bark
            ring.append(bm.verts.new((rr * math.cos(a), rr * math.sin(a), z)))
        rings.append(ring)
    for i in range(RINGS):
        for j in range(SEG):
            bm.faces.new((rings[i][j], rings[i][(j + 1) % SEG], rings[i + 1][(j + 1) % SEG], rings[i + 1][j]))
    bm.faces.new(rings[-1])
    bot = bm.faces.new(rings[0][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    me = bpy.data.meshes.new("Stump"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("Stump", me); bpy.context.scene.collection.objects.link(o)
    return o

def tree_of(o):
    bm = bmesh.new(); bm.from_object(o, bpy.context.evaluated_depsgraph_get()); bm.transform(o.matrix_world)
    pts = [v.co.copy() for v in bm.verts]
    # also sample face centres so the deviation isn't only measured at vertices
    pts += [f.calc_center_median() for f in bm.faces]
    t = BVHTree.FromBMesh(bm); tris = sum(len(f.verts) - 2 for f in bm.faces); bm.free()
    return t, pts, tris

src = stump()
T0, P0, tri0 = tree_of(src)
print("LOD full: %d tris" % tri0)
best = {}
for ratio in (0.5, 0.3, 0.2, 0.12, 0.07):
    o = stump(); d = o.modifiers.new("D", "DECIMATE"); d.ratio = ratio
    T, P, tris = tree_of(o)
    dev = max(max(T.find_nearest(p)[3] for p in P0), max(T0.find_nearest(p)[3] for p in P))   # metres
    dev_st = dev / 0.28
    px = {dist: dev_st * 780 / dist for dist in (10, 25, 50, 100)}
    safe = min((d for d in (10, 25, 50, 100) if px[d] < 1.0), default=None)
    print("LOD ratio %.2f: %d tris | max deviation %.4f m (%.3f studs) | px at 10/25/50/100 st: %s | safe from %s studs" % (
        ratio, tris, dev, dev_st, " ".join("%.1f" % px[k] for k in (10, 25, 50, 100)), safe))
    bpy.data.objects.remove(o)
