# X-Gloves v4 (2026-11-21, the v4 quality overhaul, Phase 4): a REVAMP of the v3 design, built clean from the start.
# What changes (lessons: Blender Guru / topology videos / "quality not quantity" / read at game distance):
#   bracer   the boxy bucket becomes a SCULPTED bracer: a tapered shell (narrow at the wrist, flaring to the elbow),
#            rounder corners (superellipse e 8 -> 4.5) and a rolled top lip. Broad panels split by thin panel lines and a
#            full-height spine plate - big readable shapes. Kept: one piston per side, the vents, the wrist band.
#            Cut (noise at game distance): fuel lines, the gauge, the rivet rows, the 5 stacked gold rings.
#   dial     12 big bezel teeth + 12 ticks (was 24 + 48: unreadable at game distance), 4 hex bolts (was 6).
#   awakened ONE bigger, cleaner flame fin; gold only on the lip, the panel lines and the spine.
#   hand     the v3 fingers / lames / knuckle caps / sky ring / palm thruster stay (the finger rig still fits).
#   topology everything goes through v3.1's patched Part (inset caps, quad spheres, triangulate + weighted normals).
# Our own design (no lettering / crest copied). Output when baked: XGlovesV4_roblox.glb, textures/XG4_*,
# gauntlet_joints_v4.json, XGlovesV4.blend.   blender -b --factory-startup -P make_gauntlets_v4.py  (PREVIEW=1: build only)
import bpy, bmesh, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else globals().get("HERE")
_v31 = open(os.path.join(HERE, "make_gauntlets_v31.py"), encoding="utf-8").read()
exec(_v31.split("# ------------------------------------------------------------------ build + bake + export, renamed to v3.1")[0])
# (now: v1 + v2 + v3 helpers/materials/builders + the v3.1 topology patches on Part)

# ------------------------------------------------------------------ v4 bracer helpers
def taper_shell(P, z0, z1, h0, hb, h1, thick, mat, e=4.5, n=48, lip=0.03):
    """A sculpted bracer: starts flush with the wrist band (h0), bellies out like armour (hb at 45% height), turns back
    in a little (h1) under a rolled lip. A convex profile reads as armour; straight flared sides read as a flower pot."""
    def H(z):
        s_ = max(0.0, min(1.0, (z - z0) / (z1 - z0)))
        if s_ <= 0.45:
            k = s_ / 0.45; k = math.sin(k * math.pi / 2)              # fast out of the band, easing into the belly
            return h0 + (hb - h0) * k
        k = (s_ - 0.45) / 0.55; k = k * k
        return hb + (h1 - hb) * k
    o = [(Vector((0, 0, z0)), X, Y, h0 - thick, h0 - thick, e)]
    for s_ in (0.0, 0.08, 0.2, 0.33, 0.45, 0.6, 0.75, 0.9):
        z = z0 + (z1 - z0) * s_
        o.append((Vector((0, 0, z)), X, Y, H(z), H(z), e))
    o += [(Vector((0, 0, z1 - 0.02)), X, Y, h1 + lip * 0.6, h1 + lip * 0.6, e),
          (Vector((0, 0, z1)), X, Y, h1 + lip, h1 + lip, e), (Vector((0, 0, z1)), X, Y, h1 - thick, h1 - thick, e)]
    P.loft(o, mat, n=n, cap0=False, cap1=False)
    P.loft([(Vector((0, 0, z1)), X, Y, h1 - thick, h1 - thick, e), (Vector((0, 0, z0)), X, Y, h0 - thick, h0 - thick, e)], mat, n=n, cap0=False, cap1=False)
    return H

