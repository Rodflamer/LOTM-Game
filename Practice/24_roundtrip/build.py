# Practice 24: EXPORT ROUND-TRIP. What survives GLB export (the format the Roblox pipeline uploads)?
# Builds the 22 ammo box (1-segment bevel + Weighted Normals = CUSTOM normals) with Smart UVs, exports GLB, re-imports
# it, and compares: triangle count, vertex count (split normals/UV seams duplicate verts), corner normals (custom
# normals kept?), UV coordinates, size (metres, and the studs Roblox will show), and material count.
import bpy, bmesh, math, os
from mathutils import Vector
from mathutils.kdtree import KDTree

BUDGET = {"AmmoBox": 160}
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")
os.makedirs(OUT, exist_ok=True)
GLB = os.path.join(OUT, "ammo_box.glb")

m = bpy.data.materials.new("Olive")
m.use_nodes = True
m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.25, 0.3, 0.15, 1)
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1.0)
bmesh.ops.scale(bm, vec=(0.5, 0.25, 0.3), verts=bm.verts)
bmesh.ops.translate(bm, vec=(0, 0, 0.15), verts=bm.verts)
bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.012, segments=1, affect="EDGES")
me = bpy.data.meshes.new("AmmoBox")
bm.to_mesh(me); bm.free()
src = bpy.data.objects.new("AmmoBox", me)
src.data.materials.append(m)
bpy.context.scene.collection.objects.link(src)
for p in me.polygons:
    p.use_smooth = True
bpy.context.view_layer.objects.active = src
src.select_set(True)
w = src.modifiers.new("W", "WEIGHTED_NORMAL"); w.mode = "FACE_AREA"; w.keep_sharp = True
bpy.ops.object.modifier_apply(modifier="W")
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)
bpy.ops.object.mode_set(mode="OBJECT")

def stats(o):
    me = o.data
    cn = [Vector(c.vector) for c in me.corner_normals]
    uv = [l.uv.copy() for l in me.uv_layers.active.data] if me.uv_layers else []
    pos = [me.vertices[l.vertex_index].co.copy() for l in me.loops]
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    return dict(tris=tris, verts=len(me.vertices), corners=pos, normals=cn, uvs=uv, dims=o.dimensions.copy(), mats=len(me.materials))
A = stats(src)

bpy.ops.object.select_all(action="DESELECT"); src.select_set(True)
bpy.ops.export_scene.gltf(filepath=GLB, export_format="GLB", use_selection=True, export_apply=True, export_yup=True, export_normals=True)
size_kb = os.path.getsize(GLB) / 1024
bpy.data.objects.remove(src)
bpy.ops.import_scene.gltf(filepath=GLB)
imp = [o for o in bpy.context.scene.objects if o.type == "MESH"][0]
imp.name = "AmmoBox"
B = stats(imp)

# match corners by position + original normal direction (the importer may reorder/split vertices)
kd = KDTree(len(A["corners"]))
for i, p in enumerate(A["corners"]):
    kd.insert(p, i)
kd.balance()
nerr, uverr = 0.0, 0.0
mw = imp.matrix_world
for i, p in enumerate(B["corners"]):
    wp = mw @ p
    best = None
    for (co, j, d) in kd.find_n(wp, 8):
        if d < 1e-4:
            ang = math.degrees(A["normals"][j].angle((mw.to_3x3() @ B["normals"][i]).normalized()))
            du = (A["uvs"][j] - B["uvs"][i]).length if (A["uvs"] and B["uvs"]) else 0
            # a seam vertex has several corners at one position: pick the one that matches normal AND uv
            if best is None or ang + 100 * du < best[0] + 100 * best[2]:
                best = (ang, j, du)
    if best:
        nerr = max(nerr, best[0])
        if B["uvs"] and A["uvs"]:
            uverr = max(uverr, (A["uvs"][best[1]] - B["uvs"][i]).length)
print("ROUNDTRIP glb %.1f KB | tris %d -> %d | verts %d -> %d | worst corner-normal change %.2f deg | worst UV change %.4f | size %s m -> %s m (= %s studs at 0.28 m/stud) | materials %d -> %d" % (
    size_kb, A["tris"], B["tris"], A["verts"], B["verts"], nerr, uverr,
    tuple(round(x, 3) for x in A["dims"]), tuple(round(x, 3) for x in B["dims"]), tuple(round(x / 0.28, 2) for x in B["dims"]), A["mats"], B["mats"]))
