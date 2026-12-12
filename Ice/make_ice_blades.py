# Ice Stomp v5: the ice as INDIVIDUAL crystal blades (one mesh object each), so the game can grow every blade out of
# the ground along its own axis. Opaque faceted crystals, collision-checked so no blade cuts into another.
#   blender -b --factory-startup -P make_ice_blades.py -- [preview.png]
# Coordinates: X = right, Y = forward (attack direction), Z = up; 1 unit = 1 stud; the stomp is at the origin.
# Exports IceBlades.glb (objects B001..Bnnn + Gem1..3) and ice_blades.json:
#   per blade, in Roblox axes (X right, Y up, -Z forward): centre (bbox), base point, axis (unit, base -> tip),
#   length, reveal (studs along the path), size class.
import bpy, bmesh, math, random, os, sys, json
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
PREVIEW = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1 else None
bpy.ops.wm.read_factory_settings(use_empty=True)
R = random.Random(5)
SIDES = 6
END = 34.0

def half_width(y):
    f = min(max(y / END, 0), 1)
    return 0.7 + 7.8 * f ** 1.05
def h_at(y):
    f = min(max(y / END, 0), 1)
    return 1.4 + 12.5 * f ** 1.45

def rot_of(s):
    return (Matrix.Rotation(math.radians(s["yaw"]), 3, "Z") @ Matrix.Rotation(math.radians(s["roll"]), 3, "Y")
            @ Matrix.Rotation(math.radians(-s["pitch"]), 3, "X"))

def crystal_geo(s, proxy=False):
    """Classic crystal: hexagonal prism body (slightly flattened), then a faceted point. Returns (rings, ts, tip)."""
    rnd = random.Random(s["seed"])
    rot = rot_of(s)
    h, rad, flat = s["height"], s["radius"], s["flat"]
    sink = 0.15 * h
    sh = s["shoulder"]
    ts = [0.0, sh * 0.5, sh, sh + (1 - sh) * 0.45]
    ws = [1.0, 0.97, 0.9, 0.5]
    if proxy:
        ts, ws = [0.2, sh * 0.5 + 0.1, sh, sh + (1 - sh) * 0.45], [0.98, 0.97, 0.9, 0.5]
    jit = [rnd.uniform(0.9, 1.1) for _ in range(SIDES)]
    spin = math.radians(s.get("spin", 0))
    ang = [k / SIDES * math.tau + math.pi / 2 + spin + rnd.uniform(-0.08, 0.08) for k in range(SIDES)]
    rings = []
    for t, w in zip(ts, ws):
        c = Vector((0, s["curve"] * h * t * t, t * h - sink))
        rings.append([s["base"] + rot @ (c + Vector((math.cos(a) * rad * flat * w * j, math.sin(a) * rad * w * j, 0)))
                      for a, j in zip(ang, jit)])
    tip = s["base"] + rot @ Vector((rad * s["asym"] * 0.3, s["curve"] * h + rad * s["asym"], h - sink))
    return rings, ts, tip

def build_crystal(bm, uv, s, proxy=False):
    rings, ts, tip = crystal_geo(s, proxy)
    vr = [[bm.verts.new(p) for p in r] for r in rings]
    vt = bm.verts.new(tip)
    def face(vs, uvs):
        try:
            f = bm.faces.new(vs)
        except ValueError:
            return
        if uv is not None:
            for l, c in zip(f.loops, uvs): l[uv].uv = c
    for j in range(len(vr) - 1):
        for k in range(SIDES):
            u0, u1 = k / SIDES + 0.002, (k + 1) / SIDES - 0.002
            face((vr[j][k], vr[j][(k + 1) % SIDES], vr[j + 1][(k + 1) % SIDES], vr[j + 1][k]),
                 ((u0, ts[j]), (u1, ts[j]), (u1, ts[j + 1]), (u0, ts[j + 1])))
    for k in range(SIDES):
        u0, u1 = k / SIDES + 0.002, (k + 1) / SIDES - 0.002
        face((vr[-1][k], vr[-1][(k + 1) % SIDES], vt), ((u0, ts[-1]), (u1, ts[-1]), ((u0 + u1) / 2, 1.0)))
    face(list(reversed(vr[0])), [(1 / 12, 0.02)] * SIDES)

