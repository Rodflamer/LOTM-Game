# X-Gloves v3 CONCEPT (2026-11-21): "3x the quality" of v2, same hand layout + finger joints (the Roblox finger rig
# still fits), plus the SKY RING on the middle finger and how it changes when awakened.
# Detail added over v2 (each a new layer, kept tidy - plate + trim + fasteners, nothing random):
#   fingers   12-sided plates, an overlapping SCALE LAME on every segment, riveted knuckle caps, claw tips (awakened)
#   back      3 tiers: v2 plates + a 12-sided collar round the dial + engraved panel lines + 6 hex bolts
#   dial      48 ticks + a serrated outer bezel (24 teeth) + an inner glass ring
#   sky ring  base = sleek silver band, blue gem in a raised setting; awakened = gold band, flame gem, flame-wing crest
#   palm      thruster with 16 vanes, a serrated rim and two inner rings
#   cuff      riveted lames, twin hydraulic pistons, 3-slot vents, a pressure gauge, fuel lines to the wrist band,
#             bolted segmented wrist band; awakened adds a gold-edged double flame fin and gold trims
# Our own design (no lettering / crest copied). Concept only: PREVIEW render, no bake/export yet.
#   blender -b --factory-startup -P render_v3.py
import bpy, bmesh, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else globals().get("HERE")
_v2 = open(os.path.join(HERE, "make_gauntlets_v2.py"), encoding="utf-8").read()
exec(_v2.split("base_glove, base_core = build_base_v2()")[0])          # v1 + v2 helpers, materials and builders

# ------------------------------------------------------------------ v3 materials
def mat_gold(nt):
    N, L, n = nodes(nt); b = N["Principled BSDF"]; tc = n("ShaderNodeTexCoord")
    edge = pointiness(n, L, 0.55, 0.65); crease = pointiness(n, L, 0.42, 0.5)
    c = mix_rgb(n, L, crease, (0.35, 0.2, 0.05, 1), (0.85, 0.55, 0.16, 1))
    c = mix_rgb(n, L, edge, c, (1.0, 0.86, 0.5, 1))
    L.new(c, b.inputs["Base Color"])
    nz = n("ShaderNodeTexNoise", Scale=14.0, Detail=6.0); L.new(tc.outputs["Object"], nz.inputs["Vector"])
    r = n("ShaderNodeMapRange", **{"To Min": 0.16, "To Max": 0.32}); L.new(nz.outputs["Fac"], r.inputs["Value"]); L.new(r.outputs["Result"], b.inputs["Roughness"])
    b.inputs["Metallic"].default_value = 1.0
def mat_silver(nt):
    N, L, n = nodes(nt); b = N["Principled BSDF"]
    edge = pointiness(n, L, 0.55, 0.65)
    L.new(mix_rgb(n, L, edge, (0.62, 0.64, 0.68, 1), (0.92, 0.93, 0.96, 1)), b.inputs["Base Color"])
    b.inputs["Metallic"].default_value = 1.0; b.inputs["Roughness"].default_value = 0.18
def mat_gem(color, strength):
    def build(nt):
        N, L, n = nodes(nt); b = N["Principled BSDF"]
        b.inputs["Base Color"].default_value = color + (1,)
        b.inputs["Roughness"].default_value = 0.05
        b.inputs["Emission Color"].default_value = color + (1,); b.inputs["Emission Strength"].default_value = strength
        if "Transmission Weight" in b.inputs: b.inputs["Transmission Weight"].default_value = 0.35
        if "Coat Weight" in b.inputs: b.inputs["Coat Weight"].default_value = 1.0
    return build
for name, build, met in (("Gold", mat_gold, 1.0), ("Silver", mat_silver, 1.0),
                         ("GemBlue", mat_gem((0.25, 0.65, 1.0), 6.0), 0.0), ("GemFlame", mat_gem((1.0, 0.45, 0.08), 9.0), 0.0)):
    m = bpy.data.materials.new(name); m.use_nodes = True; build(m.node_tree); MATS[name] = m; METAL[name] = met

