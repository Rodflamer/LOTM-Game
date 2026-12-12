# Study an FBX gauntlet: import, report structure + stats, apply its PBR texture set, render 4 views.
#   blender -b --factory-startup -P study_fbx.py -- <fbx> <texdir> <outprefix>
import bpy, sys, os, math, json, bmesh
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
FBX, TEX, OUT = argv[0], argv[1], argv[2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=FBX)

rep = {"objects": []}
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
allmin, allmax = Vector((1e9,) * 3), Vector((-1e9,) * 3)
for o in meshes:
    me = o.data
    bm = bmesh.new(); bm.from_mesh(me)
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    quads = sum(1 for f in bm.faces if len(f.verts) == 4)
    ngons = sum(1 for f in bm.faces if len(f.verts) > 4)
    sharp = sum(1 for e in bm.edges if not e.smooth)
    seams = sum(1 for e in bm.edges if e.seam)
    bm.free()
    ws = [o.matrix_world @ Vector(c) for c in o.bound_box]
    mn = Vector((min(v.x for v in ws), min(v.y for v in ws), min(v.z for v in ws)))
    mx = Vector((max(v.x for v in ws), max(v.y for v in ws), max(v.z for v in ws)))
    allmin = Vector(map(min, allmin, mn)); allmax = Vector(map(max, allmax, mx))
    rep["objects"].append({"name": o.name, "parent": o.parent.name if o.parent else None, "verts": len(me.vertices),
        "faces": len(me.polygons), "tris": tris, "quads": quads, "ngons": ngons, "sharp_edges": sharp, "seams": seams,
        "uv_layers": [u.name for u in me.uv_layers], "materials": [m.name for m in me.materials if m],
        "modifiers": [m.type for m in o.modifiers], "size": [round(x, 3) for x in (mx - mn)],
        "smooth_faces": sum(1 for p in me.polygons if p.use_smooth)})
rep["total_tris"] = sum(o["tris"] for o in rep["objects"])
rep["bbox"] = [round(x, 3) for x in (allmax - allmin)]
rep["other"] = [(o.name, o.type) for o in bpy.context.scene.objects if o.type != "MESH"]
rep["textures"] = {}
for f in sorted(os.listdir(TEX)):
    im = bpy.data.images.load(os.path.join(TEX, f))
    rep["textures"][f] = list(im.size)

# apply the PBR set to each material by name prefix match
def find(matname, kind):
    import re
    matname = re.sub(r"\.\d+$", "", matname).replace(" ", "_")
    best = None
    for f in os.listdir(TEX):
        base = f.rsplit("_", 1)[0]
        if f.endswith("_" + kind + ".png") and f.lower().endswith(("_" + matname + "_" + kind + ".png").lower()):
            best = f
    if not best:
        cands = [f for f in os.listdir(TEX) if f.endswith(kind + ".png")]
        if len(cands) == 1: best = cands[0]
    return best and os.path.join(TEX, best)
for m in bpy.data.materials:
    m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial"); bs = nt.nodes.new("ShaderNodeBsdfPrincipled")
    nt.links.new(bs.outputs[0], out.inputs[0])
    used = {}
    for kind, sock, col in (("BaseColor", "Base Color", True), ("Metallic", "Metallic", False), ("Roughness", "Roughness", False), ("Emissive", "Emission Color", True)):
        p = find(m.name, kind)
        if p:
            t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(p, check_existing=True)
            if not col: t.image.colorspace_settings.name = "Non-Color"
            nt.links.new(t.outputs[0], bs.inputs[sock]); used[kind] = os.path.basename(p)
            if kind == "Emissive": bs.inputs["Emission Strength"].default_value = 2.0
    p = find(m.name, "Normal")
    if p:
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(p, check_existing=True); t.image.colorspace_settings.name = "Non-Color"
        nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(t.outputs[0], nm.inputs["Color"]); nt.links.new(nm.outputs[0], bs.inputs["Normal"]); used["Normal"] = os.path.basename(p)
    rep.setdefault("material_maps", {})[m.name] = used

# render: 4 views around the bbox
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"
sc.render.resolution_x, sc.render.resolution_y = 900, 900
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.05, 0.05, 0.06, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.6
for i, (rot, e) in enumerate(((50, 3.0), (-40, 1.5), (160, 2.0))):
    ld = bpy.data.lights.new("L%d" % i, "AREA"); ld.energy = e * 400; ld.size = 3
    lo = bpy.data.objects.new("L%d" % i, ld); sc.collection.objects.link(lo)
    r = (allmax - allmin).length * 1.6
    c = (allmax + allmin) / 2
    a = math.radians(rot)
    lo.location = c + Vector((math.cos(a) * r, math.sin(a) * r, r * 0.6))
    lo.rotation_euler = (c - lo.location).to_track_quat("-Z", "Y").to_euler()
cd = bpy.data.cameras.new("C"); cam = bpy.data.objects.new("C", cd); sc.collection.objects.link(cam); sc.camera = cam
c = (allmax + allmin) / 2; r = (allmax - allmin).length
cd.lens = 60
for name, d in (("front", (0, -1, 0.25)), ("side", (1, 0, 0.2)), ("back", (0, 1, 0.3)), ("34", (0.8, -0.8, 0.5))):
    dv = Vector(d).normalized()
    cam.location = c + dv * r * 1.55
    cam.rotation_euler = (c - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = OUT + "_" + name + ".png"
    bpy.ops.render.render(write_still=True)
# wireframe-ish view: flat shading with wire overlay via workbench
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "SINGLE"; sc.display.shading.show_object_outline = False
for o in meshes:
    mod = o.modifiers.new("W", "WIREFRAME"); mod.thickness = r * 0.0015; mod.use_replace = False
cam.location = c + Vector((0.8, -0.8, 0.5)).normalized() * r * 1.55
cam.rotation_euler = (c - cam.location).to_track_quat("-Z", "Y").to_euler()
sc.render.filepath = OUT + "_wire.png"; bpy.ops.render.render(write_still=True)
open(OUT + "_report.json", "w").write(json.dumps(rep, indent=1))
print("DONE", rep["total_tris"])
