# Practice 87: T-JUNCTIONS (a vertex lying on the middle of a neighbour's edge, e.g. a 2-segment wall piece next to a
# 1-segment one). In exact maths the T-vertex sits on the edge; on the GPU the vertex is transformed in float32 and
# the edge is interpolated separately, so the T-vertex lands slightly off the edge -> a hairline crack of background
# pixels ("sparkles") that flickers as the camera moves. Simulated: 20,000 random edges with a T-vertex at a random
# fraction, transformed (rotation + world offset X, camera at distance D) in float32, projected at 1080p / 70 deg FOV.
#   gap = screen distance (px) of the T-vertex from its edge; crack if > 1/16 px (a sub-pixel sample can fall through)
# A matched-vertex join uses the SAME vertex value on both sides, so its gap is exactly 0 at any offset.
import bpy, bmesh, math
import numpy as np

BUDGET = {"WallKit": 80}
rng = np.random.default_rng(7)
PX = 1080 / (2 * math.tan(math.radians(35)))

def run(offset, dist, n=20000):
    a = rng.uniform(-2, 2, (n, 3)); b = a + rng.uniform(-2, 2, (n, 3))
    f = rng.uniform(0.1, 0.9, (n, 1))
    t = a + (b - a) * f                                       # exact T-vertex (float64)
    th = math.radians(30)
    R = np.array([[math.cos(th), 0, math.sin(th)], [0, 1, 0], [-math.sin(th), 0, math.cos(th)]])
    off = np.array([offset, 0.0, 0.0]); cam = np.array([offset, 0.0, -dist])
    def xf(p):   # model -> world -> view, all float32 like the vertex shader
        p32 = p.astype(np.float32)
        w = (p32 @ R.astype(np.float32).T) + off.astype(np.float32)
        return w - cam.astype(np.float32)
    A, B, T = xf(a), xf(b), xf(t)
    def proj(v): return v[:, :2] / v[:, 2:3] * PX
    pa, pb, pt = proj(A.astype(np.float64)), proj(B.astype(np.float64)), proj(T.astype(np.float64))
    d = pb - pa
    L = np.linalg.norm(d, axis=1) + 1e-12
    gap = np.abs(d[:, 0] * (pt[:, 1] - pa[:, 1]) - d[:, 1] * (pt[:, 0] - pa[:, 0])) / L
    return np.median(gap), np.percentile(gap, 99), (gap > 1 / 16).mean() * 100

for offset in (0, 1e3, 1e4, 3e4, 1e5):
    for dist in (10, 50):
        med, p99, crack = run(offset, dist)
        print("TJUNC offset %7.0f studs | cam %2d studs | gap median %.4f px | 99%% %.4f px | cracks %5.2f%%" % (offset, dist, med, p99, crack))
print("TJUNC matched vertices: gap 0 px at every offset (both triangles use the bit-identical vertex)")

# audit object: a modular wall pair joined with MATCHED vertices: the 1-segment piece gets the mid vertex too
bm = bmesh.new()
def grid(x0, cols, rows, w=2.0, h=2.0):
    vs = [[bm.verts.new((x0 + w * i / cols, 0, h * j / rows)) for j in range(rows + 1)] for i in range(cols + 1)]
    return vs
A = grid(0.0, 2, 2)          # left piece 2x2
B = grid(2.0, 1, 2)          # right piece 1 col x 2 rows: its left edge has the same 3 heights -> no T-junction
for G in (A, B):
    for i in range(len(G) - 1):
        for j in range(len(G[0]) - 1):
            bm.faces.new((G[i][j], G[i + 1][j], G[i + 1][j + 1], G[i][j + 1]))
bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-5)
bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.2)
me = bpy.data.meshes.new("WallKit"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("WallKit", me); bpy.context.scene.collection.objects.link(o)
