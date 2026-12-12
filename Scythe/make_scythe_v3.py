# Scythe v3 - gothic crimson/black reaper scythe, rebuilt from the user's reference image (2026-11-18).
# Built with gunkit (side-view drawing units = reference image pixels, x right, y down).
# Run: blender -b --factory-startup -P make_scythe_v3.py
import sys, math, random
sys.path.insert(0, r"C:\Users\tyren\OneDrive\Documents\RobloxAssets\Guns")
import bpy, bmesh
from mathutils import Vector
from gunkit import Kit

OUT = r"C:\Users\tyren\OneDrive\Documents\RobloxAssets\Scythe"
bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.data.collections.new("ScytheV3"); bpy.context.scene.collection.children.link(col)
bpy.context.view_layer.active_layer_collection = bpy.context.view_layer.layer_collection.children["ScytheV3"]  # ops-made parts land in col
K = Kit(scale=0.0065, origin=(380, 560), collection=col, soft=False)
random.seed(7)

BLACK = K.mat("Black", (0.018, 0.012, 0.015), metal=0.85, rough=0.28)
CRIM = K.mat("Crimson", (0.32, 0.015, 0.05), metal=0.9, rough=0.3)
GLOW = K.mat("Glow", (0.6, 0.0, 0.1), metal=0.3, rough=0.2, emit=(1.0, 0.03, 0.2))
GLOW.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 1.6
BLOOD = K.mat("BladeCrimson", (0.22, 0.0, 0.03), metal=0.9, rough=0.18, emit=(0.5, 0.0, 0.06))
BLOOD.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 0.35
WHITE = K.mat("Rune", (1, 0.85, 0.9), metal=0, rough=0.4, emit=(1, 0.8, 0.88))

# ------------------------------------------------------------------ helpers
def heading_path(start, ang, L, curl, n=14):
    """Centre line of a curling thorn: heading turns by `curl` degrees by the tip."""
    pts = [start]; x, y = start
    for i in range(1, n + 1):
        s = i / n; h = math.radians(ang + curl * s * s)
        x += math.cos(h) * L / n; y += math.sin(h) * L / n; pts.append((x, y))
    return pts

def thorn_poly(start, ang, L, W, curl, bite=0.55, n=14, taper=0.85):
    """Hooked thorn: convex on one side, a scalloped bite on the other, pointed tip."""
    c = heading_path(start, ang, L, curl, n); left = []; right = []
    for i, (x, y) in enumerate(c[:-1]):
        a = c[max(i - 1, 0)]; b = c[i + 1]; dx, dy = b[0] - a[0], b[1] - a[1]; l = math.hypot(dx, dy)
        nx, ny = -dy / l, dx / l; s = i / n; w = W / 2 * (1 - s) ** taper
        wl = w; wr = w * (1 - bite * math.sin(math.pi * min(1, s * 1.15)))
        left.append((x + nx * wl, y + ny * wl)); right.append((x - nx * wr, y - ny * wr))
    return left + [c[-1]] + right[::-1], c

def union(name, obs, m):
    base = obs[0]; base.name = name
    K.add(base, obs[1:]); base.data.materials.clear(); base.data.materials.append(m); return base

def rod_rot(p0, p1):
    a, b = K.P(*p0), K.P(*p1); dX, dZ = b[0] - a[0], b[1] - a[1]
    return math.atan2(dX, dZ), math.hypot(dX, dZ), ((a[0] + b[0]) / 2, 0, (a[1] + b[1]) / 2)

def rod(name, p0, p1, r_units, segs, m):
    th, L, mid = rod_rot(p0, p1)
    bpy.ops.mesh.primitive_cylinder_add(vertices=segs, radius=K.u(r_units), depth=L, location=mid, rotation=(0, th, 0))
    ob = bpy.context.active_object; ob.name = name; bpy.ops.object.transform_apply(rotation=True)
    ob.data.materials.append(m); return ob

