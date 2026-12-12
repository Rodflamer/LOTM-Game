"""KAIROS SPINE - an original back implant concept for the Item tester time-slow sprint (E).
Reads as a 'speedware' spinal implant (chevron vertebra plates, heat-sink fins, a light rail down the spine) without copying any
existing design. Signature: the rail's light runs the same spectrum as the after-images (green at the neck -> pink at the base).
blender -b -P make_kairos.py -- [draft]      front = +Y (the back faces -Y), z up, studs, R15-sized body"""
import bpy, bmesh, math, os, sys
from mathutils import Vector as V, Matrix as M
HERE = os.path.dirname(os.path.abspath(__file__)); RD = os.path.join(HERE, "renders"); os.makedirs(RD, exist_ok=True)
draft = "draft" in sys.argv
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene
GROUP = "Implant"; objs = {}
def mat(n, c, r=.5, metal=0., emit=0., ec=None, coat=0.):
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = r; b.inputs["Metallic"].default_value = metal; b.inputs["Coat Weight"].default_value = coat
    if emit: b.inputs["Emission Color"].default_value = (*(ec or c), 1); b.inputs["Emission Strength"].default_value = emit
    return m
SPECTRUM = [(0.0, (0.10, 1.0, 0.35)), (0.3, (0.05, 0.9, 0.85)), (0.55, (0.15, 0.35, 1.0)), (0.8, (0.55, 0.15, 1.0)), (1.0, (1.0, 0.15, 0.6))]
def glowmat(n, strength, z0, z1):
    """emission along world z: green at z1 (top) -> pink at z0 (bottom)"""
    m = bpy.data.materials.new(n); m.use_nodes = True; nt = m.node_tree; L = nt.links; nt.nodes.remove(nt.nodes["Principled BSDF"])
    tc = nt.nodes.new("ShaderNodeTexCoord"); sp = nt.nodes.new("ShaderNodeSeparateXYZ"); L.new(tc.outputs["Object"], sp.inputs[0])
    mr = nt.nodes.new("ShaderNodeMapRange"); mr.inputs["From Min"].default_value = z1; mr.inputs["From Max"].default_value = z0; L.new(sp.outputs[2], mr.inputs["Value"])
    rp = nt.nodes.new("ShaderNodeValToRGB"); e = rp.color_ramp.elements
    e[0].position, e[0].color = SPECTRUM[0][0], (*SPECTRUM[0][1], 1); e[1].position, e[1].color = SPECTRUM[-1][0], (*SPECTRUM[-1][1], 1)
    for p, c in SPECTRUM[1:-1]: x = e.new(p); x.color = (*c, 1)
    L.new(mr.outputs[0], rp.inputs[0])
    em = nt.nodes.new("ShaderNodeEmission"); em.inputs["Strength"].default_value = strength; L.new(rp.outputs[0], em.inputs["Color"])
    L.new(em.outputs[0], nt.nodes["Material Output"].inputs["Surface"]); return m
GUN = mat("Gunmetal", (.035, .038, .045), .32, .9, coat=.3); CER = mat("Ceramic", (.62, .64, .66), .38, 0, coat=.6); DARK = mat("Rubber", (.012, .012, .014), .7)
SUIT, SKIN, PANT = mat("Suit", (.03, .032, .036), .8), mat("Skin", (.42, .30, .24), .7), mat("Pants", (.02, .022, .028), .8)
def obj(bm, m, smooth=False, name=None):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = smooth
    me = bpy.data.meshes.new(name or GROUP); bm.to_mesh(me); bm.free(); me.materials.append(m)
    o = bpy.data.objects.new(name or GROUP, me); S.collection.objects.link(o); objs.setdefault(GROUP, []).append(o); return o
def prism(pts2d, depth, X, m, bev=0.012):
    """an extruded flat polygon (in x/z), depth along -y (out of the back)"""
    bm = bmesh.new(); a = [bm.verts.new((x, 0, z)) for x, z in pts2d]; f = bm.faces.new(a)
    r = bmesh.ops.extrude_face_region(bm, geom=[f]); vs = [v for v in r["geom"] if isinstance(v, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, vec=(0, -depth, 0), verts=vs)
    if bev: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bev, segments=1, affect="EDGES")
    bm.transform(X); return obj(bm, m)
def box(size, X, m, bev=.04, seg=2):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts: v.co = V((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
    if bev: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bev, segments=seg, affect="EDGES")
    bm.transform(X); return obj(bm, m, True)
def tube(pts, r, m, n=10):
    bm = bmesh.new(); rows = []
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); s = t.cross(V((1, 0, 0))).normalized(); w = s.cross(t)
        rows.append([bm.verts.new(p + (s * math.cos(2 * math.pi * j / n) + w * math.sin(2 * math.pi * j / n)) * r) for j in range(n)])
    for a, b in zip(rows, rows[1:]):
        for j in range(n): bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
    bm.faces.new(rows[0][::-1]); bm.faces.new(rows[-1]); return obj(bm, m, True)
