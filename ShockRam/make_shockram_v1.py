"""Shock-Ram Gauntlet (original design). Right hand.
+Y = towards the fingers, +Z = back of the hand, +X = outside (little finger side).
blender -b -P make_shockram.py            -> ShockRam.blend + audit.json
Every game piece is built here WITHOUT bevels; `hi()` adds them for the renders / bake source."""
import bpy, bmesh, math, json, os
from mathutils import Vector as V, Matrix as M
HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
S = bpy.context.scene

# ------------------------------------------------------------------ materials
def mat(name, col, rough, metal, wear=None, emit=0, noise=0.06):
    m = bpy.data.materials.new(name); m.use_nodes = True
    n = m.node_tree.nodes; l = m.node_tree.links; b = n["Principled BSDF"]
    b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal
    if emit:
        b.inputs["Base Color"].default_value = (*col, 1)
        b.inputs["Emission Color"].default_value = (*col, 1); b.inputs["Emission Strength"].default_value = emit
        return m
    tc = n.new("ShaderNodeTexCoord")
    nz = n.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 3.2; nz.inputs["Detail"].default_value = 9
    l.new(tc.outputs["Object"], nz.inputs["Vector"])
    mx = n.new("ShaderNodeMix"); mx.data_type = "RGBA"
    mx.inputs["A"].default_value = (*[c * (1 - noise * 4) for c in col], 1); mx.inputs["B"].default_value = (*col, 1)
    rp = n.new("ShaderNodeValToRGB"); rp.color_ramp.elements[0].position = .35; rp.color_ramp.elements[1].position = .62
    l.new(nz.outputs["Fac"], rp.inputs["Fac"]); l.new(rp.outputs["Color"], mx.inputs["Factor"])
    out = mx.outputs["Result"]
    if wear:                                                    # chipped edges
        bv = n.new("ShaderNodeBevel"); bv.samples = 6; bv.inputs["Radius"].default_value = .028
        g = n.new("ShaderNodeNewGeometry"); d = n.new("ShaderNodeVectorMath"); d.operation = "DOT_PRODUCT"
        l.new(bv.outputs["Normal"], d.inputs[0]); l.new(g.outputs["Normal"], d.inputs[1])
        n2 = n.new("ShaderNodeTexNoise"); n2.inputs["Scale"].default_value = 11; n2.inputs["Detail"].default_value = 8
        l.new(tc.outputs["Object"], n2.inputs["Vector"])
        s = n.new("ShaderNodeMath"); s.operation = "SUBTRACT"; s.inputs[0].default_value = 1; l.new(d.outputs["Value"], s.inputs[1])
        mu = n.new("ShaderNodeMath"); mu.operation = "MULTIPLY"; l.new(s.outputs[0], mu.inputs[0]); l.new(n2.outputs["Fac"], mu.inputs[1])
        r2 = n.new("ShaderNodeValToRGB"); r2.color_ramp.elements[0].position = .016; r2.color_ramp.elements[1].position = .035
        l.new(mu.outputs[0], r2.inputs["Fac"])
        m2 = n.new("ShaderNodeMix"); m2.data_type = "RGBA"; m2.inputs["B"].default_value = (*wear, 1)
        l.new(out, m2.inputs["A"]); l.new(r2.outputs["Color"], m2.inputs["Factor"]); out = m2.outputs["Result"]
        mm = n.new("ShaderNodeMath"); mm.operation = "MAXIMUM"; mm.inputs[1].default_value = metal
        l.new(r2.outputs["Color"], mm.inputs[0]); l.new(mm.outputs[0], b.inputs["Metallic"])
    l.new(out, b.inputs["Base Color"])
    return m
BONE = mat("Bone", (.60, .565, .49), .46, 0, wear=(.17, .165, .16))
GUN = mat("Gunmetal", (.052, .058, .068), .38, .85, wear=(.36, .36, .37))
DARK = mat("Rubber", (.014, .014, .017), .72, 0)
STEEL = mat("RamSteel", (.28, .285, .30), .20, 1, noise=.03)
COP = mat("Copper", (.62, .235, .09), .30, 1)
GLOW = mat("Volt", (.16, .045, .95), .4, 0, emit=2.6)

