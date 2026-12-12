# Ice Stomp: the whole ice formation modelled in Blender.
#   blender -b --factory-startup -P make_ice_formation.py -- [preview.png]
# Coordinates: X = right, Y = forward (attack direction), Z = up; 1 unit = 1 stud; the stomp is at the origin.
#
# v4 (references: big glossy glass-ice blades leaning forward out of a snowy mound, loose ice chunks around it):
#  - FEWER, BIGGER blades: wide flat blades (flattened hexagon cross-section, sharp edges, smooth faces) that taper to a
#    point, in a hierarchy: spine of tall blades, flanks splaying outward, a crown of huge blades at the end.
#  - NO CLIPPING: every blade is tested against every blade already placed with a real triangle-intersection test
#    (BVHTree.overlap on the part above the mound). A blade that would cut into another is nudged / turned / shrunk
#    until it fits, or dropped, so blades pack tightly and touch but never pass through each other.
#  - NO GAPS: a snow mound runs under the whole ridge (it fans out with the ridge), and the fill pass keeps trying blades
#    until the spaces are full.
#  - Loose ice chunks scattered around the base (also collision-checked).
# Exports IceFormation.glb:
#   Seg01..Seg14, Crown   - ice (blades + chunks), cut into slices along Y so the game raises them as a travelling wave
#   SegNN_Snow            - the snow mound for each slice
#   Chunk1..3             - floating gems
# and ice_formation.json (bbox centres in Roblox axes + reveal distance per part).
import bpy, bmesh, math, random, os, sys, json
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
PREVIEW = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1 else None
bpy.ops.wm.read_factory_settings(use_empty=True)
R = random.Random(11)
L = 42.0              # ridge length (must match IceStompClient LENGTH)
SEG = 3.0             # slice length
END = 35.0            # where the ridge reaches full size

def half_width(y):
    f = min(max(y / END, 0), 1)
    return 0.8 + 8.2 * f ** 1.05

def h_at(y):
    f = min(max(y / END, 0), 1)
    return 1.6 + 14.0 * f ** 1.5

def mound_h(x, y):
    f = min(max(y / END, 0), 1)
    w = half_width(y) + 1.2
    u = min(abs(x) / w, 1)
    return (0.55 + 2.3 * f) * (1 - u * u) ** 0.7

# ---------------- blade geometry ----------------
SIDES = 6
def blade_points(spec, proxy=False):
    """Vertex rings + tip for one blade. proxy=True starts above the mound (used for the collision test)."""
    rnd = random.Random(spec["seed"])
    rot = Matrix.Rotation(math.radians(spec["yaw"]), 4, "Z") @ Matrix.Rotation(math.radians(spec["roll"]), 4, "Y") @ Matrix.Rotation(math.radians(-spec["pitch"]), 4, "X")
    h, rad, thick, curve, base = spec["height"], spec["radius"], spec["thick"], spec["curve"], spec["base"]
    sink = 0.12 * h
    ts = [0.0, 0.3, 0.58, 0.8]
    widths = [1.0, 0.94, 0.72, 0.42]
    if proxy:
        ts, widths = [0.22, 0.3, 0.58, 0.8], [0.97, 0.94, 0.72, 0.42]
    jit = [rnd.uniform(0.94, 1.06) for _ in range(SIDES)]
    rings = []
    for t, wk in zip(ts, widths):
        spine = Vector((0, curve * h * t * t, t * h - sink))
        ring = []
        for s in range(SIDES):
            a = s / SIDES * math.tau + math.pi / 2           # s = 0 and 3 are the two sharp edges (along Y)
            ring.append(base + rot @ (spine + Vector((math.cos(a) * rad * thick * wk * jit[s], math.sin(a) * rad * wk * jit[s], 0))))
        rings.append(ring)
    tip = base + rot @ Vector((0, curve * h + spec["asym"] * rad, h - sink))
    return ts, rings, tip

