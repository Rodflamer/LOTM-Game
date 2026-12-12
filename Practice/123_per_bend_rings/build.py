# Practice 123: the per-bend ring rule derived in 122, built and measured. Same pipe as 122. Each bend of radius r and
# angle T gets m = ceil(T / (2*acos(1 - tol/r))) equal steps; straights only their end rings. Compared with 122's best
# single-angle adaptive placement. Sag measured on a dense sample of the true path against the ring polyline.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Pipe_perbend": 400}
SEG = [("line", 1.0), ("arc", 0.15, 90), ("line", 0.8), ("arc", 0.3, 180), ("line", 0.6)]
SINGLE = {0.010: 15, 0.004: 19, 0.002: 25}        # 122's measured single-angle results (rings)

def walk(tol):
    p, a = Vector((0, 0, 0)), 0.0; rings = [(p.copy(), a)]; dense = [p.copy()]; arcs = []
    for s in SEG:
        if s[0] == "line":
            q = p + s[1] * Vector((math.cos(a), math.sin(a), 0))
            for k in range(1, 201): dense.append(p + (q - p) * k / 200)
            p = q; rings.append((p.copy(), a))
        else:
            r, T = s[1], math.radians(s[2]); m = math.ceil(T / (2 * math.acos(1 - tol / r)))
            c = p + r * Vector((-math.sin(a), math.cos(a), 0))
            def at(t): return c + r * Vector((math.sin(a + t), -math.cos(a + t), 0))
            for k in range(1, 401): dense.append(at(T * k / 400))
            for k in range(1, m + 1): rings.append((at(T * k / m), a + T * k / m))
            arcs.append((r, s[2], m, r * (1 - math.cos(T / m / 2))))
            p = at(T); a += T
    return rings, dense, arcs

def sag(rings, dense):
    poly = [q for q, _ in rings]; w = 0.0
    for d in dense:
        best = 1e9
        for A, B in zip(poly, poly[1:]):
            v = B - A; t = max(0, min(1, (d - A).dot(v) / v.length_squared)); best = min(best, (d - (A + t * v)).length)
        w = max(w, best)
    return w

for tol in (0.010, 0.004, 0.002):
    rings, dense, arcs = walk(tol)
    print("PBR tol %.3f | per-bend: %2d rings (122 single-angle: %d) | measured sag %.4f | bends %s" %
          (tol, len(rings), SINGLE[tol], sag(rings, dense), "; ".join("r%.2f %d deg -> %d steps sag %.4f" % b for b in arcs)))

rings, dense, arcs = walk(0.004)
bm = bmesh.new(); vr = []
for q, a in rings:
    t = Vector((math.cos(a), math.sin(a), 0)); n = Vector((0, 0, 1)); b = t.cross(n)
    vr.append([bm.verts.new(q + 0.05 * (math.cos(2 * math.pi * j / 8) * n + math.sin(2 * math.pi * j / 8) * b)) for j in range(8)])
for A, C in zip(vr, vr[1:]):
    for j in range(8): bm.faces.new((A[j], A[(j + 1) % 8], C[(j + 1) % 8], C[j]))
for ring, (q, _) in ((vr[0], rings[0]), (vr[-1], rings[-1])):
    cv = bm.verts.new(q)
    for j in range(8): bm.faces.new((ring[j], ring[(j + 1) % 8], cv))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Pipe_perbend"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Pipe_perbend", me); bpy.context.scene.collection.objects.link(o)
