# Practice 127: CONVEX DECOMPOSITION for collision (follows 126: one hull can't see concavity).
# Shapes: L-bracket, U-channel, a ring (torus r 0.5 / 0.1, 16x8). Split into k pieces (by hand: along the shape's
# natural parts; the ring by equal angle sectors), hull each piece. Measured: total hull volume / mesh volume, hull tris.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Ring": 300}

def boxes(spec):
    bm = bmesh.new(); parts = []
    for cx, cz, sx, sz in spec:
        r = bmesh.ops.create_cube(bm, size=1.0); bmesh.ops.scale(bm, vec=(sx, 0.3, sz), verts=r["verts"])
        bmesh.ops.translate(bm, vec=(cx, 0, cz), verts=r["verts"]); parts.append([v.co.copy() for v in r["verts"]])
    return bm, parts

def ring():
    bm = bmesh.new(); N, n, R, r = 16, 8, 0.5, 0.1
    vs = [[bm.verts.new(((R + r*math.cos(2*math.pi*j/n))*math.cos(2*math.pi*i/N), (R + r*math.cos(2*math.pi*j/n))*math.sin(2*math.pi*i/N), r*math.sin(2*math.pi*j/n))) for j in range(n)] for i in range(N)]
    for i in range(N):
        for j in range(n): bm.faces.new((vs[i][j], vs[(i+1) % N][j], vs[(i+1) % N][(j+1) % n], vs[i][(j+1) % n]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm, vs

def hull(pts):
    hb = bmesh.new()
    for q in pts: hb.verts.new(q)
    bmesh.ops.convex_hull(hb, input=hb.verts[:]); bmesh.ops.delete(hb, geom=[v for v in hb.verts if not v.link_faces], context='VERTS')
    v = hb.calc_volume(); t = sum(len(f.verts) - 2 for f in hb.faces); hb.free(); return v, t

def report(name, vol, groups):
    V = T = 0
    for g in groups:
        v, t = hull(g); V += v; T += t
    print("CVX %-8s %d piece(s): hull volume x%.2f of mesh, %3d hull tris" % (name, len(groups), V / vol, T))

for name, spec in (("L", ((0.0, 0.0, 0.8, 0.1), (-0.35, 0.35, 0.1, 0.6))),
                   ("U", ((0.0, 0.0, 0.8, 0.1), (-0.35, 0.35, 0.1, 0.6), (0.35, 0.35, 0.1, 0.6)))):
    bm, parts = boxes(spec)
    # true volume = sum of boxes minus overlaps (overlap boxes 0.1 x 0.3 x 0.05 at each joint... compute by sampling)
    vol = 0.0; S = 40
    lo = Vector((-0.45, -0.15, -0.05)); hi = Vector((0.45, 0.15, 0.65))
    import itertools
    inside = 0
    for i, j, k in itertools.product(range(S), range(S), range(S)):
        p = lo + Vector(((i + .5) / S * (hi - lo).x, (j + .5) / S * (hi - lo).y, (k + .5) / S * (hi - lo).z))
        if any(abs(p.x - cx) <= sx / 2 and abs(p.y) <= 0.15 and abs(p.z - cz) <= sz / 2 for cx, cz, sx, sz in spec): inside += 1
    vol = inside / S**3 * (hi - lo).x * (hi - lo).y * (hi - lo).z
    allp = [q for g in parts for q in g]
    report(name, vol, [allp]); report(name, vol, parts)
    bm.free()

bm, vs = ring(); vol = bm.calc_volume()
for k in (1, 2, 4, 8, 16):
    N = len(vs); groups = []
    for s in range(k):
        a, b = s * N // k, (s + 1) * N // k
        groups.append([v.co.copy() for i in range(a, b + 1) for v in vs[i % N]])
    report("ring", vol, groups)
me = bpy.data.meshes.new("Ring"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Ring", me); bpy.context.scene.collection.objects.link(o)
