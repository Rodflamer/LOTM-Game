"""Gravebound tome (original): blender -b -P make_tome.py -- [draft] [bake]
Bind pose: covers open flat along +-X, pages face +Y, five leaves stand up along +Y. Spine along Z. Character space after export."""
import bpy, bmesh, math, os, sys, random
from mathutils import Vector as V, Matrix as M, noise
HERE = os.path.dirname(os.path.abspath(__file__)); draft, BAKE = "draft" in sys.argv, "bake" in sys.argv; rnd = random.Random(5)
src = open(os.path.join(HERE, "make_game.py"), encoding="utf8").read()                     # share the stone materials
i = src.index("def node("); j = src.index("PIECE = {}")
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; VL = bpy.context.view_layer
exec(src[i:j])
W, H, TH, BW_, BT, SP = .86, 1.22, .055, .78, .085, .115                                    # cover w/h/thickness, block w/thickness, half spine
# ---------------------------------------------------------------- page texture: charred parchment with angular scratch marks (made up)
N = 512; px = []; em = []; marks = []
for row in range(11):
    y = .12 + row * .074; x = .13
    while x < .85:
        w = rnd.uniform(.02, .06)
        if rnd.random() < .86: marks.append((x, y, w, rnd.random(), rnd.random() < .14))
        x += w + rnd.uniform(.012, .03)
