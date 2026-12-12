# Practice 60: WHICH SPHERE? UV sphere vs icosphere vs quad-sphere (spherified cube) at similar triangle counts.
# Measured against the true unit sphere:
#   shape error  = 1 - (closest distance from the centre to the mesh surface)  -> worst flat spot, x radius
#   uniformity   = largest / smallest triangle area (1 = all the same; big = wasted tris at the poles)
#   worst angle  = smallest triangle angle (slivers at UV-sphere poles)
#   pole valence = most edges meeting at one vertex
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"QuadSphere": 400}

def uv_sphere(seg, rings):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=1.0)
    return bm

def ico(sub):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
    return bm

def quad_sphere(n):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=n - 1, use_grid_fill=True)
    for v in bm.verts:
        x, y, z = v.co
        # equal-area-ish spherify (cube -> sphere mapping), better than plain normalise
        v.co = Vector((x * math.sqrt(1 - y * y / 2 - z * z / 2 + y * y * z * z / 3),
                       y * math.sqrt(1 - z * z / 2 - x * x / 2 + z * z * x * x / 3),
                       z * math.sqrt(1 - x * x / 2 - y * y / 2 + x * x * y * y / 3)))
    return bm

def stats(bm):
    tri = bmesh.ops.triangulate(bm, faces=bm.faces[:])["faces"]
    bm.normal_update()
    areas = [f.calc_area() for f in bm.faces]
    worst_plane = min(abs(f.normal.dot(f.verts[0].co)) for f in bm.faces)
    angs = []
    for f in bm.faces:
        c = [v.co for v in f.verts]
        for k in range(3):
            d1, d2 = c[k - 1] - c[k], c[(k + 1) % 3] - c[k]
            angs.append(math.degrees(d1.angle(d2)))
    val = max(len(v.link_edges) for v in bm.verts)
    return len(bm.faces), 1 - worst_plane, max(areas) / min(areas), min(angs), val

rows = [("UV 12x6", lambda: uv_sphere(12, 6)), ("ico 1", lambda: ico(1)), ("quad 3", lambda: quad_sphere(3)),
        ("UV 16x8", lambda: uv_sphere(16, 8)), ("ico 2", lambda: ico(2)), ("quad 5", lambda: quad_sphere(5)),
        ("UV 32x16", lambda: uv_sphere(32, 16)), ("ico 3", lambda: ico(3)), ("quad 10", lambda: quad_sphere(10))]
for name, fn in rows:
    bm = fn()
    t, err, ratio, mn, val = stats(bm)
    bm.free()
    print("SPHERE %-9s tris %4d | flat-spot error %.4f r | per-tri error %.2e | area max/min %5.2f | worst angle %5.1f | max valence %d" % (name, t, err, err / t ** -1.0 / 1e3, ratio, mn, val))

# audit object: the 5x5-per-face quad sphere (quads kept, game-ready)
bm = quad_sphere(5)
me = bpy.data.meshes.new("QuadSphere"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("QuadSphere", me)
o.scale = (0.25, 0.25, 0.25)
bpy.context.scene.collection.objects.link(o)