def lathe(name, p0, p1, profile, segs, m):
    """Turned part along the line p0->p1 (drawing units); profile = [(u_units_from_p0, radius_units)]."""
    a = Vector((*K.P(*p0),)); b = Vector((*K.P(*p1),)); d = (b - a).normalized()
    ax = Vector((d.x, 0, d.y)); perp = Vector((d.y, 0, -d.x)); ey = Vector((0, 1, 0))
    bm = bmesh.new(); rings = []
    for u, r in profile:
        c = Vector((a.x, 0, a.y)) + ax * K.u(u)
        if r <= 0: rings.append([bm.verts.new(c)]); continue
        rings.append([bm.verts.new(c + K.u(r) * (math.cos(2 * math.pi * k / segs) * perp + math.sin(2 * math.pi * k / segs) * ey)) for k in range(segs)])
    bm.faces.new(rings[0][::-1])
    for r0, r1 in zip(rings, rings[1:]):
        if len(r1) == 1:
            for k in range(segs): bm.faces.new((r0[k], r0[(k + 1) % segs], r1[0]))
        else:
            for k in range(segs): bm.faces.new((r0[k], r0[(k + 1) % segs], r1[(k + 1) % segs], r1[k]))
    if len(rings[-1]) > 1: bm.faces.new(rings[-1])
    return K._link(name, bm, m)

def ribbon(name, pts3, w0, w1, m, half_t=0.0028):
    """Thin raised inlay line: pts3 = [(x, y, centre_thickness_studs)], width tapering w0->w1 units."""
    bm = bmesh.new(); prev = None; n = len(pts3)
    for i, (x, y, ty) in enumerate(pts3):
        a = pts3[max(i - 1, 0)]; b = pts3[min(i + 1, n - 1)]; dx, dy = b[0] - a[0], b[1] - a[1]
        l = math.hypot(dx, dy) or 1; nx, ny = -dy / l, dx / l; w = (w0 + (w1 - w0) * i / max(n - 1, 1)) / 2
        pa, pb = K.P(x + nx * w, y + ny * w), K.P(x - nx * w, y - ny * w)
        vs = [bm.verts.new((pa[0], ty - half_t, pa[1])), bm.verts.new((pb[0], ty - half_t, pb[1])),
              bm.verts.new((pb[0], ty + half_t, pb[1])), bm.verts.new((pa[0], ty + half_t, pa[1]))]
        if prev:
            for k in range(4): bm.faces.new((prev[k], vs[k], vs[(k + 1) % 4], prev[(k + 1) % 4]))
        else: bm.faces.new(vs[::-1])
        prev = vs
    bm.faces.new(prev); return K._link(name, bm, m)

def both_sides(ob):
    """Copy a +Y detail to the -Y side."""
    c = ob.copy(); c.data = ob.data.copy(); col.objects.link(c)
    for v in c.data.vertices: v.co.y = -v.co.y
    c.data.flip_normals(); return [ob, c]

def catmull(pts, seg=12):
    out = []; P = [pts[0]] + pts + [pts[-1]]
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = P[i - 1], P[i], P[i + 1], P[i + 2]
        for k in range(seg):
            t = k / seg; t2, t3 = t * t, t * t * t
            out.append(tuple(0.5 * (2 * p1[j] + (-p0[j] + p2[j]) * t + (2 * p0[j] - 5 * p1[j] + 4 * p2[j] - p3[j]) * t2 + (-p0[j] + 3 * p1[j] - 3 * p2[j] + p3[j]) * t3) for j in range(2)))
    out.append(pts[-1]); return out

def resample(pl, n):
    d = [0]
    for a, b in zip(pl, pl[1:]): d.append(d[-1] + math.dist(a, b))
    out = []
    for i in range(n):
        s = d[-1] * i / (n - 1); k = max(j for j in range(len(d)) if d[j] <= s + 1e-9); k = min(k, len(pl) - 2)
        f = (s - d[k]) / ((d[k + 1] - d[k]) or 1); out.append((pl[k][0] + (pl[k + 1][0] - pl[k][0]) * f, pl[k][1] + (pl[k + 1][1] - pl[k][1]) * f))
    return out

