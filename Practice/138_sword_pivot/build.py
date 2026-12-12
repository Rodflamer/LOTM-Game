# Practice 138: WHERE IS THE SWORD'S ORIGIN? 137's greatsword, joined into one mesh. A held weapon wants its origin at
# the grip (between the hands), but a mesh's bounding-box centre sits far up the blade. Measure the offset, and the
# balance point (volume centroid, all pieces same density) that a "feels heavy" swing pivots near.
import bpy, bmesh, os
from mathutils import Vector
exec(open(os.path.join(os.path.dirname(__file__), "..", "137_greatsword", "build.py")).read())
BUDGET = {"GS_Merged": 200}

parts = [o for o in bpy.data.objects if o.name.startswith("GS_")]
def volume_centroid(o):
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.triangulate(bm, faces=bm.faces)
    V, C = 0.0, Vector()
    for f in bm.faces:
        a, b, c = (v.co for v in f.verts); v = a.dot(b.cross(c)) / 6.0
        V += v; C += v * (a + b + c) / 4.0
    bm.free(); return V, C / V
tot, cen = 0.0, Vector()
for o in parts:
    v, c = volume_centroid(o); tot += v; cen += v * c
    print("PIV %-9s volume %.4f centroid z %.3f" % (o.name, v, c.z))
cen /= tot
lo = min(min(v.co.z for v in o.data.vertices) for o in parts); hi = max(max(v.co.z for v in o.data.vertices) for o in parts)
bbox_c = (lo + hi) / 2
print("PIV grip centre z 0.000 | bbox centre z %.3f | balance point z %.3f | length %.3f" % (bbox_c, cen.z, hi - lo))
print("PIV grip->bbox offset %.3f (%.0f%% of length), grip->balance %.3f" % (bbox_c, 100 * bbox_c / (hi - lo), cen.z))

# join into one mesh, origin left at the grip centre (0,0,0)
bpy.ops.object.select_all(action="DESELECT")
for o in parts: o.select_set(True)
bpy.context.view_layer.objects.active = parts[-1]
bpy.ops.object.join(); m = bpy.context.view_layer.objects.active; m.name = m.data.name = "GS_Merged"
