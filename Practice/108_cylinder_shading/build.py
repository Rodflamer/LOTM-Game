# Practice 108: SHADING A BEVELLED CYLINDER (can, barrel end, pommel, pipe cap). 57a measured a box; a cylinder mixes a
# CURVED side (must shade smooth and round) with a FLAT cap (must shade flat). For many barycentric samples on every
# triangle, the interpolated corner normal is compared with the ideal: radial (horizontal) on the side, straight up/down
# on the caps. Bevel faces are skipped. Reported per region: share of area off by > 2 deg, and the worst angle.
import bpy, bmesh, math
from mathutils import Vector

N, R, H, B = 16, 0.5, 1.0, 0.04
BUDGET = {"Can_bevel1_weighted": 192}

def make(name, bevel=0, smooth=True, sharp_caps=False, weighted=False, support=False):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=N, radius1=R, radius2=R, depth=H)
    rims = [e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-6 and abs(abs(e.verts[0].co.z) - H / 2) < 1e-6]  # same z: NOT the vertical side edges
    if support:   # a loop B below each rim on the side
        side = [e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) > 1e-6]
        bmesh.ops.subdivide_edges(bm, edges=side, cuts=2, edge_percents={e: B / H for e in side}, use_grid_fill=False)
        for v in bm.verts:   # snap the two new rings to +-(H/2 - B)
            if abs(abs(v.co.z) - H / 2) > 1e-6:
                v.co.z = math.copysign(H / 2 - B, v.co.z)
    if bevel:
        bmesh.ops.bevel(bm, geom=rims, offset=B, segments=bevel, affect="EDGES", profile=0.5)
    # caps: poke the n-gon so the centre has a vertex (common game-ready cap)
    caps = [f for f in bm.faces if len(f.verts) > 4]
    bmesh.ops.poke(bm, faces=caps)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    for p in me.polygons:
        p.use_smooth = smooth
    if sharp_caps:
        for e in me.edges:
            a, b = me.vertices[e.vertices[0]].co, me.vertices[e.vertices[1]].co
            if abs(a.z - b.z) < 1e-6 and abs(abs(a.z) - H / 2) < 1e-6 and min(a.xy.length, b.xy.length) > R - 1e-3 - B:
                e.use_edge_sharp = True
    if weighted:
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        w = o.modifiers.new("W", "WEIGHTED_NORMAL"); w.mode = "FACE_AREA"; w.weight = 50; w.keep_sharp = True
        bpy.ops.object.modifier_apply(modifier="W")
        o.select_set(False)
    return o

def measure(o):
    me = o.data
    me.calc_loop_triangles()
    cn = me.corner_normals
    res = {"side": [0.0, 0.0, 0.0], "cap": [0.0, 0.0, 0.0]}
    for lt in me.loop_triangles:
        ps = [Vector(me.vertices[v].co) for v in lt.vertices]
        ns = [Vector(cn[l].vector) for l in lt.loops]
        if all(abs(p.z - ps[0].z) < 1e-6 for p in ps) and abs(abs(ps[0].z) - H / 2) < 1e-6:
            reg = "cap"
        elif all(abs(p.xy.length - R) < 1e-4 for p in ps):
            reg = "side"
        else:
            continue           # bevel / support band
        K = 8
        bad = cnt = 0
        for i in range(K + 1):
            for j in range(K + 1 - i):
                a, b = i / K, j / K
                c = 1 - a - b
                n = (ns[0] * a + ns[1] * b + ns[2] * c).normalized()
                p = ps[0] * a + ps[1] * b + ps[2] * c
                if reg == "side" and abs(p.z) > H / 2 - B + 1e-6:
                    continue      # the band next to the rim belongs to the bevel/support, not the side
                ideal = Vector((0, 0, math.copysign(1, p.z))) if reg == "cap" else Vector((p.x, p.y, 0)).normalized()
                ang = math.degrees(n.angle(ideal))
                res[reg][2] = max(res[reg][2], ang)
                cnt += 1; bad += ang > 2
        res[reg][0] += lt.area; res[reg][1] += lt.area * bad / cnt
    tris = len(me.loop_triangles)
    gpu = len({(l.vertex_index, round(cn[l.index].vector.x, 3), round(cn[l.index].vector.y, 3), round(cn[l.index].vector.z, 3)) for l in me.loops})
    return tris, gpu, res

cases = [("Can_smooth", dict()),
         ("Can_flat", dict(smooth=False)),
         ("Can_sharp_caps", dict(sharp_caps=True)),
         ("Can_bevel1_smooth", dict(bevel=1)),
         ("Can_bevel1_weighted", dict(bevel=1, weighted=True)),
         ("Can_bevel2_smooth", dict(bevel=2)),
         ("Can_bevel2_weighted", dict(bevel=2, weighted=True)),
         ("Can_support_smooth", dict(support=True))]
for name, kw in cases:
    o = make(name, **kw)
    from collections import Counter
    print("CANFACES", name, dict(Counter(len(p.vertices) for p in o.data.polygons)))
    t, g, r = measure(o)
    s, c = r["side"], r["cap"]
    print("CAN %-20s tris %3d | gpu verts %3d | side off>2deg %5.1f%% worst %5.1f | cap off>2deg %5.1f%% worst %5.1f" %
          (name, t, g, 100 * s[1] / max(s[0], 1e-9), s[2], 100 * c[1] / max(c[0], 1e-9), c[2]))
    if name != "Can_bevel1_weighted":
        bpy.data.objects.remove(o)
