# Practice 82: UNIFORM GRID vs ADAPTIVE triangles for a heightfield (a mesh ground / cliff base). Terrain-like patch
# 8 x 8 m: a gentle hill, a sharp ridge and a flat area. At the SAME triangle count, compare
#   uniform grid (n x n quads)  vs  a dense 128 x 128 grid decimated (collapse) to that count
# Error = vertical distance between the mesh and the true surface, sampled on a 200 x 200 grid (RMS and worst, cm),
# plus slivers (< 5 deg) and worst tri angle.
import bpy, bmesh, math
from mathutils.bvhtree import BVHTree
from mathutils import Vector

BUDGET = {"Ground_adaptive": 520}
S = 8.0

def h(x, y):
    hill = 1.2 * math.exp(-((x - 2) ** 2 + (y - 2) ** 2) / 4.0)
    ridge = 0.8 * max(0.0, 1 - abs(x - 5.5 + 0.3 * math.sin(y)) / 0.4) * (0.5 + 0.5 * math.sin(y * 0.6))
    return hill + ridge

def grid(n):
    bm = bmesh.new()
    vs = [[bm.verts.new((S * i / n, S * j / n, h(S * i / n, S * j / n))) for i in range(n + 1)] for j in range(n + 1)]
    for j in range(n):
        for i in range(n):
            bm.faces.new((vs[j][i], vs[j][i + 1], vs[j + 1][i + 1], vs[j + 1][i]))
    return bm

def to_obj(bm, name):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    return o

def evaluate(o):
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    bm = bmesh.new(); bm.from_mesh(me); bpy.data.meshes.remove(me)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bvh = BVHTree.FromBMesh(bm)
    errs = []
    M = 200
    for j in range(M + 1):
        for i in range(M + 1):
            x, y = S * i / M * 0.999 + 0.004, S * j / M * 0.999 + 0.004
            hit = bvh.ray_cast(Vector((x, y, 10)), Vector((0, 0, -1)))
            if hit[0] is not None:
                errs.append(abs(hit[0].z - h(x, y)))
    sl, wa = 0, 180.0
    for f in bm.faces:
        c = [v.co for v in f.verts]
        a = min(math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k], 0)) for k in range(3))
        wa = min(wa, a); sl += a < 5
    t = len(bm.faces); bm.free()
    rms = math.sqrt(sum(e * e for e in errs) / len(errs))
    return t, 100 * rms, 100 * max(errs), sl, wa

keep = None
for n in (8, 12, 16):
    target = 2 * n * n
    u = to_obj(grid(n), "Ground_uniform_%d" % n)
    t1, r1, w1, s1, a1 = evaluate(u)
    d = to_obj(grid(128), "Ground_adaptive_%d" % n)
    m = d.modifiers.new("D", "DECIMATE"); m.decimate_type = "COLLAPSE"; m.ratio = target / (2 * 128 * 128)
    m.use_symmetry = False
    t2, r2, w2, s2, a2 = evaluate(d)
    print("TERRAIN %4d tris | uniform: RMS %5.1f cm worst %5.1f cm slivers %3d worst angle %4.1f | adaptive (%4d tris): RMS %5.1f cm worst %5.1f cm slivers %3d worst angle %4.1f"
          % (t1, r1, w1, s1, a1, t2, r2, w2, s2, a2))
    bpy.data.objects.remove(u)
    if n == 16:
        dg = bpy.context.evaluated_depsgraph_get()
        me = bpy.data.meshes.new_from_object(d.evaluated_get(dg))
        keep = me
    bpy.data.objects.remove(d)

bm = bmesh.new(); bm.from_mesh(keep); bpy.data.meshes.remove(keep)
bmesh.ops.triangulate(bm, faces=bm.faces[:])
to_obj(bm, "Ground_adaptive")
