# Practice 48: JOINING PARTS CLEANLY (follow-up to 47's kitbashed lamp post). Three ways to get the same lamp post:
#   A  kitbash + delete never-visible tris (47's result): cheap but open borders where shells meet
#   B  exact boolean UNION of the same 5 shells: one closed manifold surface
#   C  modelled joins: post stands ON the base (not sunk), collar and housing are separate closed parts, arm end has no
#      cap inside the post / housing (open end plugged into another part)
# Measured: tris, non-manifold edges, thin triangles (<10 deg), worst angle, and silhouette coverage vs A.
import bpy, bmesh, math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

BUDGET = {"Lamp": 900}

def cyl(bm, r, z0, z1, seg, caps=(True, True), axis="Z", off=Vector()):
    ring = lambda z: [bm.verts.new((r * math.cos(2 * math.pi * i / seg), r * math.sin(2 * math.pi * i / seg), z)) for i in range(seg)]
    a, b = ring(z0), ring(z1)
    for i in range(seg):
        bm.faces.new((a[i], a[(i + 1) % seg], b[(i + 1) % seg], b[i]))
    if caps[0]: bm.faces.new(a[::-1])
    if caps[1]: bm.faces.new(b)
    vs = a + b
    if axis == "X":
        bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(90), 3, "Y"), verts=vs)
    bmesh.ops.translate(bm, vec=off, verts=vs)

def box(bm, c, s):
    vs = bmesh.ops.create_cube(bm, size=1.0)["verts"]
    bmesh.ops.scale(bm, vec=s, verts=vs); bmesh.ops.translate(bm, vec=c, verts=vs)

def obj(name, bm):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o

def kit_parts():
    specs = [lambda bm: box(bm, Vector((0, 0, 0.15)), Vector((0.5, 0.5, 0.3))),
             lambda bm: cyl(bm, 0.08, -0.2, 3.0, 12),
             lambda bm: cyl(bm, 0.12, 0.25, 0.45, 12),
             lambda bm: cyl(bm, 0.04, 0.0, 0.8, 8, axis="X", off=Vector((0, 0, 2.85))),
             lambda bm: box(bm, Vector((0.8, 0, 2.75)), Vector((0.3, 0.3, 0.35)))]
    out = []
    for i, f in enumerate(specs):
        bm = bmesh.new(); f(bm); out.append(obj("K%d" % i, bm))
    return out

def stats(o):
    bm = bmesh.new(); bm.from_mesh(o.data)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    nm = sum(1 for e in bm.edges if not e.is_manifold)
    worst, thin = 180.0, 0
    for f in bm.faces:
        vs = [v.co for v in f.verts]
        angs = []
        for i in range(3):
            a, b, c = vs[i - 1], vs[i], vs[(i + 1) % 3]
            if (a - b).length > 1e-9 and (c - b).length > 1e-9: angs.append(math.degrees((a - b).angle(c - b)))
        m = min(angs) if angs else 0; worst = min(worst, m); thin += m < 10
    t = BVHTree.FromBMesh(bm); n = len(bm.faces); bm.free()
    return n, nm, thin, worst, t

def coverage(tree):
    hit = tot = 0; gold = math.pi * (3 - math.sqrt(5))
    for k in range(0, 162, 3):
        y = 1 - 2 * (k + 0.5) / 162; r = math.sqrt(1 - y * y); a = gold * k
        v = Vector((r * math.cos(a), r * math.sin(a), y))
        if v.z < -0.05: continue
        e = Vector((0.3, 0, 1.4)) + v * 8
        fwd = (Vector((0.3, 0, 1.4)) - e).normalized(); right = fwd.cross(Vector((0, 0, 1))).normalized(); up = right.cross(fwd)
        for i in range(-12, 13):
            for j in range(-12, 13):
                d = (fwd * 8 + right * i * 0.15 + up * j * 0.15).normalized()
                tot += 1; hit += tree.ray_cast(e, d)[0] is not None
    return hit / tot

rows = {}
# B: exact boolean union
parts = kit_parts()
base = parts[0]
for p in parts[1:]:
    m = base.modifiers.new("U", "BOOLEAN"); m.operation = "UNION"; m.solver = "EXACT"; m.object = p
    bpy.context.view_layer.objects.active = base; bpy.ops.object.modifier_apply(modifier="U")
for p in parts[1:]: bpy.data.objects.remove(p)
# cut away the part below ground (z<0) so it matches what a player can see
bm = bmesh.new(); bm.from_mesh(base.data)
bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, 0), plane_no=(0, 0, 1), clear_inner=True)
edges = [e for e in bm.edges if e.is_boundary]
if edges: bmesh.ops.edgenet_fill(bm, edges=edges)
bm.to_mesh(base.data); bm.free()
rows["B boolean union"] = stats(base); bpy.data.objects.remove(base)
# C: modelled joins
bm = bmesh.new()
box(bm, Vector((0, 0, 0.15)), Vector((0.5, 0.5, 0.3)))                              # base
cyl(bm, 0.08, 0.3, 3.0, 12, caps=(False, True))                                     # post ON the base, no bottom cap
cyl(bm, 0.12, 0.25, 0.45, 12)                                                       # collar (closed, wraps the post)
cyl(bm, 0.04, 0.07, 0.65, 8, caps=(False, False), axis="X", off=Vector((0, 0, 2.85)))  # arm: open both ends, plugged into post and housing
box(bm, Vector((0.8, 0, 2.75)), Vector((0.3, 0.3, 0.35)))                            # housing
rows["C modelled joins"] = stats(obj("LampC", bm))
lampC = bpy.data.objects["LampC"]
# A: 47's number for reference (measured there): 106 tris, 44 non-manifold
for k, (n, nm, thin, worst, tree) in rows.items():
    print("JOIN %-18s tris %3d | non-manifold edges %3d | thin tris (<10deg) %2d | worst angle %.1f | silhouette coverage %.4f" % (k, n, nm, thin, worst, coverage(tree)))
print("JOIN A kitbash+delete (47a)  tris 106 | non-manifold edges  44 | silhouette coverage 0.0567")
lampC.name = "Lamp"
