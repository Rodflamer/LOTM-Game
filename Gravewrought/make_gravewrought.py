"""Gravewrought (original design): basalt demon arm (left), one shadow bat wing (right shoulder blade), forked rift sword.
blender -b -P make_gravewrought.py -- [draft]      front = +Y, studs, default R15 rest sizes"""
import bpy, bmesh, math, json, os, sys, random
from mathutils import Vector as V, Matrix as M, Quaternion as Q
HERE = os.path.dirname(os.path.abspath(__file__)); draft = "draft" in sys.argv; os.makedirs(os.path.join(HERE, "renders"), exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; rnd = random.Random(7)

def node(nt, t, **k):
    n = nt.nodes.new(t)
    for a, b in k.items(): setattr(n, a, b)
    return n
def plain(n, c, r=.6, emit=0, metal=0):
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = r; b.inputs["Metallic"].default_value = metal
    if emit: b.inputs["Emission Color"].default_value = (*c, 1); b.inputs["Emission Strength"].default_value = emit
    return m
def stone(name, lo, hi, edge, rough):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; L = nt.links; b = nt.nodes["Principled BSDF"]
    tc = node(nt, "ShaderNodeTexCoord"); nz = node(nt, "ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 6; nz.inputs["Detail"].default_value = 9; L.new(tc.outputs["Object"], nz.inputs["Vector"])
    rp = node(nt, "ShaderNodeValToRGB"); e = rp.color_ramp.elements; e[0].position, e[0].color = .36, (*lo, 1); e[1].position, e[1].color = .66, (*hi, 1); L.new(nz.outputs["Fac"], rp.inputs[0])
    bv = node(nt, "ShaderNodeBevel"); bv.samples = 6; bv.inputs["Radius"].default_value = .022; g = node(nt, "ShaderNodeNewGeometry"); d = node(nt, "ShaderNodeVectorMath", operation="DOT_PRODUCT"); L.new(bv.outputs[0], d.inputs[0]); L.new(g.outputs["Normal"], d.inputs[1])
    r2 = node(nt, "ShaderNodeValToRGB"); r2.color_ramp.elements[0].position = .86; r2.color_ramp.elements[1].position = .985; L.new(d.outputs["Value"], r2.inputs[0])
    mx = node(nt, "ShaderNodeMix", data_type="RGBA"); mx.inputs["A"].default_value = (*edge, 1); L.new(rp.outputs[0], mx.inputs["B"]); L.new(r2.outputs[0], mx.inputs["Factor"]); L.new(mx.outputs["Result"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rough; bp = node(nt, "ShaderNodeBump"); bp.inputs["Strength"].default_value = .5; bp.inputs["Distance"].default_value = .02; L.new(nz.outputs["Fac"], bp.inputs["Height"]); L.new(bp.outputs[0], b.inputs["Normal"]); return m
def shadow():
    m = bpy.data.materials.new("Shadow"); m.use_nodes = True; nt = m.node_tree; L = nt.links; b = nt.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (.006, .006, .008, 1); b.inputs["Roughness"].default_value = .75
    uv = node(nt, "ShaderNodeUVMap"); sp = node(nt, "ShaderNodeSeparateXYZ"); L.new(uv.outputs[0], sp.inputs[0])
    nz = node(nt, "ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 5.5; nz.inputs["Detail"].default_value = 7; nz.inputs["Distortion"].default_value = .9; L.new(uv.outputs[0], nz.inputs["Vector"])
    mr = node(nt, "ShaderNodeMapRange"); mr.inputs["From Min"].default_value = .42; mr.inputs["From Max"].default_value = 1; mr.inputs["To Min"].default_value = .46; mr.inputs["To Max"].default_value = -.06; L.new(sp.outputs[1], mr.inputs["Value"])
    ad = node(nt, "ShaderNodeMath", operation="ADD"); L.new(nz.outputs["Fac"], ad.inputs[0]); L.new(mr.outputs[0], ad.inputs[1])
    r = node(nt, "ShaderNodeValToRGB"); e = r.color_ramp.elements; e[0].position, e[0].color = .42, (0, 0, 0, 1); e[1].position, e[1].color = .74, (.95, .95, .95, 1); L.new(ad.outputs[0], r.inputs[0]); L.new(r.outputs[0], b.inputs["Alpha"]); return m
ROCK = stone("Basalt", (.006, .006, .007), (.030, .030, .034), (.10, .10, .108), .66); OBS = stone("Obsidian", (.003, .003, .004), (.012, .011, .013), (.06, .05, .055), .48)
WISP = plain("Wisp", (.002, .002, .003), .55); RED = plain("RedCore", (1, .003, .003), .4, 2.2); SHA = shadow()
SKIN, CLOTH, PANTS = plain("Skin", (.40, .30, .24)), plain("Cloth", (.20, .21, .23), .85), plain("Pants", (.10, .105, .12), .85); WRAP = plain("Wrap", (.035, .028, .026), .9)
def obj(name, bm, mat, smooth=False):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = smooth
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(mat); o = bpy.data.objects.new(name, me); S.collection.objects.link(o); return o
def hull(pts, mat, name="shard"):
    bm = bmesh.new()
    for p in pts: bm.verts.new(p)
    r = bmesh.ops.convex_hull(bm, input=bm.verts); bmesh.ops.delete(bm, geom=list({g for g in r["geom_interior"] + r["geom_unused"] if isinstance(g, bmesh.types.BMVert)}), context="VERTS")
    return obj(name, bm, mat)
def shard(c, x, y, z, hx, hy, hz, mat, point=0):
    """faceted chunk: half sizes along the axes x (across), y (out), z (along); point pulls one end to a tip"""
    P = []
    for _ in range(16):
        a, b_, d = rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.choice((-1, 1)) * rnd.uniform(.55, 1); k = 1 - point * max(0, d)
        P.append(c + x * a * hx * k + y * b_ * hy * k + z * d * hz)
    if point: P.append(c + z * hz * (1 + .35 * point) + y * hy * .3)
    return hull(P, mat)
def tube(pts, rad, mat, n=10, smooth=True, name="tube"):
    bm = bmesh.new(); rows = []; up = V((.3, .2, 1)).normalized(); N = len(pts)
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, N - 1)] - pts[max(i - 1, 0)]).normalized(); s = t.cross(up)
        s = s.normalized() if s.length > .05 else t.cross(V((1, 0, 0))).normalized(); w = s.cross(t).normalized(); up = w
        rows.append([bm.verts.new(p + (s * math.cos(2 * math.pi * j / n) + w * math.sin(2 * math.pi * j / n)) * max(rad(i / (N - 1)), .002)) for j in range(n)])
    for a, b_ in zip(rows, rows[1:]):
        for j in range(n): bm.faces.new((a[j], a[(j + 1) % n], b_[(j + 1) % n], b_[j]))
    bm.faces.new(rows[0][::-1]); bm.faces.new(rows[-1]); return obj(name, bm, mat, smooth)
def lick(p, d, L, r, mat=WISP):
    """a black flame lick: leans, then hooks over"""
    d = d.normalized(); s = d.cross(V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-.4, 1)))).normalized(); k = rnd.choice((-1, 1)); pts = []; L *= 1.55
    for i in range(16):
        t = i / 15; pts.append(p - d * .06 + d * L * t * (1 - .30 * t) + s * k * L * (.15 * math.sin(t * 5.6) * (.4 + t) + .16 * t ** 4) + V((0, 0, 1)) * L * .30 * t * t)
    return tube(pts, lambda t: r * (1 - t) ** 1.1 * (1 + .25 * math.sin(t * 8)), mat, 7)

