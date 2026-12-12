# Practice 68: RIGID-PART JOINTS (R15 / mechanical limbs). Each limb is a separate rigid mesh: nothing deforms, so
# when the elbow bends, the two ends must hide the joint themselves. 2D side view of an elbow (upper arm above the
# pivot, forearm below, radius r = 1), bent 0-150 deg. Rasterised; measured:
#   gap       = area of the joint disc (radius r round the pivot) that NEITHER part covers: the notch you see
#               on the outside of the bend, in % of r^2 (whole disc = 314%)
#   poke      = forearm area outside the upper arm's silhouette on the INSIDE of the bend that intersects it
#               (clipping: the two parts pass through each other)
# End shapes: flat cut at the pivot, flat cut with 0.3r overlap past the pivot, rounded (half-disc) end on the
# forearm, and a ball joint (both ends rounded).
import bpy, bmesh, math

BUDGET = {"Forearm_rounded": 120}
RES = 0.02

def inside(shape, px, py, theta):
    # returns (in_upper, in_lower). upper: x in [-1,1], y >= 0 (up to 3). lower: rotated by theta about pivot.
    c, s = math.cos(-theta), math.sin(-theta)
    lx, ly = c * px - s * py, s * px + c * py           # point in forearm frame (forearm hangs along -y)
    up = abs(px) <= 1 and 0 <= py <= 3
    lo = abs(lx) <= 1 and -3 <= ly <= 0
    if shape == "overlap":
        up = abs(px) <= 1 and -0.3 <= py <= 3
        lo = abs(lx) <= 1 and -3 <= ly <= 0.3
    if shape in ("rounded", "ball"):
        lo = lo or (lx * lx + ly * ly <= 1)
    if shape == "ball":
        up = up or (px * px + py * py <= 1)
    return up, lo

def measure(shape, deg):
    th = math.radians(deg)
    pts = []
    n = int(4 / RES)
    covered = []
    for i in range(-n, n + 1):
        for j in range(-n, n + 1):
            x, y = i * RES, j * RES
            if x * x + y * y > 4:
                continue
            u, l = inside(shape, x, y, th)
            covered.append((x, y, u, l))
    # the joint disc (radius r around the pivot) is what a real elbow fills; any uncovered part of it is the notch
    gap = sum(1 for x, y, u, l in covered if x * x + y * y <= 1 and not (u or l)) * RES * RES
    clip = sum(1 for x, y, u, l in covered if u and l) * RES * RES
    return 100 * gap, 100 * clip

print("JOINT  shape        | gap % r^2 at 30 / 60 / 90 / 150 deg | parts overlapping (clip) % r^2 at 30 / 90 / 150")
for shape in ("flat", "overlap", "rounded", "ball"):
    g = [measure(shape, d)[0] for d in (30, 60, 90, 150)]
    c = [measure(shape, d)[1] for d in (30, 90, 150)]
    print("JOINT  %-12s | %5.1f / %5.1f / %5.1f / %5.1f | %5.1f / %5.1f / %5.1f" % (shape, *g, *c))

# audit object: forearm with a rounded (hemisphere) end at the elbow pivot, 8 sides
SIDES, LEN, R = 8, 0.26, 0.04
bm = bmesh.new()
rings = []
for k, (z, rad) in enumerate([(-LEN, R)] + [(R * math.sin(a), R * math.cos(a)) for a in (0.0, math.pi / 6, math.pi / 3)]):
    rings.append([bm.verts.new((rad * math.cos(2 * math.pi * i / SIDES), rad * math.sin(2 * math.pi * i / SIDES), z)) for i in range(SIDES)])
for r0, r1 in zip(rings, rings[1:]):
    for i in range(SIDES):
        bm.faces.new((r0[i], r0[(i + 1) % SIDES], r1[(i + 1) % SIDES], r1[i]))
tip = bm.verts.new((0, 0, R))
for i in range(SIDES):
    bm.faces.new((rings[-1][i], rings[-1][(i + 1) % SIDES], tip))
wrist = bm.faces.new(rings[0][::-1])
bmesh.ops.triangulate(bm, faces=[wrist], ngon_method="BEAUTY")
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Forearm_rounded"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Forearm_rounded", me); bpy.context.scene.collection.objects.link(o)
