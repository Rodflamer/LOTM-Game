# Practice 37: fixing elbow volume loss under LINEAR blend skinning (what Roblox uses). Follow-up to 36.
# Same tube (12 sides, r 0.1, 1 m), 5 loops at the joint (z .4 .45 .5 .55 .6), lower bone posed 90 deg. Fixes:
#   base        linear blend, weight zone +-0.1 (36: 96.2% volume)
#   zone 0.05 / zone 0.2   narrower / wider weight blend
#   bulge       the joint ring pre-scaled 1.08 (and the two next to it 1.04): geometry that expects to shrink
#   helper      a third "Mid" bone at the joint that rotates HALF the elbow angle; the joint ring weighted to it
# Measured: volume kept, and the radius of the joint ring after bending (mean distance of its verts to their
# centroid; straight = 0.100): how pinched the elbow looks.
import bpy, bmesh, math
from mathutils import Vector

R, LEN, J, SIDES = 0.1, 1.0, 0.5, 12
ZS = [0.0, 0.25, 0.4, 0.45, 0.5, 0.55, 0.6, 0.75, 1.0]

def tube(scale=None):
    bm = bmesh.new(); rings = []
    for z in ZS:
        s = (scale or {}).get(round(z, 3), 1.0)
        rings.append([bm.verts.new((s * R * math.cos(2 * math.pi * i / SIDES), s * R * math.sin(2 * math.pi * i / SIDES), z)) for i in range(SIDES)])
    for a, b in zip(rings, rings[1:]):
        for i in range(SIDES): bm.faces.new((a[i], a[(i + 1) % SIDES], b[(i + 1) % SIDES], b[i]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    return bm

def volume(me):
    v = 0.0
    for p in me.polygons:
        cs = [me.vertices[i].co for i in p.vertices]
        for k in range(1, len(cs) - 1): v += cs[0].dot(cs[k].cross(cs[k + 1])) / 6
    return abs(v)

def rig_with(helper):
    a = bpy.data.armatures.new("Rig"); o = bpy.data.objects.new("Rig", a); bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode="EDIT")
    b1 = a.edit_bones.new("Upper"); b1.head, b1.tail = (0, 0, 0), (0, 0, J)
    b2 = a.edit_bones.new("Lower"); b2.head, b2.tail = (0, 0, J), (0, 0, LEN); b2.parent = b1; b2.use_connect = True
    if helper:
        b3 = a.edit_bones.new("Mid"); b3.head, b3.tail = (0, 0, J), (0, 0, J + 0.1); b3.parent = b1
    bpy.ops.object.mode_set(mode="POSE")
    for n, ang in (("Lower", 90),) + ((("Mid", 45),) if helper else ()):
        pb = o.pose.bones[n]; pb.rotation_mode = "XYZ"; pb.rotation_euler = (math.radians(ang), 0, 0)
    bpy.ops.object.mode_set(mode="OBJECT")
    return o

rows, BUDGET = [], {}
for name, zone, scale, helper in (("base", 0.1, None, False), ("zone 0.05", 0.05, None, False), ("zone 0.2", 0.2, None, False),
                                  ("bulge", 0.1, {0.5: 1.08, 0.45: 1.04, 0.55: 1.04}, False), ("helper bone", 0.1, None, True),
                                  ("helper + bulge", 0.1, {0.5: 1.04, 0.45: 1.02, 0.55: 1.02}, True)):
    rig = rig_with(helper)
    bm = tube(scale); me = bpy.data.meshes.new("T"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("T", me); bpy.context.scene.collection.objects.link(o)
    gs = {n: o.vertex_groups.new(name=n) for n in (("Upper", "Lower", "Mid") if helper else ("Upper", "Lower"))}
    for v in me.vertices:
        w = min(1, max(0, (v.co.z - (J - zone)) / (2 * zone)))
        if helper and abs(v.co.z - J) < 1e-6:        # the joint ring follows the half-angle bone only
            gs["Mid"].add([v.index], 1.0, "REPLACE")
        else:
            gs["Upper"].add([v.index], 1 - w, "REPLACE"); gs["Lower"].add([v.index], w, "REPLACE")
    V0 = volume(tube(None).copy() and me) if False else None
    # reference volume = the STRAIGHT unscaled tube (so a bulge that over-fills shows above 100%)
    ref = tube(None); rm = bpy.data.meshes.new("ref"); ref.to_mesh(rm); ref.free(); V0 = volume(rm); bpy.data.meshes.remove(rm)
    m = o.modifiers.new("A", "ARMATURE"); m.object = rig
    dg = bpy.context.evaluated_depsgraph_get(); ev = o.evaluated_get(dg); em = ev.to_mesh()
    ring = [em.vertices[i].co.copy() for i, v in enumerate(me.vertices) if abs(v.co.z - J) < 1e-6]
    cen = sum(ring, Vector()) / len(ring); rad = sum((p - cen).length for p in ring) / len(ring)
    rows.append("ELBOW %-15s volume kept %5.1f%% | joint ring radius after the bend %.3f (straight 0.100)" % (name, 100 * volume(em) / V0, rad))
    ev.to_mesh_clear()
    if name == "helper bone": o.name = "Arm"; BUDGET["Arm"] = 400
    else: bpy.data.objects.remove(o)
    if name != "helper bone": bpy.data.objects.remove(rig)
for r in rows: print(r)
