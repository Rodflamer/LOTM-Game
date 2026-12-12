# Practice 69: follow-up to 68. The rounded cap closes the elbow gap ONLY if it is centred on the joint's pivot.
# What if the cap centre is off (modelled by eye, or the Motor6D pivot was moved)? Offsets along the forearm (into the
# forearm = cap sits too low; out = too high) and sideways (toward the outside of the bend). Also the cap radius
# (smaller than the limb = a thinner neck at the joint). Gap = uncovered part of the joint disc (radius r), % of r^2.
import bpy, bmesh, math

BUDGET = {"Forearm_capped": 120}
RES = 0.015

def gap(deg, off_axis=0.0, off_side=0.0, cap_r=1.0):
    th = math.radians(deg)
    c, s = math.cos(-th), math.sin(-th)
    n = int(1.0 / RES)
    g = 0
    for i in range(-n, n + 1):
        for j in range(-n, n + 1):
            x, y = i * RES, j * RES
            if x * x + y * y > 1:
                continue
            if abs(x) <= 1 and 0 <= y <= 3:
                continue                                  # upper arm (flat end at the pivot)
            lx, ly = c * x - s * y, s * x + c * y        # forearm frame, hangs along -y
            if abs(lx) <= 1 and -3 <= ly <= 0:
                continue
            cx, cy = off_side, -off_axis                 # cap centre in the forearm frame
            if (lx - cx) ** 2 + (ly - cy) ** 2 <= cap_r * cap_r:
                continue
            g += 1
    return 100 * g * RES * RES

print("CAP case                         | gap % r^2 at 30 / 60 / 90 / 150 deg  (flat cut, no cap: 25 / 51 / 76 / 130)")
cases = [("centred", {}), ("0.1r into the forearm", {"off_axis": 0.1}), ("0.2r into the forearm", {"off_axis": 0.2}),
         ("0.1r out past the pivot", {"off_axis": -0.1}), ("0.1r sideways, outward", {"off_side": 0.1}),
         ("0.1r sideways, inward", {"off_side": -0.1}), ("cap radius 0.9r", {"cap_r": 0.9}), ("cap radius 1.1r", {"cap_r": 1.1})]
for nm, kw in cases:
    print("CAP %-28s | %s" % (nm, " / ".join("%5.1f" % gap(d, **kw) for d in (30, 60, 90, 150))))

# audit object: forearm with a cap of radius 1.05 r centred on the pivot (a small safety margin)
SIDES, LEN, R = 8, 0.26, 0.04
RC = 1.05 * R
bm = bmesh.new()
prof = [(-LEN, R), (0.0, R)] + [(RC * math.sin(a), RC * math.cos(a)) for a in (math.pi / 6, math.pi / 3)]
rings = [[bm.verts.new((rad * math.cos(2 * math.pi * i / SIDES), rad * math.sin(2 * math.pi * i / SIDES), z)) for i in range(SIDES)] for z, rad in prof]
for r0, r1 in zip(rings, rings[1:]):
    for i in range(SIDES):
        bm.faces.new((r0[i], r0[(i + 1) % SIDES], r1[(i + 1) % SIDES], r1[i]))
tip = bm.verts.new((0, 0, RC))
for i in range(SIDES):
    bm.faces.new((rings[-1][i], rings[-1][(i + 1) % SIDES], tip))
w = bm.faces.new(rings[0][::-1])
bmesh.ops.triangulate(bm, faces=[w], ngon_method="BEAUTY")
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Forearm_capped"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Forearm_capped", me); bpy.context.scene.collection.objects.link(o)
