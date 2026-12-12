# Void Orb animations on R15_Rigify.blend (FK), then a contact sheet of the key poses.
#   VoidOrbCharge - 2 s loop: arms raised in a V holding the orb overhead, chest arched, head up, wide stance, breathing
#   VoidOrbThrow  - 0.75 s: wind-up (arch back) -> arms whip forward/down at the target with a step in -> follow-through
#   blender -b R15_Rigify.blend --enable-autoexec -P make_void_orb_anims.py -- <sheet.png>
# Directions measured on this rig (probe_dirs): arms X- = raise out/up to the side; right arm Z- / left arm Z+ =
# swing forward; forearm X+ = bend in toward the head; thigh X- = forward, thigh Z+ = toward the character's right;
# shin X+ = knee bend; chest X+ = lean forward, chest Y = side bend; head X- = look up.
import bpy, math, sys, os
from mathutils import Euler, Vector

SHEET = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else None
rig = bpy.data.objects["rig"]; pb = rig.pose.bones
CTRL = ["upper_arm_fk.R", "upper_arm_fk.L", "forearm_fk.R", "forearm_fk.L", "hand_fk.R", "hand_fk.L",
        "chest", "hips", "neck", "head", "thigh_fk.L", "thigh_fk.R", "shin_fk.L", "shin_fk.R", "foot_fk.L", "foot_fk.R"]

def pose(d):
    """d: {bone: (x, y, z) degrees}; every control in CTRL is set (missing = rest) so keys are complete."""
    for b in CTRL:
        p = pb[b]; p.rotation_mode = "XYZ"
        x, y, z = d.get(b, (0, 0, 0))
        p.rotation_euler = Euler((math.radians(x), math.radians(y), math.radians(z)))

def key(act, frame, d):
    rig.animation_data.action = act
    pose(d)
    for b in CTRL: pb[b].keyframe_insert("rotation_euler", frame=frame)
    for s in ("L", "R"):
        for c in (f"upper_arm_parent.{s}", f"thigh_parent.{s}"):
            pb[c]["IK_FK"] = 1.0; pb[c].keyframe_insert('["IK_FK"]', frame=frame)

def new_action(name):
    old = bpy.data.actions.get(name)
    if old: bpy.data.actions.remove(old)
    a = bpy.data.actions.new(name); a.use_fake_user = True
    rig.animation_data_create(); rig.animation_data.action = a
    return a

def mirror_arms(r_up, r_fwd, fore_in, d):
    """both arms: r_up = raise out/up (deg, positive number), r_fwd = swing forward (deg), fore_in = elbow bend inward"""
    d["upper_arm_fk.R"] = (-r_up, 0, -r_fwd)
    d["upper_arm_fk.L"] = (-r_up, 0, r_fwd)
    d["forearm_fk.R"] = (fore_in, 0, 0)
    d["forearm_fk.L"] = (fore_in, 0, 0)
    return d

STANCE = {"thigh_fk.L": (-4, 0, -11), "thigh_fk.R": (4, 0, 11), "shin_fk.L": (6, 0, 0), "shin_fk.R": (6, 0, 0)}

def charge_pose(breath):
    d = dict(STANCE)
    d["chest"] = (-6 - 3 * breath, 0, 0)           # arched back a little, holding the orb up
    d["head"] = (-22 - 2 * breath, 0, 0)           # looking up at it
    return mirror_arms(162 - 4 * breath, -22, 12 + 4 * breath, d)   # raised arm: forward flips sign

# ---- charge loop (2 s at 60 fps) ----
charge = new_action("VoidOrbCharge")
for f, b in ((0, 0), (30, 1), (60, 0), (90, 1), (120, 0)):
    key(charge, f, charge_pose(b))
charge.frame_range = (0, 120)

# ---- throw (0.75 s) ----
throw = new_action("VoidOrbThrow")
key(throw, 0, charge_pose(0))
windup = dict(STANCE); windup["chest"] = (-24, 0, 0); windup["head"] = (-28, 0, 0)
key(throw, 9, mirror_arms(165, -25, 30, windup))                       # arms go further back over the head
release = {"chest": (18, 0, 0), "head": (6, 0, 0),
           "thigh_fk.L": (-32, 0, -8), "shin_fk.L": (28, 0, 0), "thigh_fk.R": (14, 0, 8), "shin_fk.R": (10, 0, 0)}
key(throw, 16, mirror_arms(18, 95, 0, release))                        # whip forward: arms straight out at the target
follow = dict(release); follow["chest"] = (26, 0, 0); follow["head"] = (10, 0, 0)
key(throw, 27, mirror_arms(10, 62, 8, follow))                         # follow-through, arms carry on down
settle = dict(release); settle["chest"] = (12, 0, 0); settle["head"] = (4, 0, 0)
key(throw, 45, mirror_arms(8, 40, 14, settle))
throw.frame_range = (0, 45)
# snappy throw: make the whip (9 -> 16) fast-in, the rest eased
for fc in (throw.fcurves if hasattr(throw, "fcurves") else []):
    for kp in fc.keyframe_points: kp.interpolation = "BEZIER"

bpy.ops.wm.save_mainfile()
print("SAVED VoidOrbCharge (0-120) and VoidOrbThrow (0-45)")

# ---- contact sheet: charge f0, throw f9 / f16 / f27, front 3/4 and side ----
if SHEET:
    scn = bpy.context.scene
    for o in bpy.data.objects:
        if o.type == "ARMATURE": o.hide_render = True
    cam = bpy.data.objects.new("SheetCam", bpy.data.cameras.new("SheetCam")); scn.collection.objects.link(cam); scn.camera = cam
    cam.data.lens = 35
    sun = bpy.data.objects.new("SheetSun", bpy.data.lights.new("SheetSun", "SUN")); scn.collection.objects.link(sun)
    sun.data.energy = 3; sun.rotation_euler = (math.radians(50), 0, math.radians(35))
    scn.world = bpy.data.worlds.new("W"); scn.world.color = (0.18, 0.18, 0.22)
    scn.render.engine = "BLENDER_WORKBENCH"; scn.render.resolution_x = scn.render.resolution_y = 360
    out = os.path.dirname(SHEET); shots = []
    for name, act, f in (("charge", charge, 0), ("windup", throw, 9), ("release", throw, 16), ("follow", throw, 27)):
        rig.animation_data.action = act; scn.frame_set(f)
        for view, loc in (("front", Vector((6, -11, 3.4))), ("side", Vector((13, 0.5, 3.2)))):
            cam.location = loc
            cam.rotation_euler = (Vector((0, 0, 3.0)) - loc).to_track_quat("-Z", "Y").to_euler()
            p = os.path.join(out, f"orbanim_{name}_{view}.png"); scn.render.filepath = p
            bpy.ops.render.render(write_still=True); shots.append(p)
    print("SHOTS", ";".join(shots))
