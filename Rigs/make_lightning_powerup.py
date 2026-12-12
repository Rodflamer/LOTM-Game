# LightningPowerUp animation (0.9 s): gather (crouch, fists in, head down) -> explosive power-up (lean back, head up,
# arms thrust down and out, wide stance) -> hold -> settle. Plays when the Lightning Aura (H) turns on.
#   blender -b R15_Rigify.blend --enable-autoexec -P make_lightning_powerup.py -- [sheet.png]
import bpy, math, sys
from mathutils import Euler, Vector

SHEET = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1 else None
rig = bpy.data.objects["rig"]; pb = rig.pose.bones
CTRL = ["upper_arm_fk.R", "upper_arm_fk.L", "forearm_fk.R", "forearm_fk.L", "chest", "head",
        "thigh_fk.L", "thigh_fk.R", "shin_fk.L", "shin_fk.R", "foot_fk.L", "foot_fk.R"]

def reset():
    for b in pb:
        b.rotation_mode = "XYZ"; b.rotation_euler = (0, 0, 0); b.location = (0, 0, 0)
    for s in ("L", "R"):
        for c in (f"upper_arm_parent.{s}", f"thigh_parent.{s}"): pb[c]["IK_FK"] = 1.0
    bpy.context.view_layer.update()

if rig.animation_data: rig.animation_data.action = None
reset(); z0 = bpy.data.objects["LowerTorso"].matrix_world.translation.z
DOWN = None
for axis in range(3):
    for sign in (-1, 1):
        reset(); v = [0, 0, 0]; v[axis] = 0.5 * sign; pb["torso"].location = v
        bpy.context.view_layer.update()
        if bpy.data.objects["LowerTorso"].matrix_world.translation.z - z0 < -0.4: DOWN = (axis, sign)
print("TORSO DOWN axis", DOWN)

act = bpy.data.actions.get("LightningPowerUp")
if act: bpy.data.actions.remove(act)
act = bpy.data.actions.new("LightningPowerUp"); act.use_fake_user = True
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

# arms: X- = out/up to the side; right Z- / left Z+ = forward (hanging); forearm X+ = bend
# legs: thigh X- = forward, thigh Z+ = toward the character's right; shin X+ = knee bend; chest X+ = lean forward; head X- = up
WIDE = {"thigh_fk.R": (-12, 0, 14), "thigh_fk.L": (-12, 0, -14), "shin_fk.R": (24, 0, 0), "shin_fk.L": (24, 0, 0),
        "foot_fk.R": (-10, 0, 0), "foot_fk.L": (-10, 0, 0)}
key(0, {})
gather = dict(WIDE); gather.update({"chest": (16, 0, 0), "head": (14, 0, 0),
                                    "upper_arm_fk.R": (-8, 0, -28), "upper_arm_fk.L": (-8, 0, 28),
                                    "forearm_fk.R": (95, 0, 0), "forearm_fk.L": (95, 0, 0),
                                    "thigh_fk.R": (-22, 0, 14), "thigh_fk.L": (-22, 0, -14), "shin_fk.R": (40, 0, 0), "shin_fk.L": (40, 0, 0)})
key(8, gather, drop=0.3)
burst = dict(WIDE); burst.update({"chest": (-12, 0, 0), "head": (-20, 0, 0),
                                  "upper_arm_fk.R": (-42, 0, 6), "upper_arm_fk.L": (-42, 0, -6),
                                  "forearm_fk.R": (12, 0, 0), "forearm_fk.L": (12, 0, 0)})
key(14, burst, drop=0.22)
hold = dict(burst); hold["chest"] = (-9, 0, 0); hold["head"] = (-16, 0, 0)
hold["upper_arm_fk.R"] = (-38, 0, 4); hold["upper_arm_fk.L"] = (-38, 0, -4)
key(20, hold, drop=0.22)
settle = dict(WIDE); settle.update({"chest": (2, 0, 0), "upper_arm_fk.R": (-14, 0, -4), "upper_arm_fk.L": (-14, 0, 4),
                                    "forearm_fk.R": (20, 0, 0), "forearm_fk.L": (20, 0, 0),
                                    "thigh_fk.R": (-4, 0, 6), "thigh_fk.L": (-4, 0, -6), "shin_fk.R": (8, 0, 0), "shin_fk.L": (8, 0, 0)})
key(27, settle, drop=0.05)
act.frame_range = (0, 27)
bpy.ops.wm.save_mainfile()
print("SAVED LightningPowerUp")

if SHEET:
    scn = bpy.context.scene
    for o in bpy.data.objects:
        if o.type == "ARMATURE": o.hide_render = True
    cam = bpy.data.objects.new("SCam", bpy.data.cameras.new("SCam")); scn.collection.objects.link(cam); scn.camera = cam
    cam.data.lens = 35
    sun = bpy.data.objects.new("SSun", bpy.data.lights.new("SSun", "SUN")); scn.collection.objects.link(sun)
    sun.data.energy = 3; sun.rotation_euler = (math.radians(50), 0, math.radians(35))
    scn.world = bpy.data.worlds.new("W"); scn.world.color = (0.12, 0.13, 0.2)
    scn.render.engine = "BLENDER_WORKBENCH"; scn.render.resolution_x = scn.render.resolution_y = 300
    for f in (0, 8, 14, 27):
        scn.frame_set(f)
        cam.location = Vector((8, -9, 3.2))
        cam.rotation_euler = (Vector((0, 0, 2.6)) - cam.location).to_track_quat("-Z", "Y").to_euler()
        scn.render.filepath = SHEET.replace(".png", f"_{f}.png"); bpy.ops.render.render(write_still=True)
    print("SHOTS")
