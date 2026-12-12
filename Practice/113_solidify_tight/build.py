# Practice 113: 112a's open question. Solidify a TIGHT 90 deg bend (inner radius 0.08) with thickness up to 2.5x the
# radius, offset toward the bend's axis (concave side) vs away from it. Measured: shell crossings (BVH overlap between
# the two sides), flipped faces on the offset side (normal turned the wrong way = the shell folded through itself),
# and real min/max thickness.
import bpy, bmesh, math, os
from mathutils import Vector
from mathutils.bvhtree import BVHTree
src = open(os.path.join(os.path.dirname(__file__), "..", "112_solidify", "build.py")).read()
exec(src.split("for shape, (nu, nv, _) in shapes.items():")[0])   # grid, shapes, solid(), thickness()
BUDGET = {"Bend_outward": 260}

def flipped(bm):
    # radial direction from the bend axis (z) at each face; a healthy face on either side points +/-radial consistently
    pos = neg = 0
    for f in bm.faces:
        c = f.calc_center_median()
        r = Vector((c.x, c.y, 0))
        if r.length < 1e-6:
            continue
        d = f.normal.dot(r.normalized())
        if abs(d) < 0.5:
            continue          # rim/side faces
        # a shell face is "flipped" if it points inward but lies outside the original radius, or outward but inside it
        if (d > 0) != (r.length > 0.08 - 1e-6):
            neg += 1
        else:
            pos += 1
    return neg

g = grid(*shapes["bend"][:2], shapes["bend"][2])
n0 = g.faces[0].normal; c0 = g.faces[0].calc_center_median()
print("TIGHT original normals point %s" % ("OUT (away from axis)" if n0.dot(Vector((c0.x, c0.y, 0))) > 0 else "IN (toward axis)"))
g.free()
for t in (0.05, 0.08, 0.12, 0.2):
    T = t
    for mode, even, off in (("EXTRUDE", True, -1), ("EXTRUDE", True, 1), ("NON_MANIFOLD", False, -1)):
        bm, _ = solid("bend", mode, even, off)
        try:
            mn, mx, over, na, nb = thickness(bm, "bend")
            th = "thick %.2f-%.2f | crossings %3d" % (mn, mx, over)
        except Exception as ex:
            th = "thick n/a (%s)" % type(ex).__name__
        lab = ("Simple even" if mode == "EXTRUDE" else "Complex") + (" offset -1" if off < 0 else " offset +1")
        vol = bm.calc_volume(signed=True)
        ri, ro = (0.08 - t, 0.08) if off < 0 else (0.08, 0.08 + t)
        want = math.pi / 4 * (ro * ro - ri * ri) * 0.4 if ri >= 0 else math.pi / 4 * (ro * ro + ri * ri) * 0.4
        # where do the offset verts sit: min distance from the bend axis, signed by which side of the axis (x+y > 0)
        side = [v for v in bm.verts if abs(Vector((v.co.x, v.co.y)).length - 0.08) > 1e-5]
        crossed = sum(1 for v in side if v.co.x + v.co.y < 0)
        print("TIGHT T/R %.2f %-22s tris %3d | %s | volume %.5f (ideal %.5f, %+.0f%%) | verts past the axis %d" % (t / 0.08, lab, sum(len(f.verts) - 2 for f in bm.faces), th, vol, want, 100 * (vol / want - 1), crossed))
        bm.free()

T = 0.12
bm, o = solid("bend", "EXTRUDE", True, 1, keep=True)
bpy.context.view_layer.objects.active = o; o.select_set(True)
bpy.ops.object.modifier_apply(modifier="S")
o.name = "Bend_outward"; o.data.name = "Bend_outward"
bm.free()
