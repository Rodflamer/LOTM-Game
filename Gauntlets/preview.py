# Fast geometry preview (procedural materials, no bake): blender -b --factory-startup -P preview.py -- <outprefix> [samples]
import bpy, os, sys, math
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUTP = args[0] if args else os.path.join(HERE, "prev")
SAMPLES = int(args[1]) if len(args) > 1 else 24
PREVIEW = True
exec(open(os.path.join(HERE, "make_gauntlets.py"), encoding="utf-8").read())

sc = bpy.context.scene
# arm proxy: blocky forearm (1 x 1.2 x 1) above the wrist, skin tone
arm = bpy.data.meshes.new("arm"); import bmesh as _bm
b = _bm.new(); _bm.ops.create_cube(b, size=1.0)
for v in b.verts: v.co = Vector((v.co.x * 0.98, v.co.y * 0.98, v.co.z * 1.2 + 0.6))
b.to_mesh(arm); b.free(); armo = bpy.data.objects.new("ArmProxy", arm); sc.collection.objects.link(armo)
sk = bpy.data.materials.new("skin"); sk.use_nodes = True; sk.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.55, 0.38, 0.28, 1)
arm.materials.append(sk)

base = [base_glove, base_core, base_cuff]; awk = [awk_glove, awk_core, awk_cuff, awk_cuffcore]
for o in awk: o.location.y += 1.6; o.location.x += 0.0
arm2 = armo.copy(); arm2.location.y += 1.6; sc.collection.objects.link(arm2)

sc.render.engine = 'CYCLES'; sc.cycles.samples = SAMPLES; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'Standard'
sc.render.resolution_x, sc.render.resolution_y = 1400, 1000
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.05, 0.05, 0.06, 1)
for name, loc, energy, size in (("Key", (-4, 2, 3), 900, 3), ("Rim", (3, -3, 2), 500, 3), ("Fill", (-2, -4, -1), 250, 4)):
    ld = bpy.data.lights.new(name, 'AREA'); ld.energy = energy; ld.size = size
    lo = bpy.data.objects.new(name, ld); lo.location = loc; sc.collection.objects.link(lo)
    lo.rotation_euler = (Vector((0, 0.8, -0.3)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
cd = bpy.data.cameras.new("Cam"); cam = bpy.data.objects.new("Cam", cd); sc.collection.objects.link(cam); sc.camera = cam
def shot(name, loc, at, lens=50):
    cam.location = loc; cd.lens = lens
    cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = f"{OUTP}_{name}.png"; bpy.ops.render.render(write_still=True)
shot("back", (-6.5, 0.8, 0.1), (0, 0.8, -0.1), 45)          # back of both hands (outside)
shot("front", (-2.5, 6.0, 0.6), (0, 0.8, -0.2), 45)         # from the thumb/front side
shot("palm", (6.0, 0.8, -0.4), (0, 0.8, -0.2), 45)          # palm side
shot("close_base", (-2.2, 0.9, -0.1), (0, 0.0, -0.3), 50)
shot("close_awk", (-2.2, 2.5, -0.1), (0, 1.6, -0.3), 50)
