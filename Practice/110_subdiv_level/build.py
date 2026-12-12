# Practice 110: WHICH SUBDIVISION LEVEL TO SHIP? A puffy cushion (box 1 x 1 x 0.3, Catmull-Clark) and the same box with
# support loops 0.05 in from every edge (a firmer shape). Level 5 is the reference surface. For each level 1-3, and for
# level 3 decimated to the level-1/2 triangle counts, measured:
#   max / mean distance from the reference to the game mesh (silhouette + shape error), as a % of the 1.0 size
#   tris, and the worst triangle angle (decimation slivers)
import bpy, bmesh, math
from mathutils.bvhtree import BVHTree

BUDGET = {"Cushion_L2": 400}

def base(support):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(1, 1, 0.3), verts=bm.verts)
    if support:
        for axis, half in ((0, 0.5), (1, 0.5), (2, 0.15)):
            for sgn in (-1, 1):
                edges = [e for e in bm.edges if (abs(e.verts[0].co[axis] - sgn * half) < 1e-6) != (abs(e.verts[1].co[axis] - sgn * half) < 1e-6)]
                bmesh.ops.subdivide_edges(bm, edges=edges, cuts=1, use_grid_fill=True,
                                          edge_percents={e: (0.05 / (2 * half) if abs(e.verts[0].co[axis] - sgn * half) < 1e-6 else 1 - 0.05 / (2 * half)) for e in edges})
    return bm

def subdiv(bm, level):
    me = bpy.data.meshes.new("tmp"); bm.to_mesh(me)
    o = bpy.data.objects.new("tmp", me); bpy.context.scene.collection.objects.link(o)
    m = o.modifiers.new("S", "SUBSURF"); m.levels = level; m.render_levels = level
    dg = bpy.context.evaluated_depsgraph_get()
    out = bmesh.new(); out.from_object(o, dg)
    bpy.data.objects.remove(o); bpy.data.meshes.remove(me)
    return out

def tri_stats(bm):
    t = bm.copy(); bmesh.ops.triangulate(t, faces=t.faces[:])
    worst = 180.0
    for f in t.faces:
        c = [v.co for v in f.verts]
        for k in range(3):
            worst = min(worst, math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k])))
    n = len(t.faces); t.free()
    return n, worst

def dist(ref, bm):
    tree = BVHTree.FromBMesh(bm)
    ds = [tree.find_nearest(v.co)[3] for v in ref.verts]
    tree2 = BVHTree.FromBMesh(ref)                       # and the other way (game verts off the true surface)
    ds += [tree2.find_nearest(v.co)[3] for v in bm.verts]
    return 100 * max(ds), 100 * sum(ds) / len(ds)

def decimate_to(bm, target):
    me = bpy.data.meshes.new("d"); bm.to_mesh(me)
    o = bpy.data.objects.new("d", me); bpy.context.scene.collection.objects.link(o)
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    m = o.modifiers.new("D", "DECIMATE"); m.ratio = target / tris
    dg = bpy.context.evaluated_depsgraph_get()
    out = bmesh.new(); out.from_object(o, dg)
    bpy.data.objects.remove(o); bpy.data.meshes.remove(me)
    return out

keep = None
for support in (False, True):
    b = base(support)
    ref = subdiv(b, 5)
    name = "firm (support loops)" if support else "puffy (plain box)"
    counts = {}
    for lv in (1, 2, 3):
        g = subdiv(b, lv)
        t, w = tri_stats(g); mx, mean = dist(ref, g)
        counts[lv] = t
        print("SUBD %-21s L%d          tris %5d | max err %5.2f%% mean %5.3f%% | worst angle %5.1f" % (name, lv, t, mx, mean, w))
        if lv == 2 and not support:
            keep = g.copy()
        g.free()
    l3 = subdiv(b, 3)
    for lv in (1, 2):
        d = decimate_to(l3, counts[lv])
        t, w = tri_stats(d); mx, mean = dist(ref, d)
        print("SUBD %-21s L3->dec L%d  tris %5d | max err %5.2f%% mean %5.3f%% | worst angle %5.1f" % (name, lv, t, mx, mean, w))
        d.free()
    l3.free(); ref.free(); b.free()

me = bpy.data.meshes.new("Cushion_L2"); keep.to_mesh(me); keep.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Cushion_L2", me)
bpy.context.scene.collection.objects.link(o)
