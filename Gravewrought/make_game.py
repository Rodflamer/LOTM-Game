"""Gravewrought game version (original design). blender -b -P make_game.py -- [draft] [bake]
Everything in R15 rest space (front +Y, studs). Pieces: Upper, Fore, Hand (skinned), Sword, WingBones + WingSkin (skinned), Marks1-3."""
import bpy, bmesh, math, json, os, sys, random
from mathutils import Vector as V, Matrix as M
HERE = os.path.dirname(os.path.abspath(__file__)); A = sys.argv; draft, BAKE = "draft" in A, "bake" in A
for d in ("renders", "textures", "export"): os.makedirs(os.path.join(HERE, d), exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; VL = bpy.context.view_layer; rnd = random.Random(11)
def node(nt, t, **k):
    n = nt.nodes.new(t)
    for a, b in k.items(): setattr(n, a, b)
    return n
def plain(n, c, r=.6, emit=0):
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = r
    if emit: b.inputs["Emission Color"].default_value = (*c, 1); b.inputs["Emission Strength"].default_value = emit; b.inputs["Specular IOR Level"].default_value = 0
    return m
def stone(name, lo, hi, edge, rough, rad):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; L = nt.links; b = nt.nodes["Principled BSDF"]
    tc = node(nt, "ShaderNodeTexCoord"); nz = node(nt, "ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 7; nz.inputs["Detail"].default_value = 9; L.new(tc.outputs["Object"], nz.inputs["Vector"])
    rp = node(nt, "ShaderNodeValToRGB"); e = rp.color_ramp.elements; e[0].position, e[0].color = .36, (*lo, 1); e[1].position, e[1].color = .66, (*hi, 1); L.new(nz.outputs["Fac"], rp.inputs[0])
    bv = node(nt, "ShaderNodeBevel"); bv.samples = 8; bv.inputs["Radius"].default_value = rad; g = node(nt, "ShaderNodeNewGeometry"); d = node(nt, "ShaderNodeVectorMath", operation="DOT_PRODUCT"); L.new(bv.outputs[0], d.inputs[0]); L.new(g.outputs["Normal"], d.inputs[1])
    r2 = node(nt, "ShaderNodeValToRGB"); r2.color_ramp.elements[0].position = .86; r2.color_ramp.elements[1].position = .985; L.new(d.outputs["Value"], r2.inputs[0])
    mx = node(nt, "ShaderNodeMix", data_type="RGBA"); mx.inputs["A"].default_value = (*edge, 1); L.new(rp.outputs[0], mx.inputs["B"]); L.new(r2.outputs[0], mx.inputs["Factor"]); L.new(mx.outputs["Result"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rough; b.inputs["Specular IOR Level"].default_value = .10; b2 = node(nt, "ShaderNodeBevel"); b2.samples = 8; b2.inputs["Radius"].default_value = rad * .7
    bp = node(nt, "ShaderNodeBump"); bp.inputs["Strength"].default_value = .35; bp.inputs["Distance"].default_value = .022; L.new(nz.outputs["Fac"], bp.inputs["Height"]); L.new(b2.outputs[0], bp.inputs["Normal"]); L.new(bp.outputs[0], b.inputs["Normal"]); return m
ROCK = stone("Basalt", (.0008, .0008, .0009), (.0026, .0026, .0028), (.0075, .0075, .008), .78, .024); OBS = stone("Obsidian", (.0006, .0006, .0007), (.0022, .0020, .0022), (.009, .0075, .008), .62, .02)
WISP = plain("Wisp", (.0006, .0006, .0007), .9); WISP.node_tree.nodes["Principled BSDF"].inputs["Specular IOR Level"].default_value = .08; RED = plain("RedCore", (.95, .004, .006), .9, 2.4); WRAP = plain("Wrap", (.03, .024, .022), .9)
SKIN, CLOTH, PANTS = plain("Skin", (.40, .30, .24)), plain("Cloth", (.22, .23, .25), .85), plain("Pants", (.10, .105, .12), .85)
PIECE = {}; KB = {}
def obj(bm, mat, piece, w=None, smooth=False):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = smooth
    me = bpy.data.meshes.new(piece); bm.to_mesh(me); bm.free(); me.materials.append(mat); o = bpy.data.objects.new(piece, me); S.collection.objects.link(o)
    if w:
        for v in me.vertices:
            d = w(v.co) if callable(w) else {w: 1}
            d = dict(sorted(d.items(), key=lambda x: -x[1])[:4]); t = sum(d.values()) or 1
            for k, x in d.items():
                if x > .001: (o.vertex_groups.get(k) or o.vertex_groups.new(name=k)).add([v.index], x / t, "REPLACE")
    PIECE.setdefault(piece, []).append(o); return o
def hull(pts, mat, piece, w=None):
    bm = bmesh.new()
    for p in pts: bm.verts.new(p)
    r = bmesh.ops.convex_hull(bm, input=bm.verts); bmesh.ops.delete(bm, geom=list({g for g in r["geom_interior"] + r["geom_unused"] if isinstance(g, bmesh.types.BMVert)}), context="VERTS"); return obj(bm, mat, piece, w)
def shard(c, x, y, z, hx, hy, hz, piece, w=None, point=0, mat=None, n=13):
    P = []
    for _ in range(n):
        d = rnd.choice((-1, 1)) * rnd.uniform(.62, 1); k = 1 - point * max(0, d); P.append(c + x * rnd.uniform(-1, 1) * hx * k + y * rnd.uniform(-1, 1) * hy * k + z * d * hz)
    if point: P.append(c + z * hz * (1 + .45 * point) + y * hy * .35)
    return hull(P, mat or ROCK, piece, w)
def tube(pts, rad, mat, piece, n=8, w=None, smooth=True):
    bm = bmesh.new(); rows = []; up = V((.3, .2, 1)).normalized(); N = len(pts)
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, N - 1)] - pts[max(i - 1, 0)]).normalized(); s = t.cross(up); s = s.normalized() if s.length > .05 else t.cross(V((1, 0, 0))).normalized(); q = s.cross(t).normalized(); up = q
        rows.append([bm.verts.new(p + (s * math.cos(2 * math.pi * j / n) + q * math.sin(2 * math.pi * j / n)) * max(rad(i / (N - 1)), .002)) for j in range(n)])
    for a, b in zip(rows, rows[1:]):
        for j in range(n): bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
    bm.faces.new(rows[0][::-1]); bm.faces.new(rows[-1]); return obj(bm, mat, piece, w, smooth)
def lick(p, d, L, r, piece, w=None):
    """black flame lick: grows out of nothing, swells, then curls to a point"""
    d = d.normalized(); s = d.cross(V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-.4, 1)))).normalized(); k = rnd.choice((-1, 1)); pts = []
    for i in range(10):
        t = i / 9; pts.append(p - d * .10 + d * L * t * (1 - .3 * t) + s * k * L * (.14 * math.sin(t * 5.6) * (.4 + t) + .16 * t ** 4) + V((0, 0, 1)) * L * .30 * t * t)
    i = len(KB) // 4 + 1; par = {"Upper": "KU_Root", "Fore": "KF_Root", "Sword": "KS_Root"}.get(piece) or max(w(p).items(), key=lambda x: x[1])[0]; ix = (0, 2, 4, 7, 9)
    for q in range(4): nm = "K%02d_%d" % (i, q + 1); KB[nm] = (pts[ix[q]].copy(), pts[ix[q + 1]].copy(), par); par = nm
    def wt(c):
        k = min(range(10), key=lambda j: (pts[j] - c).length); x = max(0, min(3, sum(1 for v in ix[1:4] if k >= v) + 0.0)); q = int(x); a, b = ix[q], ix[q + 1]; f = (k - a) / (b - a); d = {"K%02d_%d" % (i, q + 1): 1.0}
        if f < .35 and q > 0: d = {"K%02d_%d" % (i, q + 1): .5 + f, "K%02d_%d" % (i, q): .5 - f}
        return d
    return tube(pts, lambda t: r * min(1, t * 4.5 + .12) ** .8 * (1 - t) ** .9, WISP, {"WingBones": "WispWing"}.get(piece, "Wisp" + piece), 5, wt)