# ------------------------------------------------------------------ helpers
PIECES = {}
def obj(name, verts, faces, m, piece, smooth=False, bev=.012):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in verts], [], faces)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces: f.smooth = smooth
    bm.to_mesh(me); bm.free()
    me.materials.append(m); o = bpy.data.objects.new(name, me); S.collection.objects.link(o)
    o["piece"] = piece; o["bev"] = bev; PIECES.setdefault(piece, []).append(o); return o

def grid_solid(outer, inner):
    """closed solid from two matching grids [row][col]"""
    r, c = len(outer), len(outer[0]); v = [p for g in (outer, inner) for row in g for p in row]
    I = lambda k, i, j: k * r * c + i * c + j
    f = []
    for i in range(r - 1):
        for j in range(c - 1):
            f.append((I(0, i, j), I(0, i, j + 1), I(0, i + 1, j + 1), I(0, i + 1, j)))
            f.append((I(1, i, j), I(1, i + 1, j), I(1, i + 1, j + 1), I(1, i, j + 1)))
    for i in range(r - 1):
        for j in (0, c - 1): f.append((I(0, i, j), I(0, i + 1, j), I(1, i + 1, j), I(1, i, j)))
    for j in range(c - 1):
        for i in (0, r - 1): f.append((I(0, i, j), I(0, i, j + 1), I(1, i, j + 1), I(1, i, j)))
    return v, f

def loft(rings, cap=True, closed=True):
    n = len(rings[0]); v = [p for r in rings for p in r]; f = []
    for i in range(len(rings) - 1):
        for j in range(n if closed else n - 1):
            k = (j + 1) % n; f.append((i * n + j, i * n + k, (i + 1) * n + k, (i + 1) * n + j))
    if cap: f += [tuple(range(n)), tuple(range((len(rings) - 1) * n, len(rings) * n))]
    return v, f

def xf(v, mtx): return [mtx @ V(p) for p in v]
def frame(pos, y, z=(0, 0, 1)):
    y = V(y).normalized(); x = y.cross(V(z)).normalized(); z = x.cross(y)
    return M.Translation(V(pos)) @ M((x, y, z)).transposed().to_4x4()

def lathe(name, prof, m, piece, mtx=M(), n=16, smooth=True, tube=False, bev=.008):
    """prof = [(y, r)] around Y; r=0 ends not needed, ends are capped. tube: last ring joins the first"""
    rings = [[V((r * math.cos(2 * math.pi * (j + .5) / n), y, r * math.sin(2 * math.pi * (j + .5) / n))) for j in range(n)] for y, r in prof]
    if tube: rings.append(rings[0])
    v, f = loft(rings, cap=not tube)
    if tube:
        L = len(prof); v = v[:L * n]; f = [tuple(i % (L * n) for i in q) for q in f]
    o = obj(name, xf(v, mtx), f, m, piece, smooth, bev); o["auto"] = 1; return o

def box(name, mtx, a, b, m, piece, ch=0, taper=1, bev=.012):
    """box in mtx space from a to b; ch chamfers the X/Z cross-section, taper scales the +Y end"""
    x0, y0, z0 = a; x1, y1, z1 = b; c = ch
    pr = [(x0 + c, z0), (x1 - c, z0), (x1, z0 + c), (x1, z1 - c), (x1 - c, z1), (x0 + c, z1), (x0, z1 - c), (x0, z0 + c)] if c else [(x0, z0), (x1, z0), (x1, z1), (x0, z1)]
    cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
    r = [[V((x, y0, z)) for x, z in pr], [V((cx + (x - cx) * taper, y1, cz + (z - cz) * taper)) for x, z in pr]]
    v, f = loft(r); return obj(name, xf(v, mtx), f, m, piece, False, bev)

def bolt(p, nrm, r, piece, m=GUN):
    nrm = V(nrm); up = V((0, 1, 0)) if abs(nrm.y) < .9 else V((1, 0, 0))
    lathe("bolt", [(-.02, r), (.018, r), (.030, r * .72)], m, piece, frame(p, nrm, up), 6, False, bev=.004)