def panel_line(P, H, z, mat, e=4.5, w=0.028, proud=0.012):
    """A thin raised trim band round the bracer at height z: splits the shell into broad panels."""
    h = H(z)
    P.loft([(Vector((0, 0, z - w)), X, Y, h - 0.004, h - 0.004, e), (Vector((0, 0, z - w * 0.6)), X, Y, h + proud, h + proud, e),
            (Vector((0, 0, z + w * 0.6)), X, Y, h + proud, h + proud, e), (Vector((0, 0, z + w)), X, Y, h - 0.004, h - 0.004, e)], mat, n=48, cap0=False, cap1=False)

def spine_plate(P, H, z0, z1, k, width, mat, trim):
    """A full-height plate down one face of the bracer, following the taper, inside a trim frame."""
    nrm, tan = FACES[k]
    for ww, depth, m in ((width * 1.25, 0.012, trim), (width, 0.024, mat)):
        p0 = nrm * H(z0) + Z * z0; p1 = nrm * H(z1) + Z * z1
        d = (p1 - p0); Lh = d.length / 2; d = d.normalized()
        out = d.cross(tan).normalized()
        if out.dot(nrm) < 0: out = -out
        P.box((p0 + p1) / 2 + out * depth, (tan, d, out), (ww, Lh, depth), m, chamfer=0.006)

def face_point(H, k, t, z, out=0.0):
    nrm, tan = FACES[k]
    return nrm * (H(z) + out) + tan * t + Z * z, nrm, tan

def vents_v4(P, C, core_mat, H, z, k, spread=0.2):
    for tt in (-spread, spread):
        p, nrm, t = face_point(H, k, tt, z, 0.02)
        P.box(p, (t, Z, nrm), (0.075, 0.13, 0.025), "Gunmetal", chamfer=0.008)
        for j in range(3):                                         # 3 bigger slats (was 4)
            P.box(p + nrm * 0.03 + Z * (-0.075 + j * 0.075), (t, Z, nrm), (0.06, 0.016, 0.012), "Gunmetal")
        C.box(p + nrm * 0.022, (t, Z, nrm), (0.058, 0.11, 0.006), core_mat)

def side_pistons(P, H, z0, z1):
    for k in (2, 3):
        p0, nrm, t = face_point(H, k, 0.0, z0, 0.06)
        p1, _, _ = face_point(H, k, 0.0, z1, 0.06)
        piston(P, p0, p1, 0.035)
        for z in (z0, z1):
            pp, nn, tt = face_point(H, k, 0.0, z, 0.04)
            P.box(pp, (tt, Z, nn), (0.06, 0.04, 0.012), "Gunmetal", chamfer=0.006)

def wrist_band_v4(P, half, e, band_mat, bolt_mat):
    cuff_ring(P, 0.02, 0.15, half + 0.075, 0.05, band_mat, e=e, lip=0.012, flare=0.0)
    for k in range(4):                                             # one bolt pair per side (was 5 + seams)
        for tt in (-0.3, 0.3):
            p, nrm, t = on_face(half + 0.087, k, tt, 0.085)
            hexbolt(P, p, nrm, 0.02, 0.012, bolt_mat)

# ------------------------------------------------------------------ v4 hand detail (cleaner dial + plating)
def dial_v4(G, centre, r_out, r_in, ring_mat, star_mat, stud_mat, C, core_mat, bezel_mat, depth=0.06):
    dial(G, centre, r_out, r_in, ring_mat, star_mat, stud_mat, C, core_mat, depth=depth, studs=4, ticks=12)
    w, u, v = -X, Y, Z
    for i in range(12):                                            # 12 big bezel teeth (was 24 small)
        a = i * 2 * math.pi / 12 + math.pi / 12
        rad = u * math.cos(a) + v * math.sin(a); tan = -u * math.sin(a) + v * math.cos(a)
        G.box(centre + w * depth * 0.55 + rad * r_out * 1.07, (rad, tan, w), (0.026, 0.02, depth * 0.48), bezel_mat, chamfer=0.005)
    G.loft([(centre + w * depth * 1.0, u, v, r_in * 1.02, r_in * 1.02, 2.0), (centre + w * depth * 1.12, u, v, r_in * 1.0, r_in * 1.0, 2.0),
            (centre + w * depth * 1.12, u, v, r_in * 0.93, r_in * 0.93, 2.0), (centre + w * depth * 1.0, u, v, r_in * 0.92, r_in * 0.92, 2.0)], bezel_mat, n=48, cap0=False, cap1=False)