# ---------------------------------------------------------------- R15 player
parts = json.load(open(os.path.join(HERE, "..", "Rigs", "r15_rest.json")))["parts"]
rb = lambda p: V((p[0], -p[2], p[1])); HIDE = ("HumanoidRootPart", "LeftUpperArm", "LeftLowerArm", "LeftHand")
for n, p in parts.items():
    if n in HIDE: continue
    bpy.ops.mesh.primitive_cube_add(size=1, location=rb(p["pos"])); o = bpy.context.object; o.name = n; o.scale = (p["size"][0], p["size"][2], p["size"][1]); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    m = o.modifiers.new("b", "BEVEL"); m.width = .22 if n == "Head" else .09; m.segments = 5
    for f in o.data.polygons: f.use_smooth = True
    o.data.materials.append(SKIN if n == "Head" or "Hand" in n or "LowerArm" in n else PANTS if "Leg" in n or "Foot" in n or n == "LowerTorso" else CLOTH)
hp = rb(parts["Head"]["pos"])
for sx in (-.2, .2):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.075, segments=16, ring_count=8, location=hp + V((sx, .575, .06))); bpy.context.object.scale = (1, .25, 1.35); bpy.context.object.data.materials.append(plain("Eye", (.02, .02, .025)))
FLOOR = min(rb(p["pos"]).z - p["size"][1] / 2 for p in parts.values())

