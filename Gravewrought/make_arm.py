"""Gravewrought arm, redesign (original): blender -b -P make_arm.py -- [draft]
R6-style block, pitch black: matte body, polished cut plates, stepped pauldron with five horns, forearm fins, block fist."""
import bpy, bmesh, math, json, os, sys, random
from mathutils import Vector as V, Matrix as M
HERE = os.path.dirname(os.path.abspath(__file__)); draft, BAKE = "draft" in sys.argv, "bake" in sys.argv; rnd = random.Random(3)
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene
def mat(n, c, rough, spec, coat=0, bev=.016):
    m = bpy.data.materials.new(n); m.use_nodes = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = rough; b.inputs["Specular IOR Level"].default_value = spec; b.inputs["Coat Weight"].default_value = coat; b.inputs["Coat Roughness"].default_value = .12
    if bev: w = nt.nodes.new("ShaderNodeBevel"); w.samples = 8; w.inputs["Radius"].default_value = bev; nt.links.new(w.outputs[0], b.inputs["Normal"])
    return m
MATTE, POL, HORN = mat("Matte", (.0016, .0016, .0018), .72, .22), mat("Polished", (.0007, .0007, .0008), .24, .5, .25), mat("Horn", (.0010, .0010, .0011), .42, .35)
SKIN, CLOTH, PANTS = mat("Skin", (.40, .30, .24), .6, .4, 0, 0), mat("Cloth", (.30, .31, .33), .85, .3, 0, 0), mat("Pants", (.14, .145, .16), .85, .3, 0, 0)
PIECE = {}
def obj(bm, m, piece, smooth=False):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = smooth
    me = bpy.data.meshes.new(piece); bm.to_mesh(me); bm.free(); me.materials.append(m); o = bpy.data.objects.new(piece, me); S.collection.objects.link(o); PIECE.setdefault(piece, []).append(o); return o
CX = -1.5
def loft(rows, m, piece, smooth=False):
    bm = bmesh.new(); R = [[bm.verts.new(p) for p in r] for r in rows]; n = len(R[0])
    for a, b in zip(R, R[1:]):
        for j in range(n): bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
    bm.faces.new(R[0][::-1]); bm.faces.new(R[-1]); return obj(bm, m, piece, smooth)
def octo(h, z, c, hy=None, cx=CX, cy=0):
    hy = hy or h; return [V((cx + x, cy + y, z)) for x, y in ((-h + c, -hy), (h - c, -hy), (h, -hy + c), (h, hy - c), (h - c, hy), (-h + c, hy), (-h, hy - c), (-h, -hy + c))]
def block(piece, secs, m=MATTE): return loft([octo(h, z, c) for h, z, c in secs], m, piece)
def place(face, d):                                       # (u, z) on a face of the block, pushed out to distance d from its axis
    return {"F": lambda u, z: V((CX + u, d, z)), "B": lambda u, z: V((CX - u, -d, z)), "O": lambda u, z: V((CX - d, u, z)), "I": lambda u, z: V((CX + d, -u, z))}[face]
def plate(piece, face, pts, d0, d1, m, ch=.035):          # a cut plate with a wide clean chamfer
    cu, cz = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
    def inset(k):
        out = []
        for u, z in pts: l = math.hypot(u - cu, z - cz) or 1; s = max(0, 1 - k / l); out.append((cu + (u - cu) * s, cz + (z - cz) * s))
        return out
    return loft([[place(face, d)(u, z) for u, z in q] for d, q in ((d0, pts), (d1 - ch * .7, pts), (d1, inset(ch * 1.5)))], m, piece)
def horn(piece, b0, dr, bk, L, r, sides=8, n=13):
    pts = [b0 + dr * L * t + bk * L * t * t for t in [i / (n - 1) for i in range(n)]]; rows = []; up = V((0, 1, .2)).normalized()
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized(); s = t.cross(up).normalized(); q = s.cross(t); k = i / (n - 1); rr = r * (1 - k) ** .8 + .004
        rows.append([p + (s * math.cos(2 * math.pi * j / sides) * .82 + q * math.sin(2 * math.pi * j / sides) * 1.12) * rr for j in range(sides)])
    return loft(rows, HORN, piece, True)