# ------------------------------------------------------------------ HEAD: crimson core + black overlay plates
C = (127, 200)
ARMS = [  # (angle deg in image space, length, base width, curl deg)
    (-112, 116, 96, -40), (-98, 104, 74, 30), (-148, 112, 94, -42), (174, 116, 90, 44),
    (140, 156, 86, 32), (104, 98, 90, 40), (6, 118, 82, 38), (-28, 88, 66, 22), (40, 104, 84, 32),
    # second tier: short spikes between the big ones
    (-130, 84, 44, -20), (-96, 80, 40, 18), (-165, 78, 40, -22), (157, 82, 40, 24), (122, 88, 40, 22), (-8, 74, 36, 22), (24, 76, 36, 20)]
HOLES = [((114, 154), 12), ((71, 205), 10), ((110, 262), 12), ((177, 177), 10), ((172, 218), 9)]
NECK_A, NECK_B = (150, 238), (266, 392)
neck_ang = math.degrees(math.atan2(NECK_B[1] - NECK_A[1], NECK_B[0] - NECK_A[0]))

def head_layer(name, shrink, t, m):
    parts = []
    hub = [(C[0] + (46 - shrink) * math.cos(2 * math.pi * k / 40), C[1] + (46 - shrink) * math.sin(2 * math.pi * k / 40)) for k in range(40)]
    parts.append(K.prism("hub", hub, -t, t))
    for i, (ang, L, W, curl) in enumerate(ARMS):
        st = (C[0] + 18 * math.cos(math.radians(ang)), C[1] + 18 * math.sin(math.radians(ang)))
        poly, _ = thorn_poly(st, ang, L - 14 - shrink * 1.6, W - shrink * 2, curl, bite=0.78, taper=1.15)
        parts.append(K.prism(f"arm{i}", poly, -t, t))
    # neck: tapered spine down to the shaft with backward barbs on both sides
    nl = math.dist(NECK_A, NECK_B); dx, dy = (NECK_B[0] - NECK_A[0]) / nl, (NECK_B[1] - NECK_A[1]) / nl
    w0, w1 = 44 - shrink * 2, 15 - shrink * 2
    neck = [(NECK_A[0] - dy * w0 / 2, NECK_A[1] + dx * w0 / 2), (NECK_B[0] - dy * w1 / 2, NECK_B[1] + dx * w1 / 2),
            (NECK_B[0] + dy * w1 / 2, NECK_B[1] - dx * w1 / 2), (NECK_A[0] + dy * w0 / 2, NECK_A[1] - dx * w0 / 2)]
    parts.append(K.prism("neck", neck, -t, t))
    for k, s in enumerate((0.28, 0.5, 0.7, 0.88)):
        bx, by = NECK_A[0] + dx * nl * s, NECK_A[1] + dy * nl * s; L = 44 - 6 * k - shrink * 1.4; W = 26 - 3 * k - shrink * 1.5
        for side in (+1, -1):
            poly, _ = thorn_poly((bx, by), neck_ang + side * 128, L, W, side * -18, bite=0.45, n=8)
            parts.append(K.prism(f"barb{k}{side}", poly, -t, t))
    ob = union(name, parts, m)
    K.cut(ob, [K.prism("hole", [(hx + (r + shrink) * math.cos(2 * math.pi * k / 24), hy + (r + shrink) * math.sin(2 * math.pi * k / 24)) for k in range(24)], -t - 0.05, t + 0.05) for (hx, hy), r in HOLES])
    ob.data.materials.clear(); ob.data.materials.append(m)
    return ob

core = head_layer("HeadCore", 0, 0.045, CRIM); K.chamfer(core, 0.006, 40)
over = head_layer("Head", 3.5, 0.062, BLACK); K.chamfer(over, 0.009, 40)

