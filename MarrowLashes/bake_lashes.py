"""blender -b MarrowLashes.blend -P bake_lashes.py : one shared 1024 set for the four tendrils, one 512 set for the root; skinned GLB export"""
import bpy, math, os, json
from mathutils import Vector as V, Matrix as M
HERE = os.path.dirname(os.path.abspath(__file__)); S = bpy.context.scene; VL = bpy.context.view_layer
os.makedirs(os.path.join(HERE, "textures"), exist_ok=True); os.makedirs(os.path.join(HERE, "export"), exist_ok=True)
S.render.engine = "CYCLES"; S.cycles.samples = 32; S.cycles.use_denoising = False
try:
    pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
    for d in pr.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
N = ["UR", "UL", "LR", "LL"]; OB = {n: bpy.data.objects[n] for n in N}; AR = {n: bpy.data.objects[n + "_Rig"] for n in N}
def only(*obs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True)
    VL.objects.active = obs[0]
for n in N:                                            # back to the straight bind pose
    for pb in AR[n].pose.bones: pb.matrix_basis = M()
VL.update()
# ---------------------------------------------------------------- UV
ur = OB["UR"]; only(ur); me = ur.data; me.uv_layers.new(name="Bake"); me.uv_layers.active = me.uv_layers["Bake"]
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="DESELECT"); ur.active_material_index = 1; bpy.ops.object.material_slot_select()
bpy.ops.uv.smart_project(angle_limit=math.radians(50), island_margin=.004); bpy.ops.object.mode_set(mode="OBJECT")
uv0, uv1 = me.uv_layers["UVMap"].data, me.uv_layers["Bake"].data; UV = {}
for p in me.polygons:
    for li in p.loop_indices:
        if p.material_index == 1: u, v = uv1[li].uv; w = (.508 + u * .486, .006 + v * .988)
        elif len(p.vertices) > 4: w = (.25, .5)
        else: u, v = uv0[li].uv; w = (.006 + u * .488, .006 + v / 4 * .988)
        UV[p.index, me.loops[li].vertex_index, ] = w; uv1[li].uv = w
for n in N[1:]:
    m = OB[n].data; l = m.uv_layers.new(name="Bake").data; assert len(m.polygons) == len(me.polygons)
    for p in m.polygons:
        src = {}
        for li in me.polygons[p.index].loop_indices: src[me.loops[li].vertex_index] = uv1[li].uv.copy()
        for li in p.loop_indices: l[li].uv = src[m.loops[li].vertex_index]
# ---------------------------------------------------------------- root: one low mesh
roots = [bpy.data.objects["Spine"]] + [o for o in S.objects if o.name.startswith("Torus")]
only(*roots); bpy.ops.object.convert(target="MESH"); only(*roots); bpy.ops.object.join(); root = VL.objects.active; root.name = root.data.name = "Root"
tr = sum(len(p.vertices) - 2 for p in root.data.polygons); d = root.modifiers.new("d", "DECIMATE"); d.ratio = min(1, 3400 / tr); only(root); bpy.ops.object.convert(target="MESH")
root.data.materials.clear(); root.data.materials.append(bpy.data.materials["Bone"])
for p in root.data.polygons: p.material_index = 0; p.use_smooth = True
for l in list(root.data.uv_layers): root.data.uv_layers.remove(l)
root.data.uv_layers.new(name="Bake"); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=.006); bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
print("BAKE root tris", tr, "->", sum(len(p.vertices) - 2 for p in root.data.polygons))
# ---------------------------------------------------------------- bake
for n in N: OB[n].data.uv_layers.active = OB[n].data.uv_layers["Bake"]
MUS, BON = bpy.data.materials["Muscle"], bpy.data.materials["Bone"]; INFO = {}
for m in (MUS, BON):
    nt = m.node_tree; n, l = nt.nodes, nt.links; bs = n["Principled BSDF"]; base = bs.inputs["Base Color"].links[0].from_socket
    for x in n:
        if x.type == "UVMAP": x.uv_map = "UVMap"
    vein = None
    if m is MUS:
        em = bs.inputs["Emission Strength"].links[0].from_node; vein = em.inputs[0].links[0].from_socket
        mx = n.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.inputs["B"].default_value = (.85, .022, .035, 1); l.new(base, mx.inputs["A"]); l.new(vein, mx.inputs["Factor"]); base = mx.outputs["Result"]
        l.remove(bs.inputs["Emission Strength"].links[0]); bs.inputs["Emission Strength"].default_value = 0
    e = n.new("ShaderNodeEmission"); t = n.new("ShaderNodeTexImage"); n.active = t
    INFO[m] = dict(e=e, t=t, out=next(x for x in n if x.type == "OUTPUT_MATERIAL"), bs=bs, l=l, base=base, vein=vein, rough=bs.inputs["Roughness"].default_value)
