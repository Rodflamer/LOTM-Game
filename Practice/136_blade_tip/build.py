# Practice 136: THE BLADE'S ONE POLE (132a: 106 Blade_lenticular4 poles6 = 1). It is the tip: an 8-point ring fanned to
# one vertex. Alternative: collapse the ring onto a short tip LINE (top and bottom points with the same x meet), so
# the tip is a ridge of 5 verts with valence <= 4. Compare tris, valence, and how far the tip line widens the point.
import bpy, bmesh, math

BUDGET = {"Blade_tipline": 60}
L, W2, T2, n = 0.8, 0.03, 0.0045, 4
R = (W2 ** 2 + T2 ** 2) / (2 * T2)

def xs(): return [-W2 + 2 * W2 * k / n for k in range(n + 1)]
def yt(x): return math.sqrt(R * R - x * x) - (R - T2)

def blade(tip, tipw=0.15):
    bm = bmesh.new()
    def ring(scale, z):
        top = [bm.verts.new((x * scale, yt(x) * scale, z)) for x in xs()]
        bot = [bm.verts.new((x * scale, -yt(x) * scale, z)) for x in xs()[1:-1]]
        return top, bot
    t0, b0 = ring(1.0, 0.0); t1, b1 = ring(0.8, L)
    def loop(t, b): return t + b[::-1]          # closed ring: top left->right, bottom right->left
    r0, r1 = loop(t0, b0), loop(t1, b1); m = len(r0)
    for i in range(m): bm.faces.new((r0[i], r0[(i + 1) % m], r1[(i + 1) % m], r1[i]))
    bm.faces.new(r0[::-1])   # base: one planar n-gon (6 tris), not under test here
    if tip == "fan":
        p = bm.verts.new((0, 0, L + 0.12))
        for i in range(m): bm.faces.new((r1[i], r1[(i + 1) % m], p))
    else:
        T = [bm.verts.new((x * 0.8 * tipw, 0, L + 0.12)) for x in xs()]
        top1, bot1 = t1, [t1[0]] + b1 + [t1[-1]]
        for k in range(n):
            bm.faces.new((top1[k], top1[k + 1], T[k + 1], T[k]))
            bm.faces.new((bot1[k + 1], bot1[k], T[k], T[k + 1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def stats(bm):
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    val = max(len(v.link_edges) for v in bm.verts)
    ang = min(min(l.calc_angle() for l in f.loops) for f in bm.faces)
    nm = sum(not e.is_manifold for e in bm.edges)
    return tris, val, math.degrees(ang), nm

print("TIP kind       | tris | max valence | worst angle | nonmanifold edges | tip width")
for kind, w in (("fan", 0), ("line 0.15", 0.15), ("line 0.05", 0.05)):
    bm = blade("fan" if kind == "fan" else "line", w or 0.15); t, v, a, nm = stats(bm); bm.free()
    print("TIP %-10s | %3d | %d | %5.1f | %d | %.4f" % (kind, t, v, a, nm, 2 * W2 * 0.8 * w))
bm = blade("line", 0.15)
me = bpy.data.meshes.new("Blade_tipline"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Blade_tipline", me); bpy.context.scene.collection.objects.link(o)
