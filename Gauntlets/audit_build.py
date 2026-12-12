# Build a glove version in PREVIEW mode and audit the topology of its 8 parts (no bake / export).
#   blender -b --factory-startup -P audit_build.py -- make_gauntlets_v4.py out.json
# Metrics per part: tris, ngons, quads, poles6 (verts with 6+ edges), nonmanifold (open or >2-face edges), slivers
# (faces with an inner angle < 7 deg), zero_area, doubles, game_tris. "defects" = tris + ngons + poles6 + nonmanifold + slivers.
import bpy, bmesh, sys, os, json, math
args = sys.argv[sys.argv.index("--") + 1:]
HERE = os.path.dirname(os.path.abspath(__file__))
PREVIEW = True
exec(open(os.path.join(HERE, args[0]), encoding="utf-8").read())
res = {}
for o in (base_glove, base_core, base_cuff, base_cuffcore, awk_glove, awk_core, awk_cuff, awk_cuffcore):
    bm = bmesh.new(); bm.from_mesh(o.data)
    def min_angle(f):
        vs = [v.co for v in f.verts]; m = 180.0
        for i in range(len(vs)):
            a, b, c = vs[i - 1], vs[i], vs[(i + 1) % len(vs)]
            d1, d2 = (a - b), (c - b)
            if d1.length < 1e-12 or d2.length < 1e-12: return 0.0
            m = min(m, math.degrees(d1.angle(d2)))
        return m
    r = dict(tris=sum(1 for f in bm.faces if len(f.verts) == 3), quads=sum(1 for f in bm.faces if len(f.verts) == 4),
             ngons=sum(1 for f in bm.faces if len(f.verts) > 4), poles6=sum(1 for v in bm.verts if len(v.link_edges) >= 6),
             nonmanifold=sum(1 for e in bm.edges if not e.is_manifold), slivers=sum(1 for f in bm.faces if min_angle(f) < 7.0),
             zero_area=sum(1 for f in bm.faces if f.calc_area() < 1e-9),
             doubles=len(bmesh.ops.find_doubles(bm, verts=bm.verts, dist=1e-4)["targetmap"]),
             game_tris=sum(len(f.verts) - 2 for f in bm.faces))
    r["defects"] = r["tris"] + r["ngons"] + r["poles6"] + r["nonmanifold"] + r["slivers"]
    res[o.name] = r; bm.free()
tot = {k: sum(r[k] for r in res.values()) for k in next(iter(res.values()))}
res["TOTAL"] = tot
json.dump(res, open(args[1], "w"), indent=1)
print("AUDIT", args[0], json.dumps(tot))
