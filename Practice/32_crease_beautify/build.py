# Practice 32: CREASE-AWARE BEAUTIFY (follow-up to 31: beautify killed the slivers but raised the worst error 3.6% -> 5.8%
# because it flips edges across ridges). Here only edges whose two faces are nearly coplanar (dihedral angle below a
# limit) may flip. Swept limits; a sliver-targeted variant flips only edges of faces with an angle under 15 deg.
# (functions copied from 31)  Practice 31: CLEANING UP A DECIMATED MESH (follow-up to 30: Decimate held shape 2x better but left 6 deg slivers).
# Same lumpy rock high poly. Decimate (collapse) to 432 tris, then try cleanups that keep the vertex positions:
#   beautify  - bmesh beautify_fill: flip edges to maximise the smallest angles (Delaunay-like), same verts
#   quads     - join triangle pairs into quads (tris_convert_to_quads), same verts
#   both      - beautify, then join
#   symmetric - Decimate with symmetry off but "triangulate" off + planar... (baseline repeated for noise)
# Measured: shape error high->low (mean/max %), min angle, share of tris under 15 deg, quad share.
import bpy, bmesh, math
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree

BUDGET = {"Rock": 800}
SIZE = 2.6

def high():
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=6, radius=1.0)
    for v in bm.verts:
        n = v.co.normalized()
        d = 0.18 * noise.fractal(n * 1.3, 0.5, 2.0, 4) + 0.05 * noise.noise(n * 6)
        v.co = n * (1 + d) * Vector((1.3, 1.0, 0.75))
    return bm
H = high(); HV = [v.co.copy() for v in H.verts]

def angles(bm):
    bmt = bm.copy(); bmesh.ops.triangulate(bmt, faces=bmt.faces[:]); mins = []
    for f in bmt.faces:
        a, b, c = [v.co for v in f.verts]; m = 180
        for p, q, r in ((a, b, c), (b, c, a), (c, a, b)):
            u, w = q - p, r - p
            if u.length > 1e-9 and w.length > 1e-9: m = min(m, math.degrees(u.angle(w)))
        mins.append(m)
    bmt.free(); return min(mins), 100 * sum(1 for m in mins if m < 15) / len(mins)

def err(bm):
    T = BVHTree.FromBMesh(bm); b = [T.find_nearest(p)[3] for p in HV[::4]]
    return 100 * sum(b) / len(b) / SIZE, 100 * max(b) / SIZE

def decimated():
    me = bpy.data.meshes.new("tmp"); H.to_mesh(me); ob = bpy.data.objects.new("tmp", me)
    bpy.context.scene.collection.objects.link(ob)
    m = ob.modifiers.new("d", "DECIMATE"); m.ratio = 432 / len(H.faces)
    bm = bmesh.new(); bm.from_object(ob, bpy.context.evaluated_depsgraph_get())
    bpy.data.objects.remove(ob); bpy.data.meshes.remove(me)
    bmesh.ops.triangulate(bm, faces=bm.faces[:]); return bm

def beautify(bm):
    bmesh.ops.beautify_fill(bm, faces=bm.faces[:], edges=bm.edges[:]); return bm
def quads(bm):
    bmesh.ops.join_triangles(bm, faces=bm.faces[:], angle_face_threshold=math.radians(40), angle_shape_threshold=math.radians(40)); return bm


def dihedral(e):
    if len(e.link_faces) != 2: return 180
    return math.degrees(e.link_faces[0].normal.angle(e.link_faces[1].normal))

def limited(lim, slivers_only=False):
    def op(bm):
        bm.normal_update()
        bad = set()
        if slivers_only:
            for f in bm.faces:
                a, b, c = [v.co for v in f.verts]
                m = min(math.degrees((q - p).angle(r - p)) for p, q, r in ((a, b, c), (b, c, a), (c, a, b)))
                if m < 15: bad.add(f)
        es = [e for e in bm.edges if dihedral(e) < lim and (not slivers_only or any(f in bad for f in e.link_faces))]
        fs = list({f for e in es for f in e.link_faces})
        bmesh.ops.beautify_fill(bm, faces=fs, edges=es)
        return bm
    return op

rows, keep = [], None
for name, ops in (("none", []), ("beautify all", [beautify]), ("flat < 5 deg", [limited(5)]), ("flat < 10 deg", [limited(10)]),
                  ("flat < 20 deg", [limited(20)]), ("slivers, < 20 deg", [limited(20, True)]), ("slivers, any", [limited(180, True)])):
    bm = decimated()
    for op in ops: bm = op(bm)
    e = err(bm); mn, sl = angles(bm)
    ds = sorted(dihedral(x) for x in bm.edges); rows.append("CREASE dihedral min %.1f median %.1f | " % (ds[0], ds[len(ds) // 2]) + " %-18s | error mean %.2f%% max %.2f%% | min angle %.1f | tris under 15 deg %.1f%%" % (name, e[0], e[1], mn, sl))
    if name == "slivers, any": keep = bm
    else: bm.free()
for r in rows: print(r)
bmesh.ops.join_triangles(keep, faces=keep.faces[:], angle_face_threshold=math.radians(40), angle_shape_threshold=math.radians(40))
me = bpy.data.meshes.new("Rock"); keep.to_mesh(me); keep.free()
o = bpy.data.objects.new("Rock", me); bpy.context.scene.collection.objects.link(o)
for p in me.polygons: p.use_smooth = True
