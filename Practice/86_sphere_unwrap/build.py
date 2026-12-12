# Practice 86: UNWRAPPING A SPHERE. Same budget (~500 tris), three meshes x unwraps, measured per triangle with the
# 3D->UV Jacobian (singular values s1 >= s2):
#   stretch   = area-weighted mean of s1/s2 (1 = no shape distortion; 2 = circles become 2:1 ellipses)
#   density   = texel density spread: 95th / 5th percentile of sqrt(UV area / 3D area) (1 = even pixels everywhere)
#   gpu verts = unique (vertex, uv) pairs (seams split vertices, 52a); fill = UV area / unit square
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"QuadSphereCube": 600}

def link(bm, name):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    if not me.uv_layers: me.uv_layers.new(name="UVMap")
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    for p in me.polygons: p.use_smooth = True
    return o

def uvsphere():
    bm = bmesh.new(); bm.loops.layers.uv.new("UVMap")
    bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=12, radius=1.0, calc_uvs=True)
    return link(bm, "UVSphere")

def quadsphere(name, cubeuv=False):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=4, use_grid_fill=True)
    if cubeuv:   # each cube face -> its own cell of a 3x2 atlas, before spherifying (straight grid UVs, 6 islands)
        lay = bm.loops.layers.uv.new("UVMap")
        for f in bm.faces:
            n = f.normal; ax = max(range(3), key=lambda i: abs(n[i])); sgn = 1 if n[ax] > 0 else 0
            cell = ax * 2 + sgn; cx, cy = cell % 3, cell // 3
            u_ax, v_ax = [i for i in range(3) if i != ax]
            m = 0.01
            for l in f.loops:
                u = (l.vert.co[u_ax] + 1) / 2; v = (l.vert.co[v_ax] + 1) / 2
                l[lay].uv = ((cx + m + u * (1 - 2 * m)) / 3, (cy + m + v * (1 - 2 * m)) / 2 * (2 / 3))
    for v in bm.verts:
        x, y, z = v.co
        v.co = Vector((x * math.sqrt(1 - y*y/2 - z*z/2 + y*y*z*z/3), y * math.sqrt(1 - z*z/2 - x*x/2 + z*z*x*x/3),
                       z * math.sqrt(1 - x*x/2 - y*y/2 + x*x*y*y/3)))
    return link(bm, name)

def ico():
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1.0)
    return link(bm, "Ico")

def op_unwrap(o, how):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    if how == "smart":
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.01)
    elif how == "cube":
        bpy.ops.uv.cube_project(cube_size=2.0)
        bpy.ops.uv.pack_islands(margin=0.01, rotate=False)
    elif how == "sphere":
        bpy.ops.uv.sphere_project()
    bpy.ops.object.mode_set(mode="OBJECT")

def measure(o):
    me = o.data
    uv = me.uv_layers.active.data
    me.calc_loop_triangles()
    rows, tot_a, st = [], 0.0, 0.0
    uva = 0.0
    for lt in me.loop_triangles:
        P = [me.vertices[v].co for v in lt.vertices]
        U = [Vector(uv[l].uv) for l in lt.loops]
        a3 = (P[1] - P[0]).cross(P[2] - P[0]).length / 2
        if a3 < 1e-12: continue
        # local 2D frame on the 3D triangle
        e1 = (P[1] - P[0]).normalized(); n = (P[1] - P[0]).cross(P[2] - P[0]).normalized(); e2 = n.cross(e1)
        q1 = Vector(((P[1] - P[0]).dot(e1), 0)); q2 = Vector(((P[2] - P[0]).dot(e1), (P[2] - P[0]).dot(e2)))
        d1, d2 = U[1] - U[0], U[2] - U[0]
        det = q1.x * q2.y - q2.x * q1.y
        # J maps local 3D (x,y) -> uv
        a = (d1.x * q2.y - d2.x * q1.y) / det; b = (d2.x * q1.x - d1.x * q2.x) / det
        c = (d1.y * q2.y - d2.y * q1.y) / det; d = (d2.y * q1.x - d1.y * q2.x) / det
        E, F, G = a*a + c*c, a*b + c*d, b*b + d*d
        disc = math.sqrt(max(0, (E - G) ** 2 / 4 + F * F))
        s1 = math.sqrt((E + G) / 2 + disc); s2 = math.sqrt(max(1e-18, (E + G) / 2 - disc))
        st += a3 * s1 / s2; tot_a += a3
        au = abs(d1.x * d2.y - d2.x * d1.y) / 2; uva += au
        rows.append(math.sqrt(au / a3))
    rows.sort()
    dens = rows[int(.95 * len(rows))] / max(rows[int(.05 * len(rows))], 1e-9)
    keys = {(me.vertices[me.loops[i].vertex_index].index, round(uv[i].uv[0], 5), round(uv[i].uv[1], 5)) for i in range(len(me.loops))}
    return len(me.loop_triangles), st / tot_a, dens, len(keys), len(me.vertices), uva

cases = [("UV sphere 24x12, built-in UVs", uvsphere, None),
         ("UV sphere, smart project", uvsphere, "smart"),
         ("Quad sphere, cube atlas 3x2", lambda: quadsphere("QuadSphereCube", True), None),
         ("Quad sphere, smart project", lambda: quadsphere("QS2"), "smart"),
         ("Quad sphere, sphere project", lambda: quadsphere("QS3"), "sphere"),
         ("Icosphere 3, smart project", ico, "smart"),
         ("Icosphere 3, sphere project", ico, "sphere")]
for name, mk, how in cases:
    o = mk()
    if how: op_unwrap(o, how)
    t, s, d, gv, v, f = measure(o)
    print("SPHUV %-31s tris %4d | stretch %.3f | density 95/5 %.2f | gpu verts %4d (mesh %4d, +%3.0f%%) | fill %.2f" % (name, t, s, d, gv, v, 100 * (gv / v - 1), f))
    if o.name != "QuadSphereCube":
        bpy.data.objects.remove(o)