# ---------------------------------------------------------------- arm (left), hanging a little out
SH = V((-1.36, 0, .78)); EL = V((-1.78, -.06, -.12)); WR = V((-2.02, .06, -1.02))
def ringarm(a, b_, rings, count, r0, r1, flare):
    ax = (b_ - a).normalized(); s = ax.cross(V((0, 1, 0))).normalized(); w = ax.cross(s)
    for i in range(rings):
        t = (i + .5) / rings; c = a.lerp(b_, t); r = r0 + (r1 - r0) * t; hl = (b_ - a).length / rings * .62
        for j in range(count):
            an = 2 * math.pi * (j + .5 * (i % 2)) / count + rnd.uniform(-.1, .1); o_ = s * math.cos(an) + w * math.sin(an); tn = ax.cross(o_)
            z = (ax - o_ * flare).normalized() if flare else ax
            shard(c + o_ * r, tn, o_, z, r * 2.5 / count * 1.12, r * .30, hl, ROCK, .35 if j % 3 == 0 else .12)
tube([SH, EL, WR + (WR - EL).normalized() * .1], lambda t: .25 + .05 * math.sin(t * 6), OBS, 14, name="core")
ringarm(SH + V((-.06, 0, -.05)), EL, 3, 8, .46, .40, -.10); ringarm(EL, WR, 4, 8, .40, .56, .16)
for k in range(7): shard(EL + V((rnd.uniform(-.1, .1), -.40, rnd.uniform(-.15, .2))), V((1, 0, 0)), V((0, -1, 0)), V((0, -.6, .9)).normalized(), .13, .10, .30, ROCK, .8)   # elbow spur
# crown of five uneven horns, raked back from the shoulder
for k, (a, L, r) in enumerate(((-62, .75, .13), (-30, 1.15, .17), (2, 1.55, .20), (34, 1.0, .16), (64, .68, .12))):
    q = math.radians(a); b0 = SH + V((-.18, math.sin(q) * .36, .26 + math.cos(q) * .16)); dr = V((-.55, -.25 + math.sin(q) * .55, .85)).normalized(); bk = V((-.15, -1, .10)); pts = [b0 + dr * L * t + bk * L * .55 * t * t for t in [i / 9 for i in range(10)]]
    tube(pts, lambda t, r=r: r * (1 - t) ** .75, ROCK, 6, False, "horn")
for k in range(9):
    an = k * .7; shard(SH + V((-.10 + .18 * math.cos(an), .42 * math.sin(an), .12 + .20 * math.cos(an * 1.7))), V((1, 0, 0)), V((0, math.sin(an), .5)).normalized(), V((-.5, 0, .8)).normalized(), .26, .18, .30, ROCK, .2)
# ---------------------------------------------------------------- sword: two obsidian tines with a burning rift between them
HC = WR + (WR - EL).normalized() * .58; SD = V((-.80, .50, -.30)).normalized(); SU = V((0, 0, 1)); SW = SD.cross(SU).normalized(); SU = SW.cross(SD).normalized()
P = lambda l, u, w=0: HC + SD * l + SU * u + SW * w
tube([P(-.62, 0), P(.55, 0)], lambda t: .105 + .012 * math.sin(t * 40), WRAP, 12, name="grip")
hull([P(-.62 + a, b_ * .15, c * .15) for a in (-.02, -.20) for b_ in (-1, 1) for c in (-1, 1)] + [P(-.98, 0)], OBS, "pommel")
for s in (-1, 1):                                        # horn guard
    tube([P(.55 + .10 * t + .42 * t * t, s * (.10 + .95 * t)) for t in [i / 9 for i in range(10)]], lambda t: .17 * (1 - t) ** .7, ROCK, 6, False, "guard")
