"""Grin muzzle (original design) for Rin Kagune 1. blender -b -P make_mask.py -- [bake]
A black leather half mask with a full set of human teeth set in gums; a red cord runs from the corner of the grin up the left cheek
and coils over the left eye. Front = +Y, z up, studs, fitted to a 1.2 head centred on the origin. Wearer's left = -X."""
import bpy, bmesh, math, os, sys
from mathutils import Vector as V
HERE = os.path.dirname(os.path.abspath(__file__)); BAKE = "bake" in sys.argv
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; VL = bpy.context.view_layer
def sm(a, b, x):
    t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t)
N = 2.7; R = .60
def head(th, z):
    r = R / (abs(math.sin(th)) ** N + abs(math.cos(th)) ** N) ** (1 / N); q = max(0, abs(z) - .34) / .27
    return r * math.sqrt(max(.2, 1 - .5 * q * q))
def relief(u, z):   # the mask's own form: nose ridge, cheek planes, chin
    n = .085 * math.exp(-(u / .085) ** 2) * sm(-.16, -.02, z) * (1 - sm(.10, .24, z)); c = .045 * math.exp(-(u / .22) ** 2 - ((z + .50) / .13) ** 2)
    ch = -.022 * math.exp(-((abs(u) - .40) / .13) ** 2 - ((z + .20) / .16) ** 2); return n + c + ch
def surf(u, z, off=0):
    th = u / .64; r = head(th, z) + .035 + relief(u, z) + off; return V((-r * math.sin(th), r * math.cos(th), z))
def nrm(u, z):
    e = .01; a = surf(u + e, z) - surf(u - e, z); b = surf(u, z + e) - surf(u, z - e); c = a.cross(b).normalized(); w = surf(u, z)
    return c if c.x * w.x + c.y * w.y > 0 else -c
UM = 1.22
def top(u):
    t = .155 - .10 * sm(.05, .22, abs(u)) + .03 * sm(.25, .6, abs(u)) - .10 * sm(.75, 1.2, abs(u))
    if u > 0: t = t + (.485 - t) * sm(.02, .16, u) * (1 - sm(.68, .95, u))   # the flap over the left eye
    return t
def bot(u): return -.60 + .30 * sm(.62, 1.2, abs(u))
def obj(name, bm, mat):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(name, me); S.collection.objects.link(o); me.materials.append(mat)
    for p in me.polygons: p.use_smooth = True
    return o
# ---------------------------------------------------------------- materials
def mat(name):
    m = bpy.data.materials.new(name); m.use_nodes = True; return m, m.node_tree, m.node_tree.nodes["Principled BSDF"]
def nd(nt, t, **k):
    n = nt.nodes.new(t)
    for a, b in k.items(): setattr(n, a, b)
    return n
def rampmat(name, c0, c1, rim, rough, scale, bump, det=6, rimpow=1.0):
    m, nt, bs = mat(name); L = nt.links; tc = nd(nt, "ShaderNodeTexCoord"); no = nd(nt, "ShaderNodeTexNoise"); no.inputs["Scale"].default_value = scale; no.inputs["Detail"].default_value = det; L.new(tc.outputs["Object"], no.inputs["Vector"])
    cr = nd(nt, "ShaderNodeValToRGB"); cr.color_ramp.elements[0].color, cr.color_ramp.elements[1].color = (*c0, 1), (*c1, 1); cr.color_ramp.elements[0].position, cr.color_ramp.elements[1].position = .35, .68; L.new(no.outputs["Fac"], cr.inputs[0])
    g = nd(nt, "ShaderNodeNewGeometry"); pr = nd(nt, "ShaderNodeValToRGB"); pr.color_ramp.elements[0].position, pr.color_ramp.elements[1].position = .56, .78; L.new(g.outputs["Pointiness"], pr.inputs[0])
    ml = nd(nt, "ShaderNodeMath", operation="MULTIPLY"); ml.inputs[1].default_value = rimpow; L.new(pr.outputs[0], ml.inputs[0])
    mx = nd(nt, "ShaderNodeMix", data_type="RGBA"); L.new(ml.outputs[0], mx.inputs[0]); L.new(cr.outputs[0], mx.inputs[6]); mx.inputs[7].default_value = (*rim, 1)
    ao = nd(nt, "ShaderNodeAmbientOcclusion"); ao.inputs["Distance"].default_value = .06; mu = nd(nt, "ShaderNodeMix", data_type="RGBA", blend_type="MULTIPLY"); mu.inputs[0].default_value = .8; L.new(mx.outputs[2], mu.inputs[6]); L.new(ao.outputs["Color"], mu.inputs[7])
    L.new(mu.outputs[2], bs.inputs["Base Color"]); bs.inputs["Roughness"].default_value = rough
    vo = nd(nt, "ShaderNodeTexVoronoi"); vo.inputs["Scale"].default_value = scale * 5; L.new(tc.outputs["Object"], vo.inputs["Vector"]); ad = nd(nt, "ShaderNodeMath"); L.new(vo.outputs["Distance"], ad.inputs[0]); L.new(no.outputs["Fac"], ad.inputs[1])
    bp = nd(nt, "ShaderNodeBump"); bp.inputs["Strength"].default_value = bump; bp.inputs["Distance"].default_value = .01; L.new(ad.outputs[0], bp.inputs["Height"]); L.new(bp.outputs[0], bs.inputs["Normal"]); return m
