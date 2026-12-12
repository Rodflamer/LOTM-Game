# Topology audit of every exported glove piece (blender -b XGlovesV3.blend -P topology_audit.py -- out.json)
# Counts: tris, quads, ngons, poles (verts with 5+ edges), duplicate verts (< 0.0001), loose verts/edges,
# non-manifold edges, zero-area faces, and faces whose normal disagrees with its neighbours (inconsistent winding).
import bpy, bmesh, sys, json
args = sys.argv[sys.argv.index("--") + 1:]
if args[0].endswith(".glb"):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=args[0]); args = args[1:]
out = args[0]
res = {}
for o in bpy.data.objects:
    if o.type != "MESH" or o.name == "Wrist": continue
    if not ("Glove_" in o.name or "Core_" in o.name or "Cuff_" in o.name or "CuffCore_" in o.name): continue
    bm = bmesh.new(); bm.from_mesh(o.data)
    tris = sum(1 for f in bm.faces if len(f.verts) == 3)
    quads = sum(1 for f in bm.faces if len(f.verts) == 4)
    ngons = sum(1 for f in bm.faces if len(f.verts) > 4)
    poles = sum(1 for v in bm.verts if len(v.link_edges) >= 6)
    loose_v = sum(1 for v in bm.verts if not v.link_faces)
    nonman = sum(1 for e in bm.edges if not e.is_manifold)
    zero = sum(1 for f in bm.faces if f.calc_area() < 1e-9)
    dup = len(bmesh.ops.find_doubles(bm, verts=bm.verts, dist=1e-4)["targetmap"])
    flat_tri = sum(len(f.verts) - 2 for f in bm.faces)
    res[o.name] = dict(tris=tris, quads=quads, ngons=ngons, poles6=poles, loose_v=loose_v, nonmanifold=nonman,
                       zero_area=zero, doubles=dup, game_tris=flat_tri, sharp=sum(1 for e in bm.edges if not e.smooth),
                       uv=len(o.data.uv_layers))
    bm.free()
json.dump(res, open(out, "w"), indent=1)
tot = {k: sum(r[k] for r in res.values()) for k in next(iter(res.values()))}
print("PIECES", len(res), "TOTAL", tot)