def back_plating_v4(G, plate_mat, trim="Gunmetal", accent="Steel", x0=-0.212, scale=1.0):
    back_plating(G, plate_mat, trim, x0, scale)
    s = scale
    w, u, v = -X, Y, Z
    centre = Vector((x0 - 0.034, 0.03, -0.28))
    for r, depth, m in ((0.33, 0.016, trim), (0.3, 0.026, plate_mat)):     # the 12-sided collar stays (a big shape)
        pts = [(math.cos(i * math.pi / 6 + math.pi / 12) * r * s, math.sin(i * math.pi / 6 + math.pi / 12) * r) for i in range(12)]
        G.prism(pts, centre, u, v, w, depth, m, chamfer=0.006)
    for y, z in ((-0.3, 0.05), (0.3, 0.05), (-0.38, -0.56), (0.38, -0.56)):  # 4 bolts (was 6)
        hexbolt(G, Vector((x0 - 0.035, y * s, z)), -X, 0.024, 0.013, accent)

# ------------------------------------------------------------------ v4 builders
def build_base_v4():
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
    G.seg = 4; sky_ring(G, segs_all, False); G.seg = 0
    ts = thumb_segments()
    for i, s in enumerate(ts[1:]):
        joint(G, 13 + i, 0 if i == 0 else 13, s, hint=Vector((0.3, -1, 0)))
        facet_segment_v3(G, s, "WhiteV2", last=(i == 1), hint=Vector((0.3, -1, 0)), lame_mat="WhiteV2")
    G.seg = 0
    knuckle_caps(G, segs_all)
    back_plating_v4(G, "WhiteV2")
    dial_v4(G, Vector((-0.235, 0.03, -0.28)), 0.25, 0.17, "Gunmetal", "Steel", "Steel", C, "CoreBlue", "Steel", depth=0.055)
    palm_thruster_v3(G, C, "CoreBlue", "Steel")
    return G.finish(), C.finish()

def build_base_cuff_v4():
    P = Part("Base_Cuff", ["WhiteV2", "Steel", "Fabric", "Gunmetal"]); C = Part("Base_CuffCore", ["CoreBlue"])
    half, e, ztop = 0.6, 4.5, 0.5
    H = taper_shell(P, 0.15, ztop, half + 0.085, half + 0.115, half + 0.1, 0.05, "WhiteV2", e=e)      # starts ON the wrist band
    spine_plate(P, H, 0.2, ztop - 0.06, 0, 0.06, "Steel", "Gunmetal")
    vents_v4(P, C, "CoreBlue", H, 0.36, k=1)
    P.loft([(Vector((0, 0, -0.04)), X, Y, half - 0.04, half - 0.04, 8.0), (Vector((0, 0, ztop)), X, Y, half - 0.05, half - 0.05, 8.0)], "Fabric", n=48, cap0=False, cap1=False)
    wrist_band_v4(P, half, 8.0, "Steel", "Gunmetal")
    wrist_skirt(P, half, 8.0, "Fabric", z0=0.0)
    return P.finish(), C.finish()

def build_awakened_v4():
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
    back_plating_v4(G, "RedV2", trim="Gunmetal", accent="Gold", x0=-0.214, scale=1.04)
    plate_with_trim(G, [(-0.33, -0.1), (0.33, -0.1), (0.36, -0.5), (0.0, -0.56), (-0.36, -0.5)], Vector((0.208, 0, 0)), Y, Z, X, 0.02, "RedV2", grow=1.05)
    dial_v4(G, Vector((-0.25, 0.03, -0.27)), 0.27, 0.18, "Steel", "Gold", "Gold", C, "CoreFlame", "Gold", depth=0.065)
    palm_thruster_v3(G, C, "CoreFlame", "Gold", centre=Vector((0.23, 0.02, -0.3)), r=0.16)
    return G.finish(), C.finish()

