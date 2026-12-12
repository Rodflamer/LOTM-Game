# Builds R15_Rigify.blend: a Rigify rig fitted to the exact Roblox R15 body, driving R15-named bones
# that carry grey R15 blocks. Animate the Rigify controls; export with export_r15_anim.py.
#   blender -b --factory-startup -P build_r15_rigify.py
# Axes: Roblox (x right, y up, -z forward) -> Blender (character faces -Y, its left is +X, Z up):
#   blender = (-x, z, y). Feet rest on Z = 0.
import bpy, json, os, addon_utils
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
REST = json.load(open(os.path.join(HERE, "r15_rest.json")))
OUT = os.path.join(HERE, "R15_Rigify.blend")
P, J = REST["parts"], {j["name"]: j for j in REST["joints"]}
FLOOR = -(P["RightFoot"]["pos"][1] - P["RightFoot"]["size"][1] / 2)      # HRP height so the soles sit on Z = 0

def B(v):                       # Roblox HRP-space point -> Blender world point
    x, y, z = v
    return Vector((-x, z, y + FLOOR))

def joint(name):                # world position of a joint (Part0 position + C0 offset; all rest rotations are identity)
    j = J[name]
    p0 = P[j["part0"]]["pos"]
    return B([p0[i] + j["c0"][i] for i in range(3)])

