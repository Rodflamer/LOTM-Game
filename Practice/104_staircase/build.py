# Practice 104: A STAIRCASE (10 steps, tread 0.3, rise 0.18, width 1.0). Four builds:
#   boxes       one box per step, floor to tread (the kitbash way): touching, coplanar inner faces
#   profile     zig-zag side profile as ONE concave n-gon per side, extruded (then triangulated: beauty / ear-clip)
#   columns_T   side split into one quad per step column (cheap), ignoring the riser corner on the column edge
#   columns     side split into columns that INCLUDE that corner (pentagons): no T-junctions
# Measured: tris, shells, slivers <10 deg, zero-area tris, worst angle, T-junctions (a vertex lying inside another
# edge it isn't part of), hidden tris.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Stairs_columns": 130}
N, TD, RS, W = 10, 0.3, 0.18, 1.0

def strip_faces(bm, front, back):
    # quads between consecutive profile points (front side y=0, back side y=W)
    for k in range(len(front)):
        a, b = k, (k + 1) % len(front)
        bm.faces.new((front[a], back[a], back[b], front[b]))

def profile_pts():
    pts = [(0.0, 0.0)]
    for i in range(N):
        pts.append((i * TD, (i + 1) * RS)); pts.append(((i + 1) * TD, (i + 1) * RS))
    pts.append((N * TD, 0.0))
    return pts

def build(kind):
    bm = bmesh.new()
    if kind == "boxes":
        for i in range(N):
            r = bmesh.ops.create_cube(bm, size=1.0)["verts"]
            bmesh.ops.scale(bm, vec=(TD, W, (i + 1) * RS), verts=r)
            bmesh.ops.translate(bm, vec=((i + 0.5) * TD, W / 2, (i + 1) * RS / 2), verts=r)
        return bm
    if kind == "profile":
        pts = profile_pts()
        F = [bm.verts.new((x, 0, z)) for x, z in pts]
        B = [bm.verts.new((x, W, z)) for x, z in pts]
        bm.faces.new(F[::-1]); bm.faces.new(B)
        strip_faces(bm, F, B)
        return bm
    # columns: outline points shared by both sides, plus bottom points at every column boundary
    pts = []          # ordered outline along the strip: bottom left -> up the zigzag -> back wall -> bottom back to front
    pts.append((0.0, 0.0))
    for i in range(N):
        pts.append((i * TD, (i + 1) * RS)); pts.append(((i + 1) * TD, (i + 1) * RS))
    for i in range(N, 0, -1):
        pts.append((i * TD, 0.0))
    idx = {p: k for k, p in enumerate(pts)}
    F = [bm.verts.new((x, 0, z)) for x, z in pts]
    B = [bm.verts.new((x, W, z)) for x, z in pts]
    strip_faces(bm, F, B)
    for side, flip in ((F, True), (B, False)):
        for i in range(N):
            x0, x1, top = i * TD, (i + 1) * TD, (i + 1) * RS
            poly = [(x0, 0.0), (x1, 0.0), (x1, top), (x0, top)]
            if kind == "columns" and i > 0:
                poly.append((x0, i * RS))          # the riser's bottom corner, on this column's left edge
            vs = [side[idx[p]] for p in poly]
            bm.faces.new(vs[::-1] if flip else vs)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def stats(bm, ngon_method="BEAUTY"):
    bm.verts.ensure_lookup_table()
    tj = 0
    for v in bm.verts:
        for e in bm.edges:
            if v in e.verts:
                continue
            a, b = e.verts[0].co, e.verts[1].co
            ab = b - a
            t = (v.co - a).dot(ab) / ab.length_squared
            if 1e-4 < t < 1 - 1e-4 and (a + ab * t - v.co).length < 1e-6:
                tj += 1
    shells, seen = 0, set()
    for v in bm.verts:
        if v in seen: continue
        shells += 1; st = [v]
        while st:
            x = st.pop()
            if x in seen: continue
            seen.add(x); st.extend(e.other_vert(x) for e in x.link_edges)
    bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="BEAUTY", ngon_method=ngon_method)
    angs, zero = [], 0
    for f in bm.faces:
        c = [v.co for v in f.verts]
        if f.calc_area() < 1e-9:
            zero += 1; angs.append(0.0); continue
        angs.append(min(math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k])) for k in range(3)))
    return len(bm.faces), shells, sum(a < 10 for a in angs), zero, min(angs), tj

for kind, nm in (("boxes", "BEAUTY"), ("profile", "BEAUTY"), ("profile", "EAR_CLIP"), ("columns_T", "BEAUTY"), ("columns", "BEAUTY")):
    bm = build(kind)
    t, sh, sl, z, mn, tj = stats(bm, nm)
    bm.free()
    hid = " | hidden: %d coplanar touching side faces (2 tris each), z-fight where they overlap" % (2 * (N - 1)) if kind == "boxes" else ""
    print("STAIRS %-9s %-8s tris %3d | shells %2d | slivers %2d | zero-area %d | worst angle %5.1f | T-junctions %2d%s"
          % (kind, nm, t, sh, sl, z, mn, tj, hid))

bm = build("columns")
bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], ngon_method="BEAUTY")   # ship pentagons as tris
me = bpy.data.meshes.new("Stairs_columns"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Stairs_columns", me)
bpy.context.scene.collection.objects.link(o)