hull([P(.50 + a, b_ * .30, c * .17) for a in (0, .34) for b_ in (-1, 1) for c in (-1, 1)], ROCK, "block")
BL = 4.9
def tine(sgn, L, w0, off, notch):
    bm = bmesh.new(); rows = []
    for i in range(23):
        t = i / 22; l = .78 + L * t; inn = off * (1 - .55 * t) + .035 * math.sin(t * 17 + sgn); ou = inn + w0 * (1 - .12 * math.sin(t * math.pi)) * (1 - max(0, (t - .72) / .28) ** 1.4 * .985)
        if notch and i in notch: ou -= .11
        th = .105 * (1 - .55 * t)
        rows.append([bm.verts.new(p) for p in (P(l, sgn * inn, th * .55), P(l, sgn * (inn + ou) / 2, th), P(l, sgn * ou, 0), P(l, sgn * (inn + ou) / 2, -th), P(l, sgn * inn, -th * .55))])
    for a, b_ in zip(rows, rows[1:]):
        for j in range(5): bm.faces.new((a[j], a[(j + 1) % 5], b_[(j + 1) % 5], b_[j]))
    bm.faces.new(rows[0]); bm.faces.new(rows[-1][::-1]); return obj("tine", bm, OBS)
tine(1, BL, .46, .10, (7, 8, 14)); tine(-1, BL * .80, .38, .10, (5, 11, 12))
bm = bmesh.new(); rows = []
for i in range(41):                                      # the rift: a jagged sheet of pure red, spilling past the short tine
    t = i / 40; l = .72 + BL * .90 * t; h = .12 * (1 - .5 * t) * (1 + .35 * math.sin(i * 2.1)) * (1 if t < .9 else (1 - t) * 10 + .02); th = .045 * (1 - .6 * t)
    rows.append([bm.verts.new(p) for p in (P(l, h + .02 * math.sin(i)), P(l, .0, th), P(l, -h + .02 * math.sin(i)), P(l, 0, -th))])
for a, b_ in zip(rows, rows[1:]):
    for j in range(4): bm.faces.new((a[j], a[(j + 1) % 4], b_[(j + 1) % 4], b_[j]))
bm.faces.new(rows[0]); bm.faces.new(rows[-1][::-1]); obj("rift", bm, RED)
for sgn, L, w0 in ((1, BL, .46), (-1, BL * .8, .38)):    # hot cutting edges
    tube([P(.95 + L * .88 * t, sgn * (.10 * (1 - .5 * t) + w0 * (1 - .12 * math.sin(t * math.pi)) * (1 - max(0, (t - .72) / .28) ** 1.4 * .985) + .004)) for t in [i / 24 for i in range(25)]], lambda t: .016 * (1 - .4 * t), RED, 5, name="edge")
# ---------------------------------------------------------------- hand round the grip
hd = (WR - EL).normalized()
hull([HC + SD * a + SW * b_ * .30 + hd * c for a in (-.44, .40) for b_ in (-1, 1) for c in (-.52, -.12)], ROCK, "palm")
for k in range(5): shard(HC - hd * .40 + SD * rnd.uniform(-.4, .4) + SW * rnd.choice((-1, 1)) * .30, SD, SW, hd, .20, .12, .26, ROCK, .25)
for k in range(4):                                       # four thick fingers wrap under the grip, claws curl back up
    c = P(-.36 + k * .25, 0); a0 = math.radians(-38); at = lambda a, rr: c + (SW * math.cos(a) + hd * math.sin(a)) * rr
    for q in range(3):
        a1 = a0 + math.radians(64); p0, p1 = at(a0, .255), at(a1, .255); shard((p0 + p1) / 2, SD, ((p0 + p1) / 2 - c).normalized(), (p1 - p0).normalized(), .125, .115, (p1 - p0).length * .68, ROCK, .12); a0 = a1
    tube([at(a0 + math.radians(64) * x, .27 - .10 * x) for x in [i / 7 for i in range(8)]], lambda x: .10 * (1 - x) ** .8, OBS, 6, False, "claw")
