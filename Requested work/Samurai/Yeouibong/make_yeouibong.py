"""Yeouibong for Samurai: a plain concrete pole, rigged to grow, shrink, widen and narrow.
blender -b -P make_yeouibong.py -- [draft] [stills] [anim]      studs, z up, pole base at the origin
Rig (object "YeouiRig"): custom props Length (studs, rest 7), Width (x rest), Anchor (0 = base stays, 0.5 = centre stays, 1 = tip stays).
Bones B0..B10 sit on the axis, all children of Root; drivers slide them apart (length) and scale them across (width). The two ends are
rigid on B0 / B10, so the chipped edges never stretch. The concrete is mapped in Root's space, so new surface appears as the pole grows."""
import bpy, bmesh, math, os, sys, random
from mathutils import Vector as V
HERE = os.path.dirname(os.path.abspath(__file__)); RD = os.path.join(HERE, "renders"); os.makedirs(RD, exist_ok=True)
A = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; draft = "draft" in A
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; rnd = random.Random(5)
L0, R0, NB, SIDES = 7.0, .15, 10, 32
# ------------------------------------------------------------------ mesh: one closed tube, chipped ends
bm = bmesh.new(); rings = []
zs = [0, .012, .03] + [.03 + (L0 - .06) * i / 28 for i in range(1, 28)] + [L0 - .03, L0 - .012, L0]
def chip(a, end):  # a few small bites out of each end's edge
    d = 0
    for c, w, k in end:
        x = abs((a - c + math.pi) % (2 * math.pi) - math.pi); d = max(d, k * max(0, 1 - (x / w) ** 2))
    return d
ENDS = ([(rnd.uniform(0, 6.28), rnd.uniform(.12, .3), rnd.uniform(.25, .6)) for _ in range(4)], [(rnd.uniform(0, 6.28), rnd.uniform(.12, .3), rnd.uniform(.25, .6)) for _ in range(3)])
for z in zs:
    row = []
    for j in range(SIDES):
        a = 2 * math.pi * j / SIDES; r = R0
        e = 0 if z < .05 else 1 if z > L0 - .05 else None
        if e is not None:
            dz = z if e == 0 else L0 - z; cham = {0: .016, .012: .002, .03: 0}.get(round(dz, 3), 0); c = chip(a, ENDS[e]) * (1 if dz < .02 else .45 if dz < .04 else 0); r = R0 - cham - .032 * c
            zz = z + (.022 * c if e == 0 else -.022 * c) * (1 if dz < .02 else .5)
        else: zz = z
        row.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, zz)))
    rings.append(row)
for a, b in zip(rings, rings[1:]):
    for j in range(SIDES): bm.faces.new((a[j], a[(j + 1) % SIDES], b[(j + 1) % SIDES], b[j]))
for row, rev in ((rings[0], True), (rings[-1], False)):
    c = bm.verts.new((0, 0, row[0].co.z - (0 if rev else 0)));
    for j in range(SIDES): bm.faces.new((row[(j + 1) % SIDES], row[j], c) if rev else (row[j], row[(j + 1) % SIDES], c))
uv = bm.loops.layers.uv.new("UVMap")
for f in bm.faces:
    for lp in f.loops: x, y, z = lp.vert.co; lp[uv].uv = ((math.atan2(y, x) / (2 * math.pi)) % 1, z / L0)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Yeouibong"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = .05 < p.center.z < L0 - .05
pole = bpy.data.objects.new("Yeouibong", me); S.collection.objects.link(pole)
pole.data.shade_auto_smooth(angle=math.radians(50)) if hasattr(pole.data, "shade_auto_smooth") else None
print("tris", sum(len(p.vertices) - 2 for p in me.polygons))
# ------------------------------------------------------------------ rig
arm = bpy.data.armatures.new("YeouiRig"); rig = bpy.data.objects.new("YeouiRig", arm); S.collection.objects.link(rig); bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode="EDIT"); eb = arm.edit_bones
root = eb.new("Root"); root.head, root.tail = (0, 0, -.4), (0, 0, -.1)
for i in range(NB + 1):
    b = eb.new(f"B{i}"); z = L0 * i / NB; b.head, b.tail = (0, 0, z), (0, 0, z + .25); b.parent = root; b.use_deform = True