X, Y, Z = V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))
# ------------------------------------------------------------------------------------------------ arm: one straight R6-style block, in three flush pieces
def block(piece, hx, z0, z1, ch=.05, c=(-1.5, 0)):
    ring = lambda z, k: [V((c[0] + x * k + dx * ch, c[1] + y * k + dy * ch, z)) for (x, y), (dx, dy) in (((-1, -1), (0, 1)), ((-1, -1), (1, 0)), ((1, -1), (-1, 0)), ((1, -1), (0, 1)), ((1, 1), (0, -1)), ((1, 1), (-1, 0)), ((-1, 1), (1, 0)), ((-1, 1), (0, -1)))]
    bm = bmesh.new(); rows = [[bm.verts.new(p) for p in ring(z, k)] for z, k in ((z0, hx - ch), (z0 + ch, hx), (z1 - ch, hx), (z1, hx - ch))]
    for a, b in zip(rows, rows[1:]):
        for j in range(8): bm.faces.new((a[j], a[(j + 1) % 8], b[(j + 1) % 8], b[j]))
    bm.faces.new(rows[0][::-1]); bm.faces.new(rows[-1]); obj(bm, ROCK, piece)
def slabs(piece, hx, z0, z1, n):                         # thin raised plates, so the block reads as split basalt without losing its shape
    for ax, sg in ((1, 1), (1, -1), (0, -1)):
        cuts = [z0] + sorted(z0 + (z1 - z0) * ((k + 1) / n + rnd.uniform(-.13, .13)) for k in range(n - 1)) + [z1]
        for za, zb in zip(cuts, cuts[1:]):
            z = (za + zb) / 2; hz = (zb - za) * .45; sp = rnd.uniform(-.26, .26); two = rnd.random() < .6
            for u, w in (((sp - .49) / 2, (sp + .49) / 2 - .03), ((sp + .49) / 2, (.49 - sp) / 2 - .03)) if two else ((rnd.uniform(-.05, .05), rnd.uniform(.32, .44)),):
                if w < .10 or rnd.random() < .16: continue
                P_ = []
                for d in (hx - .02, hx + .032):
                    for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                        uu, zz = u + a * w * (rnd.uniform(.66, 1) if d > hx else 1), z + b * hz * (rnd.uniform(.62, 1) if d > hx else 1); P_.append(V((-1.5 + uu, sg * d, zz)) if ax else V((-1.5 + sg * d, uu, zz)))
                hull(P_, ROCK, piece)