LEA = rampmat("Leather", (.010, .009, .010), (.026, .021, .022), (.07, .055, .05), .40, 9, .16, rimpow=.7)
PLA = rampmat("Gum", (.060, .003, .006), (.15, .010, .014), (.30, .03, .03), .24, 14, .08, rimpow=.6)
BON = rampmat("Tooth", (.60, .50, .35), (.82, .75, .62), (.88, .83, .72), .22, 5, .03, rimpow=.3)
STE = rampmat("Steel", (.10, .10, .11), (.24, .24, .25), (.5, .5, .5), .3, 20, .05)
THR = rampmat("Thread", (.16, .02, .02), (.28, .04, .035), (.35, .06, .05), .7, 30, .2)
# ---------------------------------------------------------------- the shell
bm = bmesh.new(); NU, NZ = 36, 8; T = .03
us = [-UM + 2 * UM * i / NU for i in range(NU + 1)]
out, inn = [], []
for u in us:
    a, b = bot(u), top(u); o, n_ = [], []; ch = 1 - sm(.5, .9, abs(u))
    p = surf(u, a - .02, -.01); q = V((p.x * .62, p.y * .62 + .02, a - .045)); q = p.lerp(q, ch); o.append(bm.verts.new(q)); n_.append(bm.verts.new(q + V((0, 0, .025))))
    for k in range(NZ + 1):
        z = a + (b - a) * k / NZ; e = .010 * math.exp(-((1 - k / NZ) / .10) ** 2); o.append(bm.verts.new(surf(u, z, e))); n_.append(bm.verts.new(surf(u, z, -T)))
    out.append(o); inn.append(n_)
K = len(out[0])
for i in range(NU):
    for k in range(K - 1):
        bm.faces.new((out[i][k], out[i + 1][k], out[i + 1][k + 1], out[i][k + 1])); bm.faces.new((inn[i][k], inn[i][k + 1], inn[i + 1][k + 1], inn[i + 1][k]))
    bm.faces.new((out[i][K - 1], out[i + 1][K - 1], inn[i + 1][K - 1], inn[i][K - 1])); bm.faces.new((out[i][0], inn[i][0], inn[i + 1][0], out[i + 1][0]))
for i, s in ((0, 1), (NU, -1)):
    for k in range(K - 1):
        f = (out[i][k], out[i][k + 1], inn[i][k + 1], inn[i][k]); bm.faces.new(f if s > 0 else f[::-1])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); shell = obj("Shell", bm, LEA)
