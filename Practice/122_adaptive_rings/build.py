# Practice 122: WHERE TO PUT THE RINGS on a sweep (pipe with straight runs and tight elbows, cable, tail).
# Path: straight 1.0, 90-deg bend r 0.15, straight 0.8, 180-deg bend r 0.3, straight 0.6. Tube r 0.05, 8 sides.
# Placement: (a) uniform in arc length, (b) adaptive: a ring every time the tangent turns by A degrees, plus the two
# ends of every straight. Measured: rings needed so the worst centreline deviation (chord sag) <= tol, tris.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Pipe_adaptive": 600}
SEG = [("line", 1.0), ("arc", 0.15, 90), ("line", 0.8), ("arc", 0.3, 180), ("line", 0.6)]

def dense(step=0.0005):                     # (point, tangent-angle) samples along the path, in the XY plane
    pts, ang = [Vector((0, 0, 0))], [0.0]
    p, a = Vector((0, 0, 0)), 0.0
    for s in SEG:
        if s[0] == "line":
            m = int(s[1] / step)
            for _ in range(m):
                p = p + step * Vector((math.cos(a), math.sin(a), 0)); pts.append(p.copy()); ang.append(a)
        else:
            r, deg = s[1], math.radians(s[2]); m = int(r * deg / step); da = deg / m
            for _ in range(m):
                p = p + r * da * Vector((math.cos(a + da / 2), math.sin(a + da / 2), 0)); a += da; pts.append(p.copy()); ang.append(a)
    return pts, ang

PTS, ANG = dense()
ARC = [0.0]
for i in range(1, len(PTS)): ARC.append(ARC[-1] + (PTS[i] - PTS[i - 1]).length)

def sag(idx):                                # worst distance of the dense path from the polyline through idx
    w = 0.0
    for a, b in zip(idx, idx[1:]):
        A, B = PTS[a], PTS[b]; d = (B - A)
        for k in range(a, b, 4):
            t = max(0, min(1, (PTS[k] - A).dot(d) / d.length_squared)); w = max(w, (PTS[k] - (A + t * d)).length)
    return w

def uniform(m):
    L = ARC[-1]; idx = []; j = 0
    for i in range(m + 1):
        s = L * i / m
        while j < len(ARC) - 1 and ARC[j] < s: j += 1
        idx.append(j)
    return idx

def adaptive(Adeg):
    idx = [0]; last = ANG[0]
    for i in range(1, len(PTS)):
        straight_edge = (abs(ANG[i] - ANG[i - 1]) < 1e-9) != (i + 1 < len(PTS) and abs(ANG[i + 1] - ANG[i]) < 1e-9)
        if abs(ANG[i] - last) >= math.radians(Adeg) - 1e-9 or straight_edge:
            idx.append(i); last = ANG[i]
    if idx[-1] != len(PTS) - 1: idx.append(len(PTS) - 1)
    return sorted(set(idx))

for tol in (0.01, 0.004, 0.002):
    m = 2
    while sag(uniform(m)) > tol: m += 1
    A = 45.0
    while sag(adaptive(A)) > tol: A -= 0.5
    ai = adaptive(A)
    print("RNG tol %.3f | uniform: %3d rings (%4d tris) | adaptive every %.1f deg: %3d rings (%4d tris) sag %.4f" %
          (tol, m + 1, m * 8 * 2, A, len(ai), (len(ai) - 1) * 16, sag(ai)))

ai = adaptive(15.0)
bm = bmesh.new(); rings = []
for i in ai:
    t = Vector((math.cos(ANG[i]), math.sin(ANG[i]), 0)); nrm = Vector((0, 0, 1)); b = t.cross(nrm)
    rings.append([bm.verts.new(PTS[i] + 0.05 * (math.cos(2 * math.pi * j / 8) * nrm + math.sin(2 * math.pi * j / 8) * b)) for j in range(8)])
for a, c in zip(rings, rings[1:]):
    for j in range(8): bm.faces.new((a[j], a[(j + 1) % 8], c[(j + 1) % 8], c[j]))
for ring, i in ((rings[0], ai[0]), (rings[-1], ai[-1])):
    cv = bm.verts.new(PTS[i])
    for j in range(8): bm.faces.new((ring[j], ring[(j + 1) % 8], cv))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
print("RNG audit object: adaptive 15 deg, %d rings, sag %.4f" % (len(ai), sag(ai)))
me = bpy.data.meshes.new("Pipe_adaptive"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Pipe_adaptive", me); bpy.context.scene.collection.objects.link(o)