# ------------------------------------------------------------------ v3 detail helpers
def hexbolt(P, c, nrm, r, h, mat="Gunmetal"):
    u, v = frame_for(nrm, Y if abs(nrm.dot(Y)) < 0.9 else X)
    P.loft([(c, u, v, r, r, 2.0), (c + nrm * h, u, v, r, r, 2.0), (c + nrm * h * 1.4, u, v, r * 0.82, r * 0.82, 2.0)], mat, n=6, phase=math.pi / 6)
def rivet(P, c, nrm, r, mat="Steel"):
    u, v = frame_for(nrm, Y if abs(nrm.dot(Y)) < 0.9 else X)
    P.sphere(c, r, mat, squash=(1, 1, 0.55), axes=(u, v, nrm), seg=10, ring=6)

def facet_segment_v3(P, seg, mat, last=False, plate=1.0, hint=X, spine_mat=None, lame_mat=None, claw=False):
    """v2 segment rebuilt at 12 sides + a raised scale lame overlapping the next joint + side rivets."""
    a, b, hw, ht, d = seg
    u, v = frame_for(d, hint)
    L = (b - a).length
    hw, ht = hw * plate, ht * plate
    e = 2.0; n = 12; ph = math.pi / 12
    secs = [(a - d * 0.02, u, v, ht * 0.86, hw * 0.86, e), (a - d * 0.02, u, v, ht * 1.16, hw * 1.16, e),
            (a + d * L * 0.06, u, v, ht * 1.16, hw * 1.16, e), (a + d * L * 0.09, u, v, ht * 1.06, hw * 1.06, e),
            (a + d * L * 0.12, u, v, ht * 1.0, hw * 1.0, e), (a + d * L * 0.4, u, v, ht * 1.02, hw * 1.02, e),
            (a + d * L * 0.66, u, v, ht * 0.97, hw * 0.97, e)]
    if last:
        tips = ((0.8, 0.93), (0.9, 0.76), (0.97, 0.5), (1.03, 0.22), (1.07, 0.05)) if not claw else ((0.8, 0.95), (0.9, 0.8), (1.0, 0.5), (1.12, 0.22), (1.2, 0.04))
        for t, k in tips:
            secs.append((a + d * L * t - u * ht * 0.18 * (t - 0.8) * 4, u, v, ht * k, hw * k, e))
    else:
        secs.append((b + d * 0.01, u, v, ht * 0.95, hw * 0.95, e))
    P.loft(secs, mat, n=n, phase=ph)
    # scale lame: a curved shell plate on the back of the segment, slightly proud, overlapping toward the tip
    lm = lame_mat or spine_mat or "Gunmetal"
    lsec = []
    for t, k in ((0.14, 0.82), (0.3, 0.92), (0.55, 0.9), (0.78 if not last else 0.7, 0.72)):
        c = a + d * L * t - u * ht * 0.55
        lsec.append((c, u, v, ht * 0.55 * k, hw * 1.08 * k, 2.4))
    P.loft(lsec, lm, n=14, cap0=True, cap1=True)
    # narrow raised spine down the lame + side rivets at the base
    sp = spine_mat or "Gunmetal"
    c = a + d * L * 0.18 - u * ht * 1.08
    half_l = L * (0.3 if last else 0.34)
    pts = [(-hw * 0.16, 0.0), (hw * 0.16, 0.0), (hw * 0.12, half_l * 2), (0.0, half_l * 2.2), (-hw * 0.12, half_l * 2)]
    P.prism(pts, c, v, d, -u, ht * 0.12, sp, chamfer=0.003)
    for sd in (-1, 1):
        rivet(P, a + d * L * 0.2 + v * hw * 1.02 * sd, v * sd, 0.014)

def knuckle_caps(G, segs_by_finger, mat="Gunmetal", rivet_mat="Steel"):
    """v2 knuckle guards + a domed cap on each knuckle with 3 rivets."""
    knuckle_guards(G, segs_by_finger, mat)
    for f, segs in segs_by_finger:
        a = segs[0][0]; hw = f[3]
        c = a + Vector((-0.2, 0, 0.02))
        G.sphere(c, hw * 0.9, mat, squash=(0.5, 1.0, 0.75), seg=14, ring=8)
        for k in (-1, 0, 1):
            rivet(G, c + Vector((-hw * 0.42, k * hw * 0.55, 0.0)), -X, 0.013, rivet_mat)

