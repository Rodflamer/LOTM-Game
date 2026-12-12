# Render the BAKED result (what Roblox gets): blender -b EmberGauntlets.blend -P render_baked.py
import bpy, os, math
from mathutils import Vector
HERE = os.path.dirname(bpy.data.filepath)
sc = bpy.context.scene
for o in sc.objects: o.hide_render = o.name == "Wrist"
# layout: base pair on the left, awakened pair on the right; R hand placed 1.6 to the side (like two arms)
for o in sc.objects:
    if o.type != 'MESH': continue
    dx = 1.4 if o.name.endswith("_R") else 0.0
    dy = 3.4 if o.name.startswith("Awk") else 0.0
    o.location = (dx, -dy, 0)
sc.render.engine = 'CYCLES'; sc.cycles.samples = 64; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'Standard'
sc.render.resolution_x, sc.render.resolution_y = 1600, 1000
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.05, 0.05, 0.06, 1)
for name, loc, energy, size in (("Key", (-3, 3, 4), 1200, 4), ("Rim", (4, -2, 2), 700, 3), ("Fill", (0, 6, -1), 300, 5)):
    ld = bpy.data.lights.new(name, 'AREA'); ld.energy = energy; ld.size = size
    lo = bpy.data.objects.new(name, ld); lo.location = loc; sc.collection.objects.link(lo)
    lo.rotation_euler = (Vector((0.7, -1.7, 0)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
cd = bpy.data.cameras.new("Cam"); cam = bpy.data.objects.new("Cam", cd); sc.collection.objects.link(cam); sc.camera = cam
def shot(name, loc, at, lens=40):
    cam.location = loc; cd.lens = lens
    cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(HERE, f"baked_{name}.png"); bpy.ops.render.render(write_still=True)
shot("front", (0.7, 7.5, 0.6), (0.7, -1.7, -0.1))        # thumb side: both pairs, palms facing each other
shot("34", (-4.5, 5.5, 1.8), (0.7, -1.7, -0.1))
shot("back", (0.7, -1.7 - 0, 0) if False else (-5.5, -1.7, 0.4), (0.7, -1.7, -0.1), 35)
