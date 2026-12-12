"""KAIROS SPINE v3 (compact, sunk into the skin, as in game v605+) - from v2: - an artificial secondary spine fused into the back (original design, user brief 2026-11-26).
Exposed mechanical spinal column from the base of the neck to the lower back, following the back's curve: interconnected
gunmetal/silver vertebrae with angular armour plates and knuckle joints, small mechanical roots branching into the tissue,
socket flanges where it breaks the skin, two neural conduits (lit), exposed wiring, and two compact processing modules.
blender -b -P make_kairos_v2.py -- [draft] [export]       front = +Y (back faces -Y), z up, studs, R15 body
Game pieces (export): Vertebra, VertebraGlow, Module, ModuleGlow (each at its own origin: z = along the spine, -y = out of the back)."""
import bpy, bmesh, math, os, sys
from mathutils import Vector as V, Matrix as M
HERE = os.path.dirname(os.path.abspath(__file__)); RD = os.path.join(HERE, "renders_v3"); os.makedirs(RD, exist_ok=True)
draft = "draft" in sys.argv
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene
def mat(n, c, r=.5, metal=0., emit=0., ec=None, coat=0.):
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = r; b.inputs["Metallic"].default_value = metal; b.inputs["Coat Weight"].default_value = coat
    if emit: b.inputs["Emission Color"].default_value = (*(ec or c), 1); b.inputs["Emission Strength"].default_value = emit
    return m
GUN = mat("Gunmetal", (.045, .047, .052), .38, .92); SIL = mat("Silver", (.62, .63, .65), .24, 1.0); DARK = mat("Rubber", (.01, .01, .012), .65)
FLESH = mat("Scar", (.16, .07, .06), .55); SUIT = mat("Skin", (.36, .25, .20), .6); PANT = mat("Pants", (.02, .022, .026), .8)
GLOW = {}
def glow(level):
    if level not in GLOW: GLOW[level] = mat("Glow%.1f" % level, (.05, .9, .5), .4, 0, level, ec=(.15, 1, .55))
    return GLOW[level]
PIECES = {}
def obj(bm, m, name, smooth=False, piece=None):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = smooth
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(m)
    o = bpy.data.objects.new(name, me); S.collection.objects.link(o)
    if piece: PIECES.setdefault(piece, []).append(o)
    return o
def prism(pts, depth, X, bm=None, bev=0.01):
    """flat polygon in local x/z, extruded along -y by depth, bevelled"""
    own = bm is None; bm = bm or bmesh.new()
    vs = [bm.verts.new(X @ V((x, 0, z))) for x, z in pts]; f = bm.faces.new(vs)
    r = bmesh.ops.extrude_face_region(bm, geom=[f]); nv = [v for v in r["geom"] if isinstance(v, bmesh.types.BMVert)]
    d = (X.to_3x3() @ V((0, -depth, 0)))
    bmesh.ops.translate(bm, vec=d, verts=nv)
    return bm
