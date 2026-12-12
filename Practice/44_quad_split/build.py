# Practice 44: WHICH WAY A QUAD SPLITS. Every quad becomes 2 triangles on export, and on a NON-PLANAR quad the chosen
# diagonal changes the shape. Two test surfaces, 6x6 quads: a saddle (z = k*x*y) and a dome (z = k*(1 - x^2 - y^2)).
# Each is triangulated with BEAUTY, FIXED, FIXED_ALTERNATE, SHORTEST_DIAGONAL and LONGEST_DIAGONAL, then measured
# against the true surface: max and mean height error (sampled inside every triangle) and the face-normal error.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Surface": 72}
N, K = 6, 0.35

def surf(kind):
    f = {"saddle": lambda x, y: K * x * y * 2, "dome": lambda x, y: K * (1 - x * x - y * y),
         "cylA": lambda x, y: K * ((x + y) / math.sqrt(2)) ** 2, "cylB": lambda x, y: K * ((x - y) / math.sqrt(2)) ** 2}[kind]
    bm = bmesh.new()
    vs = [[bm.verts.new((-1 + 2 * i / N, -1 + 2 * j / N, f(-1 + 2 * i / N, -1 + 2 * j / N))) for j in range(N + 1)] for i in range(N + 1)]
    for i in range(N):
        for j in range(N):
            bm.faces.new((vs[i][j], vs[i + 1][j], vs[i + 1][j + 1], vs[i][j + 1]))
    return bm, f

def grad_normal(f, x, y):
    h = 1e-4
    gx = (f(x + h, y) - f(x - h, y)) / (2 * h); gy = (f(x, y + h) - f(x, y - h)) / (2 * h)
    return Vector((-gx, -gy, 1)).normalized()

rows = []
for kind in ("saddle", "dome", "cylA", "cylB"):
    for qm in ("BEAUTY", "FIXED", "ALTERNATE", "SHORT_EDGE", "LONG_EDGE"):
        bm, f = surf(kind)
        bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method=qm)
        hmax = hsum = 0.0; ns = 0; nerr = 0.0
        for face in bm.faces:
            a, b, c = (v.co for v in face.verts)
            n = face.normal
            for u, v in ((1/3, 1/3), (0.5, 0.5), (0.5, 0.0), (0.0, 0.5), (0.2, 0.6), (0.6, 0.2)):
                p = a + (b - a) * u + (c - a) * v
                e = abs(p.z - f(p.x, p.y)); hmax = max(hmax, e); hsum += e; ns += 1
                nerr = max(nerr, math.degrees(n.angle(grad_normal(f, p.x, p.y))))
        rows.append((kind, qm, hmax, hsum / ns, nerr, len(bm.faces)))
        if kind == "dome" and qm == "BEAUTY":
            me = bpy.data.meshes.new("Surface"); bm.to_mesh(me)
            o = bpy.data.objects.new("Surface", me); bpy.context.scene.collection.objects.link(o)
        bm.free()
for kind, qm, hm, hmean, ne, nf in rows:
    print("SPLIT %-6s %-10s tris %d | height error max %.4f mean %.4f | worst normal error %.1f deg" % (kind, qm, nf, hm, hmean, ne))
