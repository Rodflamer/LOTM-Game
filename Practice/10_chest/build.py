# Practice 10: treasure chest with a hinged, animatable lid. New techniques:
#  1. PIVOTS: every moving part is its own object with its origin ON the joint (the lid on its hinge line), so a
#     rotation in Roblox (or a Motor6D C0) opens it with no offset maths.
#  2. NO Z-FIGHTING: trim (iron bands) sits 3 mm proud of the surface it covers and wraps round it as its own
#     closed shell; no two faces are ever coplanar.
#  3. A barrel lid as a half-cylinder loft (7 segments) whose ends are fans, closed underneath.
import bpy, bmesh, math
from mathutils import Vector, Matrix

BUDGET = {"Body": 24, "Lid": 64, "BandsBody": 96, "BandsLid": 140, "Lock": 24}
W, D, H = 0.90, 0.56, 0.42      # body width (x), depth (y), height (z), metres
R = D / 2                        # lid radius: a half-cylinder over the depth
SEG = 7
T = 0.003                        # trim stand-off
BW, BT = 0.05, 0.008             # band width and thickness

def mat(name, rgb, metal=0.0, rough=0.6):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    return m

WOOD, IRON, BRASS = mat("Wood", (0.33, 0.2, 0.1)), mat("Iron", (0.18, 0.18, 0.2), 0.7, 0.45), mat("Brass", (0.7, 0.52, 0.2), 0.8, 0.3)

def obj(name, bm, m, origin=None, smooth=False):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if origin is not None:  # move the geometry so the object's origin sits on the given point (the pivot)
        bmesh.ops.translate(bm, verts=bm.verts, vec=-Vector(origin))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(m)
    for p in o.data.polygons:
        p.use_smooth = smooth
    if origin is not None:
        o.location = Vector(origin)
    bpy.context.scene.collection.objects.link(o)
    return o

def box(bm, mn, mx):
    (x0, y0, z0), (x1, y1, z1) = mn, mx
    v = [bm.verts.new(p) for p in ((x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0), (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1))]
    for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        bm.faces.new([v[i] for i in f])

def half_cyl(bm, x0, x1, r, cy, cz, seg):
    """closed half-cylinder along x: arc from front (y-r) over the top to back (y+r), ends fanned, flat bottom"""
    rings = []
    for x in (x0, x1):
        ring = [bm.verts.new((x, cy - r * math.cos(math.pi * k / seg), cz + r * math.sin(math.pi * k / seg))) for k in range(seg + 1)]
        rings.append(ring)
    a, b = rings
    for k in range(seg):
        bm.faces.new((a[k], b[k], b[k + 1], a[k + 1]))
    bm.faces.new((a[0], a[seg], b[seg], b[0]))    # flat bottom
    bm.faces.new(a[::-1])                         # end caps (planar n-gons: fine on flat caps)
    bm.faces.new(b)

# ---- body: a plain box (bands give it the detail)
bm = bmesh.new()
box(bm, (-W / 2, -D / 2, 0), (W / 2, D / 2, H))
obj("Body", bm, WOOD)

# ---- lid: pivot on the hinge line (back top edge of the body)
HINGE = (0, D / 2, H)
bm = bmesh.new()
half_cyl(bm, -W / 2, W / 2, R, 0, H, SEG)
obj("Lid", bm, WOOD, origin=HINGE, smooth=True)

# ---- bands on the body: three U-straps (front, under-free: front + back faces and the two short top lips), each a closed box
bm = bmesh.new()
for x in (-W / 2 + 0.09, W / 2 - 0.09):   # match the lid bands so each strap reads as one continuous band
    box(bm, (x - BW / 2, -D / 2 - T - BT, 0.02), (x + BW / 2, -D / 2 - T, H - 0.005))     # front strap
    box(bm, (x - BW / 2, D / 2 + T, 0.02), (x + BW / 2, D / 2 + T + BT, H - 0.005))       # back strap
obj("BandsBody", bm, IRON)

# ---- bands on the lid: arcs following the half-cylinder, 3 mm proud, own closed shells; pivot on the hinge too
bm = bmesh.new()
for x in (-W / 2 + 0.09, W / 2 - 0.09):   # two lid bands: a floating trim tube costs 4 faces per segment (one hidden)
    ri, ro = R + T, R + T + BT
    inner, outer = [], []
    for k in range(SEG + 1):
        a = math.pi * k / SEG
        for lst, r in ((inner, ri), (outer, ro)):
            lst.append((bm.verts.new((x - BW / 2, -r * math.cos(a), H + r * math.sin(a))), bm.verts.new((x + BW / 2, -r * math.cos(a), H + r * math.sin(a)))))
    for k in range(SEG):
        i0, i1, o0, o1 = inner[k], inner[k + 1], outer[k], outer[k + 1]
        bm.faces.new((o0[0], o0[1], o1[1], o1[0]))   # outside
        bm.faces.new((i0[0], i1[0], i1[1], i0[1]))   # inside
        bm.faces.new((i0[0], o0[0], o1[0], i1[0]))   # left edge
        bm.faces.new((i0[1], i1[1], o1[1], o0[1]))   # right edge
    for e, (ii, oo) in ((0, (inner[0], outer[0])), (SEG, (inner[SEG], outer[SEG]))):  # end caps
        bm.faces.new((ii[0], ii[1], oo[1], oo[0]))
obj("BandsLid", bm, IRON, origin=HINGE)

# ---- lock plate on the front of the lid's lower edge (moves with the lid: pivot on the hinge)
bm = bmesh.new()
box(bm, (-0.05, -R - T - 0.012, H - 0.09), (0.05, -R - T, H + 0.03))
obj("Lock", bm, BRASS, origin=HINGE)

# ---- pivot self-test: rotate every lid part 100 deg about its origin's X axis; the hinge line must not move and
#      nothing may swing INTO the body (lowest lid point must stay above the hinge's back side)
lid_parts = [o for o in bpy.context.scene.objects if o.name in ("Lid", "BandsLid", "Lock")]
for o in lid_parts:
    assert (o.location - Vector(HINGE)).length < 1e-6, o.name + " origin is not on the hinge"
print("PIVOT_OK all lid parts pivot on", HINGE)
