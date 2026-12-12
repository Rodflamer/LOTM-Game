# Practice 27: EXPORT ORIENTATION. Which way does a model face after GLB export, in the axes Roblox imports?
# An asymmetric arrow (tip, fin on top, a red marker on its right side) is modelled pointing along Blender -Y (the
# "front" in Blender's front view) and exported to GLB with +Y up. The GLB is then parsed directly (JSON chunk +
# binary POSITION accessor) to find where the tip, the fin and the right-side marker ended up in glTF/Roblox axes.
# Roblox: +Y up, a part's front (LookVector) is -Z, its right is +X.
import bpy, bmesh, os, json, struct
from mathutils import Vector

BUDGET = {"Arrow": 60}
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")
os.makedirs(OUT, exist_ok=True)

def arrow(name, forward):
    bm = bmesh.new()
    f = Vector(forward).normalized()
    up = Vector((0, 0, 1))
    right = f.cross(up)
    pts = {"tip": f * 0.5, "tailL": -f * 0.5 + right * 0.08, "tailR": -f * 0.5 - right * 0.08,
           "fin": -f * 0.4 + up * 0.25}
    shaft = [bm.verts.new(-f * 0.5 + right * sx * 0.03 + up * sz * 0.03) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    tip = bm.verts.new(pts["tip"])
    for i in range(4):
        bm.faces.new((shaft[i], shaft[(i + 1) % 4], tip))
    bm.faces.new(shaft[::-1])
    # fin on TOP at the tail (tells up from down)
    a, b, c = bm.verts.new(-f * 0.45), bm.verts.new(-f * 0.3), bm.verts.new(pts["fin"])
    bm.faces.new((a, b, c))   # one-sided: bmesh refuses a second face on the same verts
    # marker on the RIGHT side (tells left from right): a small pyramid
    m0 = bm.verts.new(right * 0.12); m1 = bm.verts.new(right * 0.06 + f * 0.04); m2 = bm.verts.new(right * 0.06 - f * 0.04)
    bm.faces.new((m0, m1, m2))
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    return o

def glb_points(path):
    data = open(path, "rb").read()
    jlen = struct.unpack_from("<I", data, 12)[0]
    js = json.loads(data[20:20 + jlen])
    bin_off = 20 + jlen + 8
    acc = js["accessors"][js["meshes"][0]["primitives"][0]["attributes"]["POSITION"]]
    view = js["bufferViews"][acc["bufferView"]]
    start = bin_off + view.get("byteOffset", 0) + acc.get("byteOffset", 0)
    return [Vector(struct.unpack_from("<3f", data, start + 12 * i)) for i in range(acc["count"])]

def describe(v):
    names = {(1, 0, 0): "+X (Roblox right)", (-1, 0, 0): "-X (Roblox left)", (0, 1, 0): "+Y (up)", (0, -1, 0): "-Y (down)",
             (0, 0, 1): "+Z (Roblox BACK)", (0, 0, -1): "-Z (Roblox FRONT)"}
    k = max(range(3), key=lambda i: abs(v[i]))
    key = tuple((1 if v[i] > 0 else -1) if i == k else 0 for i in range(3))
    return names[key]

rows = []
for label, fwd in (("modelled facing Blender -Y (front view)", (0, -1, 0)), ("modelled facing Blender +Y", (0, 1, 0))):
    o = arrow("Arrow", fwd)
    path = os.path.join(OUT, "arrow_%s.glb" % ("negY" if fwd[1] < 0 else "posY"))
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True)
    pts = glb_points(path)
    tip = max(pts, key=lambda p: (p - Vector((0, 0, 0))).length if abs(p.y) < 0.01 else -1)
    fin = max(pts, key=lambda p: p.y)
    mark = max(pts, key=lambda p: abs(p.x) + abs(p.z) - 10 * abs(p.y) if (abs(p.x) > 0.11 or abs(p.z) > 0.11) and (p - Vector((0, 0, 0))).length < 0.13 else -1)
    rows.append("ORIENT %s: tip -> %s | fin -> %s | right-side marker -> %s" % (label, describe(tip), describe(fin), describe(mark)))
    if fwd[1] < 0:
        bpy.data.objects.remove(o)
for r in rows:
    print(r)
