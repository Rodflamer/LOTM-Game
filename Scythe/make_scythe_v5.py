# Scythe v5 - v4 + lessons from Sythe.blend and Mjolnir.blend (2026-11-18): extrude-built hooked spikes on the handle,
# a texture-based glowing symbol (emissive map, like Mjolnir's), chamfers with hardened normals, and a baked
# PBR lava-crack texture (colour/emission/roughness/normal) on the head and handle.
# (v4 notes:) v3 rebuilt with sword-making lessons from Katanas.blend: katana-style blade section,
# ridged thorn blades instead of flat plates, smooth shading with angle-sharp edges, subdivided blade.
# Built with gunkit (side-view drawing units = reference image pixels, x right, y down).
# Run: blender -b --factory-startup -P make_scythe_v3.py
import sys, math, random
sys.path.insert(0, r"C:\Users\tyren\OneDrive\Documents\RobloxAssets\Guns")
import bpy, bmesh
from mathutils import Vector
from gunkit import Kit

OUT = r"C:\Users\tyren\OneDrive\Documents\RobloxAssets\Scythe"
bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.data.collections.new("ScytheV5"); bpy.context.scene.collection.children.link(col)
bpy.context.view_layer.active_layer_collection = bpy.context.view_layer.layer_collection.children["ScytheV5"]  # ops-made parts land in col
K = Kit(scale=0.0065, origin=(380, 560), collection=col, soft=False)
random.seed(7)

BLACK = K.mat("HeadMetal", (0.018, 0.012, 0.015), metal=0.85, rough=0.28)
SHAFTM = K.mat("ShaftMetal", (0.018, 0.012, 0.015), metal=0.85, rough=0.28)
BLADEB = K.mat("BladeBlack", (0.018, 0.012, 0.015), metal=0.85, rough=0.25)
CRIM = K.mat("Crimson", (0.32, 0.015, 0.05), metal=0.9, rough=0.3)
GLOW = K.mat("Glow", (0.6, 0.0, 0.1), metal=0.3, rough=0.2, emit=(1.0, 0.03, 0.2))
GLOW.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 1.1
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

# ------------------------------------------------------------------ blade-style parts (lessons from Katanas.blend)
# Every sharp part is built like a sword: a raised centre ridge, flats that fall away to a thin (not zero) edge,
# thickness tapering toward the tip, smooth shading with sharp edges only above an angle. No flat slabs.
def multi_link(name, bm, mats):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for m in mats: me.materials.append(m)
    ob = bpy.data.objects.new(name, me); col.objects.link(ob); return ob

def smooth(ob, sharp_deg=40, subsurf=0):
    if subsurf:
        md = ob.modifiers.new("sub", 'SUBSURF'); md.levels = subsurf; md.render_levels = subsurf; K.apply(ob, md)
    ob.data.shade_smooth(); ob.data.set_sharp_from_angle(angle=math.radians(sharp_deg)); return ob

def ridged(name, left, right, tip, tr0, tr1, band=0.3, edge_t=0.004, mats=(BLACK, CRIM)):
    """Solid between two side lines (drawing units) with a centre ridge; ends in a point (tip) or a flat cap."""
    bm = bmesh.new(); rings = []; n = len(left)
    for i in range(n):
        s = i / max(n - 1, 1); Lp, Rp = left[i], right[i]; Cp = ((Lp[0] + Rp[0]) / 2, (Lp[1] + Rp[1]) / 2)
        Lb = (Cp[0] + (Lp[0] - Cp[0]) * (1 - band), Cp[1] + (Lp[1] - Cp[1]) * (1 - band))
        Rb = (Cp[0] + (Rp[0] - Cp[0]) * (1 - band), Cp[1] + (Rp[1] - Cp[1]) * (1 - band))
        tr = tr0 + (tr1 - tr0) * s; tb = tr * 0.5
        top = [(Lp, edge_t), (Lb, tb), (Cp, tr), (Rb, tb), (Rp, edge_t)]
        pts = top + [(p, -t) for p, t in top[::-1]]
        rings.append([bm.verts.new((K.P(*p)[0], t, K.P(*p)[1])) for p, t in pts])
    seg_mat = [1, 0, 0, 1, 1, 1, 0, 0, 1, 1]
    for r0, r1 in zip(rings, rings[1:]):
        for j in range(10):
            f = bm.faces.new((r0[j], r1[j], r1[(j + 1) % 10], r0[(j + 1) % 10])); f.material_index = seg_mat[j]
    bm.faces.new(rings[0][::-1])
    if tip:
        tv = bm.verts.new((K.P(*tip)[0], 0, K.P(*tip)[1]))
        for j in range(10):
            f = bm.faces.new((rings[-1][j], tv, rings[-1][(j + 1) % 10])); f.material_index = seg_mat[j]
    else:
        bm.faces.new(rings[-1])
    return multi_link(name, bm, mats)

