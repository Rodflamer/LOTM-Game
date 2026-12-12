# Practice 20: the wall kit's corner as ONE closed shell (19's welded corner kept 13 non-manifold edges).
# Method: a PRISM. The L-shaped plan outline (8 points, with the two extra points on the inner faces so the caps split
# into 3 quads) is extruded through the kit's seam rows ZS. Sides = one quad per outline edge per row band; caps =
# 3 quads (corner square + two arms). Every edge then has exactly two faces by construction, and each arm's end is a
# standard seam (verts at the four seam rows on both faces).
import bpy, bmesh, math
from mathutils import Vector

G = 1.12
H = 2 * G
T = 0.25 * G
ZS = (0, 0.55 * G, 1.4 * G, H)
BUDGET = {"Corner": 80}

m = bpy.data.materials.new("Stone")
m.use_nodes = True
m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.55, 0.52, 0.47, 1)

h = T / 2
# plan outline, counter-clockwise seen from above
P = [(-h, -h), (h, -h), (G, -h), (G, h), (h, h), (h, G), (-h, G), (-h, h)]
bm = bmesh.new()
rows = [[bm.verts.new((x, y, z)) for x, y in P] for z in ZS]
n = len(P)
for j in range(len(ZS) - 1):
    a, b = rows[j], rows[j + 1]
    for i in range(n):
        bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
for r, up in ((rows[0], False), (rows[-1], True)):
    for q in ((0, 1, 4, 7), (1, 2, 3, 4), (7, 4, 5, 6)):     # corner square, x arm, y arm
        f = [r[i] for i in q]
        bm.faces.new(f if up else f[::-1])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Corner")
bm.to_mesh(me)
bm.free()
o = bpy.data.objects.new("Corner", me)
o.data.materials.append(m)
bpy.context.scene.collection.objects.link(o)

# seam check against the kit standard: each arm end must carry (thickness offsets +-h) x (all 4 seam rows)
std = sorted((round(s, 5), round(z, 5)) for s in (h, h) for z in ZS)  # |offset| = h on both faces
def end_profile(axis, at):
    other = 1 - axis
    return sorted((round(abs(v.co[other]), 5), round(v.co.z, 5)) for v in o.data.vertices if abs(v.co[axis] - at) < 1e-6)
print("CORNER x-end matches seam standard: %s | y-end: %s | verts per end %d" % (end_profile(0, G) == std, end_profile(1, G) == std, len(end_profile(0, G))))
