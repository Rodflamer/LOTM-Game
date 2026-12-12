# Practice 79: MERGE BY DISTANCE threshold. A kitbashed/imported mesh has split seams (duplicate verts a tiny distance
# apart) AND small real details. One threshold has to close the seams without eating the details.
# Test part: 3 bars, each made of 2 halves whose shared edge loop is duplicated with a gap g (0.05 / 0.5 / 2 mm), plus
# 3 boxes with a 1-segment bevel of width b (1 / 3 / 8 mm). Merge at several thresholds, measured:
#   seams closed (of 3), open (boundary) edges left, bevels destroyed (faces gone or collapsed), worst shape change.
import bpy, bmesh, math
from mathutils.bvhtree import BVHTree

BUDGET = {"Kitbash_merged": 200}
GAPS = (0.00005, 0.0005, 0.002)
BEVELS = (0.001, 0.003, 0.008)

def bar(bm, x0, gap):
    # two 0.2 x 0.1 x 0.1 halves along x; the second half's start loop is offset by `gap` (not shared)
    def box(xa, xb):
        vs = [bm.verts.new((x, y, z)) for x in (xa, xb) for y in (0, 0.1) for z in (0, 0.1)]
        idx = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
        return [bm.faces.new([vs[i] for i in f]) for f in idx]
    fa = box(x0, x0 + 0.2)
    fb = box(x0 + 0.2 + gap, x0 + 0.4)
    # remove the two inner caps so the halves form one tube with a split seam
    for f in fa + fb:
        xs = [v.co.x for v in f.verts]
        if max(xs) - min(xs) < 1e-9 and abs(xs[0] - (x0 + 0.2)) < 0.01:
            bm.faces.remove(f)

def bevel_box(bm, x0, b):
    tmp = bmesh.new()
    bmesh.ops.create_cube(tmp, size=0.1)
    bmesh.ops.translate(tmp, vec=(x0, 0.5, 0.05), verts=tmp.verts)
    bmesh.ops.bevel(tmp, geom=list(tmp.edges), offset=b, segments=1, affect="EDGES", profile=0.5)
    me = bpy.data.meshes.new("t"); tmp.to_mesh(me); tmp.free()
    bm.from_mesh(me); bpy.data.meshes.remove(me)

def build():
    bm = bmesh.new()
    for i, g in enumerate(GAPS):
        bar(bm, i * 0.6, g)
    for i, b in enumerate(BEVELS):
        bevel_box(bm, i * 0.6 + 0.1, b)
    bm.normal_update()
    return bm

ref = build()
ref_bvh = BVHTree.FromBMesh(ref)
for f in ref.faces:
    f.normal_update()
n_bevel_faces = [sum(1 for f in ref.faces if f.calc_center_median().y > 0.3 and abs(f.calc_center_median().x - (i * 0.6 + 0.1)) < 0.2) for i in range(3)]

def report(th, boundary_only=False):
    bm = ref.copy()
    vs = [v for v in bm.verts if v.is_boundary] if boundary_only else bm.verts[:]
    bmesh.ops.remove_doubles(bm, verts=vs, dist=th)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-7, edges=bm.edges[:])
    bm.normal_update()
    open_e = sum(1 for e in bm.edges if e.is_boundary)
    closed = 0
    for i, g in enumerate(GAPS):
        x = i * 0.6 + 0.2
        seam_open = any(e.is_boundary and all(abs(v.co.x - x) < 0.003 for v in e.verts) for e in bm.edges)
        closed += not seam_open
    lost = []
    for i in range(3):
        n = sum(1 for f in bm.faces if f.calc_center_median().y > 0.3 and abs(f.calc_center_median().x - (i * 0.6 + 0.1)) < 0.2 and f.calc_area() > 1e-9)
        lost.append(n_bevel_faces[i] - n)
    dev = 0.0
    for v in ref.verts:
        bvh = BVHTree.FromBMesh(bm) if not hasattr(report, "_b") else None
        break
    bvh = BVHTree.FromBMesh(bm)
    for v in ref.verts:
        loc, n, idx, d = bvh.find_nearest(v.co)
        dev = max(dev, d)
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    bm.free()
    return closed, open_e, lost, dev, tris

print("MERGE bevel faces before: %s" % n_bevel_faces)
for th in (0.00001, 0.0001, 0.001, 0.003, 0.01):
    closed, open_e, lost, dev, tris = report(th)
    print("MERGE dist %6.2f mm | seams closed %d/3 | open edges %2d | bevel faces lost (1/3/8 mm) %s | worst move %.2f mm | tris %d"
          % (th * 1000, closed, open_e, lost, dev * 1000, tris))

for th in (0.003, 0.01):
    closed, open_e, lost, dev, tris = report(th, True)
    print("MERGE boundary-only %5.2f mm | seams closed %d/3 | open edges %2d | bevel faces lost (1/3/8 mm) %s | worst move %.2f mm | tris %d"
          % (th * 1000, closed, open_e, lost, dev * 1000, tris))

# audit object: the kit merged at the recommended threshold
bm = ref.copy()
bmesh.ops.remove_doubles(bm, verts=[v for v in bm.verts if v.is_boundary], dist=0.003)   # boundary-only merge
bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
me = bpy.data.meshes.new("Kitbash_merged"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Kitbash_merged", me)
bpy.context.scene.collection.objects.link(o)
