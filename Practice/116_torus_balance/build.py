# Practice 116: TORUS (ring, handle, tyre, donut). N major segments around the ring x n minor segments around the tube.
# Prediction from chord error (R·π²/2N² vs r·π²/2n²): balanced when N/n ≈ sqrt((R+r)/r) (outer edge is the worst place).
# Measured: worst true-surface distance to the mesh, split by which direction dominates.
import bpy, bmesh, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree

BUDGET = {"Torus_24x8": 384}

def torus(R, r, N, n):
    bm = bmesh.new()
    vs = [[bm.verts.new(((R + r * math.cos(2*math.pi*j/n)) * math.cos(2*math.pi*i/N),
                         (R + r * math.cos(2*math.pi*j/n)) * math.sin(2*math.pi*i/N),
                          r * math.sin(2*math.pi*j/n))) for j in range(n)] for i in range(N)]
    for i in range(N):
        for j in range(n):
            bm.faces.new((vs[i][j], vs[(i+1) % N][j], vs[(i+1) % N][(j+1) % n], vs[i][(j+1) % n]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def pts(R, r, K=360, k=90):
    return [Vector(((R + r*math.cos(2*math.pi*b/k))*math.cos(2*math.pi*a/K), (R + r*math.cos(2*math.pi*b/k))*math.sin(2*math.pi*a/K), r*math.sin(2*math.pi*b/k)))
            for a in range(K) for b in range(k)]

for R, r in ((1.0, 0.25), (1.0, 0.5), (1.0, 0.1)):
    P = pts(R, r)
    print("TOR R%.2f r%.2f  predicted N/n ~ %.2f" % (R, r, math.sqrt((R + r) / r)))
    best = {}
    for N in (8, 12, 16, 24, 32, 48):
        for n in (4, 6, 8, 12, 16):
            bm = torus(R, r, N, n); t = BVHTree.FromBMesh(bm)
            e = max(t.find_nearest(p)[3] for p in P)
            emaj = (R + r) * (1 - math.cos(math.pi / N)); emin = r * (1 - math.cos(math.pi / n))
            tris = 2 * N * n
            print("TOR  N%2d n%2d tris %4d  err %.4f (x r %.3f)  chord-major %.4f chord-minor %.4f %s" % (N, n, tris, e, e / r, emaj, emin, "<-major" if emaj > 1.5*emin else ("<-minor" if emin > 1.5*emaj else "balanced")))
            if tris not in best or e < best[tris][0]:
                best[tris] = (e, N, n)
            bm.free()
    for tris in sorted(best):
        e, N, n = best[tris]
        print("TOR  best at %4d tris: N%d n%d err %.4f ratio %.1f" % (tris, N, n, e, N / n))

bm = torus(1.0, 0.25, 24, 8)
me = bpy.data.meshes.new("Torus_24x8"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Torus_24x8", me); bpy.context.scene.collection.objects.link(o)
