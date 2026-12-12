# Practice 72: UNWRAPPING A BENT TUBE (pipe, handle, horn, cable). Three unwraps of the same 8 x 24 tube bent 180 deg:
#   smart  = Smart UV Project (the one-click default)
#   seam   = one seam along the length + Unwrap (angle based)
#   quads  = same seam + Follow Active Quads (Length Average) from one quad: a perfectly straight strip
# Measured: UV islands, area stretch (std of UV-area / 3D-area, normalised: 0 = even texel density), worst corner
# angle off 90 deg (shear), and grain straightness (how far the length-wise edge lines bend in UV, deg): a wood grain,
# a stripe or a tiling rope texture follows these lines.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Tube_quads": 384}
SIDES, RINGS, R, BEND_R = 8, 24, 0.05, 0.4

def tube(name):
    bm = bmesh.new()
    rings = []
    for k in range(RINGS + 1):
        a = math.pi * k / RINGS
        c = Vector((BEND_R * math.cos(a), BEND_R * math.sin(a), 0))
        t = Vector((-math.sin(a), math.cos(a), 0))
        n = c.normalized(); b = t.cross(n)
        rings.append([bm.verts.new(c + R * (math.cos(2 * math.pi * i / SIDES) * n + math.sin(2 * math.pi * i / SIDES) * b)) for i in range(SIDES)])
    for k in range(RINGS):
        for i in range(SIDES):
            bm.faces.new((rings[k][i], rings[k][(i + 1) % SIDES], rings[k + 1][(i + 1) % SIDES], rings[k + 1][i]))
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    me.uv_layers.new(name="UVMap")
    return o

def edit(o):
    for x in bpy.context.scene.objects:
        x.select_set(False)
    o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT")

def mark_seam(o):
    bm = bmesh.from_edit_mesh(o.data)
    for e in bm.edges:
        e.seam = False
    # seam: the length-wise edges between side 0 verts of consecutive rings
    idx = [k * SIDES for k in range(RINGS + 1)]
    for k in range(RINGS):
        v0, v1 = bm.verts[idx[k]] if False else None, None
    bm.verts.ensure_lookup_table()
    for k in range(RINGS):
        a, b = bm.verts[k * SIDES], bm.verts[(k + 1) * SIDES]
        for e in a.link_edges:
            if e.other_vert(a) is b:
                e.seam = True
    bmesh.update_edit_mesh(o.data)

def measure(o):
    me = o.data
    bm = bmesh.new(); bm.from_mesh(me)
    uvl = bm.loops.layers.uv.active
    # islands via UV-connected faces
    bm.faces.ensure_lookup_table()
    parent = list(range(len(bm.faces)))
    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]; x = parent[x]
        return x
    for e in bm.edges:
        lf = e.link_faces
        if len(lf) == 2:
            f0, f1 = lf
            ok = True
            for v in e.verts:
                u0 = [l[uvl].uv for l in f0.loops if l.vert is v][0]
                u1 = [l[uvl].uv for l in f1.loops if l.vert is v][0]
                ok &= (u0 - u1).length < 1e-5
            if ok:
                parent[find(f0.index)] = find(f1.index)
    islands = len({find(i) for i in range(len(bm.faces))})
    ratios, shear = [], 0.0
    for f in bm.faces:
        uv = [l[uvl].uv.copy() for l in f.loops]
        a2 = 0.5 * abs(sum(uv[i].x * uv[i - 1].y - uv[i - 1].x * uv[i].y for i in range(len(uv))))
        ratios.append(a2 / f.calc_area())
        for i in range(4):
            d1, d2 = uv[i - 1] - uv[i], uv[(i + 1) % 4] - uv[i]
            if d1.length > 1e-9 and d2.length > 1e-9:
                shear = max(shear, abs(math.degrees(d1.angle(d2)) - 90))
    m = sum(ratios) / len(ratios)
    std = (sum((r / m - 1) ** 2 for r in ratios) / len(ratios)) ** 0.5
    # grain: direction of each length-wise edge (ring k -> k+1, side i) in UV; spread of those directions
    bm.verts.ensure_lookup_table()
    dirs = []
    for f in bm.faces:
        for l in f.loops:
            a, b = l.vert, l.link_loop_next.vert
            if abs(a.index - b.index) == SIDES:    # length-wise edge
                d = l.link_loop_next[uvl].uv - l[uvl].uv
                if a.index > b.index:
                    d = -d
                dirs.append(math.degrees(math.atan2(d.y, d.x)))
    bend = max(dirs) - min(dirs) if dirs else 0
    # aspect: UV length / UV circumference vs 3D length / 3D circumference (1.0 = square texels)
    us = [l[uvl].uv for f in bm.faces for l in f.loops]
    bm.free()
    return islands, std, shear, bend

res = []
o = tube("Tube_smart"); edit(o); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(66)); bpy.ops.object.mode_set(mode="OBJECT")
res.append(("Smart UV Project", o))
o = tube("Tube_seam"); edit(o); mark_seam(o); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.unwrap(method="ANGLE_BASED", margin=0.01); bpy.ops.object.mode_set(mode="OBJECT")
res.append(("seam + Unwrap", o))
o = tube("Tube_quads"); edit(o); mark_seam(o); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.unwrap(method="ANGLE_BASED", margin=0.01)
bm = bmesh.from_edit_mesh(o.data); uvl = bm.loops.layers.uv.active; bm.faces.ensure_lookup_table()
f0 = bm.faces[0]
# make the active face a perfect rectangle in UV, then follow
# the active quad must have its TRUE 3D proportions (side width x length), else the whole strip inherits the wrong aspect
vs = [l.vert.co for l in f0.loops]
wid, ln = (vs[1] - vs[0]).length, (vs[3] - vs[0]).length
for l, uv in zip(f0.loops, ((0, 0), (wid, 0), (wid, ln), (0, ln))):
    l[uvl].uv = uv
bm.faces.active = f0
bmesh.update_edit_mesh(o.data)
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.follow_active_quads(mode="LENGTH_AVERAGE")
bpy.ops.uv.select_all(action="SELECT")
bpy.ops.uv.pack_islands(margin=0.01, rotate=False)
bpy.ops.object.mode_set(mode="OBJECT")
res.append(("seam + Follow Active Quads", o))

for label, o in res:
    isl, std, sh, bend = measure(o)
    me = o.data; uvd = me.uv_layers.active.data
    # texel aspect: for every quad, UV side lengths ratio vs 3D side lengths ratio
    asp = []
    for p in me.polygons:
        li = list(p.loop_indices)
        v = [me.vertices[me.loops[i].vertex_index].co for i in li]
        u = [uvd[i].uv for i in li]
        r3 = (v[1] - v[0]).length / (v[3] - v[0]).length
        ru = (u[1] - u[0]).length / max((u[3] - u[0]).length, 1e-9)
        asp.append(ru / r3)
    print("UNWRAP %-28s | islands %2d | area stretch %.3f | worst shear %5.1f deg | grain lines bend %6.1f deg | texel aspect %.2f..%.2f" % (label, isl, std, sh, bend, min(asp), max(asp)))
for label, o in res[:2]:
    bpy.data.objects.remove(o)