def add_blade(bm, uv, spec, proxy=False):
    ts, rings, tip = blade_points(spec, proxy)
    vr = [[bm.verts.new(p) for p in ring] for ring in rings]
    vt = bm.verts.new(tip)
    faces = []
    def face(vs, uvs):
        try:
            f = bm.faces.new(vs)
        except ValueError:
            return
        if uv is not None:
            for loop, c in zip(f.loops, uvs): loop[uv].uv = c
        faces.append(f)
    for j in range(len(vr) - 1):
        for s in range(SIDES):
            u0, u1 = s / SIDES, (s + 1) / SIDES
            face((vr[j][s], vr[j][(s + 1) % SIDES], vr[j + 1][(s + 1) % SIDES], vr[j + 1][s]),
                 ((u0, ts[j]), (u1, ts[j]), (u1, ts[j + 1]), (u0, ts[j + 1])))
    for s in range(SIDES):
        u0, u1 = s / SIDES, (s + 1) / SIDES
        face((vr[-1][s], vr[-1][(s + 1) % SIDES], vt), ((u0, ts[-1]), (u1, ts[-1]), ((u0 + u1) / 2, 1.0)))
    if proxy:
        face(list(reversed(vr[0])), [(0.5, 0)] * SIDES)
    return faces

def blade_bvh(spec):
    bm = bmesh.new()
    add_blade(bm, None, spec, proxy=True)
    bm.verts.ensure_lookup_table()
    tree = BVHTree.FromBMesh(bm)
    pts = [v.co.copy() for v in bm.verts]
    bm.free()
    c = sum(pts, Vector()) / len(pts)
    r = max((p - c).length for p in pts)
    return tree, c, r

placed = []       # (spec, tree, centre, radius)
def collides(tree, c, r):
    for s, t2, c2, r2 in placed:
        if (c - c2).length < r + r2 and tree.overlap(t2):
            return True
    return False

def try_place(spec, tries=12, shrink=0.94, jitter=0.5):
    for k in range(tries):
        s = dict(spec)
        if k:
            s["base"] = spec["base"] + Vector((R.uniform(-jitter, jitter), R.uniform(-jitter, jitter), 0))
            s["yaw"] = spec["yaw"] + R.uniform(-12, 12)
            s["roll"] = spec["roll"] + R.uniform(-8, 8)
            sc = shrink ** k
            s["height"] = spec["height"] * sc; s["radius"] = spec["radius"] * sc
        s["base"] = Vector((s["base"].x, s["base"].y, mound_h(s["base"].x, s["base"].y) * 0.5))
        tree, c, r = blade_bvh(s)
        if not collides(tree, c, r):
            placed.append((s, tree, c, r))
            return s
    return None

seed = [0]
def spec(group, x, y, h, rad, pitch, yaw, roll, thick=0.32, curve=0.06, asym=0.15):
    seed[0] += 1
    return dict(group=group, seed=seed[0], base=Vector((x, y, 0)), height=h, radius=rad, pitch=pitch, yaw=yaw, roll=roll,
                thick=thick, curve=curve, asym=asym)

# 1) the crown: huge blades at the end, placed first so everything else fits around them
crown = [spec("Crown", 0.0, 34.0, 24, 3.6, 24, 0, 0, thick=0.3, curve=0.22, asym=0.3)]
for x, y, h, p, yaw, roll in [(-3.0, 32.2, 17, 30, -10, -16), (3.2, 32.8, 15.5, 32, 12, 18), (-6.2, 33.6, 11, 40, -24, -30),
                              (6.4, 33.2, 10.5, 42, 26, 30), (-8.8, 33.0, 6.5, 50, -36, -40), (9.0, 32.6, 6, 52, 38, 40),
                              (-1.6, 37.8, 8, 56, -8, -10), (2.2, 38.4, 6.5, 60, 14, 12)]:
    crown.append(spec(None, x, y, h, h * 0.24, p, yaw, roll, curve=0.14, asym=0.2))
# 2) spine: tall wide blades down the middle
spine = []
y = 1.0
while y < 31:
    h = h_at(y) * R.uniform(0.9, 1.06)
    spine.append(spec(None, R.uniform(-0.3, 0.3), y, h, h * 0.3, R.uniform(28, 36), R.uniform(-6, 6), R.uniform(-6, 6), asym=R.uniform(0.05, 0.3)))
    y += max(1.3, h * 0.32)
