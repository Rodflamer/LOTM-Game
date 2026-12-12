"""KAIROS SPINE v4 (2026-11-26, concept): the back is machine now, so the player reads as not entirely flesh.
User brief: "a more detailed model... showcase that the player is not entirely made up of flesh as if the spine replaced their
entire back skin wise". The v3 column (compact, neck to mid back) sits in a channel down the middle of a metal back set flush
into the body: scapula plates, exposed synthetic muscle fibres, lumbar bands with silver lips and vents, lit seams, bolts, and
a torn scar edge with staples where the skin was cut back to the metal (a rim of real skin is left round it).
blender -b -P make_kairos_v4.py -- [draft] [active] render
Reuses make_kairos_v3.py (its pieces, materials and body) up to its build/render part."""
import os, sys, math, random
HERE = os.path.dirname(os.path.abspath(__file__))
_src = open(os.path.join(HERE, "make_kairos_v3.py"), encoding="utf-8").read()
exec(compile(_src[: _src.index("ACTIVE = " + chr(34) + "active")], "make_kairos_v3.py", "exec"))
RD = os.path.join(HERE, "renders_v4"); os.makedirs(RD, exist_ok=True)

# 2026-11-26 b: the plates take the player's skin colour (tinted to their BodyColors in game) with cyberware seam lines
SKINC = (.36, .25, .20)
SCAR = mat("ScarEdge", (.2, .12, .095), .5)
PLATE = mat("Plate", tuple(c * 1.04 for c in SKINC), .42, 0, coat=.3)
SEAM = mat("Seam", (.055, .034, .028), .6)
FIBRE = mat("Fibre", (.13, .03, .035), .32, 0, coat=.6)

# the vertebra sockets sit on metal now: just the bolted flange, no scar ring
def socket(X):
    bm = bmesh.new(); prism([(-.21, .11), (.21, .11), (.25, 0), (.21, -.11), (-.21, -.11), (-.25, 0)], .02, X @ T(0, -.004, 0), bm, .004)
    for s in (1, -1):
        for z in (.08, -.08): cyl(bm, .014, .03, X @ T(s * .2, -.024, z) @ RX(90), 6)
    obj(bm, GUN, "Flange", False, "Flange")

BY = -0.5          # the back surface of the R15 torso in this frame (the body faces +y)
CH = 0.17          # half width of the channel the column sits in
def panel(bm, pts, depth, lift=0.0):  # a plate on the back: polygon in x/z, standing `depth` off the skin
    prism(pts, depth, T(0, BY - lift, 0), bm)
def bolt(bm, x, z, y):
    cyl(bm, .022, .03, T(x, y - .012, z) @ RX(90), 6)

