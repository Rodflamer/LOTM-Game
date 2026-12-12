# Twin-barrel hand cannon v3 - v2 barrels + a real pistol handle (studied from the user's Beretta M9.blend).
# v2 notes: reworked with the techniques of the user's pistola1.blend:
#   * flat 45-degree CHAMFERS (1-segment bevels) on every long edge: still a sharp block look, but edges catch light
#   * recessed details with real depth: slanted cocking-groove slots with round ends, stepped barrel sides,
#     a raised top rib, a counterbored muzzle crown
#   * separate small parts: front sight on the rib, rear sight with a notch, pins, a thicker curved trigger
#   * a smooth curved frame outline (bezier) instead of straight polygon cuts, grip ribs modelled as grooves
#   * two-tone: gunmetal-grey barrels over a black frame, purple accents
#   blender -b --factory-startup -P make_pistol_v2.py
# Side-view shapes in the concept sheet's SVG units (x toward the grip, y down); P(x, y) -> Blender X/Z, Y = thickness.
import bpy, bmesh, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
S = 0.0044
def P(x, y): return ((x - 420) * S, (300 - y) * S)
def wp(x, y, t=0.0): X, Z = P(x, y); return (X, t, Z)

bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.context.collection

def mat(name, rgb, metal, rough):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1); b.inputs["Metallic"].default_value = metal; b.inputs["Roughness"].default_value = rough
    return m
M_BARREL = mat("Gunmetal",  (0.16, 0.16, 0.175), 0.85, 0.34)
M_FRAME  = mat("BlackFrame", (0.018, 0.018, 0.02), 0.4, 0.45)
M_ACC    = mat("Purple",    (0.36, 0.07, 0.72), 0.55, 0.3)
M_BOLT   = mat("DarkSteel", (0.3, 0.3, 0.32), 1.0, 0.28)
M_WEB    = mat("Recess",    (0.01, 0.01, 0.012), 0.5, 0.6)

# ------------------------------------------------------------------ helpers
def outline(cmds, seg=10):
    """Tiny SVG-like path: ('M',x,y) ('L',x,y) ('H',x) ('V',y) ('Q',cx,cy,x,y) ('C',c1x,c1y,c2x,c2y,x,y)."""
    pts = []; cur = None
    for c in cmds:
        k = c[0]
        if k in 'ML': cur = (c[1], c[2]); pts.append(cur)
        elif k == 'H': cur = (c[1], cur[1]); pts.append(cur)
        elif k == 'V': cur = (cur[0], c[1]); pts.append(cur)
        elif k == 'Q':
            p0, p1, p2 = cur, (c[1], c[2]), (c[3], c[4])
            for i in range(1, seg + 1):
                t = i / seg
                pts.append(tuple((1 - t) ** 2 * p0[j] + 2 * (1 - t) * t * p1[j] + t * t * p2[j] for j in range(2)))
            cur = p2
        elif k == 'C':
            p0, p1, p2, p3 = cur, (c[1], c[2]), (c[3], c[4]), (c[5], c[6])
            for i in range(1, seg + 1):
                t = i / seg
                pts.append(tuple((1 - t) ** 3 * p0[j] + 3 * (1 - t) ** 2 * t * p1[j] + 3 * (1 - t) * t * t * p2[j] + t ** 3 * p3[j] for j in range(2)))
            cur = p3
    if pts[0] == pts[-1]: pts.pop()
    return pts

def prism(name, pts2d, y0, y1, m, svg=True):
    bm = bmesh.new()
    conv = (lambda p: P(*p)) if svg else (lambda p: p)
    lo = [bm.verts.new((X, y0, Z)) for X, Z in map(conv, pts2d)]
    hi = [bm.verts.new((X, y1, Z)) for X, Z in map(conv, pts2d)]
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
    bpy.ops.mesh.primitive_cylinder_add(vertices=segs, radius=r, depth=depth, location=center)
    ob = bpy.context.active_object; ob.name = name
    if axis == 'Y': ob.rotation_euler = (math.radians(90), 0, 0)
    if axis == 'X': ob.rotation_euler = (0, math.radians(90), 0)
    bpy.ops.object.transform_apply(rotation=True)
    return ob

def capsule(name, cx, cy, length, width, ang_deg, t0, t1, m=None):
    """Rounded slot in the side view (SVG units, centre cx,cy), rotated ang_deg, extruded t0..t1."""
    r = width / 2; half = length / 2 - r; a = math.radians(ang_deg); pts = []
    for k in range(9):
        q = math.pi * k / 8; pts.append((r * math.cos(q), -half - r * math.sin(q)))
    for k in range(9):
        q = math.pi + math.pi * k / 8; pts.append((r * math.cos(q), half - r * math.sin(q)))
    pts = [(cx + x * math.cos(a) - y * math.sin(a), cy + x * math.sin(a) + y * math.cos(a)) for x, y in pts]
    return prism(name, pts, t0, t1, m or M_WEB)

