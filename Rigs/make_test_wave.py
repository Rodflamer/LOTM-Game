# Adds a test animation "TestWave" to R15_Rigify.blend using the Rigify FK controls, saves the file, and prints
# where each hand/foot is at frame 30 (relative to the root, in Roblox axes) so Studio playback can be compared.
#   blender -b R15_Rigify.blend --enable-autoexec -P make_test_wave.py
import bpy, math
from mathutils import Euler, Matrix

rig = bpy.data.objects["rig"]; pb = rig.pose.bones
act = bpy.data.actions.get("TestWave") or bpy.data.actions.new("TestWave")
rig.animation_data_create(); rig.animation_data.action = act
for side in ("L", "R"):
    for ctl in (f"upper_arm_parent.{side}", f"thigh_parent.{side}"):
        pb[ctl]["IK_FK"] = 1.0
        pb[ctl].keyframe_insert(data_path='["IK_FK"]', frame=0)
def key(frame, rots):
    for b in ("upper_arm_fk.R", "forearm_fk.R", "head", "chest", "thigh_fk.L", "shin_fk.L"):
        p = pb[b]; p.rotation_mode = "XYZ"
        x, y, z = rots.get(b, (0, 0, 0))
        p.rotation_euler = Euler((math.radians(x), math.radians(y), math.radians(z)))
        p.keyframe_insert("rotation_euler", frame=frame)
key(0, {})
key(15, {"upper_arm_fk.R": (-160, 0, 0), "forearm_fk.R": (-40, 0, 0), "head": (0, 20, 0)})
key(30, {"upper_arm_fk.R": (-160, 0, 0), "forearm_fk.R": (-40, 0, 35), "head": (0, 20, 0), "thigh_fk.L": (-30, 0, 0), "shin_fk.L": (40, 0, 0)})
key(45, {"upper_arm_fk.R": (-160, 0, 0), "forearm_fk.R": (-40, 0, -35), "head": (0, 20, 0)})
key(60, {})
act.frame_range = (0, 60)
bpy.context.scene.frame_set(30)
A = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))
hrp = bpy.data.objects["HumanoidRootPart"].matrix_world.translation
for n in ("RightHand", "LeftFoot", "Head"):
    d = A.transposed() @ (bpy.data.objects[n].matrix_world.translation - hrp)
    print(f"BLENDER f30 {n} rel HRP (roblox) {d.x:+.3f} {d.y:+.3f} {d.z:+.3f}")
bpy.ops.wm.save_mainfile()
print("SAVED TestWave")
