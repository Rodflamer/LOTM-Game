# Practice 30: RETOPOLOGY by shrinkwrap vs Decimate, on a lumpy rock.
# High poly: an icosphere (level 6, ~82k tris) displaced by layered noise (a sculpt stand-in).
# Low poly route 1 (retopo): a quad sphere (subdivided cube, cast to a sphere) shrinkwrapped onto the high poly
#   (project along normals, then nearest-surface fallback). All quads, even spacing.
# Low poly route 2: Decimate (collapse) of the high poly to the same triangle count.
# Measured at three budgets: surface error both ways (low->high and high->low, mean and max, % of rock size),
# min triangle angle (slivers), and quad share. Kept: the retopo at the middle budget.
import bpy, bmesh, math
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree

BUDGET = {"Rock": 800}

def high():
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=6, radius=1.0)
    for v in bm.verts:
        n = v.co.normalized()
        d = 0.18 * noise.fractal(n * 1.3, 0.5, 2.0, 4) + 0.05 * noise.noise(n * 6)
        v.co = n * (1 + d) * Vector((1.3, 1.0, 0.75))
    return bm

def quadsphere(cuts):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2.0)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    for v in bm.verts: v.co = v.co.normalized() * Vector((1.3, 1.0, 0.75))
    return bm

def tris(bm): return sum(len(f.verts) - 2 for f in bm.faces)
def minang(bm):
    bmt = bm.copy(); bmesh.ops.triangulate(bmt, faces=bmt.faces[:]); worst = 180
    for f in bmt.faces:
        a, b, c = [v.co for v in f.verts]
        for p, q, r in ((a, b, c), (b, c, a), (c, a, b)):
            u, w = q - p, r - p
            if u.length > 1e-9 and w.length > 1e-9: worst = min(worst, math.degrees(u.angle(w)))
    bmt.free(); return worst

H = high(); HT = BVHTree.FromBMesh(H); HV = [v.co.copy() for v in H.verts]
SIZE = 2.6
def err(bm):
    T = BVHTree.FromBMesh(bm)
    a = [HT.find_nearest(v.co)[3] for v in bm.verts]
    # dense sample of the low surface (face centres) too, so flat facets that cut corners are caught
    a += [HT.find_nearest(f.calc_center_median())[3] for f in bm.faces]
    b = [T.find_nearest(p)[3] for p in HV[::4]]
    return 100 * sum(b) / len(b) / SIZE, 100 * max(b) / SIZE, 100 * sum(a) / len(a) / SIZE

def shrink(bm):
    bm.normal_update()
    for v in bm.verts:
        n = v.normal
        hit = HT.ray_cast(v.co - n * 0.5, n, 1.0)
        v.co = hit[0] if hit[0] is not None else HT.find_nearest(v.co)[0]
    # one relax pass (average with neighbours, re-snap) to even out spacing
    for _ in range(2):
        new = {v: sum((e.other_vert(v).co for e in v.link_edges), Vector()) / len(v.link_edges) for v in bm.verts}
        for v, p in new.items(): v.co = HT.find_nearest(v.co * 0.5 + p * 0.5)[0]
    return bm

rows, keep = [], None
for cuts in (3, 5, 7):
    R = shrink(quadsphere(cuts)); t = tris(R)
    D = H.copy(); ratio = t / tris(H)
    bmesh.ops.triangulate(D, faces=D.faces[:])
    me = bpy.data.meshes.new("tmp"); D.to_mesh(me); D.free()
    ob = bpy.data.objects.new("tmp", me); bpy.context.scene.collection.objects.link(ob)
    m = ob.modifiers.new("d", "DECIMATE"); m.ratio = ratio
    dg = bpy.context.evaluated_depsgraph_get(); D = bmesh.new(); D.from_object(ob, dg)
    bpy.data.objects.remove(ob); bpy.data.meshes.remove(me)
    for name, bm in (("retopo", R), ("decimate", D)):
        e = err(bm); q = sum(1 for f in bm.faces if len(f.verts) == 4) / len(bm.faces)
        rows.append("RETOPO cuts %d %-8s %4d tris | high->low mean %.2f%% max %.2f%% | low->high mean %.2f%% | min angle %.1f | quads %.0f%%" % (cuts, name, tris(bm), e[0], e[1], e[2], minang(bm), 100 * q))
    if cuts == 5: keep = R
    else: R.free()
    D.free()
for r in rows: print(r)
me = bpy.data.meshes.new("Rock"); keep.to_mesh(me); keep.free()
o = bpy.data.objects.new("Rock", me); bpy.context.scene.collection.objects.link(o)
for p in me.polygons: p.use_smooth = True
