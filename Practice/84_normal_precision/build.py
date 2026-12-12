# Practice 84: NORMAL-MAP PRECISION. A tangent-space normal map stores a unit vector as 8-bit RGB (PNG, what Roblox
# takes). Measured:
#   (a) quantisation: worst / mean angular error of 8-bit RGB over many random hemisphere normals, and of a 2-channel
#       store (X,Y 8-bit, Z rebuilt = sqrt(1-x2-y2), the BC5 / "drop blue" scheme)
#   (b) the smallest tilt an 8-bit map can show near flat (the step of one code) -> how shallow a bevel can be painted
#   (c) mip filtering: a bumpy map averaged 2x2 per mip shortens the normal; length < 1 darkens the lighting if the
#       shader does not renormalise. Length per mip for bumps of several strengths.
import bpy, bmesh, math, random
from mathutils import Vector

BUDGET = {"Plate": 60}
random.seed(4)

def q8(c):            # encode -1..1 to 0..255, decode back
    return (round((c * 0.5 + 0.5) * 255) / 255) * 2 - 1

def ang(a, b):
    return math.degrees(a.normalized().angle(b))

errs3, errs2 = [], []
for _ in range(20000):
    z = random.random() ** 0.5            # cosine-ish spread over the hemisphere
    t = random.random() * 2 * math.pi
    r = math.sqrt(1 - z * z)
    n = Vector((r * math.cos(t), r * math.sin(t), z))
    n3 = Vector((q8(n.x), q8(n.y), q8(n.z)))
    x, y = q8(n.x), q8(n.y)
    n2 = Vector((x, y, math.sqrt(max(0.0, 1 - x * x - y * y))))
    errs3.append(ang(n3, n)); errs2.append(ang(n2, n))
for name, e in (("RGB 8-bit", errs3), ("XY 8-bit + rebuilt Z", errs2)):
    e.sort()
    print("NPREC %-22s mean %.3f deg | 99%% %.3f deg | worst %.3f deg" % (name, sum(e) / len(e), e[int(.99 * len(e))], e[-1]))

# (b) smallest tilt: flat is (128,128,255) ~ (0.004, 0.004, 1). One code step in X:
step = 2 / 255
print("NPREC one 8-bit code = %.3f deg of tilt; flat itself decodes %.3f deg off (128 is not exactly 0)" %
      (math.degrees(math.atan(step)), ang(Vector((q8(0), q8(0), q8(1))), Vector((0, 0, 1)))))
for deg in (0.25, 0.5, 1, 2, 5):
    s = math.sin(math.radians(deg))
    codes = s / step
    print("NPREC bevel slope %4.2f deg -> %.1f code steps (%s)" % (deg, codes, "lost/banding" if codes < 2 else "ok"))

# (c) mip shortening
N = 256
for amp in (0.05, 0.2, 0.5, 1.0):
    # height field of random bumps; normals from finite differences
    h = [[0.0] * N for _ in range(N)]
    for _ in range(300):
        cx, cy, rad = random.random() * N, random.random() * N, random.uniform(2, 6)
        for i in range(int(cx - 2 * rad), int(cx + 2 * rad)):
            for j in range(int(cy - 2 * rad), int(cy + 2 * rad)):
                d2 = ((i - cx) ** 2 + (j - cy) ** 2) / rad ** 2
                h[i % N][j % N] += amp * rad * math.exp(-d2)
    nm = [[Vector((h[(i - 1) % N][j] - h[(i + 1) % N][j], h[i][(j - 1) % N] - h[i][(j + 1) % N], 2)).normalized()
           for j in range(N)] for i in range(N)]
    tilt = sum(math.degrees(math.acos(min(1, v.z))) for row in nm for v in row) / N / N
    lens = []
    m = nm
    for lvl in range(1, 6):
        n2 = len(m) // 2
        m = [[(m[2 * i][2 * j] + m[2 * i + 1][2 * j] + m[2 * i][2 * j + 1] + m[2 * i + 1][2 * j + 1]) / 4
              for j in range(n2)] for i in range(n2)]
        L = sum(v.length for row in m for v in row) / n2 / n2
        lens.append("mip%d %.3f" % (lvl, L))
    print("NPREC bumps amp %.2f (mean tilt %4.1f deg) | avg normal length: %s" % (amp, tilt, " ".join(lens)))

# audit object: a bevelled plate (the thing a shallow painted bevel would sit on)
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1.0)
bmesh.ops.scale(bm, vec=(1.0, 1.0, 0.1), verts=bm.verts)
bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.02, segments=1, affect="EDGES", profile=0.5)
me = bpy.data.meshes.new("Plate"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Plate", me)
bpy.context.scene.collection.objects.link(o)