placed = []
def bvh_of(s):
    bm = bmesh.new(); build_crystal(bm, None, s, proxy=True)
    tree = BVHTree.FromBMesh(bm)
    pts = [v.co.copy() for v in bm.verts]; bm.free()
    c = sum(pts, Vector()) / len(pts)
    return tree, c, max((p - c).length for p in pts)
def try_place(s0, tries=14, shrink=0.93, jitter=0.45):
    for k in range(tries):
        s = dict(s0)
        if k:
            s["base"] = s0["base"] + Vector((R.uniform(-jitter, jitter), R.uniform(-jitter, jitter), 0))
            s["yaw"] = s0["yaw"] + R.uniform(-10, 10); s["roll"] = s0["roll"] + R.uniform(-6, 6)
            s["height"] = s0["height"] * shrink ** k; s["radius"] = s0["radius"] * shrink ** k
        tree, c, r = bvh_of(s)
        if not any((c - c2).length < r + r2 and tree.overlap(t2) for t2, c2, r2 in placed):
            placed.append((tree, c, r)); return s
    return None

seed = [0]
def spec(x, y, h, rad, pitch, yaw, roll, kind, flat=0.62, curve=0.05, asym=0.12, shoulder=None):
    seed[0] += 1
    return dict(seed=seed[0], base=Vector((x, y, 0)), height=h, radius=rad, pitch=pitch, yaw=yaw, roll=roll, kind=kind,
                flat=flat, curve=curve, asym=asym, shoulder=shoulder if shoulder else R.uniform(0.5, 0.62))

# ---------- layout v6: natural crystal CLUSTERS ----------
# Real ice grows in clusters: several crystals bursting from one root and fanning out in different directions.
# Clusters sit along a gently wandering crack, alternate sides, and get bigger and wider with distance; the wave
# ends in one large radiating cluster scaled to the character (~13 studs), not a giant spike.
def dir_to_angles(d):
    d = d.normalized()
    return math.degrees(math.acos(max(-1, min(1, d.z)))), math.degrees(math.atan2(-d.x, d.y))

def cluster(root, size, n, lean, spread, kind_big, crown=False):
    """root: Vector on the ground; size: length of the dominant crystal; lean: cluster axis tilt forward (deg);
    spread: cone half-angle (deg). The dominant crystal goes first so the others fit around it."""
    out = []
    side = 1 if root.x >= 0 else -1
    cax = Vector((side * math.sin(math.radians(lean * 0.45)), math.sin(math.radians(lean)), 1)).normalized()
    for i in range(n):
        if i == 0:
            d = cax; k = 1.0
        else:
            az = (i - 1) / max(1, n - 1) * math.tau + R.uniform(-0.4, 0.4)
            el = math.radians(spread * R.uniform(0.55, 1.0))
            # tilt the cluster axis by el toward azimuth az
            ortho1 = cax.cross(Vector((0, 0, 1)) if abs(cax.z) < 0.99 else Vector((1, 0, 0))).normalized()
            ortho2 = cax.cross(ortho1).normalized()
            d = (cax * math.cos(el) + (ortho1 * math.cos(az) + ortho2 * math.sin(az)) * math.sin(el)).normalized()
            if d.z < 0.35:
                d = Vector((d.x, d.y, 0.35)).normalized()
            k = R.uniform(0.45, 0.82)
        h = size * k
        rad = h * (0.2 if i == 0 else R.uniform(0.17, 0.23))
        pitch, yaw = dir_to_angles(d)
        horiz = Vector((d.x, d.y, 0))
        base = root + (horiz.normalized() * rad * 0.7 if horiz.length > 1e-3 else Vector())
        kind = ("crown" if crown and i == 0 else ("big" if h > 6 else ("mid" if h > 2.5 else "small")))
        sp = spec(base.x, base.y, h, rad, pitch, yaw, 0, kind, flat=R.uniform(0.6, 0.75), curve=R.uniform(0.0, 0.08),
                  asym=R.uniform(0.05, 0.25), shoulder=R.uniform(0.5, 0.62))
        sp["spin"] = R.uniform(-25, 25)
        out.append(sp)
    return out