def back_plating_v3(G, plate_mat, trim="Gunmetal", accent="Steel", x0=-0.212, scale=1.0):
    back_plating(G, plate_mat, trim, x0, scale)
    s = scale
    # tier 2: a 12-sided collar round the dial (plate in a trim frame)
    w, u, v = -X, Y, Z
    centre = Vector((x0 - 0.034, 0.03, -0.28))
    for r, depth, m in ((0.33, 0.016, trim), (0.3, 0.026, plate_mat)):
        pts = [(math.cos(i * math.pi / 6 + math.pi / 12) * r * s, math.sin(i * math.pi / 6 + math.pi / 12) * r) for i in range(12)]
        G.prism(pts, centre, u, v, w, depth, m, chamfer=0.006)
    # tier 3: engraved panel lines on the wrist plate + knuckle plate (thin gunmetal strips)
    for (y0, z0, y1, z1) in ((-0.22, 0.02, 0.22, 0.02), (-0.3, -0.53, 0.3, -0.53)):
        p0, p1 = Vector((x0 - 0.036, y0 * s, z0)), Vector((x0 - 0.036, y1 * s, z1))
        d = (p1 - p0); Lh = d.length / 2; d = d.normalized()
        G.box((p0 + p1) / 2, (d, d.cross(-X).normalized(), -X), (Lh, 0.006, 0.004), trim)
    # 6 hex bolts on the plate corners
    for y, z in ((-0.3, 0.05), (0.3, 0.05), (-0.38, -0.56), (0.38, -0.56), (-0.4, -0.16), (0.4, -0.16)):
        hexbolt(G, Vector((x0 - 0.035, y * s, z)), -X, 0.022, 0.012, accent)

def dial_v3(G, centre, r_out, r_in, ring_mat, star_mat, stud_mat, C, core_mat, bezel_mat, depth=0.06):
    dial(G, centre, r_out, r_in, ring_mat, star_mat, stud_mat, C, core_mat, depth=depth, studs=4, ticks=48)
    w, u, v = -X, Y, Z
    # serrated outer bezel: 24 teeth
    for i in range(24):
        a = i * 2 * math.pi / 24
        rad = u * math.cos(a) + v * math.sin(a); tan = -u * math.sin(a) + v * math.cos(a)
        G.box(centre + w * depth * 0.55 + rad * r_out * 1.06, (rad, tan, w), (0.016, 0.012, depth * 0.45), bezel_mat, chamfer=0.003)
    # inner glass ring (thin raised ring just inside the lens edge)
    G.loft([(centre + w * depth * 1.0, u, v, r_in * 1.02, r_in * 1.02, 2.0), (centre + w * depth * 1.12, u, v, r_in * 1.0, r_in * 1.0, 2.0),
            (centre + w * depth * 1.12, u, v, r_in * 0.93, r_in * 0.93, 2.0), (centre + w * depth * 1.0, u, v, r_in * 0.92, r_in * 0.92, 2.0)], bezel_mat, n=48, cap0=False, cap1=False)

