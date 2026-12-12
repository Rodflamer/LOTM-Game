# Lightning Aura (H): the lightning itself, modelled in Blender as 3D bolts (tubes along jagged branching paths).
#   blender -b --factory-startup -P make_lightning_bolts.py -- [preview.png]
# Units: 1 = 1 stud. Every bolt is built around the ORIGIN = the player's root part (character centre), Z up.
#   Arc01..Arc10   - bolts that wrap around the body (on a cylinder of radius 1.3-2.1 around the origin)
#   Fork01..Fork06 - bolts branching outward from the body (start ~1 stud out, reach 3.5-5.5)
#   Strike01..02   - a big bolt from the sky (top ~40 studs up) down to the origin's feet (z = -3)
# Each bolt = <name> (thin white-hot core) + <name>_Glow (thicker sheath, rendered as translucent blue Neon).
# Writes LightningBolts.glb + lightning_bolts.json (bbox centre in Roblox axes per object).
import bpy, bmesh, math, random, os, sys, json
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
PREVIEW = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1 else None
bpy.ops.wm.read_factory_settings(use_empty=True)
R = random.Random(21)

def rand_perp(d):
    v = d.cross(Vector((R.uniform(-1, 1), R.uniform(-1, 1), R.uniform(-1, 1))))
    return v.normalized() if v.length > 1e-6 else Vector((1, 0, 0))

def jag(points, rough, depth):
    """Midpoint displacement along a polyline: the lightning's jagged look."""
    pts = list(points)
    disp = rough
    for _ in range(depth):
        new = [pts[0]]
        for a, b in zip(pts, pts[1:]):
            d = b - a
            new += [(a + b) / 2 + rand_perp(d) * R.uniform(-disp, disp) * d.length, b]
        pts = new; disp *= 0.5
    return pts

def tube(bm, pts, r0, r1, sides=4):
    """A tapering tube along pts (r0 at the start, r1 at the end), pointed at the end."""
    n = len(pts)
    rings = []
    up = Vector((0, 0, 1))
    for i, p in enumerate(pts):
        t = pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]
        t = t.normalized() if t.length > 1e-6 else Vector((0, 0, 1))
        a = t.cross(up if abs(t.dot(up)) < 0.95 else Vector((1, 0, 0))).normalized()
        b = t.cross(a).normalized()
        r = r0 + (r1 - r0) * (i / (n - 1))
        if i == n - 1: r *= 0.2
        rings.append([bm.verts.new(p + (a * math.cos(k / sides * math.tau) + b * math.sin(k / sides * math.tau)) * r) for k in range(sides)])
    for j in range(n - 1):
        for k in range(sides):
            try:
                bm.faces.new((rings[j][k], rings[j][(k + 1) % sides], rings[j + 1][(k + 1) % sides], rings[j + 1][k]))
            except ValueError:
                pass
    try: bm.faces.new(list(reversed(rings[0])))
    except ValueError: pass
    try: bm.faces.new(rings[-1])
    except ValueError: pass

def branches(main, count, length, rough, outward=None):
    out = []
    for _ in range(count):
        i = R.randint(2, len(main) - 4)
        p = main[i]
        d = (main[i + 1] - p).normalized()
        side = rand_perp(d)
        if outward is not None:
            o = Vector((p.x, p.y, 0))
            if o.length > 1e-3: side = (side + o.normalized() * 1.2).normalized()
        end = p + (d * 0.6 + side).normalized() * length * R.uniform(0.6, 1.2)
        out.append((jag([p, end], rough, 3), i))
    return out

bolts = {}   # name -> list of (pts, r0, r1)
def add_bolt(name, main, r_main, br_list, r_br):
    parts = [(main, r_main[0], r_main[1])]
    for pts, _ in br_list:
        parts.append((pts, r_br[0], r_br[1]))
    bolts[name] = parts

