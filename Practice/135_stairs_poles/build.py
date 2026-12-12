# Practice 135: THE STAIRCASE'S 18 POLES (132a). 104a's best side (one pentagon per column, riser corner included)
# was shipped triangulated by BEAUTY, which picks diagonals that meet at shared corners. Choose the diagonal by hand:
# pentagon A(x0,0) B(x1,0) C(x1,top) D(x0,top) E(x0,iRS) -> triangle E-A-B + quad B-C-D-E (diagonal B-E).
import bpy, bmesh, math

N, TD, RS, W = 10, 0.3, 0.18, 1.0
BUDGET = {"Stairs_split_BE": 130}

def build(split):
    bm = bmesh.new()
    pts = [(0.0, 0.0)]
    for i in range(N):
        pts.append((i * TD, (i + 1) * RS)); pts.append(((i + 1) * TD, (i + 1) * RS))
    for i in range(N, 0, -1):
        pts.append((i * TD, 0.0))
    idx = {p: k for k, p in enumerate(pts)}
    F = [bm.verts.new((x, 0, z)) for x, z in pts]
    B = [bm.verts.new((x, W, z)) for x, z in pts]
    for k in range(len(pts)):
        a, b = k, (k + 1) % len(pts); bm.faces.new((F[a], B[a], B[b], F[b]))
    for side in (F, B):
        for i in range(N):
            x0, x1, top = i * TD, (i + 1) * TD, (i + 1) * RS
            A, Bv, C, D = [side[idx[p]] for p in ((x0, 0.0), (x1, 0.0), (x1, top), (x0, top))]
            if i == 0:
                bm.faces.new((A, Bv, C, D)); continue
            E = side[idx[(x0, i * RS)]]
            if split == "BE":
                bm.faces.new((E, A, Bv)); bm.faces.new((Bv, C, D, E))
            elif split == "AC":
                bm.faces.new((A, Bv, C)); bm.faces.new((A, C, D, E))
            else:
                f = bm.faces.new((A, Bv, C, D, E))
                bmesh.ops.triangulate(bm, faces=[f], ngon_method="BEAUTY")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def stats(bm):
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    val = max(len(v.link_edges) for v in bm.verts)
    p6 = sum(len(v.link_edges) >= 6 for v in bm.verts)
    ang = min(min(l.calc_angle() for l in f.loops) for f in bm.faces)
    return tris, val, p6, math.degrees(ang)

print("ST  side split      | tris | max valence | poles6 | worst angle")
for s in ("BEAUTY", "AC", "BE"):
    bm = build(s); t, v, p, a = stats(bm); bm.free()
    print("ST  %-15s | %3d | %d | %2d | %5.1f" % (s, t, v, p, a))

bm = build("BE")
me = bpy.data.meshes.new("Stairs_split_BE"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Stairs_split_BE", me); bpy.context.scene.collection.objects.link(o)