root.use_deform = False
bpy.ops.object.mode_set(mode="OBJECT")
for i in range(NB + 1): pole.vertex_groups.new(name=f"B{i}")
for v in me.vertices:
    z = v.co.z
    if z < .05: pole.vertex_groups["B0"].add([v.index], 1, "REPLACE"); continue
    if z > L0 - .05: pole.vertex_groups[f"B{NB}"].add([v.index], 1, "REPLACE"); continue
    s = z / L0 * NB; i = min(int(s), NB - 1); k = s - i
    pole.vertex_groups[f"B{i}"].add([v.index], 1 - k, "REPLACE")
    if k > 0: pole.vertex_groups[f"B{i + 1}"].add([v.index], k, "REPLACE")
pole.parent = rig; md = pole.modifiers.new("Rig", "ARMATURE"); md.object = rig
rig["Length"] = L0; rig["Width"] = 1.0; rig["Anchor"] = 0.0
for k, (lo, hi) in {"Length": (.5, 200.0), "Width": (.05, 20.0), "Anchor": (0.0, 1.0)}.items():
    ui = rig.id_properties_ui(k); ui.update(min=lo, max=hi, soft_min=lo, soft_max=min(hi, 60))
def var(d, name, prop):
    v = d.variables.new(); v.name = name; v.type = "SINGLE_PROP"; v.targets[0].id = rig; v.targets[0].data_path = f'["{prop}"]'
for i in range(NB + 1):
    pb = rig.pose.bones[f"B{i}"]
    d = pb.driver_add("location", 1).driver; d.type = "SCRIPTED"; var(d, "L", "Length"); var(d, "a", "Anchor")
    d.expression = f"({i / NB} - a) * (L - {L0})"   # bone Y = the pole's axis
    for ax in (0, 2):
        d = pb.driver_add("scale", ax).driver; d.type = "SCRIPTED"; var(d, "w", "Width"); d.expression = "w"
# ------------------------------------------------------------------ concrete: clean, light grey, fine aggregate, pores, tiny chips
m = bpy.data.materials.new("Concrete"); m.use_nodes = True; nt = m.node_tree; Lk = nt.links; bsdf = nt.nodes["Principled BSDF"]
def n(t, **k):
    x = nt.nodes.new(t)
    for a, b in k.items():
        if a in x.inputs: x.inputs[a].default_value = b
        else: setattr(x, a, b)
    return x
tc = n("ShaderNodeTexCoord"); tc.object = rig.pose and rig  # placeholder, replaced below by the Root empty
anchor = bpy.data.objects.new("ConcreteSpace", None); S.collection.objects.link(anchor); anchor.parent = rig; anchor.parent_type = "BONE"; anchor.parent_bone = "Root"; anchor.matrix_parent_inverse.identity(); anchor.location = (0, -.3, 0); tc.object = anchor
co = tc.outputs["Object"]
mott = n("ShaderNodeTexNoise", Scale=3.5, Detail=8, Roughness=.6); Lk.new(co, mott.inputs["Vector"])
fine = n("ShaderNodeTexNoise", Scale=38, Detail=4); Lk.new(co, fine.inputs["Vector"])
agg = n("ShaderNodeTexVoronoi", Scale=520, Randomness=1); Lk.new(co, agg.inputs["Vector"])
pore = n("ShaderNodeTexVoronoi", Scale=75, Randomness=1, feature="F1"); Lk.new(co, pore.inputs["Vector"])
chp = n("ShaderNodeTexVoronoi", Scale=16, Randomness=1); Lk.new(co, chp.inputs["Vector"])
def ramp(src, pts, out="Color"):
    r = n("ShaderNodeValToRGB"); e = r.color_ramp.elements
    e[0].position, e[0].color = pts[0][0], pts[0][1]; e[1].position, e[1].color = pts[-1][0], pts[-1][1]
    for p, c in pts[1:-1]: x = e.new(p); x.color = c
    Lk.new(src, r.inputs[0]); return r