def seg(px_, py, ax, ay, bx, by):
    dx, dy = bx - ax, by - ay; t = max(0, min(1, ((px_ - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy + 1e-9))); return math.hypot(px_ - ax - dx * t, py - ay - dy * t)
LN = []
for x, y, w, r_, hot in marks:
    h = .036; LN.append((x, y, x + w * .3, y + h, hot)); LN.append((x + w * .3, y + h, x + w * .7, y + h * (.1 + .5 * r_), hot))
    if r_ > .4: LN.append((x + w * .7, y + h * (.1 + .5 * r_), x + w, y + h, hot))
grid = {}
for l in LN:
    for gx in range(int(min(l[0], l[2]) * 24) - 1, int(max(l[0], l[2]) * 24) + 2):
        for gy in range(int(min(l[1], l[3]) * 24) - 1, int(max(l[1], l[3]) * 24) + 2): grid.setdefault((gx, gy), []).append(l)
for yy in range(N):
    for xx in range(N):
        u, v = xx / N, yy / N; n = noise.fractal(V((u * 6, v * 6, 2)), .9, 2, 4) * .5 + .5; edge = min(u, 1 - u, v, 1 - v); burn = max(0, min(1, (edge - .015 - .05 * n) / .07)); c = [(.30 + .10 * n) * burn + .012, (.225 + .075 * n) * burn + .009, (.155 + .05 * n) * burn + .007]; e = 0
        for l in grid.get((int(u * 24), int(v * 24)), ()):
            d = seg(u, v, *l[:4]); k = max(0, min(1, (.0062 - d) / .0022))
            if k > 0: c = [a * (1 - k) + b * k for a, b in zip(c, (.60, .012, .014) if l[4] else (.02, .014, .012))]; e = max(e, k if l[4] else 0)
        px += c + [1]; em += [e, e, e, 1]
def img(n, d): im = bpy.data.images.new(n, N, N); im.pixels = d; im.pack(); return im
PC, PE = img("PageC", px), img("PageE", em); PE.colorspace_settings.name = "Non-Color"
PAGE = bpy.data.materials.new("Page"); PAGE.use_nodes = True; nt = PAGE.node_tree; b = nt.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = .9; uvn = node(nt, "ShaderNodeUVMap"); uvn.uv_map = "Src"
tc, te = node(nt, "ShaderNodeTexImage"), node(nt, "ShaderNodeTexImage"); tc.image, te.image = PC, PE
for t in (tc, te): nt.links.new(uvn.outputs[0], t.inputs[0])
nt.links.new(tc.outputs[0], b.inputs["Base Color"]); b.inputs["Emission Color"].default_value = (.95, .004, .006, 1); ml = node(nt, "ShaderNodeMath", operation="MULTIPLY"); ml.inputs[1].default_value = 2.4; nt.links.new(te.outputs[0], ml.inputs[0]); nt.links.new(ml.outputs[0], b.inputs["Emission Strength"])
EDGE = plain("PageEdge", (.16, .115, .075), .95); HIDE_ = plain("Hide", (.018, .014, .014), .62); IRON = stone("Iron", (.012, .012, .014), (.05, .05, .055), (.20, .19, .19), .42, .014)
PARTS = []
def obj(bm, mat, w, smooth=False, uv=None):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = smooth
    me = bpy.data.meshes.new("p"); bm.to_mesh(me); bm.free(); me.materials.append(mat); o = bpy.data.objects.new("p", me); S.collection.objects.link(o)
    if not me.uv_layers: me.uv_layers.new(name="Src")
    for v in me.vertices:
        d = w(v.co) if callable(w) else {w: 1}
        for k, x in d.items():
            if x > .001: (o.vertex_groups.get(k) or o.vertex_groups.new(name=k)).add([v.index], x, "REPLACE")
    PARTS.append(o); return o
def hull(P, mat, w):
    bm = bmesh.new(); [bm.verts.new(p) for p in P]; bmesh.ops.convex_hull(bm, input=bm.verts); return obj(bm, mat, w)
def box(x0, x1, y0, y1, z0, z1, mat, w, c=0):
    return hull([V((x + (c if x == x0 else -c) * a, y, z + (c if z == z0 else -c) * (1 - a))) for x in (x0, x1) for z in (z0, z1) for y in (y0, y1) for a in ((0, 1) if c else (0,))], mat, w)
for s, nm in ((1, "R"), (-1, "L")):
    g = "T_Cover" + nm; a, e = sorted((s * SP, s * (SP + W))); box(a, e, -TH, 0, -H / 2, H / 2, HIDE_, g, .03)
    for z in (-H / 2, H / 2):                                                              # iron corner claws
        cz = z; cx = s * (SP + W); sz = 1 if z > 0 else -1
        hull([V((cx + .02 * s, y, cz + .02 * sz)) for y in (-TH - .03, .02)] + [V((cx - s * .26, y, cz + .02 * sz)) for y in (-TH - .03, .015)] + [V((cx + .02 * s, y, cz - sz * .26)) for y in (-TH - .03, .015)], IRON, g)
        hull([V((cx - s * .02, -TH - .02, cz - sz * .02)), V((cx - s * .10, -TH - .02, cz - sz * .02)), V((cx - s * .02, -TH - .02, cz - sz * .10)), V((cx + s * .07, -TH + .01, cz + sz * .09)), V((cx - s * .04, -TH - .07, cz - sz * .04))], OBS, g)
    for k in range(3):                                                                     # split basalt plates on the cover
        z = (-.30, .02, .33)[k]; w = rnd.uniform(.22, .30); x = s * (SP + W * rnd.uniform(.44, .56)); P = []
        for y, q in ((-TH + .01, 1), (-TH - .035, .8)): P += [V((x + sx * w * q * rnd.uniform(.8, 1), y, z + sz * .13 * q * rnd.uniform(.75, 1))) for sx in (-1, 1) for sz in (-1, 1)]
        hull(P, ROCK, g)
    p = (s * (SP + .04), -.5); pts = [p]                                                   # rift: a jagged red crack from corner to corner
    for k in range(7): pts.append((s * (SP + .04 + W * .115 * (k + 1)), -.5 + (k + 1) * .137 + (.06 if k % 2 else -.05)))
    for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
        d = V((x1 - x0, 0, z1 - z0)).normalized(); n = V((-d.z, 0, d.x)); wd = .017
        for mat, ww, y in ((OBS, .040, -TH - .042), (RED, wd, -TH - .052)): hull([V((x, yy, z)) + n * ww * q + d * .012 * r_ for x, z, r_ in ((x0, z0, -1), (x1, z1, 1)) for q in (-1, 1) for yy in (-TH, y)], mat, g)
    a, e = sorted((s * (SP + .005), s * (SP + .005 + BW_))); g = "T_Block" + nm            # page block
    o = box(a, e, .0, BT, -H / 2 + .05, H / 2 - .05, EDGE, g); bm = bmesh.new(); uv = bm.loops.layers.uv.new("Src"); f = bm.faces.new([bm.verts.new(V(q)) for q in ((a + .004, BT + .004, -H / 2 + .054), (e - .004, BT + .004, -H / 2 + .054), (e - .004, BT + .004, H / 2 - .054), (a + .004, BT + .004, H / 2 - .054))])
    for lp, c in zip(f.loops, ((0, 0), (1, 0), (1, 1), (0, 1))): lp[uv].uv = c
    obj(bm, PAGE, g)
box(-SP - .012, SP + .012, -TH - .02, -.0, -H / 2, H / 2, HIDE_, "T_Root", .02)
for z in (-.45, -.15, .15, .45): hull([V((x, y, z + dz)) for x, y in ((-SP - .03, -.01), (SP + .03, -.01), (-SP * .7, -TH - .065), (SP * .7, -TH - .065)) for dz in (-.045, .045)], IRON, "T_Root")
hull([V((SP + W - .02, y, z)) for y in (-TH - .03, .20) for z in (-.09, .09)] + [V((SP + W + .05, y, z)) for y in (-TH - .03, .20) for z in (-.07, .07)], IRON, "T_CoverR")   # clasp
BN = {"T_Root": (V((0, -.04, -.3)), V((0, -.04, .3)), None)}
for s, nm in ((1, "R"), (-1, "L")):
    BN["T_Cover" + nm] = (V((s * SP, 0, 0)), V((s * (SP + W), 0, 0)), "T_Root"); BN["T_Block" + nm] = (V((s * SP, 0, 0)), V((s * (SP + BW_), 0, 0)), "T_Cover" + nm)
LF, LH = .74, H / 2 - .07
for k in range(5):
    x = (k - 2) * .012; par = "T_Root"
    for q in range(3): nm = "T_P%d_%d" % (k + 1, q + 1); BN[nm] = (V((x, .02 + LF * q / 3, 0)), V((x, .02 + LF * (q + 1) / 3, 0)), par); par = nm
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("Src"); C = 6; th = .004
    def wt(p, k=k):
        t = max(0, min(2.999, (p.y - .02) / LF * 3)); i_ = int(t); f = t - i_; n = "T_P%d_%d" % (k + 1, i_ + 1)
        if f < .35 and i_ > 0: return {n: .5 + f / .7, "T_P%d_%d" % (k + 1, i_): .5 - f / .7}
        if f > .65 and i_ < 2: return {n: 1 - (f - .65) / .7, "T_P%d_%d" % (k + 1, i_ + 2): (f - .65) / .7}
        return {n: 1}
    rows = [[[bm.verts.new(V((x + sd * th, .02 + LF * c / C, z))) for z in (-LH, LH)] for c in range(C + 1)] for sd in (-1, 1)]
    for si, g in enumerate(rows):
        for c in range(C):
            q = (g[c][0], g[c + 1][0], g[c + 1][1], g[c][1]); f = bm.faces.new(q if si else q[::-1]); u = lambda v: ((v.co.y - .02) / LF, (v.co.z + LH) / (2 * LH))
            for lp in f.loops: a_, b_ = u(lp.vert); lp[uv].uv = (a_ if si else 1 - a_, b_)
    ring = lambda g: [g[c][0] for c in range(C + 1)] + [g[c][1] for c in range(C, -1, -1)]; A_, B_ = ring(rows[0]), ring(rows[1])
    for a_ in range(len(A_)):
        n_ = (a_ + 1) % len(A_); f = bm.faces.new((A_[a_], A_[n_], B_[n_], B_[a_]))
        for lp in f.loops: lp[uv].uv = (.004, .004)
    obj(bm, PAGE, wt)
# holster: an iron cradle with two straps (its own rigid piece, modelled round the closed book at the origin)
HOL = []; keep, PARTS = PARTS, HOL
for z0, z1 in ((-.62, -.36), (.12, .26)): box(-.24, .24, -.14, .40, z0, z1, IRON if z0 < 0 else HIDE_, "x", .02)
box(-.30, -.22, -.14, .40, -.60, .45, HIDE_, "x", .02); HOL, PARTS = PARTS, keep
def only(*o):
    bpy.ops.object.select_all(action="DESELECT")
    for x in o: x.select_set(True)
    VL.objects.active = o[0]
def join(obs, n): only(*obs); bpy.ops.object.join(); o = VL.objects.active; o.name = o.data.name = n; return o
TOME, HOLS = join(PARTS, "Tome"), join(HOL, "Holster"); HOLS.vertex_groups.clear()
ad = bpy.data.armatures.new("Tome_Rig"); AR = bpy.data.objects.new("Tome_Rig", ad); S.collection.objects.link(AR); VL.objects.active = AR; bpy.ops.object.mode_set(mode="EDIT")
for n, (h, t, par) in BN.items():
    e = ad.edit_bones.new(n); e.head, e.tail = h, t; e.align_roll(V((0, 0, 1)) if n != "T_Root" else V((0, 1, 0)))
    if par: e.parent = ad.edit_bones[par]
bpy.ops.object.mode_set(mode="OBJECT"); TOME.parent = AR; TOME.modifiers.new("a", "ARMATURE").object = AR
bm = bmesh.new(); bm.from_mesh(TOME.data); print("TOME tris", sum(len(f.verts) - 2 for f in bm.faces), "bones", len(BN), "open", sum(1 for e in bm.edges if len(e.link_faces) == 1)); bm.free()
def pose(op, leaves):
    for s, nm in ((1, "R"), (-1, "L")): pb = AR.pose.bones["T_Cover" + nm]; pb.rotation_mode = "XYZ"; pb.rotation_euler = (0, 0, s * math.radians(90 * (1 - op)))
    for k, a in enumerate(leaves):
        for q in range(3): pb = AR.pose.bones["T_P%d_%d" % (k + 1, q + 1)]; pb.rotation_mode = "XYZ"; pb.rotation_euler = (0, 0, math.radians(a * (.75, .16, .09)[q]))
    VL.update()
S.render.engine = "CYCLES"; S.cycles.samples = 28 if draft else 80; S.cycles.use_denoising = True
try:
    pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
    for d in pr.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
if not BAKE:
    S.render.resolution_x = S.render.resolution_y = 640 if draft else 1100; S.view_settings.view_transform = "Standard"; w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.36, .38, .40, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .7
    for loc, e, sz in (((3, 4, 4), 260, 2), ((-4, 3, 2), 180, 2), ((0, -5, 3), 260, 2)):
        d = bpy.data.lights.new("l", "AREA"); d.energy = e; d.size = sz; o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc; o.rotation_euler = (-V(loc)).to_track_quat("-Z", "Y").to_euler()
    cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C; cam.lens = 60
    def shot(n, loc, tgt=(0, .1, 0)): C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler(); S.render.filepath = os.path.join(HERE, "renders", n + ".png"); bpy.ops.render.render(write_still=True)
    HOLS.hide_render = True; pose(1, (-80, -62, 8, 66, 80)); shot("t_open", (.9, 4.2, 1.5)); pose(1, (-82, -76, -30, 70, 80)); shot("t_flip", (-1.9, 3.6, 1.2)); pose(.0, (0,) * 5); shot("t_closed", (3.2, 1.2, 1.2), (0, .4, 0)); shot("t_back", (2.2, -2.8, 1.0), (0, .3, 0)); pose(1, (-80, -62, 8, 66, 80)); shot("t_cover", (.5, -4.2, .8)); HOLS.hide_render = False; pose(0, (0,) * 5); shot("t_holster", (3.0, 2.2, 1.0), (0, .3, 0))
else:
    S.cycles.use_denoising = False; pose(1, (0,) * 5)
    for pb in AR.pose.bones: pb.rotation_euler = (0, 0, 0)
    VL.update(); S.cycles.samples = 32; OBS_ = [TOME, HOLS]
    for o in OBS_:
        o.data.uv_layers.new(name="UVMap"); o.data.uv_layers.active = o.data.uv_layers["UVMap"]; o.data.set_sharp_from_angle(angle=math.radians(30))
        for p in o.data.polygons: p.use_smooth = True
    only(*OBS_); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(46), island_margin=.002); bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(margin=.002, rotate=True); bpy.ops.object.mode_set(mode="OBJECT"); INFO = {}; TEX = {}
    for m in {m for o in OBS_ for m in o.data.materials}:
        n, l = m.node_tree.nodes, m.node_tree.links; b = n["Principled BSDF"]; bc = b.inputs["Base Color"]; e = n.new("ShaderNodeEmission"); t = n.new("ShaderNodeTexImage"); n.active = t; INFO[m] = dict(e=e, t=t, l=l, b=b, out=next(x for x in n if x.type == "OUTPUT_MATERIAL"), src=bc.links[0].from_socket if bc.is_linked else None, col=tuple(bc.default_value), rough=b.inputs["Roughness"].default_value, em=te.outputs[0] if m is PAGE else None)
        if m is PAGE: l.remove(b.inputs["Emission Strength"].links[0]); b.inputs["Emission Strength"].default_value = 0
    for k in ("Color", "Normal", "Rough", "Emit"):
        im = bpy.data.images.new("Tome" + k, 2048, 2048); im.colorspace_settings.name = "sRGB" if k == "Color" else "Non-Color"
        for m, i in INFO.items():
            i["t"].image = im; c = i["e"].inputs["Color"]
            for x in list(c.links): i["l"].remove(x)
            if k == "Normal": i["l"].new(i["b"].outputs[0], i["out"].inputs[0]); continue
            if k == "Color":
                if i["src"]: i["l"].new(i["src"], c)
                else: c.default_value = (.90, .012, .016, 1) if m is RED else i["col"]
            elif k == "Rough": c.default_value = (i["rough"],) * 3 + (1,)
            elif i["em"]: i["l"].new(i["em"], c)
            else: c.default_value = (1, 1, 1, 1) if m is RED else (0, 0, 0, 1)
            i["l"].new(i["e"].outputs[0], i["out"].inputs[0])
        only(*OBS_); bpy.ops.object.bake(type="NORMAL" if k == "Normal" else "EMIT", use_clear=True, margin=8); im.scale(1024, 1024); im.filepath_raw = os.path.join(HERE, "textures", "Tome_%s.png" % k); im.file_format = "PNG"; im.save(); TEX[k] = im; print("BAKED", k)
    m = bpy.data.materials.new("GW_Tome"); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links; b = n["Principled BSDF"]
    def t(k): x = n.new("ShaderNodeTexImage"); x.image = TEX[k]; return x.outputs[0]
    l.new(t("Color"), b.inputs["Base Color"]); l.new(t("Rough"), b.inputs["Roughness"]); nm = n.new("ShaderNodeNormalMap"); l.new(t("Normal"), nm.inputs["Color"]); l.new(nm.outputs[0], b.inputs["Normal"])
    for o in OBS_:
        o.data.materials.clear(); o.data.materials.append(m); o.data.uv_layers.remove(o.data.uv_layers["Src"])
        for p in o.data.polygons: p.material_index = 0
        vs = [v.co for v in o.data.vertices]; c = [(min(v[i] for v in vs) + max(v[i] for v in vs)) / 2 for i in range(3)]; print("CEN %s={%.4f,%.4f,%.4f} size %s" % (o.name, c[0], c[2], -c[1], [round(max(v[i] for v in vs) - min(v[i] for v in vs), 3) for i in range(3)]))
    only(TOME, HOLS, AR); bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "export", "Tome.glb"), export_format="GLB", use_selection=True, export_apply=False, export_yup=True, export_skins=True, export_animations=False, export_tangents=True, export_influence_nb=4); print("TOME exported")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "Tome_baked.blend" if BAKE else "Tome.blend"))
