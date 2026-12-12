# Practice 97: A COIL SPRING (helix tube). Coil radius R 0.3, wire radius r 0.04, pitch 0.15 per turn, 5 turns.
# Questions:
#   1. segments per turn: centreline sag (chord midpoint off the true helix), as px at 20 studs (59a rule: 780/dist)
#   2. which frame to sweep with: Frenet is exact and closed-form on a helix (curvature never 0, unlike 90a's
#      straight runs), but it TWISTS against a rotation-minimising frame by 2*pi*c/sqrt(R^2+c^2) per turn: measured
#   3. quad shape: segment length / wire side length (1 = square quads, best for shading and UVs)
#   4. clearance between neighbouring turns (pitch - 2r) before the wire self-intersects
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Spring": 750}
R, RW, PITCH, TURNS = 0.3, 0.04, 0.15, 5
C = PITCH / (2 * math.pi)

def P(t):
    return Vector((R * math.cos(t), R * math.sin(t), C * t))

def frenet(t):
    T = Vector((-R * math.sin(t), R * math.cos(t), C)).normalized()
    N = Vector((-math.cos(t), -math.sin(t), 0.0))
    return T, N, T.cross(N)

def rmf_twist(n):
    # double-reflection RMF over one turn, started on the Frenet normal; returns angle to the Frenet normal at the end
    ts = [2 * math.pi * k / n for k in range(n + 1)]
    T0, N0, _ = frenet(0)
    r = N0
    for k in range(n):
        x0, x1 = P(ts[k]), P(ts[k + 1])
        t0, t1 = frenet(ts[k])[0], frenet(ts[k + 1])[0]
        v1 = x1 - x0; c1 = v1.dot(v1)
        rL = r - (2 / c1) * v1.dot(r) * v1
        tL = t0 - (2 / c1) * v1.dot(t0) * v1
        v2 = t1 - tL; c2 = v2.dot(v2)
        r = rL - (2 / c2) * v2.dot(rL) * v2 if c2 > 1e-12 else rL
    Tn, Nn, Bn = frenet(ts[-1])
    return math.degrees(math.atan2(r.dot(Bn), r.dot(Nn)))

L_turn = 2 * math.pi * math.sqrt(R * R + C * C)
print("SPRING Frenet vs RMF twist per turn: measured %.1f deg | formula 360*c/sqrt(R^2+c^2) = %.1f deg"
      % (rmf_twist(64), 360 * C / math.sqrt(R * R + C * C)))
print("SPRING clearance between turns: pitch %.3f - wire diameter %.3f = %.3f (gap %.0f%% of the diameter)"
      % (PITCH, 2 * RW, PITCH - 2 * RW, 100 * (PITCH - 2 * RW) / (2 * RW)))
for n in (6, 8, 12, 16, 24):
    sag = (P(math.pi / n) - (P(0) + P(2 * math.pi / n)) / 2).length
    seg = L_turn / n
    row = []
    for sides in (4, 6, 8):
        side = 2 * math.pi * RW / sides
        row.append("%d sides: %4d tris, quad %.1f:1" % (sides, n * TURNS * sides * 2 + 2 * sides, seg / side))
    print("SPRING %2d seg/turn | sag %.4f = %.2f px at 20 studs (%.0f%% of wire r) | %s"
          % (n, sag, sag / 0.28 * 780 / 20, 100 * sag / RW, " | ".join(row)))

# audit object: 12 segments per turn, 6-sided wire, swept with the closed-form Frenet frame, capped ends
n, sides = 12, 6
bm = bmesh.new()
rings = []
for k in range(n * TURNS + 1):
    t = 2 * math.pi * k / n
    T, N, B = frenet(t)
    rings.append([bm.verts.new(P(t) + RW * (math.cos(2 * math.pi * j / sides) * N + math.sin(2 * math.pi * j / sides) * B)) for j in range(sides)])
for k in range(len(rings) - 1):
    for j in range(sides):
        bm.faces.new((rings[k][j], rings[k][(j + 1) % sides], rings[k + 1][(j + 1) % sides], rings[k + 1][j]))
caps = [bm.faces.new(rings[0][::-1]), bm.faces.new(rings[-1])]
bmesh.ops.poke(bm, faces=caps)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Spring"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Spring", me)
bpy.context.scene.collection.objects.link(o)
