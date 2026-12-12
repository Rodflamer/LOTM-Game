"""blender -b ShockRam.blend -P render_shockram.py -- [draft] [view view ...]"""
import bpy, math, os, sys
from mathutils import Vector as V, Matrix as M
HERE = os.path.dirname(os.path.abspath(__file__)); A = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
draft = "draft" in A; want = [a for a in A if a != "draft"]
S = bpy.context.scene; S.render.engine = "CYCLES"
try:
    p = bpy.context.preferences.addons["cycles"].preferences
    for t in ("OPTIX", "CUDA", "HIP", "ONEAPI"):
        try:
            p.compute_device_type = t; p.get_devices()
            if any(d.type == t for d in p.devices):
                for d in p.devices: d.use = True
                S.cycles.device = "GPU"; break
        except Exception: pass
except Exception as e: print(e)
S.cycles.samples = 24 if draft else 96; S.cycles.use_denoising = True
S.render.resolution_x, S.render.resolution_y = (800, 600) if draft else (1600, 1200)
S.view_settings.view_transform = "AgX"; S.view_settings.look = "AgX - Medium High Contrast"
w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (.20, .22, .26, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .55
for o in list(S.objects):
    if o.type != "MESH": continue
    if o.get("bev", 0) > 0:
        m = o.modifiers.new("b", "BEVEL"); m.width = o["bev"]; m.segments = 2; m.limit_method = "ANGLE"; m.angle_limit = math.radians(28); m.harden_normals = True
    for f in o.data.polygons: f.use_smooth = True
    with bpy.context.temp_override(object=o, active_object=o, selected_objects=[o], selected_editable_objects=[o]):
        try: bpy.ops.object.shade_auto_smooth(angle=math.radians(32))
        except Exception: pass
def light(loc, e, size, col):
    d = bpy.data.lights.new("l", "AREA"); d.energy = e; d.size = size; d.color = col
    o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc
    o.rotation_euler = (V((0, .3, -.2)) - V(loc)).to_track_quat("-Z", "Y").to_euler()
light((4, 5, 6), 620, 3, (1, .96, .9)); light((-6, 1, 3), 320, 4, (.75, .85, 1)); light((1, -6, 4), 420, 2.5, (1, .9, .8))
light((0, 2, -6), 260, 4, (.8, .85, 1)); light((5, 1, -1), 160, 3, (1, 1, 1))
cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C; cam.lens = 85
def look(loc, tgt): C.location = V(tgt) + (V(loc) - V(tgt)) * 1.12; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler()
P = {}
for o in S.objects:
    if "piece" in o: P.setdefault(o["piece"], []).append(o)
def mv(piece, mtx):
    for o in P[piece]: o.matrix_world = mtx @ o.matrix_world
def rams(d, turn=0):
    R = M.Translation((1.62, 0, -.05)) @ M.Rotation(math.radians(turn), 4, "Y") @ M.Translation((-1.62, 0, .05))
    for k in range(3): mv("Ram%d" % (k + 1), R @ M.Translation((0, d[k], 0)))
    mv("Drum", R)
def shells(a):
    for s, t in ((1, "R"), (-1, "L")):
        for n, x, z in (("ShellRear", .34, -.52), ("ShellCuff", .46, -.65)):
            h = M.Translation((s * x, 0, z)); mv(n + t, h @ M.Rotation(math.radians(s * a), 4, "Y") @ h.inverted())
    h = M.Translation((.46, 0, -.65)); q = h @ M.Rotation(math.radians(a), 4, "Y") @ h.inverted()
    for n in ("DrumMount", "Drum", "Ram1", "Ram2", "Ram3"): mv(n, q)
    for o in P["Latches"]: o.hide_render = a > 5
def reset():
    for obs in P.values():
        for o in obs: o.matrix_world = M(); o.hide_render = False
VIEWS = {
 "hero": ((6.6, 8.4, 4.2), (.35, .35, -.05), 0, 0), "outside": ((13, .2, -.2), (0, .2, -.32), 0, 0), "inside": ((-13, .2, -.2), (0, .2, -.32), 0, 0),
 "top": ((.31, .15, 15), (.3, .15, 0), 0, 0), "under": ((4.5, 1.5, -11), (.3, .25, 0), 0, 0), "front": ((2.0, 12, 1.4), (.35, 0, 0), 0, 0),
 "rear": ((6.0, -8.6, 3.6), (.3, .2, 0), 0, 0), "rams": ((7.4, 7.6, 4.4), (.45, .7, 0), (1.15, 1.15, 1.15), 0), "open": ((5.0, -8.6, 5.6), (0, .2, -.1), 0, 48),
 "thumb": ((-7.2, 7.0, 2.6), (0, .45, -.45), 0, 0)}
wm = bpy.data.materials.new("wm"); wm.use_nodes = True; nt = wm.node_tree; bs = nt.nodes["Principled BSDF"]
wf = nt.nodes.new("ShaderNodeWireframe"); wf.use_pixel_size = True; wf.inputs[0].default_value = 1.1
mxw = nt.nodes.new("ShaderNodeMix"); mxw.data_type = "RGBA"; mxw.inputs["A"].default_value = (.32, .33, .36, 1); mxw.inputs["B"].default_value = (.01, .01, .015, 1)
nt.links.new(wf.outputs[0], mxw.inputs["Factor"]); nt.links.new(mxw.outputs["Result"], bs.inputs["Base Color"]); bs.inputs["Roughness"].default_value = .8
VIEWS["wire"] = VIEWS["hero"]
for n in want or VIEWS:
    if n == "wire":
        bpy.context.view_layer.material_override = wm
        for o in S.objects: o.modifiers.clear() if o.type == "MESH" else None

    loc, t, r, a = VIEWS[n]; reset(); cam.lens = 85 if n not in ("outside", "inside", "top", "under") else 80
    if r: rams(r, 60)
    if a: shells(a); cam.lens = 62
    if n == "rams": cam.lens = 76
    look(loc, t); S.render.filepath = os.path.join(HERE, "renders", n + ".png"); bpy.ops.render.render(write_still=True); print("DONE", n)
