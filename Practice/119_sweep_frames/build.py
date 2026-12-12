# Practice 119: SWEEPING A TUBE along a 3D path (cable, horn, tentacle, pipe): which frame orients the rings?
# Path: rises from the ground, goes VERTICAL, then curls over (a hook/horn). n=8 sides, 40 rings, r 0.08.
# Frames: (a) fixed up-vector (world Z) = what "Track to Z" / naive scripts do; (b) Frenet (curvature normal);
# (c) parallel transport (rotation-minimising, what Blender's curve "Minimum" twist does).
# Measured: worst roll jump between neighbouring rings (twist), worst quad corner skew, flipped/degenerate rings.
import bpy, bmesh, math
from mathutils import Vector, Quaternion

BUDGET = {"Hook_PT": 640}
R, n, K = 0.08, 8, 40

def path(u):                      # 0..1: flat run, rise to vertical, curl over
    if u < 0.3:  return Vector((u / 0.3 * 0.6, 0.0, 0.0))
    a = (u - 0.3) / 0.7 * math.radians(270)          # quarter circle up, then over the top and down
    return Vector((0.6 + 0.4 * math.sin(a), 0.15 * math.sin(a * 0.7), 0.4 * (1 - math.cos(a))))

P = [path(i / (K - 1)) for i in range(K)]
T = [((P[min(i + 1, K - 1)] - P[max(i - 1, 0)])).normalized() for i in range(K)]

def frames(kind):
    N = []
    if kind == "up":
        for t in T:
            x = t.cross(Vector((0, 0, 1)))
            N.append(x.normalized() if x.length > 1e-6 else Vector((0, 0, 0)))
    elif kind == "frenet":
        for i in range(K):
            d = T[min(i + 1, K - 1)] - T[max(i - 1, 0)]
            b = (d - d.dot(T[i]) * T[i])
            N.append(b.normalized() if b.length > 1e-6 else Vector((0, 0, 0)))
    else:
        nrm = T[0].cross(Vector((0, 0, 1))).normalized(); N.append(nrm)
        for i in range(1, K):
            q = T[i - 1].rotation_difference(T[i]); nrm = (q @ nrm); nrm = (nrm - nrm.dot(T[i]) * T[i]).normalized(); N.append(nrm)
    return N

def tube(N):
    bm = bmesh.new(); rings = []
    for i in range(K):
        nn = N[i]; bb = T[i].cross(nn)
        rings.append([bm.verts.new(P[i] + R * (math.cos(2*math.pi*j/n) * nn + math.sin(2*math.pi*j/n) * bb)) for j in range(n)])
    for i in range(K - 1):
        for j in range(n):
            bm.faces.new((rings[i][j], rings[i][(j+1) % n], rings[i+1][(j+1) % n], rings[i+1][j]))
    for ring, c in ((rings[0], P[0]), (rings[-1], P[-1])):      # closed ends: triangle fan caps
        cv = bm.verts.new(c)
        for j in range(n): bm.faces.new((ring[j], ring[(j+1) % n], cv))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

for kind in ("up", "frenet", "pt"):
    N = frames(kind)
    degenerate = sum(1 for v in N if v.length < 0.5)
    jumps = []
    for i in range(1, K):
        if N[i].length < 0.5 or N[i-1].length < 0.5: jumps.append(180.0); continue
        q = T[i-1].rotation_difference(T[i]); carried = (q @ N[i-1])
        jumps.append(math.degrees(carried.angle(N[i])))
    bm = tube(N) if degenerate == 0 else None
    skew = 0.0
    if bm:
        for f in bm.faces:
            vs = [v.co for v in f.verts]
            if len(vs) != 4: continue
            for k in range(4):
                a = (vs[k-1] - vs[k]).angle(vs[(k+1) % 4] - vs[k]); skew = max(skew, abs(90 - math.degrees(a)))
        bm.free()
    print("SWP %-6s degenerate rings %d | worst roll jump %6.1f deg (mean %5.1f) | worst quad skew %s" %
          (kind, degenerate, max(jumps), sum(jumps) / len(jumps), ("%.1f deg" % skew) if bm else "n/a (broken)"))

bm = tube(frames("pt"))
me = bpy.data.meshes.new("Hook_PT"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Hook_PT", me); bpy.context.scene.collection.objects.link(o)