# ------------------------------------------------ upper arm
block("Upper", [(.46, -.02, .06), (.50, .02, .08), (.50, .80, .08)])
for f in "FBO":                                           # two-layer chevrons, pointing down the arm
    plate("Upper", f, [(-.45, .84), (.45, .84), (.45, .40), (0, .06), (-.45, .40)], .48, .545, MATTE)
    plate("Upper", f, [(-.31, .84), (.31, .84), (.31, .52), (0, .28), (-.31, .52)], .53, .585, POL)
plate("Upper", "I", [(-.42, .78), (.42, .78), (.42, .10), (-.42, .10)], .48, .52, MATTE)
block("Upper", [(.56, .78, .12), (.615, .84, .14), (.615, .96, .14), (.52, 1.04, .14)]); block("Upper", [(.46, 1.02, .12), (.46, 1.07, .12), (.36, 1.13, .12)], POL)      # stepped pauldron
for f in "FBO": plate("Upper", f, [(-.40, .945), (.40, .945), (.34, .855), (-.34, .855)], .60, .645, POL, .022)
# ------------------------------------------------ forearm
block("Fore", [(.42, .10, .06), (.47, .04, .08), (.47, -.62, .08), (.50, -.70, .09)])
loft([[V((CX + x, math.cos(a) * r, .04 + math.sin(a) * r)) for a in [2 * math.pi * j / 16 for j in range(16)]] for x, r in ((-.50, .34), (-.46, .40), (.46, .40), (.50, .34))], POL, "Fore", False)        # elbow drum
for f in "FBO":
    for s in (1, -1):
        p = [(s * .10, .0), (s * .43, .0), (s * .45, -.56), (s * .22, -.64), (s * .06, -.34)]; plate("Fore", f, p if s > 0 else p[::-1], .45, .525, MATTE)
    if f != "O": plate("Fore", f, [(0, .02), (.085, -.22), (0, -.62), (-.085, -.22)], .46, .575, POL, .03)                                  # raised keel
plate("Fore", "I", [(-.40, -.02), (.40, -.02), (.40, -.60), (-.40, -.60)], .45, .495, MATTE)
block("Fore", [(.52, -.66, .11), (.565, -.69, .12), (.565, -.77, .12), (.50, -.81, .11)]); block("Fore", [(.575, -.715, .12), (.585, -.725, .12), (.585, -.745, .12), (.575, -.755, .12)], POL)     # cuff
for k, (z, L) in enumerate(((-.10, .30), (-.31, .40), (-.52, .28))):                                                            # three swept fins on the outside
    a = [V((CX - .50, y, zz)) for y, zz in ((-.085, z - .09), (.085, z - .09), (.085, z + .07), (-.085, z + .07))]; m_ = [V((CX - .50 - L * .55, y, zz)) for y, zz in ((-.035, z + .02), (.035, z + .02), (.035, z + .16), (-.035, z + .16))]; e = [V((CX - .50 - L, y, zz)) for y, zz in ((-.004, z + .27), (.004, z + .27), (.004, z + .29), (-.004, z + .29))]; loft([a, m_, e], HORN, "Fore")