cands = []
# path: a gently wandering crack from just in front of the foot
def path_x(y): return 0.7 * math.sin(y * 0.23 + 0.6) + 0.35 * math.sin(y * 0.61)
# the end cluster first (it is the most important shape)
end_root = Vector((path_x(33), 33.0, 0))
cands += cluster(end_root, 13.0, 9, 22, 34, True, crown=True)
# side clusters flanking the end
for sx, sy, sz in [(-4.2, 31.0, 7.5), (4.4, 31.6, 7.0), (-6.8, 34.5, 4.2), (6.6, 34.0, 4.0)]:
    cands += cluster(Vector((path_x(sy) + sx, sy, 0)), sz, 5, 30, 40, True)
# the travelling wave: clusters every ~2-3.5 studs, alternating sides, growing
y, side = 2.2, 1
while y < 29.5:
    f = y / 33.0
    size = 1.6 + 7.0 * f ** 1.25
    off = side * R.uniform(0.25, 0.6) * (0.6 + 4.2 * f)
    n = 4 + int(round(3 * f)) + R.choice((0, 0, 1))
    cands += cluster(Vector((path_x(y) + off, y, 0)), size * R.uniform(0.9, 1.1), n, R.uniform(18, 30), R.uniform(30, 42), f > 0.5)
    # a smaller companion cluster on the other side once the wave is wide enough
    if f > 0.12 and R.random() < 0.9:
        cands += cluster(Vector((path_x(y) - side * R.uniform(0.9, 1.3) * (0.6 + 4.2 * f), y + R.uniform(0.4, 1.2), 0)),
                         size * R.uniform(0.5, 0.7), 3, R.uniform(24, 36), 40, False)
    y += 1.35 + 1.0 * f + R.uniform(-0.2, 0.2)
    side = -side
specs = []
for sp in cands:
    got = try_place(sp, tries=10, shrink=0.92, jitter=0.25)
    if got: specs.append(got)
n_main = len(specs)
# a few loose shards lying around the clusters (broken pieces on the ground, not a carpet)
for k in range(60):
    y = R.uniform(2, 36); f = min(y / 33.0, 1)
    x = path_x(y) + R.uniform(-1, 1) * (1.0 + 5.5 * f)
    h = R.uniform(0.7, 1.4) + 1.2 * f
    got = try_place(spec(x, y, h, h * 0.3, R.uniform(64, 78), R.uniform(-180, 180), 0, "small", flat=0.7),
                    tries=4, shrink=0.88, jitter=0.4)
    if got: specs.append(got)
print("CRYSTALS main", n_main, "crust", len(specs) - n_main)

# ---------- build objects ----------
def to_rbx(v): return [v.x, v.z, -v.y]
specs.sort(key=lambda s: s["base"].y)
objs, man = [], {"blades": {}}
for i, s in enumerate(specs):
    name = "B%03d" % (i + 1)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    build_crystal(bm, uv, s)
    for f in bm.faces: f.smooth = False
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob); objs.append(ob)
    vs = [v.co for v in me.vertices]
    mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    axis = rot_of(s) @ Vector((0, s["curve"] * 0.5, 1)); axis.normalize()
    man["blades"][name] = {"centre": to_rbx((mn + mx) / 2), "base": to_rbx(s["base"]), "axis": to_rbx(axis),
                           "len": s["height"], "reveal": s["base"].y, "kind": s["kind"]}
