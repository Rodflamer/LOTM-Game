# Practice 121: UVs on a SWEPT TUBE (rope, cable, tentacle). Rings are rarely evenly spaced (curves bunch them where the
# path bends or where the parameter is slow). U around the tube 0..1; V along the length by (a) ring INDEX, (b) ARC LENGTH,
# (c) arc length with V scaled so a texel is square (V range = length / circumference).
# Measured per quad: texel aspect (UV-space length/width ratio vs 3D) and density spread along the tube.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Rope_arc": 512}
n, K, R = 8, 33, 0.06

def path(s):                       # non-uniform speed: rings crowd at the ends, spread in the middle
    u = 0.5 - 0.5 * math.cos(math.pi * s)
    return Vector((u * 2.0, 0.3 * math.sin(u * 6.0), 0.0))

P = [path(i / (K - 1)) for i in range(K)]
T = [(P[min(i + 1, K - 1)] - P[max(i - 1, 0)]).normalized() for i in range(K)]
N = [T[0].cross(Vector((0, 0, 1))).normalized()]
for i in range(1, K):
    q = T[i - 1].rotation_difference(T[i]); v = q @ N[-1]; N.append((v - v.dot(T[i]) * T[i]).normalized())
arc = [0.0]
for i in range(1, K): arc.append(arc[-1] + (P[i] - P[i - 1]).length)
L = arc[-1]; C = 2 * math.pi * R

def build(mode):
    bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); rings = []
    for i in range(K):
        b = T[i].cross(N[i])
        rings.append([bm.verts.new(P[i] + R * (math.cos(2*math.pi*j/n) * N[i] + math.sin(2*math.pi*j/n) * b)) for j in range(n)])
    def V(i):
        if mode == "index": return i / (K - 1)
        if mode == "arc": return arc[i] / L
        return arc[i] / C                                  # square texels: 1 V unit per circumference
    asp = []
    for i in range(K - 1):
        for j in range(n):
            f = bm.faces.new((rings[i][j], rings[i][(j+1) % n], rings[i+1][(j+1) % n], rings[i+1][j]))
            uvs = [(j / n, V(i)), ((j + 1) / n, V(i)), ((j + 1) / n, V(i + 1)), (j / n, V(i + 1))]
            for lp, uv in zip(f.loops, uvs): lp[uvl].uv = uv
            w3 = (rings[i][(j+1) % n].co - rings[i][j].co).length; l3 = (rings[i+1][j].co - rings[i][j].co).length
            wu = 1 / n; lu = V(i + 1) - V(i)
            asp.append((lu / l3) / (wu / w3))              # 1 = square texels
    return bm, asp

for mode in ("index", "arc", "square"):
    bm, asp = build(mode)
    print("SUV %-6s | texel aspect min %.2f max %.2f (spread x%.1f) | V range %.2f" % (mode, min(asp), max(asp), max(asp) / min(asp), {"index":1,"arc":1,"square":L/C}[mode]))
    bm.free()
print("SUV path length %.3f circumference %.3f  ring gap min %.3f max %.3f" % (L, C, min(arc[i+1]-arc[i] for i in range(K-1)), max(arc[i+1]-arc[i] for i in range(K-1))))

bm, _ = build("arc")
me = bpy.data.meshes.new("Rope_arc"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Rope_arc", me); bpy.context.scene.collection.objects.link(o)
