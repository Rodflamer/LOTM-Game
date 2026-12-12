# Practice 81: A HOLE IN A CURVED SURFACE (38a did a hole in a FLAT block). A 12-sided hole through a pipe wall
# (R 0.5, patch = 2 of 16 segments around x 0.4 tall). On a curved surface every triangle is a chord, so long thin
# fan triangles from a boolean bend the shading. Two topologies on the same boundary + same hole verts:
#   boolean-like: outer patch loop + hole loop filled by triangulation (what a boolean + triangulate leaves)
#   quad ring   : 12 quads from a 12-point square border straight to the 12 hole verts
#   quad ring + 1 loop: an extra concentric ring halfway (24 quads)
# Measured on the smooth-shaded mesh: interpolated normal vs the true cylinder normal (mean / worst over samples),
# share of area off by > 2 deg, worst tri angle, tris.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Pipe_hole_quadring": 60}
R, A, H, HR, N = 0.5, math.pi / 8, 0.4, 0.1, 12      # radius, half-angle of patch, height, hole radius (arc units), hole verts

def to_cyl(s, z):       # s = arc length along the circumference from the patch centre
    th = s / R
    return Vector((R * math.cos(th), R * math.sin(th), z))

W = A * R               # half width in arc units
def square_pts(n):      # n points around the square border, starting at angle 0, CCW, matched by angle to the hole
    pts = []
    for k in range(n):
        a = 2 * math.pi * k / n
        dx, dz = math.cos(a), math.sin(a)
        t = min(W / abs(dx) if abs(dx) > 1e-9 else 1e9, (H / 2) / abs(dz) if abs(dz) > 1e-9 else 1e9)
        pts.append((dx * t, dz * t))
    return pts

def hole_pts(r):
    return [(r * math.cos(2 * math.pi * k / N), r * math.sin(2 * math.pi * k / N)) for k in range(N)]

def make(kind):
    bm = bmesh.new()
    if kind == "boolean":
        corners = [(W, -H / 2), (W, H / 2), (-W, H / 2), (-W, -H / 2)]
        # boolean keeps the original patch verts (corners + the segment line at s = 0) and adds the hole loop
        outer = [(W, -H / 2), (W, H / 2), (0, H / 2), (-W, H / 2), (-W, -H / 2), (0, -H / 2)]
        ov = [bm.verts.new((x, z, 0)) for x, z in outer]
        hv = [bm.verts.new((x, z, 0)) for x, z in hole_pts(HR)]
        es = [bm.edges.new((ov[i], ov[(i + 1) % len(ov)])) for i in range(len(ov))]
        es += [bm.edges.new((hv[i], hv[(i + 1) % N])) for i in range(N)]
        bmesh.ops.triangle_fill(bm, use_beauty=True, use_dissolve=False, edges=es)
        # triangle_fill fills the hole too: delete faces whose centre is inside the hole
        for f in [f for f in bm.faces if Vector((f.calc_center_median().x, f.calc_center_median().y)).length < HR * 0.99]:
            bm.faces.remove(f)
    else:
        rings = [square_pts(N)]
        if kind == "quadring2":
            rings.append([((a + b) / 2, (c + d) / 2) for (a, c), (b, d) in zip(square_pts(N), hole_pts(HR))])
        rings.append(hole_pts(HR))
        vr = [[bm.verts.new((x, z, 0)) for x, z in ring] for ring in rings]
        for r in range(len(vr) - 1):
            for k in range(N):
                bm.faces.new((vr[r][k], vr[r][(k + 1) % N], vr[r + 1][(k + 1) % N], vr[r + 1][k]))
    for v in bm.verts:              # wrap the flat (s, z) layout onto the cylinder
        v.co = to_cyl(v.co.x, v.co.y)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:              # outward = +radial
        if f.normal.dot(Vector((f.calc_center_median().x, f.calc_center_median().y, 0))) < 0:
            f.normal_flip()
    bm.normal_update()
    return bm

def measure(bm):
    tb = bm.copy()
    bmesh.ops.triangulate(tb, faces=tb.faces[:])
    tb.normal_update()
    errs, area_bad, area = [], 0.0, 0.0
    worst_ang = 180.0
    K = 6
    for f in tb.faces:
        vs = f.verts
        c = [v.co for v in vs]
        angs = [math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k], 0)) for k in range(3)]
        worst_ang = min(worst_ang, min(angs))
        cnt = bad = 0
        for i in range(K + 1):
            for j in range(K + 1 - i):
                a, b = i / K, j / K
                p = c[0] * a + c[1] * b + c[2] * (1 - a - b)
                n = (vs[0].normal * a + vs[1].normal * b + vs[2].normal * (1 - a - b)).normalized()
                true = Vector((p.x, p.y, 0)).normalized()
                e = math.degrees(n.angle(true, 0))
                errs.append(e); cnt += 1; bad += e > 2
        ar = f.calc_area(); area += ar; area_bad += ar * bad / cnt
    tris = len(tb.faces)
    tb.free()
    return tris, sum(errs) / len(errs), max(errs), 100 * area_bad / area, worst_ang

keep = None
for kind in ("boolean", "quadring", "quadring2"):
    bm = make(kind)
    t, mean, worst, bad, wa = measure(bm)
    print("HOLE %-9s | tris %3d | normal error mean %4.2f deg, worst %5.2f | area off > 2 deg %5.1f%% | worst tri angle %5.1f"
          % (kind, t, mean, worst, bad, wa))
    if kind == "quadring":
        keep = bm
    else:
        bm.free()

bmesh.ops.triangulate(keep, faces=keep.faces[:])
me = bpy.data.meshes.new("Pipe_hole_quadring"); keep.to_mesh(me); keep.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Pipe_hole_quadring", me)
bpy.context.scene.collection.objects.link(o)