g = lambda v: (v, v * .995, v * .975, 1)
base = ramp(mott.outputs["Fac"], [(.30, g(.17)), (.55, g(.21)), (.75, g(.25))])
speck = ramp(agg.outputs["Color"], [(.0, g(.07)), (.5, g(.21)), (1, g(.40))])
mixa = n("ShaderNodeMix", data_type="RGBA", blend_type="MIX"); mixa.inputs["Factor"].default_value = .20; Lk.new(base.outputs[0], mixa.inputs["A"]); Lk.new(speck.outputs[0], mixa.inputs["B"])
pmask = ramp(pore.outputs["Distance"], [(.05, g(1)), (.075, g(0))])                       # 1 inside a pore
chm = n("ShaderNodeMath", operation="LESS_THAN"); chm.inputs[1].default_value = .05; Lk.new(chp.outputs["Distance"], chm.inputs[0])  # rare chip
chs = n("ShaderNodeTexNoise", Scale=60, Detail=3); Lk.new(co, chs.inputs["Vector"])
chip_m = n("ShaderNodeMath", operation="MULTIPLY"); Lk.new(chm.outputs[0], chip_m.inputs[0]); Lk.new(chs.outputs["Fac"], chip_m.inputs[1])
chipr = ramp(chip_m.outputs[0], [(.35, g(0)), (.45, g(1))])
mixp = n("ShaderNodeMix", data_type="RGBA"); mixp.inputs["B"].default_value = g(.06); Lk.new(mixa.outputs["Result"], mixp.inputs["A"]); Lk.new(pmask.outputs[0], mixp.inputs["Factor"])
mixc = n("ShaderNodeMix", data_type="RGBA"); mixc.inputs["B"].default_value = g(.33); Lk.new(mixp.outputs["Result"], mixc.inputs["A"]); Lk.new(chipr.outputs[0], mixc.inputs["Factor"])
Lk.new(mixc.outputs["Result"], bsdf.inputs["Base Color"])
rough = ramp(fine.outputs["Fac"], [(.3, g(.55)), (.7, g(.78))]); Lk.new(rough.outputs[0], bsdf.inputs["Roughness"])
h = n("ShaderNodeMath", operation="ADD"); Lk.new(fine.outputs["Fac"], h.inputs[0]); hp = n("ShaderNodeMath", operation="MULTIPLY", ); hp.inputs[1].default_value = -1.2; Lk.new(pmask.outputs[0], hp.inputs[0]); Lk.new(hp.outputs[0], h.inputs[1])
h2 = n("ShaderNodeMath", operation="MULTIPLY_ADD"); h2.inputs[1].default_value = -1.6; Lk.new(chipr.outputs[0], h2.inputs[0]); Lk.new(h.outputs[0], h2.inputs[2])
bp = n("ShaderNodeBump", Strength=.45, Distance=.006); Lk.new(h2.outputs[0], bp.inputs["Height"]); Lk.new(bp.outputs[0], bsdf.inputs["Normal"])
me.materials.append(m)
# ------------------------------------------------------------------ scale figure (plain R15 blocks) + ground
def boxo(name, size, loc, col, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot); o = bpy.context.object; o.name = name; o.scale = size
    bv = o.modifiers.new("b", "BEVEL"); bv.width = .06; bv.segments = 3
    mm = bpy.data.materials.new(name); mm.use_nodes = True; mm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*col, 1); mm.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = .8; o.data.materials.append(mm); return o
FIG = []
SK, SH, PA = (.40, .30, .24), (.62, .62, .64), (.13, .20, .42)
for nm, sz, lc, c in (("Torso", (2, 1, 2), (0, 0, 3), SH), ("Head", (1.15, 1.1, 1.15), (0, 0, 4.62), SK), ("LegL", (1, 1, 2), (-.5, 0, 1), PA), ("LegR", (1, 1, 2), (.5, 0, 1), PA), ("ArmL", (1, 1, 2), (-1.5, 0, 3), SK)):
    FIG.append(boxo(nm, sz, lc, c))
