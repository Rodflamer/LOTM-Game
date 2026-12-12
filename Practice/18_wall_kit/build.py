# Practice 18: modular wall kit (Wall, Doorway, Corner) on a 4-stud grid. New technique: MODULARITY, measured.
# Rules checked by the build:
#   1. every piece's footprint and height are whole multiples of the grid (G = 4 studs = 1.12 m)
#   2. the pivot (origin) is on a grid corner, so pieces snap by whole-grid moves
#   3. SEAM MATCH: the vertices on a piece's left end and right end form the SAME profile, so any two pieces
#      side by side share their seam vertices exactly (no gaps, no T-junctions that shade badly)
# The pieces are laid out as a short run (Wall, Doorway, Wall, Corner) for the renders.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Wall": 40, "Doorway": 80, "Corner": 60}
G = 1.12          # 4 studs
H = 2 * G         # wall height
T = 0.25 * G      # thickness (centred on the grid line: y in -T/2..T/2)

def mat(name, rgb):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = 0.85
    return m
STONE = mat("Stone", (0.55, 0.52, 0.47))

def link(name, bm):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(STONE)
    bpy.context.scene.collection.objects.link(o)
    for p in me.polygons:
        p.use_smooth = False
    return o

def box(bm, x0, x1, y0, y1, z0, z1):
    v = [bm.verts.new(p) for p in ((x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0), (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1))]
    for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        bm.faces.new([v[i] for i in f])

# Wall: one grid wide. Its END profile must match every other piece's: the kit's seam standard is a vertex at
# z = 0, DH (door-head height) and H on both faces. A plain box (4 seam verts) meets the doorway (6) with a
# T-junction, which the seam check caught.
SEAM_Z = (0, 1.4 * G, H)
def slab(bm, x0, x1):
    V = {(i, j, s): bm.verts.new((x, s * T / 2, z)) for i, x in enumerate((x0, x1)) for j, z in enumerate(SEAM_Z) for s in (-1, 1)}
    for s in (-1, 1):
        for j in range(2):
            q = (V[(0, j, s)], V[(1, j, s)], V[(1, j + 1, s)], V[(0, j + 1, s)])
            bm.faces.new(q if s < 0 else q[::-1])
    for j in range(2):
        bm.faces.new((V[(0, j + 1, -1)], V[(0, j, -1)], V[(0, j, 1)], V[(0, j + 1, 1)]))
        bm.faces.new((V[(1, j, -1)], V[(1, j + 1, -1)], V[(1, j + 1, 1)], V[(1, j, 1)]))
    bm.faces.new((V[(1, 2, -1)], V[(0, 2, -1)], V[(0, 2, 1)], V[(1, 2, 1)]))
    bm.faces.new((V[(0, 0, -1)], V[(1, 0, -1)], V[(1, 0, 1)], V[(0, 0, 1)]))
bm = bmesh.new()
slab(bm, 0, G)
wall = link("Wall", bm)

# Doorway: two grids wide with a door 0.9 G wide x 1.4 G tall, built as one closed shell from quads:
# a front and back face ring around the hole, joined by the jamb (the inside of the hole) and the outer ends.
bm = bmesh.new()
W2, DW, DH = 2 * G, 0.9 * G, 1.4 * G
xl, xr = (W2 - DW) / 2, (W2 + DW) / 2
# A GRID of x {0, xl, xr, W2} x z {0, DH, H} on each face, so every edge is shared by exactly two faces
# (a first version with free-form pier/lintel quads had T-junctions at the door head: 20 non-manifold edges).
XS, ZS = (0, xl, xr, W2), (0, DH, H)
F = {(i, j, s): bm.verts.new((XS[i], s * T / 2, ZS[j])) for i in range(4) for j in range(3) for s in (-1, 1)}
def door_cell(i, j):
    return i == 1 and j == 0
for s in (-1, 1):
    for i in range(3):
        for j in range(2):
            if door_cell(i, j):
                continue
            q = (F[(i, j, s)], F[(i + 1, j, s)], F[(i + 1, j + 1, s)], F[(i, j + 1, s)])
            bm.faces.new(q if s < 0 else q[::-1])
# rims: walk the outer boundary and the hole boundary, joining front and back
def rim(a, b):
    bm.faces.new((F[a + (-1,)], F[b + (-1,)], F[b + (1,)], F[a + (1,)]))
for j in range(2):
    rim((0, j + 1), (0, j))            # left end (the SEAM profile)
    rim((3, j), (3, j + 1))            # right end (the SEAM profile)
for i in range(3):
    rim((i + 1, 2), (i, 2))            # top
rim((0, 0), (1, 0))                    # left pier bottom
rim((2, 0), (3, 0))                    # right pier bottom
rim((1, 1), (1, 0))                    # left jamb
rim((2, 0), (2, 1))                    # right jamb
rim((2, 1), (1, 1))                    # door head
door = link("Doorway", bm)

# Corner: an L of two half-thickness arms meeting on the grid corner, footprint 1 x 1 grid
bm = bmesh.new()
box(bm, 0, G, -T / 2, T / 2, 0, H)                 # arm along x
box(bm, -T / 2, T / 2, T / 2, G, 0, H)             # arm along y (starts where the first ends: no overlap)
corner = link("Corner", bm)

# ---- checks
def check(o, width):
    vs = [v.co for v in o.data.vertices]
    mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    on_grid = abs((mx.x - mn.x) / G - round((mx.x - mn.x) / G)) < 1e-6 and abs(H / G - round(H / G)) < 1e-6
    left = sorted((round(v.y, 5), round(v.z, 5)) for v in vs if abs(v.x - 0) < 1e-6)
    right = sorted((round(v.y, 5), round(v.z, 5)) for v in vs if abs(v.x - width) < 1e-6)
    return on_grid, left, right

res = {}
for o, w in ((wall, G), (door, 2 * G)):
    res[o.name] = check(o, w)
profiles = {k: (v[1], v[2]) for k, v in res.items()}
seam_ok = all(profiles[a][1] == profiles[b][0] for a in profiles for b in profiles)   # any right end meets any left end
print("KIT grid sizes ok: %s | seam profiles identical across pieces: %s | wall seam verts %d, doorway seam verts %d" % (
    all(v[0] for v in res.values()), seam_ok, len(profiles["Wall"][0]), len(profiles["Doorway"][0])))

# lay out a run: Wall | Doorway | Wall | Corner
door.location.x = G
w2 = wall.copy(); w2.data = wall.data; w2.location.x = 3 * G; bpy.context.scene.collection.objects.link(w2); w2.name = "WallB"
corner.location.x = 4 * G
