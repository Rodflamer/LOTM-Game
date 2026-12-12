# Scythe v7 (2026-11-18): v6 with a SHARP-EDGED height-field handle (no stepped walls, every edge and spike a single
# knife edge) and the band ending before the blade tip. v6 notes follow.
# Scythe v6 (2026-11-18). The handle is ONE piece built from outlines traced off the user's reference (trace_reference.py
# -> trace.json): head, neck spikes and the black band along the blade's back keep the reference's exact curves.
#   * Curve objects with extrude + bevel (Blender's own tools) give every outline a rounded/chamfered edge.
#   * Three stacked plate levels (full outline, inset 4 px, inset 9 px) = the stepped panels of the Mjolnir head.
#   * The band carries a Mjolnir-style design: a recessed channel with a chain of raised ornaments inside it.
#   * Handle = head plates + band design + medallion ring + shaft + pommel joined into one mesh (one MeshPart),
#     textured with the baked lava-crack PBR maps (lava_bake.py).
#   * Blade = katana-style section with real UVs (length x width) and a baked crimson-metal texture (metal_bake.py).
# Run: blender -b --factory-startup -P make_scythe_v6.py
import sys, math, json
sys.path.insert(0, r"C:\Users\tyren\OneDrive\Documents\RobloxAssets\Guns")
import bpy, bmesh
from mathutils import Vector, Matrix
from gunkit import Kit

OUT = r"C:\Users\tyren\OneDrive\Documents\RobloxAssets\Scythe"
bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.data.collections.new("ScytheV7"); bpy.context.scene.collection.children.link(col)
bpy.context.view_layer.active_layer_collection = bpy.context.view_layer.layer_collection.children["ScytheV7"]
K = Kit(scale=0.0065, origin=(380, 560), collection=col, soft=False)
TR = json.load(open(OUT + "\\trace.json"))

HANDLE = K.mat("HandleMetal", (0.018, 0.012, 0.015), metal=0.85, rough=0.28)
BLADEM = K.mat("BladeMetal", (0.3, 0.01, 0.05), metal=0.9, rough=0.2)

# ------------------------------------------------------------------ helpers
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

def smooth(ob, sharp_deg=40, subsurf=0, weighted=True):
    if subsurf:
        md = ob.modifiers.new("sub", 'SUBSURF'); md.levels = subsurf; md.render_levels = subsurf; K.apply(ob, md)
    ob.data.shade_smooth(); ob.data.set_sharp_from_angle(angle=math.radians(sharp_deg))
    if weighted:   # Mjolnir-style custom normals: flat faces stay flat-lit, bevels carry the highlight
        md = ob.modifiers.new("wn", 'WEIGHTED_NORMAL'); md.keep_sharp = True; md.weight = 50; K.apply(ob, md)
    return ob

def curve_solid(name, loops, half_t, bevel, res=0):
    """Traced outlines -> a filled 2D curve, extruded to +-half_t with a bevelled rim, converted to a mesh.
    offset = -bevel keeps the bevelled silhouette on the traced line."""
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '2D'; cu.fill_mode = 'BOTH'
    cu.extrude = max(0.001, half_t - bevel); cu.bevel_depth = bevel; cu.bevel_resolution = res; cu.offset = -bevel
    for lp in loops:
        sp = cu.splines.new('POLY'); sp.points.add(len(lp) - 1)
        for p, (x, y) in zip(sp.points, lp):
            X, Z = K.P(x, y); p.co = (X, Z, 0, 1)
        sp.use_cyclic_u = True
    ob = bpy.data.objects.new(name, cu); col.objects.link(ob); ob.rotation_euler = (math.radians(90), 0, 0)
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.convert(target='MESH'); ob = bpy.context.active_object
    bpy.ops.object.transform_apply(rotation=True)
    bm = bmesh.new(); bm.from_mesh(ob.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bm.to_mesh(ob.data); bm.free()
    ob.data.materials.clear(); ob.data.materials.append(HANDLE); return ob

def rod(name, p0, p1, r_units, segs):
    a, b = K.P(*p0), K.P(*p1); dX, dZ = b[0] - a[0], b[1] - a[1]
    bpy.ops.mesh.primitive_cylinder_add(vertices=segs, radius=K.u(r_units), depth=math.hypot(dX, dZ),
                                        location=((a[0] + b[0]) / 2, 0, (a[1] + b[1]) / 2), rotation=(0, math.atan2(dX, dZ), 0))
    ob = bpy.context.active_object; ob.name = name; bpy.ops.object.transform_apply(rotation=True)
    ob.data.materials.append(HANDLE); return ob

def band_strip(name, pts, widths, y0, y1):
    """A flat strip following a centreline (drawing units), spanning thickness y0..y1 (studs) - used as a cutter."""
    bm = bmesh.new(); prev = None; n = len(pts)
    for i, (x, y) in enumerate(pts):
        a = pts[max(i - 1, 0)]; b = pts[min(i + 1, n - 1)]; dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy) or 1
        nx, ny = -dy / L, dx / L; w = widths[i] / 2
        pa, pb = K.P(x + nx * w, y + ny * w), K.P(x - nx * w, y - ny * w)
        vs = [bm.verts.new((pa[0], y0, pa[1])), bm.verts.new((pb[0], y0, pb[1])), bm.verts.new((pb[0], y1, pb[1])), bm.verts.new((pa[0], y1, pa[1]))]
        if prev:
            for k in range(4): bm.faces.new((prev[k], vs[k], vs[(k + 1) % 4], prev[(k + 1) % 4]))
        else: bm.faces.new(vs[::-1])
        prev = vs
    bm.faces.new(prev); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); ob = bpy.data.objects.new(name, me); col.objects.link(ob); return ob

