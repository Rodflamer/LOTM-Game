# Practice 77: UV PACK SHAPE METHOD. Blender's Pack Islands can pack by bounding box (AABB), convex hull or the exact
# concave outline, with or without rotation. A prop with awkward islands (L-brackets, a ring, discs, a long strip,
# a cone fan) is unwrapped once, then packed each way at margin 0.01. Measured: fill (UV area / 1), how much more texel
# density that buys vs AABB (sqrt of the fill ratio), pack time, and overlap (should be 0).
import bpy, bmesh, math, time

BUDGET = {"Bracket_kit": 400}

def add(op, **kw):
    op(**kw)
    return bpy.context.active_object

objs = []
for i in range(3):   # L-brackets (concave islands): an L outline extruded 0.2 deep, as quads
    bm = bmesh.new()
    pts = [(0, 0), (1.2, 0), (1.2, 1.0), (1.0, 1.0), (1.0, 0.2), (0, 0.2)]
    vs = [bm.verts.new((x, 0, z)) for x, z in pts]
    f = bm.faces.new(vs)
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    bmesh.ops.translate(bm, vec=(0, 0.2, 0), verts=[e for e in r["geom"] if isinstance(e, bmesh.types.BMVert)])
    bmesh.ops.connect_verts(bm, verts=[v for v in bm.verts if (round(v.co.x, 3), round(v.co.z, 3)) in ((1.0, 0.2), (1.0, 0.0))])
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("L%d" % i); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("L%d" % i, me); o.location = (i * 2, 0, 0)
    bpy.context.scene.collection.objects.link(o); objs.append(o)
objs.append(add(bpy.ops.mesh.primitive_torus_add, major_segments=16, minor_segments=6, location=(0, 3, 0)))
for i in range(2):
    objs.append(add(bpy.ops.mesh.primitive_cylinder_add, vertices=12, depth=0.1, radius=0.5, end_fill_type="TRIFAN", location=(2 + i * 1.5, 3, 0)))
objs.append(add(bpy.ops.mesh.primitive_cube_add, size=1, location=(0, 6, 0), scale=(3, 0.1, 0.1)))
objs.append(add(bpy.ops.mesh.primitive_cone_add, vertices=12, end_fill_type="TRIFAN", location=(3, 6, 0)))
bpy.ops.object.select_all(action="DESELECT")
for o in objs:
    o.select_set(True)
bpy.context.view_layer.objects.active = objs[0]
bpy.ops.object.join()
kit = bpy.context.active_object
kit.name = kit.data.name = "Bracket_kit"
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.0)
bpy.ops.uv.average_islands_scale()
bpy.ops.object.mode_set(mode="OBJECT")
base_uv = [l.uv.copy() for l in kit.data.uv_layers.active.data]

def uv_fill(me):
    me.calc_loop_triangles()
    uv = me.uv_layers.active.data
    a = 0.0
    for t in me.loop_triangles:
        p = [uv[l].uv for l in t.loops]
        a += abs((p[1].x - p[0].x) * (p[2].y - p[0].y) - (p[2].x - p[0].x) * (p[1].y - p[0].y)) / 2
    return a

def overlap_px(me, N=256):
    me.calc_loop_triangles()
    uv = me.uv_layers.active.data
    hit = {}
    over = 0
    for t in me.loop_triangles:
        p = [uv[l].uv for l in t.loops]
        xs = [q.x * N for q in p]; ys = [q.y * N for q in p]
        for x in range(max(int(min(xs)), 0), min(int(max(xs)) + 1, N)):
            for y in range(max(int(min(ys)), 0), min(int(max(ys)) + 1, N)):
                px, py = x + 0.5, y + 0.5
                d = [(xs[(k + 1) % 3] - xs[k]) * (py - ys[k]) - (ys[(k + 1) % 3] - ys[k]) * (px - xs[k]) for k in range(3)]
                if all(v >= 0 for v in d) or all(v <= 0 for v in d):
                    if (x, y) in hit and hit[(x, y)] != t.polygon_index:
                        over += 1
                    hit[(x, y)] = t.polygon_index
    return over

results = {}
for shape in ("AABB", "CONVEX", "CONCAVE"):
    for rot in (False, True):
        for l, c in zip(kit.data.uv_layers.active.data, base_uv):
            l.uv = c
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        t0 = time.time()
        kw = dict(margin=0.01, rotate=rot, shape_method=shape)
        if rot:
            kw["rotate_method"] = "ANY"
        bpy.ops.uv.pack_islands(**kw)
        dt = time.time() - t0
        bpy.ops.object.mode_set(mode="OBJECT")
        fill = uv_fill(kit.data)
        results[(shape, rot)] = fill
        print("PACK %-7s rotate %-5s | fill %4.1f%% | texel gain vs AABB no-rot %+4.0f%% | %.2f s | overlap px %d" %
              (shape, rot, 100 * fill, 100 * (math.sqrt(fill / results[("AABB", False)]) - 1), dt, overlap_px(kit.data)))
print("PACK tris %d, islands from Smart UV" % sum(len(p.vertices) - 2 for p in kit.data.polygons))
