# Twin-barrel hand cannon (our concept sheet design) - black gunmetal + purple accents, sharp unbevelled edges
# except the bevelled circle cut into the back of the frame.
#   blender -b --factory-startup -P make_pistol.py
# Shapes come from the concept sheet's side view (SVG units, x right = toward the grip, y down);
# P(x, y) -> Blender X = along the gun (muzzle at -X), Z = up, Y = thickness. 1 unit = 1 stud.
import bpy, bmesh, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
S = 0.0044
def P(x, y): return ((x - 420) * S, (300 - y) * S)

bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.context.collection

def mat(name, rgb, metal, rough):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1); b.inputs["Metallic"].default_value = metal; b.inputs["Roughness"].default_value = rough
    return m
M_BODY = mat("Gunmetal", (0.05, 0.05, 0.058), 0.9, 0.38)
M_ACC  = mat("Purple",   (0.36, 0.07, 0.72), 0.55, 0.3)
M_BOLT = mat("DarkSteel",(0.22, 0.22, 0.24), 1.0, 0.3)
M_WEB  = mat("Recess",   (0.015, 0.015, 0.018), 0.6, 0.6)

def prism(name, pts2d, y0, y1, m):
    """Polygon in the side view (SVG units) extruded along Y from y0 to y1 (studs)."""
    bm = bmesh.new()
    lo = [bm.verts.new((X, y0, Z)) for X, Z in (P(*p) for p in pts2d)]
    hi = [bm.verts.new((X, y1, Z)) for X, Z in (P(*p) for p in pts2d)]
    bm.faces.new(lo[::-1]); bm.faces.new(hi)
    n = len(lo)
    for i in range(n):
        j = (i + 1) % n; bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(m)
    ob = bpy.data.objects.new(name, me); col.objects.link(ob); return ob

def box(name, x0, y0, x1, y1, t0, t1, m):
    return prism(name, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)], t0, t1, m)

def cyl(name, center, axis, r, depth, segs=32):
    """Cutter / part: cylinder at a world position along 'X' or 'Y'."""
    bpy.ops.mesh.primitive_cylinder_add(vertices=segs, radius=r, depth=depth, location=center)
    ob = bpy.context.active_object; ob.name = name
    if axis == 'Y': ob.rotation_euler = (math.radians(90), 0, 0)
    if axis == 'X': ob.rotation_euler = (0, math.radians(90), 0)
    bpy.ops.object.transform_apply(rotation=True)
    return ob

def cut(target, cutters):
    for c in cutters:
        md = target.modifiers.new("cut", 'BOOLEAN'); md.operation = 'DIFFERENCE'; md.object = c; md.solver = 'EXACT'
        bpy.context.view_layer.objects.active = target
        bpy.ops.object.modifier_apply(modifier=md.name)
        bpy.data.objects.remove(c, do_unlink=True)

def join(name, obs):
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.join(); obs[0].name = name; obs[0].data.name = name
    return obs[0]

def mirror_y(ob):
    bpy.context.scene.cursor.location = (0, 0, 0)
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
    md = ob.modifiers.new("mir", 'MIRROR'); md.use_axis[0] = False; md.use_axis[1] = True
    bpy.context.view_layer.objects.active = ob; bpy.ops.object.modifier_apply(modifier=md.name)

def wp(x, y, t=0.0):                                  # world point from SVG x, y and thickness offset t
    X, Z = P(x, y); return (X, t, Z)

BT = 0.13                                            # barrel half-thickness (square barrels: 60 u = 0.264 tall)

# ---------------- body: two square barrels, recessed web, front sight, bores, vents
up = box("UpperBarrel", 36, 92, 616, 144, -BT, BT, M_BODY)
lo = box("LowerBarrel", 36, 178, 602, 230, -BT, BT, M_BODY)
sight = box("Sight", 44, 82, 60, 92, -0.03, 0.03, M_BODY)
L = (616 - 36) * S
cut(up, [cyl("bore1", (P(36, 118)[0], 0, P(36, 118)[1]), 'X', 0.075, 0.5)])
cut(lo, [cyl("bore2", (P(36, 204)[0], 0, P(36, 204)[1]), 'X', 0.075, 0.5)])
vents = []
for i, x in enumerate((490, 512, 534, 556, 578)):
    vents.append(cyl("v", wp(x, 112), 'Y', 0.022, 0.4, 16))
