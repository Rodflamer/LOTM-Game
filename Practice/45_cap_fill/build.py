# Practice 45: CAPPING A TUBE END. A 16-sided tube end can be closed five ways. Each cap is measured on what the
# exporter will actually triangulate: triangle count, worst (smallest) angle, share of thin triangles (< 15 deg),
# the highest vertex valence (pole) on the cap, and whether an inset ring is available for a bevel/shading break.
import bpy, bmesh, math

BUDGET = {"Tube": 200}
SEG, R, H = 16, 0.2, 0.6

def tube():
    bm = bmesh.new()
    lo = [bm.verts.new((R * math.cos(2 * math.pi * i / SEG), R * math.sin(2 * math.pi * i / SEG), 0)) for i in range(SEG)]
    hi = [bm.verts.new((v.co.x, v.co.y, H)) for v in lo]
    for i in range(SEG):
        bm.faces.new((lo[i], lo[(i + 1) % SEG], hi[(i + 1) % SEG], hi[i]))
    bm.faces.new(lo[::-1])          # bottom: plain n-gon, same in every version
    return bm, hi

def cap(bm, ring, how):
    if how == "ngon":
        return [bm.faces.new(ring)]
    if how == "fan_poke":
        f = bm.faces.new(ring)
        return bmesh.ops.poke(bm, faces=[f])["faces"]
    if how == "beauty":
        f = bm.faces.new(ring)
        res = bmesh.ops.triangulate(bm, faces=[f], ngon_method="BEAUTY")["faces"]
        bmesh.ops.beautify_fill(bm, faces=res, edges=list({e for fc in res for e in fc.edges if not e.is_boundary and all(f in res for f in e.link_faces)}))
        return [fc for fc in bm.faces if all(v.co.z > H - 1e-6 for v in fc.verts)]
    if how == "inset_ngon":
        f = bm.faces.new(ring)
        bmesh.ops.inset_individual(bm, faces=[f], thickness=0.04, depth=0)
        return [fc for fc in bm.faces if all(v.co.z > H - 1e-6 for v in fc.verts)]
    if how == "grid_quads":
        # quad grid fill: an inner 4-vert square bridged to the 16 ring with 4 quads per side (ring = 4 x 4 edges)
        s = 0.07
        sq = [bm.verts.new((s * x, s * y, H)) for x, y in ((1, 1), (-1, 1), (-1, -1), (1, -1))]
        # ring index 2 = 45deg (corner direction for square vertex 0); assign each ring arc of 4 edges to one square edge
        mids = []
        for k in range(4):
            a, b = sq[k], sq[(k + 1) % 4]
            mids.append([a] + [bm.verts.new(a.co.lerp(b.co, t / 4)) for t in (1, 2, 3)])
        inner = [v for side in mids for v in side]          # 16 verts round the square
        off = 2
        out = []
        for i in range(SEG):
            out.append(bm.faces.new((ring[(i + off) % SEG], ring[(i + 1 + off) % SEG], inner[(i + 1) % SEG], inner[i])))
        # inner square: 16-vert boundary -> grid of 3x3 quads would need interior verts; keep it simple: 4x4 grid
        g = [[None] * 5 for _ in range(5)]
        for i in range(5):
            for j in range(5):
                g[i][j] = None
        # boundary order of inner: side0 from sq0(1,1)->sq1(-1,1) ... map onto grid perimeter
        per = []
        per += [(4 - t, 4) for t in range(4)]   # top edge x: +1 -> -1
        per += [(0, 4 - t) for t in range(4)]   # left edge y: +1 -> -1
        per += [(t, 0) for t in range(4)]       # bottom edge x: -1 -> +1
        per += [(4, t) for t in range(4)]       # right edge y: -1 -> +1
        for v, (i, j) in zip(inner, per):
            g[i][j] = v
        for i in range(1, 4):
            for j in range(1, 4):
                g[i][j] = bm.verts.new((-s + 2 * s * i / 4, -s + 2 * s * j / 4, H))
        for i in range(4):
            for j in range(4):
                out.append(bm.faces.new((g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1])))
        return out

def tri_angles(face):
    vs = [v.co for v in face.verts]
    angs = []
    for i in range(len(vs)):
        a, b, c = vs[i - 1], vs[i], vs[(i + 1) % len(vs)]
        if (a - b).length > 1e-9 and (c - b).length > 1e-9: angs.append(math.degrees((a - b).angle(c - b)))
        else: angs.append(0.0)
    return angs

for how in ("ngon", "fan_poke", "beauty", "inset_ngon", "grid_quads"):
    bm, ring = tube()
    faces = cap(bm, ring, how)
    capverts = {v for f in faces for v in f.verts}
    tcopy = bmesh.ops.triangulate(bm, faces=list(faces), quad_method="BEAUTY", ngon_method="BEAUTY")["faces"]
    angs = [a for f in tcopy for a in tri_angles(f)]
    thin = sum(1 for f in tcopy if min(tri_angles(f)) < 15)
    pole = max(len(v.link_edges) for v in capverts)
    print("CAP %-10s cap tris %2d | min angle %5.1f | thin (<15deg) %2d/%2d | max valence %2d" % (how, len(tcopy), min(angs), thin, len(tcopy), pole))
    if how == "grid_quads":
        bm2, ring2 = tube(); cap(bm2, ring2, how)
        me = bpy.data.meshes.new("Tube"); bm2.to_mesh(me); bm2.free()
        o = bpy.data.objects.new("Tube", me); bpy.context.scene.collection.objects.link(o)
    bm.free()
