# Practice 17: same tentacle as 16, same triangle count (10 rings x 8 sides), but the rings are PLACED for the rig.
#   U "Uniform":    rings evenly spaced (model 16)          -> joints can fall between rings (the kink at the tip)
#   J "JointAware": a ring ON each joint plus one each side at +-0.35 of a bone, the rest spread over the bone middles
# Both use the smooth 2-bone weights from 16, bent 30 deg per joint. Measured: lengthwise edge strain (crease) and the
# max angle between neighbouring lengthwise edges along the outer curve (a kink shows as one sharp corner).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Tentacle": 220}
SIDES, LEN, NB = 8, 1.2, 4
SEG = LEN / NB

def mat(name, rgb):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*rgb, 1)
    return m
FLESH = mat("Flesh", (0.5, 0.15, 0.3))

def ring_heights(mode):
    if mode == "Uniform":
        return [LEN * i / 9 for i in range(10)]
    zs = {0.0, LEN}
    for j in range(1, NB):
        z = SEG * j
        zs |= {z, z - 0.35 * SEG * 0.5, z + 0.35 * SEG * 0.5}
    return sorted(zs)   # 11 rings: both ends + 3 per joint (+16 tris vs uniform; never cut the end ring)

def build(name, zs):
    bm = bmesh.new()
    rings = []
    for z in zs:
        r = 0.1 * (1 - 0.75 * z / LEN)
        rings.append([bm.verts.new((r * math.cos(2 * math.pi * k / SIDES), r * math.sin(2 * math.pi * k / SIDES), z)) for k in range(SIDES)])
    for a, b in zip(rings, rings[1:]):
        for k in range(SIDES):
            bm.faces.new((a[k], a[(k + 1) % SIDES], b[(k + 1) % SIDES], b[k]))
    bm.faces.new(rings[0][::-1])
    tip = bm.verts.new((0, 0, LEN + 0.04))
    for k in range(SIDES):
        bm.faces.new((rings[-1][k], rings[-1][(k + 1) % SIDES], tip))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(FLESH)
    bpy.context.scene.collection.objects.link(o)
    for p in me.polygons:
        p.use_smooth = True
    return o

def rig(o, name):
    ad = bpy.data.armatures.new(name)
    ao = bpy.data.objects.new(name, ad)
    bpy.context.scene.collection.objects.link(ao)
    bpy.context.view_layer.objects.active = ao
    bpy.ops.object.mode_set(mode="EDIT")
    prev = None
    for i in range(NB):
        b = ad.edit_bones.new("B%d" % i)
        b.head, b.tail = (0, 0, SEG * i), (0, 0, SEG * (i + 1))
        if prev:
            b.parent, b.use_connect = prev, True
        prev = b
    bpy.ops.object.mode_set(mode="OBJECT")
    groups = [o.vertex_groups.new(name="B%d" % i) for i in range(NB)]
    for v in o.data.vertices:
        ws = sorted(((max(0.0, 1 - abs(v.co.z - SEG * (i + 0.5)) / SEG), i) for i in range(NB)), reverse=True)
        ws = [w for w in ws[:2] if w[0] > 0] or [(1.0, min(NB - 1, int(v.co.z / SEG)))]
        s = sum(w for w, _ in ws)
        for w, i in ws:
            groups[i].add([v.index], w / s, "REPLACE")
    md = o.modifiers.new("Arm", "ARMATURE")
    md.object = ao
    o.parent = ao
    bpy.context.view_layer.objects.active = ao
    bpy.ops.object.mode_set(mode="POSE")
    for i in range(1, NB):
        pb = ao.pose.bones["B%d" % i]
        pb.rotation_mode = "XYZ"
        pb.rotation_euler = (math.radians(30), 0, 0)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.view_layer.update()
    return ao

def measure(o, nrings):
    dg = bpy.context.evaluated_depsgraph_get()
    ev = o.evaluated_get(dg).to_mesh()
    lo, hi, kink = 9.0, 0.0, 0.0
    for k in range(SIDES):
        prev_dir = None
        for i in range(nrings - 1):
            a, b = i * SIDES + k, (i + 1) * SIDES + k
            r0 = (o.data.vertices[a].co - o.data.vertices[b].co).length
            d = ev.vertices[b].co - ev.vertices[a].co
            lo, hi = min(lo, d.length / r0), max(hi, d.length / r0)
            if prev_dir is not None:
                kink = max(kink, math.degrees(prev_dir.angle(d)))
            prev_dir = d
    o.evaluated_get(dg).to_mesh_clear()
    return lo, hi, kink

for mode in ("Uniform", "JointAware"):
    zs = ring_heights(mode)
    o = build("Tentacle" if mode == "JointAware" else "TentacleU", zs)
    ao = rig(o, "Rig" + mode)
    lo, hi, kink = measure(o, len(zs))
    tris = sum(len(p.vertices) - 2 for p in o.data.polygons)
    print("LOOPS %s: %d rings (%d tris) at %s | edge strain %.2f..%.2f | sharpest kink between edges %.0f deg" % (
        mode, len(zs), tris, ",".join("%.2f" % z for z in zs), lo, hi, kink))
    if mode == "Uniform":
        bpy.data.objects.remove(o)
        bpy.data.objects.remove(ao)
