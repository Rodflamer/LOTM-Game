# IceStomp animation (0.9 s): knee up -> slam the right foot down into a crouch -> hold -> recover.
#   blender -b R15_Rigify.blend --enable-autoexec -P make_ice_stomp.py -- <sheet.png>
import bpy, math, os, sys
from mathutils import Euler, Vector, Matrix

SHEET = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else None
rig = bpy.data.objects["rig"]; pb = rig.pose.bones
A = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0))).transposed()
CTRL = ["upper_arm_fk.R", "upper_arm_fk.L", "forearm_fk.R", "forearm_fk.L", "chest", "head",
        "thigh_fk.L", "thigh_fk.R", "shin_fk.L", "shin_fk.R", "foot_fk.L", "foot_fk.R"]

def reset():
    for b in pb:
        b.rotation_mode = "XYZ"; b.rotation_euler = (0, 0, 0); b.location = (0, 0, 0)
    for s in ("L", "R"):
        for c in (f"upper_arm_parent.{s}", f"thigh_parent.{s}"): pb[c]["IK_FK"] = 1.0
    bpy.context.view_layer.update()

# which local axis of "torso" moves the hips DOWN? (measured, not assumed)
if rig.animation_data: rig.animation_data.action = None
reset(); z0 = bpy.data.objects["LowerTorso"].matrix_world.translation.z
DOWN = None
for axis in range(3):
    for sign in (-1, 1):
        reset(); v = [0, 0, 0]; v[axis] = 0.5 * sign; pb["torso"].location = v
        bpy.context.view_layer.update()
        dz = bpy.data.objects["LowerTorso"].matrix_world.translation.z - z0
        if dz < -0.4: DOWN = (axis, sign)
print("TORSO DOWN axis", DOWN)

act = bpy.data.actions.get("IceStomp")
if act: bpy.data.actions.remove(act)
act = bpy.data.actions.new("IceStomp"); act.use_fake_user = True
rig.animation_data_create(); rig.animation_data.action = act

def key(frame, rots, drop=0.0):
    reset()
    for b in CTRL:
        x, y, z = rots.get(b, (0, 0, 0))
        pb[b].rotation_euler = Euler((math.radians(x), math.radians(y), math.radians(z)))
        pb[b].keyframe_insert("rotation_euler", frame=frame)
    v = [0, 0, 0]
    if DOWN: v[DOWN[0]] = drop * DOWN[1]
    pb["torso"].location = v; pb["torso"].keyframe_insert("location", frame=frame)
    for s in ("L", "R"):
        for c in (f"upper_arm_parent.{s}", f"thigh_parent.{s}"):
            pb[c].keyframe_insert('["IK_FK"]', frame=frame)

# arms: X- = out/up to the side; right Z- / left Z+ = forward (hanging); forearm X+ = bend in
BALANCE = {"upper_arm_fk.R": (-55, 0, -10), "upper_arm_fk.L": (-55, 0, 10), "forearm_fk.R": (25, 0, 0), "forearm_fk.L": (25, 0, 0)}
key(0, {})
lift = dict(BALANCE); lift.update({"thigh_fk.R": (-80, 0, 4), "shin_fk.R": (85, 0, 0), "foot_fk.R": (-15, 0, 0),
                                   "thigh_fk.L": (-6, 0, 0), "shin_fk.L": (10, 0, 0), "chest": (-8, 0, 0), "head": (6, 0, 0)})
key(12, lift, drop=0.05)
top = dict(lift); top["thigh_fk.R"] = (-88, 0, 4); top["chest"] = (-10, 0, 0)
key(18, top, drop=0.05)
slam = {"thigh_fk.R": (-26, 0, 6), "shin_fk.R": (44, 0, 0), "foot_fk.R": (-8, 0, 0),         # right foot planted forward
        "thigh_fk.L": (-30, 0, -6), "shin_fk.L": (60, 0, 0), "foot_fk.L": (-30, 0, 0),        # left leg folds into the crouch
        "chest": (28, 0, 0), "head": (-12, 0, 0),                                             # lean in, eyes on the target
        "upper_arm_fk.R": (-40, 0, -25), "upper_arm_fk.L": (-40, 0, 25), "forearm_fk.R": (35, 0, 0), "forearm_fk.L": (35, 0, 0)}
key(23, slam, drop=0.3)
hold = dict(slam); hold["chest"] = (32, 0, 0)
key(33, hold, drop=0.32)
key(54, {"chest": (6, 0, 0), "thigh_fk.R": (-6, 0, 0), "shin_fk.R": (8, 0, 0), "thigh_fk.L": (-6, 0, 0), "shin_fk.L": (10, 0, 0)}, drop=0.1)
act.frame_range = (0, 54)
# fast slam: linear into the impact, eased elsewhere
for fc in getattr(act, "fcurves", []):
    for kp in fc.keyframe_points:
        if int(kp.co.x) == 23: kp.interpolation = "LINEAR"
bpy.ops.wm.save_mainfile()

# feet check at the slam: the stomping foot should be on the floor, in front
scn = bpy.context.scene
for f in (0, 18, 23):
    scn.frame_set(f)
    h = bpy.data.objects["HumanoidRootPart"].matrix_world.translation
    rf = bpy.data.objects["RightFoot"].matrix_world.translation; lf = bpy.data.objects["LeftFoot"].matrix_world.translation
    print(f"f{f} RightFoot z={rf.z:.2f} fwd={-rf.y:.2f} | LeftFoot z={lf.z:.2f} | hips z={bpy.data.objects['LowerTorso'].matrix_world.translation.z:.2f}")
print("SAVED IceStomp")

if SHEET:
    for o in bpy.data.objects:
        if o.type == "ARMATURE": o.hide_render = True
    cam = bpy.data.objects.new("SCam", bpy.data.cameras.new("SCam")); scn.collection.objects.link(cam); scn.camera = cam
    cam.data.lens = 35
    sun = bpy.data.objects.new("SSun", bpy.data.lights.new("SSun", "SUN")); scn.collection.objects.link(sun)
    sun.data.energy = 3; sun.rotation_euler = (math.radians(50), 0, math.radians(35))
    scn.world = bpy.data.worlds.new("W"); scn.world.color = (0.12, 0.13, 0.2)
    scn.render.engine = "BLENDER_WORKBENCH"; scn.render.resolution_x = scn.render.resolution_y = 300
    shots = []
    for f in (0, 18, 23, 33):
        scn.frame_set(f)
        cam.location = Vector((11, -7, 3.2))
        cam.rotation_euler = (Vector((0, 0, 2.6)) - cam.location).to_track_quat("-Z", "Y").to_euler()
        p = SHEET.replace(".png", f"_{f}.png"); scn.render.filepath = p; bpy.ops.render.render(write_still=True); shots.append(p)
    print("SHOTS", len(shots))