def tube(name, pts, r, m, piece, n=8, ribs=0):
    P = [V(p) for p in pts]; curve = []
    for i in range(len(P) - 1):
        a, b, c, d = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        for k in range(6):
            t = k / 6; curve.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    curve.append(P[-1]); rings = []; up = V((0, 0, 1)); L = len(curve)
    for i, p in enumerate(curve):
        t = (curve[min(i + 1, L - 1)] - curve[max(i - 1, 0)]).normalized()
        s = t.cross(up); s = s.normalized() if s.length > .05 else t.cross(V((1, 0, 0))).normalized()
        w = t.cross(s).normalized(); up = -w if w.dot(up) < 0 else w
        rr = r * (1.0 if not ribs or i % 2 else .84)
        rings.append([p + (s * math.cos(a) + w * math.sin(a)) * rr for a in [2 * math.pi * j / n for j in range(n)]])
    v, f = loft(rings); o = obj(name, v, f, m, piece, True, 0); o["auto"] = 1; return o

# ------------------------------------------------------------------ armour surface (right half, mirrored)
SEC = [(.045, 1.0), (.40, .985), (.80, .74), (1.0, .30), (1.0, -.20), (.80, -.60), (.52, -.80)]
class Surf:
    def __init__(s, st): s.st = st
    def raw(s, u, y):
        st = s.st; i = 0
        while i < len(st) - 2 and y > st[i + 1][0]: i += 1
        a, b = st[i], st[i + 1]; t = (y - a[0]) / (b[0] - a[0])
        w = a[1] + (b[1] - a[1]) * t; h = a[2] + (b[2] - a[2]) * t
        k = min(int(u), len(SEC) - 2); q = u - k
        sx = SEC[k][0] + (SEC[k + 1][0] - SEC[k][0]) * q; sz = SEC[k][1] + (SEC[k + 1][1] - SEC[k][1]) * q
        return V((sx * w, y, sz * h))
    def nrm(s, u, y):
        n = V()
        for du in (-.04, .04):
            uu = min(max(u + du, .01), len(SEC) - 1.01)
            a = s.raw(uu + .005, y) - s.raw(uu - .005, y); b = s.raw(uu, y + .01) - s.raw(uu, y - .01)
            n += a.cross(b).normalized()
        n.normalize()
        return n if n.dot(V((s.raw(u, y).x, 0, s.raw(u, y).z))) > 0 else -n
    def grid(s, u0, u1, y0, y1, off, skew=0):
        us = [u0] + [k for k in range(len(SEC)) if u0 + 1e-3 < k < u1 - 1e-3] + [u1]
        ys = [y0] + [a[0] for a in s.st if y0 + 1e-3 < a[0] < y1 - 1e-3] + [y1]
        G = []
        for y in ys:
            row = []
            for u in us:
                yy = y + skew * (u - u0) / (u1 - u0) * (1 if y != y0 else .999)
                row.append(s.raw(u, yy) + s.nrm(u, yy) * off)
            G.append(row)
        return G
    def plate(s, name, u0, u1, y0, y1, t, m, piece, base=-.01, side=1, skew=0, lip=0, bev=.012):
        o, i = s.grid(u0, u1, y0, y1, t, skew), s.grid(u0, u1, y0, y1, base, skew)
        mir = lambda G: [[V((p.x * side, p.y, p.z)) for p in r] for r in G]
        v, f = grid_solid(mir(o), mir(i)); return obj(name, v, f, m, piece, False, bev)
    def at(s, u, y, off=0, side=1):
        p, n = s.raw(u, y) + s.nrm(u, y) * off, s.nrm(u, y)
        return V((p.x * side, p.y, p.z)), V((n.x * side, n.y, n.z))

REAR = Surf([(-1.75, .47, .47), (-1.30, .585, .58), (-.95, .66, .65), (-.46, .70, .68)])
CUFF = Surf([(.20, .74, .70), (.42, .83, .78), (.82, .93, .84), (1.02, .88, .80)])