# ---------------------------------------------------------------- the centipede's path (u = round the head, towards the wearer's left; z)
PTS = [(-.80, .03), (-.64, -.13), (-.40, -.265), (-.14, -.325), (.14, -.32), (.40, -.25), (.62, -.09), (.725, .10), (.67, .29), (.48, .385), (.27, .345), (.175, .20), (.245, .065), (.40, .045), (.505, .15), (.455, .255), (.35, .25)]
def crom(x):
    i = min(int(x), len(PTS) - 2); t = x - i; P = [V(PTS[max(0, min(len(PTS) - 1, j))]) for j in (i - 1, i, i + 1, i + 2)]
    return .5 * (2 * P[1] + (P[2] - P[0]) * t + (2 * P[0] - 5 * P[1] + 4 * P[2] - P[3]) * t * t + (3 * P[1] - P[0] - 3 * P[2] + P[3]) * t ** 3)
D = [crom(k / 60) for k in range(60 * (len(PTS) - 1) + 1)]; acc = [0]
for a, b in zip(D, D[1:]): acc.append(acc[-1] + (b - a).length)
LEN = acc[-1]
def at(l):
    l = max(0, min(LEN, l)); lo, hi = 0, len(acc) - 2
    while lo < hi:
        m = (lo + hi + 1) // 2
        if acc[m] <= l: lo = m
        else: hi = m - 1
    return D[lo].lerp(D[lo + 1], (l - acc[lo]) / max(1e-6, acc[lo + 1] - acc[lo]))
def frame(l):
    p = at(l); q = (at(l + .015) - at(l - .015)).normalized(); w = surf(p.x, p.y); f = (surf(p.x + q.x * .01, p.y + q.y * .01) - w).normalized(); n = nrm(p.x, p.y); s = n.cross(f).normalized(); return w, f, s, n
def loft(bm, rings):
    vs = [[bm.verts.new(p) for p in r] for r in rings]; n = len(rings[0])
    for a, b in zip(vs, vs[1:]):
        for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bm.faces.new(vs[0][::-1]); bm.faces.new(vs[-1])
# where the path crosses the middle of the face
CEN = min((abs(at(LEN * k / 2000).x), LEN * k / 2000) for k in range(700))[1]
UPW, UPH = (.092, .076, .080, .076, .076, .092, .092, .078), (.135, .120, .138, .116, .108, .102, .094, .080)
LOW_, LOH = (.064, .068, .074, .074, .076, .092, .092, .084), (.108, .110, .122, .108, .100, .092, .084, .072)
def loc(l, d, h):   # l along the bite line, d up the face across it, h out
    pp = at(l); tq = (at(l + .02) - at(l - .02)).normalized(); q = pp + V((-tq.y, tq.x)) * d; c = surf(q.x, q.y); n = nrm(q.x, q.y); t3 = (surf(q.x + tq.x * .01, q.y + tq.y * .01) - c).normalized(); return c + n * h, t3, n
teeth, gums = bmesh.new(), bmesh.new()
def lerp(a, b, t): return a + (b - a) * t
for up, W, H in ((1, UPW, UPH), (-1, LOW_, LOH)):
    edge = [CEN]; info = []
    for sg in (1, -1):
        l = CEN
        for k in range(8):
            w, h = W[k], H[k]; mid = l + sg * w / 2; far = sm(.30, .66, abs(mid - CEN)); info.append((mid, w, h)); l += sg * w
            rings = []
            # gum end -> biting edge: neck, belly, shoulder, edge. Canines narrow to a point, molars stay broad
            can, mol = k == 2, k >= 5
            for d, ww, dep in ((1.10, .74, .012), (.62, .98, .050 if not mol else .054), (.20, 1.0 if not can else .80, .044), (.015, .86 if not can else .34, .020 if not mol else .032)):
                c, t3, n = loc(mid, up * (h * d + .003), 0); r = []
                for a, o in ((-.49, -.006), (-.40, .70), (0, 1.0), (.40, .70), (.49, -.006), (0, -.012)):
                    r.append(c + t3 * a * w * ww + n * (o * dep if o > 0 else o))
                rings.append(r)
            loft(teeth, rings)
    info.sort(); st = []
    for k, (m_, w, h) in enumerate(info):
        st.append((m_ - w / 2, h * .70)); st.append((m_, h * .98))
    st.append((info[-1][0] + info[-1][1] / 2, info[-1][2] * .70)); rings = []
    for k, (l, d0) in enumerate(st):   # scalloped: the gum dips between the teeth
        e = min(1, min(k, len(st) - 1 - k) / 5 + .25); pr = k % 2 == 0; r = []; do = (.185 if up > 0 else .165) * (1 - .22 * sm(.25, .70, abs(l - CEN))) * (.72 + .28 * e)
        for d, h in ((d0, .030 if pr else .048), (lerp(d0, do, .28), .048 if pr else .054), (lerp(d0, do, .62), .042), (do, .003), (do - .01, -.016), (d0 + .02, -.016)):
            r.append(loc(l, up * d, h * (e if h > 0 else 1))[0])
        rings.append(r)
    loft(gums, rings)
