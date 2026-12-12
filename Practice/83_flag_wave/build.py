# Practice 83: HOW MANY COLUMNS DOES A WAVING FLAG NEED? A flag (2 m long) is animated with a travelling wave
# (amplitude 0.15 m, wavelength 1 m) by moving its vertices (bones / vertex animation / a skinned strip). The mesh
# can only bend at its vertex columns, so between columns it is a straight chord. Measured over 32 phases of the wave:
#   shape error   = worst |mesh - true wave| between columns (% of amplitude)
#   amplitude     = smallest visible wave height over the phases (% of true; < 100% = the wave "breathes"/flickers)
#   shading       = worst angle between the mesh's interpolated normal and the true wave normal
import bpy, bmesh, math

BUDGET = {"Flag": 64}
LEN, A, LAM, H = 2.0, 0.15, 1.0, 1.2

def wave(x, ph):
    return A * math.sin(2 * math.pi * (x / LAM) - ph)

def slope(x, ph):
    return A * 2 * math.pi / LAM * math.cos(2 * math.pi * (x / LAM) - ph)

print("FLAG cols per wavelength | tris (2 m x 1 row) | shape error | min visible amplitude | worst shading error")
for k in (2, 3, 4, 6, 8, 12, 16):
    n = int(LEN / LAM * k)
    xs = [LEN * i / n for i in range(n + 1)]
    worst_shape, min_amp, worst_shade = 0.0, 1e9, 0.0
    for p in range(32):
        ph = 2 * math.pi * p / 32
        ys = [wave(x, ph) for x in xs]
        # vertex normals = average of the two neighbouring segment normals (smooth shading)
        segs = [math.atan2(ys[i + 1] - ys[i], xs[i + 1] - xs[i]) for i in range(n)]
        vang = [segs[0]] + [(segs[i - 1] + segs[i]) / 2 for i in range(1, n)] + [segs[-1]]
        amp = (max(ys) - min(ys)) / 2
        min_amp = min(min_amp, amp)
        for i in range(n):
            for s in range(1, 16):
                t = s / 16
                x = xs[i] + (xs[i + 1] - xs[i]) * t
                y = ys[i] + (ys[i + 1] - ys[i]) * t
                worst_shape = max(worst_shape, abs(y - wave(x, ph)))
                a = vang[i] * (1 - t) + vang[i + 1] * t
                worst_shade = max(worst_shade, abs(math.degrees(a - math.atan(slope(x, ph)))))
    print("FLAG %2d | %3d | %5.1f%% | %5.1f%% | %5.1f deg" % (k, 2 * n, 100 * worst_shape / A, 100 * min_amp / A, worst_shade))

# audit object: the flag at 8 columns per wavelength, 2 rows (the wave travels along the length only)
k, rows = 8, 2
n = int(LEN / LAM * k)
bm = bmesh.new()
uvl = bm.loops.layers.uv.new("UVMap")
vs = [[bm.verts.new((LEN * i / n, 0, H * j / rows)) for i in range(n + 1)] for j in range(rows + 1)]
for j in range(rows):
    for i in range(n):
        f = bm.faces.new((vs[j][i], vs[j][i + 1], vs[j + 1][i + 1], vs[j + 1][i]))
        for l, (a, b) in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))):
            l[uvl].uv = (a / n, b / rows)
me = bpy.data.meshes.new("Flag"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Flag", me)
bpy.context.scene.collection.objects.link(o)
