# Practice 75: DO LONG BEVEL STRIPS NEED CUTS? (follow-up to 74a). Limited Dissolve leaves each bevel strip as one long
# quad = 2 sliver tris (75:1). 51a showed thin tris waste 2x2-quad shading. Here a strip of length L px and width w px
# (on screen, tilted 7 deg) is split into k segments (2k tris) and rasterised in pure Python:
#   overshade = 4 x (2x2 quads each tri touches, summed) / pixels covered      (1.00 = no waste)
# Question: does cutting the strip into shorter, fatter-looking pieces lower the waste, or only add tris?
import bpy, bmesh, math

BUDGET = {"Slab_bevel": 220}
ANG = math.radians(7)

def tris_of(L, w, k):
    ux, uy = math.cos(ANG), math.sin(ANG)
    vx, vy = -uy, ux
    pts = lambda s, t: (5 + s * ux + t * vx, 5 + s * uy + t * vy)
    out = []
    for i in range(k):
        s0, s1 = L * i / k, L * (i + 1) / k
        a, b, c, d = pts(s0, 0), pts(s1, 0), pts(s1, w), pts(s0, w)
        out += [(a, b, c), (a, c, d)]
    return out

def inside(p, t):
    (x1, y1), (x2, y2), (x3, y3) = t
    d1 = (p[0] - x2) * (y1 - y2) - (x1 - x2) * (p[1] - y2)
    d2 = (p[0] - x3) * (y2 - y3) - (x2 - x3) * (p[1] - y3)
    d3 = (p[0] - x1) * (y3 - y1) - (x3 - x1) * (p[1] - y1)
    neg = d1 < 0 or d2 < 0 or d3 < 0
    pos = d1 > 0 or d2 > 0 or d3 > 0
    return not (neg and pos)

def overshade(L, w, k):
    owner = {}
    quads = 0
    for ti, t in enumerate(tris_of(L, w, k)):
        xs = [p[0] for p in t]; ys = [p[1] for p in t]
        q = set()
        for x in range(int(min(xs)) - 1, int(max(xs)) + 2):
            for y in range(int(min(ys)) - 1, int(max(ys)) + 2):
                if (x, y) in owner:
                    continue
                if inside((x + 0.5, y + 0.5), t):
                    owner[(x, y)] = ti
                    q.add((x // 2, y // 2))
        quads += len(q)
    return 4 * quads / max(len(owner), 1)

for L in (400, 100):
    for w in (1, 2, 4, 8):
        row = []
        for k in (1, 2, 4, 8, 16):
            row.append("k%-2d %.2f" % (k, overshade(L, w, k)))
        print("STRIP L %3d px w %d px (aspect %3.0f:1) | %s" % (L, w, L / w, " | ".join(row)))

# audit object: the 74a slab with its bevel strips left UNCUT (what this study recommends)
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1.0)
bmesh.ops.scale(bm, vec=(1.0, 0.6, 0.15), verts=bm.verts)
bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.04, segments=3, affect="EDGES", profile=0.5)
bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
me = bpy.data.meshes.new("Slab_bevel"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Slab_bevel", me)
bpy.context.scene.collection.objects.link(o)