for x in (501, 523, 545, 567):
    vents.append(cyl("v", wp(x, 130), 'Y', 0.022, 0.4, 16))
cut(up, vents)
body = join("Body", [up, lo, sight])
web = box("Web", 40, 140, 616, 182, -0.09, 0.09, M_WEB)

# ---------------- one-piece frame + grip (becomes the Tool handle) with trigger ring, grip slot, rear circle
FT = 0.12
frame = prism("Frame", [(600, 92), (730, 92), (730, 214), (804, 384), (810, 442), (712, 448), (686, 440), (696, 424),
                        (668, 336), (640, 314), (548, 312), (500, 272), (500, 230), (600, 230)], -FT, FT, M_BODY)
ring = cyl("ring", wp(604, 262), 'Y', 26 * S, 0.5, 40)
notch_c = P(714, 108); notch_r = 24 * S
notch = cyl("notch", (notch_c[0], 0, notch_c[1]), 'Y', notch_r, 0.5, 48)
# grip slot: a capsule along the grip, rotated -27 deg in the side view
cx, cz = P(740, 380); half = 52 * S - 15 * S; rr = 15 * S; ang = math.radians(27)
bm = bmesh.new(); pts = []
for k in range(17):
    a = math.pi * k / 16; pts.append((rr * math.cos(a), half + rr * math.sin(a)))
for k in range(17):
    a = math.pi + math.pi * k / 16; pts.append((rr * math.cos(a), -half + rr * math.sin(a)))