# ------------------------------------------------------------------ HANDLE: traced plates (one piece)
T2 = 0.058                                     # band plateau height used for the channel / ornaments
def hf_height(d, t0, extra, k_px, ramp=(8, 30)):
    """SHARP profile (v7.1): a straight bevel from the knife edge up to t0 over k_px pixels, then an almost flat top
    that rises only `extra` toward the middle. The bevel meets the top in a crisp crease (crease vertices are traced
    at d = k_px), so faces read as flat planes instead of the rounded v7 dome."""
    top = min(1.0, max(0.0, (d - k_px) / max(1.0, ramp[1] - k_px)))
    return t0 * min(1.0, d / k_px) + extra * top
def hf_mesh(name, hf, t0, extra, k_px, ramp=(8, 30)):
    """Height-field plate: thickness grows from 0 at the traced outline (a knife edge) to a soft plateau.
    h(d) = t0 * (1 - exp(-d / k_px)) + extra * smoothstep(ramp, d); d = distance to the outline in px.
    Top and bottom share the boundary ring, so the mesh is closed and every edge comes to one sharp line."""
    def h(d): return hf_height(d, t0, extra, k_px, ramp)
    bm = bmesh.new(); top, bot = [], []
    for (x, y), d, isb in zip(hf["pts"], hf["d"], hf["b"]):
        X, Z = K.P(x, y)
        if isb:
            v = bm.verts.new((X, 0.0, Z)); top.append(v); bot.append(v)
        else:
            hh = h(d); top.append(bm.verts.new((X, hh, Z))); bot.append(bm.verts.new((X, -hh, Z)))
    for a_, b_, c_ in hf["tris"]:
        try: bm.faces.new((top[a_], top[b_], top[c_]))
        except ValueError: pass
        try: bm.faces.new((bot[c_], bot[b_], bot[a_]))
        except ValueError: pass
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(HANDLE)
    ob = bpy.data.objects.new(name, me); col.objects.link(ob); return ob
head2 = hf_mesh("headHF", TR["hf_head"], 0.056, 0.008, 6.0)
pom0 = hf_mesh("pomHF", TR["hf_pom"], 0.042, 0.004, 3.5, ramp=(4, 12))
head0 = head1 = pom1 = None
SH0, SH1 = (262, 386), (586, 860)
shaft = rod("shaft", (250, 369), (600, 880), 6.2, 24)

