# Practice 130: A BLOCKY ARM THAT CAN TWIST (A121: twisting a 0.72x0.88 upper arm 60 deg swings its corner ~0.2 past
# its untwisted inner face). Cross-section study: reach toward the body (-x) of the section rotated by twist theta,
# minus the untwisted half-width 0.36, for a plain box, chamfered long edges (c), and an n-gon fitted inside the box.
import bpy, bmesh, math

W, D = 0.723, 0.878
BUDGET = {"Arm_chamfer": 60}

def sweep(pts, th):
    t = math.radians(th)
    return max(-(x * math.cos(t) - z * math.sin(t)) for x, z in pts) - W / 2

def chamfer(c):
    hx, hz = W / 2, D / 2
    return [(hx - c, hz), (hx, hz - c), (hx, -hz + c), (hx - c, -hz), (-hx + c, -hz), (-hx, -hz + c), (-hx, hz - c), (-hx + c, hz)]

def ngon(n):  # ellipse-ish n-gon inscribed in the box
    return [(W / 2 * math.cos(2 * math.pi * i / n), D / 2 * math.sin(2 * math.pi * i / n)) for i in range(n)]

print("TW  section | extra reach into the body at twist 30 / 45 / 60 / 90 | side tris (prism)")
for name, pts, tris in [("box", chamfer(0.0), 8), ("chamfer 0.10", chamfer(0.10), 16), ("chamfer 0.18", chamfer(0.18), 16),
                        ("chamfer 0.25", chamfer(0.25), 16), ("8-gon in box", ngon(8), 16), ("12-gon in box", ngon(12), 24)]:
    print("TW  %-13s | %.3f / %.3f / %.3f / %.3f | %d" % (name, *[sweep(pts, th) for th in (30, 45, 60, 90)], tris))
# how much width the chamfer removes from the silhouette at twist 0 seen from the front: none (the flats stay)
print("TW  front silhouette width at twist 0: box %.3f, chamfer 0.18 %.3f" % (W, W))

# audit object: the arm box with its 4 long edges chamfered 0.18 (1 segment)
bm = bmesh.new(); r = bmesh.ops.create_cube(bm, size=1.0)
bmesh.ops.scale(bm, vec=(W, D, 1.141), verts=r["verts"])
long_edges = [e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) > 1.0]
bmesh.ops.bevel(bm, geom=long_edges, offset=0.18, segments=1, affect='EDGES')
me = bpy.data.meshes.new("Arm_chamfer"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Arm_chamfer", me); bpy.context.scene.collection.objects.link(o)