for side, tag in ((1, "R"), (-1, "L")):
    P = "ShellRear" + tag
    REAR.plate("rear", 0, 6, -1.75, -.46, 0, BONE, P, -.075, side)
    REAR.plate("rib_f", 0, 6, -.56, -.44, .05, GUN, P, -.01, side)                       # collar next to the coils
    REAR.plate("rib_b", 0, 6, -1.77, -1.66, .035, GUN, P, -.01, side)                    # elbow lip
    REAR.plate("top", .18, 1.55, -1.42, -.66, .055, BONE, P, -.01, side, skew=-.12)      # stepped armour
    REAR.plate("topin", .42, .96, -1.22, -.86, .075, GUN, P, 0, side, skew=-.05)
    REAR.plate("low", 4.3, 5.75, -1.20, -.66, .05, BONE, P, -.01, side, skew=.14)
    REAR.plate("acc", .62, 1.50, -1.60, -1.50, .022, GUN, P, 0, side, bev=.004)
    for u, y in ((.35, -.74), (1.35, -.85), (.35, -1.36), (5.55, -.72), (4.5, -.74)):
        bolt(*REAR.at(u, y, .055, side), .034, P)
    # elbow vent: dark bed, glowing slot behind slanted louvres
    REAR.plate("ventbed", 2.06, 3.94, -1.50, -.72, .012, DARK, P, -.01, side)
    REAR.plate("ventfr1", 1.94, 2.12, -1.54, -.68, .07, GUN, P, -.01, side)
    REAR.plate("ventfr2", 3.88, 4.06, -1.54, -.68, .07, GUN, P, -.01, side)
    for k in range(5):
        y = -1.46 + k * .155
        REAR.plate("glow", 2.16, 3.84, y + .075, y + .115, .022, GLOW, P, 0, side, bev=0)
        o, i = REAR.grid(2.12, 3.88, y, y + .075, .085), REAR.grid(2.12, 3.88, y, y + .075, .015)
        for G in (o,):                                                                  # lean the louvre back
            G[0] = [p + V((0, -.05, 0)) for p in G[0]]
            G[1] = [p + V((0, -.035, 0)) for p in G[1]]
        mir = lambda G: [[V((p.x * side, p.y, p.z)) for p in r] for r in G]
        v, f = grid_solid(mir(o), mir(i)); obj("louvre", v, f, GUN, P, False, .006)
    # swept elbow fins
    for u, reach, y0, y1 in ((1.75, .30, -1.62, -.98), (3.0, .36, -1.66, -1.56), (4.28, .24, -1.62, -1.02)):
        if u == 3.0: continue
        p0, n = REAR.at(u, y0, -.02, side); p1, _ = REAR.at(u, y1, -.02, side)
        t = n.cross(V((0, 1, 0))).normalized()
        tip0 = p0 + n * reach * .8 + V((0, -.34, 0)); tip1 = p0 + n * reach * 1.02 + V((0, -.20, 0)) ; mid = p1 * .55 + p0 * .45 + n * (reach * .72)
        prof = [p0, p1, mid, tip1, tip0]
        th = (.085, .085, .07, .042, .036)
        v = [p + t * h for p, h in zip(prof, th)] + [p - t * h for p, h in zip(prof, th)]
        f = [(0, 1, 2, 3, 4), (5, 9, 8, 7, 6)] + [(k, (k + 1) % 5, (k + 1) % 5 + 5, k + 5) for k in range(5)]
        obj("fin", v, f, GUN, P, False, .016)
    # cuff
    P = "ShellCuff" + tag
    CUFF.plate("cuff", 0, 6, .20, 1.02, 0, BONE, P, -.085, side)
    CUFF.plate("crib", 0, 6, .18, .30, .045, GUN, P, -.01, side)
    CUFF.plate("wedge", 1.15, 3.55, .42, 1.06, .085, BONE, P, -.01, side, skew=.0)       # shoulder wedge
    CUFF.plate("wedgein", 2.10, 2.90, .50, .78, .12, GUN, P, 0, side)
    CUFF.plate("wglow", 2.28, 2.72, .555, .605, .135, GLOW, P, 0, side, bev=0)
    CUFF.plate("wglow2", 2.28, 2.72, .665, .715, .135, GLOW, P, 0, side, bev=0)
    CUFF.plate("toppad", .2, .92, .38, .94, .05, BONE, P, -.01, side, skew=-.10)
    CUFF.plate("sidelow", 3.75, 5.6, .40, .96, .05, BONE, P, -.01, side, skew=-.10)
    for k in range(3): CUFF.plate("acc", 4.15 + k * .36, 4.32 + k * .36, .56, .86, .062, GUN, P, 0, side, skew=-.10, bev=.004)
    for u, y in ((1.35, .50), (1.35, .97), (3.3, .50), (3.3, .97)): bolt(*CUFF.at(u, y, .085, side), .036, P)
    for u, y in ((4.0, .47), (5.3, .47), (.55, .80)): bolt(*CUFF.at(u, y, .05, side), .032, P)
    # hinge barrels on the bottom edges
    for s, y0, y1, P in ((REAR, -1.35, -.70, "ShellRear" + tag), (CUFF, .40, .95, "ShellCuff" + tag)):
        p, _ = s.at(6, y0, 0, side); q, _ = s.at(6, y1, 0, side); L = (q - p).length
        for k in range(3):
            a = L * k / 3 + .015; lathe("hinge", [(a, .055), (a + L / 3 - .03, .055)], GUN, P if k % 2 else "Keel", frame(p, q - p), 10)

