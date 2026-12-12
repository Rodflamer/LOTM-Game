# Practice 03: round shield, 0.6 m, domed front, rim, boss, back strap + handle. Face = +Y (front), centre at origin.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Body": 220, "Rim": 220, "Boss": 110, "Straps": 60}
N = 24
R = 0.30

def mat(name, rgb, metal=0.0, rough=0.6):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    return m

WOOD, IRON, LEATHER = mat("Wood", (0.42, 0.24, 0.1), 0, 0.75), mat("Iron", (0.35, 0.35, 0.38), 0.4, 0.45), mat("Leather", (0.2, 0.11, 0.05), 0, 0.85)

def ring(r, y, n=N, phase=0.0):
    return [Vector((r * math.cos(2 * math.pi * k / n + phase), y, r * math.sin(2 * math.pi * k / n + phase))) for k in range(n)]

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

# body: flat back at y=0, dome to the front (y up to 0.05); the boss covers the dome's top so it ends in a small cap
obj("Body", loft([ring(R - 0.01, 0.0), ring(R - 0.01, 0.018), ring(0.18, 0.04), ring(0.07, 0.05)]), WOOD)

# rim: a rectangular-section hoop round the edge (closed torus of 4-sided section)
bm = bmesh.new()
sec = [(R - 0.016, -0.004), (R + 0.006, -0.004), (R + 0.006, 0.024), (R - 0.016, 0.024)]  # (radius, y)
rings = []
for k in range(N):
    a = 2 * math.pi * k / N
    rings.append([bm.verts.new(Vector((r * math.cos(a), y, r * math.sin(a)))) for r, y in sec])
for k in range(N):
    A, B = rings[k], rings[(k + 1) % N]
    for i in range(4):
        bm.faces.new((A[i], A[(i + 1) % 4], B[(i + 1) % 4], B[i]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
obj("Rim", bm, IRON)

# boss: domed iron cap over the centre, 12 sides
bossr = [ring(0.085, 0.044, 12), ring(0.085, 0.056, 12), ring(0.07, 0.085, 12), ring(0.04, 0.104, 12), [Vector((0, 0.11, 0))]]
obj("Boss", loft(bossr, cap0=True, cap1=False), IRON)

# straps on the back: forearm loop band + a hand grip bar (closed boxes)
def add_box(bm, c, s):
    hx, hy, hz = s[0] / 2, s[1] / 2, s[2] / 2
    vs = [bm.verts.new(Vector(c) + Vector((x * hx, y * hy, z * hz))) for x, y, z in ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1))]
    for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        bm.faces.new([vs[i] for i in f])
bm = bmesh.new()
add_box(bm, (0, -0.03, 0.1), (0.36, 0.012, 0.045))      # forearm strap
add_box(bm, (0.14, -0.018, 0.1), (0.02, 0.024, 0.045))   # strap rivet blocks
add_box(bm, (-0.14, -0.018, 0.1), (0.02, 0.024, 0.045))
add_box(bm, (0, -0.035, -0.08), (0.03, 0.03, 0.16))      # hand grip bar
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
obj("Straps", bm, LEATHER)