block("Upper", .54, -.02, 1.02); slabs("Upper", .54, .02, .98, 3); block("Fore", .53, -.80, .10); slabs("Fore", .53, -.76, .06, 3)
tube([V((-2.0, 0, .05)), V((-1.5, 0, .05)), V((-1.0, 0, .05))], lambda t: .50, OBS, "Fore", 14)
for a, L, rr in ((-62, .62, .12), (-30, .95, .16), (2, 1.30, .18), (34, .82, .15), (64, .54, .11)):                                      # five raked horns on the shoulder edge
    q = math.radians(a); b0 = V((-1.86, math.sin(q) * .44, .98)); dr = V((-.50, -.22 + math.sin(q) * .45, .85)).normalized(); bk = V((-.12, -1, .10))
    tube([b0 + dr * L * t + bk * L * .55 * t * t for t in [i / 7 for i in range(8)]], lambda t, rr=rr: rr * (1 - t) ** .75, ROCK, "Upper", 6, None, False)
for y, L in ((.30, .75), (-.10, .95), (-.42, .65)): lick(V((-1.98, y, 1.0)), V((-.35, -.35, 1)), L, .085, "Upper")        # three wisps, rooted on the top outer edge
# ------------------------------------------------------------------------------------------------ hand and sword
hd = -Z; HC = V((-1.5, 0, -.94)); SD = V((-.30, .90, -.31)).normalized(); SW = SD.cross(Z).normalized(); SU = SW.cross(SD).normalized(); hd = -SU
P = lambda l, u, w=0: HC + SD * l + SU * u + SW * w
block("Hand", .54, -1.14, -.76)
for k in range(4): hull([V((-1.5 + (k - 1.5) * .25 + a * .105, .52 + b * .10, -.93 + c * .13)) for a in (-1, 1) for b in (0, 1) for c in (-1, 1)], ROCK, "Hand")      # knuckle blocks
tube([P(-.64, 0), P(.55, 0)], lambda t: .105, WRAP, "Sword", 10); hull([P(-.62 + a, b * .15, c * .15) for a in (-.02, -.20) for b in (-1, 1) for c in (-1, 1)] + [P(-.98, 0)], OBS, "Sword")
for s in (-1, 1): tube([P(.55 + .10 * t + .42 * t * t, s * (.10 + .95 * t)) for t in [i / 7 for i in range(8)]], lambda t: .18 * (1 - t) ** .7, ROCK, "Sword", 6, None, False)
hull([P(.50 + a, b * .30, c * .17) for a in (0, .34) for b in (-1, 1) for c in (-1, 1)], ROCK, "Sword"); BL = 4.9
prof = lambda t, w0: w0 * (1 - .12 * math.sin(t * math.pi)) * (1 - max(0, (t - .72) / .28) ** 1.4 * .985)
def tine(sg, L, w0, notch):
    bm = bmesh.new(); rows = []
    for i in range(21):
        t = i / 20; l = .78 + L * t; inn = .10 * (1 - .55 * t) + .03 * math.sin(t * 17 + sg); ou = inn + prof(t, w0) - (.10 if i in notch else 0); th = .115 * (1 - .55 * t); md = inn + (ou - inn) * .45
        rows.append([bm.verts.new(p) for p in (P(l, sg * inn, th * .6), P(l, sg * md, th), P(l, sg * ou, 0), P(l, sg * md, -th), P(l, sg * inn, -th * .6))])
    for a, b in zip(rows, rows[1:]):
        for j in range(5): bm.faces.new((a[j], a[(j + 1) % 5], b[(j + 1) % 5], b[j]))
    bm.faces.new(rows[0]); bm.faces.new(rows[-1][::-1]); obj(bm, OBS, "Sword")
tine(1, BL, .50, (7, 8, 14)); tine(-1, BL * .80, .42, (5, 11, 12))
bm = bmesh.new(); rows = []
for i in range(31):
    t = i / 30; l = .72 + BL * .90 * t; h = .125 * (1 - .5 * t) * (1 + .3 * math.sin(i * 2.1)) * (1 if t < .9 else (1 - t) * 10 + .02); th = .06 * (1 - .6 * t); rows.append([bm.verts.new(p) for p in (P(l, h), P(l, 0, th), P(l, -h), P(l, 0, -th))])
for a, b in zip(rows, rows[1:]):
    for j in range(4): bm.faces.new((a[j], a[(j + 1) % 4], b[(j + 1) % 4], b[j]))
bm.faces.new(rows[0]); bm.faces.new(rows[-1][::-1]); obj(bm, RED, "Sword")
for sg, L, w0 in ((1, BL, .50), (-1, BL * .8, .42)):
    tube([P(.95 + L * .88 * t, sg * (.10 * (1 - .55 * t) + prof(t, w0) + .002)) for t in [i / 16 for i in range(17)]], lambda t: .022 * (1 - .4 * t), RED, "Sword", 4, None, False)