# 3) flanks: two lines each side, splaying outward
flank = []
for frac, hk in [(0.45, 0.62), (0.8, 0.38)]:
    for sgn in (-1, 1):
        y = 1.8 + R.uniform(0, 0.8)
        while y < 32:
            w = half_width(y)
            h = h_at(y) * hk * R.uniform(0.85, 1.08)
            flank.append(spec(None, sgn * w * frac, y, h, h * 0.3, R.uniform(34, 44), sgn * R.uniform(16, 28), sgn * (20 + 26 * frac),
                              asym=R.uniform(0.05, 0.3)))
            y += max(1.4, h * 0.42)
placed_specs = []
for group in (crown, spine, flank):
    for s in group:
        got = try_place(s)
        if got: placed_specs.append(got)
main_count = len(placed_specs)
# 4) fill: keep trying medium blades into the gaps until ~120 attempts have been spent
for k in range(90):
    y = R.uniform(1.5, 33); w = half_width(y)
    x = R.uniform(-1, 1) * w
    side = x / w
    h = h_at(y) * (0.68 - 0.3 * abs(side)) * R.uniform(0.8, 1.0)
    got = try_place(spec(None, x, y, h, h * 0.3, R.uniform(34, 46), side * 30 + R.uniform(-10, 10), side * 36), tries=4, shrink=0.9, jitter=0.4)
    if got: placed_specs.append(got)
print("BLADES main", main_count, "fill", len(placed_specs) - main_count)

for s in placed_specs:
    if s["group"] is None:
        s["group"] = "Seg%02d" % (min(int(s["base"].y // SEG), int(L // SEG) - 1) + 1)

# ---------------- loose chunks (convex ice rocks), collision-checked against blades and each other ----------------
chunks = []
for k in range(70):
    y = R.uniform(1, 40); w = half_width(y) + 1.4
    x = R.choice((-1, 1)) * R.uniform(0.75, 1.15) * w
    size = R.uniform(0.25, 0.55) + 0.35 * min(y / END, 1)
    rnd = random.Random(500 + k)
    pts = [Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.6, 0.9))) * size for _ in range(9)]
    base = Vector((x, y, mound_h(x, y) * 0.5 + size * 0.2))
    bm = bmesh.new(); vs = [bm.verts.new(base + p) for p in pts]
    bmesh.ops.convex_hull(bm, input=vs)
    for v in [v for v in bm.verts if not v.link_faces]: bm.verts.remove(v)
    tree = BVHTree.FromBMesh(bm); c = base; r = size * 1.6
    if not collides(tree, c, r):
        placed.append((None, tree, c, r))
        chunks.append((k, base, [v.co.copy() for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces]))
    bm.free()
print("CHUNKS", len(chunks))

# ---------------- build meshes ----------------
def finish(bm, name, sharp_deg=None):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = True
    if sharp_deg is not None:
        for e in bm.edges:
            if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(sharp_deg):
                e.smooth = False
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    return ob

def build_ice(name, blades, chunk_list):
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for s in blades: add_blade(bm, uv, s)
    for k, base, pts, faces in chunk_list:
        vs = [bm.verts.new(p) for p in pts]
        rnd = random.Random(900 + k)
        for f in faces:
            try:
                nf = bm.faces.new([vs[i] for i in f])
            except ValueError:
                continue
            u0 = rnd.uniform(0.1, 0.4)
            for loop in nf.loops: loop[uv].uv = (u0 + rnd.uniform(0, 0.05), rnd.uniform(0.3, 0.7))
    return finish(bm, name, sharp_deg=38)

