# Jester's Deck card mesh (2026-11-20): "make them in blender and replace the flat image".
#   blender -b --factory-startup -P make_card.py
# A thin card with rounded corners matching the art's outer outline (art 200x320 units, outer rect 2..198 x 2..318,
# corner radius 14), a small flat chamfer on the edge (no soft bevels), and UVs into the [face | back] atlas:
#   front (+Y in Blender = the face)  -> left half,  back (-Y) -> right half (mirrored), edge -> the gilded edge pixel.
# Blender X = width, Z = height, Y = thickness. Exported as a texture-free GLB (maps go on SurfaceAppearances in Studio).
import bpy, bmesh, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
MAPS = os.path.join(HERE, "maps")
CARD_W, CARD_H = 0.62, 1.0                     # full art size in studs
U = CARD_W / 200.0                             # studs per art unit (x); height uses CARD_H / 320
W = 196 * U                                    # outer rect 2..198
Hh = 316 * CARD_H / 320                        # outer rect 2..318
R = 14 * U
T = 0.016                                      # thickness
CH = 0.0032                                    # edge chamfer

bpy.ops.wm.read_factory_settings(use_empty=True)

# outline (counter-clockwise in X/Z)
pts = []
SEG = 10
for cx, cz, a0 in ((W / 2 - R, Hh / 2 - R, 0), (-W / 2 + R, Hh / 2 - R, 90), (-W / 2 + R, -Hh / 2 + R, 180), (W / 2 - R, -Hh / 2 + R, 270)):
    for i in range(SEG + 1):
        a = math.radians(a0 + 90 * i / SEG)
        pts.append((cx + R * math.cos(a), cz + R * math.sin(a)))

bm = bmesh.new()
front = [bm.verts.new((x, T / 2, z)) for x, z in pts]
back = [bm.verts.new((x, -T / 2, z)) for x, z in pts]
f_front = bm.faces.new(front)
f_back = bm.faces.new(list(reversed(back)))
n = len(pts)
for i in range(n):
    j = (i + 1) % n
    bm.faces.new((front[j], front[i], back[i], back[j]))
bm.normal_update()
for f in bm.faces:                             # make every normal point outward
    if f.normal.dot(f.calc_center_median()) < 0 and abs(f.normal.y) < 0.5: f.normal_flip()
if f_front.normal.y < 0: f_front.normal_flip()
if f_back.normal.y > 0: f_back.normal_flip()
rim = [e for e in bm.edges if len(e.link_faces) == 2 and any(abs(fc.normal.y) > 0.9 for fc in e.link_faces)]
bmesh.ops.bevel(bm, geom=rim, offset=CH, segments=1, affect='EDGES', profile=0.5)
bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])

me = bpy.data.meshes.new("Card")
bm.to_mesh(me); bm.free()
ob = bpy.data.objects.new("Card", me)
bpy.context.scene.collection.objects.link(ob)

# UVs by face direction
uv = me.uv_layers.new(name="UVMap")
EDGE_UV = (0.5 + 2 / 1024, 1 - 2 / 820)
for poly in me.polygons:
    ny = poly.normal.y
    for li in poly.loop_indices:
        v = me.vertices[me.loops[li].vertex_index].co
        if ny > 0.9:
            uv.data[li].uv = ((0.5 - v.x / CARD_W) * 0.5, v.z / CARD_H + 0.5)          # seen from +Y, X runs right-to-left
        elif ny < -0.9:
            uv.data[li].uv = (0.5 + (v.x / CARD_W + 0.5) * 0.5, v.z / CARD_H + 0.5)
        else:
            uv.data[li].uv = EDGE_UV
for p in me.polygons: p.use_smooth = False
print("tris", sum(len(p.vertices) - 2 for p in me.polygons), "verts", len(me.vertices))

# export the texture-free mesh for Roblox
mat = bpy.data.materials.new("CardMat"); ob.data.materials.append(mat)
bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "Card.glb"), export_format='GLB', use_selection=True, export_apply=True, export_image_format='NONE')

# ---------------------------------------------------------------- preview: three textured cards in a fan + an edge close-up
def textured(kind):
    m = bpy.data.materials.new(kind); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    def img(name, cs):
        n = nt.nodes.new("ShaderNodeTexImage"); n.image = bpy.data.images.load(os.path.join(MAPS, f"{kind}_{name}.png")); n.image.colorspace_settings.name = cs; return n
    nt.links.new(img("Color", "sRGB").outputs["Color"], b.inputs["Base Color"])
    nt.links.new(img("Roughness", "Non-Color").outputs["Color"], b.inputs["Roughness"])
    nt.links.new(img("Metalness", "Non-Color").outputs["Color"], b.inputs["Metallic"])
    nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(img("Normal", "Non-Color").outputs["Color"], nm.inputs["Color"]); nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    return m

cards = []
for i, kind in enumerate(["hearts", "joker", "spades"]):
    c = ob.copy(); c.data = ob.data.copy(); bpy.context.scene.collection.objects.link(c)
    c.data.materials.clear(); c.data.materials.append(textured(kind))
    c.rotation_euler = (0, math.radians((i - 1) * -16), 0)
    c.location = (math.sin(math.radians((i - 1) * 16)) * 0.42, i * 0.02, -0.42 + math.cos(math.radians((i - 1) * 16)) * 0.42)
    cards.append(c)
ob.hide_render = True
sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = 64; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'Standard'
sc.render.resolution_x, sc.render.resolution_y = 1200, 900
world = bpy.data.worlds.new("W"); sc.world = world; world.use_nodes = True
world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.03, 0.025, 0.03, 1); world.node_tree.nodes["Background"].inputs["Strength"].default_value = 1
for name, loc, energy, size in (("Key", (1.5, 2.2, 1.6), 140, 1.2), ("Rim", (-1.8, -1.0, 1.4), 90, 1.0), ("Fill", (-1.2, 2.0, -0.4), 30, 2.0)):
    ld = bpy.data.lights.new(name, 'AREA'); ld.energy = energy; ld.size = size
    lo = bpy.data.objects.new(name, ld); lo.location = loc; sc.collection.objects.link(lo)
    d = Vector((0, 0, 0)) - Vector(loc); lo.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
cam_d = bpy.data.cameras.new("Cam"); cam = bpy.data.objects.new("Cam", cam_d); sc.collection.objects.link(cam); sc.camera = cam
def shot(path, loc, at, lens):
    cam.location = loc; cam_d.lens = lens
    cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = path; bpy.ops.render.render(write_still=True)
shot(os.path.join(HERE, "card_fan.png"), (0.15, 2.4, 0.25), (0, 0, 0.05), 50)
shot(os.path.join(HERE, "card_edge.png"), (0.55, 0.55, 0.62), (0.18, 0.0, 0.42), 70)
shot(os.path.join(HERE, "card_back.png"), (-0.2, -2.4, 0.2), (0, 0, 0.05), 50)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "Card.blend"))
print("done")
