"""blender -b -P render_game.py : re-imports the exported GLBs (what Roblox gets), checks them and renders them on an R15 body"""
import bpy, bmesh, math, os, json
from mathutils import Vector as V, Matrix as M
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene
G = {}
for t in "RL":
    before = set(S.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "export", "ShockRam_%s.glb" % t))
    G[t] = [o for o in S.objects if o not in before and o.type == "MESH"]
    tris = bad = nouv = 0
    for o in G[t]:
        bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
        tris += len(bm.faces); bad += sum(1 for e in bm.edges if len(e.link_faces) == 1); nouv += 0 if o.data.uv_layers else 1
        bm.free()
    print("CHK", t, len(G[t]), "pieces", tris, "tris, open edges", bad, "without UV", nouv, "images", len(bpy.data.images))
JS = json.load(open(os.path.join(HERE, "export", "joints_r15.json")))
def b(r): return V((r[0], -r[2], r[1]))
def get(n): return next(o for o in G["R"] if o.name.split(".")[0] == "R_" + n)
def tree(os_, mt):
    v, f = [], []
    for o in os_:
        n = len(v); v += [mt @ o.matrix_world @ x.co for x in o.data.vertices]; f += [[n + i for i in p.vertices] for p in o.data.polygons]
    return BVHTree.FromPolygons(v, f)
bpy.context.view_layer.update()
D = M.Translation(b(JS["Drum"]["pivot"])); AXV = b(JS["Drum"]["axis"]); st = JS["Rams"]["stroke"]; DR = b(JS["Rams"]["direction"])
mv = ["Drum", "Ram1", "Ram2", "Ram3"]; rest = {o.name: tree([o], M()) for o in G["R"] if o.name.split(".")[0][2:] not in mv}; hit = {}
for s in range(21):
    t = s / 20; R = D @ M.Rotation(math.radians(60) * t, 4, AXV) @ D.inverted()
    for m in mv:
        w = tree([get(m)], M.Translation(DR * (0 if m == "Drum" else st * t)) @ R)
        for n, q in rest.items():
            if w.overlap(q): hit[(m, n)] = hit.get((m, n), 0) + 1
print("CHK clearance", hit or "no contact in 21 steps")
# R15 body from the measured rest sizes
pm = bpy.data.materials.new("body"); pm.use_nodes = True; pm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.16, .18, .22, 1); pm.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = .7
body = {}
for n, p in json.load(open(os.path.join(HERE, "..", "Rigs", "r15_rest.json")))["parts"].items():
    if n == "HumanoidRootPart": continue
    bpy.ops.mesh.primitive_cube_add(size=1, location=b(p["pos"])); o = bpy.context.object; o.name = n
    o.scale = (p["size"][0], p["size"][2], p["size"][1]); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    m = o.modifiers.new("b", "BEVEL"); m.width = .12; m.segments = 4; o.data.materials.append(pm); body[n] = o
    for f in o.data.polygons: f.use_smooth = True
    if n in ("RightLowerArm", "RightHand", "LeftLowerArm", "LeftHand"): o.hide_render = True
# glow (Roblox gets this from the emissive mask)
for m in bpy.data.materials:
    for k in ("Arm", "Hand"):
        if m.name.startswith("ShockRam_" + k):
            n, l = m.node_tree.nodes, m.node_tree.links; t = n.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(HERE, "textures", "ShockRam_%s_Emit.png" % k)); t.image.colorspace_settings.name = "Non-Color"
            bs = n["Principled BSDF"]; mx = n.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.inputs["A"].default_value = (0, 0, 0, 1); mx.inputs["B"].default_value = (.16, .045, .95, 1)
            l.new(t.outputs[0], mx.inputs["Factor"]); l.new(mx.outputs["Result"], bs.inputs["Emission Color"]); bs.inputs["Emission Strength"].default_value = 2.6
S.render.engine = "CYCLES"; S.cycles.samples = 64; S.cycles.use_denoising = True
try:
    p = bpy.context.preferences.addons["cycles"].preferences; p.compute_device_type = "OPTIX"; p.get_devices()
    for d in p.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
S.render.resolution_x, S.render.resolution_y = 1280, 960; S.view_settings.view_transform = "AgX"; S.view_settings.look = "AgX - Medium High Contrast"
w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.20, .22, .26, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .6
def light(loc, e, size):
    d = bpy.data.lights.new("l", "AREA"); d.energy = e; d.size = size; o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc
    o.rotation_euler = (V((.6, 0, -.6)) - V(loc)).to_track_quat("-Z", "Y").to_euler()
light((5, 6, 4), 520, 3); light((-5, 5, 3), 300, 4); light((3, -6, 4), 420, 3); light((6, -1, 0), 220, 3); light((0, 3, -6), 160, 4)
cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C
def shot(name, loc, tgt, lens, ext=0):
    R = D @ M.Rotation(math.radians(60) * ext, 4, AXV) @ D.inverted(); old = {}
    for m in mv:
        o = get(m); old[m] = o.matrix_world.copy(); o.matrix_world = M.Translation(DR * (0 if m == "Drum" else st * ext)) @ R @ o.matrix_world
    cam.lens = lens; C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler()
    S.render.filepath = os.path.join(HERE, "renders", name + ".png"); bpy.ops.render.render(write_still=True)
    for m in mv: get(m).matrix_world = old[m]
c = V((1.6, -.25, -.95))                                # Blender +Y is the character's front
shot("g_front", V((0, 13, .6)), V((0, 0, -.25)), 70); shot("g_back", V((4.5, -12, 1.6)), V((.2, 0, -.3)), 70)
shot("g_arm", c + V((6, -1.2, 1.0)), c, 85); shot("g_arm34", c + V((4.2, 4.2, 1.2)), c, 85); shot("g_ram", c + V((5.2, -3.6, -.6)), c + V((0, 0, -.25)), 80, 1)
shot("g_rear", c + V((1.5, -6, .6)), c, 85)