T = lambda *a: M.Translation(V(a)); RX, RY, RZ = (lambda d: M.Rotation(math.radians(d), 4, "X")), (lambda d: M.Rotation(math.radians(d), 4, "Y")), (lambda d: M.Rotation(math.radians(d), 4, "Z"))

# ---------------------------------------------------------------- the player (R15 blocks), back at y = -0.5
def body(X, pose=None, mats=None):
    global GROUP
    g0 = GROUP; GROUP = "Body"; m = mats or {}
    pose = pose or {}
    def P(k): return pose.get(k, (0, 0, 0))
    TOR = X @ T(0, 0, 2.0) @ RX(P("waist")[0])
    box((1.96, 0.98, 0.44), X @ T(0, 0, 2.2), m.get("pant", PANT)); box((1.98, 1.0, 1.6), TOR @ T(0, 0, 1.0), m.get("suit", SUIT), .08)
    box((1.15, 1.1, 1.15), TOR @ T(0, 0, 2.38) @ RX(P("neck")[0]), m.get("skin", SKIN), .2, 3)
    for s, k in ((1, "R"), (-1, "L")):
        A = TOR @ T(1.48 * s, 0, 1.45) @ RX(P("arm" + k)[0]) @ RY(P("arm" + k)[1] * s); box((0.96, 0.98, 1.95), A @ T(0, 0, -0.75), m.get("suit", SUIT), .08)
        Lg = X @ T(0.5 * s, 0, 2.0) @ RX(P("leg" + k)[0]); box((0.96, 0.98, 2.0), Lg @ T(0, 0, -1.0), m.get("pant", PANT), .08)
    GROUP = g0; return TOR

# ---------------------------------------------------------------- the implant
def implant(TOR, glow):
    """TOR: upper-torso frame (its z=0 at the waist, back face at y=-0.5)"""
    global GROUP
    GROUP = "Implant"
    BK = TOR @ T(0, -0.5, 0)  # on the back surface
    NV = 6; ztop, zbot = 1.48, 0.3
    zs = [ztop - (ztop - zbot) * i / (NV - 1) for i in range(NV)]
    # base rail: a recessed channel plate, then the light rail floating in it
    prism([(-0.1, ztop + 0.12), (0.1, ztop + 0.12), (0.08, zbot - 0.12), (-0.08, zbot - 0.12)], 0.05, BK, DARK, .008)
    tube([BK @ V((0, -0.075, ztop + 0.08 - (ztop - zbot + 0.16) * i / 30)) for i in range(31)], 0.034, glow, 8)
    for i, z in enumerate(zs):
        k = 1 - i / (NV - 1) * 0.42  # plates shrink down the back
        w, h = 0.52 * k, 0.2 * (0.8 + 0.2 * k)
        # chevron vertebra: a V pointing down, split in the middle so the light rail shows through
        for s in (1, -1):
            pts = [(s * 0.05, z + h * .5), (s * w, z + h * .62), (s * (w + .04), z + h * .2), (s * .09, z - h * .55), (s * .05, z - h * .35)]
            prism(pts if s > 0 else pts[::-1], 0.07, BK @ T(0, -0.045, 0), GUN, .01)
            prism([(s * (w * .45), z + h * .36), (s * (w * .86), z + h * .44), (s * (w * .78), z + h * .22), (s * (w * .40), z + h * .1)] [::(1 if s > 0 else -1)], 0.012, BK @ T(0, -0.115, 0), CER, .004)
            # heat-sink fins: thin blades swept out and down, angled away from the back
            for f in range(2):
                L = (0.44 - 0.08 * f) * k; fz = z + h * (.1 - .28 * f)
                X = BK @ T(s * (w + .02), -0.06, fz) @ RZ(0) @ RY(s * -(28 + 10 * f)) @ RX(-14)
                prism([(0, .02), (s * L, -.05 - .1 * L), (s * L * .92, -.09 - .1 * L), (0, -.03)][::(1 if s > 0 else -1)], 0.022, X @ T(0, 0.011, 0), GUN, .004)
        # a glowing slit across each plate (the indicator)
        prism([(-w * .7, z - h * .02), (w * .7, z - h * .02), (w * .62, z - h * .1), (-w * .62, z - h * .1)], 0.01, BK @ T(0, -0.118, 0), glow, 0)
    # the core between the shoulder blades: a hex aperture on the second plate
    C = BK @ T(0, -0.13, zs[1])
    hexo = [(math.cos(math.radians(30 + 60 * i)) * .21, math.sin(math.radians(30 + 60 * i)) * .21) for i in range(6)]
    prism(hexo, 0.05, C, GUN, .012)
    for i in range(6):
        a0, a1 = math.radians(60 * i + 8), math.radians(60 * i + 52)
        prism([(math.cos(a0) * .1, math.sin(a0) * .1), (math.cos(a0) * .16, math.sin(a0) * .16), (math.cos(a1) * .16, math.sin(a1) * .16), (math.cos(a1) * .1, math.sin(a1) * .1)], 0.012, C @ T(0, -0.05, 0), glow, 0)
    # two data jacks at the neck
    for s in (1, -1):
        J = BK @ T(s * 0.16, -0.06, ztop + 0.2)
        tube([J @ V((0, 0, 0)), J @ V((0, -0.09, 0.03))], 0.045, GUN, 12)
        tube([J @ V((0, -0.088, 0.03)), J @ V((0, -0.1, 0.034))], 0.034, glow, 12)
    # mounting brackets to the skin
    for z in (ztop + 0.12, zbot - 0.12):
        box((0.62, 0.05, 0.06), BK @ T(0, -0.02, z), GUN, .015, 1)

