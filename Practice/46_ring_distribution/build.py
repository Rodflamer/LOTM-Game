# Practice 46: WHERE TO SPEND RINGS along a bent pipe. Path: 1 m straight, a 90 deg bend of radius 0.3 m, 1 m straight;
# tube radius 0.06 m, 12 sides. For the same ring budget, rings are placed (a) evenly by arc length, (b) only where the
# path curves (one ring at each straight end, the rest through the bend), (c) half-way. Measured: max deviation of the
# mesh surface from the true pipe (sampled densely on the true surface, nearest point on the mesh) in m and in screen
# px at 10 studs (px/stud ~ 780/dist), and tris.
import bpy, bmesh, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree

BUDGET = {"Pipe": 400}
LS, RB, RT, SIDES = 1.0, 0.3, 0.06, 12
LB = RB * math.pi / 2
TOTAL = 2 * LS + LB

def frame(s):
    # centre, tangent, normal at arc length s. Straight along +Y, bend round towards +X, straight along +X.
    if s <= LS:
        return Vector((0, s, 0)), Vector((0, 1, 0)), Vector((1, 0, 0))
    if s <= LS + LB:
        a = (s - LS) / RB
        c = Vector((RB - RB * math.cos(a), LS + RB * math.sin(a), 0))
        t = Vector((math.sin(a), math.cos(a), 0)); n = Vector((math.cos(a), -math.sin(a), 0))
        return c, t, n
    d = s - LS - LB
    return Vector((RB + d, LS + RB, 0)), Vector((1, 0, 0)), Vector((0, -1, 0))

def build(stations):
    bm = bmesh.new()
    rings = []
    for s in stations:
        c, t, n = frame(s); b = t.cross(n)
        rings.append([bm.verts.new(c + (n * math.cos(2 * math.pi * j / SIDES) + b * math.sin(2 * math.pi * j / SIDES)) * RT) for j in range(SIDES)])
    for i in range(len(rings) - 1):
        for j in range(SIDES):
            bm.faces.new((rings[i][j], rings[i][(j + 1) % SIDES], rings[i + 1][(j + 1) % SIDES], rings[i + 1][j]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    bmesh.ops.poke(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def error(bm):
    t = BVHTree.FromBMesh(bm)
    worst = 0.0
    k = 0
    s = 0.0
    while s <= TOTAL:
        c, tg, n = frame(s); b = tg.cross(n)
        for j in range(48):
            a = 2 * math.pi * (j + 0.5) / 48
            p = c + (n * math.cos(a) + b * math.sin(a)) * RT
            worst = max(worst, t.find_nearest(p)[3])
        s += TOTAL / 400
    return worst

def stations(kind, n):
    if kind == "even":
        return [TOTAL * i / (n - 1) for i in range(n)]
    nb = {"bend_only": n - 2, "half": n // 2 + 1}[kind]
    rest = n - nb
    bend = [LS + LB * i / (nb - 1) for i in range(nb)]
    if kind == "bend_only":
        return [0.0] + bend + [TOTAL]
    # half: spread the rest evenly over the two straights (they need none for shape, but test it)
    a = rest // 2; b = rest - a
    s1 = [LS * i / a for i in range(a)]
    s2 = [LS + LB + LS * (i + 1) / b for i in range(b)]
    return s1 + bend + s2

for n in (8, 12, 16):
    for kind in ("even", "half", "bend_only"):
        bm = build(stations(kind, n))
        e = error(bm)
        tris = sum(len(f.verts) - 2 for f in bm.faces)
        print("RINGS n=%2d %-9s tris %3d | max surface error %.4f m = %.1f px at 10 studs" % (n, kind, tris, e, e / 0.28 * 78))
        if n == 12 and kind == "bend_only":
            me = bpy.data.meshes.new("Pipe"); bm.to_mesh(me)
            o = bpy.data.objects.new("Pipe", me); bpy.context.scene.collection.objects.link(o)
        bm.free()