# medallion: black ring, faceted crimson gem, white rune
ring = K.cyl("ring", K.wp(*C), 'Y', K.u(34), 0.17, 40, BLACK)
K.cut(ring, [K.cyl("ringhole", K.wp(*C), 'Y', K.u(23), 0.3, 40)]); K.chamfer(ring, 0.012, 30)
ring.data.materials.clear(); ring.data.materials.append(BLACK)
lip = K.cyl("lip", K.wp(*C), 'Y', K.u(25.5), 0.15, 40, CRIM)
K.cut(lip, [K.cyl("liphole", K.wp(*C), 'Y', K.u(21), 0.3, 40)]); K.chamfer(lip, 0.006, 30)
lip.data.materials.clear(); lip.data.materials.append(CRIM); lip.name = "MedallionLip"
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=K.u(23), location=K.wp(*C))
gem = bpy.context.active_object; gem.name = "Gem"; gem.scale = (1, 0.72, 1); bpy.ops.object.transform_apply(scale=True)
gem.data.materials.append(GLOW)
gy = K.u(23) * 0.72
rune = []
for pts in ([(127, 189), (127, 211)], [(119, 196), (127, 189), (135, 196)], [(120, 207), (134, 207)]):
    pl = resample(pts, 6)
    rune += both_sides(ribbon("rune", [(x, y, gy - 0.004) for x, y in pl], 2.6, 2.6, WHITE, half_t=0.01))
rune = K.join("Rune", rune, WHITE)

# crimson ridge veins down the centre of each arm on both faces
veins = []
for ang, L, W, curl in ARMS[:9]:
    st = (C[0] + 30 * math.cos(math.radians(ang)), C[1] + 30 * math.sin(math.radians(ang)))
    c = heading_path(st, ang, L - 30, curl)
    pl = [(x, y, 0.062) for x, y in c[6:12]]
    veins += both_sides(ribbon("v", pl, 3.2, 1.0, GLOW))

# ------------------------------------------------------------------ BLADE: wedge section, black spine band + glowing edge band
SPINE = [(120, 150), (160, 100), (205, 66), (262, 37), (350, 18), (450, 13), (550, 25), (640, 55), (700, 86), (735, 118)]
EDGE = [(150, 205), (190, 168), (216, 143), (256, 110), (320, 76), (400, 55), (500, 50), (600, 62), (680, 90), (735, 118)]
N = 70
S_ = resample(catmull(SPINE), N); E_ = resample(catmull(EDGE), N)
def ht(t): return 0.036 * (1 - t) + 0.008 * t
def frac(t): return 0.44 + 0.16 * t
def bpt(i, f): return (S_[i][0] + (E_[i][0] - S_[i][0]) * f, S_[i][1] + (E_[i][1] - S_[i][1]) * f)
body_bm, mid_bm, edge_bm = bmesh.new(), bmesh.new(), bmesh.new()
prev = None
for i in range(N - 1):
    t = i / (N - 1); h = ht(t); B = bpt(i, frac(t)); G = bpt(i, 0.86 + 0.06 * t)
    sX, sZ = K.P(*S_[i]); bX, bZ = K.P(*B); gX, gZ = K.P(*G); eX, eZ = K.P(*E_[i])
    hg = max(0.004, h * 0.32)
    bv = [body_bm.verts.new(v) for v in ((sX, h, sZ), (bX, h * 0.9, bZ), (bX, -h * 0.9, bZ), (sX, -h, sZ))]
    mv = [mid_bm.verts.new(v) for v in ((bX, h * 0.9, bZ), (gX, hg, gZ), (gX, -hg, gZ), (bX, -h * 0.9, bZ))]
    ev = [edge_bm.verts.new(v) for v in ((gX, hg, gZ), (eX, 0.002, eZ), (eX, -0.002, eZ), (gX, -hg, gZ))]
    cur = (bv, mv, ev)
    if prev:
        for bmx, a, b, ks in ((body_bm, prev[0], bv, ((0, 1), (2, 3), (3, 0))), (mid_bm, prev[1], mv, ((0, 1), (2, 3))),
                              (edge_bm, prev[2], ev, ((0, 1), (1, 2), (2, 3)))):
            for k in ks: bmx.faces.new((a[k[0]], b[k[0]], b[k[1]], a[k[1]]))
    else:
        for bmx, v in zip((body_bm, mid_bm, edge_bm), cur): bmx.faces.new(v[::-1])
    prev = cur
