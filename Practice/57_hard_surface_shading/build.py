# Practice 57: HARD-SURFACE SHADING, measured. A box's big faces should shade FLAT; the edge should catch a thin
# highlight. Six ways to get there, compared on what the GPU interpolates: for many barycentric samples on every
# triangle of the six big faces, the interpolated corner normal is compared with the true flat face normal.
#   err_area = share of big-face area whose shading normal is off by > 2 deg (visible gradient)
#   max err  = worst angle on the big faces
# plus triangle count and GPU vertex count (52a: unique position+normal).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Box_bevel1_weighted": 44}
S = 1.0
B = 0.05

def make(name, bevel_segs=0, smooth=True, sharp_all=False, weighted=False, support=False, wweight=50, wmode="FACE_AREA"):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=S)
    if support:   # subdivision-style support loops: an extra edge loop 0.05 in from every edge (all faces quads)
        for axis in range(3):
            for sgn in (-1, 1):
                edges = [e for e in bm.edges if not all(abs(v.co[axis] - sgn * S / 2) < 1e-6 for v in e.verts)
                         and any(abs(v.co[axis] - sgn * S / 2) < 1e-6 for v in e.verts)]
                bmesh.ops.subdivide_edges(bm, edges=edges, cuts=1, edge_percents={e: (B / S if abs(e.verts[0].co[axis] - sgn * S / 2) < 1e-6 else 1 - B / S) for e in edges}, use_grid_fill=True)
    if bevel_segs:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=B, segments=bevel_segs, affect="EDGES", profile=0.5)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    for p in me.polygons:
        p.use_smooth = smooth
    if sharp_all:
        for e in me.edges:
            e.use_edge_sharp = True
    if weighted:
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        w = o.modifiers.new("W", "WEIGHTED_NORMAL"); w.mode = wmode; w.weight = wweight; w.keep_sharp = True
        bpy.ops.object.modifier_apply(modifier="W")
        o.select_set(False)
    return o

def measure(o):
    me = o.data
    me.calc_loop_triangles()
    cn = me.corner_normals
    tot = bad = 0.0
    worst = 0.0
    tris = len(me.loop_triangles)
    for lt in me.loop_triangles:
        fn = me.polygons[lt.polygon_index].normal
        # big faces: those lying in the box's outer planes (|coord| = S/2 on the normal axis)
        ax = max(range(3), key=lambda a: abs(fn[a]))
        if abs(abs(fn[ax]) - 1) > 1e-4:
            continue
        if any(abs(abs(me.vertices[v].co[ax]) - S / 2) > 1e-6 for v in lt.vertices):
            continue
        ns = [Vector(cn[l].vector) for l in lt.loops]
        ar = lt.area
        K = 8
        cnt = 0
        b_cnt = 0
        for i in range(K + 1):
            for j in range(K + 1 - i):
                a, b = i / K, j / K
                c = 1 - a - b
                n = (ns[0] * a + ns[1] * b + ns[2] * c).normalized()
                ang = math.degrees(n.angle(fn))
                worst = max(worst, ang)
                cnt += 1
                b_cnt += ang > 2
        tot += ar
        bad += ar * b_cnt / cnt
    keys = set()
    uvless = [(l.vertex_index, round(cn[l.index].vector.x, 3), round(cn[l.index].vector.y, 3), round(cn[l.index].vector.z, 3)) for l in me.loops]
    keys.update(uvless)
    return tris, len(keys), 100 * bad / max(tot, 1e-9), worst

cases = [("Box_smooth_nobevel", dict()),
         ("Box_flat", dict(smooth=False)),
         ("Box_bevel1_smooth", dict(bevel_segs=1)),
         ("Box_bevel1_weighted", dict(bevel_segs=1, weighted=True)),
         ("Box_bevel1_weighted100", dict(bevel_segs=1, weighted=True, wweight=100)),
         ("Box_bevel1_flat", dict(bevel_segs=1, smooth=False)),
         ("Box_bevel2_weighted", dict(bevel_segs=2, weighted=True)),
         ("Box_bevel3_smooth", dict(bevel_segs=3)),
         ("Box_support_smooth", dict(support=True))]
for name, kw in cases:
    try:
        o = make(name, **kw)
    except Exception as ex:
        print("SHADE %-22s FAILED %s" % (name, ex)); continue
    t, gv, ea, w = measure(o)
    print("SHADE %-22s tris %4d | gpu verts %4d | big-face area off >2deg %5.1f%% | worst %5.1f deg" % (name, t, gv, ea, w))
    if name != "Box_bevel1_weighted":
        bpy.data.objects.remove(o)