def ridged_thorn(name, start, ang, L, W, curl, tr, bite=0.6, taper=1.1, n=12):
    poly, _ = thorn_poly(start, ang, L, W, curl, bite=bite, n=n, taper=taper)
    return ridged(name, poly[:n], poly[n + 1:][::-1], poly[n], tr, tr * 0.3)

def hole_cutters(t):
    return [K.prism("hole", [(hx + r * math.cos(2 * math.pi * k / 24), hy + r * math.sin(2 * math.pi * k / 24)) for k in range(24)], -t, t) for (hx, hy), r in HOLES]

# ------------------------------------------------------------------ EXTRUDE-BUILT SPIKES (lesson from Sythe.blend)
# Box-modelling: start from a small diamond face and repeat extrude -> rotate -> move -> scale, then merge the
# last ring to a point. All quads, one edge loop per step, so the spike bends smoothly and tapers like a horn.
from mathutils import Matrix
def extrude_spike(bm, start, ang, L, W, T, curl, steps=8, taper=0.8, mat=0, prong=None):
    """start/L/W in drawing units, T = half thickness in studs, ang/curl in image-space degrees."""
    a = math.radians(ang); P0 = Vector((K.P(*start)[0], 0, K.P(*start)[1]))
    hd = Vector((math.cos(a), 0, -math.sin(a))); n = Vector((math.sin(a), 0, math.cos(a)))
    vs = [bm.verts.new(P0 + n * K.u(W) / 2), bm.verts.new(P0 + Vector((0, T, 0))),
          bm.verts.new(P0 - n * K.u(W) / 2), bm.verts.new(P0 - Vector((0, T, 0)))]
    f = bm.faces.new(vs); f.material_index = mat
    f.normal_update()
    if f.normal.dot(hd) < 0: f.normal_flip()
    centre = P0.copy(); step = K.u(L) / steps; mids = []
    for k in range(steps):
        old = f
        r = bmesh.ops.extrude_face_region(bm, geom=[f])
        f = [g for g in r["geom"] if isinstance(g, bmesh.types.BMFace)][0]
        fv = list(f.verts)
        if k > 0: bmesh.ops.delete(bm, geom=[old], context='FACES_ONLY')   # old cap is now inside the spike
        rot = Matrix.Rotation(math.radians(curl / steps), 3, 'Y')
        bmesh.ops.rotate(bm, verts=fv, cent=centre, matrix=rot); hd = rot @ hd
        bmesh.ops.translate(bm, verts=fv, vec=hd * step * (1.1 - 0.25 * k / steps)); centre = centre + hd * step * (1.1 - 0.25 * k / steps)
        sc = taper if k < steps - 1 else 0.0
        bmesh.ops.scale(bm, verts=fv, vec=(sc, sc, sc) if sc else (0.001, 0.001, 0.001), space=Matrix.Translation(-centre))
        mids.append((centre.copy(), hd.copy()))
    bmesh.ops.pointmerge(bm, verts=list(f.verts), merge_co=centre)
    return mids

