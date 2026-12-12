# Practice 02: wooden crate, 0.6 m cube. Game topology: a recessed panel box + a frame of closed boards
# (12 edge boards + 2 diagonal braces on the front/back). Flat faces carry no extra edges.
import bpy, bmesh, math
from mathutils import Vector, Matrix

BUDGET = {"Panels": 24, "Frame": 280}

def mat(name, rgb, rough=0.8):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    return m

LIGHT, DARK = mat("WoodLight", (0.55, 0.38, 0.2)), mat("WoodDark", (0.3, 0.19, 0.09))

def add_box(bm, center, size, rot=Matrix.Identity(3)):
    hx, hy, hz = size[0] / 2, size[1] / 2, size[2] / 2
    vs = []
    for x, y, z in ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1)):
        vs.append(bm.verts.new(Vector(center) + rot @ Vector((x * hx, y * hy, z * hz))))
    for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        bm.faces.new([vs[i] for i in f])

def obj(name, bm, m):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(m)
    bpy.context.scene.collection.objects.link(o)
    return o

S, B, T = 0.6, 0.06, 0.02  # crate size, board width, board thickness
# panels: the body, inset so the boards stand proud by T
bm = bmesh.new()
add_box(bm, (0, 0, S / 2), (S - 2 * T, S - 2 * T, S - 2 * T))
obj("Panels", bm, LIGHT)

bm = bmesh.new()
h = S / 2 - B / 2
L = S
# 12 edge boards: 4 along X, 4 along Y, 4 along Z. Boards along X/Y span the full side; Z boards fit between them.
for sy in (-1, 1):
    for sz in (0, 1):
        add_box(bm, (0, sy * h, B / 2 + sz * (S - B)), (L, B, B))
for sx in (-1, 1):
    for sz in (0, 1):
        add_box(bm, (sx * h, 0, B / 2 + sz * (S - B)), (B, L - 2 * B - 0.004, B))
for sx in (-1, 1):
    for sy in (-1, 1):
        add_box(bm, (sx * h, sy * h, S / 2), (B, B, S - 2 * B - 0.004))
# diagonal braces on the front (-Y) and back (+Y): one board corner to corner, sunk into the frame
diag = math.hypot(S - 2 * B, S - 2 * B)
ang = math.atan2(S - 2 * B, S - 2 * B)
for sy in (-1, 1):
    rot = Matrix.Rotation(ang * sy, 3, "Y")
    add_box(bm, (0, sy * (S / 2 - T / 2), S / 2), (diag, T, B), rot)
obj("Frame", bm, DARK)
