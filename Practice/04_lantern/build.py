# Practice 04: hanging lantern, 0.32 m tall. Octagonal base + roof, 4 corner posts, glass core, carry ring.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Base": 70, "Roof": 70, "Posts": 50, "Glass": 50, "Ring": 100}

def mat(name, rgb, metal=0.0, rough=0.5, emit=None):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = 3.0
    return m

IRON, GLASS = mat("Iron", (0.12, 0.12, 0.13), 0.5, 0.5), mat("Glow", (1.0, 0.7, 0.3), 0, 0.2, emit=(1.0, 0.6, 0.2))

def oct_ring(r, z, n=8, phase=math.pi / 8):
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

def obj(name, bm, m):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(m)
    bpy.context.scene.collection.objects.link(o)
    return o

obj("Base", loft([oct_ring(0.075, 0.0), oct_ring(0.085, 0.012), oct_ring(0.085, 0.03), oct_ring(0.07, 0.04)]), IRON)
obj("Glass", loft([oct_ring(0.055, 0.04), oct_ring(0.055, 0.2)]), GLASS)
obj("Roof", loft([oct_ring(0.085, 0.2), oct_ring(0.085, 0.215), oct_ring(0.05, 0.25), [Vector((0, 0, 0.275))]], cap0=True, cap1=False), IRON)

def add_box(bm, c, s):
    hx, hy, hz = s[0] / 2, s[1] / 2, s[2] / 2
    vs = [bm.verts.new(Vector(c) + Vector((x * hx, y * hy, z * hz))) for x, y, z in ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1))]
    for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        bm.faces.new([vs[i] for i in f])
bm = bmesh.new()
for k in range(4):
    a = math.pi / 4 + k * math.pi / 2
    add_box(bm, (0.07 * math.cos(a), 0.07 * math.sin(a), 0.12), (0.012, 0.012, 0.16))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
obj("Posts", bm, IRON)

# carry ring: a half torus over the roof tip, 8 segments of a 4-sided section, closed with end caps
bm = bmesh.new()
R, r = 0.045, 0.006
segs = []
for k in range(9):
    a = math.pi * k / 8
    ctr = Vector((R * math.cos(a), 0, 0.27 + R * math.sin(a)))
    out = Vector((math.cos(a), 0, math.sin(a)))
    side = Vector((0, 1, 0))
    segs.append([bm.verts.new(ctr + out * r * math.cos(t) + side * r * math.sin(t)) for t in (0, math.pi / 2, math.pi, 3 * math.pi / 2)])
for A, B in zip(segs, segs[1:]):
    for i in range(4):
        bm.faces.new((A[i], A[(i + 1) % 4], B[(i + 1) % 4], B[i]))
bm.faces.new(list(reversed(segs[0])))
bm.faces.new(segs[-1])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
obj("Ring", bm, IRON)