def spike_object(name, specs, m):
    """specs: list of dicts for extrude_spike; a 'prong' key adds a small side spike part-way along (the notch look)."""
    bm = bmesh.new()
    for sp in specs:
        pr = sp.pop("prong", None)
        mids = extrude_spike(bm, **sp)
        if pr:
            c, hd = mids[pr["at"]]
            # project back to drawing units for the start point
            x = c.x / K.S + K.ox; y = K.oy - c.z / K.S
            base_ang = math.degrees(math.atan2(-hd.z, hd.x))
            extrude_spike(bm, (x, y), base_ang + pr["turn"], pr["L"], pr["W"], pr["T"], pr.get("curl", 0), steps=5, taper=0.72)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(m)
    ob = bpy.data.objects.new(name, me); col.objects.link(ob); smooth(ob, 50); return ob

def hard_chamfer(ob, width, segs=1, angle=40):
    """Mjolnir-style bevel: real chamfer geometry + hardened (custom) normals + smooth shading, so the big
    faces stay flat-lit and only the chamfer strip catches the highlight."""
    md = ob.modifiers.new("Bevel", 'BEVEL'); md.width = width; md.segments = segs; md.limit_method = 'ANGLE'
    md.angle_limit = math.radians(angle); md.use_clamp_overlap = True; md.harden_normals = True
    ob.data.shade_smooth(); K.apply(ob, md); return ob

# ------------------------------------------------------------------ HEAD: hub plates + ridged thorn blades
C = (127, 200)
ARMS = [  # (angle deg in image space, length, base width, curl deg)
    (-112, 116, 96, -40), (-98, 104, 74, 30), (-148, 112, 94, -42), (174, 116, 90, 44),
    (140, 156, 86, 32), (104, 98, 90, 40), (6, 118, 82, 38), (-28, 88, 66, 22), (40, 104, 84, 32),
    (-130, 84, 44, -20), (-96, 80, 40, 18), (-165, 78, 40, -22), (157, 82, 40, 24), (122, 88, 40, 22), (-8, 74, 36, 22), (24, 76, 36, 20)]
HOLES = [((114, 154), 12), ((71, 205), 10), ((110, 262), 12), ((177, 177), 10), ((172, 218), 9)]
NECK_A, NECK_B = (150, 238), (266, 392)
neck_ang = math.degrees(math.atan2(NECK_B[1] - NECK_A[1], NECK_B[0] - NECK_A[0]))

hubc = K.prism("HubCore", [(C[0] + 52 * math.cos(2 * math.pi * k / 48), C[1] + 52 * math.sin(2 * math.pi * k / 48)) for k in range(48)], -0.045, 0.045, CRIM)
hubb = K.prism("Hub", [(C[0] + 48 * math.cos(2 * math.pi * k / 48), C[1] + 48 * math.sin(2 * math.pi * k / 48)) for k in range(48)], -0.064, 0.064, BLACK)
thorns = []
for i, (ang, L, W, curl) in enumerate(ARMS):
    st = (C[0] + 18 * math.cos(math.radians(ang)), C[1] + 18 * math.sin(math.radians(ang)))
    thorns.append(ridged_thorn(f"thorn{i}", st, ang, L - 14, W, curl, 0.082 if i < 9 else 0.066, bite=0.78, taper=1.15))
# neck: a ridged spine down to the shaft with ridged barbs
nl = math.dist(NECK_A, NECK_B); dx, dy = (NECK_B[0] - NECK_A[0]) / nl, (NECK_B[1] - NECK_A[1]) / nl
ln, rn = [], []
for k in range(9):
    s = k / 8; w = (44 + (15 - 44) * s) / 2; px, py = NECK_A[0] + dx * nl * s, NECK_A[1] + dy * nl * s
    ln.append((px - dy * w, py + dx * w)); rn.append((px + dy * w, py - dx * w))