def apply(ob, md):
    bpy.context.view_layer.objects.active = ob; bpy.ops.object.modifier_apply(modifier=md.name)

def cut(target, cutters):
    for c in cutters:
        md = target.modifiers.new("cut", 'BOOLEAN'); md.operation = 'DIFFERENCE'; md.object = c; md.solver = 'EXACT'
        apply(target, md); bpy.data.objects.remove(c, do_unlink=True)

def chamfer(ob, width, angle=40):
    md = ob.modifiers.new("Chamfer", 'BEVEL'); md.width = width; md.segments = 1
    md.limit_method = 'ANGLE'; md.angle_limit = math.radians(angle); md.use_clamp_overlap = True
    apply(ob, md)

def join(name, obs, m=None):
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.join(); ob = obs[0]; ob.name = name; ob.data.name = name
    if m: ob.data.materials.clear(); ob.data.materials.append(m)
    return ob

def to_origin(ob):
    bpy.context.scene.cursor.location = (0, 0, 0)
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.origin_set(type='ORIGIN_CURSOR')

def mirror_y(ob):
    to_origin(ob)
    md = ob.modifiers.new("mir", 'MIRROR'); md.use_axis[0] = False; md.use_axis[1] = True; apply(ob, md)

BT = 0.13                     # barrel half-thickness
FT = 0.115                    # frame half-thickness

# ------------------------------------------------------------------ barrels (gunmetal)
def barrel(name, y0, y1, x1, bore_y):
    b = box(name, 36, y0, x1, y1, -BT, BT, M_BARREL)
    # stepped side: a shallow 0.012 recess band along the lower part of each side face
    steps = [box("st", 40, y1 - 14, x1 - 4, y1 - 6, BT - 0.012, BT + 0.1, M_BARREL),
             box("st", 40, y1 - 14, x1 - 4, y1 - 6, -BT - 0.1, -BT + 0.012, M_BARREL)]
    cut(b, steps)
    # crowned bore: counterbore + bore
    X, Z = P(36, bore_y)
    cut(b, [cyl("cb", (X, 0, Z), 'X', 0.098, 0.03, 40), cyl("bore", (X, 0, Z), 'X', 0.072, 0.6, 40)])
    chamfer(b, 0.022)
    return b
up = barrel("UpperBarrel", 92, 144, 616, 118)
lo = barrel("LowerBarrel", 178, 230, 602, 204)
# cocking-groove slots on the upper barrel's rear sides (slanted, round-ended, recessed 0.016)
slots = []
for x in (478, 500, 522, 544, 566, 588):
    slots.append(capsule("sl", x, 118, 40, 9, 18, BT - 0.016, BT + 0.1))
    slots.append(capsule("sl", x, 118, 40, 9, 18, -BT - 0.1, -BT + 0.016))
cut(up, slots)
# raised top rib with a front sight on a dovetail base
rib = box("Rib", 70, 86, 646, 92.5, -0.055, 0.055, M_BARREL); chamfer(rib, 0.008)
fbase = box("FBase", 52, 84, 76, 92.5, -0.045, 0.045, M_BARREL)
fpost = prism("FPost", [(58, 84), (70, 84), (68, 70), (62, 70)], -0.022, 0.022, M_BARREL)
chamfer(fbase, 0.006)
barrels = join("Barrels", [up, lo, rib, fbase, fpost], M_BARREL)
web = box("Web", 40, 140, 616, 182, -0.09, 0.09, M_WEB)

# ------------------------------------------------------------------ v3 handle, built like a real pistol (Beretta study):
# metal frame with a beavertail tang + raised grip panels (checkered, medallion, 2 screws) + grooved backstrap
# + thin open trigger guard + curved trigger + magazine baseplate + mag-release button. Grip raked ~15 degrees.
M_PANEL = mat("GripPanel", (0.012, 0.012, 0.014), 0.0, 0.62)
# frame: receiver under the barrel rear, dust cover under the lower barrel, beavertail, grip with palm swell
BACK = [('C', 776, 300, 796, 372, 790, 460)]
frame_pts = outline([('M', 590, 92), ('H', 744), ('V', 194),
                     ('Q', 762, 202, 780, 212), ('Q', 790, 220, 782, 228), ('Q', 768, 232, 754, 242)] + BACK +
                    [('L', 788, 466), ('H', 684), ('L', 676, 454),
                     ('Q', 656, 394, 654, 330), ('Q', 656, 292, 640, 266), ('L', 632, 256),
                     ('H', 560), ('Q', 518, 256, 504, 246), ('L', 500, 230), ('H', 590)], 14)
