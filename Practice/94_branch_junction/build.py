# Practice 94: A BRANCH / PIPE T-JOINT. Two ways to grow a 45-degree branch (r 0.12) out of a trunk (r 0.25, 8 sides,
# 9 rings):
#   boolean    union of trunk + a separate 8-sided branch cylinder (exact solver), the quick way
#   patch      delete a 2x2 patch of trunk quads (its boundary is an 8-vertex loop), then bridge that loop out through
#              rings of the branch: the "extrude from the surface" way, all quads
# Measured: tris, ngons, slivers (< 10 deg), worst angle, non-manifold edges, and how ROUND the branch's first ring is
# (radius spread around the ring as % of r; 0 = perfect circle).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Branch_patch": 260}
RT, RB, SIDES, RINGS, DZ = 0.25, 0.12, 8, 9, 0.25
DIR = Vector((math.cos(math.radians(45)), 0, math.sin(math.radians(45))))

def trunk(bm):
    rings = [[bm.verts.new((RT * math.cos(2 * math.pi * (i + 0.5) / SIDES), RT * math.sin(2 * math.pi * (i + 0.5) / SIDES), k * DZ)) for i in range(SIDES)] for k in range(RINGS)]
    faces = {}
    for k in range(RINGS - 1):
        for i in range(SIDES):
            faces[(k, i)] = bm.faces.new((rings[k][i], rings[k][(i + 1) % SIDES], rings[k + 1][(i + 1) % SIDES], rings[k + 1][i]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    return rings, faces

def stats(name, me):
    bm = bmesh.new(); bm.from_mesh(me)
    ngons = sum(len(f.verts) > 4 for f in bm.faces)
    nm = sum(not e.is_manifold for e in bm.edges)
    bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
    angs = []
    for f in bm.faces:
        c = [v.co for v in f.verts]
        try:
            angs.append(min(math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k])) for k in range(3)))
        except ValueError:
            angs.append(0.0)
    n = len(bm.faces); bm.free()
    return n, ngons, sum(a < 10 for a in angs), min(angs), nm

def roundness(pts, centre, axis):
    rs = [((p - centre) - axis * (p - centre).dot(axis)).length for p in pts]
    return 100 * (max(rs) - min(rs)) / RB

# --- patch method
bm = bmesh.new()
rings, faces = trunk(bm)
patch = [faces[(3, 0)], faces[(3, 7)], faces[(4, 0)], faces[(4, 7)]]          # 2x2 on the +x side (i = 7, 0)
edges = set(e for f in patch for e in f.edges)
inner = [e for e in edges if all(f in patch for f in e.link_faces)]
centre_v = [v for v in set(v for f in patch for v in f.verts) if all(f in patch for f in v.link_faces)][0]
bmesh.ops.delete(bm, geom=patch, context="FACES_ONLY")
bmesh.ops.delete(bm, geom=inner, context="EDGES")
if centre_v.is_valid: bmesh.ops.delete(bm, geom=[centre_v], context="VERTS")
loop = [v for v in bm.verts if any(e.is_boundary for e in v.link_edges)]
pc = sum((v.co for v in loop), Vector()) / len(loop)
u = Vector((0, 1, 0)); w = DIR.cross(u).normalized()
def ang(p):
    d = p - pc
    return math.atan2(d.dot(u), d.dot(w))
loop.sort(key=lambda v: ang(v.co))
prev = loop
first_ring = None
for k in range(1, 5):
    c = pc + DIR * (0.12 + 0.22 * (k - 1))
    ring = [bm.verts.new(c + (w * math.cos(ang(v.co)) + u * math.sin(ang(v.co))) * RB) for v in loop]
    if first_ring is None: first_ring = [v.co.copy() for v in ring]
    for i in range(len(loop)):
        bm.faces.new((prev[i], prev[(i + 1) % len(loop)], ring[(i + 1) % len(loop)], ring[i]))
    prev = ring
bm.faces.new(prev)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Branch_patch"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Branch_patch", me); bpy.context.scene.collection.objects.link(o)
t, ng, sl, wa, nm = stats("patch", me)
print("JUNCTION patch    tris %4d | ngons %2d | slivers %3d | worst angle %5.1f | nonmanifold %2d | first ring roundness %.1f%%" % (t, ng, sl, wa, nm, roundness(first_ring, pc + DIR * 0.12, DIR)))

# --- boolean method
bm = bmesh.new(); trunk(bm)
mt = bpy.data.meshes.new("T"); bm.to_mesh(mt); bm.free()
ot = bpy.data.objects.new("T", mt); bpy.context.scene.collection.objects.link(ot)
bb = bmesh.new()
g = bmesh.ops.create_cone(bb, cap_ends=True, segments=8, radius1=RB, radius2=RB, depth=1.0)
rot = Vector((0, 0, 1)).rotation_difference(DIR).to_matrix().to_4x4()
bmesh.ops.transform(bb, matrix=rot, verts=bb.verts)
bmesh.ops.translate(bb, vec=Vector((0, 0, 4 * DZ)) + DIR * 0.5, verts=bb.verts)
mb = bpy.data.meshes.new("B"); bb.to_mesh(mb); bb.free()
ob = bpy.data.objects.new("B", mb); bpy.context.scene.collection.objects.link(ob)
mod = ot.modifiers.new("U", "BOOLEAN"); mod.operation = "UNION"; mod.object = ob; mod.solver = "EXACT"
dg = bpy.context.evaluated_depsgraph_get()
mu = bpy.data.meshes.new_from_object(ot.evaluated_get(dg))
t, ng, sl, wa, nm = stats("boolean", mu)
print("JUNCTION boolean  tris %4d | ngons %2d | slivers %3d | worst angle %5.1f | nonmanifold %2d | branch ring roundness 0.0%% (exact cylinder)" % (t, ng, sl, wa, nm))
bpy.data.objects.remove(ot); bpy.data.objects.remove(ob)