def backplate(active=False):
    gm = glow(5.0 if active else 1.4)
    up, lo, trim, gl, sc, fb = bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new()
    X0, ZT, ZB = .86, 3.9, 2.05            # the replaced area: inside this the back is machine
    # 1 the base: dark metal under everything (it shows in the gaps and down the channel)
    panel(up, [(-X0, ZT), (X0, ZT), (X0, 2.41), (-X0, 2.41)], .012)
    panel(lo, [(-X0, 2.41), (X0, 2.41), (X0, ZB), (-X0, ZB)], .012)
    # 2 the torn edge: a jagged scar band all the way round, where the skin was cut back to the metal
    random.seed(7); pts = []
    for (ax, az), (bx, bz) in (((-X0, ZT), (X0, ZT)), ((X0, ZT), (X0, ZB)), ((X0, ZB), (-X0, ZB)), ((-X0, ZB), (-X0, ZT))):
        for i in range(22):
            q = i / 22; x, z = ax + (bx - ax) * q, az + (bz - az) * q
            ox = 1 if x >= X0 - 1e-6 else -1 if x <= -X0 + 1e-6 else 0
            oz = 1 if z >= ZT - 1e-6 else -1 if z <= ZB + 1e-6 else 0
            pts.append(((x, z), (ox, oz), .015 + random.random() * .05))
    ro, ri = [], []
    for (x, z), (ox, oz), j in pts:
        ro.append(sc.verts.new(V((x + ox * j, BY - .006, z + oz * j))))
        ri.append(sc.verts.new(V((x - ox * .02, BY - .016, z - oz * .02))))
    for i in range(len(pts)):
        k = (i + 1) % len(pts); sc.faces.new((ro[i], ro[k], ri[k], ri[i]))
    for k in range(0, len(pts), 5):  # staples across the scar
        (x, z), (ox, oz), j = pts[k]
        boxbm(trim, (.012 if ox else .07, .012, .07 if ox else .012), T(x + ox * .005, BY - .02, z + oz * .005))
    for s in (1, -1):
        m = (lambda P: [(s * x, z) for x, z in P][::(1 if s > 0 else -1)])
        # 3 scapula plates: flush, chamfered, a groove across
        panel(up, m([(CH + .03, 3.86), (.8, 3.86), (.83, 3.78), (.83, 3.42), (.7, 3.27), (CH + .03, 3.3)]), .04, .008)
        boxbm(trim, (.46, .01, .014), T(s * .52, BY - .052, 3.6) @ RY(s * -6))
        for x, z in ((.28, 3.8), (.76, 3.8), (.78, 3.45), (.28, 3.36)): bolt(trim, s * x, z, BY - .05)
        # 4 exposed synthetic muscle under them: fibre bundles running up and out, like a lat
        for k in range(8):
            z0 = 2.98 + k * .034
            a, b = V((s * (CH + .05), BY - .02, z0)), V((s * .8, BY - .02, z0 + .16))
            d = b - a
            r = bmesh.ops.create_cone(fb, cap_ends=True, segments=6, radius1=.017, radius2=.013, depth=d.length)
            R = d.normalized().to_track_quat("Z", "Y").to_matrix().to_4x4()
            for v in r["verts"]: v.co = T(*((a + b) / 2)) @ R @ v.co
        # 5 two lumbar bands with silver lips and vents, and the lower back
        for i, (zt, zb) in enumerate(((2.95, 2.69), (2.67, 2.43))):
            w0, w1 = .84 - i * .02, .83 - (i + 1) * .02
            panel(up, m([(CH + .03, zt), (w0, zt), (w1, zb), (CH + .03, zb)]), .036, .008)
            boxbm(trim, ((w0 - CH - .03), .016, .018), T(s * (CH + .03 + (w0 - CH - .03) / 2), BY - .05, zt - .01))
            for v in range(3): boxbm(up, (.1, .02, .014), T(s * (.45 + v * .12), BY - .046, (zt + zb) / 2) @ RY(s * 25))
            bolt(trim, s * (w0 - .05), zt - .06, BY - .046)
        panel(lo, m([(CH + .03, 2.39), (.8, 2.39), (.77, 2.08), (CH + .03, 2.08)]), .036, .008)
        boxbm(trim, (.8 - CH - .03, .016, .016), T(s * (CH + .03 + (.8 - CH - .03) / 2), BY - .046, 2.38))
        # 6 lit seams beside the channel and under the scapula plates
        boxbm(gl, (.016, .01, 1.84), T(s * (CH + .012), BY - .02, 2.97))
        boxbm(gl, (.52, .01, .012), T(s * (CH + .29), BY - .02, 3.29) @ RY(s * 4))
    for k in range(13): boxbm(lo if k > 10 else up, (2 * CH - .02, .012, .03), T(0, BY - .018, 3.85 - k * .145))
    finish(up, PLATE, "PlateUpper", "PlateUpper", .005)
    finish(lo, PLATE, "PlateLower", "PlateLower", .005)
    finish(trim, SIL, "PlateTrim", "PlateTrim", .003)
    obj(gl, gm, "PlateGlow", False, "PlateGlow")
    obj(sc, SCAR, "ScarEdge", True, "ScarEdge")
    obj(fb, FIBRE, "Fibre", True, "Fibre")
    skinlines()

def skinlines():
    """thin seam lines cut into the synthetic skin, and running on out across the real skin round it"""
    bm = bmesh.new(); W = .009
    def line(x0, z0, x1, z1, y=BY - .05):
        d = V((x1 - x0, 0, z1 - z0)); L = d.length; a = math.degrees(math.atan2(d.z, d.x))
        boxbm(bm, (L, .006, W), T((x0 + x1) / 2, y, (z0 + z1) / 2) @ RY(-a))
    for s in (1, -1):
        # on the scapula plate: an inset panel outline and a diagonal split
        line(s * .26, 3.78, s * .74, 3.78); line(s * .74, 3.78, s * .76, 3.5); line(s * .76, 3.5, s * .64, 3.36); line(s * .26, 3.4, s * .64, 3.36)
        line(s * .45, 3.78, s * .38, 3.4)
        # on the lumbar bands and the lower back: short vertical splits
        for z0, z1, y in ((2.93, 2.71, BY - .046), (2.65, 2.45, BY - .046), (2.37, 2.1, BY - .046)):
            line(s * .32, z0, s * .32, z1, y); line(s * .68, z0, s * .66, z1, y)
        # out across the real skin: over the shoulder, round the side, down the hip
        Y = BY - .002
        line(s * .9, 3.72, s * .99, 3.72, Y); boxbm(bm, (W, .2, .006), T(s * .995, BY + .1, 3.72))
        line(s * .9, 3.0, s * .99, 3.02, Y); boxbm(bm, (W, .3, .006), T(s * .995, BY + .15, 3.02))
        line(s * .55, 3.92, s * .55, 4.0, Y); boxbm(bm, (.006, .35, W), T(s * .55, BY + .175, 4.003))
        line(s * .9, 2.2, s * .99, 2.24, Y)
    line(-.16, 3.95, -.16, 4.0, BY - .002); line(.16, 3.95, .16, 4.0, BY - .002)  # up into the neck
    obj(bm, SEAM, "SkinLines", False, "SkinLines")

