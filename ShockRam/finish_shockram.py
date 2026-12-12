"""blender -b ShockRam.blend -P finish_shockram.py : join per piece, fit to R15, UV, bake, mirror, export."""
import bpy, math, json, os
from mathutils import Vector as V, Matrix as M
HERE = os.path.dirname(os.path.abspath(__file__)); S = bpy.context.scene; VL = bpy.context.view_layer
W, FY, HY, DY, YW = .76, .40, .60, .60, 1.10            # width, forearm, hand, drum scales; gauntlet y of the wrist
EL = .02; WR = EL - (YW + 1.75) * FY                    # Roblox Y of the elbow end / of the wrist (character space)
DSET = ("Drum", "DrumMount", "Ram1", "Ram2", "Ram3"); DA = .64
def ymap(y, piece):
    if piece in DSET: return (DA - YW) * FY + (y - DA) * DY
    return (y - YW) * (FY if y < YW else HY)
def fit(p, piece=""):                                   # gauntlet -> Roblox character space (right arm, x = 1.5)
    return V((1.5 + p[2] * W, WR - ymap(p[1], piece), p[0] * W))
def b(r): return V((r[0], -r[2], r[1]))                 # Roblox -> Blender world
J = json.load(open(os.path.join(HERE, "audit.json")))["joints"]
P = {}
for o in [o for o in S.objects if "piece" in o]: P.setdefault(o["piece"], []).append(o)
OB = {}
for name, obs in P.items():
    for o in obs:
        for v in o.data.vertices: v.co = b(fit(v.co, name))
        o.modifiers.clear()
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True)
    VL.objects.active = obs[0]; bpy.ops.object.join(); o = VL.objects.active; o.name = o.data.name = name
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT")
    for f in o.data.polygons: f.use_smooth = True
    o.data.set_sharp_from_angle(angle=math.radians(34)); OB[name] = o
SHARE = {**{"Coil%d" % k: "Coil1" for k in range(2, 9)}, "Ram2": "Ram1", "Ram3": "Ram1"}
A = [n for n in OB if n.startswith(("Shell", "Coil")) or n in ("Keel", "Latches", "Sleeve")]
SETS = {"Arm": A, "Hand": [n for n in OB if n not in A]}
# ---- UV
for st, names in SETS.items():
    un = [OB[n] for n in names if n not in SHARE]
    bpy.ops.object.select_all(action="DESELECT")
    for o in un: o.data.uv_layers.new(name="UVMap"); o.select_set(True)
    VL.objects.active = un[0]; bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(40), island_margin=.002)
    bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(margin=.0025, rotate=True); bpy.ops.object.mode_set(mode="OBJECT")
for n, src in SHARE.items():
    u = OB[n].data.uv_layers.new(name="UVMap"); q = OB[src].data
    assert len(q.loops) == len(OB[n].data.loops), n
    for i, d in enumerate(q.uv_layers["UVMap"].data): u.data[i].uv = d.uv
# ---- bake (straight from the materials; rounded edges come from the Bevel node, so no projection misses)
S.render.engine = "CYCLES"; S.cycles.samples = 32; S.cycles.use_denoising = False
try:
    pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
    for d in pr.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
RES = 2048
mats = {m for o in OB.values() for m in o.data.materials}; INFO = {}
for m in mats:
    nt = m.node_tree; n, l = nt.nodes, nt.links; bs = n["Principled BSDF"]
    for x in n:
        if x.type == "BEVEL": x.inputs["Radius"].default_value = .018
        if x.type == "TEX_NOISE": x.inputs["Scale"].default_value *= 1.4
    def src(i):
        s = bs.inputs[i]; return s.links[0].from_socket if s.is_linked else None
    def val(i):
        d = bs.inputs[i].default_value
        return tuple(d) if hasattr(d, "__len__") else (d, d, d, 1)
    bv = n.new("ShaderNodeBevel"); bv.samples = 12; bv.inputs["Radius"].default_value = .011
    if m.name != "Volt": l.new(bv.outputs[0], bs.inputs["Normal"])
    ao = n.new("ShaderNodeAmbientOcclusion"); ao.only_local = True; ao.samples = 16; ao.inputs["Distance"].default_value = .10
    mul = n.new("ShaderNodeMix"); mul.data_type = "RGBA"; mul.blend_type = "MULTIPLY"; mul.inputs["Factor"].default_value = .75
    s = src("Base Color")
    if s: l.new(s, mul.inputs["A"])
    else: mul.inputs["A"].default_value = val("Base Color")
    l.new(ao.outputs["Color"], mul.inputs["B"])
    em = n.new("ShaderNodeEmission"); tx = n.new("ShaderNodeTexImage"); n.active = tx
    out = next(x for x in n if x.type == "OUTPUT_MATERIAL")
    INFO[m] = dict(em=em, tx=tx, out=out, bs=bs, l=l, color=mul.outputs["Result"], rough=(src("Roughness"), val("Roughness")), metal=(src("Metallic"), val("Metallic")))