tq = [P(.30, 0) - SW * .30 - hd * .30, P(.44, 0) - SW * .30 - hd * .02, P(.40, 0) - SW * .14 + hd * .24, P(.36, 0) + SW * .10 + hd * .30]
for a, b_ in zip(tq, tq[1:]): shard((a + b_) / 2, SD, SW, (b_ - a).normalized(), .12, .11, (b_ - a).length * .66, ROCK, .2)
# ---------------------------------------------------------------- wing (right shoulder blade): bat struts, shadow membrane
R0 = V((.42, -.46, .62)); wp = lambda u, v, n=0: R0 + V((.90, -.36, 0)) * u + V((.04, -.16, 1)) * v + V((-.34, -.92, -.13)) * n
root, elbow, wrist = wp(0, 0), wp(1.15, 1.5), wp(1.95, 2.85); TIPS = [(5.6, 4.1), (6.1, 2.1), (5.4, .0), (3.6, -1.7)]
def strut(a, b_, bow, r0, r1):
    n = (b_ - a); side = n.cross(V((-.34, -.92, -.13))).normalized(); return [a + n * t + side * bow * math.sin(t * math.pi) for t in [i / 16 for i in range(17)]]
def bones(pts, r0, r1): tube(pts, lambda t: r0 + (r1 - r0) * t + .02 * math.sin(t * 9.4), ROCK, 8, False, "strut")
up_, fo = strut(root, elbow, -.12, 0, 0), strut(elbow, wrist, .08, 0, 0); bones(up_, .20, .14); bones(fo, .15, .11)
FN = [strut(wrist, wp(*t), b_, 0, 0) for t, b_ in zip(TIPS, (-.45, -.30, -.18, -.06))]
for f in FN: bones(f, .095, .012)
tube([wrist + (V((-.15, -.2, .95)) * t + V((.35, 0, 0)) * t * t) * .62 for t in [i / 7 for i in range(8)]], lambda t: .11 * (1 - t) ** .8, OBS, 6, False, "thumb")
def membrane(A_, B_, sc, n=1):
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap"); NA, NR = 18, 20; g = []; seed = rnd.uniform(0, 9)
    at = lambda l, r: l[min(int(r * 16), 15)].lerp(l[min(int(r * 16), 15) + 1], r * 16 - min(int(r * 16), 15))
    for i in range(NA + 1):
        a = i / NA; row = []
        for j in range(NR + 1):
            r = j / NR; q = r * (1 - sc * math.sin(math.pi * a) ** .8 * r); row.append((bm.verts.new(at(A_, q).lerp(at(B_, q), a) + V((-.34, -.92, -.13)) * .22 * math.sin(math.pi * a) * r), (a * 1.3 + seed, r)))
        g.append(row)
    for i in range(NA):
        for j in range(NR):
            qs = (g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1])
            if len({tuple(round(c, 5) for c in x[0].co) for x in qs}) < 4 and j > 0: continue
            try: f = bm.faces.new([x[0] for x in qs])
            except Exception: continue
            for lp, x in zip(f.loops, qs): lp[uv].uv = x[1]
    return obj("membrane", bm, SHA, True)
EDGE = []
for a, b_, sc in ((FN[0], FN[1], .30), (FN[1], FN[2], .32), (FN[2], FN[3], .30)): membrane(a, b_, sc); EDGE += [(a, b_, sc)]
body = strut(wrist, wp(.05, -1.05), .0, 0, 0); membrane(FN[3], body, .34); EDGE.append((FN[3], body, .34))
tri = [elbow.lerp(elbow, 1) for _ in range(17)]; membrane([wrist.lerp(elbow, t) for t in [i / 16 for i in range(17)]][::1], [wrist.lerp(wp(.05, -1.05), t) for t in [i / 16 for i in range(17)]], .02)
membrane([elbow.lerp(root, t) for t in [i / 16 for i in range(17)]], [elbow.lerp(wp(.05, -1.05), t) for t in [i / 16 for i in range(17)]], .02)
# ---------------------------------------------------------------- black flame licks: wing edge, arm, sword spine
for a, b_, sc in EDGE:
    for k in range(5):
        t = (k + .5) / 5; q = 1 - sc * math.sin(math.pi * t) ** .8; p = a[int(q * 13.5)].lerp(b_[int(q * 13.5)], t) + V((-.34, -.92, -.13)) * .22 * math.sin(math.pi * t) * q * .84; lick(p, (p - wrist).normalized() + V((0, -.2, .5)), rnd.uniform(.8, 1.3), rnd.uniform(.07, .11))
