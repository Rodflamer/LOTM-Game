# Practice 98: CHUNKY LOW-POLY ROCKS, four generators at ~80 tris, flat shaded. 10 seeds each, averaged.
#   hull_random   convex hull of 42 random points on a jittered ellipsoid (the common quick method)
#   hull_poisson  same, but points kept >= a minimum spacing (dart throwing)
#   hull_dissolve hull_random + limited dissolve 5 deg + beauty triangulate (merge near-coplanar facets)
#   ico_displace  icosphere (1 subdivision, 80 tris) with each vertex pushed radially +-15%
# Measured: tris, slivers (< 10 deg), worst angle, largest/smallest face area, and wasted tris = adjacent triangle
# pairs within 5 deg of coplanar (they shade as one facet, so the second tri buys nothing when flat shaded).
import bpy, bmesh, math, random
from mathutils import Vector

BUDGET = {"Rock": 90}
AX = Vector((1.0, 0.8, 0.6))

def surf_point(rng):
    while True:
        v = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0, 1)))
        if v.length > 1e-6:
            v.normalize()
            r = 1 + rng.uniform(-0.12, 0.12)
            return Vector((v.x * AX.x, v.y * AX.y, v.z * AX.z)) * r

def hull(pts):
    bm = bmesh.new()
    vs = [bm.verts.new(p) for p in pts]
    res = bmesh.ops.convex_hull(bm, input=vs)
    junk = [v for v in set(res["geom_interior"] + res["geom_unused"]) if isinstance(v, bmesh.types.BMVert)]
    bmesh.ops.delete(bm, geom=junk, context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def gen(kind, seed):
    rng = random.Random(seed)
    if kind == "hull_random" or kind == "hull_dissolve":
        bm = hull([surf_point(rng) for _ in range(42)])
        if kind == "hull_dissolve":
            bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(5), verts=bm.verts[:], edges=bm.edges[:])
            bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
        return bm
    if kind == "hull_poisson":
        pts = []
        d = 0.42
        tries = 0
        while len(pts) < 42 and tries < 20000:
            p = surf_point(rng); tries += 1
            if all((p - q).length >= d for q in pts):
                pts.append(p)
        return hull(pts)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * AX.x, v.co.y * AX.y, v.co.z * AX.z)) * (1 + rng.uniform(-0.15, 0.15))
    bm.normal_update()
    return bm

def stats(bm):
    bm.normal_update()
    angs, areas = [], []
    for f in bm.faces:
        c = [v.co for v in f.verts]
        areas.append(f.calc_area())
        for k in range(3):
            try:
                angs.append(math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k])))
            except ValueError:
                angs.append(0.0)
    wasted = sum(1 for e in bm.edges if len(e.link_faces) == 2 and math.degrees(e.link_faces[0].normal.angle(e.link_faces[1].normal)) < 5)
    return len(bm.faces), sum(a < 10 for a in angs), min(angs), max(areas) / max(min(areas), 1e-9), wasted

for kind in ("hull_random", "hull_poisson", "hull_dissolve", "ico_displace"):
    acc = [0, 0, 0, 0, 0]
    worst = 180
    for seed in range(10):
        bm = gen(kind, seed)
        s = stats(bm); bm.free()
        for i in range(5):
            acc[i] += s[i] / 10
        worst = min(worst, s[2])
    print("ROCK %-13s tris %5.1f | slivers %4.1f | worst angle mean %4.1f (any seed %4.1f) | area max/min %6.1f | wasted near-coplanar pairs %4.1f"
          % (kind, acc[0], acc[1], acc[2], worst, acc[3], acc[4]))

bm = gen("hull_poisson", 3)
me = bpy.data.meshes.new("Rock"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = False
o = bpy.data.objects.new("Rock", me)
bpy.context.scene.collection.objects.link(o)