thorns.append(ridged("neck", ln, rn, None, 0.072, 0.05, band=0.25))
neck_specs = []
for k, s in enumerate((0.24, 0.46, 0.67, 0.86)):
    bx, by = NECK_A[0] + dx * nl * s, NECK_A[1] + dy * nl * s; wl = (44 + (15 - 44) * s) / 2 - 3
    for side in (+1, -1):
        sx, sy = bx + side * dy * wl, by - side * dx * wl          # start on the neck's side edge
        sp = dict(start=(sx, sy), ang=neck_ang - side * 118, L=60 - 9 * k, W=26 - 3 * k, T=0.066 - 0.006 * k,
                  curl=side * 38, steps=7, taper=0.85)
        if k < 3: sp["prong"] = dict(at=2, turn=side * 42, L=16 - 3 * k, W=7, T=0.022, curl=side * 20)
        neck_specs.append(sp)
neck_spikes = spike_object("NeckSpikes", neck_specs, BLACK)
for ob in [hubc, hubb] + thorns:
    K.cut(ob, hole_cutters(0.2))
hard_chamfer(hubc, 0.006); hard_chamfer(hubb, 0.011, segs=2)
for ob in (hubc, hubb):
    ob.data.materials.clear(); ob.data.materials.append(CRIM if ob is hubc else BLACK)
thorns = K.join("HeadThorns", thorns)
smooth(thorns, 32)

# medallion: black ring, crimson lip, faceted glowing gem, white rune
ring = K.cyl("ring", K.wp(*C), 'Y', K.u(34), 0.19, 40, BLACK)
K.cut(ring, [K.cyl("ringhole", K.wp(*C), 'Y', K.u(23), 0.3, 40)]); hard_chamfer(ring, 0.014, segs=2, angle=30)
ring.data.materials.clear(); ring.data.materials.append(BLACK)
lip = K.cyl("lip", K.wp(*C), 'Y', K.u(25.5), 0.17, 40, CRIM)
K.cut(lip, [K.cyl("liphole", K.wp(*C), 'Y', K.u(21), 0.3, 40)]); K.chamfer(lip, 0.006, 30)
lip.data.materials.clear(); lip.data.materials.append(CRIM); lip.name = "MedallionLip"
# symbol lens: a shallow dome with the symbol in its textures (colour + emissive), mapped flat from the front
TEX = OUT + "\\textures"
bpy.ops.mesh.primitive_uv_sphere_add(segments=40, ring_count=20, radius=K.u(23.5), location=K.wp(*C))
lens = bpy.context.active_object; lens.name = "SymbolLens"; lens.scale = (1, 0.72, 1); bpy.ops.object.transform_apply(scale=True)
lens.data.shade_smooth()
# overwrite the sphere's own UVs with a flat front projection (a new layer would not be the one rendered)
uvl = lens.data.uv_layers[0] if lens.data.uv_layers else lens.data.uv_layers.new(name="UVMap"); cx, cz = K.wp(*C)[0], K.wp(*C)[2]; R = K.u(23.5)
for poly in lens.data.polygons:
    back = poly.center.y < 0
    for li in poly.loop_indices:
        v = lens.data.vertices[lens.data.loops[li].vertex_index].co
        u = (v.x - cx) / (2 * R); uvl.data[li].uv = ((0.5 - u) if back else (0.5 + u), 0.5 + (v.z - cz) / (2 * R))
SIG = bpy.data.materials.new("Symbol"); SIG.use_nodes = True; nt = SIG.node_tree; bsdf = nt.nodes["Principled BSDF"]
ic = nt.nodes.new("ShaderNodeTexImage"); ic.image = bpy.data.images.load(TEX + "\\sigil_color.png")
ie = nt.nodes.new("ShaderNodeTexImage"); ie.image = bpy.data.images.load(TEX + "\\sigil_emit.png")
nt.links.new(ic.outputs["Color"], bsdf.inputs["Base Color"]); nt.links.new(ie.outputs["Color"], bsdf.inputs["Emission Color"])
bsdf.inputs["Emission Strength"].default_value = 3.0; bsdf.inputs["Roughness"].default_value = 0.12
bsdf.inputs["Metallic"].default_value = 0.0; bsdf.inputs["Coat Weight"].default_value = 1.0   # glassy lens
lens.data.materials.append(SIG)

