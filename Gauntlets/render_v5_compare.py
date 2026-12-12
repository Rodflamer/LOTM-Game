# v4 (the high poly, procedural materials) vs v5 (game-ready low poly with the BAKED maps), same cameras, side by side.
#   blender -b XGlovesV5_work.blend -P render_v5_compare.py -- <outdir>
# The work file holds *_LO (v5, baked) and *_HI (v4 rebuild) on top of each other: HI is shifted 0 / LO shown on its own.
import bpy, os, sys, math
from mathutils import Vector
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUTD = args[0] if args else os.path.join(os.path.dirname(bpy.data.filepath), "v5_compare"); os.makedirs(OUTD, exist_ok=True)
sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = 48; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'Standard'
sc.render.resolution_x, sc.render.resolution_y = 1000, 900
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.16, 0.17, 0.19, 1)
for name, loc, energy, size in (("Key", (-3, 2.5, 3), 900, 4), ("Rim", (3, -2.5, 2), 500, 3), ("Fill", (0, 4, -1), 250, 5)):
    ld = bpy.data.lights.new(name, 'AREA'); ld.energy = energy; ld.size = size
    lo = bpy.data.objects.new(name, ld); lo.location = loc; sc.collection.objects.link(lo)
    lo.rotation_euler = (Vector((0, 0.6, -0.3)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
# awakened pair moved aside (like render_wire.py)
for o in sc.objects:
    if o.type == 'MESH' and o.name.startswith("Awk"): o.location.y += 1.75
cd = bpy.data.cameras.new("Cam"); cam = bpy.data.objects.new("Cam", cd); sc.collection.objects.link(cam); sc.camera = cam
def show(which):
    for o in sc.objects:
        if o.type == 'MESH': o.hide_render = not o.name.endswith(which)
SHOTS = (("dial", (-1.6, 0.05, -0.3), (0, 0.03, -0.32), 60), ("fingers", (-1.2, 0.2, -1.0), (0, 0.15, -1.0), 55),
         ("awk_cuff", (-1.6, 3.2, 1.3), (0, 1.75, 0.55), 50), ("palm", (1.3, 0.1, -0.35), (0, 0.05, -0.35), 55),
         ("base_34", (-2.6, -2.2, 0.9), (0, 0.0, -0.2), 40), ("awk_34", (-2.6, 4.0, 0.9), (0, 1.75, -0.2), 40))
for which in ("_HI", "_LO"):
    show(which)
    for name, loc, at, lens in SHOTS:
        cam.location = loc; cd.lens = lens
        cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
        sc.render.filepath = os.path.join(OUTD, f"{name}{which}.png"); bpy.ops.render.render(write_still=True)
print("COMPARE DONE")