GLOW_ON = glowmat("GlowOn", 2.6, 0.2 + 2.0, 1.75 + 2.0)
GLOW_IDLE = mat("GlowIdle", (.06, .32, .14), .5, 0, .35, ec=(.1, 1, .4))
TOR = body(M.Identity(4)); implant(TOR, GLOW_ON)
tris = {g: sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in L) for g, L in objs.items()}
print("KAIROS tris", tris)

# ---------------------------------------------------------------- scene
S.render.engine = "CYCLES"; S.cycles.samples = 32 if draft else 140; S.cycles.use_denoising = True
try:
    pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
    for d in pr.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
S.view_settings.view_transform = "AgX"; S.view_settings.look = "AgX - Medium High Contrast"
w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; bg = w.node_tree.nodes["Background"]; bg.inputs[0].default_value = (.03, .045, .05, 1); bg.inputs[1].default_value = 1
bpy.ops.mesh.primitive_plane_add(size=120, location=(0, 0, 0)); bpy.context.object.data.materials.append(mat("Floor", (.025, .03, .033), .35, .2))
def light(loc, e, size, col=(1, 1, 1), tgt=(0, 0, 3.4)):
    d = bpy.data.lights.new("l", "AREA"); d.energy = e; d.size = size; d.color = col
    o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc; o.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler()
light((-6, -8, 8), 700, 4, (.85, .95, 1)); light((7, -6, 5), 500, 3, (.6, 1, .85)); light((0, 9, 6), 400, 5, (1, .55, .8)); light((4, 6, 9), 300, 4)
cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C
def shot(n, loc, tgt, lens, res=(1200, 1200)):
    k = .5 if draft else 1; S.render.resolution_x, S.render.resolution_y = int(res[0] * k), int(res[1] * k)
    cam.lens = lens; C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler(); S.render.filepath = os.path.join(RD, n + ".png"); bpy.ops.render.render(write_still=True); print("DONE", n)
shot("hero", (-4.2, -7.4, 4.6), (0, -0.4, 3.15), 50, (1200, 1500))
shot("back", (0, -9, 3.3), (0, -0.5, 3.2), 55)
shot("side", (-9, -0.6, 3.4), (0, -0.5, 3.2), 50)
shot("close", (-1.1, -3.0, 4.2), (0, -0.55, 3.6), 55)
# idle: the same implant with the rail dimmed to one calm green
for o in objs["Implant"]:
    for i, ms in enumerate(o.data.materials):
        if ms == GLOW_ON: o.data.materials[i] = GLOW_IDLE
shot("idle", (0, -9, 3.3), (0, -0.5, 3.2), 55)
for o in objs["Implant"]:
    for i, ms in enumerate(o.data.materials):
        if ms == GLOW_IDLE: o.data.materials[i] = GLOW_ON
# in use: a line of after-images in the same spectrum, running pose
run = {"waist": (16, 0, 0), "armR": (-45, 6, 0), "armL": (50, 6, 0), "legR": (35, 0, 0), "legL": (-40, 0, 0), "neck": (-10, 0, 0)}
for o in list(objs["Body"]) + list(objs["Implant"]): o.hide_render = True
TOR = body(T(0, 0, 0) @ RZ(180), run); implant(TOR, GLOW_ON)
import colorsys
for i in range(1, 9):
    x = 0.5 - 0.5 * math.cos(i * 0.38); hue = 0.33 + 0.57 * x
    c = colorsys.hsv_to_rgb(hue, .85, .9)
    gm = mat("ghost%d" % i, c, .5, 0, 0.9 - 0.06 * i, ec=c)
    b = bpy.data.materials["ghost%d" % i]; nd = b.node_tree.nodes["Principled BSDF"]; nd.inputs["Alpha"].default_value = .62 - .05 * i
    ph = run if i % 2 == 0 else {"waist": (16, 0, 0), "armR": (50, 6, 0), "armL": (-45, 6, 0), "legR": (-40, 0, 0), "legL": (35, 0, 0), "neck": (-10, 0, 0)}
    body(T(0, i * 1.35, 0) @ RZ(180), ph, {"suit": gm, "pant": gm, "skin": gm})
shot("inuse", (-11, -3, 4.2), (0, 4.5, 2.7), 42, (1600, 1000))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "KairosSpine.blend"))
