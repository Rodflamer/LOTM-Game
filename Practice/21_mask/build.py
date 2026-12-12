# Practice 21: half-face mask, modelled as ONE HALF and mirrored. New technique: SYMMETRY, measured.
# The right half is a curved grid (wrapping round the face) with an eye hole (a missing cell), given thickness with
# Solidify, then Mirror (X) with merge. Measured: centre-seam verts (must all sit exactly on x=0 and be welded),
# doubles, open edges, and the symmetry error (every vert vs its mirror image's nearest vert).
# Variant A mirrors with the half's centre verts 2 mm off x=0 (a classic modelling slip) to show what the checks catch.
import bpy, bmesh, math
from mathutils import Vector
from mathutils.kdtree import KDTree

BUDGET = {"Mask": 600}

def mat(name, rgb, metal=0.4):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = 0.4
    return m
MASKM = mat("Lacquer", (0.6, 0.1, 0.1))

NU, NV = 6, 7          # columns from the centre outward, rows from chin to brow
R, HGT = 0.09, 0.15    # face radius, mask height (m)
def half(offset, order=("S", "M")):
    bm = bmesh.new()
    V = {}
    for i in range(NU + 1):
        a = (i / NU) * math.radians(100)              # wrap 100 deg round to the side
        for j in range(NV + 1):
            z = HGT * j / NV
            r = R * (1 - 0.25 * abs(j / NV - 0.55))       # narrower at chin and brow
            x = r * math.sin(a) + (offset if i == 0 else 0)
            y = -r * math.cos(a) - 0.015 * math.sin(math.pi * j / NV) * (1 - i / NU)   # nose ridge forward at the centre
            V[(i, j)] = bm.verts.new((x, y, z))
    eye = {(1, 4), (2, 4)}                             # eye hole: two cells, brow height
    for i in range(NU):
        for j in range(NV):
            if (i, j) in eye:
                continue
            bm.faces.new((V[(i, j)], V[(i, j + 1)], V[(i + 1, j + 1)], V[(i + 1, j)]))
    me = bpy.data.meshes.new("half")
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new("Mask", me)
    bpy.context.scene.collection.objects.link(o)
    o.data.materials.append(MASKM)
    for name in order:   # the ORDER of the modifiers is the experiment
        if name == "S":
            s = o.modifiers.new("S", "SOLIDIFY"); s.thickness = 0.004; s.offset = 1
        else:
            mm = o.modifiers.new("M", "MIRROR"); mm.use_axis[0] = True; mm.use_mirror_merge = True; mm.merge_threshold = 0.001; mm.use_clip = True
    bpy.context.view_layer.objects.active = o
    for name in order:
        bpy.ops.object.modifier_apply(modifier=name)
    return o

def report(o):
    bm = bmesh.new(); bm.from_mesh(o.data)
    seam = [v for v in bm.verts if abs(v.co.x) < 1e-5]
    near = [v for v in bm.verts if 1e-5 <= abs(v.co.x) < 0.005]
    dbl = len(bmesh.ops.find_doubles(bm, verts=bm.verts, dist=1e-4)["targetmap"])
    open_e = sum(1 for e in bm.edges if not e.is_manifold)
    kd = KDTree(len(bm.verts))
    for i, v in enumerate(bm.verts):
        kd.insert(v.co, i)
    kd.balance()
    sym = max(kd.find(Vector((-v.co.x, v.co.y, v.co.z)))[2] for v in bm.verts)
    bm.free()
    return len(seam), len(near), dbl, open_e, sym

A = half(0.002)
ra = report(A)
bpy.data.objects.remove(A)
B = half(0.0)
rb = report(B)
bpy.data.objects.remove(B)
C = half(0.0, order=("M", "S"))   # mirror the SURFACE first (one welded sheet), then give it thickness
rc = report(C)
B = C
for p in B.data.polygons:
    p.use_smooth = True
print("MIRROR A (centre 2 mm off): seam verts on x=0 %d, verts within 5 mm of the centre %d, doubles %d, non-manifold %d, symmetry error %.4f" % ra)
print("MIRROR B (centre on x=0):   seam verts on x=0 %d, verts within 5 mm of the centre %d, doubles %d, non-manifold %d, symmetry error %.4f" % rb)
print("MIRROR C (mirror THEN solidify): seam verts on x=0 %d, verts within 5 mm of the centre %d, doubles %d, non-manifold %d, symmetry error %.4f" % rc)
