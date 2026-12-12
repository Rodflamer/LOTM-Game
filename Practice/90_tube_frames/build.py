# Practice 90: SWEEPING A TUBE ALONG A CURVE - which frame? A cable/rope/horn/tail is built by placing a ring at each
# curve sample, oriented by a frame (tangent T, normal N, binormal B). Three ways to get N:
#   frenet     N = direction of curvature (dT/ds). Flips 180 deg at every inflection, undefined on straight bits
#   fixed-up   N = up x T (a fixed world up). Breaks when the curve points straight up or down
#   transport  parallel transport: carry the previous N forward, removing only its component along the new T
#              (rotation-minimising; what Blender's curve "Minimum" twist does)
# Curve: an S-bend in the XY plane, then a climb that passes vertical (a cable going up a wall and over).
# Measured: worst twist jump between neighbouring rings (deg; > ~20 reads as a kink/pinch), total twist, and the
# worst quad (min/max area ratio: a pinched tube has near-zero quads).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Cable": 1600}
SIDES, N = 8, 96

def curve(t):          # t in 0..1
    if t < 0.5:        # S bend in XY
        u = t / 0.5
        return Vector((u * 4, math.sin(u * 2 * math.pi) * 0.8, 0))
    u = (t - 0.5) / 0.5  # quarter circle up to vertical then over the top
    a = u * math.pi
    return Vector((4 + math.sin(a) * 1.5, 0, (1 - math.cos(a)) * 1.5))

P = [curve(i / (N - 1)) for i in range(N)]
T = [((P[min(i + 1, N - 1)] - P[max(i - 1, 0)]).normalized()) for i in range(N)]

def frames(kind):
    out = []
    prevN = None
    for i in range(N):
        t = T[i]
        if kind == "frenet":
            d = T[min(i + 1, N - 1)] - T[max(i - 1, 0)]
            d = d - t * d.dot(t)
            n = d.normalized() if d.length > 1e-6 else (prevN or Vector((0, 0, 1)))
        elif kind == "fixed":
            up = Vector((0, 0, 1))
            n = up.cross(t)
            n = n.normalized() if n.length > 1e-6 else (prevN or Vector((1, 0, 0)))
        else:
            if prevN is None:
                n = Vector((0, 0, 1)).cross(t).normalized()
            else:
                n = prevN - t * prevN.dot(t)
                n = n.normalized()
        out.append((t, n, t.cross(n)))
        prevN = n
    return out

def build(kind, keep=False):
    F = frames(kind)
    bm = bmesh.new()
    rings = []
    for (t, n, b), p in zip(F, P):
        rings.append([bm.verts.new(p + 0.08 * (n * math.cos(2 * math.pi * k / SIDES) + b * math.sin(2 * math.pi * k / SIDES))) for k in range(SIDES)])
    for i in range(N - 1):
        for k in range(SIDES):
            bm.faces.new((rings[i][k], rings[i][(k + 1) % SIDES], rings[i + 1][(k + 1) % SIDES], rings[i + 1][k]))
    for r, flip in ((rings[0], True), (rings[-1], False)):
        f = bm.faces.new(r[::-1] if flip else r)
        bmesh.ops.triangulate(bm, faces=[f])
    jumps, total = [], 0.0
    for i in range(1, N):
        t = F[i][0]
        a = F[i - 1][1] - t * F[i - 1][1].dot(t)
        ang = math.degrees(a.normalized().angle(F[i][1])) if a.length > 1e-6 else 0
        jumps.append(ang); total += ang
    areas = [f.calc_area() for f in bm.faces if len(f.verts) == 4]
    if keep:
        me = bpy.data.meshes.new("Cable"); bm.to_mesh(me)
        for p in me.polygons: p.use_smooth = True
        o = bpy.data.objects.new("Cable", me); bpy.context.scene.collection.objects.link(o)
    bm.free()
    return max(jumps), total, min(areas) / max(areas), sum(j > 20 for j in jumps)

for kind in ("frenet", "fixed", "transport"):
    mj, tot, ar, kinks = build(kind, keep=(kind == "transport"))
    print("TUBEFRAME %-9s worst twist jump %6.1f deg | total twist %6.1f deg | kinks (>20 deg) %2d | worst quad area ratio %.3f" % (kind, mj, tot, kinks, ar))