for m_ in (teeth, gums): bmesh.ops.recalc_face_normals(m_, faces=m_.faces)
TE = obj("Teeth", teeth, BON); GU = obj("Gums", gums, PLA)
# ---------------------------------------------------------------- straps, buckle, studs
bm = bmesh.new()
for zc, h, u0 in ((.0, .085, 1.10), (-.33, .065, 1.08)):
    rings = []
    for i in range(13):
        u = u0 + (2 * math.pi * .64 - 2 * u0) * i / 12; th = u / .64; z = zc + (.06 if zc == 0 else 0) * math.sin(math.pi * i / 12)
        r0, r1 = head(th, z) + .012, head(th, z) + .052; d = V((-math.sin(th), math.cos(th), 0)); rings.append([d * r0 + V((0, 0, z - h / 2)), d * r1 + V((0, 0, z - h / 2)), d * r1 + V((0, 0, z + h / 2)), d * r0 + V((0, 0, z + h / 2))])
    loft(bm, rings)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); ST = obj("Straps", bm, LEA); bm = bmesh.new()
def box(c, x, y, z, sx, sy, sz):
    vs = [bm.verts.new(c + x * a * sx + y * b * sy + z * d * sz) for a in (-1, 1) for b in (-1, 1) for d in (-1, 1)]
    for q in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)): bm.faces.new([vs[i] for i in q])
c = V((0, -(head(math.pi, .06) + .06), .06)); X, Y, Z = V((1, 0, 0)), V((0, -1, 0)), V((0, 0, 1))
for z in (-.062, .062): box(c + Z * z, X, Y, Z, .075, .014, .014)
for x in (-.065, .065): box(c + X * x, X, Y, Z, .014, .014, .05)
box(c, X, Y, Z, .010, .016, .06)
def stud(u, z, r=.026):
    w, n = surf(u, z), nrm(u, z); t = n.cross(Z).normalized(); b = n.cross(t)
    loft(bm, [[w + n * h + (t * math.cos(a * math.pi / 3) + b * math.sin(a * math.pi / 3)) * r * q for a in range(6)] for h, q in ((-.01, 1), (.014, 1), (.026, .5))])
for sg in (-1, 1):
    stud(1.12 * sg, .02); stud(1.10 * sg, -.30, .022)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); SD = obj("Steel", bm, STE)
# ---------------------------------------------------------------- stitches (high only): round the edge, beside the nose and under the chin
bm = bmesh.new()
def stitch(pts):
    for (u, z), (u2, z2) in zip(pts[::2], pts[1::2]):
        a, b = surf(u, z, .004), surf(u2, z2, .004); n = nrm(u, z); f = (b - a).normalized(); s = n.cross(f)
        loft(bm, [[c + s * r + n * h for r, h in ((-.0065, 0), (0, .009), (.0065, 0), (0, -.006))] for c in (a, a.lerp(b, .5) + n * .004, b)])
EDGE = [-UM + .05 + (2 * UM - .10) * i / 131 for i in range(132)]
stitch([(u, top(u) - .04) for u in EDGE]); stitch([(u, bot(u) + .04) for u in EDGE])
for sg in (-1, 1):
    stitch([(sg * (.13 + .10 * t), .05 - .20 * t - .02 * math.sin(t * 6)) for t in [i / 15 for i in range(16)]]); stitch([(sg * (.20 + .16 * t * t), -.60 + .16 * t) for t in [i / 11 for i in range(12)]])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); SW = obj("Stitch", bm, THR)