addon_utils.enable("rigify", default_set=True, persistent=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
addon_utils.enable("rigify", default_set=True, persistent=True)
scn = bpy.context.scene

# ---------- 1. the metarig, fitted to the R15 joints ----------
bpy.ops.object.armature_basic_human_metarig_add()
meta = bpy.context.active_object; meta.name = "metarig"
bpy.ops.object.mode_set(mode="EDIT")
eb = meta.data.edit_bones
print("METARIG BONES", sorted(b.name for b in eb))

root_j, waist, neck = joint("Root"), joint("Waist"), joint("Neck")
head_top = B([0, P["Head"]["pos"][1] + P["Head"]["size"][1] / 2, 0])
def setb(name, head, tail):
    if name in eb:
        eb[name].head, eb[name].tail = head, tail
mid = lambda a, b, t: a.lerp(b, t)
# spine chain: hips (spine, spine.001) = LowerTorso, chest (spine.002, .003) = UpperTorso, neck (.004, .005) short, head .006
setb("spine", root_j, mid(root_j, waist, 0.5))
setb("spine.001", mid(root_j, waist, 0.5), waist)
setb("spine.002", waist, mid(waist, neck, 0.45))
setb("spine.003", mid(waist, neck, 0.45), neck)
setb("spine.004", neck, neck + Vector((0, 0, 0.02)))          # tiny neck so the head pivots ~on the R15 neck joint
setb("spine.005", neck + Vector((0, 0, 0.02)), neck + Vector((0, 0, 0.04)))
setb("spine.006", neck + Vector((0, 0, 0.04)), head_top)
for side, s in (("L", "Left"), ("R", "Right")):
    sh, el, wr = joint(s + "Shoulder"), joint(s + "Elbow"), joint(s + "Wrist")
    hand_tip = B([P[s + "Hand"]["pos"][0], P[s + "Hand"]["pos"][1] - P[s + "Hand"]["size"][1] / 2, 0])
    hp, kn, an = joint(s + "Hip"), joint(s + "Knee"), joint(s + "Ankle")
    el = el + Vector((0, 0.04, 0))           # tiny bends so Rigify knows which way elbows / knees fold
    kn = kn + Vector((0, -0.04, 0))
    sx = 1 if side == "L" else -1
    setb(f"shoulder.{side}", Vector((0.25 * sx, 0.05, sh.z)), sh)
    setb(f"upper_arm.{side}", sh, el)
    setb(f"forearm.{side}", el, wr)
    setb(f"hand.{side}", wr, hand_tip)
    setb(f"thigh.{side}", hp, kn)
    setb(f"shin.{side}", kn, an)
    ball = Vector((an.x, -0.3, 0.05)); toe = Vector((an.x, -0.5, 0.05))
    setb(f"foot.{side}", an, ball)
    setb(f"toe.{side}", ball, toe)
    setb(f"heel.02.{side}", Vector((an.x - 0.2 * sx * -1, 0.45, 0.0)), Vector((an.x + 0.2 * sx, 0.45, 0.0)))
    setb(f"pelvis.{side}", root_j, root_j + Vector((0.35 * sx, -0.3, 0.2)))
    setb(f"breast.{side}", mid(waist, neck, 0.6) + Vector((0.4 * sx, 0, 0)), mid(waist, neck, 0.6) + Vector((0.4 * sx, -0.4, 0)))
# limb rolls: keep the bend axis consistent (arms fold back, legs fold forward)
bpy.ops.armature.select_all(action="DESELECT")
for side in ("L", "R"):
    for n in (f"upper_arm.{side}", f"forearm.{side}", f"hand.{side}", f"thigh.{side}", f"shin.{side}"):
        if n in eb: eb[n].select = True
bpy.ops.armature.calculate_roll(type="GLOBAL_NEG_Y")
bpy.ops.object.mode_set(mode="OBJECT")

# ---------- 2. generate the Rigify rig ----------
bpy.ops.object.select_all(action="DESELECT"); meta.select_set(True); bpy.context.view_layer.objects.active = meta
bpy.ops.pose.rigify_generate()
rig = next(o for o in bpy.data.objects if o.type == "ARMATURE" and o is not meta)
rig.name = "rig"
org = sorted(b.name for b in rig.data.bones if b.name.startswith("ORG-"))
print("ORG BONES", org)

# ---------- 3. R15 bones (one per part, head at its joint) that follow the Rigify ORG bones ----------
FOLLOW = {
    "HumanoidRootPart": "root", "LowerTorso": "ORG-spine", "UpperTorso": "ORG-spine.002", "Head": "ORG-spine.006",
    "LeftUpperArm": "ORG-upper_arm.L", "LeftLowerArm": "ORG-forearm.L", "LeftHand": "ORG-hand.L",
    "RightUpperArm": "ORG-upper_arm.R", "RightLowerArm": "ORG-forearm.R", "RightHand": "ORG-hand.R",
    "LeftUpperLeg": "ORG-thigh.L", "LeftLowerLeg": "ORG-shin.L", "LeftFoot": "ORG-foot.L",
    "RightUpperLeg": "ORG-thigh.R", "RightLowerLeg": "ORG-shin.R", "RightFoot": "ORG-foot.R",
}
PARENT = {j["part1"]: j["part0"] for j in REST["joints"]}
JOINT_OF = {j["part1"]: j["name"] for j in REST["joints"]}
arm_data = bpy.data.armatures.new("R15"); r15 = bpy.data.objects.new("R15", arm_data)
scn.collection.objects.link(r15)
bpy.ops.object.select_all(action="DESELECT"); r15.select_set(True); bpy.context.view_layer.objects.active = r15
bpy.ops.object.mode_set(mode="EDIT")
# Each R15 bone is an exact copy of the Rigify ORG bone it follows (same rest matrix, Copy Transforms in world
# space: matrix-based, no Euler flips). The metarig was fitted so those ORG pivots sit on the R15 joints
# (within 0.04 studs), so the blocks rotate about the real Roblox joints.
for part in P:
    b = arm_data.edit_bones.new(part)
    src = rig.data.bones[FOLLOW[part]]
    b.matrix = src.matrix_local.copy()                        # armature space == world (both objects at identity)
    b.length = src.length
bpy.ops.object.mode_set(mode="POSE")
for part, target in FOLLOW.items():
    con = r15.pose.bones[part].constraints.new("COPY_TRANSFORMS")
    con.target = rig; con.subtarget = target; con.name = "Follow"
    con.owner_space = con.target_space = "WORLD"; con.mix_mode = "REPLACE"
bpy.ops.object.mode_set(mode="OBJECT")
bpy.context.view_layer.update()

# ---------- 4. grey R15 blocks, each bound rigidly to its R15 bone ----------
mat = bpy.data.materials.new("R15Grey"); mat.diffuse_color = (0.62, 0.62, 0.64, 1)
for part, info in P.items():
    sx, sy, sz = info["size"]
    bpy.ops.mesh.primitive_cube_add(size=1, location=B(info["pos"]))
    ob = bpy.context.active_object; ob.name = part
    ob.scale = (sx, sz, sy)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ob.data.materials.append(mat)
    if part == "HumanoidRootPart":
        ob.display_type = "WIRE"; ob.hide_render = True
    mw = ob.matrix_world.copy()
    ob.parent = r15; ob.parent_type = "BONE"; ob.parent_bone = part
    ob.matrix_world = mw

# ---------- 5. tidy: FK by default, hide the metarig, keep R15 bones out of the way ----------
for side in ("L", "R"):
    for ctl in (f"upper_arm_parent.{side}", f"thigh_parent.{side}"):
        if ctl in rig.pose.bones and "IK_FK" in rig.pose.bones[ctl]:
            rig.pose.bones[ctl]["IK_FK"] = 1.0                 # 1.0 = FK in Rigify
meta.hide_set(True); meta.hide_render = True
r15.data.display_type = "STICK"; r15.hide_set(True)
scn.render.fps = 60
bpy.ops.wm.save_as_mainfile(filepath=OUT)
print("SAVED", OUT, "| rig bones:", len(rig.data.bones), "| R15 bones:", len(r15.data.bones))
