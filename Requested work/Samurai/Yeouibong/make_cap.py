"""End cap for Roblox: the chipped top 0.16 studs of the pole, closed below, base at the origin, axis up. Exported as GLB (1 m = 1 stud)."""
import bpy, bmesh, math, os
H = os.path.dirname(os.path.abspath(bpy.data.filepath)); src = bpy.data.objects["Yeouibong"]
bm = bmesh.new(); bm.from_mesh(src.data); top = 7.0 - .16
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < top - 1e-4], context="VERTS")
edges = [e for e in bm.edges if e.is_boundary]; bmesh.ops.edgeloop_fill(bm, edges=edges)
for v in bm.verts: v.co.z -= top
uv = bm.loops.layers.uv.verify()
for f in bm.faces:
    for lp in f.loops: x, y, z = lp.vert.co; lp[uv].uv = ((math.atan2(y, x) / (2 * math.pi)) % 1 * .94, z * 1.06)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("YeouiCap"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = .02 < p.center.z < .12
o = bpy.data.objects.new("YeouiCap", me); bpy.context.scene.collection.objects.link(o)
o.data.materials.append(bpy.data.materials["Concrete"])
bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
print("CAP tris", sum(len(p.vertices) - 2 for p in me.polygons), [round(c, 3) for c in o.dimensions])
bpy.ops.export_scene.gltf(filepath=os.path.join(H, "roblox", "YeouiCap.glb"), export_format="GLB", use_selection=True, export_yup=True)