for k in range(6): p = FN[0][4 + k * 2]; lick(p, V((-.2, -.2, 1)), rnd.uniform(.3, .6), .05)
for k in range(10):
    t = k / 9; p = SH.lerp(EL, t * 2) if t < .5 else EL.lerp(WR, t * 2 - 1); an = k * 2.4; lick(p + V((math.cos(an) * .42, math.sin(an) * .42, 0)), V((math.cos(an) * .7 - .2, math.sin(an) * .7 - .3, .9)), rnd.uniform(.5, .85), rnd.uniform(.06, .095))
for k in range(6): lick(P(1.1 + k * .6, .46), SU + V((0, 0, .6)) - SD * .3, rnd.uniform(.3, .55), .05)

# ---------------------------------------------------------------- scene
tris = {}
for o in S.objects:
    if o.type == "MESH" and o.name not in parts: tris[o.name.split(".")[0]] = tris.get(o.name.split(".")[0], 0) + sum(len(p.vertices) - 2 for p in o.data.polygons)
print("GW tris", sum(tris.values()), tris)
S.render.engine = "CYCLES"; S.cycles.samples = 28 if draft else 80; S.cycles.use_denoising = True; S.cycles.transparent_max_bounces = 16
try:
    pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
    for d in pr.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
S.render.resolution_x, S.render.resolution_y = (720, 720) if draft else (1300, 1300); S.view_settings.view_transform = "Standard"; S.view_settings.look = "None"
w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.30, .32, .34, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .55
bpy.ops.mesh.primitive_plane_add(size=90, location=(0, 0, FLOOR)); bpy.context.object.data.materials.append(plain("Floor", (.17, .175, .18), .9))
def light(loc, e, size, col=(1, 1, 1), kind="AREA"):
    d = bpy.data.lights.new("l", kind); d.energy = e; d.color = col
    if kind == "AREA": d.size = size
    else: d.shadow_soft_size = size
    o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc; o.rotation_euler = (V((0, 0, .3)) - V(loc)).to_track_quat("-Z", "Y").to_euler()
light((6, 9, 8), 900, 4); light((-9, 5, 5), 700, 5); light((5, -9, 6), 1200, 4); light((-6, -8, 3), 700, 3)
for k in range(4): light(P(1.2 + k * 1.1, 0, .9), 9, .5, (1, .01, .01), "POINT"); light(P(1.2 + k * 1.1, 0, -.9), 9, .5, (1, .01, .01), "POINT")
cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C
def shot(n, loc, tgt, lens):
    cam.lens = lens; C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler(); S.render.filepath = os.path.join(HERE, "renders", n + ".png"); bpy.ops.render.render(write_still=True); print("DONE", n)
MID = V((-.1, 0, .95)); mid = P(2.4, 0); a = (SH + WR) / 2; wg = wp(2.6, 1.3)
shot("front", (-.9, 19, 1.8), MID, 46); shot("front34", (-9, 16, 3.6), MID + V((-.9, 0, -.1)), 46); shot("back34", (8, -15, 3.6), MID + V((.8, 0, 0)), 46)
shot("arm", a + V((-3.4, 4.6, 1.2)), a + V((0, 0, .15)), 60); shot("hand", HC + V((-1.7, -3.2, -.9)), HC, 56); shot("sword", mid + V((-1.6, 8.2, 2.6)), mid, 50); shot("wing", wg + V((1.5, -10, .6)), wg, 52); shot("shoulder", SH + V((-2.2, -3.0, 2.4)), SH + V((0, 0, .3)), 55)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "Gravewrought.blend"))