def boxbm(bm, size, X):
    r = bmesh.ops.create_cube(bm, size=1); vs = r["verts"]
    for v in vs: v.co = X @ V((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
    return vs
def cyl(bm, r0, h, X, n=10):
    r = bmesh.ops.create_cone(bm, cap_ends=True, segments=n, radius1=r0, radius2=r0, depth=h); [setattr(v, "co", X @ v.co) for v in r["verts"]]
def finish(bm, m, name, piece, bev=0.008):
    if bev: bmesh.ops.bevel(bm, geom=[e for e in bm.edges if e.calc_face_angle(0) > 0.6], offset=bev, segments=1, affect="EDGES")
    return obj(bm, m, name, False, piece)
T = lambda *a: M.Translation(V(a)); RX, RY, RZ = (lambda d: M.Rotation(math.radians(d), 4, "X")), (lambda d: M.Rotation(math.radians(d), 4, "Y")), (lambda d: M.Rotation(math.radians(d), 4, "Z"))

# ---------------------------------------------------------------- one vertebra (local: z along the spine, -y out of the back)
def vertebra(X, name="Vertebra", piece="Vertebra"):
    bm = bmesh.new()
    # body: an angular armoured plate, six-sided, standing off the back
    prism([(-.2, .105), (.2, .105), (.27, 0), (.2, -.105), (-.2, -.105), (-.27, 0)], .14, X @ T(0, -.02, 0), bm)
    # silver top armour, a chevron that overlaps the next segment down
    prism([(-.25, .06), (0, .14), (.25, .06), (.2, -.08), (0, -.02), (-.2, -.08)], .035, X @ T(0, -.16, 0), bm)
    # spinous process: a blade pointing out and down
    prism([(-.03, .05), (.03, .05), (.02, -.2), (0, -.24), (-.02, -.2)], .14, X @ T(0, -.17, 0) @ RX(-28), bm)
    # transverse processes: angular arms that bend into the tissue (the roots)
    for s in (1, -1):
        A = X @ T(s * .25, -.04, 0)
        prism([(0, .045), (s * .12, .03), (s * .17, -.02), (s * .15, -.06), (s * .08, -.03), (0, -.045)][::(1 if s > 0 else -1)], .06, A, bm)
        prism([(s * .14, -.03), (s * .18, -.04), (s * .19, -.09), (s * .16, -.08)][::(1 if s > 0 else -1)], .03, A @ T(0, .05, 0) @ RX(25), bm)
    # knuckle joints above and below (they link to the next segment)
    for z in (.115, -.115): cyl(bm, .045, .2, X @ T(0, -.05, z) @ RY(90), 8)
    o = finish(bm, GUN, name, piece)
    bm2 = bmesh.new()  # the silver armour is the same mesh in game; here a separate material for the renders
    prism([(-.25, .06), (0, .14), (.25, .06), (.2, -.08), (0, -.02), (-.2, -.08)], .012, X @ T(0, -.196, 0), bm2)
    finish(bm2, SIL, name + "Armour", piece + "Armour", 0)
    return o
def vertebra_glow(X, m, piece="VertebraGlow"):
    bm = bmesh.new()
    for s in (1, -1):  # two lit slits in the armour and a light at each root
        prism([(s * .05, .06), (s * .17, .025), (s * .16, 0), (s * .05, .035)][::(1 if s > 0 else -1)], .01, X @ T(0, -.207, 0), bm, 0)
        prism([(s * .3, -.03), (s * .37, -.05), (s * .36, -.08), (s * .3, -.07)][::(1 if s > 0 else -1)], .01, X @ T(0, -.106, 0), bm, 0)
    return obj(bm, m, "VertebraGlow", False, piece)
def socket(X):  # where the metal breaks the skin: a dark scar ring and a bolted flange
    bm = bmesh.new(); prism([(-.27, .13), (.27, .13), (.31, 0), (.27, -.13), (-.27, -.13), (-.31, 0)], .012, X @ T(0, .005, 0), bm, 0); obj(bm, FLESH, "Scar", False, "Scar")
    bm = bmesh.new(); prism([(-.21, .11), (.21, .11), (.25, 0), (.21, -.11), (-.21, -.11), (-.25, 0)], .02, X @ T(0, -.004, 0), bm, .004)
    for s in (1, -1):
        for z in (.08, -.08): cyl(bm, .014, .03, X @ T(s * .2, -.024, z) @ RX(90), 6)
    obj(bm, GUN, "Flange", False, "Flange")
def module(X, name="Module"):
    bm = bmesh.new(); boxbm(bm, (.34, .14, .44), X @ T(0, -.07, 0))
    for i in range(5): boxbm(bm, (.36, .05, .025), X @ T(0, -.16, -.16 + i * .08))  # heat-sink ribs
    boxbm(bm, (.1, .06, .12), X @ T(.12, -.17, .17))
    o = finish(bm, GUN, name, "Module", .006)
    return o
def module_glow(X, m):
    bm = bmesh.new()
    for i, z in enumerate((.14, .1, .06)): boxbm(bm, (.03, .012, .02), X @ T(-.12, -.147, z))
    boxbm(bm, (.08, .012, .03), X @ T(.12, -.201, .17))
    return obj(bm, m, "ModuleGlow", False, "ModuleGlow")

# ---------------------------------------------------------------- the spine on the back: a curve from the neck to the lower back
SCALE, SPAN, SINK = 0.55, 1.55, 0.07   # as in game: compact (upper and middle back), pushed into the skin
def spinecurve(t):  # t 0 = base of the neck, 1 = lower end; body frame, back surface at y -0.5
    z = 3.95 - SPAN * t
    y = -0.5 - 0.035 * math.sin(math.pi * t) + SINK
    return V((0, y, z))
NSEG = 9
def frames():
    F = []
    for i in range(NSEG):
        t = i / (NSEG - 1); p = spinecurve(t); tg = (spinecurve(min(t + .02, 1)) - spinecurve(max(t - .02, 0))).normalized()
        up = -tg; out = V((0, -1, 0)); out = (out - up * out.dot(up)).normalized(); x = up.cross(out)  # local z = up the spine, local -y = out
        k = SCALE * (1 - 0.25 * abs(t - 0.4) / 0.6)
        R = M(((x.x, -out.x, up.x, 0), (x.y, -out.y, up.y, 0), (x.z, -out.z, up.z, 0), (0, 0, 0, 1)))
        F.append((T(*p) @ R @ M.Diagonal((k, k, k, 1)), t, k))
    return F

def build(active=False, contract=0.0):
    gm = glow(5.0 if active else 1.2)
    F = frames()
    for i, (X, t, k) in enumerate(F):
        Xc = X @ T(0, 0, (0.5 - t) * contract * 0.35 / max(k, .5))  # segments pull together when active
        vertebra(Xc); vertebra_glow(Xc, gm); socket(Xc @ T(0, -SINK / k + .02, 0))  # the socket stays at the skin; the vertebra sits sunk into it
    # neural conduits: two lit tubes along the sides of the column, and exposed wiring that sags between segments
    def tube(pts, r, m, piece, n=8):
        bm = bmesh.new(); rows = []
        for i, p in enumerate(pts):
            tg = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); s = tg.cross(V((1, 0, 0))).normalized(); w = s.cross(tg)
            rows.append([bm.verts.new(p + (s * math.cos(2 * math.pi * j / n) + w * math.sin(2 * math.pi * j / n)) * r) for j in range(n)])
        for a, b in zip(rows, rows[1:]):
            for j in range(n): bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
        bm.faces.new(rows[0][::-1]); bm.faces.new(rows[-1]); return obj(bm, m, piece, True, piece)
    for s in (1, -1):
        tube([spinecurve(i / 60) + V((s * .13 * SCALE, -.07 * SCALE, 0)) for i in range(61)], .022 * SCALE, gm, "Conduit")
    for s, off in ((1, .24), (-1, .3)):
        pts = []
        for i in range(NSEG - 1):
            a, b = spinecurve(i / (NSEG - 1)), spinecurve((i + 1) / (NSEG - 1))
            for q in (0, .33, .66): pts.append(a.lerp(b, q) + V((s * (off + .05 * math.sin(i * 1.7)) * SCALE, (-.05 + .03 * math.sin(math.pi * q)) * SCALE, 0)))
        tube(pts, .016 * SCALE, DARK, "Wire", 6)
    # processing modules, off-centre on purpose: upper left between the shoulder blades, lower right at the lumbar
    for t, s in ((0.25, -1), (0.75, 1)):
        p = spinecurve(t); X = T(p.x + s * .3, p.y + .02, p.z) @ RZ(s * 8) @ M.Diagonal((SCALE, SCALE, SCALE, 1))
        module(X); module_glow(X, gm)
        tube([X @ V((-s * .17, -.1, .1)), spinecurve(t) + V((s * .12 * SCALE, -.09 * SCALE, .06 * SCALE))], .02 * SCALE, DARK, "Wire", 6)
    return F

# ---------------------------------------------------------------- body (R15 blocks; seen from behind)
def body():
    def box(size, X, m):
        bm = bmesh.new(); boxbm(bm, size, X); bmesh.ops.bevel(bm, geom=bm.edges[:], offset=.06, segments=3, affect="EDGES"); return obj(bm, m, "Body", True, "Body")
    box((1.96, .98, .44), T(0, 0, 2.2), PANT); box((1.98, 1.0, 1.6), T(0, 0, 3.2), SUIT); box((1.15, 1.1, 1.15), T(0, 0, 4.6), SUIT)
    for s in (1, -1): box((.96, .98, 1.95), T(1.48 * s, 0, 3.05), SUIT); box((.96, .98, 2.0), T(.5 * s, 0, 1.0), PANT)

ACTIVE = "active" in sys.argv
body(); build(active=True, contract=0.0)
tris = {}
for k, L in PIECES.items(): tris[k] = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in L)
print("KAIROS2 tris", tris)

