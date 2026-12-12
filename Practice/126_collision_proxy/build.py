# Practice 126: COLLISION / OVERLAP PROXIES. How fat is each stand-in for a mesh? (Roblox CollisionFidelity Box vs
# Hull, and the A117 lesson: an avatar forearm's BOX was as deep as the chest.)
# Test meshes: a forearm (tapered, slightly bent tube), a tilted forearm (rotated 35 deg inside its box), an L-bracket.
# Proxies: world box (AABB), oriented box (OBB via PCA), capsule (PCA axis, radius = max distance), convex hull.
# Measured: proxy volume / mesh volume, and the worst gap = how far the proxy reaches beyond the mesh (sampled).
import bpy, bmesh, math, random
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

random.seed(1)
BUDGET = {"Forearm": 200}

def forearm(tilt=0.0):
    bm = bmesh.new(); rings = []
    for i in range(9):
        t = i / 8; r = 0.11 - 0.04 * t; z = t * 0.9; x = 0.06 * math.sin(math.pi * t)
        rings.append([bm.verts.new((x + r * math.cos(2*math.pi*j/10), 0.8 * r * math.sin(2*math.pi*j/10), z)) for j in range(10)])
    for a, b in zip(rings, rings[1:]):
        for j in range(10): bm.faces.new((a[j], a[(j+1) % 10], b[(j+1) % 10], b[j]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if tilt: bmesh.ops.rotate(bm, verts=bm.verts, matrix=Matrix.Rotation(math.radians(tilt), 3, 'Y'))
    return bm

def bracket():
    bm = bmesh.new()
    for (cx, cz, sx, sz) in ((0.0, 0.0, 0.8, 0.1), (-0.35, 0.35, 0.1, 0.6)):
        r = bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.scale(bm, vec=(sx, 0.3, sz), verts=r["verts"]); bmesh.ops.translate(bm, vec=(cx, 0, cz), verts=r["verts"])
    return bm

def pca(pts):
    c = sum(pts, Vector()) / len(pts)
    C = Matrix(((0,0,0),(0,0,0),(0,0,0)))
    for p in pts:
        d = p - c
        for i in range(3):
            for j in range(3): C[i][j] += d[i] * d[j]
    v = Vector((1, 0.3, 0.2)).normalized()
    for _ in range(100): v = (C @ v).normalized()                      # principal axis by power iteration
    return c, v

def measure(name, bm):
    vol = bm.calc_volume(); pts = [v.co.copy() for v in bm.verts]; tree = BVHTree.FromBMesh(bm)
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts))); mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    aabb = (mx - mn); aabb_v = aabb.x * aabb.y * aabb.z
    c, ax = pca(pts); u = ax.orthogonal().normalized(); w = ax.cross(u)
    def ext(d): s = [(p - c).dot(d) for p in pts]; return min(s), max(s)
    # OBB: principal axis + best rotation about it (search)
    best = None
    for k in range(90):
        a = math.radians(k * 2); d1 = u * math.cos(a) + w * math.sin(a); d2 = ax.cross(d1)
        e0, e1, e2 = ext(ax), ext(d1), ext(d2); v = (e0[1]-e0[0]) * (e1[1]-e1[0]) * (e2[1]-e2[0])
        if best is None or v < best[0]: best = (v, (e0, e1, e2), (ax, d1, d2))
    obb_v = best[0]
    # capsule along ax
    s0, s1 = ext(ax); rad = max(((p - c) - (p - c).dot(ax) * ax).length for p in pts)
    cap_v = math.pi * rad**2 * max(0.0, (s1 - s0) - 0) + 0.0   # cylinder through the extremes (caps add a bit more)
    cap_v += 4/3 * math.pi * rad**3 * 0                         # flat-ended: report the cylinder hull of the axis span
    hb = bmesh.new()
    for q in pts: hb.verts.new(q)
    bmesh.ops.convex_hull(hb, input=hb.verts[:])
    bmesh.ops.delete(hb, geom=[v for v in hb.verts if not v.link_faces], context='VERTS')
    hull_v = hb.calc_volume(); hull_tris = sum(len(f.verts) - 2 for f in hb.faces); hb.free()
    # worst gap of each proxy: sample points on the proxy surface, distance to mesh (points inside the mesh = 0)
    def gap_box(lo, hi, axes, origin):
        g = 0.0
        for _ in range(3000):
            q = [random.uniform(lo[i], hi[i]) for i in range(3)]; k = random.randrange(3); q[k] = lo[k] if random.random() < 0.5 else hi[k]
            p = origin + axes[0] * q[0] + axes[1] * q[1] + axes[2] * q[2]
            g = max(g, tree.find_nearest(p)[3])
        return g
    g_aabb = gap_box(mn, mx, (Vector((1,0,0)), Vector((0,1,0)), Vector((0,0,1))), Vector())
    e = best[1]; g_obb = gap_box((e[0][0], e[1][0], e[2][0]), (e[0][1], e[1][1], e[2][1]), best[2], c)
    g_cap = 0.0
    for _ in range(3000):
        s = random.uniform(s0, s1); a = random.uniform(0, 2*math.pi); p = c + ax * s + rad * (u * math.cos(a) + w * math.sin(a))
        g_cap = max(g_cap, tree.find_nearest(p)[3])
    print("PRX %-12s mesh vol %.4f | AABB x%.2f gap %.3f | OBB x%.2f gap %.3f | capsule-cyl x%.2f gap %.3f (r %.3f) | hull x%.2f (%d tris)" %
          (name, vol, aabb_v / vol, g_aabb, obb_v / vol, g_obb, cap_v / vol, g_cap, rad, hull_v / vol, hull_tris))

for name, bm in (("forearm", forearm()), ("forearm_tilt", forearm(35)), ("bracket", bracket())):
    measure(name, bm); bm.free()

bm = forearm(); me = bpy.data.meshes.new("Forearm"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Forearm", me); bpy.context.scene.collection.objects.link(o)
