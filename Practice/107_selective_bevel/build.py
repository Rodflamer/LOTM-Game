# Practice 107: SELECTIVE BEVEL. A crate sits on the floor against a wall: its bottom edges and its back edges are never
# seen. Bevel all 12 edges, or only the ones a player can see? Measured per option (2-segment bevel, 0.04 offset):
#   tris (triangulated), wasted = bevel tris on hidden edges (touching the floor or the wall), ngons the bevel leaves where
#   a bevelled edge meets an unbevelled one, worst triangle angle after triangulation, and the GPU verts if bevels are
#   smooth-shaded with the big faces flat (sharp edges where the bevel meets a big face).
import bpy, bmesh, math

S, B, SEG = 1.0, 0.04, 2
BUDGET = {"Crate_visible_bevel": 80}

def crate(which):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=S)
    bmesh.ops.translate(bm, vec=(0, 0, S / 2), verts=bm.verts)     # floor at z = 0, wall at y = +S/2
    def hidden(e):
        a, b = e.verts
        bottom = a.co.z < 1e-6 and b.co.z < 1e-6
        back = a.co.y > S / 2 - 1e-6 and b.co.y > S / 2 - 1e-6
        return bottom, back
    if which == "all":
        edges = list(bm.edges)
    elif which == "no_bottom":
        edges = [e for e in bm.edges if not hidden(e)[0]]
    elif which == "visible":
        edges = [e for e in bm.edges if not any(hidden(e))]
    else:
        edges = []
    if edges:
        bmesh.ops.bevel(bm, geom=edges, offset=B, segments=SEG, affect="EDGES", profile=0.5, clamp_overlap=True)
    return bm, len(edges)

def stats(bm):
    big = lambda f: f.calc_area() > 0.5 * S * S
    ng = sum(len(f.verts) > 4 for f in bm.faces if not big(f))
    bevel_faces = [f for f in bm.faces if not big(f)]
    def hid(f):
        c = f.calc_center_median()
        return c.z < B + 1e-6 or c.y > S / 2 - B - 1e-6
    wasted = sum(len(f.verts) - 2 for f in bevel_faces if hid(f))
    t = bm.copy()
    bmesh.ops.triangulate(t, faces=t.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
    worst = 180.0
    for f in t.faces:
        c = [v.co for v in f.verts]
        for k in range(3):
            worst = min(worst, math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k])))
    tris = len(t.faces)
    t.free()
    # GPU verts: a vertex splits once per smoothing group it touches (big faces = their own flat group each,
    # all bevel faces = one smooth group)
    gpu = 0
    for v in bm.verts:
        groups = set()
        for f in v.link_faces:
            groups.add(f.index if big(f) else -1)
        gpu += len(groups)
    return tris, wasted, ng, worst, gpu

SEG = 1
for which in ("all", "visible"):
    bm, ne = crate(which)
    bm.faces.index_update()
    tris, wasted, ng, worst, gpu = stats(bm)
    print("BEVEL1 %-9s edges %2d | tris %3d | wasted %3d | worst angle %5.1f | gpu verts %3d" % (which, ne, tris, wasted, worst, gpu))
    bm.free()
SEG = 2
for which in ("none", "all", "no_bottom", "visible", "visible_cut"):
    bm, ne = crate("visible" if which == "visible_cut" else which)
    if which == "visible_cut":   # the floor and wall faces are never seen: delete them (render mesh only, 67a)
        dead = [f for f in bm.faces if f.calc_area() > 0.5 * S * S and (f.normal.z < -0.9 or f.normal.y > 0.9)]
        bmesh.ops.delete(bm, geom=dead, context="FACES_ONLY")
    bm.faces.index_update()
    tris, wasted, ng, worst, gpu = stats(bm)
    print("BEVEL %-10s edges %2d | tris %3d | wasted hidden-bevel tris %3d | ngons on bevel %d | worst angle %5.1f | gpu verts %3d" %
          (which, ne, tris, wasted, ng, worst, gpu))
    if which == "visible_cut":
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
        me = bpy.data.meshes.new("Crate_visible_bevel"); bm.to_mesh(me)
        o = bpy.data.objects.new("Crate_visible_bevel", me)
        bpy.context.scene.collection.objects.link(o)
    bm.free()