def sky_ring(G, segs_by_finger, awakened):
    """The SKY RING on the middle finger's first segment. Base: sleek silver band + blue gem. Awakened: gold band,
    flame gem, a flame-wing crest either side of the gem."""
    f, segs = segs_by_finger[1]                    # middle finger
    a, b, hw, ht, d = segs[0]
    u, v = frame_for(d, X)
    Lseg = (b - a).length
    c = a + d * Lseg * 0.5
    band = "Gold" if awakened else "Silver"
    gem = "GemFlame" if awakened else "GemBlue"
    R = 1.32
    G.loft([(c - d * 0.045, u, v, ht * R, hw * R, 2.0), (c - d * 0.05, u, v, ht * (R + 0.08), hw * (R + 0.08), 2.0),
            (c + d * 0.05, u, v, ht * (R + 0.08), hw * (R + 0.08), 2.0), (c + d * 0.045, u, v, ht * R, hw * R, 2.0)], band, n=36, cap0=False, cap1=False)
    # raised setting on the back of the finger (-u) holding the gem
    top = c - u * ht * (R + 0.08)
    G.loft([(top, d, v, 0.06, 0.05, 2.0), (top - u * 0.035, d, v, 0.065, 0.055, 2.0), (top - u * 0.05, d, v, 0.055, 0.047, 2.0)], band, n=8, phase=math.pi / 8, cap0=True, cap1=False)
    for k in range(4):                              # four prongs
        ang = k * math.pi / 2 + math.pi / 4
        p = top - u * 0.05 + (d * math.cos(ang) * 0.05 + v * math.sin(ang) * 0.042)
        G.sphere(p, 0.012, band, seg=8, ring=5)
    # faceted gem (octagonal brilliant: crown + table)
    gc = top - u * 0.05
    G.loft([(gc, d, v, 0.046, 0.039, 2.0), (gc - u * 0.02, d, v, 0.04, 0.034, 2.0), (gc - u * 0.034, d, v, 0.024, 0.02, 2.0)], gem, n=8, phase=math.pi / 8)
    if awakened:                                    # flame-wing crest either side of the gem
        for sd in (-1, 1):
            pts = [(0.0, 0.0), (0.05, 0.02), (0.11, 0.07), (0.075, 0.035), (0.13, 0.025), (0.06, -0.01)]
            pts = [(x * sd, y) for x, y in pts]
            G.prism(pts, top - u * 0.03 + v * 0.045 * sd, v, -d, -u, 0.014, "Gold", chamfer=0.003)

def palm_thruster_v3(G, C, core_mat, rim_mat, centre=Vector((0.215, 0.02, -0.3)), r=0.15):
    palm_thruster(G, C, core_mat, centre, r)
    w, u, v = X, Y, Z
    for i in range(16):                            # 8 more vanes between v2's 8
        a = i * math.pi / 8 + math.pi / 16
        rad = u * math.cos(a) + v * math.sin(a); tan = -u * math.sin(a) + v * math.cos(a)
        G.box(centre + w * 0.02 + rad * r * 0.5, (rad, tan, w), (r * 0.22, 0.004, 0.016), "Gunmetal")
    for i in range(20):                            # serrated rim
        a = i * 2 * math.pi / 20
        rad = u * math.cos(a) + v * math.sin(a); tan = -u * math.sin(a) + v * math.cos(a)
        G.box(centre + w * 0.04 + rad * r * 1.18, (rad, tan, w), (0.014, 0.012, 0.012), rim_mat, chamfer=0.003)
    for rr in (0.62, 0.38):                        # two inner rings
        G.loft([(centre + w * 0.03, u, v, r * rr * 1.06, r * rr * 1.06, 2.0), (centre + w * 0.03, u, v, r * rr, r * rr, 2.0)], rim_mat, n=32, cap0=False, cap1=False)

def piston(P, p0, p1, r, body="Gunmetal", rod="Steel"):
    d = (p1 - p0); Ld = d.length; d = d.normalized(); u, v = frame_for(d, X)
    m = p0 + d * Ld * 0.55
    P.loft([(p0, u, v, r * 1.3, r * 1.3, 2.0), (p0 + d * 0.03, u, v, r * 1.3, r * 1.3, 2.0), (p0 + d * 0.035, u, v, r, r, 2.0), (m, u, v, r, r, 2.0),
            (m + d * 0.01, u, v, r * 1.12, r * 1.12, 2.0), (m + d * 0.03, u, v, r * 1.12, r * 1.12, 2.0)], body, n=16)
    P.loft([(m, u, v, r * 0.55, r * 0.55, 2.0), (p1 - d * 0.03, u, v, r * 0.55, r * 0.55, 2.0)], rod, n=12)
    P.loft([(p1 - d * 0.03, u, v, r * 1.2, r * 1.2, 2.0), (p1, u, v, r * 1.2, r * 1.2, 2.0)], body, n=16)