# gems: crystal bipyramids, same material
for g, (sides, ln, wd) in enumerate([(6, 1.0, 0.3), (5, 0.8, 0.28), (4, 1.2, 0.28)]):
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    ring = [bm.verts.new((math.cos(a) * wd, math.sin(a) * wd * 0.8, 0)) for a in [k / sides * math.tau for k in range(sides)]]
    top, bot = bm.verts.new((0, 0, ln * 0.62)), bm.verts.new((0, 0, -ln * 0.38))
    for k in range(sides):
        u0, u1 = (k % 6) / 6 + 0.01, (k % 6 + 1) / 6 - 0.01
        for vs_, uvs in (((ring[k], ring[(k + 1) % sides], top), ((u0, 0.6), (u1, 0.6), ((u0 + u1) / 2, 1))),
                         ((ring[(k + 1) % sides], ring[k], bot), ((u1, 0.6), (u0, 0.6), ((u0 + u1) / 2, 0.3)))):
            f = bm.faces.new(vs_)
            for l, c in zip(f.loops, uvs): l[uv].uv = c
    for f in bm.faces: f.smooth = False
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Gem%d" % (g + 1)); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(me.name, me); bpy.context.collection.objects.link(ob); objs.append(ob)
    ob.location = (20 + g * 2, -6, 0)

bpy.ops.object.select_all(action="DESELECT")
for o in objs: o.select_set(True)
bpy.context.view_layer.objects.active = objs[0]
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "IceBlades.glb"), export_format="GLB", use_selection=True,
                          export_apply=True, export_yup=True)
json.dump(man, open(os.path.join(HERE, "ice_blades.json"), "w"), indent=0)
print("EXPORTED IceBlades objects", len(objs), "tris", sum(len(p.vertices) - 2 for o in objs for p in o.data.polygons))

if PREVIEW:
    scn = bpy.context.scene
    def img(n, nc=False):
        i = bpy.data.images.load(os.path.join(HERE, n))
        if nc: i.colorspace_settings.name = "Non-Color"
        return i
    m = bpy.data.materials.new("Crystal"); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    tc = nt.nodes.new("ShaderNodeTexImage"); tc.image = img("crystal_color.png")
    te = nt.nodes.new("ShaderNodeTexImage"); te.image = img("crystal_emissive.png", True)
    tr = nt.nodes.new("ShaderNodeTexImage"); tr.image = img("crystal_rough.png", True)
    nt.links.new(tc.outputs["Color"], b.inputs["Base Color"]); nt.links.new(tr.outputs["Color"], b.inputs["Roughness"])
    nt.links.new(tc.outputs["Color"], b.inputs["Emission Color"])
    mul = nt.nodes.new("ShaderNodeMath"); mul.operation = "MULTIPLY"; mul.inputs[1].default_value = 1.4
    nt.links.new(te.outputs["Color"], mul.inputs[0]); nt.links.new(mul.outputs[0], b.inputs["Emission Strength"])
    for o in objs: o.data.materials.append(m)
    bpy.ops.mesh.primitive_plane_add(size=300, location=(0, 20, 0))
    gm = bpy.data.materials.new("G"); gm.use_nodes = True
    gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.12, 0.12, 0.13, 1)
    bpy.context.object.data.materials.append(gm)
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); scn.collection.objects.link(sun)
    sun.data.energy = 3; sun.rotation_euler = (math.radians(50), 0, math.radians(-50))
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scn.collection.objects.link(cam); scn.camera = cam
    cam.data.lens = 28
    cam.location = Vector((1.5, -11, 7.5)); cam.rotation_euler = (Vector((0, 16, 3)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scn.world = bpy.data.worlds.new("W"); scn.world.use_nodes = True
    scn.world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.35, 0.3, 0.25, 1)
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    scn.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in engines else "BLENDER_EEVEE_NEXT"
    scn.render.resolution_x, scn.render.resolution_y = 1100, 620
    scn.view_settings.view_transform = "Standard"
    scn.render.filepath = PREVIEW
    bpy.ops.render.render(write_still=True)
    cam.location = Vector((-32, 2, 8)); cam.rotation_euler = (Vector((0, 20, 6)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scn.render.filepath = PREVIEW.replace(".png", "_side.png"); bpy.ops.render.render(write_still=True)
    print("PREVIEW")
