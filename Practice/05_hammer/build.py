# Practice 05: war hammer, 0.95 m. Octagonal haft along +Z, chamfered head block, back spike, top spike, pommel, grip wraps.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Haft": 80, "Head": 120, "Spikes": 60, "Pommel": 50, "Wraps": 140}

def mat(name, rgb, metal=0.0, rough=0.5):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    return m

WOOD, IRON, LEATHER = mat("Wood", (0.36, 0.22, 0.11), 0, 0.7), mat("Iron", (0.4, 0.4, 0.43), 0.4, 0.4), mat("Leather", (0.12, 0.07, 0.04), 0, 0.85)

def ring(r, z, n=8, phase=math.pi / 8):
    return [Vector((r * math.cos(2 * math.pi * k / n + phase), r * math.sin(2 * math.pi * k / n + phase), z)) for k in range(n)]

def loft(rings, cap0=True, cap1=True):
    bm = bmesh.new()
    vr = [[bm.verts.new(c) for c in r] for r in rings]
    for a, b in zip(vr, vr[1:]):
        n = len(a)
        if len(b) == 1:
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[0]))
        else:
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    if cap0 and len(vr[0]) > 2:
        bm.faces.new(list(reversed(vr[0])))
    if cap1 and len(vr[-1]) > 2:
        bm.faces.new(vr[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def merge_into(dst, src):
    m = {}
    for v in src.verts:
        m[v] = dst.verts.new(v.co)
    for f in src.faces:
        dst.faces.new([m[v] for v in f.verts])
    src.free()

def obj(name, bm, m):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(m)
    bpy.context.scene.collection.objects.link(o)
    return o

HZ = 0.86  # head centre height on the haft
obj("Haft", loft([ring(0.017, 0.0), ring(0.018, 0.5), ring(0.016, 0.95)]), WOOD)

# head: a block 0.11 (Y, striking axis) x 0.075 x 0.085 with 1-segment chamfers = an octagonal prism along Y
hx, hz, c = 0.053, 0.06, 0.016  # 1.4x for game readability
sec = [(-hx + c, -hz), (hx - c, -hz), (hx, -hz + c), (hx, hz - c), (hx - c, hz), (-hx + c, hz), (-hx, hz - c), (-hx, -hz + c)]
bm = bmesh.new()
front = [bm.verts.new(Vector((x, -0.155, HZ + z))) for x, z in sec]   # striking face at -Y
back = [bm.verts.new(Vector((x, 0.042, HZ + z))) for x, z in sec]
for i in range(8):
    j = (i + 1) % 8
    bm.faces.new((front[i], front[j], back[j], back[i]))
bm.faces.new(list(reversed(front)))
bm.faces.new(back)
obj("Head", bm, IRON)

# spikes: back spike (square pyramid along +Y) + top spike (square pyramid along +Z)
bm = bmesh.new()
merge_into(bm, loft([[Vector((-0.031, 0.042, HZ - 0.031)), Vector((0.031, 0.042, HZ - 0.031)), Vector((0.031, 0.042, HZ + 0.031)), Vector((-0.031, 0.042, HZ + 0.031))], [Vector((0, 0.21, HZ + 0.014))]], cap0=True, cap1=False))
merge_into(bm, loft([ring(0.024, HZ + 0.06, 4, math.pi / 4), [Vector((0, -0.03, HZ + 0.17))]], cap0=True, cap1=False))
obj("Spikes", bm, IRON)

obj("Pommel", loft([ring(0.022, -0.035), ring(0.026, -0.02), ring(0.022, 0.0)]), IRON)

# grip wraps: 4 slightly proud rings on the lower haft
bm = bmesh.new()
for z0 in (0.04, 0.12, 0.20, 0.28):
    merge_into(bm, loft([ring(0.0205, z0), ring(0.0205, z0 + 0.05)]))
obj("Wraps", bm, LEATHER)
