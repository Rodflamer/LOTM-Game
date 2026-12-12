# Practice 19: wall kit v2. ONE generic builder for every piece: a face grid (columns XS x the kit's seam rows ZS)
# with some cells left out (door, window), front + back faces, and rims generated automatically on every boundary
# edge (outer ends, top, bottom, and the inside of every opening). Pieces: Wall, Doorway, Window, Corner.
# Kit rule found in 18: every horizontal line any piece uses must be in the SEAM rows, or a piece that needs an
# extra row (a window sill) puts a T-junction on its own end columns and on every neighbour's seam.
import bpy, bmesh, math
from mathutils import Vector, Matrix

G = 1.12
H = 2 * G
T = 0.25 * G
SILL, HEAD = 0.55 * G, 1.4 * G
ZS = (0, SILL, HEAD, H)                       # the seam standard: shared by every piece
BUDGET = {"Wall": 40, "Doorway": 80, "Window": 80, "Corner": 100}

def mat(name, rgb):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = 0.85
    return m
STONE = mat("Stone", (0.55, 0.52, 0.47))

def grid_piece(bm, XS, missing=(), xform=Matrix.Identity(4)):
    nx, nz = len(XS) - 1, len(ZS) - 1
    V = {}
    def v(i, j, s):
        k = (i, j, s)
        if k not in V:
            V[k] = bm.verts.new(xform @ Vector((XS[i], s * T / 2, ZS[j])))
        return V[k]
    present = lambda i, j: 0 <= i < nx and 0 <= j < nz and (i, j) not in missing
    for i in range(nx):
        for j in range(nz):
            if not present(i, j):
                continue
            for s in (-1, 1):
                q = (v(i, j, s), v(i + 1, j, s), v(i + 1, j + 1, s), v(i, j + 1, s))
                bm.faces.new(q if s < 0 else q[::-1])
            # rims: any cell side whose neighbour is absent gets a quad joining front and back
            for (di, dj), (a, b) in (((-1, 0), ((i, j + 1), (i, j))), ((1, 0), ((i + 1, j), (i + 1, j + 1))),
                                     ((0, -1), ((i, j), (i + 1, j))), ((0, 1), ((i + 1, j + 1), (i, j + 1)))):
                if not present(i + di, j + dj):
                    bm.faces.new((v(*a, -1), v(*b, -1), v(*b, 1), v(*a, 1)))

def link(name, bm):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(STONE)
    bpy.context.scene.collection.objects.link(o)
    return o

bm = bmesh.new(); grid_piece(bm, (0, G)); wall = link("Wall", bm)
W2, DW = 2 * G, 0.9 * G
xl, xr = (W2 - DW) / 2, (W2 + DW) / 2
bm = bmesh.new(); grid_piece(bm, (0, xl, xr, W2), missing={(1, 0), (1, 1)}); door = link("Doorway", bm)
wl, wr = 0.25 * G, 0.75 * G
bm = bmesh.new(); grid_piece(bm, (0, wl, wr, G), missing={(1, 1)}); window = link("Window", bm)
# Corner: an arm along +x and an arm along +y (rotated copy), meeting at the origin; each free end is a standard seam
bm = bmesh.new()
grid_piece(bm, (T / 2, G))
grid_piece(bm, (T / 2, G), xform=Matrix.Rotation(math.radians(90), 4, "Z"))
grid_piece(bm, (-T / 2, T / 2))               # the post at the corner closes the gap between the two arms
# weld: the arms' inner end caps and the post's sides are the SAME squares back to back (16 doubled verts in v1).
# Merge the verts, then delete every face that now has an identical twin (both are inside the solid).
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
bm.verts.index_update()   # indices are stale after remove_doubles: refresh them before using them as keys
seen = {}
for f in bm.faces:
    seen.setdefault(frozenset(v.index for v in f.verts), []).append(f)
bmesh.ops.delete(bm, geom=[f for fs in seen.values() if len(fs) > 1 for f in fs], context="FACES_ONLY")
corner = link("Corner", bm)

# ---- checks: grid-multiple widths and identical seam profiles on every free end
def ends(o, axis, at):
    vs = [v.co for v in o.data.vertices]
    other = 1 - axis
    return sorted((round(v[other] if axis == 0 else v[0], 5), round(v.z, 5)) for v in vs if abs(v[axis] - at) < 1e-6)
def norm(prof):  # profile relative to the wall centre line
    return sorted((round(abs(a), 5), z) for a, z in prof)
profiles = {"Wall L": ends(wall, 0, 0), "Wall R": ends(wall, 0, G), "Doorway L": ends(door, 0, 0), "Doorway R": ends(door, 0, W2),
            "Window L": ends(window, 0, 0), "Window R": ends(window, 0, G), "Corner X end": ends(corner, 0, G), "Corner Y end": ends(corner, 1, G)}
ref = norm(profiles["Wall L"])
bad = [k for k, p in profiles.items() if norm(p) != ref]
print("KIT2 seam rows %s | ends checked %d | mismatched: %s | widths in grid units: wall %g, doorway %g, window %g" % (
    ",".join("%.2f" % z for z in ZS), len(profiles), bad or "none", 1, W2 / G, 1))
door.location.x, window.location.x, corner.location.x = G, 3 * G, 4 * G + 0.0
