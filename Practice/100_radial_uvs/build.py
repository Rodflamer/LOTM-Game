# Practice 100: UVs FOR ROUND, SYMMETRIC PARTS (coin faces, shields, wheel rims). With N-fold symmetry, all N wedges
# can share ONE patch of texture (overlapping UVs). How much texel density does that really buy, and what about a
# thin ring (a rim)? Everything is scaled to fill a 0..1 UV square (uniform scale, no stretch, best rotation).
#   density     = UV units per metre (x texture size = texels per metre); relative to the unique planar map
#   utilisation = share of the UV square covered
# Shapes: a full disc r 1, and a thin ring r 0.9..1.0. Methods: unique planar, overlapped wedges (N = 2, 4, 5, 8),
# and for the ring an UNROLLED strip (straightened, cut into k stacked rows, best k).
import bpy, bmesh, math

BUDGET = {"Coin": 80}

def wedge_pts(theta, r0, r1, n=64):
    pts = [(r1 * math.cos(theta * i / n), r1 * math.sin(theta * i / n)) for i in range(n + 1)]
    if r0 <= 0:
        pts.append((0.0, 0.0))
    else:
        pts += [(r0 * math.cos(theta * i / n), r0 * math.sin(theta * i / n)) for i in range(n, -1, -1)]
    return pts

def best_fit(pts):
    best = None
    for a in range(0, 180, 1):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        xs = [x * c - y * s for x, y in pts]; ys = [x * s + y * c for x, y in pts]
        m = max(max(xs) - min(xs), max(ys) - min(ys))
        if best is None or m < best:
            best = m
    return 1.0 / best          # uniform scale that fits the square

def area(theta, r0, r1):
    return theta / 2 * (r1 * r1 - r0 * r0)

for name, r0, r1 in (("disc", 0.0, 1.0), ("ring", 0.9, 1.0)):
    base = best_fit(wedge_pts(2 * math.pi, r0, r1))
    for n in (1, 2, 4, 5, 8):
        th = 2 * math.pi / n
        s = best_fit(wedge_pts(th, r0, r1)) if n > 1 else base
        print("RADIAL %-4s %-11s density x%4.2f | utilisation %3.0f%%" % (name, "unique" if n == 1 else "overlap /%d" % n, s / base, 100 * area(th, r0, r1) * s * s))
    if r0 > 0:
        for n in (1, 5):
            L, h = 2 * math.pi * (r0 + r1) / 2 / n, r1 - r0
            best = max(((1 / max(L / k, k * h)), k) for k in range(1, 40))
            s, k = best
            print("RADIAL ring unrolled%s density x%4.2f | utilisation %3.0f%% | %d rows (%d extra seams)"
                  % (" /%d" % n if n > 1 else "   ", s / base, 100 * L * h * s * s, k, k - 1))

# audit object: a 20-sided coin, poked caps
bm = bmesh.new()
bmesh.ops.create_cone(bm, cap_ends=True, segments=20, radius1=0.5, radius2=0.5, depth=0.1)
bmesh.ops.poke(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
me = bpy.data.meshes.new("Coin"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Coin", me)
bpy.context.scene.collection.objects.link(o)
