# Practice 71: follow-up to 70. A real game barrel is an N-sided prism, not a true circle: its faces sit INSIDE the
# circle by up to R(1 - cos(pi/N)). A card bent for the true circle (70's method) therefore floats too high over
# face middles, or dips into the body near the edges if it is aligned differently. Alternative: snap the card to the
# barrel's own facets (one card vertex column over every barrel edge, offset eps along the averaged edge normal).
# Measured against the FACETED barrel (2D cross-section): gap min / max over the card (mm). Ideal = eps everywhere.
import bpy, bmesh, math

BUDGET = {"Emblem_snapped": 16}
EPS = 0.002
R, N = 0.5, 16          # 16-sided barrel, 1 m wide
W, H = 0.20, 0.08       # card 20 cm wide

poly = [(R * math.cos(2 * math.pi * k / N), R * math.sin(2 * math.pi * k / N)) for k in range(N)]

def dist_to_barrel(px, py):
    best = 1e9
    for (ax, ay), (bx, by) in zip(poly, poly[1:] + poly[:1]):
        ex, ey = bx - ax, by - ay
        t = max(0, min(1, ((px - ax) * ex + (py - ay) * ey) / (ex * ex + ey * ey)))
        best = min(best, math.hypot(px - ax - t * ex, py - ay - t * ey))
    # inside if within the polygon (convex: inside all edges)
    inside = all((bx - ax) * (py - ay) - (by - ay) * (px - ax) > 0 for (ax, ay), (bx, by) in zip(poly, poly[1:] + poly[:1]))
    return -best if inside else best

def gaps(cols):
    g = []
    for (x0, y0), (x1, y1) in zip(cols, cols[1:]):
        for s in range(21):
            t = s / 20
            g.append(dist_to_barrel(x0 + t * (x1 - x0), y0 + t * (y1 - y0)))
    return min(g), max(g)

def circle_card(n, phase):
    a0 = phase - W / R / 2
    return [((R + EPS) * math.cos(a0 + (W / R) * i / n), (R + EPS) * math.sin(a0 + (W / R) * i / n)) for i in range(n + 1)]

def snapped_card(centre_angle):
    # card spans [c - half, c + half] in angle; vertices at every barrel edge angle inside it, plus the two ends
    half = W / R / 2
    angs = [centre_angle - half] + [2 * math.pi * k / N for k in range(-N, 2 * N)
                                     if centre_angle - half < 2 * math.pi * k / N < centre_angle + half] + [centre_angle + half]
    cols = []
    for a in angs:
        # point on the barrel surface at angle a (on the facet), pushed out along the facet normal (edges: averaged)
        k = math.floor(a / (2 * math.pi / N))
        a0, a1 = 2 * math.pi * k / N, 2 * math.pi * (k + 1) / N
        (ax, ay), (bx, by) = (R * math.cos(a0), R * math.sin(a0)), (R * math.cos(a1), R * math.sin(a1))
        # intersect the ray at angle a with the facet a0..a1
        dx, dy = math.cos(a), math.sin(a)
        ex, ey = bx - ax, by - ay
        den = dx * ey - dy * ex
        s = (ax * ey - ay * ex) / den
        px, py = s * dx, s * dy
        on_edge = abs((a - a0) % (2 * math.pi / N)) < 1e-9
        nx, ny = (math.cos(a), math.sin(a)) if on_edge else (math.cos((a0 + a1) / 2), math.sin((a0 + a1) / 2))
        off = EPS / math.cos(math.pi / N) if on_edge else EPS     # mitre: keep eps from BOTH faces at an edge
        cols.append((px + off * nx, py + off * ny))
    return cols

print("SNAP barrel R %.2f, %d sides (faces sit up to %.1f mm inside the circle); card %.2f m, eps %.0f mm" % (R, N, 1000 * R * (1 - math.cos(math.pi / N)), W, 1000 * EPS))
for label, cols in (("70-style, 3 segs, centred on a FACE", circle_card(3, math.pi / N)),
                    ("70-style, 3 segs, centred on an EDGE", circle_card(3, 0.0)),
                    ("70-style, 8 segs, centred on a face", circle_card(8, math.pi / N)),
                    ("snapped to facets, centred on a face", snapped_card(math.pi / N)),
                    ("snapped to facets, centred on an edge", snapped_card(0.0))):
    lo, hi = gaps(cols)
    print("SNAP %-38s | %2d segments | gap %5.2f .. %5.2f mm%s" % (label, len(cols) - 1, 1000 * lo, 1000 * hi, "  INSIDE THE BODY" if lo < 0 else ""))

cols = snapped_card(math.pi / N)
bm = bmesh.new()
uvl = bm.loops.layers.uv.new("UVMap")
u = [0.0]
for (x0, y0), (x1, y1) in zip(cols, cols[1:]):
    u.append(u[-1] + math.hypot(x1 - x0, y1 - y0))
vs = [(bm.verts.new((x, y, -H / 2)), bm.verts.new((x, y, H / 2))) for x, y in cols]
for i in range(len(cols) - 1):
    f = bm.faces.new((vs[i][0], vs[i + 1][0], vs[i + 1][1], vs[i][1]))
    for l, uv in zip(f.loops, ((u[i] / u[-1], 0), (u[i + 1] / u[-1], 0), (u[i + 1] / u[-1], 1), (u[i] / u[-1], 1))):
        l[uvl].uv = uv
me = bpy.data.meshes.new("Emblem_snapped"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Emblem_snapped", me); bpy.context.scene.collection.objects.link(o)