def wire(m, kind):
    i = INFO[m]; l = i["l"]
    if kind == "Normal": l.new(i["bs"].outputs[0], i["out"].inputs[0]); return
    e = i["em"].inputs["Color"]
    for k in list(e.links): l.remove(k)
    if kind == "Color":
        if m.name == "Volt": e.default_value = (.20, .07, .9, 1)
        else: l.new(i["color"], e)
    elif kind == "Emit": e.default_value = (1, 1, 1, 1) if m.name == "Volt" else (0, 0, 0, 1)
    else:
        s, v = i["rough" if kind == "Rough" else "metal"]
        if s: l.new(s, e)
        else: e.default_value = v
    l.new(i["em"].outputs[0], i["out"].inputs[0])
TEX = {}
for st, names in SETS.items():
    for kind in ("Color", "Normal", "Rough", "Metal", "Emit"):
        im = bpy.data.images.new(st + kind, RES, RES); im.colorspace_settings.name = "sRGB" if kind == "Color" else "Non-Color"
        for m in mats: wire(m, kind); INFO[m]["tx"].image = im
        bpy.ops.object.select_all(action="DESELECT")
        for n in names:
            if n not in SHARE: OB[n].select_set(True)
        VL.objects.active = OB[names[0]]
        bpy.ops.object.bake(type="NORMAL" if kind == "Normal" else "EMIT", use_clear=True, margin=8)
        im.scale(1024, 1024); im.filepath_raw = os.path.join(HERE, "textures", "ShockRam_%s_%s.png" % (st, kind)); im.file_format = "PNG"; im.save()
        TEX[st, kind] = im; print("BAKED", st, kind)
# ---- baked materials
for st, names in SETS.items():
    m = bpy.data.materials.new("ShockRam_" + st); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links; bs = n["Principled BSDF"]
    def t(k):
        x = n.new("ShaderNodeTexImage"); x.image = TEX[st, k]; return x.outputs["Color"]
    l.new(t("Color"), bs.inputs["Base Color"]); l.new(t("Rough"), bs.inputs["Roughness"]); l.new(t("Metal"), bs.inputs["Metallic"])
    nm = n.new("ShaderNodeNormalMap"); l.new(t("Normal"), nm.inputs["Color"]); l.new(nm.outputs[0], bs.inputs["Normal"])
    for nme in names:
        o = OB[nme]; o.data.materials.clear(); o.data.materials.append(m)
        for f in o.data.polygons: f.material_index = 0
# ---- origins, left copy
LEFT = {}
for n, o in list(OB.items()):
    c = sum((V(x) for x in o.bound_box), V()) / 8
    o.data.transform(M.Translation(-c)); o.matrix_world = M.Translation(c)
    q = o.copy(); q.data = o.data.copy(); q.data.transform(M.Scale(-1, 4, V((1, 0, 0)))); q.data.flip_normals()
    q.matrix_world = M.Translation((-c.x, c.y, c.z)); q.name = q.data.name = "L_" + n; S.collection.objects.link(q); LEFT[n] = q
    o.name = o.data.name = "R_" + n
# ---- joints, in character space (studs). Left = x negated
js = {}
for k, mt in J.items():
    mt = M(mt); js[k] = dict(pivot=list(fit(mt.translation)), axis=list((fit(mt @ V((.1, 0, 0))) - fit(mt.translation)).normalized()))
hx = lambda x, y, z: list(fit((x, y, z)))
for nm, x, z, ya in (("ShellRear", .34, -.52, -1), ("ShellCuff", .46, -.65, .6)):
    js[nm + "R_hinge"] = dict(pivot=hx(x, ya, z), axis=[0, -1, 0]); js[nm + "L_hinge"] = dict(pivot=hx(-x, ya, z), axis=[0, 1, 0])
js["Drum"] = dict(pivot=list(fit((1.62, DA, -.05), "Drum")), axis=[0, -1, 0], turn_deg=60, carried_by="ShellCuffR")
js["Rams"] = dict(direction=[0, -1, 0], stroke=1.15 * DY)
js["_info"] = dict(space="Roblox character space, HRP at 0,0,0, R15 rest pose, right arm; left = negate x", wrist_y=WR, elbow_end_y=EL, lower_arm_center=[1.50001, -.22407, 0], hide=["RightLowerArm", "RightHand"])
json.dump(js, open(os.path.join(HERE, "export", "joints_r15.json"), "w"), indent=1)
# ---- export
tri = lambda o: sum(len(f.vertices) - 2 for f in o.data.polygons)
for tag, d in (("R", OB), ("L", LEFT)):
    bpy.ops.object.select_all(action="DESELECT")
    for o in d.values(): o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "export", "ShockRam_%s.glb" % tag), export_format="GLB", use_selection=True, export_apply=True, export_yup=True, export_tangents=True)
    print("EXP", tag, len(d), sum(tri(o) for o in d.values()), "max", max((tri(o), n) for n, o in d.items()))
ds = [o.matrix_world @ V(c) for o in OB.values() for c in o.bound_box]
print("SIZE", [round(max(c[i] for c in ds) - min(c[i] for c in ds), 3) for i in range(3)])
bpy.ops.file.pack_all(); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "ShockRam_game.blend"))