FIG.append(boxo("ArmR", (1, 1, 2), (1.62, -.05, 3.62), SK, (0, math.radians(-12), 0)))
bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0)); gnd = bpy.context.object
gm = bpy.data.materials.new("Ground"); gm.use_nodes = True; gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.30, .26, .21, 1); gm.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = .95; gnd.data.materials.append(gm)
# ------------------------------------------------------------------ light, camera
w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; bg = w.node_tree.nodes["Background"]; bg.inputs[0].default_value = (.55, .68, .85, 1); bg.inputs[1].default_value = .8
sun = bpy.data.lights.new("sun", "SUN"); sun.energy = 2.6; sun.angle = math.radians(3); so = bpy.data.objects.new("sun", sun); S.collection.objects.link(so); so.rotation_euler = (math.radians(50), 0, math.radians(35))
fill = bpy.data.lights.new("fill", "AREA"); fill.energy = 900; fill.size = 10; fo = bpy.data.objects.new("fill", fill); S.collection.objects.link(fo); fo.location = (-9, -7, 6); fo.rotation_euler = (V((0, 0, 3)) - V(fo.location)).to_track_quat("-Z", "Y").to_euler()
cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C
S.view_settings.view_transform = "AgX"; S.view_settings.look = "AgX - Base Contrast"
def aim(loc, tgt, lens): cam.lens = lens; C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler()
def setp(L=None, W=None, Anc=None):
    if L is not None: rig["Length"] = L
    if W is not None: rig["Width"] = W
    if Anc is not None: rig["Anchor"] = Anc
    rig.update_tag(); bpy.context.view_layer.update()
def cycles(samples):
    S.render.engine = "CYCLES"; S.cycles.samples = samples; S.cycles.use_denoising = True
    try:
        pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
        for d in pr.devices: d.use = d.type == "OPTIX"
        S.cycles.device = "GPU"
    except Exception as e: print(e)
def shot(name, res, **pose):
    S.render.resolution_x, S.render.resolution_y = res; S.render.filepath = os.path.join(RD, name + ".png"); bpy.ops.render.render(write_still=True); print("DONE", name)
rig.location = (2.15, -.05, 0); X0 = 2.15   # beside the figure's raised right hand
if "stills" in A:
    cycles(48 if draft else 200); k = .5 if draft else 1
    setp(7, 1, 0); aim((5.2, -13.5, 3.2), (1.1, 0, 3.6), 40); shot("hero", (int(1200 * k), int(1500 * k)))
    for o in FIG + [gnd]: o.hide_render = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (.36, .37, .38, 1)
    aim((X0 + 1.4, -2.2, 3.9), (X0, 0, 3.6), 60); shot("surface", (int(1400 * k), int(1000 * k)))
    aim((X0 + .6, -.85, 7.35), (X0, 0, 6.97), 60); shot("tip", (int(1000 * k), int(1000 * k)))
    aim((X0 + .65, -.9, .45), (X0, 0, .06), 60); shot("base", (int(1000 * k), int(1000 * k)))
    for o in FIG + [gnd]: o.hide_render = False
    w.node_tree.nodes["Background"].inputs[0].default_value = (.55, .68, .85, 1)
    for nm, L, W_, tgt, d in (("wide", 7, 3, 3.6, 15), ("narrow", 7, .4, 3.6, 15), ("long", 20, 1, 9.5, 34), ("short", 3, 1, 2.8, 13)):
        setp(L, W_, 0); aim((1.1 + d * .3, -d, tgt + .6), (1.1, 0, tgt), 40); shot(nm, (int(900 * k), int(1100 * k)))
    setp(7, 1, 0)
# ------------------------------------------------------------------ the demo animation (12 s, 24 fps)
FPS = 24; S.render.fps = FPS
def key(f, L=None, W=None, Anc=None, interp="BEZIER"):
    for p, v in (("Length", L), ("Width", W), ("Anchor", Anc)):
        if v is not None: rig[p] = v; rig.keyframe_insert(f'["{p}"]', frame=f)