def gauge(P, C, p, nrm, t, r, core_mat):
    up = Z
    P.loft([(p, t, up, r * 1.15, r * 1.15, 2.0), (p + nrm * 0.03, t, up, r * 1.15, r * 1.15, 2.0), (p + nrm * 0.035, t, up, r, r, 2.0)], "Steel", n=24, cap1=False)
    C.loft([(p + nrm * 0.02, t, up, r * 0.92, r * 0.92, 2.0), (p + nrm * 0.026, t, up, r * 0.9, r * 0.9, 2.0)], core_mat, n=24)
    P.box(p + nrm * 0.034 + (t * 0.3 + up * 0.6).normalized() * r * 0.4, ((t * 0.3 + up * 0.6).normalized(), (t * 0.6 - up * 0.3).normalized(), nrm), (r * 0.42, 0.004, 0.003), "Gunmetal")
    for i in range(10):
        a = math.pi * 0.25 + i * math.pi * 1.5 / 9
        rad = t * math.cos(a) + up * math.sin(a)
        P.box(p + nrm * 0.033 + rad * r * 0.8, (rad, -t * math.sin(a) + up * math.cos(a), nrm), (r * 0.1, 0.003, 0.002), "Gunmetal")

def fuel_line(P, a, b, bulge, r=0.018, mat="Gunmetal"):
    pts = []
    for i in range(9):
        t = i / 8; p = a.lerp(b, t) + bulge * math.sin(t * math.pi)
        pts.append(p)
    for p0, p1 in zip(pts, pts[1:]):
        d = (p1 - p0).normalized(); u, v = frame_for(d, X)
        P.loft([(p0, u, v, r, r, 2.0), (p1, u, v, r, r, 2.0)], mat, n=10)
    for p in (pts[0], pts[-1]):
        P.sphere(p, r * 1.6, "Steel", seg=10, ring=6)

def cuff_details(P, C, plate_mat, core_mat, half, z_top, n_rivet_rows, awakened):
    # twin hydraulic pistons on the two side faces
    for k in (2, 3):
        p0, nrm, t = on_face(half + 0.07, k, 0.0, 0.12)
        p1, _, _ = on_face(half + 0.07, k, 0.0, z_top - 0.12)
        piston(P, p0, p1, 0.035)
        for z in (0.12, z_top - 0.12):
            pp, nn, tt = on_face(half + 0.055, k, 0.0, z)
            P.box(pp, (tt, Z, nn), (0.06, 0.04, 0.012), "Gunmetal", chamfer=0.006)
    # rivet rows on the back face lames
    for z in n_rivet_rows:
        for tt in (-0.4, -0.24, -0.08, 0.08, 0.24, 0.4):
            p, nrm, t = on_face(half + 0.055, 0, tt, z)
            rivet(P, p, nrm, 0.016)
    # a pressure gauge on the palm-side face
    p, nrm, t = on_face(half + 0.05, 1, -0.28, z_top * 0.38)
    gauge(P, C, p, nrm, t, 0.07, core_mat)
    # fuel lines: from the vents down to the wrist band, round the palm-side face
    for sd in (-1, 1):
        a, _, _ = on_face(half + 0.07, 1, 0.3 * sd, z_top * 0.55)
        b, nrm, _ = on_face(half + 0.07, 1, 0.42 * sd, 0.02)
        fuel_line(P, a, b, nrm * 0.05)

def wrist_band_v3(P, half, e, band_mat, bolt_mat):
    cuff_ring(P, 0.02, 0.15, half + 0.075, 0.05, band_mat, e=e, lip=0.012, flare=0.0)   # sits above the dial (v3 fix)
    for k in range(4):
        for tt in (-0.42, -0.21, 0.0, 0.21, 0.42):
            p, nrm, t = on_face(half + 0.087, k, tt, 0.085)
            hexbolt(P, p, nrm, 0.018, 0.01, bolt_mat)
        for tt in (-0.315, 0.105):                   # segment seams
            p, nrm, t = on_face(half + 0.088, k, tt, 0.085)
            P.box(p, (t, Z, nrm), (0.004, 0.065, 0.006), "Gunmetal")

