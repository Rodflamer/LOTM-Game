# Practice 74: LIMITED DISSOLVE on hard-surface. A CAD-ish part arrives over-tessellated (an imported or boolean'd
# panel: a rounded slab, triangulated dense). Limited Dissolve merges near-coplanar faces into n-gons; the exporter then
# triangulates them. Measured per angle limit, after the export triangulation (beauty):
#   tris, worst surface deviation from the original (sampled, as % of the part's 1 m size), sliver tris (< 5 deg),
#   worst triangle angle, and the shading error: largest angle between the dense mesh's smooth normal and the reduced one.
import bpy, bmesh, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree

BUDGET = {"Panel_dissolved": 220}

def make_dense():
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(1.0, 0.6, 0.15), verts=bm.verts)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.04, segments=3, affect="EDGES", profile=0.5)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=3, use_grid_fill=True)   # over-tessellated like an import
    # a shallow 8-sided recess on top (boolean-like dense fan)
    top = [f for f in bm.faces if f.normal.z > 0.99]
    for f in top:
        for v in f.verts:
            r = math.hypot(v.co.x, v.co.y)
            if r < 0.18:
                v.co.z -= 0.02 * (1 - (r / 0.18) ** 2)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.normal_update()
    return bm

def stats(bm, ref_bvh, ref_bm):
    work = bm.copy()
    bmesh.ops.triangulate(work, faces=work.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
    work.normal_update()
    work.faces.ensure_lookup_table()
    tris = len(work.faces)
    worst_ang, slivers = 180.0, 0
    for f in work.faces:
        c = [v.co for v in f.verts]
        angs = [math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k], 0)) for k in range(3)]
        worst_ang = min(worst_ang, min(angs)); slivers += min(angs) < 5
    # deviation: sample the reduced surface, distance to the dense one (and the reverse via verts)
    bvh = BVHTree.FromBMesh(work)
    dev = 0.0
    for f in work.faces:
        c = [v.co for v in f.verts]
        for a, b in ((1/3, 1/3), (0.6, 0.2), (0.2, 0.6), (0.2, 0.2)):
            p = c[0] * a + c[1] * b + c[2] * (1 - a - b)
            loc, n, i, d = ref_bvh.find_nearest(p); dev = max(dev, d)
    for v in ref_bm.verts:
        loc, n, i, d = bvh.find_nearest(v.co); dev = max(dev, d)
    # shading: smooth vertex normals (area-weighted, angle-split at 30 deg like auto smooth) compared at dense verts
    shade = 0.0
    for v in ref_bm.verts:
        loc, n, i, d = bvh.find_nearest(v.co)
        f = work.faces[i]
        if v.normal.length > 0 and f.normal.dot(v.normal) > math.cos(math.radians(30)):
            shade = max(shade, math.degrees(f.normal.angle(v.normal, 0)))
    work.free()
    return tris, dev, slivers, worst_ang, shade

dense = make_dense()
ref_bvh = BVHTree.FromBMesh(dense)
print("DISSOLVE dense: tris %d" % len(dense.faces))
keep = None
for lim in (0.1, 1, 3, 5, 10, 20):
    bm = dense.copy()
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(lim), use_dissolve_boundaries=False,
                             verts=bm.verts[:], edges=bm.edges[:], delimit=set())
    bm.normal_update()
    ngon_max = max(len(f.verts) for f in bm.faces)
    t, dev, sl, wa, sh = stats(bm, ref_bvh, dense)
    print("DISSOLVE limit %4.1f deg | tris %4d | biggest ngon %3d | worst deviation %.2f%% | slivers <5deg %3d | worst angle %5.2f | face-vs-smooth normal %4.1f deg"
          % (lim, t, ngon_max, 100 * dev, sl, wa, sh))
    if lim == 5:
        keep = bm.copy()
    bm.free()

# audit object: the 5-degree result, triangulated beauty (what would ship)
bmesh.ops.triangulate(keep, faces=keep.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
me = bpy.data.meshes.new("Panel_dissolved"); keep.to_mesh(me); keep.free()
o = bpy.data.objects.new("Panel_dissolved", me)
bpy.context.scene.collection.objects.link(o)