T = lambda s: int(round(s * FPS)) + 1
key(T(0), 7, 1, 0); key(T(.8), 7, 1, 0)
key(T(1.15), 31, 1, 0); key(T(1.32), 27.5); key(T(1.5), 28.6); key(T(1.7), 28)      # shoots up, overshoots, settles
key(T(2.6), 28); key(T(2.85), 6.4); key(T(2.98), 7.2); key(T(3.15), 7)               # snaps back
key(T(3.8), 7, 1); key(T(4.35), None, 3.4); key(T(4.5), None, 2.9); key(T(4.65), None, 3.05); key(T(5.4), None, 3.05)  # widens
key(T(5.75), None, .40); key(T(5.9), None, .52); key(T(6.0), None, .45); key(T(6.7), None, .45)                      # thins out
key(T(7.0), None, 1)
key(T(7.6), 7, None, 0); key(T(7.61), None, None, .5)                                                                  # grow from the middle
key(T(8.1), 2.6); key(T(8.25), 3.0); key(T(8.4), 2.8); key(T(9.0), 2.8)                                                 # shortens
key(T(9.25), 19); key(T(9.4), 17.4); key(T(9.55), 18); key(T(10.6), 18); key(T(10.95), 6.6); key(T(11.1), 7.2); key(T(11.25), 7); key(T(11.4), None, None, .5); key(T(11.41), None, None, 0); key(T(12.5), 7)
if rig.animation_data and rig.animation_data.action:
    act = rig.animation_data.action
    fcs = act.fcurves if hasattr(act, "fcurves") else [fc for lay in act.layers for st in lay.strips for cb in st.channelbags for fc in cb.fcurves]
    for fc in fcs:
        for kp in fc.keyframe_points:
            kp.interpolation = "CONSTANT" if "Anchor" in fc.data_path else "BEZIER"; kp.handle_left_type = kp.handle_right_type = "AUTO_CLAMPED"
S.frame_start, S.frame_end = 1, T(12.5)
# camera: close, pulls back and up while long
CK = [(0, (8.5, -15.5, 4.2), (1.4, 0, 3.4), 40), (.9, (8.5, -15.5, 4.2), (1.4, 0, 3.4), 40), (1.6, (13, -40, 15), (1.8, 0, 14), 40), (2.6, (13, -40, 15), (1.8, 0, 14), 40), (3.3, (6.2, -11.5, 3.9), (1.6, 0, 3.4), 40),
      (6.9, (6.2, -11.5, 3.9), (1.6, 0, 3.4), 40), (7.4, (8.5, -15.5, 4.2), (1.4, 0, 3.4), 40), (9.1, (8.5, -15.5, 4.2), (1.4, 0, 3.4), 40), (9.6, (11, -29, 8), (1.8, 0, 6.5), 40), (10.7, (11, -29, 8), (1.8, 0, 6.5), 40), (11.4, (8.5, -15.5, 4.2), (1.4, 0, 3.4), 40)]
for s, loc, tgt, lens in CK:
    aim(loc, tgt, lens); C.keyframe_insert("location", frame=T(s)); C.keyframe_insert("rotation_euler", frame=T(s))
if "anim" in A:
    S.render.engine = "BLENDER_EEVEE"
    try: S.eevee.taa_render_samples = 24 if draft else 64; S.eevee.use_raytracing = True
    except Exception as e: print(e)
    S.render.resolution_x, S.render.resolution_y = (480, 600) if draft else (864, 1080)
    S.render.image_settings.file_format = "JPEG"; S.render.image_settings.quality = 92
    S.render.filepath = os.path.join(RD, "anim", "f_"); bpy.ops.render.render(animation=True); print("ANIM DONE")
S.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "Yeouibong.blend"))
if "export" in A:
    bpy.ops.object.select_all(action="DESELECT"); pole.select_set(True); rig.select_set(True); bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.fbx(filepath=os.path.join(HERE, "Yeouibong.fbx"), use_selection=True, object_types={"ARMATURE", "MESH"}, add_leaf_bones=False, bake_anim=False, apply_scale_options="FBX_SCALE_ALL")
