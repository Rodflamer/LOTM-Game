# Practice 106: SWORD BLADE CROSS-SECTION and the moving highlight. A blade turned in the hand should show a highlight
# that SLIDES across its width. Cross-sections, same width/thickness, measured by sweeping the blade's roll angle from
# -20 to +20 deg in 0.5 deg steps against a fixed mirror-like light (lit where |normal angle + roll| < 2 deg):
#   dead   = share of roll angles where NOTHING on the face is lit (blade goes dull)
#   pop    = largest change of lit width between neighbouring roll steps (highlight snapping on/off)
#   travel = how far across the width the highlight centre moves over the sweep (0 = never moves)
# plus GPU verts per cross-section (flat facets split verts) and tris for a straight blade.
import bpy, bmesh, math

HALF_W, HALF_T = 1.0, 0.15          # unitless section: half width 1, half thickness 0.15
LOBE = 2.0
BUDGET = {"Blade_lenticular4": 40}

def sections():
    # each: list of (x0, x1, normal-angle at x0, normal-angle at x1) across ONE side, x from -1 to 1
    out = {}
    a = math.degrees(math.atan(HALF_T / HALF_W))
    out["diamond flat (2 facets)"] = ([(-1, 0, a, a), (0, 1, -a, -a)], 4, False)
    ch = 0.3
    b = math.degrees(math.atan(HALF_T * 0.5 / (HALF_W - ch)))
    out["hexagonal flat (centre flat)"] = ([(-1, -ch, b, b), (-ch, ch, 0, 0), (ch, 1, -b, -b)], 6, False)
    R = (HALF_W ** 2 + HALF_T ** 2) / (2 * HALF_T)
    def arc_ang(x):
        return -math.degrees(math.asin(x / R))
    for n in (2, 4, 8):
        xs = [-1 + 2 * k / n for k in range(n + 1)]
        flat = [(xs[k], xs[k + 1], arc_ang((xs[k] + xs[k + 1]) / 2), arc_ang((xs[k] + xs[k + 1]) / 2)) for k in range(n)]
        smooth = [(xs[k], xs[k + 1], arc_ang(xs[k]), arc_ang(xs[k + 1])) for k in range(n)]
        out["lenticular %d flat" % n] = (flat, 2 * n, False)
        out["lenticular %d smooth" % n] = (smooth, 2 * n, True)
    return out

def sweep(segs):
    res = []
    for k in range(81):
        roll = -20 + 0.5 * k
        lit, cx = 0.0, 0.0
        for x0, x1, n0, n1 in segs:
            M = 200
            for i in range(M):
                u = (i + 0.5) / M
                ang = n0 + (n1 - n0) * u
                if abs(ang + roll) < LOBE:
                    w = (x1 - x0) / M
                    lit += w; cx += w * (x0 + (x1 - x0) * u)
        res.append((lit, cx / lit if lit else None))
    dead = sum(1 for l, _ in res if l == 0) / len(res)
    pop = max(abs(res[k][0] - res[k - 1][0]) for k in range(1, len(res)))
    cs = [c for _, c in res if c is not None]
    travel = (max(cs) - min(cs)) if cs else 0
    return dead, pop, travel

for name, (segs, ring, smooth) in sections().items():
    dead, pop, travel = sweep(segs)
    corners = ring if smooth else 2 * ring       # flat facets: every face corner its own vert (2 edges split both sides)
    gpu = ring + 2 if smooth else 2 * ring       # smooth: +2 for the sharp cutting edges (split normals)
    print("BLADE %-28s ring %2d | gpu verts/section %2d | tris straight blade %3d | dead %3.0f%% | pop %.2f of width | travel %.2f" %
          (name, ring, gpu, 2 * ring + ring + (ring - 2), 100 * dead, pop / 2, travel / 2))

# audit object: lenticular 4 per side, one length segment (straight blade), tip fan, base cap as a strip
L, W2, T2, n = 0.8, 0.03, 0.0045, 4
R = (W2 ** 2 + T2 ** 2) / (2 * T2)
def ring_pts(scale, z):
    pts = []
    for k in range(n + 1):           # top side, x from -W2 to W2
        x = -W2 + 2 * W2 * k / n
        pts.append((x * scale, (math.sqrt(R * R - x * x) - (R - T2)) * scale, z))
    for k in range(n - 1, 0, -1):    # bottom side back
        x = -W2 + 2 * W2 * k / n
        pts.append((x * scale, -(math.sqrt(R * R - x * x) - (R - T2)) * scale, z))
    return pts
bm = bmesh.new()
r0 = [bm.verts.new(p) for p in ring_pts(1.0, 0.0)]
r1 = [bm.verts.new(p) for p in ring_pts(0.8, L)]
tip = bm.verts.new((0, 0, L + 0.12))
m = len(r0)
for i in range(m):
    bm.faces.new((r0[i], r0[(i + 1) % m], r1[(i + 1) % m], r1[i]))
    bm.faces.new((r1[i], r1[(i + 1) % m], tip))
i, j, turn = 0, m - 1, 0                    # strip-triangulate the base (no centre pole of slivers)
seq = [r0[0]] + r0[1:]
top = r0[:n + 1]; bot = [r0[0]] + r0[n + 1:][::-1] + [r0[n]]
for k in range(n):
    a, b, c, d = top[k], top[k + 1], bot[k + 1], bot[k]
    if c is b or d is a:
        bm.faces.new((a, b, c) if c is not b else (a, b, d))
    else:
        bm.faces.new((a, b, c, d))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Blade_lenticular4"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Blade_lenticular4", me)
bpy.context.scene.collection.objects.link(o)
