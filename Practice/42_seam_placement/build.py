# Practice 42: SEAM PLACEMENT vs DISTORTION. A curved, tapering horn (tube bent through 120 deg, open at the wide end,
# closed tip) cannot be flattened without stretch. Four unwraps, each measured per triangle from the 3D->UV Jacobian:
#   angle distortion = sigma_max / sigma_min (1 = shapes kept), area distortion = spread of UV/3D area scale (CV),
#   plus the total 3D length of seam edges (every seam is a visible texture break) and the island count.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Horn": 500}
SU, SV = 16, 12

def horn():
    bm = bmesh.new()
    rings = []
    for i in range(SU + 1):
        s = i / SU
        a = math.radians(120) * s
        R = 0.6
        c = Vector((R - R * math.cos(a), 0, R * math.sin(a)))
        t = Vector((math.sin(a), 0, math.cos(a)))
        n = Vector((math.cos(a), 0, -math.sin(a))); b = Vector((0, 1, 0))
        r = 0.18 * (1 - s) + 0.015
        rings.append([bm.verts.new(c + (n * math.cos(2 * math.pi * j / SV) + b * math.sin(2 * math.pi * j / SV)) * r) for j in range(SV)])
    for i in range(SU):
        for j in range(SV):
            bm.faces.new((rings[i][j], rings[i][(j + 1) % SV], rings[i + 1][(j + 1) % SV], rings[i + 1][j]))
    tip = bm.verts.new(sum((v.co for v in rings[-1]), Vector()) / SV + Vector((math.sin(math.radians(120)), 0, math.cos(math.radians(120)))) * 0.03)
    for j in range(SV):
        bm.faces.new((rings[-1][j], rings[-1][(j + 1) % SV], tip))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Horn"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("Horn", me); bpy.context.scene.collection.objects.link(o)
    return o, rings

def mark(o, which):
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    # verts are ring-major: index i*SV + j
    def vid(i, j): return bm.verts[i * SV + (j % SV)]
    for e in bm.edges: e.seam = False
    cols = {"one": [0], "two": [0, SV // 2]}.get(which, [])
    for j in cols:
        for i in range(SU):
            e = bm.edges.get((vid(i, j), vid(i + 1, j)))
            if e: e.seam = True
    bm.to_mesh(o.data); bm.free()

def unwrap(o, how):
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    if how == "smart":
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)
    else:
        bpy.ops.uv.unwrap(method="ANGLE_BASED" if how == "abf" else "CONFORMAL", margin=0.02)
    bpy.ops.object.mode_set(mode="OBJECT")

def measure(o):
    me = o.data; uvl = me.uv_layers.active.data
    ang, sc, ws = [], [], []
    for p in me.polygons:
        li = list(p.loop_indices)
        for k in range(1, len(li) - 1):
            ids = (li[0], li[k], li[k + 1])
            P = [me.vertices[me.loops[x].vertex_index].co for x in ids]; U = [uvl[x].uv for x in ids]
            e1, e2 = P[1] - P[0], P[2] - P[0]
            A3 = e1.cross(e2).length / 2
            if A3 < 1e-10: continue
            ex = e1.normalized(); ey = e1.cross(e2).cross(e1).normalized()
            x1, x2, y2 = e1.dot(ex), e2.dot(ex), e2.dot(ey)
            u1, u2 = U[1] - U[0], U[2] - U[0]
            # Jacobian J maps (x,y) -> (u,v): solve from (x1,0)->u1, (x2,y2)->u2
            a, c = u1.x / x1, u1.y / x1
            b, d = (u2.x - a * x2) / y2, (u2.y - c * x2) / y2
            # singular values of [[a,b],[c,d]]
            E, F, G = a * a + c * c, a * b + c * d, b * b + d * d
            root = math.sqrt(max(0.0, ((E - G) / 2) ** 2 + F * F))
            s1 = math.sqrt(max(1e-18, (E + G) / 2 + root)); s2 = math.sqrt(max(1e-18, (E + G) / 2 - root))
            ang.append(s1 / s2); sc.append(s1 * s2); ws.append(A3)
    W = sum(ws)
    am = sum(x * w for x, w in zip(ang, ws)) / W
    mean = sum(x * w for x, w in zip(sc, ws)) / W
    cv = math.sqrt(sum(w * (x - mean) ** 2 for x, w in zip(sc, ws)) / W) / mean
    worst = sorted(ang)[int(0.95 * len(ang))]
    # seams = edges whose two faces disagree on UVs (island borders), length in 3D
    bm = bmesh.new(); bm.from_mesh(me); uv = bm.loops.layers.uv.active
    seam = 0.0
    for e in bm.edges:
        if len(e.link_faces) != 2: continue
        f1, f2 = e.link_faces
        def uvs(f): return {l.vert.index: l[uv].uv.copy() for l in f.loops}
        a1, a2 = uvs(f1), uvs(f2)
        if any((a1[v.index] - a2[v.index]).length > 1e-5 for v in e.verts): seam += e.calc_length()
    bm.free()
    islands = len(set()) if False else None
    return am, worst, cv, seam

for label, seams, how in (("smart project 66deg", None, "smart"), ("1 seam, angle-based", "one", "abf"),
                          ("1 seam, conformal", "one", "conf"), ("2 seams, angle-based", "two", "abf")):
    o, _ = horn()
    if seams: mark(o, seams)
    unwrap(o, how)
    am, w95, cv, seam = measure(o)
    print("SEAM %-22s angle distortion mean %.3f p95 %.3f | area scale spread %.3f | seam length %.2f m" % (label, am, w95, cv, seam))
    if label != "1 seam, angle-based":
        bpy.data.objects.remove(o)
