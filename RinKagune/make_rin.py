"""Rin Kagune 1 (original design). blender -b -P make_rin.py -- [draft]   (run make_maps.py first)
Four scaled tendrils growing straight out of the lower back: overlapping keeled scales, belly plates, two winding veins,
and a scaled, flattened tip with a vein along each edge. All scales lie flat. Straight skinned meshes, 16 bones each. Front = +Y, studs."""
import bpy, bmesh, math, json, os, sys
from mathutils import Vector as V, Matrix as M, Quaternion as Q
HERE = os.path.dirname(os.path.abspath(__file__)); A = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
draft = "draft" in A; what = next((a for a in A if a in ("stills", "clip", "all")), "stills")
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; VL = bpy.context.view_layer
NB, RINGS, SIDES = 16, 64, 18
def smooth(a, c, x): x = max(0, min(1, (x - a) / (c - a))); return x * x * (3 - 2 * x)

# ---------------------------------------------------------------- materials
def node(nt, t, **kw):
    n = nt.nodes.new(t)
    for k, v in kw.items(): setattr(n, k, v)
    return n
def muscle():
    m = bpy.data.materials.new("Muscle"); m.use_nodes = True; nt = m.node_tree; L = nt.links; bs = nt.nodes["Principled BSDF"]
    def img(n, data=True):
        t = node(nt, "ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(HERE, "textures", n + ".png")); t.interpolation = "Cubic"
        if data: t.image.colorspace_settings.name = "Non-Color"
        return t
    c = img("Scale_Color", False); L.new(c.outputs[0], bs.inputs["Base Color"]); L.new(img("Scale_Rough").outputs[0], bs.inputs["Roughness"])
    bp = node(nt, "ShaderNodeBump"); bp.inputs["Strength"].default_value = 1; bp.inputs["Distance"].default_value = .026; L.new(img("Scale_Height").outputs[0], bp.inputs["Height"]); L.new(bp.outputs[0], bs.inputs["Normal"])
    bs.inputs["Coat Weight"].default_value = .12; bs.inputs["Coat Roughness"].default_value = .3
    em = node(nt, "ShaderNodeMath", operation="MULTIPLY"); em.inputs[1].default_value = 1.1; L.new(img("Scale_Vein").outputs[0], em.inputs[0]); L.new(em.outputs[0], bs.inputs["Emission Strength"]); bs.inputs["Emission Color"].default_value = (1, .004, .012, 1); return m
def scute():
    m = bone(); m.name = "Scute"; nt = m.node_tree
    for n in nt.nodes:
        if n.type == "VALTORGB" and n.color_ramp.elements[0].color[0] < .2 and n.color_ramp.elements[0].position < .5: n.color_ramp.elements[0].color, n.color_ramp.elements[1].color = (.030, .002, .006, 1), (.16, .008, .018, 1)
        if n.type == "MIX": n.inputs["A"].default_value = (.46, .05, .06, 1)
    nt.nodes["Principled BSDF"].inputs["Roughness"].default_value = .3; return m
def bone():
    m = bpy.data.materials.new("Bone"); m.use_nodes = True; nt = m.node_tree; L = nt.links; bs = nt.nodes["Principled BSDF"]
    tc = node(nt, "ShaderNodeTexCoord"); nz = node(nt, "ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 9; nz.inputs["Detail"].default_value = 9; L.new(tc.outputs["Object"], nz.inputs["Vector"])
    rp = node(nt, "ShaderNodeValToRGB"); e = rp.color_ramp.elements; e[0].position, e[0].color = .34, (.075, .075, .085, 1); e[1].position, e[1].color = .66, (.36, .345, .33, 1); L.new(nz.outputs["Fac"], rp.inputs[0])
    bv = node(nt, "ShaderNodeBevel"); bv.samples = 6; bv.inputs["Radius"].default_value = .03; g = node(nt, "ShaderNodeNewGeometry"); d = node(nt, "ShaderNodeVectorMath", operation="DOT_PRODUCT"); L.new(bv.outputs[0], d.inputs[0]); L.new(g.outputs["Normal"], d.inputs[1])
    r2 = node(nt, "ShaderNodeValToRGB"); r2.color_ramp.elements[0].position = .90; r2.color_ramp.elements[1].position = .985; L.new(d.outputs["Value"], r2.inputs[0])
    mx = node(nt, "ShaderNodeMix", data_type="RGBA"); mx.inputs["A"].default_value = (.52, .50, .46, 1); L.new(rp.outputs[0], mx.inputs["B"]); L.new(r2.outputs[0], mx.inputs["Factor"]); L.new(mx.outputs["Result"], bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value = .42; bp = node(nt, "ShaderNodeBump"); bp.inputs["Strength"].default_value = .4; bp.inputs["Distance"].default_value = .02; L.new(nz.outputs["Fac"], bp.inputs["Height"]); L.new(bp.outputs[0], bs.inputs["Normal"]); return m
def flesh():
    m = bpy.data.materials.new("Flesh"); m.use_nodes = True; nt = m.node_tree; L = nt.links; bs = nt.nodes["Principled BSDF"]
    tc = node(nt, "ShaderNodeTexCoord"); mp = node(nt, "ShaderNodeMapping"); mp.inputs["Scale"].default_value = (4, 4, 4); L.new(tc.outputs["Object"], mp.inputs[0])
    nz = node(nt, "ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 2.2; nz.inputs["Detail"].default_value = 2; nz.inputs["Distortion"].default_value = .8; L.new(mp.outputs[0], nz.inputs["Vector"])
    rp = node(nt, "ShaderNodeValToRGB"); e = rp.color_ramp.elements; e[0].position, e[0].color = .30, (.052, .0025, .007, 1); e[1].position, e[1].color = .74, (.17, .005, .015, 1); L.new(nz.outputs["Fac"], rp.inputs[0]); L.new(rp.outputs[0], bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value = .36; bp = node(nt, "ShaderNodeBump"); bp.inputs["Strength"].default_value = .35; bp.inputs["Distance"].default_value = .02; L.new(nz.outputs["Fac"], bp.inputs["Height"]); L.new(bp.outputs[0], bs.inputs["Normal"]); return m
def plain(n, c, r=.6, emit=0):
    m = bpy.data.materials.new(n); m.use_nodes = True; bs = m.node_tree.nodes["Principled BSDF"]; bs.inputs["Base Color"].default_value = (*c, 1); bs.inputs["Roughness"].default_value = r
    if emit: bs.inputs["Emission Color"].default_value = (*c, 1); bs.inputs["Emission Strength"].default_value = emit
    return m
MUS, BON, SCU = muscle(), bone(), scute(); SKIN, CLOTH, PANTS, EYE = plain("Skin", (.40, .30, .24)), plain("Cloth", (.055, .06, .07), .8), plain("Pants", (.035, .037, .045), .85), plain("Eye", (.02, .02, .025))

# ---------------------------------------------------------------- one tendril, straight along +Z, back (dorsal) = +X
def radius(s, r):                                      # thick root, a muscle belly, long taper
    return r * (.78 + .34 * smooth(0, .12, s) * (1 - smooth(.12, .5, s)) + .12 * math.sin(min(s, .6) / .6 * math.pi)) * (1 - .70 * smooth(.38, 1, s) ** 1.25)
SS = [i / 52 * .90 for i in range(53)] + [.90 + .10 * math.sin(math.pi / 2 * k / 12) for k in range(1, 13)]   # dense rings round the tip
def section(s, a, r):                                  # the last part flattens and widens into a tongue with a soft groove on top
    t = smooth(.76, .92, s); end = math.sqrt(max(0, 1 - (max(0, s - .88) / .12) ** 1.9)); end = max(end, .06)
    c, d = math.cos(a), math.sin(a); wide = 1 + .85 * t; thin = .88 + (.50 - .88) * t
    x, y = r * c * (1 + .05 * max(0, c) ** 3 * (1 - t)), r * d * .88
    x = r * c * (1 - t) + r * thin * (abs(c) ** .9) * (1 if c > 0 else -1) * t
    x -= r * .10 * t * max(0, c) * math.exp(-(d / .28) ** 2)
    return x * (.30 + .70 * end), y * wide * end
def tendril(name, L, R, twist):
    bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); cl = bm.verts.layers.float_color.new("mask"); sl = bm.verts.layers.float.new("s"); rl = bm.verts.layers.float.new("rigid")
    rows = []
    for s in SS:
        rr = radius(s, R) * (1 + .10 * (1 - smooth(0, .06, s))); row = []
        for j in range(SIDES):
            a = 2 * math.pi * j / SIDES; x, y = section(s, a, rr)
            v = bm.verts.new((x, y, s * L)); v[cl] = (0, s, 0, 1); v[sl] = s; row.append(v)
        rows.append(row)
    for i in range(RINGS):
        for j in range(SIDES):
            k = (j + 1) % SIDES; f = bm.faces.new((rows[i][j], rows[i][k], rows[i + 1][k], rows[i + 1][j])); f.smooth = True
            for lp, (u, w) in zip(f.loops, ((j, i), (j + 1, i), (j + 1, i + 1), (j, i + 1))): lp[uvl].uv = (u / SIDES, SS[w])
    for row, sgn in ((rows[0], -1), (rows[-1], 1)): bm.faces.new(row if sgn > 0 else row[::-1])
    def solid(rings, s, cap=True, mat=1):
        vs = [[bm.verts.new(p) for p in r] for r in rings]
        for r in vs:
            for v in r: v[cl] = (0, s, 0, 1); v[sl] = s; v[rl] = 1
        n = len(vs[0]); fs = []
        for a, b_ in zip(vs, vs[1:]):
            for j in range(n): fs.append(bm.faces.new((a[j], a[(j + 1) % n], b_[(j + 1) % n], b_[j])))
        if cap: fs += [bm.faces.new(vs[0][::-1]), bm.faces.new(vs[-1])]
        for f in fs: f.material_index = mat; f.smooth = False
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); ss = [(v[sl], v[rl]) for v in bm.verts]; tris = sum(len(f.verts) - 2 for f in bm.faces)
    op = sum(1 for e in bm.edges if len(e.link_faces) != 2); bm.free()
    me.materials.append(MUS); o = bpy.data.objects.new(name, me); S.collection.objects.link(o)
    ad = bpy.data.armatures.new(name + "_Rig"); ar = bpy.data.objects.new(name + "_Rig", ad); S.collection.objects.link(ar); VL.objects.active = ar
    bpy.ops.object.mode_set(mode="EDIT"); prev = None
    for i in range(NB):
        e = ad.edit_bones.new("B%02d" % i); e.head, e.tail = (0, 0, L * i / NB), (0, 0, L * (i + 1) / NB); e.align_roll(V((1, 0, 0))); e.parent = prev; e.use_connect = prev is not None; prev = e
    bpy.ops.object.mode_set(mode="OBJECT"); vg = [o.vertex_groups.new(name="B%02d" % i) for i in range(NB)]
    for i, (s, rig) in enumerate(ss):
        x = max(0, min(NB - 1, s * NB - .5)); a = int(x); t = smooth(0, 1, x - a); c = min(a + 1, NB - 1)
        if rig and s < 1: a = c = int(round(x)); t = 0
        vg[a].add([i], 1 - t if c != a else 1, "REPLACE")
        if c != a and t > 0: vg[c].add([i], t, "REPLACE")
    md = o.modifiers.new("a", "ARMATURE"); md.object = ar; o.parent = ar
    print("LASH", name, "tris", tris, "open", op); return dict(o=o, ar=ar, L=L)

# ---------------------------------------------------------------- R15 player (measured rest sizes)
parts = json.load(open(os.path.join(HERE, "..", "Rigs", "r15_rest.json")))["parts"]
def rb(p): return V((p[0], -p[2], p[1]))
for n, p in parts.items():
    if n == "HumanoidRootPart": continue
    bpy.ops.mesh.primitive_cube_add(size=1, location=rb(p["pos"])); o = bpy.context.object; o.name = n
    o.scale = (p["size"][0], p["size"][2], p["size"][1]); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    m = o.modifiers.new("b", "BEVEL"); m.width = .22 if n == "Head" else .09; m.segments = 5
    for f in o.data.polygons: f.use_smooth = True
    o.data.materials.append(SKIN if n == "Head" or "Hand" in n or "LowerArm" in n else PANTS if "Leg" in n or "Foot" in n or n == "LowerTorso" else CLOTH)
hp, hs = rb(parts["Head"]["pos"]), parts["Head"]["size"]
for sx in (-.2, .2):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.075, segments=16, ring_count=8, location=hp + V((sx, hs[2] / 2 - .005, .06))); o = bpy.context.object; o.scale = (1, .25, 1.35); o.data.materials.append(EYE)
lt = parts["LowerTorso"]; LT = rb(lt["pos"]); BACK = LT.y - lt["size"][2] / 2; ut = parts["UpperTorso"]; WAIST = LT.z + lt["size"][1] / 2
FLOOR = min(rb(p["pos"]).z - p["size"][1] / 2 for p in parts.values())
GZ = WAIST + .06
SOCK = {"UR": V((.36, BACK + .14, GZ + .26)), "UL": V((-.36, BACK + .14, GZ + .26)), "LR": V((.42, BACK + .14, GZ - .36)), "LL": V((-.42, BACK + .14, GZ - .36))}
# the flesh it grows out of: a collar round every tendril, tendons spreading over the back, all one surface
import random
random.seed(7); bm = bmesh.new()
def blob(c, r, sc=(1, 1, 1), rot=None):
    m_ = M.Translation(c) @ (rot or Q()).to_matrix().to_4x4() @ M.Diagonal((*sc, 1)); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=r, matrix=m_)
def tendon(p, q, r0, r1, bend=0):
    n = 14; side = V((-(q - p).z, 0, (q - p).x)).normalized()
    for k in range(n + 1):
        t = k / n; c = p.lerp(q, t) + side * bend * math.sin(math.pi * t) + side * .02 * math.sin(t * 9); r = r0 + (r1 - r0) * t ** .8; c.y = BACK + r * .25; blob(c, r, (1, .8, 1))
for k, c in SOCK.items():
    up = k[0] == "U"; sx = 1 if k[1] == "R" else -1; d = V((sx * .42, -.82, .34 if up else -.12)).normalized(); rot = d.to_track_quat("Z", "X"); b = .40 if up else .325
    for h, f in ((-.16, 1.62), (-.10, 1.46), (-.03, 1.30), (.05, 1.17), (.13, 1.06), (.19, .99)): blob(c + V((0, 0, 0)) + d * h, b * f * .94, (1, 1, .42), rot)
tendon(SOCK["UR"], SOCK["UL"], .20, .20); tendon(SOCK["LR"], SOCK["LL"], .17, .17); tendon(SOCK["UR"], SOCK["LR"], .21, .18, -.03); tendon(SOCK["UL"], SOCK["LL"], .21, .18, .03)
blob(V((0, BACK + .10, GZ - .03)), .34, (1, .75, 1.15))
me = bpy.data.meshes.new("Root"); bm.to_mesh(me); bm.free(); me.materials.append(flesh()); RO = bpy.data.objects.new("Root", me); S.collection.objects.link(RO)
rm = RO.modifiers.new("r", "REMESH"); rm.mode = "VOXEL"; rm.voxel_size = .022; rm.use_smooth_shade = True; sm = RO.modifiers.new("s", "SMOOTH"); sm.iterations = 26
dc = RO.modifiers.new("d", "DECIMATE"); dc.ratio = .055
VL.update(); e = RO.evaluated_get(bpy.context.evaluated_depsgraph_get()).data; e.calc_loop_triangles(); print("LASH root tris", len(e.loop_triangles))
T = {"UR": tendril("UR", 6.6, .40, 2.4), "UL": tendril("UL", 6.6, .40, -2.4), "LR": tendril("LR", 5.2, .32, -2.0), "LL": tendril("LL", 5.2, .32, 2.0)}

# ---------------------------------------------------------------- posing: directions along the length, integrated, so the length never changes
REST = {"UR": [(.45, -.85, .35), (.75, -.35, .75), (.75, .0, 1.0), (.55, .80, .80), (.25, 1.0, -.10), (.15, .60, -.90)],
        "LR": [(.60, -.80, -.10), (.95, -.35, .10), (1.0, .10, -.25), (.75, .45, -.75), (.35, .75, -.55), (.0, 1.0, .10)]}
STRIKE = {"UR": [(.40, -.85, .30), (.80, -.10, .75), (.30, .75, .60), (-.12, 1.0, .02), (-.10, 1.0, -.08), (-.10, 1.0, -.10)],
          "UL": [(.45, -.85, .40), (.75, -.50, .75), (.55, -.10, 1.0), (.0, .75, 1.0), (-.30, 1.0, .25), (-.2, .85, -.55)],
          "LR": [(.60, -.80, -.10), (1.0, -.1, .0), (.75, .70, -.1), (.1, 1.0, .05), (-.02, 1.0, .0), (.0, 1.0, .0)],
          "LL": [(.60, -.80, -.10), (1.0, -.35, .0), (1.0, .0, -.5), (.60, .20, -1.0), (.40, .30, -1.0), (.2, .7, -.4)]}
COIL = {"UR": [(.5, -.85, .2), (.75, -.55, .4), (.35, -.45, 1.0), (-.65, -.35, .85), (-.85, -.40, -.4), (.3, -.75, -.75)],
        "LR": [(.6, -.8, -.1), (.8, -.6, -.3), (.25, -.65, -.9), (-.8, -.5, -.3), (-.4, -.7, .75), (.7, -.5, .4)]}
def direction(ks, s):
    x = s * (len(ks) - 1); i = min(int(x), len(ks) - 2); t = x - i; P = [V(k).normalized() for k in ks]
    a, p, q, d = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
    return (.5 * ((2 * p) + (q - a) * t + (2 * a - 5 * p + 4 * q - d) * t * t + (3 * p - a - 3 * q + d) * t ** 3)).normalized()
def disc(t, th):
    for k in range(11):
        f = k / 10; r = 2 - 1.75 * f ** .9; a = math.radians(th + 250 * f); t.append((r * math.cos(a), 1.95 + .75 * f, .7 + r * math.sin(a)))
    return t
PTS = {"UR": disc([(1.2, -.5, .9), (2, .2, 1.3), (2.15, 1.2, 1.3)], 30), "LR": disc([(1.2, -.5, -.6), (1.7, .2, -1.2), (1.5, 1.3, -1.45)], -60), "UL": disc([(-1, -.6, 1.2), (-1.3, 0, 2.2), (-1, 1.15, 2.6)], 120), "LL": disc([(-1.2, -.5, -.1), (-2.05, .2, .1), (-2.2, 1.2, 0)], 210)}
def resolve(pts, sock, L):
    P = [V((0, 0, 0))] + [V((0, BACK, GZ)) + V(p) - sock for p in pts]; out = []
    for k in range(201):
        x = k / 200 * (len(P) - 1); i = min(int(x), len(P) - 2); t = x - i; a, b, c, d = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    acc = [0]
    for a, b in zip(out, out[1:]): acc.append(acc[-1] + (b - a).length)
    def at(l):
        for k in range(200):
            if acc[k + 1] >= l: return out[k].lerp(out[k + 1], (l - acc[k]) / max(1e-6, acc[k + 1] - acc[k]))
        return out[-1]
    q = [at(acc[-1] * i / NB) for i in range(NB + 1)]; return [(q[i + 1] - q[i]).normalized() for i in range(NB)], acc[-1] / L
def pose(keys, ph=0, amp=.0, shield=False):
    for n, tn in T.items():
        sx = 1 if n[1] == "R" else -1; ks = keys.get(n) or keys[n[0] + "R"]; off = {"UR": 0, "UL": 1.9, "LR": 3.4, "LL": 5.0}[n]
        dirs, stretch = resolve(PTS[n], SOCK[n], tn["L"]) if shield else (None, 1); seg = tn["L"] / NB * stretch; pos = SOCK[n].copy(); prev = None; dors = V((0, 0, 1)) if True else None; mats = []
        for i in range(NB):
            s = (i + .5) / NB; d = direction(ks, s); d = dirs[i] if shield else V((d.x * sx, d.y, d.z))
            w = amp * smooth(0, .75, s)                                                           # the wave travels out to the tip, each joint late
            d = Q((0, 0, 1), w * math.sin(ph + off - s * 4.2)) @ d; d = Q((1, 0, 0), w * .7 * math.sin(ph * 1 + off * 1.3 - s * 4.8 + 1)) @ d
            d.normalize()
            dors = dors if prev is None else prev.rotation_difference(d) @ dors
            x = (dors - d * dors.dot(d)).normalized()                                            # dorsal side
            z = x.cross(d); mats.append((pos.copy(), x, d, z)); pos = pos + d * seg; prev = d; dors = x
        ar = tn["ar"]; r0 = ar.data.bones["B00"].matrix_local.to_3x3()
        for i, (p, x, d, z) in enumerate(mats):
            pb = ar.pose.bones["B%02d" % i]; rest = ar.data.bones[pb.name].matrix_local.to_3x3()
            F = M((x, d.cross(x), d)).transposed()                                                # mesh axes: X dorsal, Z along
            pb.matrix = M.Translation(p) @ (F @ rest).to_4x4(); VL.update()
        tn["tip"] = mats[-1][0]

# ---------------------------------------------------------------- scene
S.render.engine = "CYCLES"; S.cycles.samples = 24 if draft else 72; S.cycles.use_denoising = True
try:
    pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
    for d in pr.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
S.render.resolution_x, S.render.resolution_y = (720, 720) if draft else (1300, 1300); S.view_settings.view_transform = "AgX"; S.view_settings.look = "AgX - Medium High Contrast"
w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.17, .19, .22, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .55
bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, FLOOR)); bpy.context.object.data.materials.append(plain("Floor", (.10, .105, .12), .9))
def light(loc, e, size, col=(1, 1, 1)):
    d = bpy.data.lights.new("l", "AREA"); d.energy = e; d.size = size; d.color = col; o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc; o.rotation_euler = (V((0, 0, 0)) - V(loc)).to_track_quat("-Z", "Y").to_euler()