# arcs wrapping around the body
for k in range(10):
    rad = R.uniform(1.3, 2.1)
    a0 = R.uniform(0, math.tau); span = math.radians(R.uniform(70, 160)) * R.choice((-1, 1))
    z0, z1 = R.uniform(-2.2, 2.0), R.uniform(-2.2, 2.0)
    ctrl = []
    for i in range(6):
        t = i / 5
        a = a0 + span * t
        rr = rad * (1 + 0.18 * math.sin(math.pi * t))           # bows out in the middle
        ctrl.append(Vector((math.cos(a) * rr, math.sin(a) * rr, z0 + (z1 - z0) * t + math.sin(math.pi * t) * R.uniform(-0.4, 0.4))))
    main = []
    for a, b in zip(ctrl, ctrl[1:]):
        seg = jag([a, b], 0.26, 4)
        main += seg if not main else seg[1:]
    add_bolt("Arc%02d" % (k + 1), main, (0.03, 0.014), branches(main, R.randint(1, 3), 0.9, 0.3, outward=True), (0.018, 0.008))
# forks branching outward
for k in range(6):
    a = R.uniform(0, math.tau); z = R.uniform(-1.8, 1.8)
    start = Vector((math.cos(a) * 1.0, math.sin(a) * 1.0, z))
    d = Vector((math.cos(a + R.uniform(-0.5, 0.5)), math.sin(a + R.uniform(-0.5, 0.5)), R.uniform(-0.5, 0.7))).normalized()
    end = start + d * R.uniform(3.5, 5.5)
    main = jag([start, end], 0.22, 6)
    add_bolt("Fork%02d" % (k + 1), main, (0.035, 0.012), branches(main, R.randint(2, 3), 1.6, 0.25), (0.02, 0.008))
# strikes from the sky
for k in range(2):
    top = Vector((R.uniform(-5, 5), R.uniform(-5, 5), 40))
    main = jag([top, Vector((0, 0, 8)), Vector((0, 0, -3))], 0.14, 6)
    add_bolt("Strike%02d" % (k + 1), main, (0.12, 0.06), branches(main, 5, 7, 0.22), (0.05, 0.02))

# rays: long, thin, heavily branched bolts radiating out of the chest (after the "UE lightning burst" reference).
# Mostly upward/outward, 7-14 studs, every main bolt forks into several branches which fork again.
CHEST = Vector((0, 0, 0.8))
def rotate_towards(d, angle):
    ax = rand_perp(d)
    from mathutils import Matrix
    return (Matrix.Rotation(angle, 3, ax) @ d).normalized()
for k in range(12):
    az = R.uniform(0, math.tau)
    el = math.radians(R.uniform(-30, 20) if R.random() < 0.35 else R.uniform(15, 75))
    d = Vector((math.cos(az) * math.cos(el), math.sin(az) * math.cos(el), math.sin(el)))
    L = R.uniform(7, 14)
    main = jag([CHEST + d * 0.4, CHEST + d * L], 0.3, 6)
    parts = [(main, 0.055, 0.01)]
    for b in range(R.randint(2, 4)):
        i = int(len(main) * R.uniform(0.12, 0.8))
        p = main[i]
        bd = rotate_towards((main[min(i + 2, len(main) - 1)] - p).normalized(), math.radians(R.uniform(25, 70)))
        bl = L * R.uniform(0.18, 0.45)
        br = jag([p, p + bd * bl], 0.32, 5)
        parts.append((br, 0.028, 0.006))
        for s in range(R.randint(0, 1)):
            j = int(len(br) * R.uniform(0.2, 0.7))
            q = br[j]
            sd = rotate_towards(bd, math.radians(R.uniform(20, 55)))
            parts.append((jag([q, q + sd * bl * R.uniform(0.3, 0.55)], 0.32, 4), 0.016, 0.005))
    bolts["Ray%02d" % (k + 1)] = parts

# zaps: the classic anime "super form" aura lightning (Super Saiyan 2 reference) - thin bolts that crackle right on and
# around the body: short STRAIGHT segments with sharp zig-zag turns, little spiky ticks at the corners, the odd branch.
# Drawn on a cylinder hugging the character (radius 0.9-1.5 around the root part, feet z -3 .. head z +2.6).
def zap_walk(s0, z0, heading, steps, seg):
    pts2 = [(s0, z0)]
    turn_sign = R.choice((-1, 1))
    corners = []
    for i in range(steps):
        L = R.uniform(*seg)
        s, z = pts2[-1]
        ns, nz = s + math.cos(heading) * L, z + math.sin(heading) * L
        nz = max(-2.9, min(2.6, nz))
        pts2.append((ns, nz)); corners.append((ns, nz, heading))
        turn_sign = -turn_sign if R.random() < 0.8 else turn_sign      # mostly alternating = zig-zag
        heading += turn_sign * math.radians(R.uniform(35, 95))
    return pts2, corners
