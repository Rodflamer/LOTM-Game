# Where do a glove version's triangles go? Per piece: by material and by finger segment, plus the biggest loose shapes.
#   blender -b --factory-startup -P tri_breakdown.py -- make_gauntlets_v5.py
import bpy, bmesh, sys, os
args = sys.argv[sys.argv.index("--") + 1:]
HERE = os.path.dirname(os.path.abspath(__file__)); PREVIEW = True
exec(open(os.path.join(HERE, args[0]), encoding="utf-8").read())
for o in (base_glove, base_cuff, awk_glove, awk_cuff):
    bm = bmesh.new(); bm.from_mesh(o.data)
    lay = bm.faces.layers.int.get("seg")
    bymat, byseg = {}, {}
    for f in bm.faces:
        t = len(f.verts) - 2
        m = o.data.materials[f.material_index].name
        bymat[m] = bymat.get(m, 0) + t
        if lay: byseg[f[lay]] = byseg.get(f[lay], 0) + t
    # loose shapes (connected islands) by tri count
    seen, islands = set(), []
    for f in bm.faces:
        if f.index in seen: continue
        stack, tris, mat = [f], 0, o.data.materials[f.material_index].name
        seen.add(f.index); cen = f.calc_center_median()
        while stack:
            g = stack.pop(); tris += len(g.verts) - 2
            for e in g.edges:
                for h in e.link_faces:
                    if h.index not in seen: seen.add(h.index); stack.append(h)
        islands.append((tris, mat, tuple(round(c, 2) for c in cen)))
    islands.sort(reverse=True)
    print("==", o.name, sum(bymat.values()), "| by material", dict(sorted(bymat.items(), key=lambda x: -x[1])))
    print("   by seg", dict(sorted(byseg.items())))
    print("   islands", len(islands), "| top 15:", islands[:15])
    bm.free()