light((6, 8, 8), 1100, 4, (1, .96, .9)); light((-8, 4, 5), 650, 5, (.8, .88, 1)); light((-4, -9, 6), 1200, 4, (.85, .9, 1)); light((7, -7, 3), 700, 3, (1, .9, .8))
cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C
def shot(name, loc, tgt, lens):
    cam.lens = lens; C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler(); S.render.filepath = os.path.join(HERE, "renders", name + ".png"); bpy.ops.render.render(write_still=True); print("DONE", name)
for o in bpy.data.objects:
    if o.type == "LIGHT": o.data.energy *= 1.15
MID = V((0, 0, .2)); g = V((0, BACK - .2, GZ))
pose(REST, 0, .10)
shot("front", V((0, 16, 1.2)), MID + V((0, 0, .2)), 62); shot("back34", V((8, -12.5, 3.4)), MID + V((0, 0, .2)), 62)
shot("surface", g + V((3.2, -3.0, 1.2)), g + V((1.15, -.6, .55)), 70); shot("tip2", T["LR"]["tip"] + V((2.0, -1.2, 2.0)), T["LR"]["tip"] + V((-.2, -.35, .15)), 60); shot("root", g + V((1.6, -5.2, 1.5)), g + V((0, 0, .05)), 62); shot("flank", V((-1.2, -7.5, 2.6)), V((-1.35, BACK - 1.1, GZ + .75)), 70); shot("tip", T["UR"]["tip"] + V((1.2, 2.6, 2.4)), T["UR"]["tip"] + V((-.1, -.35, .25)), 60)
pose(STRIKE, 0, .03); shot("strike", V((11, 7, 3)), V((.2, 1.6, .2)), 50)
pose(REST, shield=True); shot("shield", V((-3, 14, 1.6)), MID + V((0, 0, .1)), 66); shot("shield_back", V((6, -11, 3.2)), MID, 60)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "RinKagune.blend"))