def build_awakened_cuff_v4():
    P = Part("Awk_Cuff", ["RedV2", "Steel", "Fabric", "Gunmetal", "Gold"]); C = Part("Awk_CuffCore", ["CoreFlame"])
    half, e, ztop = 0.62, 4.5, 1.1
    H = taper_shell(P, 0.15, ztop, half + 0.085, half + 0.135, half + 0.11, 0.05, "RedV2", e=e, lip=0.035)  # starts ON the wrist band
    cuff_ring(P, ztop - 0.012, ztop + 0.012, H(ztop) + 0.04, 0.03, "Gold", e=e, lip=0.0, flare=0.0)     # gold lip
    for z in (0.4, 0.75):                                                                                # two panel lines
        panel_line(P, H, z, "Gold", e=e)
    # ONE bigger flame fin on the outside of the bracer (gold-edged) - the awakened bracer's one feature, no spine
    fin = [(-0.1, 0.2), (0.1, 0.22), (0.05, 0.5), (0.22, 0.9), (-0.03, 0.76), (-0.13, 0.48)]
    p0, nrm, t = face_point(H, 0, 0.0, 0.15, 0.05)
    plate_with_trim(P, fin, p0, t, Z, nrm, 0.045, "RedV2", trim="Gold", grow=1.1, chamfer=0.014)
    vents_v4(P, C, "CoreFlame", H, 0.58, k=1, spread=0.22)
    vents_v4(P, C, "CoreFlame", H, 0.92, k=1, spread=0.22)
    side_pistons(P, H, 0.24, ztop - 0.14)
    for k in (2, 3):                                                                                     # steel elbow knobs stay
        p, nrm, t = face_point(H, k, 0.0, 0.2, 0.0)
        P.sphere(p, 0.13, "Steel", squash=(1, 1, 0.55), axes=(t, Z, nrm), seg=24, ring=12)
        C.loft([(p + nrm * 0.066, t, Z, 0.05, 0.05, 2), (p + nrm * 0.078, t, Z, 0.038, 0.038, 2)], "CoreFlame", n=24)
    P.loft([(Vector((0, 0, -0.04)), X, Y, half - 0.06, half - 0.06, 8.0), (Vector((0, 0, ztop)), X, Y, half - 0.07, half - 0.07, 8.0)], "Fabric", n=48, cap0=False, cap1=False)
    wrist_band_v4(P, half, 8.0, "Steel", "Gold")
    wrist_skirt(P, half + 0.04, 8.0, "Steel", z0=0.0)
    return P.finish(), C.finish()

# ------------------------------------------------------------------ build + (bake + export) using the v3 tail, renamed
_v3 = open(os.path.join(HERE, "make_gauntlets_v3.py"), encoding="utf-8").read()
_tail = "base_glove, base_core = build_base_v3()" + _v3.split("base_glove, base_core = build_base_v3()", 1)[1]
for a, b in (("build_base_v3()", "build_base_v4()"), ("build_base_cuff_v3()", "build_base_cuff_v4()"),
             ("build_awakened_v3()", "build_awakened_v4()"), ("build_awakened_cuff_v3()", "build_awakened_cuff_v4()"),
             ("XG3_", "XG4_"), ("XGlovesV3_roblox.glb", "XGlovesV4_roblox.glb"), ("XGlovesV3.blend", "XGlovesV4.blend"),
             ("gauntlet_joints_v3.json", "gauntlet_joints_v4.json"), ("V3 TRIS", "V4 TRIS"), ("exported v3", "exported v4")):
    _tail = _tail.replace(a, b)
exec(_tail)
