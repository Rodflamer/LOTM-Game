# Practice 51: QUAD OVERSHADING. GPUs shade pixels in 2x2 quads, so every triangle pays for every quad it touches,
# even if it covers one pixel of it. Thin (sliver) and tiny triangles therefore cost far more shading than their
# area. Measured by rasterising each triangulation in pure Python at several on-screen sizes:
#   overshade = (4 x quads touched, summed per triangle) / pixels actually covered   (1.0 = perfect)
# Cases: a 24-sided disc cap triangulated as a FAN (one vertex to all), a centre POKE, a zig-zag STRIP and BEAUTY;
# plus a 96-sided disc (too dense for its screen size) to tie this to LOD.
import bpy, bmesh, math

BUDGET = {"Coin": 96}

def ring(n, r=1.0):
    return [(r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n)) for i in range(n)]

def tris_fan(p):
    return [(p[0], p[i], p[i + 1]) for i in range(1, len(p) - 1)]

def tris_poke(p):
    return [((0.0, 0.0), p[i], p[(i + 1) % len(p)]) for i in range(len(p))]

def tris_strip(p):
    # zig-zag between the two halves of the ring: i from the front, j from the back
    n = len(p); out = []; i, j = 0, n - 1; turn = 0
    while j - i > 1:
        if turn == 0:
            out.append((p[i], p[i + 1], p[j])); i += 1
        else:
            out.append((p[i], p[j - 1], p[j])); j -= 1
        turn ^= 1
    return out

def tris_beauty(p):
    bm = bmesh.new()
    vs = [bm.verts.new((x, y, 0)) for x, y in p]
    f = bm.faces.new(vs)
    bmesh.ops.triangulate(bm, faces=[f], ngon_method="BEAUTY")
    out = [tuple((v.co.x, v.co.y) for v in fc.verts) for fc in bm.faces]
    bm.free()
    return out

def min_ang(t):
    m = 180
    for k in range(3):
        a, b, c = t[k - 1], t[k], t[(k + 1) % 3]
        u = (a[0] - b[0], a[1] - b[1]); v = (c[0] - b[0], c[1] - b[1])
        d = math.hypot(*u) * math.hypot(*v)
        m = min(m, math.degrees(math.acos(max(-1, min(1, (u[0] * v[0] + u[1] * v[1]) / d)))))
    return m

def raster(tris, px):
    # disc of radius 1 drawn at px pixels across, sample at pixel centres; edge function, top-left-ish (>=0 inclusive
    # on one side) so shared edges are not double counted in "covered"
    s = px / 2.0
    covered, quads = set(), 0
    for t in tris:
        P = [((x + 1) * s, (y + 1) * s) for x, y in t]
        area = (P[1][0] - P[0][0]) * (P[2][1] - P[0][1]) - (P[2][0] - P[0][0]) * (P[1][1] - P[0][1])
        if area < 0:
            P = [P[0], P[2], P[1]]
        x0, x1 = int(min(p[0] for p in P)), int(max(p[0] for p in P)) + 1
        y0, y1 = int(min(p[1] for p in P)), int(max(p[1] for p in P)) + 1
        q = set()
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                cx, cy = x + 0.5, y + 0.5
                ok = True
                for k in range(3):
                    a, b = P[k], P[(k + 1) % 3]
                    e = (b[0] - a[0]) * (cy - a[1]) - (b[1] - a[1]) * (cx - a[0])
                    if e < 0 or (e == 0 and not (b[1] > a[1] or (b[1] == a[1] and b[0] < a[0]))):
                        ok = False; break
                if ok:
                    covered.add((x, y)); q.add((x >> 1, y >> 1))
        quads += len(q)
    return (4 * quads) / max(1, len(covered)), len(covered)

cases = [("fan 24", tris_fan(ring(24))), ("poke 24", tris_poke(ring(24))), ("strip 24", tris_strip(ring(24))),
         ("beauty 24", tris_beauty(ring(24))), ("strip 96", tris_strip(ring(96))), ("fan 8", tris_fan(ring(8)))]
for name, T in cases:
    row = []
    for px in (400, 100, 30, 10):
        o, c = raster(T, px)
        row.append("%dpx %.2f" % (px, o))
    print("OVERSHADE %-9s tris %3d | worst angle %5.1f | %s" % (name, len(T), min(min_ang(t) for t in T), " | ".join(row)))

# Audit object: a 24-sided coin, both caps strip-triangulated (no 24-valence centre pole, no fan slivers)
bm = bmesh.new()
N, R, H = 24, 0.15, 0.03
bot = [bm.verts.new((x * R, y * R, 0)) for x, y in ring(N)]
top = [bm.verts.new((v.co.x, v.co.y, H)) for v in bot]
for i in range(N):
    bm.faces.new((bot[i], bot[(i + 1) % N], top[(i + 1) % N], top[i]))
for vs, flip in ((top, False), (bot, True)):
    idx = {id(v): v for v in vs}
    i, j, turn = 0, N - 1, 0
    while j - i > 1:
        t = (vs[i], vs[i + 1], vs[j]) if turn == 0 else (vs[i], vs[j - 1], vs[j])
        if turn == 0: i += 1
        else: j -= 1
        turn ^= 1
        bm.faces.new(t[::-1] if flip else t)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Coin"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Coin", me)
mt = bpy.data.materials.new("Gold"); mt.use_nodes = True
mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.8, 0.6, 0.15, 1)
mt.node_tree.nodes["Principled BSDF"].inputs["Metallic"].default_value = 1.0
o.data.materials.append(mt)
bpy.context.scene.collection.objects.link(o)
