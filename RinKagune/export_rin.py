"""blender -b RinKagune.blend -P export_rin.py : game UVs, root bake, skinned GLB, offsets for KaguneMotion"""
import bpy, math, os, json
from mathutils import Vector as V, Matrix as M
HERE = os.path.dirname(os.path.abspath(__file__)); S = bpy.context.scene; VL = bpy.context.view_layer; os.makedirs(os.path.join(HERE, "export"), exist_ok=True)
S.render.engine = "CYCLES"; S.cycles.samples = 24; S.cycles.use_denoising = False
N = ["UR", "UL", "LR", "LL"]; OB = {n: bpy.data.objects[n] for n in N}; AR = {n: bpy.data.objects[n + "_Rig"] for n in N}; LEN = {"U": 6.6, "L": 5.2}; SPLIT, PAD = .45, .008
def only(*o):
    bpy.ops.object.select_all(action="DESELECT")
    for x in o: x.select_set(True)
    VL.objects.active = o[0]
for n in N:
    for pb in AR[n].pose.bones: pb.matrix_basis = M()
VL.update(); OUT = {}
for n in N:
    me = OB[n].data; uv = me.uv_layers["UVMap"].data
    for p in me.polygons:
        if len(p.vertices) > 4:
            s = 0 if p.center.z < 1 else 1
            for li in p.loop_indices: uv[li].uv = (.25 if s == 0 else .75, PAD if s == 0 else 1 - PAD)
            continue
        vs = [uv[li].uv.y for li in p.loop_indices]; left = max(vs) <= SPLIT + 1e-4
        for li in p.loop_indices:
            u, s = uv[li].uv; v = s / SPLIT if left else (s - SPLIT) / (1 - SPLIT)
            uv[li].uv = ((0 if left else .5) + .5 * (2 * PAD + u * (1 - 4 * PAD)), PAD + v * (1 - 2 * PAD))
    for a in [a.name for a in me.attributes if a.name in ("mask", "s", "rigid")]: me.attributes.remove(me.attributes[a])
    c = [(min(v.co[k] for v in me.vertices) + max(v.co[k] for v in me.vertices)) / 2 for k in range(3)]; OUT[n] = [round(c[0], 5), round(-c[2], 5), round(-c[1], 5)]
root = bpy.data.objects["Root"]; only(root); bpy.ops.object.convert(target="MESH")
import bmesh
bm = bmesh.new(); bm.from_mesh(root.data); cut = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, -.5 + .26, 0), plane_no=(0, 1, 0), clear_outer=True)   # nothing deep inside the body
bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=0); bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4]); print("EXP root open", sum(1 for e in bm.edges if len(e.link_faces) != 2), "faces", len(bm.faces)); bm.to_mesh(root.data); bm.free()
for p in root.data.polygons: p.use_smooth = True
root.data.uv_layers.new(name="UVMap"); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=.008); bpy.ops.object.mode_set(mode="OBJECT")
m = bpy.data.materials["Flesh"]; nt = m.node_tree; bs = nt.nodes["Principled BSDF"]; out = next(x for x in nt.nodes if x.type == "OUTPUT_MATERIAL"); e = nt.nodes.new("ShaderNodeEmission"); t = nt.nodes.new("ShaderNodeTexImage"); nt.nodes.active = t; T = {}
for o in S.objects: o.hide_render = o != root
for k in ("Color", "Normal"):
    im = bpy.data.images.new("R" + k, 512, 512); im.colorspace_settings.name = "sRGB" if k == "Color" else "Non-Color"; t.image = im
    if k == "Color": nt.links.new(bs.inputs["Base Color"].links[0].from_socket, e.inputs[0]); nt.links.new(e.outputs[0], out.inputs[0])
    else: nt.links.new(bs.outputs[0], out.inputs[0])
    bpy.ops.object.bake(type="NORMAL" if k == "Normal" else "EMIT", use_clear=True, margin=8); im.filepath_raw = os.path.join(HERE, "textures", "Rin_Root_%s.png" % k); im.file_format = "PNG"; im.save(); T[k] = im
def mat(name, c, nn, r):
    m = bpy.data.materials.new(name); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links; b = n["Principled BSDF"]
    def tx(im, data):
        x = n.new("ShaderNodeTexImage"); x.image = im
        if data: im.colorspace_settings.name = "Non-Color"
        return x.outputs[0]
    l.new(tx(c, 0), b.inputs["Base Color"]); q = n.new("ShaderNodeNormalMap"); l.new(tx(nn, 1), q.inputs["Color"]); l.new(q.outputs[0], b.inputs["Normal"])
    if r: l.new(tx(r, 1), b.inputs["Roughness"])
    else: b.inputs["Roughness"].default_value = .4
    return m
ld = lambda k: bpy.data.images.load(os.path.join(HERE, "textures", "Rin_%s.png" % k)); MT = mat("Rin_Tendril", ld("Color"), ld("Normal"), ld("Rough")); MR = mat("Rin_Root", T["Color"], T["Normal"], None)
for n in N: OB[n].data.materials.clear(); OB[n].data.materials.append(MT); OB[n].hide_render = False
root.data.materials.clear(); root.data.materials.append(MR)
BACK, GZ = -.5, -.54; root.data.transform(M.Translation((0, -BACK, -GZ)))
c = [(min(v.co[k] for v in root.data.vertices) + max(v.co[k] for v in root.data.vertices)) / 2 for k in range(3)]; OUT["ROOT"] = [round(c[0], 5), round(c[2], 5), round(-c[1], 5)]
for i, n in enumerate(N): AR[n].location = (3 + i * 2.5, 0, 0)
VL.update(); only(root, *[OB[n] for n in N], *[AR[n] for n in N])
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "export", "RinKagune1.glb"), export_format="GLB", use_selection=True, export_apply=False, export_yup=True, export_skins=True, export_animations=False, export_tangents=True, export_influence_nb=4)
json.dump(OUT, open(os.path.join(HERE, "export", "offsets.json"), "w")); print("EXP", OUT, {o.name: [round(x, 3) for x in o.dimensions] for o in [root] + list(OB.values())})
