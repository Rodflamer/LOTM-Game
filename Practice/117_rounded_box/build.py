# Practice 117: ROUNDED BOX (crate, phone, button, pillow block). Box 1x1x1, all edges bevelled radius 0.1 with s segments.
# Measured vs the true rounded box (signed distance field): worst gap (face centres + edge mids), tris, poles at the
# corners, and whether the bevel's corner patch has n-gons. Prediction: error = r(1 - cos(pi/(4s))).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"RoundBox_s3": 400}
H, RAD = 0.5, 0.1

def sdf(p):
    q = Vector((abs(p.x), abs(p.y), abs(p.z))) - Vector((H - RAD,) * 3)
    out = Vector((max(q.x, 0), max(q.y, 0), max(q.z, 0)))
    return out.length + min(max(q.x, q.y, q.z), 0) - RAD

def rbox(s, profile=0.5):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2 * H)
    bmesh.ops.bevel(bm, geom=bm.edges[:] + bm.verts[:], offset=RAD, segments=s, profile=profile, affect='EDGES', clamp_overlap=False)
    return bm

def measure(bm):
    worst = 0.0
    for f in bm.faces:
        worst = max(worst, abs(sdf(f.calc_center_median())))
    for e in bm.edges:
        worst = max(worst, abs(sdf((e.verts[0].co + e.verts[1].co) / 2)))
    vtx = max(abs(sdf(v.co)) for v in bm.verts)
    tb = bm.copy(); bmesh.ops.triangulate(tb, faces=tb.faces[:]); tris = len(tb.faces); tb.free()
    ngons = sum(1 for f in bm.faces if len(f.verts) > 4 and abs(f.normal.x) < 0.99 and abs(f.normal.y) < 0.99 and abs(f.normal.z) < 0.99)
    poles = {}
    for v in bm.verts:
        n = len(v.link_edges)
        if n != 4: poles[n] = poles.get(n, 0) + 1
    return worst, vtx, tris, ngons, poles

for s in (1, 2, 3, 4, 6, 8):
    bm = rbox(s); w, vtx, tris, ng, poles = measure(bm)
    pred = RAD * (1 - math.cos(math.pi / (4 * s)))
    print("RBX s%d tris %4d | worst gap %.4f (x r %.3f) predicted %.4f | vert err %.5f | corner ngons %d | poles %s" % (s, tris, w, w / RAD, pred, vtx, ng, poles))
    bm.free()

bm = rbox(3)
me = bpy.data.meshes.new("RoundBox_s3"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("RoundBox_s3", me); bpy.context.scene.collection.objects.link(o)