# ------------------------------------------------------------------ BLADE: katana-style section, subdivided
# section (spine -> edge): rounded spine, fuller groove (glowing floor), shinogi ridge, crimson flat,
# wavy hamon line, glowing edge band down to a thin edge. Distal taper in thickness and width.
SPINE = [(120, 150), (160, 100), (205, 66), (262, 37), (350, 18), (450, 13), (550, 25), (640, 55), (700, 86), (735, 118)]
EDGE = [(150, 205), (190, 168), (216, 143), (256, 110), (320, 76), (400, 55), (500, 50), (600, 62), (680, 90), (735, 118)]
N = 90
S_ = resample(catmull(SPINE), N); E_ = resample(catmull(EDGE), N)
def ht(t): return 0.040 * (1 - t) ** 0.8 + 0.006 * t
def bpt(i, f): return (S_[i][0] + (E_[i][0] - S_[i][0]) * f, S_[i][1] + (E_[i][1] - S_[i][1]) * f)
def hamon(t): return 0.70 + 0.045 * math.sin(2 * math.pi * t * 7.0) + 0.02 * math.sin(2 * math.pi * t * 17 + 1.3)
def section(t):
    fz = min(1.0, t / 0.86)            # the fuller fades out before the tip, like a bo-hi stopping short
    g = 0.62 + 0.38 * fz               # groove floor depth (1 = no groove)
    return [(0.0, 0.72), (0.035, 1.0), (0.10, 1.0), (0.13, g), (0.25, g), (0.28, 1.0), (0.40, 1.0),
            (0.55, 0.8), (hamon(t), 0.56), (0.88, 0.28), (1.0, 0.0)]
SEG = [0, 0, 0, 1, 0, 0, 1, 1, 2, 2]   # material per top segment: 0 black, 1 crimson flat, 2 glow
def seg_mat(j, m):
    half = m // 2
    if j < half - 1: return SEG[j]
    if j == half - 1: return 2                     # the edge face
    if j < m - 1: return SEG[m - 2 - j]
    return 0                                       # the spine face
bm = bmesh.new(); prev = None
for i in range(N - 1):
    t = i / (N - 1); h = ht(t); top = []
    for f, yf in section(t):
        X, Z = K.P(*bpt(i, f)); top.append((X, max(h * yf, 0.0025), Z))
    ring = [bm.verts.new(v) for v in top] + [bm.verts.new((x, -y, z)) for x, y, z in top[::-1]]
    if prev:
        m = len(ring)
        for j in range(m):
            f = bm.faces.new((prev[j], ring[j], ring[(j + 1) % m], prev[(j + 1) % m])); f.material_index = seg_mat(j, m)
    else:
        bm.faces.new(ring[::-1])
    prev = ring
tx, tz = K.P(*S_[-1]); tv = bm.verts.new((tx, 0, tz)); m = len(prev)
for j in range(m):
    f = bm.faces.new((prev[j], tv, prev[(j + 1) % m])); f.material_index = seg_mat(j, m)
blade = multi_link("Blade", bm, (BLADEB, BLOOD, GLOW))
smooth(blade, 60, subsurf=1)

# ------------------------------------------------------------------ SHAFT + POMMEL
SH0, SH1, TIP = (262, 386), (586, 860), (727, 1042)
shaft = rod("Shaft", SH0, SH1, 6.0, 20, SHAFTM); smooth(shaft, 40)
trim = []
d = Vector(((SH1[0] - SH0[0]), (SH1[1] - SH0[1]))).normalized()
for u in (6, 22, 400, 560, 572):
    c = (SH0[0] + d.x * u, SH0[1] + d.y * u)
    trim.append(rod("collar", (c[0] - d.x * 3, c[1] - d.y * 3), (c[0] + d.x * 3, c[1] + d.y * 3), 8.2, 20, CRIM))
for o in trim: K.chamfer(o, 0.004, 40)
trim = K.join("Trim", trim, CRIM)
pom = lathe("Pommel", SH1, TIP, [(0, 6.2), (0, 9), (9, 10), (15, 7), (34, 7), (44, 10.5), (54, 7), (82, 6.5), (94, 8.5), (106, 6.2),
                                  (150, 7), (178, 11.5), (198, 8), (232, 0)], 8, SHAFTM)
