# Summarise a big .blend (opened read-only, never saved): objects, polycounts, modifiers, shader node types, render setup.
import bpy, json, sys, collections
out = sys.argv[sys.argv.index("--") + 1]
r = {"scene": {}, "objects": [], "materials": {}, "node_type_counts": {}, "images": []}
sc = bpy.context.scene
r["scene"] = {"engine": sc.render.engine, "res": [sc.render.resolution_x, sc.render.resolution_y],
	"view_transform": sc.view_settings.view_transform, "look": sc.view_settings.look, "frames": [sc.frame_start, sc.frame_end],
	"world": sc.world.name if sc.world else None}
deps = bpy.context.evaluated_depsgraph_get()
nt_counts = collections.Counter()
for o in bpy.data.objects:
	e = {"name": o.name, "type": o.type, "parent": o.parent.name if o.parent else None,
		"mods": [(m.type, getattr(m, "levels", None), getattr(m, "render_levels", None)) for m in getattr(o, "modifiers", [])],
		"materials": [s.material.name for s in getattr(o, "material_slots", []) if s.material]}
	if o.type == "MESH":
		e["verts"] = len(o.data.vertices); e["faces"] = len(o.data.polygons)
		try:
			ev = o.evaluated_get(deps); m = ev.to_mesh(); e["eval_faces"] = len(m.polygons); ev.to_mesh_clear()
		except Exception as x: e["eval_faces"] = str(x)
		e["shape_keys"] = len(o.data.shape_keys.key_blocks) if o.data.shape_keys else 0
		e["vgroups"] = len(o.vertex_groups)
	if o.type == "ARMATURE": e["bones"] = len(o.data.bones)
	if o.type == "CURVES": e["hair_curves"] = len(o.data.curves)
	r["objects"].append(e)
for m in bpy.data.materials:
	if not m.use_nodes or not m.node_tree: continue
	types = collections.Counter(n.bl_idname for n in m.node_tree.nodes)
	nt_counts.update(types)
	groups = [n.node_tree.name for n in m.node_tree.nodes if n.bl_idname == "ShaderNodeGroup" and n.node_tree]
	r["materials"][m.name] = {"nodes": dict(types), "groups": groups, "users": m.users}
r["node_type_counts"] = dict(nt_counts.most_common())
r["node_groups"] = {g.name: dict(collections.Counter(n.bl_idname for n in g.nodes)) for g in bpy.data.node_groups}
r["images"] = [(i.name, list(i.size), i.filepath) for i in bpy.data.images][:80]
open(out, "w").write(json.dumps(r, indent=1))
print("DONE", len(r["objects"]), len(r["materials"]))
