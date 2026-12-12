# Practice 49: TEXTURE SWIM AFTER DECIMATION. A UV-mapped lumpy rock (subdivided icosphere + noise, Smart UV) is
# decimated (collapse) to 50 / 25 / 10 %. For 4000 random points on the decimated surface, the UV the decimated mesh
# gives is compared with the UV the ORIGINAL mesh has at the nearest original surface point: the difference in texels
# at 512 px is how far the texture slid ("swims") when the same texture is reused on the low mesh. Also with
# "Symmetry"/seam protection off vs a version where UV-seam verts are pinned (vertex group weight 1 = keep).
import bpy, bmesh, math, random
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree
from mathutils.geometry import barycentric_transform

BUDGET = {"Rock": 2600}
RES = 512

def rock():
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=4, radius=0.5)
    for v in bm.verts:
        n = v.co.normalized()
        v.co = n * (0.5 + 0.08 * noise.noise(n * 2.2) + 0.03 * noise.noise(n * 6.0))
    me = bpy.data.meshes.new("Rock"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("Rock", me); bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o; o.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)
    bpy.ops.object.mode_set(mode="OBJECT"); o.select_set(False)
    return o

def tri_data(o):
    me = o.data; me.calc_loop_triangles(); uvl = me.uv_layers.active.data
    tris = [(tuple(me.vertices[i].co.copy() for i in t.vertices), tuple(uvl[l].uv.copy() for l in t.loops)) for t in me.loop_triangles]
    verts = [p for t in tris for p in t[0]]
    tree = BVHTree.FromPolygons(verts, [(3 * k, 3 * k + 1, 3 * k + 2) for k in range(len(tris))])
    return tris, tree

def uv3(uv): return Vector((uv.x, uv.y, 0))

src = rock()
T0, B0 = tri_data(src)
seam_verts = set()
bm = bmesh.new(); bm.from_mesh(src.data); uvlay = bm.loops.layers.uv.active
for e in bm.edges:
    if len(e.link_faces) == 2:
        f1, f2 = e.link_faces
        u = lambda f, v: [l[uvlay].uv for l in f.loops if l.vert == v][0]
        if any((u(f1, v) - u(f2, v)).length > 1e-5 for v in e.verts):
            seam_verts.update(v.index for v in e.verts)
bm.free()
random.seed(3)
print("SWIM original tris %d, UV seam verts %d" % (len(T0), len(seam_verts)))
for pin in (False, True):
    for ratio in (0.5, 0.25, 0.1):
        o = src.copy(); o.data = src.data.copy(); bpy.context.scene.collection.objects.link(o)
        d = o.modifiers.new("D", "DECIMATE"); d.ratio = ratio
        if pin:
            vg = o.vertex_groups.new(name="keep"); vg.add(list(seam_verts), 1.0, "REPLACE")
            d.vertex_group = "keep"; d.vertex_group_factor = 10.0; d.invert_vertex_group = True
        bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier="D")
        T1, _ = tri_data(o)
        areas = [((t[0][1] - t[0][0]).cross(t[0][2] - t[0][0])).length for t in T1]
        tot = sum(areas)
        errs, geo = [], []
        for _ in range(4000):
            r = random.random() * tot; k = 0
            while r > areas[k]: r -= areas[k]; k += 1
            a, b = random.random(), random.random()
            if a + b > 1: a, b = 1 - a, 1 - b
            P, U = T1[k]
            p = P[0] + (P[1] - P[0]) * a + (P[2] - P[0]) * b
            uv_d = U[0] + (U[1] - U[0]) * a + (U[2] - U[0]) * b
            loc, nrm, idx, dist = B0.find_nearest(p)
            Po, Uo = T0[idx]
            uv_o = barycentric_transform(loc, Po[0], Po[1], Po[2], uv3(Uo[0]), uv3(Uo[1]), uv3(Uo[2]))
            errs.append((Vector((uv_d.x, uv_d.y)) - Vector((uv_o.x, uv_o.y))).length * RES); geo.append(dist)
        errs.sort(); geo.sort()
        print("SWIM %-11s ratio %.2f: tris %4d | texel swim median %.1f px, p95 %.1f px, worst %.0f px | surface error p95 %.4f m" % (
            "seams pinned" if pin else "plain", ratio, len(T1), errs[2000], errs[3800], errs[-1], geo[3800]))
        bpy.data.objects.remove(o)
