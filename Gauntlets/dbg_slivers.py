import bpy, bmesh, sys, os, math, collections
HERE = os.path.dirname(os.path.abspath(__file__)); PREVIEW = True
exec(open(os.path.join(HERE, "make_gauntlets_v4.py"), encoding="utf-8").read())
for o in (base_glove, awk_glove, awk_cuff):
    bm = bmesh.new(); bm.from_mesh(o.data)
    kinds = collections.Counter(); ex = []
    for f in bm.faces:
        vs = [v.co for v in f.verts]; m = 180
        for i in range(len(vs)):
            a, b, c = vs[i - 1], vs[i], vs[(i + 1) % len(vs)]
            d1, d2 = a - b, c - b
            if d1.length < 1e-12 or d2.length < 1e-12: m = 0; break
            m = min(m, math.degrees(d1.angle(d2)))
        if m < 7:
            mat = o.data.materials[f.material_index].name
            kinds[(mat, len(vs))] += 1
            if len(ex) < 6: ex.append((mat, len(vs), round(m, 1), tuple(round(x, 2) for x in f.calc_center_median()), round(f.calc_area() * 1e4, 2)))
    tri_kinds = collections.Counter(o.data.materials[f.material_index].name for f in bm.faces if len(f.verts) == 3)
    poles = collections.Counter(o.data.materials[v.link_faces[0].material_index].name for v in bm.verts if len(v.link_edges) >= 6 and v.link_faces)
    print("DBG", o.name, "slivers", dict(kinds), "ex", ex, "tris", dict(tri_kinds), "poles", dict(poles))
bm = bmesh.new(); bm.from_mesh(base_cuff.data)
print("DBG poles base_cuff", [ (tuple(round(x,3) for x in v.co), len(v.link_edges)) for v in bm.verts if len(v.link_edges) >= 6][:8])
bm = bmesh.new(); bm.from_mesh(awk_glove.data)
print("DBG poles awk_glove", [ (tuple(round(x,3) for x in v.co), len(v.link_edges), awk_glove.data.materials[v.link_faces[0].material_index].name) for v in bm.verts if len(v.link_edges) >= 6][:8])