# ------------------------------------------------ fist
block("Hand", [(.44, -.80, .08), (.49, -.84, .09), (.49, -1.06, .09), (.43, -1.13, .09)])
for f in "BO": plate("Hand", f, [(-.36, -.86), (.36, -.86), (.30, -1.06), (-.30, -1.06)], .47, .52, MATTE, .025)
for k in range(4):
    x = (k - 1.5) * .235; w = .105
    for z0, z1, y0, y1, mm in ((-.97, -.85, .46, .62, MATTE), (-1.13, -.985, .42, .60, MATTE)):
        c = .022; loft([[V((CX + x + a * (w - cc), y, z)) for a, z in ((-1, z0 + cc), (1, z0 + cc), (1, z1 - cc), (-1, z1 - cc))] for y, cc in ((y0, 0), (y1 - .03, 0), (y1, c))], mm, "Hand")
    loft([[V((CX + x + a * w * q, y, -.91 + b * .05 * q)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, q in ((.60, .62), (.64, .55), (.72, .04))], POL, "Hand")       # knuckle studs
loft([[V((CX + .50 + dx, y + a * .13, z)) for a, dx in ((-1, 0), (1, 0), (1, .09), (-1, .09))] for y, z in ((.30, -.84), (.36, -.95), (.44, -1.05))], MATTE, "Hand")       # thumb
# ------------------------------------------------ report, player, renders
rep = {n: sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in obs) for n, obs in PIECE.items()}; op = 0
for obs in PIECE.values():
    for o in obs: bm = bmesh.new(); bm.from_mesh(o.data); op += sum(1 for e in bm.edges if len(e.link_faces) != 2); bm.free()
print("ARM tris", rep, "open", op)
if BAKE:
    OB = {}
    def only(*o):
        bpy.ops.object.select_all(action="DESELECT")
        for x in o: x.select_set(True)
        bpy.context.view_layer.objects.active = o[0]
    for n, obs in PIECE.items(): only(*obs); bpy.ops.object.join(); o = bpy.context.view_layer.objects.active; o.name = o.data.name = n; OB[n] = o; o.data.uv_layers.new(name="UVMap"); o.data.set_sharp_from_angle(angle=math.radians(30)); [setattr(p, "use_smooth", True) for p in o.data.polygons]
    obs = list(OB.values()); only(*obs); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(46), island_margin=.002); bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(margin=.002, rotate=True); bpy.ops.object.mode_set(mode="OBJECT")
    S.render.engine = "CYCLES"; S.cycles.samples = 32; S.cycles.use_denoising = False; TEX = {}; INFO = {}
    for m in {m for o in obs for m in o.data.materials}:
        n, l = m.node_tree.nodes, m.node_tree.links; e = n.new("ShaderNodeEmission"); t = n.new("ShaderNodeTexImage"); n.active = t; b = n["Principled BSDF"]; INFO[m] = (e, t, l, b, next(x for x in n if x.type == "OUTPUT_MATERIAL"), tuple(b.inputs["Base Color"].default_value), b.inputs["Roughness"].default_value)
    for k in ("Color", "Normal", "Rough"):
        im = bpy.data.images.new("Arm" + k, 2048, 2048); im.colorspace_settings.name = "sRGB" if k == "Color" else "Non-Color"
        for e, t, l, b, out, c, r in INFO.values():
            t.image = im
            if k == "Normal": l.new(b.outputs[0], out.inputs[0])
            else: e.inputs["Color"].default_value = c if k == "Color" else (r, r, r, 1); l.new(e.outputs[0], out.inputs[0])
        only(*obs); bpy.ops.object.bake(type="NORMAL" if k == "Normal" else "EMIT", use_clear=True, margin=8); im.scale(1024, 1024); im.filepath_raw = os.path.join(HERE, "textures", "Arm_%s.png" % k); im.file_format = "PNG"; im.save(); TEX[k] = im
    m = bpy.data.materials.new("GW_Arm"); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links; b = n["Principled BSDF"]
    def t(k): x = n.new("ShaderNodeTexImage"); x.image = TEX[k]; return x.outputs[0]
    l.new(t("Color"), b.inputs["Base Color"]); l.new(t("Rough"), b.inputs["Roughness"]); nm = n.new("ShaderNodeNormalMap"); l.new(t("Normal"), nm.inputs["Color"]); l.new(nm.outputs[0], b.inputs["Normal"])
    for o in obs:
        o.data.materials.clear(); o.data.materials.append(m); [setattr(p, "material_index", 0) for p in o.data.polygons]; vs = [v.co for v in o.data.vertices]; c = [(min(v[i] for v in vs) + max(v[i] for v in vs)) / 2 for i in range(3)]; print("CEN %s={%.4f,%.4f,%.4f}" % (o.name, c[0], c[2], -c[1]))
    only(*obs); bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "export", "Arm.glb"), export_format="GLB", use_selection=True, export_apply=True, export_yup=True, export_tangents=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "Arm_baked.blend")); print("ARM exported"); sys.exit(0)