hard_chamfer(pom, 0.004, angle=25)
pang = math.degrees(math.atan2(TIP[1] - SH1[1], TIP[0] - SH1[0])); fins = []
pspecs = []
for u, L, W in ((12, 30, 14), (46, 40, 16), (176, 34, 15)):
    c = (SH1[0] + (TIP[0] - SH1[0]) * u / 232, SH1[1] + (TIP[1] - SH1[1]) * u / 232)
    for side in (+1, -1):
        pspecs.append(dict(start=(c[0] + side * math.sin(math.radians(pang)) * 6, c[1] - side * math.cos(math.radians(pang)) * 6),
                           ang=pang - side * 128, L=L, W=W, T=0.03, curl=side * 30, steps=7, taper=0.78))
# knuckle spikes on the shaft just below the neck
for u in (40, 62):
    c = (SH0[0] + d.x * u, SH0[1] + d.y * u)
    for side in (+1, -1):
        pspecs.append(dict(start=(c[0] + side * d.y * 5, c[1] - side * d.x * 5), ang=math.degrees(math.atan2(d.y, d.x)) - side * 120,
                           L=22, W=9, T=0.022, curl=side * 30, steps=6, taper=0.78))
fins = spike_object("HandleSpikes", pspecs, SHAFTM)

# ------------------------------------------------------------------ finish, renders, export
for ob in col.objects:
    if ob.type == 'MESH' and not any(p.use_smooth for p in ob.data.polygons):
        smooth(ob, 35)
# one Roblox MeshPart per material: split multi-material parts, then join everything by material
for ob in list(col.objects):
    if ob.type == 'MESH' and len(ob.data.materials) > 1:
        bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.mesh.separate(type='MATERIAL'); bpy.ops.object.mode_set(mode='OBJECT')
groups = {}
for ob in list(col.objects):
    if ob.type != 'MESH' or not ob.data.polygons: continue
    used = {p.material_index for p in ob.data.polygons}
    m = ob.data.materials[min(used)] if ob.data.materials else None
    groups.setdefault(m.name if m else "none", []).append(ob)
PART = {"HeadMetal": "HeadMetal", "ShaftMetal": "ShaftMetal", "BladeBlack": "BladeBlack", "Symbol": "SymbolLens", "Black": "ScytheBlack", "Crimson": "ScytheCrimson", "Glow": "ScytheGlow", "BladeCrimson": "BladeCrimson", "Rune": "Rune"}
for mn, obs in groups.items():
    K.join(PART.get(mn, mn), obs, bpy.data.materials[mn])
exec(open(OUT + "\\lava_bake.py", encoding="utf-8").read())
lava_bake(bpy.data.objects["HeadMetal"], "HeadMetal", res=1024, seed=3.0, scale=7.0, width=0.03, patch_lo=0.47, patch_hi=0.63)
lava_bake(bpy.data.objects["ShaftMetal"], "ShaftMetal", res=1024, seed=11.0, scale=9.0, width=0.028, patch_lo=0.52, patch_hi=0.66)
for ob in col.objects:
    if ob.type == 'MESH':
        tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        print(f"{ob.name:12s} {tris:6d} tris  {tuple(round(x, 2) for x in ob.dimensions)}" + ("  !! OVER 20k" if tris > 20000 else ""))

sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = 96; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'Standard'   # closer to how Roblox shows saturated colours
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
    sc.render.filepath = f"{OUT}\\v5_{name}.png"; bpy.ops.render.render(write_still=True)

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
    sym = Vector(K.wp(*C)); shot("symbol", sym + Vector((0.25, -1.9, 0.2)), sym, lens=50, res=(1000, 1000))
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
bpy.ops.wm.save_as_mainfile(filepath=f"{OUT}\\ScytheV5.blend")
bpy.ops.export_scene.gltf(filepath=f"{OUT}\\ScytheV5.glb", export_format='GLB', export_apply=True)
print("DONE")
