# Practice 65: COLLISION FIDELITY. A Roblox MeshPart collides with a SIMPLIFIED shape, not the render mesh:
#   Box   = the bounding box
#   Hull  = one convex hull
#   Default / PreciseConvexDecomposition = several convex pieces (an approximation of the real shape)
# Shapes: a doorway arch, an L bracket (shelf), a wedge ramp. Measured: collision volume / real volume ("invisible
# air" a player bumps into), and whether a player (2 x 5 studs = 0.56 x 1.4 m) can walk through the arch.
# The exact convex pieces are known here because the shapes are built from boxes (= a perfect decomposition).
import bpy, bmesh
from mathutils import Vector

BUDGET = {"Arch": 48}   # 5 front quads, extruded: 44 tris

def extrude_profile(quads, depth):
    """quads: list of 4-point (x, z) faces sharing corner points -> closed solid extruded along +Y"""
    bm = bmesh.new()
    vmap = {}
    def V(p):
        k = (round(p[0], 6), round(p[1], 6))
        if k not in vmap:
            vmap[k] = bm.verts.new((p[0], 0.0, p[1]))
        return vmap[k]
    faces = [bm.faces.new([V(p) for p in q]) for q in quads]
    r = bmesh.ops.extrude_face_region(bm, geom=faces)
    bmesh.ops.translate(bm, vec=(0, depth, 0), verts=[e for e in r["geom"] if isinstance(e, bmesh.types.BMVert)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def boxes_volume(boxes):
    return sum((b[2] - b[0]) * (b[3] - b[1]) for b in boxes)

def inside_hull(bm_hull, p):
    return all(f.normal.dot(p - f.verts[0].co) <= 1e-9 for f in bm_hull.faces)

shapes = {
    "Arch": ([((0, 0), (0.5, 0), (0.5, 2), (0, 2)), ((0, 2), (0.5, 2), (0.5, 2.6), (0, 2.6)),
              ((0.5, 2), (1.5, 2), (1.5, 2.6), (0.5, 2.6)), ((1.5, 2), (2, 2), (2, 2.6), (1.5, 2.6)),
              ((1.5, 0), (2, 0), (2, 2), (1.5, 2))], 0.4, 3),
    "Bracket": ([((0, 0), (0.08, 0), (0.08, 0.6), (0, 0.6)), ((0, 0.6), (0.08, 0.6), (0.08, 0.68), (0, 0.68)),
                 ((0.08, 0.6), (0.5, 0.6), (0.5, 0.68), (0.08, 0.68))], 0.3, 2),
}
for name, (quads, depth, pieces) in shapes.items():
    bm = extrude_profile(quads, depth)
    real = bm.calc_volume()
    xs = [v.co.x for v in bm.verts]; ys = [v.co.y for v in bm.verts]; zs = [v.co.z for v in bm.verts]
    box = (max(xs) - min(xs)) * (max(ys) - min(ys)) * (max(zs) - min(zs))
    hb = bmesh.new()
    for v in bm.verts:
        hb.verts.new(v.co)
    bmesh.ops.convex_hull(hb, input=hb.verts)
    bmesh.ops.recalc_face_normals(hb, faces=hb.faces)
    hull = hb.calc_volume()
    msg = "COLLIDE %-8s real %.3f m3 | Box %.2fx real | Hull %.2fx real | %d convex pieces 1.00x real" % (name, real, box / real, hull / real, pieces)
    if name == "Arch":
        hb.normal_update()
        # player box in the opening: centre and corners at foot / head height
        pts = [Vector((1.0 + dx, 0.2, z)) for dx in (-0.28, 0.28) for z in (0.05, 1.4)]
        blocked = any(inside_hull(hb, p) for p in pts)
        msg += " | player through doorway: Box BLOCKED, Hull %s, pieces OPEN" % ("BLOCKED" if blocked else "open")
    print(msg)
    hb.free()
    if name == "Arch":
        me = bpy.data.meshes.new("Arch"); bm.to_mesh(me)
        o = bpy.data.objects.new("Arch", me); bpy.context.scene.collection.objects.link(o)
    bm.free()

# convex ramp: every fidelity is exact except Box
bm = bmesh.new()
pts = [(0, 0, 0), (2, 0, 0), (2, 1, 0), (0, 1, 0), (2, 0, 0.8), (2, 1, 0.8)]
vs = [bm.verts.new(p) for p in pts]
bmesh.ops.convex_hull(bm, input=vs)
r = bm.calc_volume()
print("COLLIDE Wedge    real %.3f m3 | Box %.2fx real | Hull 1.00x real (convex shape: hull is exact)" % (r, 2 * 1 * 0.8 / r))
bm.free()