# ---------------------------------------------------------------- export the game pieces (one of each, at the origin)
if "export" in sys.argv:
    EX = os.path.join(HERE, "game"); os.makedirs(EX, exist_ok=True)
    saved = [o for o in S.objects]
    def export(name, make):
        for o in S.objects: o.select_set(False)
        new = make()
        new = new if isinstance(new, list) else [new]
        for o in new: o.select_set(True)
        bpy.context.view_layer.objects.active = new[0]
        if len(new) > 1: bpy.ops.object.join()
        o = bpy.context.view_layer.objects.active; o.name = name
        bpy.ops.export_scene.gltf(filepath=os.path.join(EX, name + ".glb"), export_format="GLB", use_selection=True, export_yup=True)
        print("EXPORT", name, sum(len(p.vertices) - 2 for p in o.data.polygons), [round(c, 3) for c in o.dimensions])
        o.hide_render = True
    I = M.Identity(4)
    def vfull():
        a = vertebra(I, "Vx", "X"); b = bpy.data.objects["VxArmour"]
        return [a, b]
    export("KairosVertebra", vfull)
    export("KairosVertebraGlow", lambda: vertebra_glow(I, glow(1.2), "X"))
    export("KairosModule", lambda: module(I, "Mx"))
    export("KairosModuleGlow", lambda: module_glow(I, glow(1.2)))
    def sock():
        before = set(S.objects); socket(I); return [o for o in S.objects if o not in before]
    export("KairosSocket", sock)

