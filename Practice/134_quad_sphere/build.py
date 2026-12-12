# Practice 134: A ROUND END WITH NO POLES (115's capsule failed 132a's pole check: UV-sphere poles).
# Cube-sphere (subdivided cube pushed onto the sphere: only valence-3/4 verts) vs UV sphere at similar tri counts.
# Roundness = worst gap between a face's centre and the true sphere (how flat the facets are), and silhouette error.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Capsule_cube": 300}

def cube_sphere(s, r=1.0):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2.0)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=s - 1, use_grid_fill=True)
    for v in bm.verts: v.co = v.co.normalized() * r
    return bm

def uv_sphere(u, v, r=1.0):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=u, v_segments=v, radius=r); return bm

def stats(bm):
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    val = max(len(v.link_edges) for v in bm.verts)
    flat = max(1 - f.calc_center_median().length for f in bm.faces)
    edges = [e.calc_length() for e in bm.edges]
    return tris, val, flat, max(edges) / min(edges)

print("QS  mesh        | tris | max valence | worst facet sag (r=1) | edge length max/min")
for name, bm in [("cube s2", cube_sphere(2)), ("cube s3", cube_sphere(3)), ("cube s4", cube_sphere(4)),
                 ("uv 8x6", uv_sphere(8, 6)), ("uv 12x7", uv_sphere(12, 7)), ("uv 16x9", uv_sphere(16, 9))]:
    t, v, f, e = stats(bm); bm.free()
    print("QS  %-11s | %4d | %2d | %.3f | %.1f" % (name, t, v, f, e))

# audit object: capsule = cube-sphere s4 split at its equator loop, halves pushed apart 0.6 each way
bm = cube_sphere(4, 0.5)
for v in bm.verts:
    if v.co.z > 1e-4: v.co.z += 0.6
    elif v.co.z < -1e-4: v.co.z -= 0.6
me = bpy.data.meshes.new("Capsule_cube"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Capsule_cube", me); bpy.context.scene.collection.objects.link(o)