frame = prism("Frame", frame_pts, -FT, FT, M_FRAME)
notch_c = P(730, 108); notch_r = 24 * S
notch = cyl("notch", (notch_c[0], 0, notch_c[1]), 'Y', notch_r, 0.5, 48)
# backstrap grooves: thin vertical slots that follow the back curve
back_curve = outline([('M', 754, 242)] + BACK, 24)
grooves = []
for yc in (-0.075, -0.045, -0.015, 0.015, 0.045, 0.075):
    outer = [(x + 12, y) for x, y in back_curve if y > 290]
    inner = [(x - 5, y) for x, y in back_curve if y > 290][::-1]
    grooves.append(prism("bg", outer + inner, yc - 0.007, yc + 0.007, M_FRAME))
cut(frame, [notch] + grooves)
me = frame.data
bw = me.attributes.get("bevel_weight_edge") or me.attributes.new("bevel_weight_edge", 'FLOAT', 'EDGE')
for e in me.edges:
    a, b = me.vertices[e.vertices[0]].co, me.vertices[e.vertices[1]].co
    da = math.hypot(a.x - notch_c[0], a.z - notch_c[1]); db = math.hypot(b.x - notch_c[0], b.z - notch_c[1])
    if abs(da - notch_r) < 2e-3 and abs(db - notch_r) < 2e-3 and abs(abs(a.y) - FT) < 1e-4 and abs(abs(b.y) - FT) < 1e-4:
        bw.data[e.index].value = 1.0
bv = frame.modifiers.new("RimBevel", 'BEVEL'); bv.limit_method = 'WEIGHT'; bv.width = 0.035; bv.segments = 5; apply(frame, bv)
chamfer(frame, 0.018, 60)
# thin open trigger guard: outer loop minus inner opening, rounded front, flat bottom
guard = prism("Guard", outline([('M', 512, 250), ('Q', 492, 252, 490, 278), ('L', 490, 304), ('Q', 492, 332, 520, 334),
                                 ('H', 614), ('Q', 642, 332, 656, 300), ('L', 660, 258), ('H', 512)], 10), -0.07, 0.07, M_FRAME)
hole = prism("gh", outline([('M', 522, 240), ('L', 522, 258), ('Q', 504, 260, 503, 280), ('L', 503, 302), ('Q', 505, 320, 524, 321),
                            ('H', 610), ('Q', 630, 320, 642, 296), ('L', 646, 258), ('L', 646, 240), ('H', 522)], 10), -0.3, 0.3, M_FRAME)
cut(guard, [hole]); chamfer(guard, 0.01, 50)
# rear sight, pins, magazine baseplate, mag-release button
rs = prism("RSight", [(642, 92), (690, 92), (690, 80), (680, 78), (652, 78), (642, 82)], -0.06, 0.06, M_FRAME)
cut(rs, [box("rn", 662, 74, 670, 86, -0.02, 0.02, M_FRAME)]); chamfer(rs, 0.005)
pins = [cyl("pin", wp(x, y, 0), 'Y', 0.022, 2 * FT + 0.012, 16) for x, y in ((566, 242), (700, 140), (612, 242))]
mag = prism("MagBase", [(678, 464), (790, 464), (798, 482), (674, 482)], -0.135, 0.135, M_FRAME); chamfer(mag, 0.012)
mrel = cyl("mrel", wp(652, 272, 0), 'Y', 0.034, 2 * FT + 0.03, 24); chamfer(mrel, 0.006, 50)
frame = join("Frame", [frame, guard, rs, mag, mrel] + pins, M_FRAME)

# raised grip panels (both sides): chamfered border, cross-cut checkering, 2 screws; purple medallion
PANEL = outline([('M', 668, 268), ('L', 744, 252), ('C', 762, 302, 782, 370, 776, 448), ('L', 694, 448),
                 ('Q', 674, 392, 668, 330), ('L', 668, 268)], 12)
panel = prism("Panel", PANEL, FT - 0.004, FT + 0.032, M_PANEL)
chk = []
for sgn in (1, -1):
    for i in range(-7, 8):
        cx, cy = 720 + i * 16, 352
        chk.append(capsule("ck", cx, cy, 330, 3.2, 32 * sgn, FT + 0.024, FT + 0.1))
med_c = (722, 352)
cut(panel, chk); chamfer(panel, 0.01, 45)
panel_scr = [cyl("ps", wp(x, y, FT + 0.034), 'Y', 0.024, 0.014, 20) for x, y in ((708, 276), (736, 430))]
panels = join("GripPanels", [panel] + panel_scr, M_PANEL); mirror_y(panels)
medal = cyl("Medallion", wp(*med_c, FT + 0.036), 'Y', 23 * S, 0.016, 48); chamfer(medal, 0.006, 50)
inner = cyl("mi", wp(*med_c, FT + 0.05), 'Y', 15 * S, 0.012, 48); cut(medal, [inner])
mirror_y(medal); medal.data.materials.clear(); medal.data.materials.append(M_ACC)