# ------------------------------------------------------------------------------------------------ wing
R0 = V((.42, -.50, .62)); NW = V((-.34, -.92, -.13)); wp = lambda u, v: R0 + V((.90, -.36, 0)) * u + V((.04, -.16, 1)) * v
root, elbow, wrist = wp(0, 0), wp(1.15, 1.5), wp(1.95, 2.85); TIPS = [(5.6, 4.1), (6.1, 2.1), (5.4, 0), (3.6, -1.7)]
WB = {"W_Root": (root - V((.15, 0, .1)), root, None), "W_Up": (root, elbow, "W_Root"), "W_Fo": (elbow, wrist, "W_Up")}
def curve(a, b, bow):
    s = (b - a).cross(NW).normalized(); return [a + (b - a) * t + s * bow * math.sin(t * math.pi) for t in [i / 24 for i in range(25)]]
FN = []
for k, (tp, bow) in enumerate(zip(TIPS, (-.5, -.34, -.2, -.06))):
    c = curve(wrist, wp(*tp), bow); FN.append(c); par = "W_Fo"
    for q in range(3): nm = "W_%d_%d" % (k + 1, q + 1); WB[nm] = (c[q * 8], c[q * 8 + 8], par); par = nm
def wfinger(k):
    def f(q):
        x = max(0, min(2.999, q * 3)); i = int(x); t = x - i; n = "W_%d_%d" % (k + 1, i + 1); d = {n: 1.0}
        if t > .7 and i < 2: s = (t - .7) / .6; d = {n: 1 - s, "W_%d_%d" % (k + 1, i + 2): s}
        if t < .3 and i > 0: s = (.3 - t) / .6; d = {n: 1 - s, "W_%d_%d" % (k + 1, i): s}
        return d
    return f
def along(c, f): return lambda p: f(min(range(len(c)), key=lambda i: (c[i] - p).length) / (len(c) - 1))
def bone_tube(c, r0, r1, f, n=7): tube(c[::2], lambda t: r0 + (r1 - r0) * t + .018 * math.sin(t * 9.4), ROCK, "WingBones", n, along(c, f), False)
cu, cf = curve(root, elbow, -.12), curve(elbow, wrist, .08); bone_tube(cu, .22, .15, lambda q: {"W_Up": 1}); bone_tube(cf, .16, .12, lambda q: {"W_Fo": 1})
for k in range(4): bone_tube(FN[k], .105, .014, wfinger(k), 6)
for c, nm in ((root, "W_Up"), (elbow, "W_Fo"), (wrist, "W_Fo")):
    for q in range(4): shard(c + V((rnd.uniform(-.1, .1), rnd.uniform(-.08, .08), rnd.uniform(-.1, .1))), X, Y, Z, .19, .16, .20, "WingBones", nm, .3)
tube([wrist + (V((-.15, -.2, .95)) * t + V((.35, 0, 0)) * t * t) * .7 for t in [i / 6 for i in range(7)]], lambda t: .13 * (1 - t) ** .8, OBS, "WingBones", 6, "W_Fo", False)
BD = [wrist.lerp(wp(.05, -1.15), t) for t in [i / 24 for i in range(25)]]; EDGES = []
def mix(a, b, t):
    d = {}
    for s, x in ((a, 1 - t), (b, t)):
        for k, v in s.items(): d[k] = d.get(k, 0) + v * x
    return d
def membrane(LA, LB, fa, fb, sc, u0, NA=8, NR=12, body=False):
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap"); W = {}; at = lambda l, r: l[min(int(r * 24), 23)].lerp(l[min(int(r * 24), 23) + 1], r * 24 - min(int(r * 24), 23)); g = []
    for i in range(NA + 1):
        a = i / NA; row = []
        for j in range(NR + 1):
            r = j / NR; q = r * (1 - sc * math.sin(math.pi * a) ** .8 * r); p = at(LA, q).lerp(at(LB, q), a) + NW * .20 * math.sin(math.pi * a) * r; v = bm.verts.new(p); W[v] = mix(fa(q), fb(q), a); row.append((v, (u0 + a * .25, r)))
        g.append(row)
    for i in range(NA):
        for j in range(NR):
            qs = (g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1]); qs = qs[:1] + qs[2:] if j == 0 and (qs[0][0].co - qs[1][0].co).length < 1e-5 else qs
            f = bm.faces.new([x[0] for x in qs])
            for lp, x in zip(f.loops, qs): lp[uv].uv = x[1]
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS"); bm.verts.index_update(); tab = {tuple(round(c, 4) for c in v.co): W[v] for v in bm.verts}
    obj(bm, WISP, "WingSkin", lambda p: tab[tuple(round(c, 4) for c in p)], True)
    if not body: EDGES.append((LA, LB, fa, fb, sc))
