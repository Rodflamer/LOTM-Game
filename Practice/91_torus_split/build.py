# Practice 91: TORUS SEGMENT SPLIT (rings, tyres, halos, donuts, pipes bent into loops). A torus has two side counts:
# M around the big circle (radius R) and m around the tube (radius r). Tris = 2 M m. For a fixed budget, which split?
# Measured on the real mesh: worst distance from face centres (and edge midpoints) to the true torus surface
# (the flat-spot depth), for a thin ring (R/r = 8), a tyre (R/r = 2.5) and a fat donut (R/r = 1.5).
# Theory: error ~ max((R+r) pi^2/(2M^2), r pi^2/(2m^2)) -> balanced when M/m = sqrt((R+r)/r).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Tyre": 600}
TRIS = 576

def torus(R, r, M, m):
    bm = bmesh.new()
    vs = [[bm.verts.new(((R + r * math.cos(2 * math.pi * j / m)) * math.cos(2 * math.pi * i / M),
                         (R + r * math.cos(2 * math.pi * j / m)) * math.sin(2 * math.pi * i / M),
                         r * math.sin(2 * math.pi * j / m))) for j in range(m)] for i in range(M)]
    for i in range(M):
        for j in range(m):
            bm.faces.new((vs[i][j], vs[(i + 1) % M][j], vs[(i + 1) % M][(j + 1) % m], vs[i][(j + 1) % m]))
    return bm

def dist(p, R, r):
    q = Vector((p.x, p.y, 0)).length - R
    return abs(math.hypot(q, p.z) - r)

def err(bm, R, r):
    e = 0.0
    for f in bm.faces:
        e = max(e, dist(f.calc_center_median(), R, r))
    for ed in bm.edges:
        e = max(e, dist((ed.verts[0].co + ed.verts[1].co) / 2, R, r))
    return e

for name, R, r in (("thin ring", 0.8, 0.1), ("tyre", 0.5, 0.2), ("fat donut", 0.3, 0.2)):
    best = None
    rows = []
    for m in (4, 6, 8, 10, 12, 16, 18, 24):
        M = round(TRIS / 2 / m)
        if M < 3: continue
        bm = torus(R, r, M, m); e = err(bm, R, r); bm.free()
        rows.append((e, M, m))
    rows.sort()
    e0, M0, m0 = rows[0]
    eq = min(rows, key=lambda x: abs(x[1] - x[2]))
    print("TORUS %-9s R/r %.1f | best M x m = %2d x %2d (M/m %.2f, theory %.2f) err %.4f | M = m (%2d x %2d) err %.4f (%.1fx) | worst split %2d x %2d err %.4f" %
          (name, R / r, M0, m0, M0 / m0, math.sqrt((R + r) / r), e0, eq[1], eq[2], eq[0], eq[0] / e0, rows[-1][1], rows[-1][2], rows[-1][0]))

bm = torus(0.5, 0.2, 24, 12)          # the tyre at its best split
me = bpy.data.meshes.new("Tyre"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Tyre", me); bpy.context.scene.collection.objects.link(o)
