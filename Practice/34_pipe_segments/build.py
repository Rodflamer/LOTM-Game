# Practice 34: how many sides does a round part need? SEGMENT COUNT FROM SCREEN ERROR.
# A cylinder with n sides misses the true circle by the sagitta s = r(1 - cos(pi/n)) (mid-face), measured here on the
# real mesh (dense sample of the true circle vs nearest mesh point). Converted to pixels: Roblox default camera
# FOV 70 deg vertical at 1080p -> px per stud at distance d = 1080 / (2 d tan 35deg). Studs = metres / 0.28.
# Silhouette facets show at about >= 1 px of error. Builds a pipe kit (thin pipe, barrel, tower) with the
# chosen counts and prints the rule. Kept: three cylinders at their chosen counts.
import bpy, bmesh, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree

PXPS = lambda d: 1080 / (2 * d * math.tan(math.radians(35)))   # px per stud at d studs
def sag_mesh(r, n):
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=False, segments=n, radius1=r, radius2=r, depth=1.0)
    t = BVHTree.FromBMesh(bm); bm.free(); worst = 0
    for i in range(720):
        a = 2 * math.pi * i / 720
        worst = max(worst, t.find_nearest(Vector((r * math.cos(a), r * math.sin(a), 0)))[3])
    return worst

print("SEG check: r=1 m, 8 sides: formula %.4f m, measured %.4f m" % (1 - math.cos(math.pi / 8), sag_mesh(1, 8)))
parts = (("pipe r 0.05 m (0.18 st)", 0.05), ("barrel r 0.3 m (1.07 st)", 0.3), ("tower r 2 m (7.1 st)", 2.0))
chosen = {}
for name, r in parts:
    rs = r / 0.28
    row = []
    for n in (6, 8, 12, 16, 24, 32, 48):
        s_st = sag_mesh(r, n) / 0.28
        row.append("%d:%s" % (n, "/".join("%.1f" % (s_st * PXPS(d)) for d in (5, 15, 40))))
    # smallest n with < 1 px at 15 studs (a typical third-person distance) and < 2 px at 5 studs
    n_ok = next(n for n in range(4, 129, 2) if (rs * (1 - math.cos(math.pi / n))) * PXPS(15) < 1 and (rs * (1 - math.cos(math.pi / n))) * PXPS(5) < 2)
    chosen[name] = (r, n_ok)
    print("SEG %-24s px error at 5/15/40 studs -> %s | chosen n = %d" % (name, "  ".join(row), n_ok))
# rule of thumb: n ~ pi * sqrt(r_studs * pxps(d) / (2 * px_allowed))
for name, (r, n) in chosen.items():
    est = math.pi * math.sqrt((r / 0.28) * PXPS(15) / 2)
    print("SEG rule n = pi*sqrt(r_st * px_per_stud / 2) at 15 studs, 1 px: %-24s -> %.0f (chosen %d)" % (name, est, n))

BUDGET = {}
x = 0
for name, (r, n) in chosen.items():
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=n, radius1=r, radius2=r, depth=max(0.6, 2 * r))
    bmesh.ops.translate(bm, vec=(x, 0, max(0.3, r)), verts=bm.verts); x += 2 * r + 0.5
    oname = name.split()[0].capitalize()
    me = bpy.data.meshes.new(oname); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(oname, me); bpy.context.scene.collection.objects.link(o)
    for p in me.polygons: p.use_smooth = len(p.vertices) == 4
    BUDGET[oname] = 4 * n