tx, tz = K.P(*S_[-1])
for bmx, a, ks in ((body_bm, prev[0], ((0, 1), (2, 3), (3, 0))), (mid_bm, prev[1], ((0, 1), (2, 3))), (edge_bm, prev[2], ((0, 1), (1, 2), (2, 3)))):
    tv = bmx.verts.new((tx, 0, tz))
    for k in ks: bmx.faces.new((a[k[0]], tv, a[k[1]]))
blade = K._link("Blade", body_bm, BLACK); mid_band = K._link("BladeCrimson", mid_bm, BLOOD); edge = K._link("BladeEdge", edge_bm, GLOW)
for ob in (blade, mid_band, edge):
    md = ob.modifiers.new("ws", 'WEIGHTED_NORMAL'); ob.data.shade_smooth()
    ob.data.set_sharp_from_angle(angle=math.radians(35)) if hasattr(ob.data, "set_sharp_from_angle") else None

# glowing veins branching out of the blade root over the black band
def blade_vein(t0, f0, steps, dt, drift):
    pts = []; t, f = t0, f0
    for _ in range(steps):
        i = min(int(t * (N - 1)), N - 2); p = bpt(i, f); pts.append((p[0], p[1], ht(t) * (1 - 0.1 * f / 0.44) + 0.0015))
        t += dt; f = min(0.4, max(0.06, f + random.uniform(-drift, drift)))
    return pts
for f0, dt in ((0.36, 0.05), (0.24, 0.042), (0.12, 0.034)):
    main = blade_vein(0.02, f0, 10, dt, 0.03)
    veins += both_sides(ribbon("bv", main, 2.2, 0.6, GLOW))
    t0 = 0.02 + dt * 3
    br = blade_vein(t0, max(0.08, f0 - 0.1), 4, dt * 0.8, 0.02)
    veins += both_sides(ribbon("bb", br, 1.4, 0.5, GLOW))
veins = K.join("Veins", veins, GLOW)

# ------------------------------------------------------------------ SHAFT + POMMEL
SH0, SH1, TIP = (262, 386), (586, 860), (727, 1042)
shaft = rod("Shaft", SH0, SH1, 6.0, 16, BLACK); K.chamfer(shaft, 0.004, 40)
trim = []
d = Vector(((SH1[0] - SH0[0]), (SH1[1] - SH0[1]))).normalized()
for u in (6, 22, 400, 560, 572):
    c = (SH0[0] + d.x * u, SH0[1] + d.y * u)
    trim.append(rod("collar", (c[0] - d.x * 3, c[1] - d.y * 3), (c[0] + d.x * 3, c[1] + d.y * 3), 8.2, 16, CRIM))
for o in trim: K.chamfer(o, 0.004, 40)
trim = K.join("Trim", trim, CRIM)
pom = lathe("Pommel", SH1, TIP, [(0, 6.2), (0, 9), (9, 10), (15, 7), (34, 7), (44, 10.5), (54, 7), (82, 6.5), (94, 8.5), (106, 6.2),
                                  (150, 7), (178, 11.5), (198, 8), (232, 0)], 8, BLACK)
K.chamfer(pom, 0.004, 25)
pang = math.degrees(math.atan2(TIP[1] - SH1[1], TIP[0] - SH1[0])); fins = []
for u, L, W in ((12, 24, 22), (46, 34, 26), (176, 28, 24)):
    c = (SH1[0] + (TIP[0] - SH1[0]) * u / 232, SH1[1] + (TIP[1] - SH1[1]) * u / 232)
    for side in (+1, -1):
        poly, _ = thorn_poly(c, pang + side * 132, L, W, side * -16, bite=0.5, n=8)
        fins.append(K.prism("fin", poly, -0.022, 0.022))