def to3d(pts2, rr):
    out = []
    for s, z in pts2:
        r = rr + R.uniform(-0.12, 0.12)
        th_ = s / rr
        out.append(Vector((math.cos(th_) * r, math.sin(th_) * r, z)))
    return out
# v5 (YouTube "Lightning/Shock Aura Effect" reference, 0:02-0:05): FULLY 3D wiry crackle that clings to the body -
# it zig-zags through space in and out from the surface (not painted on a cylinder), humps off the surface and back,
# and shoots up off the head/shoulders.
from mathutils import Matrix
def walk3d(p0, d0, steps, seg, shell=(1.05, 1.9), zlim=(-2.9, 3.6), up=0.0):
    pts, corners = [p0], []
    d = d0.normalized()
    axis = rand_perp(d); sign = R.choice((-1, 1))
    for i in range(steps):
        L = R.uniform(*seg)
        q = pts[-1] + d * L
        rad = Vector((q.x, q.y / 0.6, 0))                                        # elliptical: a character is wider than deep
        if rad.length > 1e-4 and (rad.length < shell[0] or rad.length > shell[1]):   # bounce off the shell around the body
            n = Vector((q.x, q.y / 0.36, 0)).normalized()
            d = (d - n * 2 * d.dot(n)).normalized()
            q = pts[-1] + d * L
        q.z = max(zlim[0], min(zlim[1], q.z))
        pts.append(q); corners.append((q, d))
        if R.random() < 0.8: sign = -sign                                       # mostly alternating = zig-zag
        if i % 3 == 2: axis = rand_perp(d)                                       # change plane: properly 3D
        d = (Matrix.Rotation(sign * math.radians(R.uniform(35, 95)), 3, axis) @ d).normalized()
        if up: d = (d + Vector((0, 0, up))).normalized()
    return pts, corners
def ticks(corners, chance, parts):
    for q, d in corners:
        if R.random() < chance:
            parts.append(([q, q + rand_perp(d) * R.uniform(0.08, 0.24)], 0.02, 0.008))
def surface_point(z=None):
    a = R.uniform(0, math.tau); r = R.uniform(1.1, 1.35)
    return Vector((math.cos(a) * r, math.sin(a) * 0.6 * r, R.uniform(-2.6, 2.2) if z is None else z))
zi = 0
for k in range(12):                                                  # crawlers: wiry crackle around the body
    p0 = surface_point()
    tang = Vector((-p0.y, p0.x, R.uniform(-1, 1))).normalized()
    main, corners = walk3d(p0, tang, R.randint(9, 15), (0.14, 0.38))
    parts = [(main, 0.035, 0.022)]
    ticks(corners, 0.4, parts)
    if R.random() < 0.5:
        q, d = corners[R.randint(1, len(corners) - 2)]
        br, bc = walk3d(q, rand_perp(d), R.randint(3, 6), (0.12, 0.3))
        parts.append((br, 0.024, 0.01))
    zi += 1; bolts["Zap%02d" % zi] = parts
for k in range(6):                                                   # humps: off the surface and back down
    p0 = surface_point()
    p1 = surface_point(p0.z + R.uniform(-1.2, 1.2))
    mid = (p0 + p1) / 2
    out = Vector((mid.x, mid.y / 0.36, 0)).normalized() if Vector((mid.x, mid.y, 0)).length > 1e-3 else Vector((1, 0, 0))
    peak = mid + out * R.uniform(0.7, 1.3) + Vector((0, 0, R.uniform(0.2, 0.7)))
    main = jag([p0, peak], 0.35, 3) + jag([peak, p1], 0.35, 3)[1:]
    parts = [(main, 0.035, 0.02)]
    ticks([(main[i], (main[i + 1] - main[i]).normalized()) for i in range(1, len(main) - 1)], 0.3, parts)
    zi += 1; bolts["Zap%02d" % zi] = parts