# latches across the top seam
for s, y in ((REAR, -1.05), (REAR, -.62), (CUFF, .62)):
    z = s.raw(0, y).z
    mt = M.Translation((0, y, z))
    P = "Latches"
    box("lat", mt, (-.15, -.085, -.02), (.15, .085, .085), GUN, P, .035)
    box("latb", mt, (-.055, -.115, .05), (.055, .115, .115), STEEL, P, .02)
    for sx in (-.105, .105): bolt((sx, y, z + .083), (0, 0, 1), .026, P, STEEL)

# ------------------------------------------------------------------ sleeve, collar, keel
def ell(y, w, h, n=20, z=0): return [V((w * math.cos(2 * math.pi * j / n), y, z + h * math.sin(2 * math.pi * j / n))) for j in range(n)]
out = [ell(y, w, h) for y, w, h in ((-1.72, .40, .40), (-1.3, .50, .49), (-.46, .60, .57), (.2, .62, .58), (.95, .60, .56))]
inn = [ell(y, w, h) for y, w, h in ((.90, .50, .46), (-.46, .50, .47), (-1.3, .40, .39), (-1.72, .345, .345))]
v, f = loft(out + inn, cap=False); n = 20; L = 9 * n
f += [((L - n) + j, (L - n) + (j + 1) % n, (j + 1) % n, j) for j in range(n)]
# wrist end closed by the bellows ring below
o = obj("sleeve", v, f, DARK, "Sleeve", True); o["auto"] = 1
pr = [(.90, .50)]
for k in range(4): pr += [(.95 + k * .075, .535 - k * .012), (.985 + k * .075, .475 - k * .012)]
o = lathe("bellows", pr, DARK, "Sleeve", M.Scale(.92, 4, V((0, 0, 1))) , 20)
box("keel", M(), (-.36, -1.45, -.63), (.36, -.46, -.50), GUN, "Keel", .05)
box("keel2", M(), (-.44, -.46, -.62), (.44, .20, -.50), GUN, "Keel", .05)
box("keel3", M(), (-.46, .20, -.74), (.46, 1.0, -.56), GUN, "Keel", .06)
box("keelrail", M(), (-.12, -1.35, -.70), (.12, -.5, -.60), BONE, "Keel", .03)
for y in (-1.2, -.95, -.7): bolt((0, y, -.70), (0, 0, -1), .035, "Keel")
# ------------------------------------------------------------------ coil ring (8 separate segments, charge one by one)
CY = -.13
lathe("core", [(CY - .30, .63), (CY - .30, .70), (CY + .30, .72), (CY + .30, .64)], DARK, "CoilCore", M.Scale(.96, 4, V((0, 0, 1))), 24, tube=True)
for e in (-.295, .265): lathe("rail", [(CY + e, .66), (CY + e, .765), (CY + e + .035, .765), (CY + e + .035, .66)], GUN, "CoilCore", M.Scale(.96, 4, V((0, 0, 1))), 24, tube=True)
def arcblock(name, a0, a1, r0, r1, y0, y1, m, piece, k=3, bev=.01):
    G0, G1 = [], []
    for y in (y0, y1):
        G0.append([V((r1 * math.cos(a), y, r1 * math.sin(a) * .96)) for a in [a0 + (a1 - a0) * i / k for i in range(k + 1)]])
        G1.append([V((r0 * math.cos(a), y, r0 * math.sin(a) * .96)) for a in [a0 + (a1 - a0) * i / k for i in range(k + 1)]])
    v, f = grid_solid(G0, G1); return obj(name, v, f, m, piece, False, bev)
