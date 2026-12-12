# Practice 101: 100a's plan, built for real on 99a's rim (20 segments, r 0.9..1.0, depth 0.2, 5-fold).
# UV layouts for the rim's 4 walls (inner, top, outer, bottom):
#   planar      top-down projection of the whole ring (the default "project from view")
#   strip_mid   unrolled: v walks around the wall profile (0.6 m), u = arc length at the MID radius, 5 wedges overlapped
#   strip_exact unrolled: u = arc length at each vertex's OWN radius (inner edge shorter than outer), 5 wedges overlapped
# Measured per face: texel density sqrt(uv area / 3D area). Reported: worst/best density ratio (1 = even), dead faces
# (zero UV area), UV islands, and the density once the layout is fitted into a 0..1 square (best of k stacked rows).
import bpy, bmesh, math

BUDGET = {"Rim_strip": 160}
S, N, RI, RO, D = 20, 5, 0.9, 1.0, 0.2
WEDGE = 2 * math.pi / N

def build():
    bm = bmesh.new()
    ang = [2 * math.pi * i / S for i in range(S)]
    ib = [bm.verts.new((RI * math.cos(a), RI * math.sin(a), -D / 2)) for a in ang]
    it = [bm.verts.new((RI * math.cos(a), RI * math.sin(a), D / 2)) for a in ang]
    ob = [bm.verts.new((RO * math.cos(a), RO * math.sin(a), -D / 2)) for a in ang]
    ot = [bm.verts.new((RO * math.cos(a), RO * math.sin(a), D / 2)) for a in ang]
    kinds = {}
    for i in range(S):
        j = (i + 1) % S
        kinds[bm.faces.new((ib[i], ib[j], it[j], it[i]))] = "inner"
        kinds[bm.faces.new((it[i], it[j], ot[j], ot[i]))] = "top"
        kinds[bm.faces.new((ot[i], ot[j], ob[j], ob[i]))] = "outer"
        kinds[bm.faces.new((ob[i], ob[j], ib[j], ib[i]))] = "bottom"
    return bm, kinds

def profile_v(kind, co):
    r = math.hypot(co.x, co.y); z = co.z
    if kind == "inner":  return (z + D / 2)
    if kind == "top":    return D + (r - RI)
    if kind == "outer":  return D + (RO - RI) + (D / 2 - z)
    return 2 * D + (RO - RI) + (RO - r)

def layout(mode):
    bm, kinds = build()
    uv = bm.loops.layers.uv.new("UV")
    for f in bm.faces:
        c = f.calc_center_median()
        w0 = math.floor((math.atan2(c.y, c.x) % (2 * math.pi)) / WEDGE) * WEDGE
        for l in f.loops:
            co = l.vert.co
            if mode == "planar":
                l[uv].uv = (co.x, co.y)
                continue
            th = (math.atan2(co.y, co.x) - w0) % (2 * math.pi)
            if th > WEDGE + 1e-6:
                th -= 2 * math.pi
            r = math.hypot(co.x, co.y)
            u = th * ((RI + RO) / 2 if mode == "strip_mid" else r)
            l[uv].uv = (u, profile_v(kinds[f], co))
    return bm, uv

def poly_area(pts):
    return abs(sum(pts[k][0] * pts[k - 1][1] - pts[k - 1][0] * pts[k][1] for k in range(len(pts)))) / 2

for mode in ("planar", "strip_mid", "strip_exact"):
    bm, uv = layout(mode)
    dens, dead = [], 0
    us, vs = [], []
    for f in bm.faces:
        a3 = f.calc_area()
        pts = [tuple(l[uv].uv) for l in f.loops]
        a2 = poly_area(pts)
        us += [p[0] for p in pts]; vs += [p[1] for p in pts]
        if a2 < 1e-9:
            dead += 1
        else:
            dens.append(math.sqrt(a2 / a3))
    w, h = max(us) - min(us), max(vs) - min(vs)
    fit = max(1 / max(w / k, h * k) for k in range(1, 8))
    mean = sum(dens) / len(dens)
    print("RIMUV %-11s dead faces %2d/%d | density worst/best %.2f | layout %.2f x %.2f m | fitted density %.2f /m"
          % (mode, dead, len(bm.faces), min(dens) / max(dens), w, h, fit))
    if mode != "strip_exact":
        bm.free()

# export copy: one row, scaled uniformly into 0..1 (no stacking cut)
sc = 1 / max(w, h)
for f in bm.faces:
    for l in f.loops:
        l[uv].uv = ((l[uv].uv[0] - min(us)) * sc, (l[uv].uv[1] - min(vs)) * sc)
me = bpy.data.meshes.new("Rim_strip"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Rim_strip", me)
bpy.context.scene.collection.objects.link(o)
