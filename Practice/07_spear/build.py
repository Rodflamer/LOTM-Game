# Practice 07: spear, 2.1 m overall. Octagonal tapered shaft along +Z, leaf blade (diamond section, width profile),
# socket ferrule, butt cap.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Shaft": 60, "Blade": 160, "Socket": 70, "Butt": 50}

def mat(name, rgb, metal=0.0, rough=0.5):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    return m

WOOD, STEEL = mat("Ash", (0.5, 0.36, 0.2), 0, 0.65), mat("Steel", (0.55, 0.56, 0.6), 0.4, 0.35)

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

def obj(name, bm, m):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(m)
    bpy.context.scene.collection.objects.link(o)
    return o

obj("Shaft", loft([ring(0.016, 0.0), ring(0.0145, 1.8)]), WOOD)
obj("Butt", loft([ring(0.018, -0.06), ring(0.0175, -0.005), ring(0.0165, 0.04)]), STEEL)
obj("Socket", loft([ring(0.018, 1.74), ring(0.017, 1.86), ring(0.012, 1.92)]), STEEL)

# leaf blade: diamond section (edge, midrib, edge, midrib) with a leaf-shaped width profile, ending in a point
rings = []
for i in range(9):
    s = i / 8
    z = 1.92 + 0.26 * s
    w = 0.045 * math.sin(math.pi * (0.15 + 0.85 * s) ** 0.8) if s < 1 else 0.0  # widest a third of the way up
    w = max(w, 0.012) if s < 0.95 else w
    t = 0.008 * (1 - 0.6 * s) + 0.002
    rings.append([Vector((-w, 0, z)), Vector((0, -t, z)), Vector((w, 0, z)), Vector((0, t, z))])
rings[-1] = [Vector((0, 0, 1.92 + 0.26 + 0.02))]
obj("Blade", loft(rings, cap0=True, cap1=False), STEEL)
