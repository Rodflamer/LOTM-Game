# Practice 16: skinned tentacle. New technique: SKIN WEIGHTS, measured under a bend.
# A tapered tube (10 rings x 8 sides) on a 4-bone chain. Two weightings are compared at a 90 deg total bend
# (30 deg per joint):
#   A "Rigid":  every vertex 100% on its nearest bone          -> joints pinch / crease
#   B "Smooth": distance-falloff blend over the 2 nearest bones -> joints keep their section
# Measured per joint ring: deformed cross-section area / rest area (1.00 = volume kept), plus the Roblox rules:
# <= 4 influences per vertex and weights summing to 1. Only B is kept (with its armature) for export.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Tentacle": 220}
RINGS, SIDES, LEN = 10, 8, 1.2
NB = 4

def mat(name, rgb):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*rgb, 1)
    return m
FLESH = mat("Flesh", (0.5, 0.15, 0.3))

def tube(name):
    bm = bmesh.new()
    rings = []
    for i in range(RINGS):
        z = LEN * i / (RINGS - 1)
        r = 0.1 * (1 - 0.75 * i / (RINGS - 1))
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

def armature(name):
    ad = bpy.data.armatures.new(name)
    ao = bpy.data.objects.new(name, ad)
    bpy.context.scene.collection.objects.link(ao)
    bpy.context.view_layer.objects.active = ao
    bpy.ops.object.mode_set(mode="EDIT")
    prev = None
    for i in range(NB):
        b = ad.edit_bones.new("B%d" % i)
        b.head = (0, 0, LEN * i / NB)
        b.tail = (0, 0, LEN * (i + 1) / NB)
        if prev:
            b.parent = prev
            b.use_connect = True
        prev = b
    bpy.ops.object.mode_set(mode="OBJECT")
    return ao

def weigh(o, ao, smooth):
    groups = [o.vertex_groups.new(name="B%d" % i) for i in range(NB)]
    seg = LEN / NB
    for v in o.data.vertices:
        z = v.co.z
        if not smooth:
            i = min(NB - 1, int(z / seg))
            groups[i].add([v.index], 1.0, "REPLACE")
            continue
        # distance from the vertex height to each bone's centre, linear falloff over 1 bone length; keep the 2 best
        ws = []
        for i in range(NB):
            c = seg * (i + 0.5)
            ws.append((max(0.0, 1 - abs(z - c) / seg), i))
        ws.sort(reverse=True)
        ws = [w for w in ws[:2] if w[0] > 0] or [(1.0, min(NB - 1, int(z / seg)))]
        s = sum(w for w, _ in ws)
        for w, i in ws:
            groups[i].add([v.index], w / s, "REPLACE")
    md = o.modifiers.new("Arm", "ARMATURE")
    md.object = ao

def bend(ao, deg):
    bpy.context.view_layer.objects.active = ao
    bpy.ops.object.mode_set(mode="POSE")
    for i in range(1, NB):
        pb = ao.pose.bones["B%d" % i]
        pb.rotation_mode = "XYZ"
        pb.rotation_euler = (math.radians(deg), 0, 0)
    bpy.ops.object.mode_set(mode="OBJECT")

def joint_area_ratio(o):
    """deformed / rest area of the ring nearest each inner joint (polygon area of the ring in its own best-fit plane)"""
    dg = bpy.context.evaluated_depsgraph_get()
    ev = o.evaluated_get(dg).to_mesh()
    rest = o.data
    out = []
    for jz in (LEN / NB * i for i in range(1, NB)):
        ring = min(range(RINGS), key=lambda i: abs(LEN * i / (RINGS - 1) - jz))
        ids = list(range(ring * SIDES, ring * SIDES + SIDES))
        def area(pts):
            c = sum(pts, Vector()) / len(pts)
            n = Vector()
            for k in range(len(pts)):
                n += (pts[k] - c).cross(pts[(k + 1) % len(pts)] - c)
            return n.length / 2
        a0 = area([rest.vertices[i].co.copy() for i in ids])
        a1 = area([ev.vertices[i].co.copy() for i in ids])
        out.append(a1 / a0)
    o.evaluated_get(dg).to_mesh_clear()
    return out

def edge_strain(o):
    """deformed / rest length of every lengthwise edge (ring i -> i+1, same side): a crease shows as one very short
    edge on the inside of the bend and one very long one outside"""
    dg = bpy.context.evaluated_depsgraph_get()
    ev = o.evaluated_get(dg).to_mesh()
    lo, hi = 9.0, 0.0
    for i in range(RINGS - 1):
        for k in range(SIDES):
            a, b = i * SIDES + k, (i + 1) * SIDES + k
            r0 = (o.data.vertices[a].co - o.data.vertices[b].co).length
            r1 = (ev.vertices[a].co - ev.vertices[b].co).length
            lo, hi = min(lo, r1 / r0), max(hi, r1 / r0)
    o.evaluated_get(dg).to_mesh_clear()
    return lo, hi

def rules(o):
    worst_inf, worst_sum = 0, 0.0
    for v in o.data.vertices:
        ws = [g.weight for g in v.groups if g.weight > 1e-6]
        worst_inf = max(worst_inf, len(ws))
        worst_sum = max(worst_sum, abs(sum(ws) - 1))
    return worst_inf, worst_sum

res = {}
for mode, smooth in (("Rigid", False), ("Smooth", True)):
    o = tube("Tentacle" if smooth else "TentacleRigid")
    ao = armature("Rig" + mode)
    weigh(o, ao, smooth)
    o.parent = ao
    bend(ao, 30)
    bpy.context.view_layer.update()
    res[mode] = (joint_area_ratio(o), rules(o), edge_strain(o))
    if not smooth:
        bpy.data.objects.remove(o)
        bpy.data.objects.remove(ao)
for k, (ratios, (inf, ssum), (lo, hi)) in res.items():
    print("SKIN %s: joint section area kept %s | lengthwise edge strain %.2f..%.2f | max influences %d, weight sum error %.4f" % (k, ", ".join("%.2f" % r for r in ratios), lo, hi, inf, ssum))
