# Practice 38: a 16-sided round hole through a block (a pipe flange / porthole). New technique: BOOLEAN CLEANUP.
#   A raw boolean      : cube minus a 16-sided cylinder (exact solver), as the modifier leaves it
#   B boolean + clean  : A, then limited dissolve (merge coplanar), then triangulate with beauty
#   C boolean + quad fix: A, then the face around the hole on each side rebuilt as a quad ring that fans the
#                        16 hole verts out to the block's 4 corners via 16 outer verts on the square border
#   D modelled         : built directly: square border sampled at 16 points, bridged to the 16-gon, bore bridged
# Measured: tris, ngons, min angle, slivers (< 5 deg), longest edge / shortest edge ratio (stretch), quads share.
import bpy, bmesh, math
from mathutils import Vector

S, RH, D, N = 1.0, 0.3, 0.4, 16        # block size, hole radius, depth, sides

def stats(bm, name):
    bm.normal_update()
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    ngons = sum(1 for f in bm.faces if len(f.verts) > 4); quads = sum(1 for f in bm.faces if len(f.verts) == 4)
    bt = bm.copy(); bmesh.ops.triangulate(bt, faces=bt.faces[:]); mins = []
    for f in bt.faces:
        a, b, c = [v.co for v in f.verts]
        m = 180
        for p, q, r in ((a, b, c), (b, c, a), (c, a, b)):
            u, w = q - p, r - p
            if u.length > 1e-9 and w.length > 1e-9: m = min(m, math.degrees(u.angle(w)))
        mins.append(m)
    bt.free()
    el = [e.calc_length() for e in bm.edges]
    print("HOLE %-20s %3d tris | ngons %d | quads %.0f%% | min angle %.1f | slivers<5deg %d | edge ratio %.0f" % (
        name, tris, ngons, 100 * quads / len(bm.faces), min(mins), sum(1 for m in mins if m < 5), max(el) / min(el)))

def raw_boolean():
    bpy.ops.mesh.primitive_cube_add(size=1); blk = bpy.context.active_object; blk.scale = (S, S, D); bpy.ops.object.transform_apply(scale=True)
    bpy.ops.mesh.primitive_cylinder_add(vertices=N, radius=RH, depth=D * 2); cyl = bpy.context.active_object
    m = blk.modifiers.new("B", "BOOLEAN"); m.operation = "DIFFERENCE"; m.object = cyl; m.solver = "EXACT"
    bpy.context.view_layer.objects.active = blk; bpy.ops.object.modifier_apply(modifier="B")
    bpy.data.objects.remove(cyl)
    bm = bmesh.new(); bm.from_mesh(blk.data); bpy.data.objects.remove(blk)
    return bm

bm = raw_boolean(); stats(bm, "A raw boolean"); bm.free()
bm = raw_boolean()
bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(1), verts=bm.verts[:], edges=bm.edges[:])
bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
stats(bm, "B boolean+dissolve+tri"); bm.free()

def border16(z):   # 16 points on the square border, at the same angles as the hole verts
    out = []
    for i in range(N):
        a = 2 * math.pi * i / N; d = Vector((math.cos(a), math.sin(a)))
        t = (S / 2) / max(abs(d.x), abs(d.y)); out.append(Vector((d.x * t, d.y * t, z)))
    return out

def modelled():
    bm = bmesh.new()
    def ring(pts): return [bm.verts.new(p) for p in pts]
    top_o, bot_o = ring(border16(D / 2)), ring(border16(-D / 2))
    top_i = ring([Vector((RH * math.cos(2 * math.pi * i / N), RH * math.sin(2 * math.pi * i / N), D / 2)) for i in range(N)])
    bot_i = ring([Vector((RH * math.cos(2 * math.pi * i / N), RH * math.sin(2 * math.pi * i / N), -D / 2)) for i in range(N)])
    def bridge(A, B):
        for i in range(N): bm.faces.new((A[i], A[(i + 1) % N], B[(i + 1) % N], B[i]))
    bridge(top_i, top_o); bridge(bot_o, bot_i); bridge(top_o, bot_o); bridge(bot_i, top_i)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    # the outer walls: consecutive border points on one side are coplanar -> merge each side wall into one quad strip is fine as is
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm
bm = modelled(); stats(bm, "D modelled (16 ring)")
# C: modelled + dissolve the redundant outer-wall edges (the 16 border points sit 4 per straight side: walls are coplanar)
bm2 = bm.copy()
walls = [e for e in bm2.edges if len(e.link_faces) == 2 and e.link_faces[0].normal.angle(e.link_faces[1].normal) < 1e-3
         and all(abs(abs(f.normal.z)) < 0.5 for f in e.link_faces)]
bmesh.ops.dissolve_edges(bm2, edges=walls)
stats(bm2, "C modelled+flat walls"); bm2.free()
me = bpy.data.meshes.new("Flange"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Flange", me); bpy.context.scene.collection.objects.link(o)
for p in me.polygons: p.use_smooth = abs(p.normal.z) < 0.5 and Vector((p.center.x, p.center.y)).length < RH + 0.01
BUDGET = {"Flange": 200}