# Band design (Mjolnir-style): recessed channel along the band, with raised ornaments sitting in it
SPINE = [(120, 150), (160, 100), (205, 66), (262, 37), (350, 18), (450, 13), (550, 25), (640, 55), (700, 86), (735, 118)]
EDGE = [(150, 205), (190, 168), (216, 143), (256, 110), (320, 76), (400, 55), (500, 50), (600, 62), (680, 90), (735, 118)]
lower = {int(k): v for k, v in TR["band_lower"].items()}
# the blade's cutting edge follows the reference's pink outline where it shows, then the old curve to the tip
be = {int(k): v for k, v in TR["blade_edge"].items()}
pts = [(x, be[x] + 2) for x in range(170, 600, 30) if x in be]
pts = [(pts[i][0], sorted(p[1] for p in pts[max(0, i - 1):i + 2])[len(pts[max(0, i - 1):i + 2]) // 2]) for i in range(len(pts))]  # median-of-3 drops outliers
EDGE = [(150, 205)] + [p for p in pts if p[0] > 160] + [q for q in EDGE if q[0] > (pts[-1][0] + 30 if pts else 0)]
# no dents: replace the traced points with one smooth least-squares curve (quartic in x), pinned to the tip
import numpy as np
ex = np.array([p[0] for p in EDGE[1:]], float); ey = np.array([p[1] for p in EDGE[1:]], float)
wts = np.ones_like(ex); wts[-1] = 25.0
coef = np.polyfit(ex, ey, 4, w=wts); fit = np.poly1d(coef)
xs = list(range(int(ex[0]), 735, 25)) + [735]
EDGE = [(150, 205)] + [(x, float(fit(x))) for x in xs[:-1]] + [(735, 118)]
print("EDGE", [(x, round(y, 1)) for x, y in EDGE])
spine_pl = catmull(SPINE)
def top_at(x):
    best = min(spine_pl, key=lambda p: abs(p[0] - x)); return best[1]
cl, cw = [], []
for x in range(236, 584, 6):   # stops before the band tapers out (v7)
    lo = lower.get(x) or lower.get(x + 1) or lower.get(x - 1)
    if lo is None: continue
    tp = top_at(x) + 3; band_w = lo - tp
    if band_w < 14: continue
    cl.append((x, tp + band_w * 0.42)); cw.append(max(5.0, min(10.0, band_w * 0.3)))
cl = resample(catmull(cl[::3] + [cl[-1]], 8), 70); cw = [cw[min(len(cw) - 1, int(i * len(cw) / 70))] for i in range(70)]
# v7: no channel cut (it looked jumbled on the curved surface) - the ornaments and rail are embossed ON the surface,
# each piece sitting at the local height of the height field (looked up from the nearest traced point)
from mathutils import kdtree
HF = TR["hf_head"]; kd = kdtree.KDTree(len(HF["pts"]))
for i, (x, y) in enumerate(HF["pts"]): kd.insert((x, y, 0), i)
kd.balance()
def surf(x, y):
    _, i, _ = kd.find((x, y, 0)); return hf_height(HF["d"][i], 0.056, 0.008, 6.0)
orn = []
def leaf(c, ang, L, W):
    pts = []
    for k in range(16):
        q = 2 * math.pi * k / 16; r = (L / 2) * math.cos(q); s_ = (W / 2) * math.sin(q) * (1 - 0.55 * abs(math.cos(q)))
        pts.append((c[0] + r * math.cos(ang) - s_ * math.sin(ang), c[1] + r * math.sin(ang) + s_ * math.cos(ang)))
    return pts
for i in range(3, len(cl) - 3, 4):
    a_, b_ = cl[i - 1], cl[i + 1]; ang = math.atan2(b_[1] - a_[1], b_[0] - a_[0]); w = min(cw[i], 8.0)
    shape = leaf(cl[i], ang, w * 1.9, w * 0.85) if (i // 4) % 2 == 0 else             [(cl[i][0] + w * 0.42 * math.cos(2 * math.pi * k / 4 + ang), cl[i][1] + w * 0.42 * math.sin(2 * math.pi * k / 4 + ang)) for k in range(4)]
    hs = surf(*cl[i])
    for sgn in (1, -1):
        o = K.prism("orn", shape, sgn * (hs - 0.006), sgn * (hs + 0.006), HANDLE); K.chamfer(o, 0.003, 30); orn.append(o)
rail = []
for sgn in (1, -1):   # thin raised strand following the surface, threading the ornaments together
    bm_ = bmesh.new(); prev = None
    for i, (x, y) in enumerate(cl):
        a_ = cl[max(i - 1, 0)]; b_ = cl[min(i + 1, len(cl) - 1)]; dx_, dy_ = b_[0] - a_[0], b_[1] - a_[1]; L_ = math.hypot(dx_, dy_) or 1
        nx_, ny_ = -dy_ / L_ * 0.9, dx_ / L_ * 0.9; hs = surf(x, y)
        pa, pb = K.P(x + nx_, y + ny_), K.P(x - nx_, y - ny_)
        vs = [bm_.verts.new((pa[0], sgn * (hs - 0.004), pa[1])), bm_.verts.new((pb[0], sgn * (hs - 0.004), pb[1])),
              bm_.verts.new((pb[0], sgn * (hs + 0.0035), pb[1])), bm_.verts.new((pa[0], sgn * (hs + 0.0035), pa[1]))]
        if prev:
            for k in range(4): bm_.faces.new((prev[k], vs[k], vs[(k + 1) % 4], prev[(k + 1) % 4]))
        else: bm_.faces.new(vs[::-1])
        prev = vs
    bm_.faces.new(prev); bmesh.ops.recalc_face_normals(bm_, faces=bm_.faces)
    me_ = bpy.data.meshes.new("rail"); bm_.to_mesh(me_); bm_.free(); me_.materials.append(HANDLE)
    r_ = bpy.data.objects.new("rail", me_); col.objects.link(r_); rail.append(r_)

# Medallion ring (part of the handle) + symbol lens (own material)
C = (127, 200)
ring = K.cyl("ring", K.wp(*C), 'Y', K.u(32), 0.19, 48, HANDLE)
K.cut(ring, [K.cyl("ringhole", K.wp(*C), 'Y', K.u(22), 0.3, 48)])
md = ring.modifiers.new("Bevel", 'BEVEL'); md.width = 0.012; md.segments = 2; md.limit_method = 'ANGLE'; md.harden_normals = True; K.apply(ring, md)
ring.data.materials.clear(); ring.data.materials.append(HANDLE)

handle = K.join("Handle", [head2, pom0, shaft, ring] + orn + rail, HANDLE)
smooth(handle, 38, weighted=True)   # v7.1: crisp creases, flat planes stay flat-lit

TEX = OUT + "\\textures"
bpy.ops.mesh.primitive_uv_sphere_add(segments=40, ring_count=20, radius=K.u(22.5), location=K.wp(*C))
lens = bpy.context.active_object; lens.name = "SymbolLens"; lens.scale = (1, 0.8, 1); bpy.ops.object.transform_apply(scale=True)
lens.data.shade_smooth()
uvl = lens.data.uv_layers[0]; cx, cz = K.wp(*C)[0], K.wp(*C)[2]; R = K.u(22.5)
for poly in lens.data.polygons:
    back = poly.center.y < 0
    for li in poly.loop_indices:
        v = lens.data.vertices[lens.data.loops[li].vertex_index].co; u = (v.x - cx) / (2 * R)
        uvl.data[li].uv = ((0.5 - u) if back else (0.5 + u), 0.5 + (v.z - cz) / (2 * R))
SIG = bpy.data.materials.new("Symbol"); SIG.use_nodes = True; nt = SIG.node_tree; bsdf = nt.nodes["Principled BSDF"]
ic = nt.nodes.new("ShaderNodeTexImage"); ic.image = bpy.data.images.load(TEX + "\\jester_color.png")
ie = nt.nodes.new("ShaderNodeTexImage"); ie.image = bpy.data.images.load(TEX + "\\jester_emit.png")
nt.links.new(ic.outputs["Color"], bsdf.inputs["Base Color"]); nt.links.new(ie.outputs["Color"], bsdf.inputs["Emission Color"])
bsdf.inputs["Emission Strength"].default_value = 3.0; bsdf.inputs["Roughness"].default_value = 0.12
bsdf.inputs["Metallic"].default_value = 0.0; bsdf.inputs["Coat Weight"].default_value = 1.0
lens.data.materials.append(SIG)

# ------------------------------------------------------------------ BLADE: katana section with UVs (u = along, v = across)
N = 90
S_ = resample(catmull(SPINE), N); E_ = resample(catmull(EDGE), N)
# v7: under the band the blade's spine is tucked 8 px down (inside the band, whose edge is knife-thin), rising back to
# the true spine where the band ends, so the exposed tip keeps its full shape
def _ss(a, b, x):
    t = min(1.0, max(0.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
S_ = [(x, y + 8.0 * (1 - _ss(585, 645, x))) for x, y in S_]
def ht(t): return 0.040 * (1 - t) ** 0.8 + 0.006 * t
def bpt(i, f): return (S_[i][0] + (E_[i][0] - S_[i][0]) * f, S_[i][1] + (E_[i][1] - S_[i][1]) * f)
def section(t):
    # sharp: no groove (no dents), a long even grind from the ridge to a knife edge
    return [(0.0, 0.55), (0.035, 0.9), (0.40, 1.0), (0.55, 0.78), (0.70, 0.52), (0.85, 0.26), (0.95, 0.08), (1.0, 0.0)]
bm = bmesh.new(); uvk = {}; prev = None
for i in range(N - 1):
    t = i / (N - 1); h = ht(t); top = []
    for f, yf in section(t):
        X, Z = K.P(*bpt(i, f)); top.append(((X, max(h * yf, 0.0006 if f >= 1.0 else 0.0015), Z), f))
    ring_v = []
    for (co, f) in top: v = bm.verts.new(co); uvk[v] = (t, f); ring_v.append(v)
    for (co, f) in top[::-1]: v = bm.verts.new((co[0], -co[1], co[2])); uvk[v] = (t, f); ring_v.append(v)
    if prev:
        m = len(ring_v)
        for j in range(m): bm.faces.new((prev[j], ring_v[j], ring_v[(j + 1) % m], prev[(j + 1) % m]))
    else: bm.faces.new(ring_v[::-1])
    prev = ring_v
tx, tz = K.P(*S_[-1]); tv = bm.verts.new((tx, 0, tz)); uvk[tv] = (1.0, 0.5)
for j in range(len(prev)): bm.faces.new((prev[j], tv, prev[(j + 1) % len(prev)]))
uvlay = bm.loops.layers.uv.new("UVMap")
for fc in bm.faces:
    for lp in fc.loops: lp[uvlay].uv = uvk[lp.vert]
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Blade"); bm.to_mesh(me); bm.free(); me.materials.append(BLADEM)
blade = bpy.data.objects.new("Blade", me); col.objects.link(blade)
smooth(blade, 60, subsurf=1, weighted=False)

for ob in col.objects:
    if ob.type == 'MESH':
        tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        print(f"{ob.name:12s} {tris:6d} tris  {tuple(round(x, 2) for x in ob.dimensions)}" + ("  !! OVER 20k" if tris > 20000 else ""))

# ------------------------------------------------------------------ textures
exec(open(OUT + "\\lava_bake.py", encoding="utf-8").read())
exec(open(OUT + "\\metal_bake.py", encoding="utf-8").read())
if "--nobake" not in sys.argv:
    lava_bake(handle, "Handle", res=1024, seed=3.0, scale=7.0, width=0.03, patch_lo=0.47, patch_hi=0.63)
    metal_bake(blade, "Blade", res=1024)

# ------------------------------------------------------------------ renders
sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = 96; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'Standard'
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
    sc.render.filepath = f"{OUT}\\v7_{name}.png"; bpy.ops.render.render(write_still=True)
mid = Vector(K.wp(370, 530))
if "--norender" not in sys.argv:
    shot("ref", (mid.x, -30, mid.z), (mid.x, 0, mid.z), res=(1000, 1560), ortho=7.6)
    head = Vector(K.wp(200, 160))
    shot("head", head + Vector((-1.2, -3.2, 0.8)), head, lens=50, res=(1400, 1100))
    bandc = Vector(K.wp(430, 50))
    shot("band", bandc + Vector((0.3, -2.6, 0.9)), bandc, lens=45, res=(1400, 900))
    neck = Vector(K.wp(215, 300))
    shot("neck", neck + Vector((-0.4, -1.7, 0.3)), neck, lens=50, res=(1000, 1000))
    pm = Vector(K.wp(650, 950))
    shot("pommel", pm + Vector((-1.0, -2.2, 0.6)), pm, lens=60, res=(1000, 1000))
    shot("34", mid + Vector((-6, -9, 2.5)), mid, lens=50, res=(1100, 1300))
    sym = Vector(K.wp(*C)); shot("symbol", sym + Vector((0.2, -1.6, 0.15)), sym, lens=50, res=(1000, 1000))
    tipc = Vector(K.wp(660, 82)); shot("tip", tipc + Vector((0.15, -1.9, 0.35)), tipc, lens=45, res=(1400, 900))
    bl = Vector(K.wp(470, 62))
    shot("blade", bl + Vector((0.4, -2.2, -1.1)), bl, lens=40, res=(1400, 900))

# ------------------------------------------------------------------ export: shaft vertical, origin at the hand
for o in [o for o in col.objects if o.type != 'MESH']: bpy.data.objects.remove(o, do_unlink=True)
a, b = K.P(*SH0), K.P(*SH1); th = math.atan2(b[0] - a[0], b[1] - a[1])
grip = Vector(K.wp(470, 620))
for ob in col.objects: ob.location -= grip
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.transform_apply(location=True)
Rm = Matrix.Rotation(-(th - math.pi), 4, 'Y')
for ob in col.objects: ob.data.transform(Rm)
bpy.ops.wm.save_as_mainfile(filepath=f"{OUT}\\ScytheV7.blend")
bpy.ops.export_scene.gltf(filepath=f"{OUT}\\ScytheV7.glb", export_format='GLB', export_apply=True)
print("DONE")
