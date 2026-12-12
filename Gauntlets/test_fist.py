# Check the finger rig: pose a FIST and an OPEN hand from gauntlet_joints.json (same maths the game uses), render.
#   blender -b EmberGauntlets.blend -P test_fist.py
import bpy, json, os, math
from mathutils import Vector, Matrix
HERE = os.path.dirname(bpy.data.filepath)
J = json.load(open(os.path.join(HERE, "gauntlet_joints.json")))
POSES = {"fist": {"F": (75, 95, 65), "T": (35, 45)}, "open": {"F": (-12, -18, -10), "T": (-15, -10)}}
sc = bpy.context.scene
def rot_about(p, axis, deg):
    return Matrix.Translation(p) @ Matrix.Rotation(math.radians(deg), 4, axis) @ Matrix.Translation(-p)
def pose(pre, side, name, dx):
    js = {j["name"]: j for j in J[pre + "_" + side]}
    ang = {}
    for n in js:
        if n.startswith("F"): ang[n] = POSES[name]["F"][int(n[2])]
        else: ang[n] = POSES[name]["T"][int(n[1]) - 1]
    def T(n):
        j = js[n]; d, u = Vector(j["d"]), Vector(j["u"])
        m = rot_about(Vector(j["pivot"]), d.cross(u).normalized(), ang[n])
        return (T(j["parent"]) @ m) if j["parent"] != "Palm" else m
    for o in list(sc.objects):
        if o.type == 'MESH' and o.name.startswith(pre + "Glove_" + side + "__") or o.name in (pre + "Core_" + side,):
            c = o.copy(); sc.collection.objects.link(c); c.hide_render = False
            seg = o.name.split("__")[-1] if "__" in o.name else "Palm"
            c.matrix_world = Matrix.Translation((dx, 0, 0)) @ (T(seg) if seg in js else Matrix.Identity(4))
for o in sc.objects: o.hide_render = True
pose("Base", "L", "fist", 0); pose("Awk", "L", "fist", 1.4); pose("Base", "R", "open", 2.8); pose("Awk", "R", "open", 4.2)
sc.render.engine = 'CYCLES'; sc.cycles.samples = 32; sc.cycles.use_denoising = True; sc.view_settings.view_transform = 'Standard'
sc.render.resolution_x, sc.render.resolution_y = 1600, 800
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.08, 0.08, 0.1, 1)
for nm, loc, e in (("K", (-3, 4, 4), 1500), ("F", (6, -3, 1), 700)):
    ld = bpy.data.lights.new(nm, 'AREA'); ld.energy = e; ld.size = 4; lo = bpy.data.objects.new(nm, ld); lo.location = loc; sc.collection.objects.link(lo)
    lo.rotation_euler = (Vector((2.1, 0, -0.6)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
cd = bpy.data.cameras.new("C"); cam = bpy.data.objects.new("C", cd); sc.collection.objects.link(cam); sc.camera = cam
for nm, loc in (("thumbside", (2.1, 7.5, -0.4)), ("outside", (-3.5, 3.5, 0.6))):
    cam.location = loc; cam.rotation_euler = (Vector((2.1, 0, -0.6)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); cd.lens = 40
    sc.render.filepath = os.path.join(HERE, "rigtest_" + nm + ".png"); bpy.ops.render.render(write_still=True)