ACTIVE = "active" in sys.argv
body(); build(active=ACTIVE); backplate(ACTIVE)
tris = {}
for k, L in PIECES.items(): tris[k] = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in L)
print("KAIROS4 tris", tris)

# ---------------------------------------------------------------- export the back for the game (one GLB, split at the waist)
if "export" in sys.argv:
    EX = os.path.join(HERE, "game"); os.makedirs(EX, exist_ok=True)
    keep = {"PlateUpper": "Plate", "PlateLower": "Plate", "PlateTrim": "Trim", "PlateGlow": "Glow", "ScarEdge": "Scar", "Fibre": "Fibre", "SkinLines": "Seam"}
    for o in list(S.objects):
        if o.name not in keep: bpy.data.objects.remove(o)
    made = []
    for o in list(S.objects):
        for upper in (True, False):
            bm = bmesh.new(); bm.from_mesh(o.data)
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, 2.41), plane_no=(0, 0, 1), clear_inner=upper, clear_outer=not upper)
            if len(bm.faces) < 2: bm.free(); continue
            me = bpy.data.meshes.new("m"); bm.to_mesh(me); bm.free(); me.materials.append(o.data.materials[0])
            n = keep[o.name] + ("U" if upper else "L")
            if n in bpy.data.objects:  # PlateUpper/PlateLower both give Plate: join into one per half
                ob = bpy.data.objects[n]; tmp = bpy.data.objects.new("tmp", me); S.collection.objects.link(tmp)
                for x in S.objects: x.select_set(False)
                tmp.select_set(True); ob.select_set(True); bpy.context.view_layer.objects.active = ob; bpy.ops.object.join()
            else:
                ob = bpy.data.objects.new(n, me); S.collection.objects.link(ob); made.append(ob)
        bpy.data.objects.remove(o)
    for n, z in (("RefU", 3.2), ("RefL", 2.2)):  # markers at the torso centres: the pieces are placed relative to these in Studio
        bm = bmesh.new(); boxbm(bm, (.1, .1, .1), T(0, 0, z)); obj(bm, SIL, n)
    for x in S.objects: x.select_set(x.type == "MESH")
    bpy.ops.export_scene.gltf(filepath=os.path.join(EX, "KairosBackKit.glb"), export_format="GLB", use_selection=True, export_yup=True)
    for x in S.objects:
        if x.type == "MESH": print("PIECE", x.name, sum(len(p.vertices) - 2 for p in x.data.polygons), [round(c, 3) for c in x.dimensions])
    raise SystemExit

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
def light(loc, e, size, col=(1, 1, 1), tgt=(0, -0.5, 3.2)):
    d = bpy.data.lights.new("l", "AREA"); d.energy = e; d.size = size; d.color = col
    o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc; o.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler()
light((-5, -7, 8), 650, 3, (1, .93, .85)); light((6, -6, 4), 480, 2.5, (.7, .9, 1)); light((0, -3, 9), 250, 2, (1, 1, 1)); light((4, 3, 5), 300, 3, (.6, 1, .85))
cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C
def shot(n, loc, tgt, lens, res=(1200, 1200)):
    k = .5 if draft else 1; S.render.resolution_x, S.render.resolution_y = int(res[0] * k), int(res[1] * k)
    cam.lens = lens; C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler(); S.render.filepath = os.path.join(RD, n + ".png"); bpy.ops.render.render(write_still=True); print("DONE", n)
if "render" in sys.argv:
    tag = "_active" if ACTIVE else ""
    shot("hero" + tag, (-2.9, -5.0, 4.3), (0, -0.55, 3.05), 50, (1200, 1500))
    if not ACTIVE:
        shot("back", (0, -6.6, 3.3), (0, -0.55, 3.0), 56)
        shot("side", (-6.8, -2.4, 3.6), (0, -0.4, 3.1), 58)
        shot("close", (-0.9, -2.4, 3.7), (0, -0.55, 3.3), 46)
        shot("shoulder", (2.6, -2.2, 5.0), (0.5, -0.4, 3.6), 46)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "KairosSpine_v4.blend"))