# ---------------------------------------------------------------- renders
S.render.engine = "CYCLES"; S.cycles.samples = 32 if draft else 150; S.cycles.use_denoising = True
try:
    pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
    for d in pr.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
S.view_settings.view_transform = "AgX"; S.view_settings.look = "AgX - Medium High Contrast"
w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; bg = w.node_tree.nodes["Background"]; bg.inputs[0].default_value = (.025, .028, .03, 1); bg.inputs[1].default_value = 1
bpy.ops.mesh.primitive_plane_add(size=120, location=(0, 0, 0)); bpy.context.object.data.materials.append(mat("Floor", (.02, .022, .024), .45, .2))
def light(loc, e, size, col=(1, 1, 1), tgt=(0, -0.5, 3.4)):
    d = bpy.data.lights.new("l", "AREA"); d.energy = e; d.size = size; d.color = col
    o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc; o.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler()
light((-5, -7, 8), 650, 3, (1, .93, .85)); light((6, -6, 4), 420, 2.5, (.7, .9, 1)); light((0, -3, 9), 250, 2, (1, 1, 1))
cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C
def shot(n, loc, tgt, lens, res=(1200, 1200)):
    k = .5 if draft else 1; S.render.resolution_x, S.render.resolution_y = int(res[0] * k), int(res[1] * k)
    cam.lens = lens; C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler(); S.render.filepath = os.path.join(RD, n + ".png"); bpy.ops.render.render(write_still=True); print("DONE", n)
if "render" in sys.argv:
    shot("hero", (-2.6, -4.6, 4.3), (0, -0.55, 3.25), 52, (1200, 1500))
    shot("back", (0, -6.2, 3.6), (0, -0.55, 3.3), 58)
    shot("side", (-7.5, -1.2, 3.5), (0, -0.55, 3.25), 58)
    shot("close", (-0.8, -2.2, 3.75), (0, -0.55, 3.35), 50)
    # idle: dim lights, segments at rest; active: bright, segments pulled together
    for o in list(S.objects):
        if o.type == "MESH" and o.name not in ("Plane",) and not o.name.startswith("Body"): bpy.data.objects.remove(o)
    PIECES.clear(); build(active=False, contract=0.0); shot("idle", (0, -5.2, 3.5), (0, -0.55, 3.25), 58)
    for o in list(S.objects):
        if o.type == "MESH" and o.name not in ("Plane",) and not o.name.startswith("Body"): bpy.data.objects.remove(o)
    PIECES.clear(); build(active=True, contract=1.0); shot("active", (0, -5.2, 3.5), (0, -0.55, 3.25), 58)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "KairosSpine_v2.blend"))
