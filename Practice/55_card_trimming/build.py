# Practice 55: ALPHA CARD TRIMMING. Foliage cards, VFX flipbook planes and decal meshes are drawn as transparent
# quads; every transparent pixel inside the card is still shaded and blended (overdraw), often many layers deep.
# Fitting the card to the opaque shape with a few more vertices cuts that waste. Measured on two procedural alpha
# masks (a leaf drawn upright, and the same leaf drawn diagonally in its texture):
#   waste = (card area - opaque area) / card area,  for a k-gon that CONTAINS every opaque pixel, k = 4..16
# The k-gon is the intersection of k support half-planes (evenly spaced directions, best of 12 rotations).
import bpy, bmesh, math
import numpy as np

BUDGET = {"LeafCard": 8}
RES = 256

def leaf_mask(angle_deg):
    ys, xs = np.mgrid[0:RES, 0:RES]
    u = (xs + 0.5) / RES * 2 - 1
    v = (ys + 0.5) / RES * 2 - 1
    a = math.radians(angle_deg)
    x = u * math.cos(a) + v * math.sin(a)
    y = -u * math.sin(a) + v * math.cos(a)
    t = (y + 0.9) / 1.8                                     # 0 at stem, 1 at tip
    half = 0.42 * np.sin(np.clip(t, 0, 1) * math.pi) ** 0.8 * (1 - 0.35 * t)
    m = (np.abs(x) < half) & (t > 0) & (t < 1)
    stem = (np.abs(x) < 0.03) & (y < -0.85) & (y > -0.98)
    return m | stem

def opaque_points(m):
    ys, xs = np.nonzero(m)
    # all four corners of every opaque pixel, in 0..1 UV space
    pts = np.concatenate([np.stack([xs + dx, ys + dy], 1) for dx in (0, 1) for dy in (0, 1)]) / RES
    return pts

def kgon(pts, k):
    best = None
    for r in range(12):
        off = (r / 12) * (2 * math.pi / k)
        lines = []
        for i in range(k):
            a = off + 2 * math.pi * i / k
            n = np.array([math.cos(a), math.sin(a)])
            lines.append((n, float((pts @ n).max())))
        poly = []
        for i in range(k):
            (n1, d1), (n2, d2) = lines[i], lines[(i + 1) % k]
            A = np.array([n1, n2])
            poly.append(np.linalg.solve(A, np.array([d1, d2])))
        area = 0.5 * abs(sum(p[0] * q[1] - q[0] * p[1] for p, q in zip(poly, poly[1:] + poly[:1])))
        if best is None or area < best[0]:
            best = (area, poly)
    return best

rows = {}
for label, ang in (("upright leaf", 0), ("diagonal leaf", 40)):
    m = leaf_mask(ang)
    opaque = m.sum() / RES / RES
    pts = opaque_points(m)
    full = 1.0
    out = ["quad=full texture: waste %.0f%%" % (100 * (full - opaque) / full)]
    for k in (4, 6, 8, 12, 16):
        area, poly = kgon(pts, k)
        out.append("k%d (%d tris): %.0f%%" % (k, k - 2, 100 * (area - opaque) / area))
        rows[(label, k)] = poly
    print("TRIM %-14s opaque %.0f%% of texture | %s" % (label, 100 * opaque, " | ".join(out)))

# audit object: the 8-gon card for the diagonal leaf (UVs = the fitted polygon, position = same shape, 1 m texture)
poly = rows[("diagonal leaf", 8)]
bm = bmesh.new()
uvl = bm.loops.layers.uv.new("UVMap")
vs = [bm.verts.new(((p[0] - 0.5), 0, (0.5 - p[1]))) for p in poly]
f = bm.faces.new(vs)
for l, p in zip(f.loops, poly):
    l[uvl].uv = (p[0], 1 - p[1])
bmesh.ops.triangulate(bm, faces=[f], ngon_method="BEAUTY")
me = bpy.data.meshes.new("LeafCard"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("LeafCard", me)
mt = bpy.data.materials.new("Leaf"); mt.use_nodes = True
mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.2, 0.5, 0.15, 1)
o.data.materials.append(mt)
bpy.context.scene.collection.objects.link(o)
