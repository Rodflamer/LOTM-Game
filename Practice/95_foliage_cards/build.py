# Practice 95: FOLIAGE CARD LAYOUT. A bush / grass tuft / small plant as crossed alpha cards: how many cards, and
# should one lie flat? Each card is a 1 x 1 vertical quad through the centre (two-sided, as Roblox draws cards).
# Orthographic views over the upper hemisphere (elevation 0..80 deg x 24 azimuths). Per view, on an 80x80 grid:
#   coverage = projected area of the UNION of cards (how full the bush looks)
#   overdraw = sum of the cards' projected areas / union (alpha-blended pixels drawn per visible pixel: the fill cost)
# Reported per layout: tris, worst / best coverage, worst/best ratio (1 = looks equally full from everywhere), the
# worst view, mean overdraw.
import bpy, bmesh, math

BUDGET = {"Bush_star3_top": 8}
N = 80

def cards(n, top=False):
    q = []
    for k in range(n):
        a = math.pi * k / n
        dx, dy = 0.5 * math.cos(a), 0.5 * math.sin(a)
        q.append([(-dx, -dy, -0.5), (dx, dy, -0.5), (dx, dy, 0.5), (-dx, -dy, 0.5)])
    if top:
        q.append([(-0.5, -0.5, 0.0), (0.5, -0.5, 0.0), (0.5, 0.5, 0.0), (-0.5, 0.5, 0.0)])
    return q

def project(p, az, el):
    # view direction d (from the eye toward the bush); screen axes u (right) and v (up)
    ca, sa, ce, se = math.cos(az), math.sin(az), math.cos(el), math.sin(el)
    u = (-sa, ca, 0.0)
    v = (-se * ca, -se * sa, ce)
    return (p[0] * u[0] + p[1] * u[1] + p[2] * u[2], p[0] * v[0] + p[1] * v[1] + p[2] * v[2])

def inside(pt, poly):
    s = 0
    for i in range(4):
        (x1, y1), (x2, y2) = poly[i], poly[(i + 1) % 4]
        c = (x2 - x1) * (pt[1] - y1) - (y2 - y1) * (pt[0] - x1)
        if abs(c) < 1e-12:
            continue
        if s == 0:
            s = 1 if c > 0 else -1
        elif (c > 0) != (s > 0):
            return False
    return s != 0

def view_stats(qs, az, el):
    polys = [[project(p, az, el) for p in q] for q in qs]
    cell = 2.0 / N
    union = total = 0
    for i in range(N):
        for j in range(N):
            pt = (-1 + (i + 0.5) * cell, -1 + (j + 0.5) * cell)
            h = sum(inside(pt, pl) for pl in polys)
            union += h > 0
            total += h
    return union * cell * cell, total / max(union, 1)

layouts = [("X2", cards(2)), ("star3", cards(3)), ("star4", cards(4)), ("X2+top", cards(2, True)), ("star3+top", cards(3, True))]
for name, qs in layouts:
    covs, ods = [], []
    for el in (0, 20, 40, 60, 80):
        for a in range(24):
            c, o = view_stats(qs, math.radians(a * 15 + 7.5 * (el == 0) * 0), math.radians(el))
            covs.append((c, el, a * 15)); ods.append(o)
    lo, hi = min(covs), max(covs)
    print("CARDS %-9s tris %2d | coverage worst %.2f (el %2d az %3d) best %.2f | worst/best %.2f | overdraw mean %.2f max %.2f"
          % (name, 2 * len(qs), lo[0], lo[1], lo[2], hi[0], lo[0] / hi[0], sum(ods) / len(ods), max(ods)))

# audit object: star3 + top card bush, 8 tris
bm = bmesh.new()
for q in cards(3, True):
    bm.faces.new([bm.verts.new(p) for p in q])
me = bpy.data.meshes.new("Bush_star3_top"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Bush_star3_top", me)
bpy.context.scene.collection.objects.link(o)