for s in range(8):
    c = math.radians(90 + 22.5 + 45 * s); P = "Coil%d" % (s + 1)
    for w in range(5):                                                                  # windings across the arm
        y = CY - .205 + w * .102
        a0, a1 = c - math.radians(16.5), c + math.radians(16.5)
        G = []
        for i in range(5):
            a = a0 + (a1 - a0) * i / 4; e = .70 if i in (0, 4) else .79
            ring = []
            for dy, r in ((-.044, e - .09), (-.044, e - .02), (-.02, e), (.02, e), (.044, e - .02), (.044, e - .09)):
                ring.append(V((r * math.cos(a), y + dy, r * math.sin(a) * .96)))
            G.append(ring)
        v, f = loft(G); o = obj("wind", v, f, COP, P, True, 0); o["auto"] = 1
    a = math.radians(90 + 45 * s)
    if s in (0, 4): pass
    arcblock("post", a - .075, a + .075, .68, .80, CY - .27, CY + .27, GUN, "CoilCore", 1)
    arcblock("node", a - .030, a + .030, .79, .815, CY - .17, CY + .17, GLOW, P, 1, 0)

# ------------------------------------------------------------------ ram drum
DC = V((0, 0, -1.30)); RR = .255; DT = M.Translation(DC)
def tri(y, r, n=5, rot=0):
    ring = []
    for k in range(3):
        b = math.radians(-90 + 120 * k) + rot; cx, cz = RR * math.cos(b), RR * math.sin(b)
        for i in range(n + 1):
            a = b - math.radians(60) + math.radians(120) * i / n; ring.append(V((cx + r * math.cos(a), y, cz + r * math.sin(a))))
    return [V((-p.x, p.y, -p.z)) for p in ring]
pr = [(.16, .15), (.20, .20), (.42, .20), (.45, .165), (.62, .165), (.65, .20), (.93, .20), (.98, .15)]
v, f = loft([tri(y, r) for y, r in pr]); o = obj("drum", xf(v, DT), f, GUN, "Drum", True, .01); o["auto"] = 1
v, f = loft([tri(y, r) for y, r in ((.685, .202), (.70, .215), (.88, .215), (.895, .202))]); o = obj("drumband", xf(v, DT), f, BONE, "Drum", True, .008); o["auto"] = 1
v, f = loft([tri(y, r) for y, r in ((.505, .172), (.565, .172))]); o = obj("drumglow", xf(v, DT), f, GLOW, "Drum", True, 0); o["auto"] = 1
lathe("hub", [(-.02, .10), (.05, .13), (1.00, .13), (1.06, .085)], STEEL, "Drum", DT, 16)
for k in range(3):
    b = math.radians(90 + 120 * k); c = DC + V((RR * math.cos(b), 0, RR * math.sin(b))); mt = M.Translation(c)
    lathe("colF", [(.95, .165), (1.06, .165), (1.10, .14), (1.10, .112), (.95, .112)], STEEL, "Drum", mt, 16, tube=True)
    lathe("colB", [(.18, .15), (.10, .15), (.07, .115), (.18, .115)], STEEL, "Drum", mt, 16, tube=True)
    P = "Ram%d" % (k + 1)
    lathe("rod", [(-.30, .10), (1.36, .10)], STEEL, P, mt, 16)
    lathe("butt", [(-.46, .085), (-.42, .135), (-.31, .135), (-.27, .105)], GUN, P, mt, 12, smooth=False)
    lathe("buttg", [(-.375, .139), (-.345, .139)], GLOW, P, mt, 12, smooth=False, bev=0)
    lathe("head", [(1.30, .105), (1.34, .150), (1.47, .170), (1.60, .170), (1.66, .135)], GUN, P, mt, 8, smooth=False)
    lathe("headg", [(1.40, .163), (1.435, .172)], GLOW, P, mt, 8, smooth=False, bev=0)
    lathe("tip", [(1.64, .10), (1.72, .085), (1.76, .045)], STEEL, P, mt, 8, smooth=False)
    for j in range(3):
        a = 2 * math.pi * j / 3; bolt(c + V((.125 * math.cos(a), 1.10, .125 * math.sin(a))), (0, 1, 0), .02, "Drum") if False else None
# yoke: two bearing plates from the keel to the hub
for y in (.04, 1.0):
    pts = [(-.40, .69), (.40, .69), (.20, .14), (.15, -.13), (-.15, -.13), (-.20, .14)]
    r = [[V((x, yy, z)) for x, z in pts] for yy in (y - .02, y + .085)]
    if y > .5:                                                                            # front plate is a narrow stem between the two top rams
        pts = [(-.40, .69), (.40, .69), (.13, .34), (.11, -.12), (-.11, -.12), (-.13, .34)]
        r = [[V((x, yy, z)) for x, z in pts] for yy in (y + .0, y + .08)]
    v, f = loft(r); obj("yoke", xf(v, DT), f, BONE if y < .5 else GUN, "Keel", False, .015)
    box("yokefoot", M.Translation((0, y + .03, -.70)), (-.44, -.11, -.03), (.44, .10, .10), GUN, "Keel", .03)
    for sx in (-.3, .3): bolt((sx, y + .03, -.735), (0, 0, -1), .03, "Keel")