def wire(m, k):
    i = INFO[m]; c = i["e"].inputs["Color"]
    if k == "Normal": i["l"].new(i["bs"].outputs[0], i["out"].inputs[0]); return
    for x in list(c.links): i["l"].remove(x)
    if k == "Color": i["l"].new(i["base"], c)
    elif k == "Rough": c.default_value = (i["rough"],) * 3 + (1,)
    elif i["vein"]: i["l"].new(i["vein"], c)
    else: c.default_value = (0, 0, 0, 1)
    i["l"].new(i["e"].outputs[0], i["out"].inputs[0])
TEX = {}
def bake(tag, ob, kinds, res, ship):
    only(ob)
    for k in kinds:
        im = bpy.data.images.new(tag + k, res, res); im.colorspace_settings.name = "sRGB" if k == "Color" else "Non-Color"
        for m in INFO: wire(m, k); INFO[m]["t"].image = im
        bpy.ops.object.bake(type="NORMAL" if k == "Normal" else "EMIT", use_clear=True, margin=10)
        im.scale(ship, ship); im.filepath_raw = os.path.join(HERE, "textures", "Lash_%s_%s.png" % (tag, k)); im.file_format = "PNG"; im.save(); TEX[tag, k] = im; print("BAKED", tag, k)
for n in N: OB[n].hide_render = n != "UR"
bake("Tendril", ur, ("Color", "Normal", "Rough", "Emit"), 2048, 1024); bake("Root", root, ("Color", "Normal"), 1024, 512)
# ---------------------------------------------------------------- baked materials, export
def mat(tag):
    m = bpy.data.materials.new("Lash_" + tag); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links; bs = n["Principled BSDF"]
    def t(k): x = n.new("ShaderNodeTexImage"); x.image = TEX[tag, k]; return x.outputs[0]
    l.new(t("Color"), bs.inputs["Base Color"]); nm = n.new("ShaderNodeNormalMap"); l.new(t("Normal"), nm.inputs["Color"]); l.new(nm.outputs[0], bs.inputs["Normal"])
    if (tag, "Rough") in TEX: l.new(t("Rough"), bs.inputs["Roughness"])
    else: bs.inputs["Roughness"].default_value = .45
    return m
MT, MR = mat("Tendril"), mat("Root")
for n in N:
    o = OB[n]; o.hide_render = False; o.data.materials.clear(); o.data.materials.append(MT)
    for p in o.data.polygons: p.material_index = 0
    o.data.uv_layers.remove(o.data.uv_layers["UVMap"])
    for a in [a.name for a in o.data.attributes if a.name in ("mask", "s", "rigid")]: o.data.attributes.remove(o.data.attributes[a])
root.data.materials.clear(); root.data.materials.append(MR)
for p in root.data.polygons: p.material_index = 0
BACK, GZ = -.5, -.54
root.data.transform(M.Translation((0, -BACK, -GZ)))     # root origin = the middle of the lower back
for i, n in enumerate(N): AR[n].location = (3 + i * 2.5, 0, 0)
VL.update(); only(root, *[OB[n] for n in N], *[AR[n] for n in N])
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "export", "MarrowLashes.glb"), export_format="GLB", use_selection=True, export_apply=False, export_yup=True, export_skins=True, export_animations=False, export_tangents=True, export_influence_nb=4)
print("BAKE exported", {n: sum(len(p.vertices) - 2 for p in OB[n].data.polygons) for n in N})
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "MarrowLashes_game.blend"))
