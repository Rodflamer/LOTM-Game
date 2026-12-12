# Practice 43: UNAPPLIED TRANSFORMS in GLB export. A door (2 x 0.1 x 3 m slab with a handle on the +X side) is exported
# four ways: transforms applied; scale 3.57 left unapplied; a 90 deg Z rotation left unapplied; origin moved to the hinge
# edge. The GLB is parsed directly: node TRS (translation/rotation/scale stored on the node) vs the vertex bounds stored
# in the mesh. Anything kept on the node instead of in the vertices depends on how the importer treats node transforms,
# and Roblox's importer keeps only the mesh (and recentres it on its bounding box), so only baked data is safe.
import bpy, bmesh, os, json, struct, math
from mathutils import Vector

BUDGET = {"Door": 40}
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")
os.makedirs(OUT, exist_ok=True)

def door():
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(2, 0.1, 3), verts=bm.verts)
    h = bmesh.ops.create_cube(bm, size=0.12)["verts"]
    bmesh.ops.translate(bm, vec=(0.8, -0.1, 0), verts=h)
    me = bpy.data.meshes.new("Door"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("Door", me); bpy.context.scene.collection.objects.link(o)
    return o

def glb(path):
    data = open(path, "rb").read()
    jlen = struct.unpack_from("<I", data, 12)[0]
    js = json.loads(data[20:20 + jlen])
    node = [n for n in js["nodes"] if "mesh" in n][0]
    acc = js["accessors"][js["meshes"][0]["primitives"][0]["attributes"]["POSITION"]]
    return node, acc["min"], acc["max"]

def export(o, tag):
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    p = os.path.join(OUT, "door_%s.glb" % tag)
    bpy.ops.export_scene.gltf(filepath=p, export_format="GLB", use_selection=True, export_apply=True, export_yup=True)
    node, mn, mx = glb(p)
    trs = {k: [round(x, 3) for x in node[k]] for k in ("translation", "rotation", "scale") if k in node}
    size = [round(b - a, 2) for a, b in zip(mn, mx)]
    centre = [round((a + b) / 2, 2) for a, b in zip(mn, mx)]
    print("XFORM %-22s node TRS %s | mesh size %s (studs if imported 1:1: %s) | mesh centre %s" % (tag, trs or "{} (identity)", size, size, centre))

o = door(); export(o, "applied"); bpy.data.objects.remove(o)
o = door(); o.scale = (3.57, 3.57, 3.57); export(o, "scale_unapplied")
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True); export(o, "scale_applied"); bpy.data.objects.remove(o)
o = door(); o.rotation_euler = (0, 0, math.radians(90)); export(o, "rot_unapplied"); bpy.data.objects.remove(o)
o = door(); o.location = (5, 0, 0)
# origin at the hinge (-X edge): shift mesh so the hinge edge sits on the origin
for v in o.data.vertices: v.co.x += 1.0
export(o, "hinge_origin_moved")