# ------------------------------------------------------------------ v3 builders
def build_base_v3():
    G = Part("Base_Glove", ["Fabric", "WhiteV2", "Steel", "Gunmetal", "Silver", "GemBlue"]); C = Part("Base_Core", ["CoreBlue"])
    glove_body(G, "Fabric")
    segs_all = []
    for fi, f in enumerate(FINGERS):
        segs = finger_segments(f); segs_all.append((f, segs))
        for i, s in enumerate(segs):
            joint(G, 1 + fi * 3 + i, 0 if i == 0 else fi * 3 + i, s)
            facet_segment_v3(G, s, "WhiteV2", last=(i == 2), lame_mat="WhiteV2", spine_mat="Gunmetal")
            if i > 0:
                u, v = frame_for(s[4], X)
                for sd in (-1, 1): pin(G, s[0] + v * s[2] * 1.14 * sd, v, 0.022, 0.03)
        G.seg = 0
        G.sphere(segs[0][0], f[3] * 1.05, "Fabric", squash=(1.0, 1.0, 0.9), seg=16, ring=10)
    G.seg = 4; sky_ring(G, segs_all, False); G.seg = 0                 # rides the middle finger's first segment
    ts = thumb_segments()
    for i, s in enumerate(ts[1:]):
        joint(G, 13 + i, 0 if i == 0 else 13, s, hint=Vector((0.3, -1, 0)))
        facet_segment_v3(G, s, "WhiteV2", last=(i == 1), hint=Vector((0.3, -1, 0)), lame_mat="WhiteV2")
    G.seg = 0
    knuckle_caps(G, segs_all)
    back_plating_v3(G, "WhiteV2")
    dial_v3(G, Vector((-0.235, 0.03, -0.28)), 0.25, 0.17, "Gunmetal", "Steel", "Steel", C, "CoreBlue", "Steel", depth=0.055)
    palm_thruster_v3(G, C, "CoreBlue", "Steel")
    return G.finish(), C.finish()

def build_base_cuff_v3():
    P = Part("Base_Cuff", ["WhiteV2", "Steel", "Fabric", "Gunmetal"]); C = Part("Base_CuffCore", ["CoreBlue"])
    half, e = 0.6, 8.0
    cuff_lames(P, "WhiteV2", half, e, [(0.28, 0.46, 0.0), (0.14, 0.32, 0.015), (0.02, 0.18, 0.03)])
    exhaust_vents(P, C, "CoreBlue", half, 0.26, k=0)
    P.loft([(Vector((0, 0, -0.04)), X, Y, half - 0.04, half - 0.04, e), (Vector((0, 0, 0.46)), X, Y, half - 0.05, half - 0.05, e)], "Fabric", n=48, cap0=False, cap1=False)
    wrist_band_v3(P, half, e, "Steel", "Gunmetal")
    cuff_details(P, C, "WhiteV2", "CoreBlue", half, 0.46, (0.33, 0.19), False)
    wrist_skirt(P, half, e, "Fabric", z0=0.0)
    return P.finish(), C.finish()

def build_awakened_v3():
    G = Part("Awk_Glove", ["RedV2", "Steel", "Fabric", "Gunmetal", "Gold", "GemFlame"]); C = Part("Awk_Core", ["CoreFlame"])
    glove_body(G, "Fabric")
    segs_all = []
    for fi, f in enumerate(FINGERS):
        segs = finger_segments(f); segs_all.append((f, segs))
        for i, s in enumerate(segs):
            joint(G, 1 + fi * 3 + i, 0 if i == 0 else fi * 3 + i, s)
            if i == 2: facet_segment_v3(G, s, "Steel", last=True, plate=1.05, spine_mat="Gold", lame_mat="RedV2", claw=True)
            else: facet_segment_v3(G, s, "RedV2", plate=1.08, spine_mat="Gold", lame_mat="RedV2")
            if i > 0:
                u, v = frame_for(s[4], X)
                for sd in (-1, 1): pin(G, s[0] + v * s[2] * 1.2 * sd, v, 0.024, 0.032, "Gold")
        G.seg = 0
    G.seg = 4; sky_ring(G, segs_all, True); G.seg = 0
    ts = thumb_segments()
    joint(G, 13, 0, ts[1], hint=Vector((0.3, -1, 0))); facet_segment_v3(G, ts[1], "RedV2", plate=1.08, hint=Vector((0.3, -1, 0)), spine_mat="Gold", lame_mat="RedV2")
    joint(G, 14, 13, ts[2], hint=Vector((0.3, -1, 0))); facet_segment_v3(G, ts[2], "Steel", last=True, plate=1.05, hint=Vector((0.3, -1, 0)), spine_mat="Gold", lame_mat="RedV2", claw=True)
    G.seg = 0
    knuckle_caps(G, segs_all, "Steel", "Gold")
    back_plating_v3(G, "RedV2", trim="Gunmetal", accent="Gold", x0=-0.214, scale=1.04)
    plate_with_trim(G, [(-0.33, -0.1), (0.33, -0.1), (0.36, -0.5), (0.0, -0.56), (-0.36, -0.5)], Vector((0.208, 0, 0)), Y, Z, X, 0.02, "RedV2", grow=1.05)
    dial_v3(G, Vector((-0.25, 0.03, -0.27)), 0.27, 0.18, "Steel", "Gold", "Gold", C, "CoreFlame", "Gold", depth=0.065)
    palm_thruster_v3(G, C, "CoreFlame", "Gold", centre=Vector((0.23, 0.02, -0.3)), r=0.16)
    return G.finish(), C.finish()

