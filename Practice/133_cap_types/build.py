# Practice 133: CLOSING A ROUND END WITHOUT A POLE (132a: 10 of 13 audit failures were triangle-fan caps).
# Caps for an n-sided ring: fan (centre vert), single n-gon, quad strip (pair vert i with n-1-i), inset ring + strip.
# Measure tris, max vertex valence, worst inner angle, worst quad aspect.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Can_strip16": 80}

def ring(n, r=1.0):
    return [Vector((r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n), 0)) for i in range(n)]

def strip_faces(idx):  # quad strip over an even loop of vertex indices
    n = len(idx); return [(idx[i], idx[i + 1], idx[n - 2 - i], idx[n - 1 - i]) for i in range(n // 2 - 1)]

def build(n, kind):
    bm = bmesh.new(); vs = [bm.verts.new(p) for p in ring(n)]
    if kind == "fan":
        c = bm.verts.new((0, 0, 0)); [bm.faces.new((vs[i], vs[(i + 1) % n], c)) for i in range(n)]
    elif kind == "ngon":
        bm.faces.new(vs)
    elif kind == "strip":
        for f in strip_faces(list(range(n))): bm.faces.new([vs[i] for i in f])
    elif kind == "inset+strip":
        inner = [bm.verts.new(p) for p in ring(n, 0.6)]
        for i in range(n): bm.faces.new((vs[i], vs[(i + 1) % n], inner[(i + 1) % n], inner[i]))
        for f in strip_faces(list(range(n))): bm.faces.new([inner[i] for i in f])
    return bm

def stats(bm):
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    val = max(len(v.link_edges) for v in bm.verts)
    ang = min(min(l.calc_angle() for l in f.loops) for f in bm.faces)
    asp = 1.0
    for f in bm.faces:
        if len(f.verts) == 4:
            e = [x.calc_length() for x in f.edges]; asp = max(asp, max(e) / min(e))
    return tris, val, math.degrees(ang), asp

print("CAP  n  kind         | tris | max valence | worst angle | worst quad aspect")
for n in (8, 12, 16, 24):
    for kind in ("fan", "ngon", "strip", "inset+strip"):
        bm = build(n, kind); t, v, a, s = stats(bm); bm.free()
        print("CAP  %2d %-12s | %4d | %2d | %5.1f | %5.1f" % (n, kind, t, v, a, s))

# audit object: a 16-sided can (side quads) closed with quad-strip caps top and bottom
n, h = 16, 1.2
bm = bmesh.new()
bot = [bm.verts.new(p + Vector((0, 0, -h / 2))) for p in ring(n, 0.5)]
top = [bm.verts.new(p + Vector((0, 0, h / 2))) for p in ring(n, 0.5)]
for i in range(n): bm.faces.new((bot[i], bot[(i + 1) % n], top[(i + 1) % n], top[i]))
for f in strip_faces(list(range(n))):
    bm.faces.new([top[i] for i in f]); bm.faces.new([bot[i] for i in reversed(f)])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Can_strip16"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Can_strip16", me); bpy.context.scene.collection.objects.link(o)
