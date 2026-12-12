# Practice 93: 3D TEXT / LOGO LETTERS. A font is curves; converting to a mesh needs a curve resolution (segments per
# bezier span) and fills each letter face with one big ngon that triangulates into slivers. Word "SOG" (S and O are
# all curve, G has a corner), Blender's built-in font, extrude 0.05, size 1. Resolutions 1/2/3/4/6/12 vs a 24
# reference. Measured: tris, outline error (worst distance from reference outline verts to the mesh), face slivers
# (tris < 10 deg on the front/back caps), worst angle.
import bpy, bmesh, math
from mathutils.bvhtree import BVHTree

BUDGET = {"Text_res3": 1400}

def make(res, name, keep=False):
    cu = bpy.data.curves.new(name, "FONT"); cu.body = "SOG"; cu.extrude = 0.05; cu.resolution_u = res
    ob = bpy.data.objects.new(name, cu); bpy.context.scene.collection.objects.link(ob)
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    bpy.data.objects.remove(ob); bpy.data.curves.remove(cu)
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-6)
    bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
    bm.to_mesh(me)
    if keep:
        o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    return me, bm

ref_me, ref_bm = make(24, "ref")
ref_pts = [v.co.copy() for v in ref_bm.verts if abs(v.co.z) > 0.049]  # cap outline verts (front/back)
for res in (1, 2, 3, 4, 6, 12):
    me, bm = make(res, "Text_res%d" % res, keep=(res == 3))
    bvh = BVHTree.FromBMesh(bm)
    err = 0.0
    for p in ref_pts:
        loc, n, i, d = bvh.find_nearest(p)
        err = max(err, d)
    cap = [f for f in bm.faces if abs(f.normal.z) > 0.99]
    angs = []
    for f in cap:
        c = [v.co for v in f.verts]
        angs.append(min(math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k])) for k in range(3)))
    sl = sum(a < 10 for a in angs)
    print("TEXT res %2d | tris %5d (caps %4d, sides %4d) | outline error %.4f | cap slivers <10deg %4d (%4.1f%%) | worst angle %.2f" %
          (res, len(bm.faces), len(cap), len(bm.faces) - len(cap), err, sl, 100 * sl / max(1, len(cap)), min(angs)))
    bm.free()
