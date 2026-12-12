# Dump each exported glove piece's bounding-box centre + size in Roblox DESIGN space (Blender (x, y, z) -> (-x, z, y)),
# i.e. the template attributes Offset (position) and BaseSize.   blender -b <file.blend> -P dump_piece_bounds.py -- <out.json>
import bpy, sys, json
from mathutils import Vector
out = sys.argv[sys.argv.index("--") + 1]
res = {}
for o in bpy.data.objects:
    if o.type != "MESH" or o.name == "Wrist": continue
    if not ("Glove_" in o.name or "Core_" in o.name or "Cuff_" in o.name or "CuffCore_" in o.name): continue
    pts = [o.matrix_world @ Vector(c) for c in o.bound_box]
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    c = (mn + mx) / 2; s = mx - mn
    res[o.name] = {"offset": [-c.x, c.z, c.y], "size": [s.x, s.z, s.y], "tris": sum(len(p.vertices) - 2 for p in o.data.polygons)}
json.dump(res, open(out, "w"), indent=1)
print("DUMPED", len(res))