fins = K.join("PommelFins", fins, BLACK); K.chamfer(fins, 0.005, 40)
fins.data.materials.clear(); fins.data.materials.append(BLACK)

# ------------------------------------------------------------------ finish, renders, export
for ob in col.objects:
    if ob.type == 'MESH' and ob.name not in ("Blade", "BladeCrimson", "BladeEdge", "Gem"):
        ob.data.polygons.foreach_set("use_smooth", [False] * len(ob.data.polygons))
for ob in col.objects:
    if ob.type == 'MESH':
        tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        print(f"{ob.name:12s} {tris:6d} tris  {tuple(round(x, 2) for x in ob.dimensions)}" + ("  !! OVER 20k" if tris > 20000 else ""))

sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = 96; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'AgX'
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.36, 0.36, 0.38, 1)
def target(p):
    e = bpy.data.objects.new("T", None); e.location = p; col.objects.link(e); return e
def aim(ob, p):
    c = ob.constraints.new('TRACK_TO'); c.target = target(p); c.track_axis = 'TRACK_NEGATIVE_Z'; c.up_axis = 'UP_Y'
for nm, loc, pw in (("Key", (-5, -8, 9), 3200), ("Rim", (7, 7, 4), 2200), ("Fill", (5, -8, -3), 700), ("Top", (0, -3, 12), 900)):
    ld = bpy.data.lights.new(nm, 'AREA'); ld.energy = pw; ld.size = 5
    lo = bpy.data.objects.new(nm, ld); lo.location = loc; col.objects.link(lo); aim(lo, (0, 0, 0))
cam = bpy.data.cameras.new("Cam"); co = bpy.data.objects.new("Cam", cam); col.objects.link(co); sc.camera = co
def shot(name, loc, at, lens=50, res=(1400, 1000), ortho=None):
    co.constraints.clear(); co.location = loc; aim(co, at)
    cam.type = 'ORTHO' if ortho else 'PERSP'
    if ortho: cam.ortho_scale = ortho
    else: cam.lens = lens
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = f"{OUT}\\v3_{name}.png"; bpy.ops.render.render(write_still=True)

mid = Vector(K.wp(370, 530))
if "--norender" not in sys.argv:
    shot("ref", (mid.x, -30, mid.z), (mid.x, 0, mid.z), res=(1000, 1560), ortho=7.6)
    head = Vector(K.wp(200, 160))
    shot("head", head + Vector((-1.2, -3.2, 0.8)), head, lens=50, res=(1400, 1100))
    bl = Vector(K.wp(420, 60))
    shot("blade", bl + Vector((0.2, -3.2, -0.9)), bl + Vector((0.4, 0, -0.1)), lens=35, res=(1400, 900))
    pm = Vector(K.wp(650, 950))
    shot("pommel", pm + Vector((-1.0, -2.2, 0.6)), pm, lens=60, res=(1000, 1000))
    shot("34", mid + Vector((-6, -9, 2.5)), mid, lens=50, res=(1100, 1300))
    shot("back", (mid.x, 30, mid.z), (mid.x, 0, mid.z), res=(1000, 1560), ortho=7.6)

# Upright for Roblox: shaft vertical, origin at the hand position on the shaft
for o in [o for o in col.objects if o.type != 'MESH']: bpy.data.objects.remove(o, do_unlink=True)
th, _, _ = rod_rot(SH0, SH1)
grip = Vector(K.wp(470, 620))
for ob in col.objects:
    ob.location -= grip
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.transform_apply(location=True)
import mathutils
R = mathutils.Matrix.Rotation(-(th - math.pi), 4, 'Y')
for ob in col.objects:
    ob.data.transform(R)
bpy.ops.wm.save_as_mainfile(filepath=f"{OUT}\\ScytheV3.blend")
bpy.ops.export_scene.gltf(filepath=f"{OUT}\\ScytheV3.glb", export_format='GLB', export_apply=True)
print("DONE")
