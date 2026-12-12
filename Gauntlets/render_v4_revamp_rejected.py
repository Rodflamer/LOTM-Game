# X-Gloves v4 concept renders (procedural materials, no bake/export):
#   blender -b --factory-startup -P render_v2.py -- <outdir> [samples]
import bpy, os, sys, math, bmesh
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUTD = args[0] if args else os.path.join(HERE, "v4_revamp_rejected"); os.makedirs(OUTD, exist_ok=True)
SAMPLES = int(args[1]) if len(args) > 1 else 48
PREVIEW = True
exec(open(os.path.join(HERE, "make_gauntlets_v4_revamp_rejected.py"), encoding="utf-8").read())

sc = bpy.context.scene
def arm_proxy(dy):
    me = bpy.data.meshes.new("arm"); b = bmesh.new(); bmesh.ops.create_cube(b, size=1.0)
    for v in b.verts: v.co = Vector((v.co.x * 0.98, v.co.y * 0.98 + dy, v.co.z * 1.2 + 0.62))
    b.to_mesh(me); b.free(); o = bpy.data.objects.new("ArmProxy", me); sc.collection.objects.link(o)
    sk = bpy.data.materials.new("skin"); sk.use_nodes = True; sk.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.55, 0.38, 0.28, 1)
    me.materials.append(sk)
arm_proxy(0.0); arm_proxy(1.75)
for o in (awk_glove, awk_core, awk_cuff, awk_cuffcore): o.location.y += 1.75

sc.render.engine = 'CYCLES'; sc.cycles.samples = SAMPLES; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'AgX' if 'AgX' in [i.identifier for i in sc.view_settings.bl_rna.properties['view_transform'].enum_items] else 'Filmic'
sc.render.resolution_x, sc.render.resolution_y = 1400, 1000
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.045, 0.045, 0.055, 1)
# studio 3-point (the magic-girl file's presentation lesson): warm key, cool rim, soft fill
for name, loc, energy, size, col in (("Key", (-4, 2.5, 3), 1100, 3, (1.0, 0.95, 0.88)), ("Rim", (3, -3, 2.5), 900, 2.5, (0.75, 0.85, 1.0)),
                                     ("Fill", (-2, -4, -1), 260, 5, (1, 1, 1)), ("Top", (0, 1, 5), 400, 4, (1, 1, 1))):
    ld = bpy.data.lights.new(name, 'AREA'); ld.energy = energy; ld.size = size; ld.color = col
    lo = bpy.data.objects.new(name, ld); lo.location = loc; sc.collection.objects.link(lo)
    lo.rotation_euler = (Vector((0, 0.9, -0.2)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
cd = bpy.data.cameras.new("Cam"); cam = bpy.data.objects.new("Cam", cd); sc.collection.objects.link(cam); sc.camera = cam
def shot(name, loc, at, lens=50, res=(1400, 1000)):
    sc.render.resolution_x, sc.render.resolution_y = res
    cam.location = loc; cd.lens = lens
    cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(OUTD, name + ".png"); bpy.ops.render.render(write_still=True)
shot("pair_back", (-6.8, 0.9, 0.3), (0, 0.88, -0.1), 45)
shot("pair_34", (-4.6, 5.4, 1.4), (0, 0.88, -0.1), 45)
shot("pair_palm", (6.4, 0.9, -0.3), (0, 0.88, -0.2), 45)
shot("close_base", (-2.3, 1.1, 0.0), (0, 0.0, -0.3), 50, (1100, 1000))
shot("close_awk", (-2.3, 2.85, 0.0), (0, 1.75, -0.2), 50, (1100, 1000))
shot("close_awk_cuff", (-1.6, 4.0, 1.4), (0, 1.75, 0.5), 45, (1100, 1000))
shot("ring_base", (-1.3, 0.55, -0.75), (0, 0.1, -0.75), 55, (1000, 900))
shot("ring_awk", (-1.3, 2.3, -0.75), (0, 1.85, -0.75), 55, (1000, 900))
shot("palm_awk", (1.7, 2.35, -0.45), (0, 1.77, -0.4), 50, (1000, 900))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUTD, "XGloves_v4_concept.blend"))
print("RENDERED")
