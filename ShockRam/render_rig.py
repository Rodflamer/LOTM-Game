"""blender -b ShockRam_rigged.blend -P render_rig.py"""
import bpy, os
from mathutils import Vector as V
HERE = os.path.dirname(os.path.abspath(__file__)); S = bpy.context.scene; A = bpy.data.objects["ShockRam_Rig_R"]; C = A.pose.bones["CTRL"]
for o in S.objects:
    if o.type == "MESH" and not o.name.startswith("R_"): o.hide_render = True
S.render.engine = "CYCLES"; S.cycles.samples = 48; S.cycles.use_denoising = True
try:
    p = bpy.context.preferences.addons["cycles"].preferences; p.compute_device_type = "OPTIX"; p.get_devices()
    for d in p.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
S.render.resolution_x, S.render.resolution_y = 960, 960; S.view_settings.view_transform = "AgX"; S.view_settings.look = "AgX - Medium High Contrast"
w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.20, .22, .26, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .6
c = V((1.6, -.2, -.95))
for loc, e in (((5, 6, 4), 520), ((-5, 5, 3), 340), ((3, -6, 4), 420), ((6, -1, 0), 220), ((0, 3, -6), 200)):
    d = bpy.data.lights.new("l", "AREA"); d.energy = e; d.size = 3; o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc; o.rotation_euler = (c - V(loc)).to_track_quat("-Z", "Y").to_euler()
cam = bpy.data.cameras.new("c"); K = bpy.data.objects.new("c", cam); S.collection.objects.link(K); S.camera = K; cam.lens = 85
DEF = {k: C[k] for k in C.keys()}
for n, kw, off in (("flat", dict(fist=-1), (4.6, 5.4, 1.4)), ("rest", {}, (4.6, 5.4, 1.4)), ("fist", dict(fist=1), (4.6, 5.4, 1.4)), ("palm", dict(fist=1), (-5.6, 4.6, -.6)), ("ram", dict(fist=1, ram=1), (5.4, -4.6, .4)), ("latch", dict(open=.35), (6.6, 1.2, 2.2)), ("open", dict(open=1), (6.0, 1.2, 4.0)), ("charge", dict(charge=3), (6.6, 1.2, 1.2))):
    for k, v in DEF.items(): C[k] = v
    for k, v in kw.items(): C[k] = float(v)
    A.update_tag(); bpy.context.view_layer.update(); S.frame_set(S.frame_current)
    t = c + V((0, 0, -.35 if n == "ram" else 0)); K.location = t + V(off) * 1.0; K.rotation_euler = (-V(off)).to_track_quat("-Z", "Y").to_euler()
    S.render.filepath = os.path.join(HERE, "renders", "p_%s.png" % n); bpy.ops.render.render(write_still=True)
