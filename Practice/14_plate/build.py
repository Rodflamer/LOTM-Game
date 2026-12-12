# Practice 14: riveted armour plate. New technique: HIGH -> LOW NORMAL BAKE, headless, measured.
# High poly: a bevelled plate with 8 domed rivets and a raised cross rib (thousands of tris, never shipped).
# Low poly: the plate's silhouette box (12 tris) with UVs; the rivets and rib live only in a baked tangent-space
# normal map (512 px). Measured: how many texels carry detail, and that the rivet centres point straight up
# while their edges tilt (a dome reads as a dome).
import bpy, bmesh, math, os
from mathutils import Vector

BUDGET = {"Plate": 24}
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")
os.makedirs(OUT, exist_ok=True)
W, D, T = 0.40, 0.40, 0.02     # plate size (m)
RES = 512

def link(name, bm):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    return o

# ---------------- high poly
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1.0)
bmesh.ops.scale(bm, vec=(W, D, T), verts=bm.verts)
bmesh.ops.translate(bm, vec=(0, 0, T / 2), verts=bm.verts)
bmesh.ops.bevel(bm, geom=[e for e in bm.edges], offset=0.006, segments=3, affect="EDGES")
rivets = []
for x in (-0.16, 0.0, 0.16):
    for y in (-0.16, 0.0, 0.16):
        if x == 0 and y == 0:
            continue
        r = bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=8, radius=0.014)
        vs = r["verts"]
        bmesh.ops.scale(bm, vec=(1, 1, 0.55), verts=vs)          # flattened dome
        bmesh.ops.translate(bm, vec=(x, y, T), verts=vs)
        rivets.append((x, y))
for (sx, sy) in ((0.30, 0.03), (0.03, 0.30)):                    # cross rib: two long rounded bars
    r = bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(sx, sy, 0.012), verts=r["verts"])
    bmesh.ops.translate(bm, vec=(0, 0, T), verts=r["verts"])
high = link("High", bm)
# shade smooth ONLY the round rivets (faces off the flat planes); a smooth-shaded box bakes a gradient over the whole map
for p in high.data.polygons:
    n = p.normal
    p.use_smooth = not (abs(n.x) > 0.999 or abs(n.y) > 0.999 or abs(n.z) > 0.999) and p.center.z > T * 0.9 and p.area < 4e-4

# ---------------- low poly: the silhouette box, top face UV fills 0-1
bm = bmesh.new()
uv = bm.loops.layers.uv.new("UVMap")
bmesh.ops.create_cube(bm, size=1.0)
bmesh.ops.scale(bm, vec=(W, D, T), verts=bm.verts)
bmesh.ops.translate(bm, vec=(0, 0, T / 2), verts=bm.verts)
for f in bm.faces:
    for lp in f.loops:
        co = lp.vert.co
        if f.normal.z > 0.9:   # the top: whole texture
            lp[uv].uv = (co.x / W + 0.5, co.y / D + 0.5)
        else:                  # sides and bottom: a thin strip at the edge of the map (flat normals there)
            lp[uv].uv = (0.001 + 0.002 * (co.x / W + 0.5), 0.001 + 0.002 * (co.y / D + 0.5))
low = link("Plate", bm)

# ---------------- bake: Cycles, selected (high) to active (low), tangent normals
sc = bpy.context.scene
sc.render.engine = "CYCLES"
sc.cycles.samples = 4
sc.cycles.device = "CPU"
img = bpy.data.images.new("PlateNormal", RES, RES, alpha=False, float_buffer=False)
img.colorspace_settings.name = "Non-Color"
m = bpy.data.materials.new("Steel")
m.use_nodes = True
nt = m.node_tree
tex = nt.nodes.new("ShaderNodeTexImage")
tex.image = img
nt.nodes.active = tex
low.data.materials.append(m)
bpy.ops.object.select_all(action="DESELECT")
high.select_set(True)
low.select_set(True)
bpy.context.view_layer.objects.active = low
sc.render.bake.use_selected_to_active = True
sc.render.bake.cage_extrusion = 0.03
sc.render.bake.max_ray_distance = 0.06
sc.render.bake.margin = 4
bpy.ops.object.bake(type="NORMAL", normal_space="TANGENT")
img.filepath_raw = os.path.join(OUT, "plate_normal.png")
img.file_format = "PNG"
img.save()

# ---------------- measure the map
px = list(img.pixels)
def texel(u, v):
    i = (int(v * (RES - 1)) * RES + int(u * (RES - 1))) * 4
    return Vector((px[i] * 2 - 1, px[i + 1] * 2 - 1, px[i + 2] * 2 - 1))
detail = 0
for j in range(0, RES * RES, 7):
    n = Vector((px[j * 4] * 2 - 1, px[j * 4 + 1] * 2 - 1, px[j * 4 + 2] * 2 - 1))
    if n.z < 0.985:
        detail += 1
detail = detail / (RES * RES / 7)
cen = texel(0.16 / W + 0.5, 0.16 / D + 0.5).normalized()
edge = texel((0.16 + 0.010) / W + 0.5, 0.16 / D + 0.5).normalized()
tri_high = sum(len(p.vertices) - 2 for p in high.data.polygons)
print("BAKE high %d tris -> low 12 tris | detail texels %.1f%% | rivet centre normal z %.2f, rivet edge tilt %.0f deg (x %.2f)" % (
    tri_high, detail * 100, cen.z, math.degrees(math.acos(max(-1, min(1, edge.z)))), edge.x))

# apply the map so the colour render shows the baked detail, then remove the high poly (it is not shipped)
nm = nt.nodes.new("ShaderNodeNormalMap")
nt.links.new(tex.outputs["Color"], nm.inputs["Color"])
bsdf = nt.nodes["Principled BSDF"]
nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
bsdf.inputs["Base Color"].default_value = (0.55, 0.56, 0.6, 1)
bsdf.inputs["Metallic"].default_value = 0.6
bsdf.inputs["Roughness"].default_value = 0.35
bpy.data.objects.remove(high)
