"""blender -b Mask.blend -P bake_mask.py : one 1024 atlas (colour, normal, roughness) and Mask.glb"""
import bpy, os, math
HERE = os.path.dirname(os.path.abspath(__file__)); S = bpy.context.scene; VL = bpy.context.view_layer; S.render.engine = "CYCLES"; S.cycles.samples = 32; S.cycles.use_denoising = False
for d in ("textures", "export"): os.makedirs(os.path.join(HERE, d), exist_ok=True)
LOW = [bpy.data.objects[n] for n in ("Shell", "Teeth", "Gums", "Straps", "Steel")]; HI = [bpy.data.objects[n] for n in ("Stitch", "Cord", "CordStitch")]
ROUGH = {"Leather": .42, "Gum": .24, "Tooth": .22, "Steel": .3, "Thread": .7}
for n in ("Head", "Eye"): bpy.data.objects[n].hide_render = True
def only(*o):
    bpy.ops.object.select_all(action="DESELECT")
    for x in o: x.select_set(True)
    VL.objects.active = o[0]
hi = {}
for o in LOW:
    h = o.copy(); h.data = o.data.copy(); S.collection.objects.link(h); hi[o.name] = h
    if o.name == "Shell": m = h.modifiers.new("s", "SUBSURF"); m.levels = m.render_levels = 2
    o.data.uv_layers.new(name="UVMap")
only(*LOW); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=.004); bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(margin=.004); bpy.ops.object.mode_set(mode="OBJECT")
bm_ = bpy.data.materials.new("Mask"); bm_.use_nodes = True; nt = bm_.node_tree; t = nt.nodes.new("ShaderNodeTexImage"); nt.nodes.active = t
for o in LOW: o.data.materials.clear(); o.data.materials.append(bm_); o.hide_render = False
mats = [bpy.data.materials[n] for n in ROUGH]; keep = {}
for m in mats:
    n = m.node_tree; b = n.nodes["Principled BSDF"]; out = next(x for x in n.nodes if x.type == "OUTPUT_MATERIAL"); e = n.nodes.new("ShaderNodeEmission"); keep[m.name] = (n, b, out, e)
IM = {}
for k in ("Color", "Normal", "Rough"):
    im = bpy.data.images.new("Mask_" + k, 1024, 1024); im.colorspace_settings.name = "sRGB" if k == "Color" else "Non-Color"; t.image = im; IM[k] = im
    for name, (n, b, out, e) in keep.items():
        if k == "Color": n.links.new(b.inputs["Base Color"].links[0].from_socket, e.inputs[0]); n.links.new(e.outputs[0], out.inputs[0])
        elif k == "Normal": n.links.new(b.outputs[0], out.inputs[0])
        else:
            for l in list(e.inputs[0].links): n.links.remove(l)
            e.inputs[0].default_value = (ROUGH[name],) * 3 + (1,); n.links.new(e.outputs[0], out.inputs[0])
    for i, o in enumerate(LOW):
        for x in LOW + list(hi.values()) + HI: x.hide_render = True
        src = [hi[o.name]] + (HI if o.name == "Shell" else [])
        if k == "Color" :   # the neighbours darken the creases
            for x in hi.values(): x.hide_render = False
        for x in src + [o]: x.hide_render = False
        bpy.ops.object.select_all(action="DESELECT")
        for x in src: x.select_set(True)
        o.select_set(True); VL.objects.active = o
        bpy.ops.object.bake(type="NORMAL" if k == "Normal" else "EMIT", use_selected_to_active=True, cage_extrusion=.03 if o.name == "Shell" else .004, max_ray_distance=.06 if o.name == "Shell" else .012, use_clear=(i == 0), margin=6)
    im.filepath_raw = os.path.join(HERE, "textures", "Mask_%s.png" % k); im.file_format = "PNG"; im.save(); print("BAKE", k)
for x in list(hi.values()) + HI: bpy.data.objects.remove(x)
b = nt.nodes["Principled BSDF"]; nt.links.new(t.outputs[0], b.inputs["Base Color"]); t.image = IM["Color"]
t2 = nt.nodes.new("ShaderNodeTexImage"); t2.image = IM["Normal"]; nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(t2.outputs[0], nm.inputs["Color"]); nt.links.new(nm.outputs[0], b.inputs["Normal"])
t3 = nt.nodes.new("ShaderNodeTexImage"); t3.image = IM["Rough"]; nt.links.new(t3.outputs[0], b.inputs["Roughness"])
for o in LOW: o.hide_render = False
only(*LOW); bpy.ops.object.join(); o = VL.objects.active; o.name = "Mask"; o.data.name = "Mask"
lo = [min(v.co[k] for v in o.data.vertices) for k in range(3)]; hi_ = [max(v.co[k] for v in o.data.vertices) for k in range(3)]; print("BAKE centre (x, y, z blender)", [round((a + c) / 2, 4) for a, c in zip(lo, hi_)], "size", [round(c - a, 4) for a, c in zip(lo, hi_)])
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "export", "Mask.glb"), export_format="GLB", use_selection=True, export_apply=True, export_yup=True)
bpy.data.objects["Head"].hide_render = bpy.data.objects["Eye"].hide_render = False; S.cycles.use_denoising = True; cam = S.camera
from mathutils import Vector as V
for n, p in (("baked", (-1.6, 3.8, .3)), ("baked2", (1.8, 3.4, 0))):
    cam.location = p; cam.rotation_euler = (V((0, 0, -.05)) - V(p)).to_track_quat("-Z", "Y").to_euler(); S.render.filepath = os.path.join(HERE, "renders", n + ".jpg"); bpy.ops.render.render(write_still=True)
