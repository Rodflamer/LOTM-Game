# Practice 47: HIDDEN TRIANGLES in kitbashed models. A lamp post is built the quick way: separate closed primitives pushed
# into each other (base block, post, collar, arm, lamp housing) plus the post sunk 0.2 m into the ground.
# Measured: triangles whose every sample is INSIDE another shell (ray parity), triangles below the ground plane, and
# triangles never seen from 162 viewpoints on a sphere (ray from viewpoint to the triangle's samples hits it first).
# Then the hidden ones are deleted and the silhouette is re-checked from the same viewpoints (must be unchanged).
import bpy, bmesh, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree

BUDGET = {"Lamp": 900}

def cyl(bm, r, z0, z1, seg, axis="Z", off=Vector()):
    res = bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r, depth=z1 - z0)
    vs = res["verts"]
    bmesh.ops.translate(bm, vec=(0, 0, (z0 + z1) / 2), verts=vs)
    if axis == "X":
        bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=__import__("mathutils").Matrix.Rotation(math.radians(90), 3, "Y"), verts=vs)
    bmesh.ops.translate(bm, vec=off, verts=vs)
    return vs

def box(bm, c, s):
    vs = bmesh.ops.create_cube(bm, size=1.0)["verts"]
    bmesh.ops.scale(bm, vec=s, verts=vs); bmesh.ops.translate(bm, vec=c, verts=vs)
    return vs

def shells():
    out = []
    for f in (lambda bm: box(bm, Vector((0, 0, 0.15)), Vector((0.5, 0.5, 0.3))),      # base block on the ground
              lambda bm: cyl(bm, 0.08, -0.2, 3.0, 12),                                  # post, sunk 0.2 m
              lambda bm: cyl(bm, 0.12, 0.25, 0.45, 12),                                 # collar over the post
              lambda bm: cyl(bm, 0.04, 0.0, 0.8, 8, "X", Vector((0, 0, 2.85))),         # arm, buried into the post
              lambda bm: box(bm, Vector((0.8, 0, 2.75)), Vector((0.3, 0.3, 0.35)))):    # lamp housing over the arm end
        bm = bmesh.new(); f(bm); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); out.append(bm)
    return out

def inside(tree, p):
    n, o, d = 0, p.copy(), Vector((0.0137, 0.0071, 1)).normalized()
    while True:
        h = tree.ray_cast(o, d)
        if h[0] is None: return n % 2 == 1
        n += 1; o = h[0] + d * 1e-5

def samples(f):
    vs = [v.co for v in f.verts]; c = f.calc_center_median()
    return [c] + [c.lerp(v, 0.8) for v in vs]

parts = shells()
trees = [BVHTree.FromBMesh(b) for b in parts]
bm = bmesh.new()
for b in parts:
    me = bpy.data.meshes.new("t"); b.to_mesh(me); bm.from_mesh(me); bpy.data.meshes.remove(me)
bmesh.ops.triangulate(bm, faces=bm.faces[:])
bm.faces.ensure_lookup_table()
full = BVHTree.FromBMesh(bm)
# which shell each face came from: test which part's surface it lies on
def owner(f):
    c = f.calc_center_median()
    return min(range(len(trees)), key=lambda i: trees[i].find_nearest(c)[3])
own = [owner(f) for f in bm.faces]
buried = [all(any(inside(trees[j], p) for j in range(len(trees)) if j != own[i]) for p in samples(f)) for i, f in enumerate(bm.faces)]
underground = [all(p.z < -1e-4 for p in samples(f)) for f in bm.faces]
# visibility from viewpoints
views = []
gold = math.pi * (3 - math.sqrt(5))
for k in range(162):
    y = 1 - 2 * (k + 0.5) / 162; r = math.sqrt(1 - y * y); a = gold * k
    v = Vector((r * math.cos(a), r * math.sin(a), y))
    if v.z > -0.05:  # nobody looks from under the ground
        views.append(Vector((0.3, 0, 1.4)) + v * 8)
def visible_set(tree, faces):
    seen = set()
    for i, f in enumerate(faces):
        for p in samples(f):
            if p.z < 0: continue
            for e in views:
                d = (p - e); L = d.length; d.normalize()
                h = tree.ray_cast(e, d, L + 1e-3)
                if h[0] is not None and h[2] == i:
                    seen.add(i); break
            if i in seen: break
    return seen
seen = visible_set(full, bm.faces)
T = len(bm.faces)
nb, nu = sum(buried), sum(underground)
never = T - len(seen)
print("HIDDEN total tris %d | fully buried in another shell %d | fully underground %d | never visible from %d views %d (%.0f%%)" % (T, nb, nu, len(views), never, 100 * never / T))
# silhouette check: fraction of view rays toward the model's bbox that hit, before/after deleting never-seen faces
def coverage(tree):
    hit = tot = 0
    for e in views[::3]:
        fwd = (Vector((0.3, 0, 1.4)) - e).normalized(); right = fwd.cross(Vector((0, 0, 1))).normalized(); up = right.cross(fwd)
        for i in range(-12, 13):
            for j in range(-12, 13):
                d = (fwd * 8 + right * i * 0.15 + up * j * 0.15).normalized()
                tot += 1; hit += tree.ray_cast(e, d)[0] is not None
    return hit / tot
c0 = coverage(full)
bmesh.ops.delete(bm, geom=[f for i, f in enumerate(bm.faces) if i not in seen], context="FACES")
after = BVHTree.FromBMesh(bm)
c1 = coverage(after)
print("HIDDEN after deleting never-visible tris: %d tris (-%.0f%%) | silhouette coverage %.4f -> %.4f" % (len(bm.faces), 100 * (T - len(bm.faces)) / T, c0, c1))
me = bpy.data.meshes.new("Lamp"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Lamp", me); bpy.context.scene.collection.objects.link(o)
