# Practice 08: nasal helmet. 16-sided dome closing to a point, brow band, nose guard, two cheek plates.
# The dome is a shell with thickness (outer + inner surface joined at the rim) so it is closed and reads from inside.
import bpy, bmesh, math
from mathutils import Vector, Matrix

BUDGET = {"Dome": 420, "Band": 140, "Nasal": 40, "Cheeks": 60}
N = 16
R = 0.125

def mat(name, rgb, metal=0.0, rough=0.5):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    return m

STEEL, BRASS = mat("Steel", (0.5, 0.51, 0.55), 0.4, 0.4), mat("Brass", (0.6, 0.45, 0.2), 0.5, 0.35)

def obj(name, bm, m):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(m)
    bpy.context.scene.collection.objects.link(o)
    return o

def ring(r, z, n=N):
    return [Vector((r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n), z)) for k in range(n)]

# dome profile: (radius, height) from the rim up; slightly pointed (spangenhelm) top
prof = [(1.0, 0.0), (1.0, 0.25), (0.93, 0.55), (0.75, 0.85), (0.45, 1.1), (0.0, 1.32)]
T = 0.006
bm = bmesh.new()
outer = [[bm.verts.new(v) for v in ring(R * r, R * h)] for r, h in prof[:-1]]
inner = [[bm.verts.new(v) for v in ring(R * r - T, R * h - (T if i > 0 else 0))] for i, (r, h) in enumerate(prof[:-1])]
tip_o, tip_i = bm.verts.new(Vector((0, 0, R * prof[-1][1]))), bm.verts.new(Vector((0, 0, R * prof[-1][1] - T * 1.5)))
for rings, tip, flip in ((outer, tip_o, False), (inner, tip_i, True)):
    for A, B in zip(rings, rings[1:]):
        for k in range(N):
            f = (A[k], A[(k + 1) % N], B[(k + 1) % N], B[k])
            bm.faces.new(f[::-1] if flip else f)
    for k in range(N):
        f = (rings[-1][k], rings[-1][(k + 1) % N], tip)
        bm.faces.new(f[::-1] if flip else f)
for k in range(N):  # rim joins outer and inner
    bm.faces.new((outer[0][(k + 1) % N], outer[0][k], inner[0][k], inner[0][(k + 1) % N]))
dome = obj("Dome", bm, STEEL)
for p_ in dome.data.polygons:
    p_.use_smooth = True  # a round shell: smooth normals, so 16 sides read as round

# brow band: a rectangular-section hoop round the rim
bm = bmesh.new()
sec = [(R - 0.002, 0.0), (R + 0.008, 0.0), (R + 0.008, 0.03), (R - 0.002, 0.03)]
rs = [[bm.verts.new(Vector((r * math.cos(2 * math.pi * k / N), r * math.sin(2 * math.pi * k / N), z))) for r, z in sec] for k in range(N)]
for k in range(N):
    A, B = rs[k], rs[(k + 1) % N]
    for i in range(4):
        bm.faces.new((A[i], A[(i + 1) % 4], B[(i + 1) % 4], B[i]))
obj("Band", bm, BRASS)

def add_box(bm, c, s, rot=Matrix.Identity(3)):
    hx, hy, hz = s[0] / 2, s[1] / 2, s[2] / 2
    vs = [bm.verts.new(Vector(c) + rot @ Vector((x * hx, y * hy, z * hz))) for x, y, z in ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1))]
    for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        bm.faces.new([vs[i] for i in f])

# nose guard: front is -Y; a tapered bar hanging from the band
bm = bmesh.new()
top = [Vector((-0.012, -R - 0.009, 0.02)), Vector((0.012, -R - 0.009, 0.02)), Vector((0.012, -R + 0.001, 0.02)), Vector((-0.012, -R + 0.001, 0.02))]
bot = [Vector((-0.008, -R - 0.006, -0.07)), Vector((0.008, -R - 0.006, -0.07)), Vector((0.008, -R + 0.002, -0.07)), Vector((-0.008, -R + 0.002, -0.07))]
vt, vb = [bm.verts.new(v) for v in top], [bm.verts.new(v) for v in bot]
for i in range(4):
    bm.faces.new((vt[i], vt[(i + 1) % 4], vb[(i + 1) % 4], vb[i]))
bm.faces.new(vt[::-1])
bm.faces.new(vb)
obj("Nasal", bm, STEEL)

# cheek plates: explicit vertices (no rotation sign to guess): tops at the rim, bottoms 2.3 cm in toward the jaw
bm = bmesh.new()
for sx in (-1, 1):
    xt, xb = sx * (R - 0.001), sx * (R - 0.024)
    top = [Vector((xt - 0.003, -0.065, 0.005)), Vector((xt + 0.003, -0.065, 0.005)), Vector((xt + 0.003, 0.005, 0.005)), Vector((xt - 0.003, 0.005, 0.005))]
    bot = [Vector((xb - 0.003, -0.06, -0.09)), Vector((xb + 0.003, -0.06, -0.09)), Vector((xb + 0.003, -0.005, -0.09)), Vector((xb - 0.003, -0.005, -0.09))]
    vt, vb = [bm.verts.new(v) for v in top], [bm.verts.new(v) for v in bot]
    for i in range(4):
        bm.faces.new((vt[i], vt[(i + 1) % 4], vb[(i + 1) % 4], vb[i]))
    bm.faces.new(vt[::-1])
    bm.faces.new(vb)
obj("Cheeks", bm, STEEL)
