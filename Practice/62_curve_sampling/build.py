# Practice 62: CABLES, HOSES and ROPES from a curve. How many rings, and WHERE? A cable path with long straights,
# one tight bend and an S-turn (Catmull-Rom through control points, sampled 6000x = the "true" curve).
# Ring placement compared at the same ring count:
#   uniform t        = Blender's default curve resolution (same number of points per span, whatever its length)
#   uniform length   = evenly spaced along the cable
#   adaptive         = greedy: keep inserting a ring where the polyline is furthest from the true curve
# Measured: worst chord error (how far the mesh centreline cuts the corner), x cable radius.
# Second test, the ring FRAMES: Frenet frames (curvature direction) vs rotation-minimising (parallel transport):
# the largest twist between neighbouring rings, which shows as a pinched, corkscrewed tube at an S-bend.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Cable": 400}
R = 0.03
CP = [Vector(p) for p in ((0, 0, 0), (1.2, 0, 0), (1.5, 0.05, 0), (1.6, 0.3, 0.05), (1.45, 0.5, 0.1),
                          (1.1, 0.55, 0.1), (0.7, 0.9, 0.15), (0.75, 1.4, 0.15), (1.3, 1.7, 0.1), (2.6, 1.75, 0.0))]

def catmull(p0, p1, p2, p3, t):
    return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3)

PER = 600
pts = [CP[0] + (CP[0] - CP[1])] + CP + [CP[-1] + (CP[-1] - CP[-2])]
dense, tpar = [], []
for s in range(len(CP) - 1):
    for k in range(PER):
        dense.append(catmull(pts[s], pts[s + 1], pts[s + 2], pts[s + 3], k / PER)); tpar.append(s + k / PER)
dense.append(CP[-1].copy()); tpar.append(len(CP) - 1)
arc = [0.0]
for a, b in zip(dense, dense[1:]):
    arc.append(arc[-1] + (b - a).length)
L = arc[-1]

def seg_dist(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-12)))
    return (p - (a + ab * t)).length

def err(idx):
    worst = 0.0
    for i, j in zip(idx, idx[1:]):
        for k in range(i, j, 3):
            worst = max(worst, seg_dist(dense[k], dense[i], dense[j]))
    return worst

def uniform_t(n):
    segs = len(CP) - 1
    per = max(1, round((n - 1) / segs))
    return sorted({min(len(dense) - 1, round(s * PER + k * PER / per)) for s in range(segs) for k in range(per)} | {len(dense) - 1})

def uniform_len(n):
    out, j = [], 0
    for k in range(n):
        target = L * k / (n - 1)
        while j < len(arc) - 1 and arc[j] < target:
            j += 1
        out.append(j)
    return sorted(set(out))

def adaptive(n):
    idx = [0, len(dense) - 1]
    while len(idx) < n:
        best = (-1, None, None)
        for a, b in zip(idx, idx[1:]):
            for k in range(a + 1, b, 3):
                d = seg_dist(dense[k], dense[a], dense[b])
                if d > best[0]:
                    best = (d, k, a)
        idx = sorted(idx + [best[1]])
    return idx

print("CABLE length %.2f m, radius %.2f m" % (L, R))
for n in (12, 24, 48):
    row = []
    for name, fn in (("uniform t", uniform_t), ("uniform length", uniform_len), ("adaptive", adaptive)):
        idx = fn(n)
        row.append("%s %d rings err %.2f r" % (name, len(idx), err(idx) / R))
    print("CABLE N=%d | %s" % (n, " | ".join(row)))

# frames along the adaptive 24-ring centreline
idx = adaptive(24)
P = [dense[i] for i in idx]
T = [((P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()) for i in range(len(P))]

def frenet():
    N = []
    for i in range(len(P)):
        a, b = T[max(i - 1, 0)], T[min(i + 1, len(P) - 1)]
        n = (b - a)
        n = n - T[i] * n.dot(T[i])
        N.append(n.normalized() if n.length > 1e-6 else (N[-1] if N else Vector((0, 0, 1))))
    return N

def rmf():   # double-reflection rotation-minimising frame (Wang et al. 2008)
    up = Vector((0, 0, 1))
    N = [(up - T[0] * up.dot(T[0])).normalized()]
    for i in range(len(P) - 1):
        v1 = P[i + 1] - P[i]; c1 = v1.dot(v1)
        rL = N[i] - (2 / c1) * v1.dot(N[i]) * v1
        tL = T[i] - (2 / c1) * v1.dot(T[i]) * v1
        v2 = T[i + 1] - tL; c2 = v2.dot(v2)
        n = rL - (2 / c2) * v2.dot(rL) * v2 if c2 > 1e-12 else rL
        N.append(n.normalized())
    return N

def twist(N):
    w = 0.0
    for i in range(len(P) - 1):
        # bring N[i] onto ring i+1 by the minimal rotation T[i]->T[i+1], then measure the leftover twist
        q = T[i].rotation_difference(T[i + 1])
        a = q @ N[i]
        w = max(w, math.degrees(a.angle(N[i + 1])))
    return w

FN, RN = frenet(), rmf()
print("FRAMES 24 rings | Frenet worst twist between rings %.0f deg | rotation-minimising %.1f deg" % (twist(FN), twist(RN)))

# audit object: 8-sided cable on the adaptive 24 rings with RMF frames, poked caps
SIDES = 8
bm = bmesh.new()
rings = []
for p, t, n in zip(P, T, RN):
    b = t.cross(n)
    rings.append([bm.verts.new(p + R * (math.cos(2 * math.pi * k / SIDES) * n + math.sin(2 * math.pi * k / SIDES) * b)) for k in range(SIDES)])
for r0, r1 in zip(rings, rings[1:]):
    for k in range(SIDES):
        bm.faces.new((r0[k], r0[(k + 1) % SIDES], r1[(k + 1) % SIDES], r1[k]))
caps = [bm.faces.new(rings[0][::-1]), bm.faces.new(rings[-1])]
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bmesh.ops.poke(bm, faces=caps)
me = bpy.data.meshes.new("Cable"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Cable", me)
bpy.context.scene.collection.objects.link(o)
