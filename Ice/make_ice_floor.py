# Ice Stomp v7: the FROZEN FLOOR under the ice - cracked ice plates covering the ground the wave passed over.
#   blender -b --factory-startup -P make_ice_floor.py -- [preview.png]
# Same coordinates as make_ice_blades.py (X right, Y forward, Z up, stomp at the origin, 1 unit = 1 stud, unscaled).
# A jittered hex grid whose shared corners are jittered consistently gives irregular plates that fit together; each
# plate is shrunk a little toward its centre so thin dark cracks show between them. Plates are kept inside the
# footprint of the ice (a disc around the foot + the widening path), with a ragged edge.
# Exports IceFloor.glb (objects F001..Fnnn, one per plate) + ice_floor.json (centre in Roblox axes, reveal studs).
import bpy, bmesh, math, random, os, sys, json
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
PREVIEW = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1 else None
bpy.ops.wm.read_factory_settings(use_empty=True)
R = random.Random(9)
HEX = 1.45          # plate radius (studs, before the in-game scale)
GAP = 0.035         # crack width between plates
TEX = 9.0           # studs per texture repeat on the top faces

def path_x(y): return 0.7 * math.sin(y * 0.23 + 0.6) + 0.35 * math.sin(y * 0.61)   # same crack as the blades
def half_w(y):
    f = min(max(y / 33.0, 0), 1)
    return 1.7 + 7.0 * f ** 1.05

def inside(x, y, margin):
    if math.hypot(x, y) < 3.6 + margin: return True                                 # the patch around the foot
    if -0.5 < y < 39 + margin * 2:
        hw = half_w(y) * (1 if y < 34 else max(0.2, (39 - y) / 5))
        return abs(x - path_x(y)) < hw + margin
    return False

def jitter(p):
    k = (round(p.x * 10), round(p.y * 10))
    rr = random.Random(hash(k) & 0xffffffff)
    return Vector((p.x + rr.uniform(-0.38, 0.38) * HEX, p.y + rr.uniform(-0.38, 0.38) * HEX, 0))

objs, man = [], {"plates": {}}
w = math.sqrt(3) * HEX
cells = []
for q in range(-14, 15):
    for rr_ in range(-6, 34):
        cx = w * (q + 0.5 * (rr_ % 2)); cy = 1.5 * HEX * rr_
        if inside(cx, cy, R.uniform(-1.0, 0.6)):
            cells.append(Vector((cx, cy, 0)))
cells.sort(key=lambda v: v.y)
for i, cen in enumerate(cells):
    corners = [jitter(cen + Vector((math.cos(math.radians(30 + 60 * k)) * HEX, math.sin(math.radians(30 + 60 * k)) * HEX, 0)))
               for k in range(6)]
    mid = sum(corners, Vector()) / 6
    corners = [mid + (c - mid) * (1 - GAP / HEX * 2) for c in corners]
    top_z = R.uniform(0.06, 0.11)
    tilt = Vector((R.uniform(-0.015, 0.015), R.uniform(-0.015, 0.015), 0))
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    tv = [bm.verts.new((c.x, c.y, top_z + tilt.dot(c - mid) + R.uniform(-0.02, 0.02))) for c in corners]
    cv = bm.verts.new((mid.x, mid.y, top_z + R.uniform(0.01, 0.035)))           # slightly domed centre = facets
    bv = [bm.verts.new((c.x, c.y, -0.1)) for c in corners]
    def tuv(v): return (v.co.x / TEX, v.co.y / TEX)
    for k in range(6):
        f = bm.faces.new((tv[k], tv[(k + 1) % 6], cv))
        for l in f.loops: l[uv].uv = tuv(l.vert)
        s = bm.faces.new((bv[k], bv[(k + 1) % 6], tv[(k + 1) % 6], tv[k]))
        for l in s.loops: l[uv].uv = (l.vert.co.x / TEX, (l.vert.co.y + l.vert.co.z) / TEX)
    for f in bm.faces: f.smooth = False
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    name = "F%03d" % (i + 1)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob); objs.append(ob)
    vs = [v.co for v in me.vertices]
    mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    c = (mn + mx) / 2
    man["plates"][name] = {"centre": [c.x, c.z, -c.y], "reveal": max(0.0, mid.y if abs(mid.x) < 4 or mid.y > 3 else mid.length)}

bpy.ops.object.select_all(action="DESELECT")
for o in objs: o.select_set(True)
bpy.context.view_layer.objects.active = objs[0]
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "IceFloor.glb"), export_format="GLB", use_selection=True,
                          export_apply=True, export_yup=True)
json.dump(man, open(os.path.join(HERE, "ice_floor.json"), "w"), indent=0)
print("EXPORTED IceFloor plates", len(objs), "tris", sum(len(p.vertices) - 2 for o in objs for p in o.data.polygons))

if PREVIEW:
    scn = bpy.context.scene
    def img(n, nc=False):
        i = bpy.data.images.load(os.path.join(HERE, n))
        if nc: i.colorspace_settings.name = "Non-Color"
        return i
    def mat(name, color, emis, rough):
        m = bpy.data.materials.new(name); m.use_nodes = True
        nt = m.node_tree; b = nt.nodes["Principled BSDF"]
        tc = nt.nodes.new("ShaderNodeTexImage"); tc.image = img(color)
        te = nt.nodes.new("ShaderNodeTexImage"); te.image = img(emis, True)
        nt.links.new(tc.outputs["Color"], b.inputs["Base Color"]); nt.links.new(tc.outputs["Color"], b.inputs["Emission Color"])
        nt.links.new(te.outputs["Color"], b.inputs["Emission Strength"]); b.inputs["Roughness"].default_value = rough
        return m
    fm = mat("Floor", "frozen_floor.png", "frozen_floor_emissive.png", 0.15)
    for o in objs: o.data.materials.append(fm)
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "IceBlades.glb"))
    cm = mat("Crystal", "crystal_color.png", "crystal_emissive.png", 0.15)
    for o in set(bpy.data.objects) - before:
        if o.type == "MESH":
            if o.name.startswith("Gem"): o.hide_render = True
            o.data.materials.clear(); o.data.materials.append(cm)
    bpy.ops.mesh.primitive_plane_add(size=300, location=(0, 20, -0.02))
    gm = bpy.data.materials.new("G"); gm.use_nodes = True
    gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.1, 0.1, 0.11, 1)
    bpy.context.object.data.materials.append(gm)
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); scn.collection.objects.link(sun)
    sun.data.energy = 3; sun.rotation_euler = (math.radians(50), 0, math.radians(-50))
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scn.collection.objects.link(cam); scn.camera = cam
    cam.data.lens = 26
    cam.location = Vector((1.5, -11, 8.5)); cam.rotation_euler = (Vector((0, 15, 1)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scn.world = bpy.data.worlds.new("W"); scn.world.use_nodes = True
    scn.world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.35, 0.3, 0.25, 1)
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    scn.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in engines else "BLENDER_EEVEE_NEXT"
    scn.render.resolution_x, scn.render.resolution_y = 1100, 620
    scn.view_settings.view_transform = "Standard"
    scn.render.filepath = PREVIEW
    bpy.ops.render.render(write_still=True)
    print("PREVIEW")