# power hoses: coil ring -> drum yoke
for sx in (-1, 1):
    tube("hose", [(sx * .60, -.02, -.46), (sx * .66, .02, -.66), (sx * .60, .10, -.92), (sx * .40, .07, -1.08), (sx * .17, .06, -1.22)], .062, DARK, "Keel", 8, 1)
    lathe("hosecap", [(0, .085), (.10, .085)], GUN, "Keel", frame((sx * .585, -.02, -.42), (sx * .06, 0, -.2)), 10)

# ------------------------------------------------------------------ hand
def octa(y, w, z0, z1, c): return [V(p) for p in ((-w + c, y, z0), (w - c, y, z0), (w, y, z0 + c), (w, y, z1 - c), (w - c, y, z1), (-w + c, y, z1), (-w, y, z1 - c), (-w, y, z0 + c))]
v, f = loft([octa(1.14, .44, -.30, .26, .12), octa(1.35, .58, -.32, .30, .12), octa(1.86, .66, -.26, .30, .12), octa(1.95, .62, -.20, .24, .12)])
obj("palm", v, f, DARK, "Hand", False, .02)
box("palmpad", M(), (-.42, 1.38, -.36), (.46, 1.80, -.28), GUN, "Hand", .05)
box("palmglow", M(), (-.06, 1.50, -.375), (.10, 1.68, -.34), GLOW, "Hand", .02, bev=0)
def guard(name, pts_rows, t, m, bev=.015):
    o = [[V(p) for p in r] for r in pts_rows]; i = [[p - V((p.x * .06, 0, t)) for p in r] for r in o]
    v, f = grid_solid(o, i); return obj(name, v, f, m, "Hand", False, bev)
rows = lambda S: [[(x * w, y, z0 + z * h) for x, z in ((-1, -.55), (-.92, .25), (-.5, .92), (0, 1), (.5, .92), (.92, .25), (1, -.55))] for y, w, z0, h in S]
guard("back", rows([(1.10, .60, .20, .34), (1.34, .70, .22, .34), (1.70, .80, .22, .30)]), .10, BONE)
guard("back2", rows([(1.30, .40, .33, .28), (1.64, .46, .30, .29)]), .12, BONE)
guard("backin", rows([(1.37, .24, .37, .28), (1.56, .27, .355, .28)]), .12, GUN)
box("backglow", M.Translation((0, 1.40, .655)), (-.035, 0, -.03), (.035, .14, .012), GLOW, "Hand", .01, bev=0)
for sx in (-1, 1):
    bolt((sx * .33, 1.36, .575), (sx * .25, 0, 1), .03, "Hand"); bolt((sx * .37, 1.58, .55), (sx * .25, 0, 1), .03, "Hand")
# knuckle bar: the widest part of the gauntlet
bar = lambda y, w, z0, z1, c: octa(y, w, z0, z1, c)
v, f = loft([bar(1.66, .86, .02, .56, .13), bar(1.74, .97, -.02, .60, .15), bar(1.98, .97, .00, .56, .15), bar(2.06, .86, .08, .48, .12)])
obj("bar", v, f, GUN, "Hand", False, .02)
XS = [-.63, -.21, .21, .63]
for x in XS:
    mt = M.Translation((x, 0, 0))
    r = [[V(p) for p in ((-.185, y, z0), (.185, y, z0), (.185, y, z1 - .07), (.11, y, z1), (-.11, y, z1), (-.185, y, z1 - .07))] for y, z0, z1 in ((1.72, .16, .655), (1.98, .10, .655), (2.12, .12, .52))]
    v, f = loft(r); obj("cap", xf(v, mt), f, BONE, "Hand", False, .015)
    lathe("stud", [(2.10, .115), (2.16, .115), (2.19, .085)], GUN, "Hand", M.Translation((x, 0, .31)), 8, False)
    lathe("studg", [(2.15, .062), (2.20, .062), (2.215, .04)], GLOW, "Hand", M.Translation((x, 0, .31)), 8, False, bev=0)