# the red cord: from the corner of the grin up the cheek and round the eye, sewn down
def cord(l0, l1, r):
    k = int((l1 - l0) / .022); bm = bmesh.new(); rings = []
    for i in range(k + 1):
        l = lerp(l0, l1, i / k); w_, f, s_, n = frame(l); e = min(1, min(i, k - i) / 3 + .3); rings.append([w_ + n * .006 + (s_ * math.cos(a * math.pi / 4) + n * math.sin(a * math.pi / 4)) * r * e for a in range(8)])
    loft(bm, rings); return bm
bm = cord(CEN + .70, LEN - .01, .017); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); CO = obj("Cord", bm, PLA)
bm = bmesh.new(); l = CEN + .76
while l < LEN - .03:
    w_, f, s_, n = frame(l); loft(bm, [[w_ + s_ * x + n * z + f * q for q, z2 in ((-.007, 0), (0, .008), (.007, 0)) for z in (z0 + z2,)] for x, z0 in ((-.036, -.002), (-.018, .018), (0, .026), (.018, .018), (.036, -.002))]); l += .058
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); CS = obj("CordStitch", bm, THR); HI = [SW, CO, CS]
LOW = [shell, TE, GU, ST, SD]
def audit(o):
    b = bmesh.new(); b.from_mesh(o.data); r = (sum(len(f.verts) - 2 for f in b.faces), sum(1 for e in b.edges if len(e.link_faces) != 2)); b.free(); return r
for o in LOW: print("AUDIT", o.name, *audit(o))
print("TRIS", sum(audit(o)[0] for o in LOW), "LEN", round(LEN, 2))
# ---------------------------------------------------------------- view
bm = bmesh.new(); rings = []
for i in range(15):
    z = -.6 + 1.2 * i / 14; rings.append([V((-head(a, z) * math.sin(a), head(a, z) * math.cos(a), z)) for a in [2 * math.pi * j / 40 for j in range(40)]])
loft(bm, rings); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); m, nt, bs = mat("Skin"); bs.inputs["Base Color"].default_value = (.10, .035, .02, 1); bs.inputs["Roughness"].default_value = .7; HD = obj("Head", bm, m)
bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=10, radius=.07); m, nt, bs = mat("Eye"); bs.inputs["Base Color"].default_value = (.01, .01, .01, 1); bs.inputs["Roughness"].default_value = .2; ey = obj("Eye", bm, m); ey.location = V((.21, .575, .13)); ey.scale = (.8, .4, 1.1)
w = bpy.data.worlds.new("W"); S.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.16, .17, .19, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .7
def light(p, e, s, c=(1, 1, 1)):
    l = bpy.data.lights.new("L", "AREA"); l.energy, l.size, l.color = e, s, c; o = bpy.data.objects.new("L", l); S.collection.objects.link(o); o.location = p; o.rotation_euler = (-V(p)).to_track_quat("-Z", "Y").to_euler()
light((2.4, 3.2, 2.4), 120, 1.6); light((-3.2, 2.2, .6), 70, 1.6, (1, .9, .86)); light((-1, -3, 2.2), 130, 1.4, (.8, .88, 1)); light((2.5, -1.5, .3), 50, 1)
cam = bpy.data.objects.new("C", bpy.data.cameras.new("C")); S.collection.objects.link(cam); S.camera = cam; S.render.engine = "CYCLES"; S.cycles.samples = 48; S.cycles.use_denoising = True; S.render.resolution_x = S.render.resolution_y = 760; S.view_settings.view_transform = "AgX"; S.render.image_settings.file_format = "JPEG"
os.makedirs(os.path.join(HERE, "renders"), exist_ok=True)
def shot(n, p, t=(0, 0, 0), f=62):
    cam.location = p; cam.rotation_euler = (V(t) - V(p)).to_track_quat("-Z", "Y").to_euler(); cam.data.lens = f; S.render.filepath = os.path.join(HERE, "renders", n + ".jpg"); bpy.ops.render.render(write_still=True)
if not BAKE:
    shot("front", (0, 4.2, .15), (0, 0, -.05)); shot("left", (-3.2, 2.9, .5), (0, 0, -.02)); shot("right", (3.2, 2.7, .1), (0, 0, -.05)); shot("back", (1.8, -3.8, .6), (0, 0, 0))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "Mask.blend"))