fb = lambda q: {"W_Fo": 1 - min(1, q * 1.3), "W_Root": min(1, q * 1.3)}
for k in range(3): membrane(FN[k], FN[k + 1], wfinger(k), wfinger(k + 1), .30, k * .25)
membrane(FN[3], BD, wfinger(3), fb, .34, .75)
membrane([elbow.lerp(wrist, t) for t in [i / 24 for i in range(25)]][::-1], BD, lambda q: {"W_Fo": 1}, fb, .02, 0, 5, 8, True) ; membrane([elbow.lerp(root, t) for t in [i / 24 for i in range(25)]], [elbow.lerp(wp(.05, -1.15), t) for t in [i / 24 for i in range(25)]], lambda q: {"W_Up": 1}, lambda q: {"W_Up": 1 - q, "W_Root": q}, .02, .25, 5, 8, True)
for k in range(4): lick(FN[k][-2], (FN[k][-1] - FN[k][-5]).normalized() + V((0, -.1, .18)), 1.0, .034, "WingBones", lambda c, k=k: {"W_%d_3" % (k + 1): 1})     # one wisp off each finger tip
lick(wrist + V((0, 0, .05)), V((.1, -.4, 1)), .75, .08, "WingBones", lambda c: {"W_Fo": 1})
# ------------------------------------------------------------------------------------------------ veins: one network, from the hand up the arm, over the shoulder and across the torso. d = distance from the hand
TC, TS = V((0, 0, .2)), V((1.94, 1.0, 1.7)); SEG = []; STARTS = [(.62, -14), (.40, -30), (.14, -6), (.70, 14), (-.06, -38)]; BSTARTS = [(.60, -12), (.30, -26), (.05, -8)]
def crack(face, u, v, ang, wid, dist, depth, lim):
    for i in range(rnd.randint(4, 7) - depth):
        ang += math.radians((1 if i % 2 else -1) * rnd.choice((1, 1, -1)) * rnd.uniform(14, 40)); L = rnd.uniform(.15, .25); nu, nv = u + math.cos(ang) * L, v + math.sin(ang) * L
        if not (lim[0] < nu < lim[1] and lim[2] < nv < lim[3]): break
        SEG.append((face, (u, v), (nu, nv), wid, wid * .86, dist, dist + L)); u, v, wid, dist = nu, nv, wid * .86, dist + L
        if depth < 2 and rnd.random() < .36: crack(face, u, v, ang + math.radians(rnd.choice((-1, 1)) * rnd.uniform(38, 70)), wid * .8, dist, depth + 1, lim)
def trunk(face, u, z0, u1, z1, w0, w1):                  # climbs the arm from (u, z0) to (u1, z1)
    n = max(3, int((z1 - z0) / .19)); p = (u, z0)
    for i in range(1, n + 1):
        t = i / n; q = (u + (u1 - u) * t + (rnd.uniform(-.09, .09) if i < n else 0), z0 + (z1 - z0) * t + (rnd.uniform(-.03, .03) if i < n else 0)); q = (max(-.5, min(.53, q[0])), q[1]); wa, wb = w0 + (w1 - w0) * (i - 1) / n, w0 + (w1 - w0) * t
        SEG.append((face, p, q, wa, wb, p[1] + .80, q[1] + .80))
        if rnd.random() < .42 and i < n: crack(face, q[0], q[1], math.atan2(q[1] - p[1], q[0] - p[0]) + math.radians(rnd.choice((-1, 1)) * rnd.uniform(40, 70)), wb * .7, q[1] + .80, 1, (-.49, .49, -.78, 1.0))
        p = q
for k, (v, _) in enumerate(STARTS): trunk("AF", (-.38, -.12, .14, -.26, .34)[k], -.79, .53, .2 + v, .050, .085)
for k, (v, _) in enumerate(BSTARTS): trunk("AB", (-.30, .06, .34)[k], -.79, .53, .2 + v, .050, .080)
for u, u1 in ((-.28, -.10), (.22, .30)): trunk("AO", u, -.79, u1, .98, .052, .040)
for v, a in STARTS: crack("TF", -.97, v, math.radians(a), .095, 1.0 + v, 0, (-1.0, .90, -.78, .78))
for v, a in BSTARTS: crack("TB", -.97, v, math.radians(a), .090, 1.0 + v, 0, (-1.0, .90, -.78, .78))
for k in range(8): a = k * 45 + rnd.uniform(-10, 10); crack("TB", .42 + .08 * math.cos(math.radians(a)), .42 + .08 * math.sin(math.radians(a)), math.radians(a), .10, 2.6, 0, (-.90, .90, -.78, .78))
MAP = {"TF": lambda u, v, h: V((u, TS.y / 2 + h, TC.z + v)), "TB": lambda u, v, h: V((u, -TS.y / 2 - h, TC.z + v)), "AF": lambda u, v, h: V((-1.5 + u, .575 + h, v)), "AB": lambda u, v, h: V((-1.5 + u, -.575 - h, v)), "AO": lambda u, v, h: V((-2.075 - h, u, v))}
bands, uvl = {}, {}; BW = .30
for face, p, q, w0, w1, d0, d1 in SEG:
    md = (p[1] + q[1]) / 2; part = "T" if face[0] == "T" else "U" if md > .04 else "F"; k = "Vein%s_%d" % (part, 1 + int(min(max(d0, 0), 3.5) / BW))
    if k not in bands: bands[k] = bmesh.new(); uvl[k] = bands[k].loops.layers.uv.new("UVMap")
    bm = bands[k]; pt = MAP[face]; d = V((q[0] - p[0], q[1] - p[1])); dl = d.length; d = d / dl; nr = V((-d.y, d.x)); e0 = V(p) - d * w0 * .35; e1 = V(q) + d * w1 * .35; vs = []
    for e, w in ((e0, w0), (e1, w1)): vs.append([bm.verts.new(pt(e.x + nr.x * s_ * w, e.y + nr.y * s_ * w, h)) for s_, h in ((-1, .0), (0, .05), (1, .0), (0, -.03))])
    for j in range(4):
        f = bm.faces.new((vs[0][j], vs[0][(j + 1) % 4], vs[1][(j + 1) % 4], vs[1][j])); ua, ub = ((0, .5), (.5, 1), (0, 0), (0, 0))[j]
        for lp, c in zip(f.loops, ((ua, d0), (ub, d0), (ub, d1), (ua, d1))): lp[uvl[k]].uv = c
    for rw in vs:
        f = bm.faces.new(rw)
        for lp in f.loops: lp[uvl[k]].uv = (0, 0)