def seg(piece, mt, L, w, h, tip=False):
    """finger segment along +Y: dark core, joint pin, top plate"""
    k = .86 if not tip else .74
    r = [octa(0.02, w * .86, -h, h * .55, h * .35), octa(L * .9, w * .86 * k, -h * k, h * .55 * k, h * .33)]
    if tip: r.append(octa(L, w * .5, -h * .4, h * .2, h * .2))
    v, f = loft(r); obj("fcore", xf(v, mt), f, DARK, piece, False, .012)
    lathe("pin", [(-w * 1.02, h * .62), (w * 1.02, h * .62)], GUN, piece, mt @ M.Rotation(-math.pi / 2, 4, "Z"), 10)
    e = L * (1.0 if tip else .88)
    rows = []
    for y, s, zz in ((L * .10, 1, 1), (e * .62, .97, 1.02), (e, .84 if not tip else .62, .9 if not tip else .35)):
        rows.append([V((x * w * s, y, z * h * zz)) for x, z in ((-1.04, -.1), (-.96, .55), (-.45, 1.05), (.45, 1.05), (.96, .55), (1.04, -.1))])
    inn = [[V((p.x * .8, p.y, p.z - h * .35)) for p in r] for r in rows]
    v, f = grid_solid(rows, inn); obj("fplate", xf(v, mt), f, BONE, piece, False, .010)
JOINTS = {}
def chain(name, base, spread, curls, Ls, w, h):
    mt = M.Translation(V(base)) @ M.Rotation(math.radians(spread), 4, "Z")
    for i, (c, L) in enumerate(zip(curls, Ls)):
        mt = mt @ M.Rotation(math.radians(-c), 4, "X")
        JOINTS["%s_%d" % (name, i + 1)] = [list(r) for r in mt]
        seg("%s_%d" % (name, i + 1), mt, L, w * (1 - .06 * i), h * (1 - .07 * i), i == len(Ls) - 1)
        mt = mt @ M.Translation((0, L, 0))
for nme, x, sp, k in (("Index", XS[0] + .07, 3, .97), ("Middle", XS[1] + .02, 1, 1.05), ("Ring", XS[2] - .02, -1, 1.0), ("Little", XS[3] - .07, -3, .86)):
    chain(nme, (x, 1.98, .06), sp, (38, 46, 40), (.44 * k, .34 * k, .30 * k), .168, .165)
# thumb (inner side, -X)
mt = M.Translation((-.60, 1.30, -.10)) @ M.Rotation(math.radians(38), 4, "Z") @ M.Rotation(math.radians(-18), 4, "X") @ M.Rotation(math.radians(-50), 4, "Y")
for i, (L, c, zt) in enumerate(((.36, 0, 0), (.32, 22, -20), (.28, 20, -14))):
    mt = mt @ M.Rotation(math.radians(zt), 4, "Z") @ M.Rotation(math.radians(-c), 4, "X"); JOINTS["Thumb_%d" % (i + 1)] = [list(r) for r in mt]
    seg("Thumb_%d" % (i + 1), mt, L, .185 - .012 * i, .175 - .012 * i, i == 2); mt = mt @ M.Translation((0, L, 0))

# ------------------------------------------------------------------ audit, save
rep = {}; tot = 0
for p, obs in PIECES.items():
    t = op = ng = sl = 0
    for o in obs:
        bm = bmesh.new(); bm.from_mesh(o.data)
        op += sum(1 for e in bm.edges if len(e.link_faces) != 2)
        ng += sum(1 for f in bm.faces if len(f.verts) > 4)
        bmesh.ops.triangulate(bm, faces=bm.faces); t += len(bm.faces)
        sl += sum(1 for f in bm.faces if f.calc_area() < 1e-6); bm.free()
    rep[p] = dict(parts=len(obs), tris=t, open_edges=op, flat_caps=ng, degenerate=sl); tot += t
json.dump(dict(total=tot, pieces=rep, joints=JOINTS), open(os.path.join(HERE, "audit.json"), "w"), indent=1)
print("TOTAL", tot, "pieces", len(rep))
for p, r in sorted(rep.items(), key=lambda a: -a[1]["tris"])[:14]: print("AUD", p, r)
print("BAD", {p: (r["open_edges"], r["degenerate"]) for p, r in rep.items() if r["open_edges"] or r["degenerate"]})
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "ShockRam.blend"))
