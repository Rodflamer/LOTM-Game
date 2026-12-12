# Practice 36: a limb-like tube bent 90 deg at a joint. New technique: DEFORMATION TOPOLOGY, measured.
# Tube r 0.1 m, length 1 m along +Z, capped, 12 sides; 2-bone armature with the joint at z = 0.5; skin weights blend
# linearly over a zone of +-0.1 m around the joint. Bone 2 is posed 90 deg. Compared:
#   loops placement: 4 even loops / 10 even / 3 loops concentrated at the joint (+-0.05) / 5 at the joint
#   skinning: linear blend vs dual quaternion (preserve volume)
# Measured on the evaluated (posed) mesh: volume kept (%), the thinnest cross-section through the elbow
# (min distance from the bend's inner surface to the outer surface along the bisector), and triangle count.
import bpy, bmesh, math
from mathutils import Vector, Matrix

R, LEN, J, ZONE, SIDES = 0.1, 1.0, 0.5, 0.1, 12

def tube(zs):
    bm = bmesh.new(); rings = []
    for z in zs: rings.append([bm.verts.new((R * math.cos(2 * math.pi * i / SIDES), R * math.sin(2 * math.pi * i / SIDES), z)) for i in range(SIDES)])
    for a, b in zip(rings, rings[1:]):
        for i in range(SIDES): bm.faces.new((a[i], a[(i + 1) % SIDES], b[(i + 1) % SIDES], b[i]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    return bm

def setups():
    ends = [0.0, LEN]
    return {
        "4 even loops": ends[:1] + [0.2, 0.4, 0.6, 0.8] + ends[1:],
        "10 even loops": [i / 11 for i in range(12)],
        "3 at the joint": [0.0, 0.25, J - 0.05, J, J + 0.05, 0.75, 1.0],
        "5 at the joint": [0.0, 0.25, J - 0.1, J - 0.05, J, J + 0.05, J + 0.1, 0.75, 1.0],
    }

def volume(me):
    v = 0.0
    for p in me.polygons:
        cs = [me.vertices[i].co for i in p.vertices]
        for k in range(1, len(cs) - 1): v += cs[0].dot(cs[k].cross(cs[k + 1])) / 6
    return abs(v)

arm_data = bpy.data.armatures.new("Rig"); rig = bpy.data.objects.new("Rig", arm_data); bpy.context.scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode="EDIT")
b1 = arm_data.edit_bones.new("Upper"); b1.head, b1.tail = (0, 0, 0), (0, 0, J)
b2 = arm_data.edit_bones.new("Lower"); b2.head, b2.tail = (0, 0, J), (0, 0, LEN); b2.parent = b1; b2.use_connect = True
bpy.ops.object.mode_set(mode="POSE")
rig.pose.bones["Lower"].rotation_mode = "XYZ"; rig.pose.bones["Lower"].rotation_euler = (math.radians(90), 0, 0)
bpy.ops.object.mode_set(mode="OBJECT")

BUDGET = {}
results = []
keep = None
for name, zs in setups().items():
    for dq in (False, True):
        bm = tube(zs); me = bpy.data.meshes.new("T"); bm.to_mesh(me); bm.free()
        o = bpy.data.objects.new("T", me); bpy.context.scene.collection.objects.link(o)
        g1, g2 = o.vertex_groups.new(name="Upper"), o.vertex_groups.new(name="Lower")
        for v in me.vertices:
            w = min(1, max(0, (v.co.z - (J - ZONE)) / (2 * ZONE)))
            g1.add([v.index], 1 - w, "REPLACE"); g2.add([v.index], w, "REPLACE")
        V0 = volume(me)
        m = o.modifiers.new("A", "ARMATURE"); m.object = rig; m.use_deform_preserve_volume = dq
        dg = bpy.context.evaluated_depsgraph_get(); ev = o.evaluated_get(dg); em = ev.to_mesh()
        V1 = volume(em)
        # thinnest point: inner surface vertex nearest the bend centre vs the outer surface, through the joint region
        bis = Vector((0, -1, 1)).normalized()            # after a +90 X rotation the lower part points toward -Y
        joint = Vector((0, 0, J))
        pts = [v.co.copy() for v in em.vertices]
        near = [p for p in pts if (p - joint).length < 0.25]
        proj = [(p - joint).dot(bis) for p in near]
        thick = max(proj) - min(proj) if proj else 0
        tris = sum(len(p.vertices) - 2 for p in me.polygons)
        results.append("BEND %-15s %-6s %3d tris | volume kept %5.1f%% | elbow thickness along the bisector %.3f m (straight tube: %.3f)" % (name, "DQS" if dq else "linear", tris, 100 * V1 / V0, thick, 2 * R))
        ev.to_mesh_clear()
        if name == "5 at the joint" and dq: keep = o; o.name = "Arm"; BUDGET["Arm"] = 400
        else: bpy.data.objects.remove(o); bpy.data.meshes.remove(me)
for r in results: print(r)