VEIN = bpy.data.materials.new("Crack"); VEIN.use_nodes = True; nt = VEIN.node_tree; bs = nt.nodes["Principled BSDF"]; uvn = node(nt, "ShaderNodeUVMap"); sp = node(nt, "ShaderNodeSeparateXYZ"); nt.links.new(uvn.outputs[0], sp.inputs[0]); rp = node(nt, "ShaderNodeValToRGB"); e = rp.color_ramp.elements; e[0].position = .41; e[1].position = .465; e[0].color = (0, 0, 0, 1); x = e.new(.535); x.color = (1, 1, 1, 1); x = e.new(.59); x.color = (0, 0, 0, 1); nt.links.new(sp.outputs[0], rp.inputs[0]); bs.inputs["Base Color"].default_value = (.004, .004, .005, 1); bs.inputs["Roughness"].default_value = .6; bs.inputs["Emission Color"].default_value = (.95, .004, .006, 1); ml = node(nt, "ShaderNodeMath", operation="MULTIPLY"); ml.inputs[1].default_value = 2.4; nt.links.new(rp.outputs[0], ml.inputs[0]); nt.links.new(ml.outputs[0], bs.inputs["Emission Strength"])
[b.free() for b in bands.values()]      # no veins (removed 2026-11-24)
# black aura rim round the blade: ragged ribbons off both cutting edges, in three planes (Studio only)
bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
for sg, L, w0 in ((1, BL, .50), (-1, BL * .8, .42)):
    for tilt in (0, 38, -38):
        out = SU * sg * math.cos(math.radians(tilt)) + SW * math.sin(math.radians(tilt)); prev = None; ph = rnd.uniform(0, 9)
        for i in range(25):
            t = i / 24; e = P(.70 + (L + .12) * t, sg * max(.02, .10 * (1 - .55 * t) + prof(min(t, 1), w0) - .03)); h = (.30 + .10 * math.sin(i * 1.9 + ph)) * (1 - .35 * abs(2 * t - 1) ** 3); dv = (out + SD * (.35 + .5 * t ** 3)).normalized(); cur = (bm.verts.new(e), bm.verts.new(e + dv * h), t)
            if prev:
                f = bm.faces.new((prev[0], cur[0], cur[1], prev[1]))
                for lp, c in zip(f.loops, ((prev[2] * 3 + ph, 0), (t * 3 + ph, 0), (t * 3 + ph, 1), (prev[2] * 3 + ph, 1))): lp[uv].uv = c
            prev = cur
obj(bm, WISP, "Aura", None, True)
# ------------------------------------------------------------------------------------------------ join, rigs
def only(*o):
    bpy.ops.object.select_all(action="DESELECT")
    for x in o: x.select_set(True)
    VL.objects.active = o[0]
OB = {}; rep = {}
for n, obs in PIECE.items():
    only(*obs)
    if len(obs) > 1: bpy.ops.object.join()
    o = VL.objects.active; o.name = o.data.name = n; OB[n] = o; bm = bmesh.new(); bm.from_mesh(o.data); rep[n] = (sum(len(f.verts) - 2 for f in bm.faces), sum(1 for e in bm.edges if len(e.link_faces) != 2)); bm.free()
print("GW tris/open", rep, "total", sum(r[0] for r in rep.values()))
def rig(name, bones, meshes):
    ad = bpy.data.armatures.new(name); ar = bpy.data.objects.new(name, ad); S.collection.objects.link(ar); VL.objects.active = ar; bpy.ops.object.mode_set(mode="EDIT")
    for n, (h, t, par) in bones.items():
        e = ad.edit_bones.new(n); e.head, e.tail = h, t
        e.align_roll(SD if n.startswith("H_") else NW)
        if par: e.parent = ad.edit_bones[par]
    bpy.ops.object.mode_set(mode="OBJECT")
    for m in meshes: OB[m].parent = ar; OB[m].modifiers.new("a", "ARMATURE").object = ar
    return ar