def build_snow(name, y0, y1, seed_):
    rnd = random.Random(seed_)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    STEP = 0.8
    ys = [y0 + i * STEP for i in range(int((y1 - y0) / STEP) + 1)]
    if ys[-1] < y1 - 0.05: ys.append(y1)
    rows = []
    for y in ys:
        w = half_width(min(y, END)) + 1.2
        n = max(4, int(2 * w / STEP))
        row = []
        for i in range(n + 1):
            u = -1 + 2 * i / n
            x = u * w * (rnd.uniform(0.86, 1.08) if abs(u) > 0.9 else 1)
            z = mound_h(x, min(y, END)) * rnd.uniform(0.7, 1.3) - 0.05
            if y > 38: z *= max(0, (41.5 - y) / 3.5)
            row.append((bm.verts.new((x, y + rnd.uniform(-0.12, 0.12), z)), u))
        rows.append(row)
    def tri(a, b, c):
        try:
            f = bm.faces.new((a[0], b[0], c[0]))
        except ValueError:
            return
        for loop in f.loops: loop[uv].uv = (loop.vert.co.x / 12 + 0.5, loop.vert.co.y / 12)
    for j in range(len(rows) - 1):
        A, B = rows[j], rows[j + 1]; ia = ib = 0
        while ia < len(A) - 1 or ib < len(B) - 1:
            if ib >= len(B) - 1 or (ia < len(A) - 1 and A[ia + 1][1] <= B[ib + 1][1]):
                tri(A[ia], A[ia + 1], B[ib]); ia += 1
            else:
                tri(A[ia], B[ib + 1], B[ib]); ib += 1
    return finish(bm, name, sharp_deg=50)

