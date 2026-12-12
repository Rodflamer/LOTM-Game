# Practice 105: A GRATE / GRILLE (vents, sewer grates, cage doors, window bars). N x N square holes in a 2 m panel.
# Four ways to build it, measured:
#   A boxes      : 2(N+1) separate crossing bars, same thickness  -> tris, coplanar z-fight area, hidden faces inside
#   B stacked    : same boxes, Y bars sit ON TOP of X bars          -> no z-fight, no interpenetration
#   C lattice    : one welded slab, faces on the lattice grid (all quads)
#   D dissolved  : C after limited dissolve + triangulate (fewer tris?) -> tris, worst angle, slivers
#   E alpha card : 2 tris, but the full panel is drawn (overdraw) and needs texels across each bar
import bpy, bmesh, math

N, P, W, T = 4, 2.0, 0.1, 0.05
S = (P - W) / N
BUDGET = {"Grate_lattice": 460}

coords = sorted(set([round(i * S, 6) for i in range(N + 1)] + [round(i * S + W, 6) for i in range(N + 1)]))

def lattice():
    bm = bmesh.new()
    vid = {}
    def v(i, j):
        if (i, j) not in vid:
            vid[(i, j)] = bm.verts.new((coords[i], coords[j], 0.0))
        return vid[(i, j)]
    for i in range(len(coords) - 1):
        for j in range(len(coords) - 1):
            if i % 2 == 1 and j % 2 == 1:      # odd cell in both directions = a hole
                continue
            bm.faces.new((v(i, j), v(i + 1, j), v(i + 1, j + 1), v(i, j + 1)))
    ext = bmesh.ops.extrude_face_region(bm, geom=bm.faces[:])
    bmesh.ops.translate(bm, vec=(0, 0, T), verts=[e for e in ext["geom"] if isinstance(e, bmesh.types.BMVert)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def worst_angle(bm):
    m = 180.0
    sl = 0
    for f in bm.faces:
        c = [v.co for v in f.verts]
        for k in range(len(c)):
            a = math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % len(c)] - c[k]))
            m = min(m, a)
            sl += a < 10
    return m, sl

def tris(bm):
    return sum(len(f.verts) - 2 for f in bm.faces)

# A / B: separate boxes (analytic + built counts)
nb = 2 * (N + 1)
tri_box = 12 * nb
cross = (N + 1) ** 2
zfight = 2 * cross * W * W                 # top + bottom squares coplanar at every crossing (same thickness)
hidden = cross * 4 * W * T                 # side walls of one bar running inside the other
print("GRATE A boxes      tris %4d | coplanar z-fight area %.3f m2 (%d squares) | hidden faces inside %.3f m2" % (tri_box, zfight, 2 * cross, hidden))
print("GRATE B stacked    tris %4d | z-fight 0 | hidden contact %.3f m2 (top bar bottoms on lower tops, never visible) | depth %.2f m" % (tri_box, 2 * cross * W * W / 2, 2 * T))

# C lattice
bm = lattice()
tc = tris(bm); mc, sc = worst_angle(bm)
bmt = bm.copy(); bmesh.ops.triangulate(bmt, faces=bmt.faces[:]); mct, _ = worst_angle(bmt); bmt.free()
print("GRATE C lattice    tris %4d | verts %4d | worst tri angle %.1f | quads only, no ngons" % (tc, len(bm.verts), mct))

# D dissolved
bd = bm.copy()
bmesh.ops.dissolve_limit(bd, angle_limit=math.radians(1), verts=bd.verts[:], edges=bd.edges[:])
ng = sum(len(f.verts) > 4 for f in bd.faces)
bmesh.ops.triangulate(bd, faces=bd.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
md, sd = worst_angle(bd)
ar = [f.calc_area() for f in bd.faces]
print("GRATE D dissolved  tris %4d | verts %4d | ngons before tri %d | worst angle %.1f | corners < 10 deg %d | longest/shortest tri area %.0f" % (tris(bd), len(bd.verts), ng, md, sd, max(ar) / min(ar)))
print("GRATE D formula    one face with H holes and V verts -> V + 2H - 2 tris; front = %d vs lattice %d" % (4 + 4 * N * N + 2 * N * N - 2, 2 * ((2 * N + 1) ** 2 - N * N)))
bd.free()

# E alpha card
bar_frac = 1 - (N * (S - W)) ** 2 / P ** 2
for px_per_bar in (2, 4):
    res = px_per_bar * P / W
    print("GRATE E card       tris    2 | drawn area %.2f m2, metal only %.2f (%.0f%% of fill wasted on holes) | %d texels/bar -> %4.0f px texture" % (P * P, bar_frac * P * P, 100 * (1 - bar_frac), px_per_bar, res))
for d in (20, 60, 120):
    print("GRATE distance %3d studs: bar %.1f px wide, hole %.1f px (rule px = studs*780/dist, bar %.2f studs)" % (d, W / 0.28 * 780 / d, (S - W) / 0.28 * 780 / d, W / 0.28))

me = bpy.data.meshes.new("Grate_lattice"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Grate_lattice", me)
bpy.context.scene.collection.objects.link(o)