def rot(px, pz): return (cx + px * math.cos(ang) - pz * math.sin(ang), cz + px * math.sin(ang) + pz * math.cos(ang))
lo_ = [bm.verts.new((*rot(*p)[:1], -0.5, rot(*p)[1])) for p in pts]
hi_ = [bm.verts.new((*rot(*p)[:1], 0.5, rot(*p)[1])) for p in pts]
bm.faces.new(lo_[::-1]); bm.faces.new(hi_)
for i in range(len(pts)):
    j = (i + 1) % len(pts); bm.faces.new((lo_[i], lo_[j], hi_[j], hi_[i]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("slot"); bm.to_mesh(me); bm.free()
slot = bpy.data.objects.new("slot", me); col.objects.link(slot)
cut(frame, [ring, slot, notch])
# bevel ONLY the rim of the rear circle
me = frame.data
bw = me.attributes.get("bevel_weight_edge") or me.attributes.new("bevel_weight_edge", 'FLOAT', 'EDGE')
for e in me.edges:
    a, b = me.vertices[e.vertices[0]].co, me.vertices[e.vertices[1]].co
    da = math.hypot(a.x - notch_c[0], a.z - notch_c[1]); db = math.hypot(b.x - notch_c[0], b.z - notch_c[1])
    if abs(da - notch_r) < 2e-3 and abs(db - notch_r) < 2e-3 and abs(abs(a.y) - FT) < 1e-4 and abs(abs(b.y) - FT) < 1e-4:
        bw.data[e.index].value = 1.0
bv = frame.modifiers.new("RimBevel", 'BEVEL'); bv.limit_method = 'WEIGHT'; bv.width = 0.035; bv.segments = 5
bpy.context.view_layer.objects.active = frame; bpy.ops.object.modifier_apply(modifier=bv.name)

# trigger: a curved blade inside the ring
tp = [P(614, 244), P(606, 251), P(601, 260), P(602, 270), P(606, 280)]
bm = bmesh.new(); prev = None
for i, (X, Z) in enumerate(tp):
    vs = [bm.verts.new((X - 0.012, -0.03, Z)), bm.verts.new((X + 0.012, -0.03, Z)),
          bm.verts.new((X + 0.012, 0.03, Z)), bm.verts.new((X - 0.012, 0.03, Z))]
    if prev:
        for k in range(4): bm.faces.new((prev[k], vs[k], vs[(k + 1) % 4], prev[(k + 1) % 4]))
    else: bm.faces.new(vs[::-1])
    prev = vs
bm.faces.new(prev); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Trigger"); bm.to_mesh(me); bm.free(); me.materials.append(M_BOLT)
trig = bpy.data.objects.new("Trigger", me); col.objects.link(trig)

# ---------------- accent: stripe bar + cross plate on both sides, cross corner recesses
stripe = box("Stripe", 56, 150, 616, 172, BT - 0.005, BT + 0.03, M_ACC)
cross = prism("Cross", [(312, 78), (372, 78), (372, 134), (456, 134), (456, 188), (372, 188), (372, 244), (312, 244),
                        (312, 188), (228, 188), (228, 134), (312, 134)], BT - 0.005, BT + 0.05, M_ACC)
CORNERS = [(312, 134), (372, 134), (312, 188), (372, 188)]
cut(cross, [cyl("rc", wp(x, y, BT + 0.15), 'Y', 22 * S, 0.27, 40) for x, y in CORNERS])
acc = join("Accent", [stripe, cross]); mirror_y(acc)

# ---------------- bolts in the recesses (slotted) + stripe screws
parts = []
for i, (x, y) in enumerate(CORNERS):
    b = cyl("bolt", wp(x, y, BT + 0.03), 'Y', 15 * S, 0.035, 32)
    sx, sz = (0.06, 0.012) if i in (0, 3) else (0.012, 0.06)
    X, Z = P(x, y)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(X, BT + 0.048, Z)); s_ = bpy.context.active_object
    s_.scale = (sx, 0.02, sz); bpy.ops.object.transform_apply(scale=True)
    cut(b, [s_]); parts.append(b)
for x in (90, 190, 490, 590):
    parts.append(cyl("screw", wp(x, 161, BT + 0.032), 'Y', 0.02, 0.012, 16))
bolts = join("Bolts", parts); mirror_y(bolts)
bolts.data.materials.clear(); bolts.data.materials.append(M_BOLT)

for ob in list(col.objects):
    ob.data.polygons.foreach_set("use_smooth", [False] * len(ob.data.polygons))
    print(ob.name, len(ob.data.polygons), "faces", tuple(round(d, 3) for d in ob.dimensions))

bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "Pistol.glb"), export_format='GLB', export_apply=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "Pistol.blend"))

# ---------------- renders
sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = 64; sc.cycles.use_denoising = True
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.42, 0.42, 0.44, 1)
def target(p):
    e = bpy.data.objects.new("T", None); e.location = p; col.objects.link(e); return e
def aim(ob, p):
    c = ob.constraints.new('TRACK_TO'); c.target = target(p); c.track_axis = 'TRACK_NEGATIVE_Z'; c.up_axis = 'UP_Y'
def light(name, loc, power, size):
    ld = bpy.data.lights.new(name, 'AREA'); ld.energy = power; ld.size = size
    lo2 = bpy.data.objects.new(name, ld); lo2.location = loc; col.objects.link(lo2); aim(lo2, (0, 0, 0))
light("Key", (-2, -3, 4), 400, 2); light("Rim", (3, 3, 2), 250, 2); light("Fill", (2, -3, -1), 80, 2)
cam = bpy.data.cameras.new("Cam"); co = bpy.data.objects.new("Cam", cam); col.objects.link(co); sc.camera = co
def shot(path, loc, at, lens):
    co.constraints.clear(); co.location = loc; aim(co, at); cam.lens = lens
    sc.render.resolution_x, sc.render.resolution_y = 1400, 1000
    sc.render.filepath = path; bpy.ops.render.render(write_still=True)
shot(os.path.join(HERE, "pistol_side.png"), (0.0, -9, 0.15), (0.0, 0, 0.15), 50)
shot(os.path.join(HERE, "pistol_34.png"), (-4.2, -4.6, 2.4), (0.0, 0, 0.1), 50)
print("done")
