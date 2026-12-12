# Practice 41: NORMAL BAKE high -> low, and the CAGE EXTRUSION. A high-poly plate has 4 bolt heads sticking 0.03 m
# above it and 2 grooves cut 0.01 m into it; the low-poly is the bare plate box (12 tris). Tangent-space normals are
# baked (Cycles, selected-to-active) with several cage extrusions. Measured per bake: pixels that carry detail
# (normal tilted > 8 deg from flat), split into bolt pixels and groove pixels by their UV position, against the
# ground-truth count. Too small an extrusion starts the rays BELOW the bolt tops and misses raised detail.
import bpy, bmesh, math, os, time
from mathutils import Vector

BUDGET = {"Plate": 12}
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")
RES = 256
BOLTS = [(-0.3, -0.3), (0.3, -0.3), (-0.3, 0.3), (0.3, 0.3)]
RB, HB = 0.07, 0.03

def high():
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=120, y_segments=120, size=0.5)
    for v in bm.verts:
        x, y = v.co.x, v.co.y
        z = 0.05
        for bx, by in BOLTS:
            d = math.hypot(x - bx, y - by)
            if d < RB:
                z = max(z, 0.05 + HB * min(1.0, (RB - d) / 0.015))          # bolt head with a bevelled rim
        if abs(y) < 0.02 and abs(x) < 0.45:
            z -= 0.01 * (1 - abs(y) / 0.02)                                 # V groove along X
        v.co.z = z
    me = bpy.data.meshes.new("High"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("High", me); bpy.context.scene.collection.objects.link(o)
    for p in me.polygons: p.use_smooth = True
    return o

def low():
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(1, 1, 0.1), verts=bm.verts)
    me = bpy.data.meshes.new("Plate"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("Plate", me); bpy.context.scene.collection.objects.link(o)
    # UV: top face fills the whole texture (planar from above), everything else squashed into a corner
    uv = me.uv_layers.new(name="UV")
    for p in me.polygons:
        for li in p.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            uv.data[li].uv = (co.x + 0.5, co.y + 0.5) if p.normal.z > 0.9 else (0.001, 0.001)
    return o

def truth_mask():
    bolt = groove = 0
    for j in range(RES):
        for i in range(RES):
            x, y = (i + 0.5) / RES - 0.5, (j + 0.5) / RES - 0.5
            if any(RB - 0.015 < math.hypot(x - bx, y - by) < RB for bx, by in BOLTS): bolt += 1
            if abs(y) < 0.02 and abs(x) < 0.45: groove += 1
    return bolt, groove

def hfun(x, y):
    z = 0.05
    for bx, by in BOLTS:
        d = math.hypot(x - bx, y - by)
        if d < RB: z = max(z, 0.05 + HB * min(1.0, (RB - d) / 0.015))
    if abs(y) < 0.02 and abs(x) < 0.45: z -= 0.01 * (1 - abs(y) / 0.02)
    return z

def errors(px):
    eb, eg = [], []
    h = 0.004
    for j in range(RES):
        for i in range(RES):
            x, y = (i + 0.5) / RES - 0.5, (j + 0.5) / RES - 0.5
            inb = any(math.hypot(x - bx, y - by) < RB + 0.01 for bx, by in BOLTS); ing = abs(y) < 0.03 and abs(x) < 0.45
            if not (inb or ing): continue
            k = 4 * (j * RES + i)
            n = Vector((px[k] * 2 - 1, px[k + 1] * 2 - 1, px[k + 2] * 2 - 1)).normalized()
            gx = (hfun(x + h, y) - hfun(x - h, y)) / (2 * h); gy = (hfun(x, y + h) - hfun(x, y - h)) / (2 * h)
            t = Vector((-gx, -gy, 1)).normalized()
            (eb if inb else eg).append(math.degrees(n.angle(t)))
    f = lambda a: (sum(a) / len(a), sorted(a)[int(0.95 * len(a))])
    return f(eb), f(eg)

def classify(px):
    bolt = groove = other = 0
    for j in range(RES):
        for i in range(RES):
            k = 4 * (j * RES + i)
            n = Vector((px[k] * 2 - 1, px[k + 1] * 2 - 1, px[k + 2] * 2 - 1))
            if n.length < 0.5: continue
            if math.degrees(n.normalized().angle(Vector((0, 0, 1)))) > 8:
                x, y = (i + 0.5) / RES - 0.5, (j + 0.5) / RES - 0.5
                if any(math.hypot(x - bx, y - by) < RB + 0.01 for bx, by in BOLTS): bolt += 1
                elif abs(y) < 0.03: groove += 1
                else: other += 1
    return bolt, groove, other

sc = bpy.context.scene
sc.render.engine = "CYCLES"; sc.cycles.device = "CPU"; sc.cycles.samples = 1
hi, lo = high(), low()
img = bpy.data.images.new("N", RES, RES, float_buffer=True)
mt = bpy.data.materials.new("PlateMat"); mt.use_nodes = True
node = mt.node_tree.nodes.new("ShaderNodeTexImage"); node.image = img
mt.node_tree.nodes.active = node
lo.data.materials.append(mt)
tb, tg = truth_mask()
print("BAKE truth: bolt-rim pixels %d, groove pixels %d" % (tb, tg))
for ext in (0.0, 0.01, 0.025, 0.04, 0.1):
    bpy.ops.object.select_all(action="DESELECT"); hi.select_set(True); lo.select_set(True)
    bpy.context.view_layer.objects.active = lo
    t0 = time.time()
    bpy.ops.object.bake(type="NORMAL", use_selected_to_active=True, cage_extrusion=ext, max_ray_distance=0.0, margin=2)
    px = list(img.pixels)
    (bm_, b95), (gm, g95) = errors(px)
    print("BAKE extrusion %.3f: bolt area angle error mean %.1f / p95 %.1f deg | groove mean %.1f / p95 %.1f deg | %.1fs" % (ext, bm_, b95, gm, g95, time.time() - t0))
    if ext == 0.04:
        img.filepath_raw = os.path.join(OUT, "normal_ext040.png"); img.file_format = "PNG"; img.save()
bpy.data.objects.remove(hi)
