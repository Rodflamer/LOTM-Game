# Practice 129: DETECTING PARTS THAT GO THROUGH EACH OTHER (A120: an 8-corner test read 0 where boxes crossed 0.4 deep).
# Two bars crossing in a plus: no vertex of either is inside the other, yet they intersect. Compare three audits:
# vertex-inside, BVH face overlap, and a sampled volume. Then build the merged plus (one closed mesh) as the audit object.
import bpy, bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree

BUDGET = {"Plus_merged": 60}

def box(sx, sy, sz):
    bm = bmesh.new(); r = bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=r["verts"]); return bm

def inside_box(p, h):
    return abs(p.x) < h.x and abs(p.y) < h.y and abs(p.z) < h.z

cases = [("plus (crossing bars)", (2.0, 0.4, 0.4), (0.4, 2.0, 0.4)),
         ("T (bar ends in bar)", (2.0, 0.4, 0.4), (0.4, 1.0, 0.4)),
         ("thin pin through block", (0.1, 0.1, 3.0), (1.0, 1.0, 1.0))]
for name, a, b in cases:
    A, B = box(*a), box(*b)
    if name.startswith("T"):
        bmesh.ops.translate(B, vec=(0, 0.5, 0), verts=B.verts)
    ha, hb = Vector(a) / 2, Vector(b) / 2
    offB = Vector((0, 0.5, 0)) if name.startswith("T") else Vector()
    vin = sum(inside_box(v.co - offB, hb) for v in A.verts) + sum(inside_box(v.co, ha) for v in B.verts)
    pairs = len(BVHTree.FromBMesh(A).overlap(BVHTree.FromBMesh(B)))
    # sampled shared volume: 20^3 grid over A's box, count points also inside B
    n, hit = 20, 0
    for i in range(n):
        for j in range(n):
            for k in range(n):
                p = Vector(((i + .5) / n - .5) * a[0], ((j + .5) / n - .5) * a[1], ((k + .5) / n - .5) * a[2]) if False else \
                    Vector((((i + .5) / n - .5) * a[0], ((j + .5) / n - .5) * a[1], ((k + .5) / n - .5) * a[2]))
                hit += inside_box(p - offB, hb)
    vol = hit / n ** 3 * a[0] * a[1] * a[2]
    print("OVL  %-24s | verts inside %d | BVH face pairs %d | shared volume %.3f" % (name, vin, pairs, vol))
    A.free(); B.free()

# audit object: the plus as ONE closed mesh (3x3 grid minus corners, extruded): no hidden faces, no overlap
bm = bmesh.new()
bmesh.ops.create_grid(bm, x_segments=3, y_segments=3, size=1.0)   # 3x3 cells, 2 units across
for f in [f for f in bm.faces if abs(f.calc_center_median().x) > .3 and abs(f.calc_center_median().y) > .3]:
    bm.faces.remove(f)
for v in [v for v in bm.verts if not v.link_faces]:
    bm.verts.remove(v)
bmesh.ops.scale(bm, vec=(1.0, 1.0, 1.0), verts=bm.verts)
ext = bmesh.ops.extrude_face_region(bm, geom=list(bm.faces))
bmesh.ops.translate(bm, vec=(0, 0, 0.4), verts=[e for e in ext["geom"] if isinstance(e, bmesh.types.BMVert)])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Plus_merged"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Plus_merged", me); bpy.context.scene.collection.objects.link(o)
print("OVL  merged plus faces %d (two crossing boxes: 12 quads, 24 tris, 0.064 of hidden volume)" % len(me.polygons))