for k in range(6):                                                   # risers: shooting up off the head / shoulders
    a = R.uniform(0, math.tau); r = R.uniform(0.3, 0.9)
    p0 = Vector((math.cos(a) * r, math.sin(a) * r * 0.7, R.uniform(1.2, 2.4)))
    main, corners = walk3d(p0, Vector((R.uniform(-0.3, 0.3), R.uniform(-0.3, 0.3), 1)), R.randint(7, 11), (0.18, 0.4),
                           shell=(0.0, 2.4), zlim=(-2.9, 5.5), up=0.55)
    parts = [(main, 0.035, 0.012)]
    ticks(corners, 0.35, parts)
    zi += 1; bolts["Zap%02d" % zi] = parts

objs, man = [], {"parts": {}}
for name, parts in bolts.items():
    th = 1.5 if name.startswith("Strike") else (1.6 if name.startswith("Zap") else 2.4)   # Roblox Neon blooms far less than Unreal
    for suffix, k in (("", 1.0), ("_Glow", 2.2)):
        bm = bmesh.new()
        for pts, r0, r1 in parts:
            tube(bm, pts, r0 * k * th, r1 * k * th)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        for f in bm.faces: f.smooth = True
        me = bpy.data.meshes.new(name + suffix); bm.to_mesh(me); bm.free()
        ob = bpy.data.objects.new(name + suffix, me); bpy.context.collection.objects.link(ob); objs.append(ob)
        vs = [v.co for v in me.vertices]
        mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
        mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
        c = (mn + mx) / 2
        man["parts"][ob.name] = {"centre": [c.x, c.z, -c.y]}

bpy.ops.object.select_all(action="DESELECT")
for o in objs: o.select_set(True)
bpy.context.view_layer.objects.active = objs[0]
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "LightningBolts.glb"), export_format="GLB", use_selection=True,
                          export_apply=True, export_yup=True)
json.dump(man, open(os.path.join(HERE, "lightning_bolts.json"), "w"), indent=0)
print("EXPORTED bolts", len(bolts), "objects", len(objs), "tris", sum(len(p.vertices) - 2 for o in objs for p in o.data.polygons),
      "max", max(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs))

if PREVIEW:
    scn = bpy.context.scene
    def emis(name, col, strength, alpha=1.0):
        m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear()
        e = nt.nodes.new("ShaderNodeEmission"); e.inputs["Color"].default_value = col; e.inputs["Strength"].default_value = strength
        o = nt.nodes.new("ShaderNodeOutputMaterial")
        if alpha < 1:
            tr = nt.nodes.new("ShaderNodeBsdfTransparent"); mx = nt.nodes.new("ShaderNodeMixShader"); mx.inputs[0].default_value = alpha
            nt.links.new(tr.outputs[0], mx.inputs[1]); nt.links.new(e.outputs[0], mx.inputs[2]); nt.links.new(mx.outputs[0], o.inputs[0])
            try: m.surface_render_method = "BLENDED"
            except Exception: pass
        else:
            nt.links.new(e.outputs[0], o.inputs[0])
        return m
    core = emis("Core", (0.55, 0.78, 1, 1), 5); glow = emis("Glow", (0.1, 0.4, 1, 1), 2.5, 0.35)
    show = {"Zap01", "Zap04", "Zap07", "Zap13", "Zap15", "Zap19", "Zap21"}
    for o in objs:
        base = o.name.replace("_Glow", "")
        o.hide_render = base not in show
        o.data.materials.append(glow if o.name.endswith("_Glow") else core)
    bpy.ops.mesh.primitive_cylinder_add(radius=1.0, depth=5.4, location=(0, 0, -0.3)); bpy.context.object.scale = (1, 0.55, 1)
    body = bpy.context.object
    bm_ = bpy.data.materials.new("B"); bm_.use_nodes = True
    bm_.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.25, 0.25, 0.28, 1); body.data.materials.append(bm_)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scn.collection.objects.link(cam); scn.camera = cam
    cam.data.lens = 40
    cam.location = Vector((0, -12, 0)); cam.rotation_euler = (Vector((0, 0, -0.2)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scn.world = bpy.data.worlds.new("W"); scn.world.use_nodes = True
    scn.world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.01, 0.012, 0.02, 1)
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    scn.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in engines else "BLENDER_EEVEE_NEXT"
    scn.render.resolution_x, scn.render.resolution_y = 900, 700
    scn.view_settings.view_transform = "Standard"
    scn.render.filepath = PREVIEW
    bpy.ops.render.render(write_still=True)
    print("PREVIEW")
