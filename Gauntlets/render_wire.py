# Wireframe topology renders of a glove version (true polygon edges via a Wireframe-modifier copy over clay).
#   blender -b --factory-startup -P render_wire.py -- make_gauntlets_v4.py <outdir> <tag>
import bpy, os, sys, math
from mathutils import Vector
args = sys.argv[sys.argv.index("--") + 1:]
HERE = os.path.dirname(os.path.abspath(__file__)); PREVIEW = True
exec(open(os.path.join(HERE, args[0]), encoding="utf-8").read())
OUTD, TAG = args[1], args[2]; os.makedirs(OUTD, exist_ok=True)
sc = bpy.context.scene
clay = bpy.data.materials.new("Clay"); clay.use_nodes = True
b = clay.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (0.62, 0.6, 0.57, 1); b.inputs["Roughness"].default_value = 0.55
ink = bpy.data.materials.new("Ink"); ink.use_nodes = True
ink.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.02, 0.03, 0.05, 1)
for o in (base_glove, base_core, base_cuff, base_cuffcore, awk_glove, awk_core, awk_cuff, awk_cuffcore):
    for m in o.modifiers[:]: o.modifiers.remove(m)                 # show the real (untriangulated) polygons
    o.data.materials.clear(); o.data.materials.append(clay)
    w = o.copy(); w.data = o.data.copy(); sc.collection.objects.link(w)
    w.data.materials.clear(); w.data.materials.append(ink)
    md = w.modifiers.new("W", 'WIREFRAME'); md.thickness = 0.0028; md.use_replace = True; md.use_even_offset = True
for o in list(sc.objects):
    if o.type == 'MESH' and o.name.startswith("Awk"): o.location.y += 1.75
sc.render.engine = 'CYCLES'; sc.cycles.samples = 24; sc.cycles.use_denoising = True
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.9, 0.9, 0.92, 1)
for name, loc, energy in (("Key", (-4, 2.5, 3), 900), ("Fill", (-3, -3, 1), 400)):
    ld = bpy.data.lights.new(name, 'AREA'); ld.energy = energy; ld.size = 4
    lo = bpy.data.objects.new(name, ld); lo.location = loc; sc.collection.objects.link(lo)
    lo.rotation_euler = (Vector((0, 0.9, -0.2)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
cd = bpy.data.cameras.new("Cam"); cam = bpy.data.objects.new("Cam", cd); sc.collection.objects.link(cam); sc.camera = cam
def shot(name, loc, at, lens):
    sc.render.resolution_x, sc.render.resolution_y = 1100, 1000
    cam.location = loc; cd.lens = lens
    cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(OUTD, f"{TAG}_{name}.png"); bpy.ops.render.render(write_still=True)
shot("dial", (-1.6, 0.05, -0.3), (0, 0.03, -0.32), 60)
shot("fingers", (-1.2, 0.2, -1.0), (0, 0.15, -1.0), 55)
shot("awk_cuff", (-1.6, 3.2, 1.3), (0, 1.75, 0.55), 50)
shot("palm", (1.3, 0.1, -0.35), (0, 0.05, -0.35), 55)
print("WIRE DONE")
