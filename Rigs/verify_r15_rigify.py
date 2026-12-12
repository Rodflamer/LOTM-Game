# Checks R15_Rigify.blend: rest blocks match Roblox, FK controls move the right blocks, joints stay connected.
#   blender -b R15_Rigify.blend -P verify_r15_rigify.py -- <out.png>
import bpy, sys, json, os, math
from mathutils import Vector, Euler

OUTPNG = sys.argv[sys.argv.index("--") + 1]
HERE = os.path.dirname(bpy.data.filepath)
REST = json.load(open(os.path.join(HERE, "r15_rest.json")))
P = REST["parts"]
FLOOR = -(P["RightFoot"]["pos"][1] - P["RightFoot"]["size"][1] / 2)
B = lambda v: Vector((-v[0], v[2], v[1] + FLOOR))
rig = bpy.data.objects["rig"]
scn = bpy.context.scene
bpy.context.view_layer.update()

worst = max((bpy.data.objects[n].matrix_world.translation - B(i["pos"])).length for n, i in P.items())
print("REST max block offset from Roblox: %.4f studs" % worst)

# joints stay connected: the joint point seen from Part0 and from Part1 must coincide in every pose
def joint_gaps():
    gaps = []
    for j in REST["joints"]:
        m0, m1 = bpy.data.objects[j["part0"]].matrix_world, bpy.data.objects[j["part1"]].matrix_world
        c0 = Vector((-j["c0"][0], j["c0"][2], j["c0"][1])); c1 = Vector((-j["c1"][0], j["c1"][2], j["c1"][1]))
        gaps.append(((m0 @ c0) - (m1 @ c1)).length)
    return max(gaps)
print("REST max joint gap: %.4f" % joint_gaps())

def pose_fk():
    pb = rig.pose.bones
    for side in ("L", "R"):
        for ctl in (f"upper_arm_parent.{side}", f"thigh_parent.{side}"):
            if ctl in pb: pb[ctl]["IK_FK"] = 1.0
    def rot(name, x=0, y=0, z=0):
        b = pb[name]; b.rotation_mode = "XYZ"; b.rotation_euler = Euler((math.radians(x), math.radians(y), math.radians(z)))
    rot("upper_arm_fk.R", x=-150)      # raise the right arm
    rot("forearm_fk.R", x=-60)         # bend the elbow
    rot("thigh_fk.L", x=-45)           # left leg forward
    rot("shin_fk.L", x=50)             # knee bend
    rot("head", y=30)                  # turn the head
    rot("chest", y=-15)
    bpy.context.view_layer.update()
pose_fk()
print("POSED max joint gap: %.4f" % joint_gaps())
for n in ("RightHand", "LeftFoot", "Head", "RightUpperArm"):
    print("POSED %-14s moved %.2f studs" % (n, (bpy.data.objects[n].matrix_world.translation - B(P[n]["pos"])).length))

# render the posed blocks (rig + metarig hidden)
for o in bpy.data.objects:
    if o.type == "ARMATURE": o.hide_render = True
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scn.collection.objects.link(cam)
cam.location = Vector((7.5, -12.0, 4.2)); scn.camera = cam
cam.rotation_euler = (Vector((0, 0, 2.7)) - cam.location).to_track_quat("-Z", "Y").to_euler()
cam.data.lens = 40
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); scn.collection.objects.link(sun)
sun.data.energy = 3; sun.rotation_euler = (math.radians(45), 0, math.radians(30))
scn.world = bpy.data.worlds.new("W"); scn.world.color = (0.2, 0.2, 0.24)
scn.render.engine = "BLENDER_WORKBENCH"; scn.render.resolution_x = scn.render.resolution_y = 600
scn.render.filepath = OUTPNG
bpy.ops.render.render(write_still=True)
