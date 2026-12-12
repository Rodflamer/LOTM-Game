# Practice 56: A BETTER CARD FIT (follow-up to 55). 55 fitted k evenly-spaced support lines: wasteful on a long leaf
# and it made slivers near the tip. Here: start from the EXACT convex hull of the opaque pixels and repeatedly remove
# the edge whose removal adds the least area (extend its two neighbouring edges until they meet). The polygon always
# still contains every opaque pixel. Compared with 55 on waste, and on triangle quality after BEAUTY triangulation
# (worst angle, slivers < 4 deg, thin tris < 15 deg).
import bpy, bmesh, math
import numpy as np
from mathutils import Vector
from mathutils.geometry import convex_hull_2d

BUDGET = {"LeafCard": 6}
RES = 256

def leaf_mask(angle_deg):
    ys, xs = np.mgrid[0:RES, 0:RES]
    u = (xs + 0.5) / RES * 2 - 1
    v = (ys + 0.5) / RES * 2 - 1
    a = math.radians(angle_deg)
    x = u * math.cos(a) + v * math.sin(a)
    y = -u * math.sin(a) + v * math.cos(a)
    t = (y + 0.9) / 1.8
    half = 0.42 * np.sin(np.clip(t, 0, 1) * math.pi) ** 0.8 * (1 - 0.35 * t)
    m = (np.abs(x) < half) & (t > 0) & (t < 1)
    stem = (np.abs(x) < 0.03) & (y < -0.85) & (y > -0.98)
    return m | stem

def hull(m):
    ys, xs = np.nonzero(m)
    pts = np.concatenate([np.stack([xs + dx, ys + dy], 1) for dx in (0, 1) for dy in (0, 1)]) / RES
    pts = np.unique(pts, axis=0)
    idx = convex_hull_2d([tuple(p) for p in pts])
    return [np.array(pts[i]) for i in idx]

def area(P):
    return 0.5 * abs(sum(p[0] * q[1] - q[0] * p[1] for p, q in zip(P, P[1:] + P[:1])))

def cross(a, b):
    return a[0] * b[1] - a[1] * b[0]

def removal(P, i):
    # remove edge P[i]->P[i+1]: intersect line (P[i-1],P[i]) with line (P[i+1],P[i+2])
    n = len(P)
    a, b, c, d = P[i - 1], P[i], P[(i + 1) % n], P[(i + 2) % n]
    r, s = b - a, d - c
    den = cross(r, s)
    if abs(den) < 1e-12:
        return None
    t = cross(c - a, s) / den
    if t < 1:          # lines meet behind P[i]: removing this edge would cut into the shape
        return None
    q = a + r * t
    add = 0.5 * abs(cross(b - q, c - q))
    return add, q

def greedy(P, k):
    P = list(P)
    while len(P) > k:
        best = None
        for i in range(len(P)):
            r = removal(P, i)
            if r and (best is None or r[0] < best[0]):
                best = (r[0], i, r[1])
        if best is None:
            break
        _, i, q = best
        n = len(P)
        j = (i + 1) % n
        P[i] = q
        del P[j]
    return P

def tri_quality(P):
    bm = bmesh.new()
    vs = [bm.verts.new((p[0], p[1], 0)) for p in P]
    f = bm.faces.new(vs)
    bmesh.ops.triangulate(bm, faces=[f], ngon_method="BEAUTY")
    angs = []
    for fc in bm.faces:
        c = [v.co for v in fc.verts]
        for k in range(3):
            d1, d2 = c[k - 1] - c[k], c[(k + 1) % 3] - c[k]
            angs.append(math.degrees(d1.angle(d2)) if d1.length > 1e-9 and d2.length > 1e-9 else 0.0)
    bm.free()
    return min(angs), sum(1 for x in angs if x < 4), sum(1 for x in angs if x < 15)

keep = None
for label, ang in (("upright leaf", 0), ("diagonal leaf", 40)):
    m = leaf_mask(ang)
    opaque = m.sum() / RES / RES
    H = hull(m)
    out = ["hull %d verts waste %.0f%%" % (len(H), 100 * (area(H) - opaque) / area(H))]
    for k in (4, 6, 8):
        P = greedy(H, k)
        a = area(P)
        mn, sl, th = tri_quality(P)
        out.append("k%d: waste %.0f%% worst angle %.1f slivers %d thin %d" % (len(P), 100 * (a - opaque) / a, mn, sl, th))
        if label == "diagonal leaf" and k == 6:
            keep = P
    print("GREEDY %-14s | %s" % (label, " | ".join(out)))

bm = bmesh.new()
uvl = bm.loops.layers.uv.new("UVMap")
vs = [bm.verts.new((p[0] - 0.5, 0, 0.5 - p[1])) for p in keep]
f = bm.faces.new(vs)
for l, p in zip(f.loops, keep):
    l[uvl].uv = (p[0], 1 - p[1])
bmesh.ops.triangulate(bm, faces=[f], ngon_method="BEAUTY")
me = bpy.data.meshes.new("LeafCard"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("LeafCard", me)
mt = bpy.data.materials.new("Leaf"); mt.use_nodes = True
mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.2, 0.5, 0.15, 1)
o.data.materials.append(mt)
bpy.context.scene.collection.objects.link(o)