KR = {"KU_Root": (V((-1.5, 0, .9)), V((-1.5, 0, .6)), None)}; top = lambda n: n if n in KR or n.startswith("W_") else top(KB[n][2])
for n, b in KB.items(): (KR if top(n) in KR else WB)[n] = b
RW, RK = rig("Wing_Rig", WB, ["WingBones", "WingSkin", "WispWing"]), rig("Wisp_Rig", KR, ["WispUpper"])
# ------------------------------------------------------------------------------------------------ wing skin and crack textures (made here, uploaded as images)
from mathutils import noise
def image(name, n, fn, m=None):
    im = bpy.data.images.new(name, n, m or n, alpha=True); px = []
    for y in range(m or n):
        for x_ in range(n): px += fn(x_ / n, y / (m or n))
    im.pixels = px; im.filepath_raw = os.path.join(HERE, "textures", name + ".png"); im.file_format = "PNG"; im.save(); return im
sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(max(0, min(1, (x - a) / (b - a))))
def skin(u, v):
    q = V((u * 9, v * 5, 1.3)); n1 = noise.fractal(q, .9, 2.1, 5) * .5 + .5; st = noise.noise(V((u * 46, v * 3, 4))) * .5 + .5; al = sm(.40, .66, n1 + .50 - 1.02 * max(0, v - .42) / .58 * (.75 + .5 * st)); c = .012 + .022 * st * (1 - v); return [c, c, c * 1.06, .06 + .90 * al if al > .02 else 0]
SK = image("WingSkin_Color", 512, skin); cm = lambda u: 1 if .465 < u < .535 else sm(.41, .465, u) if u < .5 else 1 - sm(.535, .59, u)
image("Crack_Color", 64, lambda u, v: [.02 + .90 * cm(u), .02 * (1 - cm(u)) + .01, .022 * (1 - cm(u)) + .012, 1]); image("Crack_Emit", 64, lambda u, v: [cm(u)] * 3 + [1])
def aura(u, v):
    st = noise.noise(V((math.cos(u * 6.2832) * 3.2, math.sin(u * 6.2832) * 3.2, v * 1.6))) * .5 + .5; al = sm(.0, 1, (1 - v) * 1.25 - (1 - st) * (.35 + .9 * v)); return [.006, .006, .007, min(.92, al * 1.15)]
image("Aura_Color", 256, aura, 128)
WS = bpy.data.materials.new("WingSkin"); WS.use_nodes = True; nt = WS.node_tree; t = node(nt, "ShaderNodeTexImage"); t.image = SK; nt.links.new(t.outputs[0], nt.nodes["Principled BSDF"].inputs["Base Color"]); nt.links.new(t.outputs[1], nt.nodes["Principled BSDF"].inputs["Alpha"]); nt.nodes["Principled BSDF"].inputs["Roughness"].default_value = .8
OB["WingSkin"].data.materials.clear(); OB["WingSkin"].data.materials.append(WS)
# ------------------------------------------------------------------------------------------------ player and renders
S.render.engine = "CYCLES"; S.cycles.samples = 28 if draft else 72; S.cycles.use_denoising = True; S.cycles.transparent_max_bounces = 16
try:
    pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
    for d in pr.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
def scene():
    parts = json.load(open(os.path.join(HERE, "..", "Rigs", "r15_rest.json")))["parts"]; rb = lambda p: V((p[0], -p[2], p[1]))
    for n, p in parts.items():
        if n in ("HumanoidRootPart", "LeftUpperArm", "LeftLowerArm", "LeftHand"): continue
        bpy.ops.mesh.primitive_cube_add(size=1, location=rb(p["pos"])); o = bpy.context.object; o.scale = (p["size"][0], p["size"][2], p["size"][1]); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True); m = o.modifiers.new("b", "BEVEL"); m.width = .22 if n == "Head" else .06; m.segments = 4
        for f in o.data.polygons: f.use_smooth = True
        o.data.materials.append(SKIN if n == "Head" or "Hand" in n or "LowerArm" in n else PANTS if "Leg" in n or "Foot" in n or n == "LowerTorso" else CLOTH)
    for sx in (-.2, .2): bpy.ops.mesh.primitive_uv_sphere_add(radius=.075, segments=16, ring_count=8, location=rb(parts["Head"]["pos"]) + V((sx, .575, .06))); bpy.context.object.scale = (1, .25, 1.35); bpy.context.object.data.materials.append(plain("Eye", (.02, .02, .025)))
    fl = min(rb(p["pos"]).z - p["size"][1] / 2 for p in parts.values()); bpy.ops.mesh.primitive_plane_add(size=90, location=(0, 0, fl)); bpy.context.object.data.materials.append(plain("Floor", (.17, .175, .18), .9))
    S.render.resolution_x = S.render.resolution_y = 700 if draft else 1200; S.view_settings.view_transform = "Standard"; w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.30, .32, .34, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .6
    for loc, e, sz in (((6, 9, 8), 900, 4), ((-9, 5, 5), 750, 5), ((5, -9, 6), 1200, 4), ((-6, -8, 3), 700, 3)):
        d = bpy.data.lights.new("l", "AREA"); d.energy = e; d.size = sz; o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc; o.rotation_euler = (V((0, 0, .3)) - V(loc)).to_track_quat("-Z", "Y").to_euler()
    cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C
    def shot(n, loc, tgt, lens): cam.lens = lens; C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler(); S.render.filepath = os.path.join(HERE, "renders", n + ".png"); bpy.ops.render.render(write_still=True)
    MID = V((.6, 0, 1.0)); shot("g_front", (-.5, 17, 1.8), MID, 48); shot("g_front34", (-10, 12.5, 3.2), MID + V((-.4, 0, 0)), 48); shot("g_back34", (8, -15, 3.6), MID + V((.4, 0, 0)), 48); shot("g_arm", (-6.0, 3.4, .6), (-1.6, 0, .05), 50); shot("g_out", (-6.6, -2.2, 1.4), (-1.6, 0, .2), 50); shot("g_wing", (4.5, -11, 2.4), (3.0, -1.2, 1.9), 50)
