# Ice spike meshes for the Ice Stomp attack: three faceted crystal spikes with cylindrical UVs
# (U = around the spike, one 1/6 band per facet; V = base -> tip) so a single ice texture maps the same on all.
#   blender -b --factory-startup -P make_ice.py -- <preview.png>
# Exports IceSpikeA/B/C.glb next to this file (unit-ish size, base at the origin, pointing +Z / Roblox +Y).
import bpy, bmesh, math, random, os, sys
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
PREVIEW = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else None
bpy.ops.wm.read_factory_settings(use_empty=True)
SIDES = 6

def spike(name, height, radius, rings, lean, seed, bulge=1.0):
    """A faceted hexagonal crystal: wide base, a slight belly, then a long sharp taper; leans along +Y (forward)."""
    rnd = random.Random(seed)
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    offsets = [rnd.uniform(-0.12, 0.12) for _ in range(SIDES)]          # uneven facet widths
    ring_verts = []
    for r_i, t in enumerate(rings):                                      # t = 0..1 up the height (tip handled separately)
        prof = (1 - t) ** 1.15 * (1 + 0.25 * bulge * math.sin(math.pi * min(t * 1.6, 1)))
        ring = []
        for s in range(SIDES):
            a = (s + offsets[s]) / SIDES * math.tau
            rr = radius * prof * rnd.uniform(0.85, 1.12)
            ring.append(bm.verts.new((math.cos(a) * rr, math.sin(a) * rr * 0.5 + lean * t * height, t * height)))
        ring_verts.append(ring)
    tip = bm.verts.new((rnd.uniform(-0.05, 0.05) * radius, lean * height, height))
    for j in range(len(rings) - 1):
        for s in range(SIDES):
            a, b = ring_verts[j][s], ring_verts[j][(s + 1) % SIDES]
            c, d = ring_verts[j + 1][(s + 1) % SIDES], ring_verts[j + 1][s]
            f = bm.faces.new((a, b, c, d))
            for loop, (u, v) in zip(f.loops, ((s, rings[j]), (s + 1, rings[j]), (s + 1, rings[j + 1]), (s, rings[j + 1]))):
                loop[uv].uv = (u / SIDES, v)
    for s in range(SIDES):
        f = bm.faces.new((ring_verts[-1][s], ring_verts[-1][(s + 1) % SIDES], tip))
        for loop, (u, v) in zip(f.loops, ((s, rings[-1]), (s + 1, rings[-1]), (s + 0.5, 1.0))):
            loop[uv].uv = (u / SIDES, v)
    base = bm.faces.new(list(reversed(ring_verts[0])))
    for loop in base.loops: loop[uv].uv = (0.5, 0.0)
    for f in bm.faces: f.smooth = False
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    return ob

objs = [
    spike("IceSpikeA", 4.0, 0.55, [0, 0.18, 0.45, 0.72], 0.18, 3),               # slim
    spike("IceSpikeB", 4.0, 0.85, [0, 0.12, 0.35, 0.62, 0.82], 0.10, 8, 1.2),    # medium, chunkier
    spike("IceSpikeC", 4.0, 1.0, [0, 0.10, 0.28, 0.5, 0.74], 0.05, 21, 1.4),    # wide crystal (for the end cluster)
]
for ob in objs:
    bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, ob.name + ".glb"), export_format="GLB",
                              use_selection=True, export_apply=True, export_yup=True)
    print("EXPORTED", ob.name, "tris", sum(len(p.vertices) - 2 for p in ob.data.polygons), "dims", [round(d, 2) for d in ob.dimensions])

if PREVIEW:
    scn = bpy.context.scene
    mat = bpy.data.materials.new("Ice"); mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]; bsdf.inputs["Base Color"].default_value = (0.4, 0.7, 1, 1)
    for i, ob in enumerate(objs):
        ob.data.materials.append(mat); ob.location = ((i - 1) * 3.5, 0, 0)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scn.collection.objects.link(cam); scn.camera = cam
    cam.location = Vector((3, -11, 4)); cam.rotation_euler = (Vector((0, 0, 2)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); scn.collection.objects.link(sun)
    sun.data.energy = 3; sun.rotation_euler = (math.radians(45), 0, math.radians(30))
    scn.world = bpy.data.worlds.new("W"); scn.world.color = (0.05, 0.06, 0.14)
    scn.render.engine = "BLENDER_WORKBENCH"; scn.render.resolution_x, scn.render.resolution_y = 800, 450
    scn.render.filepath = PREVIEW
    bpy.ops.render.render(write_still=True)
