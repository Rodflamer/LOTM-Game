# Render the BAKED export pieces (what Roblox gets) of one blend for before/after topology comparisons.
#   blender -b XGlovesV3.blend -P render_compare.py -- <out_prefix>
import bpy, sys, os
from mathutils import Vector
out = sys.argv[sys.argv.index("--") + 1]
sc = bpy.context.scene
for o in bpy.data.objects:
    if o.type in ('LIGHT', 'CAMERA'): bpy.data.objects.remove(o)
    elif o.type == 'MESH': o.hide_render = not (o.name.startswith("Base") and o.name.endswith("_L") or "BaseGlove_L__" in o.name)
sc.render.engine = 'CYCLES'; sc.cycles.samples = 32; sc.cycles.use_denoising = True
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.05, 0.05, 0.06, 1)
for name, loc, energy, col in (("Key", (-4, 2.5, 3), 900, (1, 0.95, 0.88)), ("Rim", (3, -3, 2.5), 700, (0.75, 0.85, 1)), ("Top", (0, 1, 5), 350, (1, 1, 1))):
    ld = bpy.data.lights.new(name, 'AREA'); ld.energy = energy; ld.size = 3; ld.color = col
    lo = bpy.data.objects.new(name, ld); lo.location = loc; sc.collection.objects.link(lo)
    lo.rotation_euler = (Vector((0, 0, 0)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
cd = bpy.data.cameras.new("Cam"); cam = bpy.data.objects.new("Cam", cd); sc.collection.objects.link(cam); sc.camera = cam
pts = [o.matrix_world @ Vector(c) for o in bpy.data.objects if o.type == 'MESH' and not o.hide_render for c in o.bound_box]
mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts))); mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
ctr = (mn + mx) / 2; size = (mx - mn).length
def shot(name, d, lens=50, k=1.15):
    sc.render.resolution_x, sc.render.resolution_y = 900, 900
    cam.location = ctr + Vector(d).normalized() * size * k; cd.lens = lens
    cam.rotation_euler = (ctr - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + "_" + name + ".png"; bpy.ops.render.render(write_still=True)
shot("back", (-1, 0.25, 0.35))
shot("cuff", (-0.6, -0.8, -0.2), 70, 0.9)
print("RENDERED", out)