if not BAKE:
    for k in ("Sword", "Aura"): OB[k].hide_render = True
    scene()
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "Gravewrought_game.blend"))
# ------------------------------------------------------------------------------------------------ bake + export
if BAKE:
    S.cycles.samples = 32; S.cycles.use_denoising = False; SETS = {"Stone": ["Upper", "Fore", "Hand", "WingBones"], "Sword": ["Sword"]}; INFO = {}
    for st, ns in SETS.items():
        obs = [OB[n] for n in ns]
        for o in obs:
            o.data.set_sharp_from_angle(angle=math.radians(30)); [o.data.uv_layers.remove(l) for l in list(o.data.uv_layers)]; o.data.uv_layers.new(name="UVMap")
            for p in o.data.polygons: p.use_smooth = True
        only(*obs); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(46), island_margin=.002); bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(margin=.002, rotate=True); bpy.ops.object.mode_set(mode="OBJECT")
    for m in (ROCK, OBS, WISP, RED, WRAP):
        n, l = m.node_tree.nodes, m.node_tree.links; b = n["Principled BSDF"]; bc = b.inputs["Base Color"]; e = n.new("ShaderNodeEmission"); t = n.new("ShaderNodeTexImage"); n.active = t; INFO[m] = dict(e=e, t=t, l=l, b=b, out=next(x for x in n if x.type == "OUTPUT_MATERIAL"), src=bc.links[0].from_socket if bc.is_linked else None, col=tuple(bc.default_value), rough=b.inputs["Roughness"].default_value)
    TEX = {}
    for st, ns in SETS.items():
        for k in ("Color", "Normal", "Rough") + (("Emit",) if st == "Sword" else ()):
            im = bpy.data.images.new(st + k, 2048, 2048); im.colorspace_settings.name = "sRGB" if k == "Color" else "Non-Color"
            for m, i in INFO.items():
                i["t"].image = im; c = i["e"].inputs["Color"]
                for x in list(c.links): i["l"].remove(x)
                if k == "Normal": i["l"].new(i["b"].outputs[0], i["out"].inputs[0]); continue
                if k == "Color":
                    if i["src"]: i["l"].new(i["src"], c)
                    else: c.default_value = (.90, .012, .016, 1) if m is RED else i["col"]
                elif k == "Rough": c.default_value = (i["rough"],) * 3 + (1,)
                else: c.default_value = (1, 1, 1, 1) if m is RED else (0, 0, 0, 1)
                i["l"].new(i["e"].outputs[0], i["out"].inputs[0])
            only(*[OB[n] for n in ns]); bpy.ops.object.bake(type="NORMAL" if k == "Normal" else "EMIT", use_clear=True, margin=8); im.scale(1024, 1024); im.filepath_raw = os.path.join(HERE, "textures", "%s_%s.png" % (st, k)); im.file_format = "PNG"; im.save(); TEX[st, k] = im; print("BAKED", st, k)
    for st, ns in SETS.items():
        m = bpy.data.materials.new("GW_" + st); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links; b = n["Principled BSDF"]
        def t(k): x = n.new("ShaderNodeTexImage"); x.image = TEX[st, k]; return x.outputs[0]
        l.new(t("Color"), b.inputs["Base Color"]); l.new(t("Rough"), b.inputs["Roughness"]); nm = n.new("ShaderNodeNormalMap"); l.new(t("Normal"), nm.inputs["Color"]); l.new(nm.outputs[0], b.inputs["Normal"])
        for k in ns:
            OB[k].data.materials.clear(); OB[k].data.materials.append(m)
            for p in OB[k].data.polygons: p.material_index = 0
    flat = plain("GW_Flat", (.02, .02, .02))
    for k in [x for x in OB if x == "WingSkin" or x.startswith(("Vein", "Wisp", "Aura"))]: OB[k].data.materials.clear(); OB[k].data.materials.append(flat)
    for o in OB.values():
        if o.parent is None: pass
    only(*OB.values(), RW, RK); bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "export", "Gravewrought.glb"), export_format="GLB", use_selection=True, export_apply=False, export_yup=True, export_skins=True, export_animations=False, export_tangents=True, export_influence_nb=4)
    for n, o in OB.items():
        vs = [v.co for v in o.data.vertices]; c = [(min(v[i] for v in vs) + max(v[i] for v in vs)) / 2 for i in range(3)]; print("CEN %s={%.4f,%.4f,%.4f}," % (n, c[0], c[2], -c[1]))
    print("GW exported bones", len(WB), len(KR)); bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "Gravewrought_baked.blend"))