def build_awakened_cuff_v3():
    P = Part("Awk_Cuff", ["RedV2", "Steel", "Fabric", "Gunmetal", "Gold"]); C = Part("Awk_CuffCore", ["CoreFlame"])
    half, e = 0.6, 8.0
    cuff_lames(P, "RedV2", half + 0.02, e, [(0.9, 1.1, 0.0), (0.7, 0.92, 0.012), (0.5, 0.72, 0.024), (0.3, 0.52, 0.036), (0.12, 0.32, 0.048)])
    for z in (0.12, 0.3, 0.5, 0.7, 0.9):                                                  # gold edge on every lame
        cuff_ring(P, z - 0.004, z + 0.016, half + 0.02 + 0.06, 0.02, "Gold", e=e, lip=0.0, flare=0.0)
    for k in range(4):
        for tt in (-0.36, -0.12, 0.12, 0.36):
            p, nrm, t = on_face(half + 0.06, k, tt, 0.07)
            P.sphere(p, 0.022, "Gunmetal", squash=(1, 1, 0.55), axes=(t, Z, nrm), seg=10, ring=6)
    # double flame fin on the outside of the bracer (gold-edged)
    for sc_, off, z0 in ((1.0, 0.0, 0.0), (0.7, 0.13, 0.12)):
        fin = [(-0.07 * sc_ + off, 0.3 + z0), (0.09 * sc_ + off, 0.32 + z0), (0.03 * sc_ + off, 0.6 * sc_ + z0), (0.17 * sc_ + off, 0.98 * sc_ + z0),
               (-0.03 * sc_ + off, 0.84 * sc_ + z0), (-0.1 * sc_ + off, 0.55 * sc_ + z0)]
        p0, nrm, t = on_face(half + 0.075, 0, 0.0, 0.0)
        plate_with_trim(P, fin, p0, t, Z, nrm, 0.04, "RedV2", trim="Gold", grow=1.1, chamfer=0.012)
    exhaust_vents(P, C, "CoreFlame", half + 0.02, 0.62, k=1, spread=0.22)
    exhaust_vents(P, C, "CoreFlame", half + 0.02, 0.86, k=1, spread=0.22)
    for k in (2, 3):
        p, nrm, t = on_face(half + 0.06, k, 0.0, 0.08)
        P.sphere(p, 0.13, "Steel", squash=(1, 1, 0.55), axes=(t, Z, nrm), seg=24, ring=12)
        C.loft([(p + nrm * 0.066, t, Z, 0.05, 0.05, 2), (p + nrm * 0.078, t, Z, 0.038, 0.038, 2)], "CoreFlame", n=24)
    P.loft([(Vector((0, 0, -0.04)), X, Y, half - 0.04, half - 0.04, e), (Vector((0, 0, 1.1)), X, Y, half - 0.05, half - 0.05, e)], "Fabric", n=48, cap0=False, cap1=False)
    wrist_band_v3(P, half + 0.02, e, "Steel", "Gold")
    cuff_details(P, C, "RedV2", "CoreFlame", half + 0.02, 1.1, (0.4, 0.6, 0.8), True)
    wrist_skirt(P, half + 0.06, e, "Steel", z0=0.0)
    return P.finish(), C.finish()