parts = json.load(open(os.path.join(HERE, "..", "Rigs", "r15_rest.json")))["parts"]; rb = lambda p: V((p[0], -p[2], p[1]))
for n, p in parts.items():
    if n in ("HumanoidRootPart", "LeftUpperArm", "LeftLowerArm", "LeftHand"): continue
    bpy.ops.mesh.primitive_cube_add(size=1, location=rb(p["pos"])); o = bpy.context.object; o.scale = (p["size"][0], p["size"][2], p["size"][1]); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True); m = o.modifiers.new("b", "BEVEL"); m.width = .22 if n == "Head" else .06; m.segments = 4
    for f in o.data.polygons: f.use_smooth = True
    o.data.materials.append(SKIN if n == "Head" or "Hand" in n or "LowerArm" in n else PANTS if "Leg" in n or "Foot" in n or n == "LowerTorso" else CLOTH)
EYE = mat("Eye", (.02, .02, .025), .5, .5, 0, 0)
for sx in (-.2, .2): bpy.ops.mesh.primitive_uv_sphere_add(radius=.075, segments=16, ring_count=8, location=rb(parts["Head"]["pos"]) + V((sx, .575, .06))); bpy.context.object.scale = (1, .25, 1.35); bpy.context.object.data.materials.append(EYE)
fl = min(rb(p["pos"]).z - p["size"][1] / 2 for p in parts.values()); bpy.ops.mesh.primitive_plane_add(size=90, location=(0, 0, fl)); bpy.context.object.data.materials.append(mat("Floor", (.42, .42, .43), .9, .2, 0, 0))
S.render.engine = "CYCLES"; S.cycles.samples = 28 if draft else 96; S.cycles.use_denoising = True
try:
    pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
    for d in pr.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
S.render.resolution_x = S.render.resolution_y = 700 if draft else 1200; S.view_settings.view_transform = "Standard"; w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.55, .56, .58, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .55
for loc, e, sx, sy in (((-7, 4, 3), 420, .7, 5), ((-5, 8, 5), 380, 1.2, 4), ((-8, -4, 4), 520, .8, 5), ((5, 6, 6), 300, 3, 3), ((3, -8, 5), 420, 3, 3)):      # tall strip lights, so polished black shows its planes
    d = bpy.data.lights.new("l", "AREA"); d.shape = "RECTANGLE"; d.size, d.size_y = sx, sy; d.energy = e; o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc; o.rotation_euler = (V((-1.2, 0, .2)) - V(loc)).to_track_quat("-Z", "Y").to_euler()
cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C
def shot(n, loc, tgt, lens): cam.lens = lens; C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler(); S.render.filepath = os.path.join(HERE, "renders", n + ".png"); bpy.ops.render.render(write_still=True)
A = (-1.65, 0, .25)
shot("a_full", (-4.5, 13, 1.8), (-.2, 0, -.1), 52); shot("a_hero", (-6.2, 4.6, 1.7), A, 58); shot("a_front", (-2.2, 8.5, .6), A, 62); shot("a_out", (-9, .4, .6), A, 62); shot("a_back", (-5.4, -6.0, 1.5), A, 58); shot("a_fist", (-4.2, 3.4, -.3), (-1.5, .1, -.75), 60)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "Arm_redesign.blend"))