# trigger: curved blade hanging inside the guard, tip forward
tp = outline([('M', 600, 258), ('Q', 608, 288, 586, 312)], 10)
bm = bmesh.new(); prev = None
for i, (x, y) in enumerate(tp):
    X, Z = P(x, y); w = 0.02 - 0.009 * i / (len(tp) - 1)
    vs = [bm.verts.new((X - w, -0.032, Z)), bm.verts.new((X + w, -0.032, Z)),
          bm.verts.new((X + w, 0.032, Z)), bm.verts.new((X - w, 0.032, Z))]
    if prev:
        for k in range(4): bm.faces.new((prev[k], vs[k], vs[(k + 1) % 4], prev[(k + 1) % 4]))
    else: bm.faces.new(vs[::-1])
    prev = vs
bm.faces.new(prev); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Trigger"); bm.to_mesh(me); bm.free(); me.materials.append(M_BOLT)
trig = bpy.data.objects.new("Trigger", me); col.objects.link(trig)

# ------------------------------------------------------------------ purple accents: stripe bar + cross, chamfered
stripe = box("Stripe", 56, 150, 616, 172, BT - 0.005, BT + 0.03, M_ACC); chamfer(stripe, 0.007)
CROSS = [(312, 78), (372, 78), (372, 134), (456, 134), (456, 188), (372, 188), (372, 244), (312, 244),
         (312, 188), (228, 188), (228, 134), (312, 134)]
cross = prism("Cross", CROSS, BT - 0.005, BT + 0.05, M_ACC)
CORNERS = [(312, 134), (372, 134), (312, 188), (372, 188)]
cut(cross, [cyl("rc", wp(x, y, BT + 0.15), 'Y', 22 * S, 0.27, 48) for x, y in CORNERS])
chamfer(cross, 0.01)
acc = join("Accent", [stripe, cross], M_ACC); mirror_y(acc)

# ------------------------------------------------------------------ bolts: chamfered heads with a recessed slot, stripe screws
parts = []
for i, (x, y) in enumerate(CORNERS):
    b = cyl("bolt", wp(x, y, BT + 0.032), 'Y', 15 * S, 0.04, 32)
    X, Z = P(x, y); sx, sz = (0.064, 0.012) if i in (0, 3) else (0.012, 0.064)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(X, BT + 0.052, Z)); s_ = bpy.context.active_object
    s_.scale = (sx, 0.02, sz); bpy.ops.object.transform_apply(scale=True)
    cut(b, [s_]); chamfer(b, 0.008, 50); parts.append(b)
for x in (90, 190, 490, 590):
    s_ = cyl("screw", wp(x, 161, BT + 0.033), 'Y', 0.02, 0.012, 16); chamfer(s_, 0.004, 50); parts.append(s_)
bolts = join("Bolts", parts, M_BOLT); mirror_y(bolts)

for ob in list(col.objects):
    ob.data.polygons.foreach_set("use_smooth", [False] * len(ob.data.polygons))
    print(ob.name, len(ob.data.polygons), "faces", sum(len(p.vertices) - 2 for p in ob.data.polygons), "tris",
          tuple(round(d, 3) for d in ob.dimensions))

bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "PistolV3.glb"), export_format='GLB', export_apply=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "PistolV3.blend"))

# ------------------------------------------------------------------ renders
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
light("Key", (-2, -3, 4), 450, 2); light("Rim", (3, 3, 2), 300, 2); light("Fill", (2, -3, -1), 90, 2)
cam = bpy.data.cameras.new("Cam"); co = bpy.data.objects.new("Cam", cam); col.objects.link(co); sc.camera = co
def shot(name, loc, at, lens):
    co.constraints.clear(); co.location = loc; aim(co, at); cam.lens = lens
    sc.render.resolution_x, sc.render.resolution_y = 1400, 1000
    sc.render.filepath = os.path.join(HERE, name); bpy.ops.render.render(write_still=True)
shot("v3_side.png", (0.0, -9, 0.15), (0.0, 0, 0.15), 50)
shot("v3_34.png", (-4.2, -4.6, 2.4), (0.0, 0, 0.1), 50)
shot("v3_grip.png", (2.9, -2.6, 0.2), (1.25, 0, -0.2), 50)
shot("v3_grip_back.png", (3.4, 1.2, 0.4), (1.3, 0, -0.2), 50)
print("done")