base_glove, base_core = build_base_v3()
base_cuff, base_cuffcore = build_base_cuff_v3()
awk_glove, awk_core = build_awakened_v3()
enlarge(base_glove, base_core, awk_glove, awk_core)
awk_cuff, awk_cuffcore = build_awakened_cuff_v3()
TRIS = {}
for o in (base_glove, base_core, base_cuff, base_cuffcore, awk_glove, awk_core, awk_cuff, awk_cuffcore):
    TRIS[o.name] = sum(len(p.vertices) - 2 for p in o.data.polygons)
print("V3 TRIS", TRIS)

# ================================================================== bake + split + mirror + export (v3 -> Roblox), same path as v2
exec(_v1.split("# ================================================================== bake + mirror + export (skipped by preview.py)")[1].split('if not globals().get("PREVIEW"):')[0])   # v1's bake_object / mirrored / marker / export
if not globals().get("PREVIEW"):
    import json
    bake_object(base_glove, "XG3_BaseGlove"); bake_object(base_cuff, "XG3_BaseCuff")
    bake_object(awk_glove, "XG3_AwkGlove"); bake_object(awk_cuff, "XG3_AwkCuff")
    S = Vector((1.06, 1.08, 1.18))
    def scaled(j):
        p = Vector(j["pivot"]) * S; d = (Vector(j["d"]) * S).normalized(); u = Vector(j["u"]) * S
        u = (u - d * u.dot(d)).normalized()
        return {"name": j["name"], "parent": j["parent"], "pivot": list(p), "d": list(d), "u": list(u)}
    def mirror_j(j):
        f = lambda v: [-v[0], v[1], v[2]]
        return {"name": j["name"], "parent": j["parent"], "pivot": f(j["pivot"]), "d": f(j["d"]), "u": f(j["u"])}
    def split(ob, base):
        out = {}
        ids = sorted(set(v.value for v in ob.data.attributes["seg"].data))
        for sid in ids:
            c = ob.copy(); c.data = ob.data.copy(); bpy.context.scene.collection.objects.link(c)
            nm = base + "__" + SEG_NAMES[sid]; c.name = nm; c.data.name = nm
            bm = bmesh.new(); bm.from_mesh(c.data); lay = bm.faces.layers.int.get("seg")
            bmesh.ops.delete(bm, geom=[f for f in bm.faces if f[lay] != sid], context='FACES')
            bm.to_mesh(c.data); bm.free(); out[SEG_NAMES[sid]] = c
        bpy.data.objects.remove(ob)
        return out
    def named(o, nm):
        o.name = nm; o.data.name = nm; return o
    rig, pieces = {}, []
    for glove, core, cuff, extra, pre in ((base_glove, base_core, base_cuff, base_cuffcore, "Base"), (awk_glove, awk_core, awk_cuff, awk_cuffcore, "Awk")):
        js = [scaled(j) for j in JOINTS[glove.name]]
        parts = split(glove, pre + "Glove_L")
        L = list(parts.values()) + [named(core, pre + "Core_L"), named(cuff, pre + "Cuff_L"), named(extra, pre + "CuffCore_L")]
        for o in L:
            pieces.append(o)
            r = mirrored(o, o.name.replace("_L", "_R")); r.data.name = r.name; pieces.append(r)
        rig[pre + "_L"] = js; rig[pre + "_R"] = [mirror_j(j) for j in js]
    json.dump(rig, open(os.path.join(HERE, "gauntlet_joints_v3.json"), "w"), indent=1)
    for o in pieces: print("PIECE", o.name, sum(len(p.vertices) - 2 for p in o.data.polygons))
    export(pieces + [marker("Wrist")], os.path.join(HERE, "XGlovesV3_roblox.glb"))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "XGlovesV3.blend"))
    print("exported v3", len(pieces))