groups = {}
for s in placed_specs: groups.setdefault(s["group"], []).append(s)
chunk_groups = {}
for ch in chunks:
    g = "Seg%02d" % (min(int(ch[1].y // SEG), int(L // SEG) - 1) + 1)
    chunk_groups.setdefault(g, []).append(ch)
objs, manifest = [], {"parts": {}}
def record(o, reveal):
    bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
    mn = Vector((min(v.x for v in bb), min(v.y for v in bb), min(v.z for v in bb)))
    mx = Vector((max(v.x for v in bb), max(v.y for v in bb), max(v.z for v in bb)))
    c = (mn + mx) / 2
    manifest["parts"][o.name] = {"centre": [c.x, c.z, -c.y], "size": [mx.x - mn.x, mx.z - mn.z, mx.y - mn.y],
                                 "reveal": reveal, "tris": sum(len(p.vertices) - 2 for p in o.data.polygons)}
names = sorted(set(groups) | set(chunk_groups))
for g in names:
    ob = build_ice(g, groups.get(g, []), chunk_groups.get(g, []))
    objs.append(ob)
    if g.startswith("Seg"):
        i = int(g[3:]) - 1
        record(ob, i * SEG)
        if i * SEG < 41.5:
            sn = build_snow(g + "_Snow", max(0.0, i * SEG), min(41.5, (i + 1) * SEG), 77 + i)
            objs.append(sn); record(sn, i * SEG)
    else:
        record(ob, 33.0)

# floating gems: clean elongated bipyramids
for i, (sides, ln, wd) in enumerate([(6, 1.0, 0.32), (5, 0.8, 0.3), (4, 1.2, 0.3)]):
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    ring = [bm.verts.new((math.cos(a) * wd, math.sin(a) * wd * 0.8, 0)) for a in [k / sides * math.tau for k in range(sides)]]
    top, bot = bm.verts.new((0, 0, ln * 0.62)), bm.verts.new((0, 0, -ln * 0.38))
    for k in range(sides):
        for vs in ((ring[k], ring[(k + 1) % sides], top), (ring[(k + 1) % sides], ring[k], bot)):
            f = bm.faces.new(vs)
            for loop in f.loops: loop[uv].uv = (0.25, 0.8)
    ob = finish(bm, "Chunk%d" % (i + 1)); ob.location = (16 + i * 2, 0, 0); objs.append(ob)
    for p in ob.data.polygons: p.use_smooth = False

manifest["length"] = L
bpy.ops.object.select_all(action="DESELECT")
for o in objs: o.select_set(True)
bpy.context.view_layer.objects.active = objs[0]
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "IceFormation.glb"), export_format="GLB",
                          use_selection=True, export_apply=True, export_yup=True)
json.dump(manifest, open(os.path.join(HERE, "ice_formation.json"), "w"), indent=1)
tris = [sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs]
print("EXPORTED IceFormation parts", len(objs), "blades", len(placed_specs), "tris", sum(tris), "max part tris", max(tris))

# ---------------- preview (Eevee): glossy glass ice on a snow mound ----------------
if PREVIEW:
    scn = bpy.context.scene
    def img(n): return bpy.data.images.load(os.path.join(HERE, n))
    ice = bpy.data.materials.new("Ice"); ice.use_nodes = True
    nt = ice.node_tree; b = nt.nodes["Principled BSDF"]
    tc = nt.nodes.new("ShaderNodeTexImage"); tc.image = img("ice3_color.png")
    tr = nt.nodes.new("ShaderNodeTexImage"); tr.image = img("ice3_rough.png"); tr.image.colorspace_settings.name = "Non-Color"
    te = nt.nodes.new("ShaderNodeTexImage"); te.image = img("ice3_emissive.png"); te.image.colorspace_settings.name = "Non-Color"
    mul = nt.nodes.new("ShaderNodeMath"); mul.operation = "MULTIPLY"; mul.inputs[1].default_value = 0.9
    nt.links.new(tc.outputs["Color"], b.inputs["Base Color"]); nt.links.new(tr.outputs["Color"], b.inputs["Roughness"])
    nt.links.new(tc.outputs["Color"], b.inputs["Emission Color"]); nt.links.new(te.outputs["Color"], mul.inputs[0])
    nt.links.new(mul.outputs[0], b.inputs["Emission Strength"])
    b.inputs["Alpha"].default_value = 0.88
    try: ice.surface_render_method = "BLENDED"
    except Exception: pass
    snow = bpy.data.materials.new("Snow"); snow.use_nodes = True
    sb = snow.node_tree.nodes["Principled BSDF"]; ts_ = snow.node_tree.nodes.new("ShaderNodeTexImage"); ts_.image = img("snow_color.png")
    snow.node_tree.links.new(ts_.outputs["Color"], sb.inputs["Base Color"]); sb.inputs["Roughness"].default_value = 0.85
    snow.node_tree.links.new(ts_.outputs["Color"], sb.inputs["Emission Color"]); sb.inputs["Emission Strength"].default_value = 0.25
    for o in objs: o.data.materials.append(snow if o.name.endswith("_Snow") else ice)
    gems = objs[-3:]
    for k in range(40):
        src = gems[k % 3]; d = src.copy(); d.data = src.data; scn.collection.objects.link(d)
        d.location = (R.uniform(-12, 12), R.uniform(8, 44), R.uniform(2, 22))
        d.rotation_euler = (R.random() * 6, R.random() * 6, R.random() * 6); d.scale = (R.uniform(0.4, 1.0),) * 3
    for g in gems: g.location = (0, 0, -50)
    bpy.ops.mesh.primitive_plane_add(size=300, location=(0, 20, 0))
    gm = bpy.data.materials.new("G"); gm.use_nodes = True
    gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.25, 0.42, 0.5, 1)
    bpy.context.object.data.materials.append(gm)
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); scn.collection.objects.link(sun)
    sun.data.energy = 3.5; sun.rotation_euler = (math.radians(55), 0, math.radians(-60))
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scn.collection.objects.link(cam); scn.camera = cam
    cam.data.lens = 30
    cam.location = Vector((-34, 0, 10)); cam.rotation_euler = (Vector((0, 22, 6)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scn.world = bpy.data.worlds.new("W"); scn.world.use_nodes = True
    bg = scn.world.node_tree.nodes["Background"]; bg.inputs["Color"].default_value = (0.06, 0.09, 0.16, 1); bg.inputs["Strength"].default_value = 1.2
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    scn.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in engines else "BLENDER_EEVEE_NEXT"
    scn.render.resolution_x, scn.render.resolution_y = 1100, 620
    scn.view_settings.view_transform = "Standard"
    scn.render.filepath = PREVIEW
    bpy.ops.render.render(write_still=True)
    print("PREVIEW", PREVIEW)
