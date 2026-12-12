# X-Gloves v2 CONCEPT (2026-11-20). Same hand layout / finger joints as v1 (so the Roblox finger rig still fits),
# upgraded with what the user's study files taught (Obsidian: Weapons/Gauntlet study - Vi, Daedric, Magic Girl):
#   * PLATE + TRIM FRAME layering: every armour plate sits inside a slightly larger, darker gunmetal frame, so its
#     silhouette reads twice (Vi's painted panels in metal borders)
#   * FACETED low-poly plates (8-sided finger plates, angular outlines) with hard 1-segment chamfers + smooth-by-angle:
#     crisp highlights from very few triangles (both studies: all-smooth shading + marked sharp edges)
#   * MECHANICAL STORYTELLING: joint pins at every finger joint, knuckle guards, a PALM THRUSTER (the fire source the
#     moves already use), exhaust vents on the cuff for flight (Vi's pistons / crank / gauge)
#   * OVERLAPPING LAMES on the bracer, each one overlapping the next toward the hand (Daedric forearm)
#   * paint EDGE WEAR showing the metal under it + fine scratches + cavity grime (Vi texture set)
# Our own design: black glove / white plates / blue core (base), red armour / flame core (awakened), dial = the user's
# four-point star. No lettering, no crest, nothing copied from the study models.
#   blender -b --factory-startup -P make_gauntlets_v2.py      (PREVIEW = True from render_v2.py: no bake/export)
import bpy, bmesh, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else globals().get("HERE")
_v1 = open(os.path.join(HERE, "make_gauntlets.py"), encoding="utf-8").read()
exec(_v1.split("base_glove, base_core = build_base()")[0])          # v1 helpers, materials, hand layout, enlarge()

# ------------------------------------------------------------------ v2 materials
def mat_plate_v2(base, grime, metal, rough, wear_to=(0.62, 0.63, 0.66)):
    """v1 lacquered plate + paint chipped off the sharpest edges (shows metal) + fine directional scratches."""
    def build(nt):
        mat_plate(nt, base=base, grime=grime, metal=metal, rough=rough)
        N, L, n = nodes(nt); b = N["Principled BSDF"]; tc = n("ShaderNodeTexCoord")
        # chipped edges: highest pointiness, broken up by noise so it reads as wear, not an outline
        edge = pointiness(n, L, 0.6, 0.7)
        nz = n("ShaderNodeTexNoise", Scale=38.0, Detail=6.0); L.new(tc.outputs["Object"], nz.inputs["Vector"])
        br = n("ShaderNodeMapRange", **{"From Min": 0.45, "From Max": 0.6}); L.new(nz.outputs["Fac"], br.inputs["Value"])
        chip = n("ShaderNodeMath"); chip.operation = 'MULTIPLY'; L.new(edge, chip.inputs[0]); L.new(br.outputs["Result"], chip.inputs[1])
        # scratches: noise stretched hard along one axis, thresholded thin
        st = n("ShaderNodeMapping", Scale=(3.0, 3.0, 90.0), Rotation=(0.0, 0.0, 0.5)); L.new(tc.outputs["Object"], st.inputs["Vector"])
        sn = n("ShaderNodeTexNoise", Scale=6.0, Detail=2.0); L.new(st.outputs["Vector"], sn.inputs["Vector"])
        sc_ = n("ShaderNodeMapRange", **{"From Min": 0.62, "From Max": 0.66}); L.new(sn.outputs["Fac"], sc_.inputs["Value"])
        sc2 = n("ShaderNodeMath"); sc2.operation = 'MULTIPLY'; sc2.inputs[1].default_value = 0.55; L.new(sc_.outputs["Result"], sc2.inputs[0])
        m = n("ShaderNodeMath"); m.operation = 'MAXIMUM'; L.new(chip.outputs["Value"], m.inputs[0]); L.new(sc2.outputs["Value"], m.inputs[1])
        prev = b.inputs["Base Color"].links[0].from_socket
        L.new(mix_rgb(n, L, m.outputs["Value"], prev, wear_to + (1,)), b.inputs["Base Color"])
        rprev = b.inputs["Roughness"].links[0].from_socket
        rm = n("ShaderNodeMix"); rm.data_type = 'FLOAT'; L.new(m.outputs["Value"], rm.inputs["Factor"])
        L.new(rprev, rm.inputs["A"]); rm.inputs["B"].default_value = 0.28; L.new(rm.outputs["Result"], b.inputs["Roughness"])
    return build

def mat_gunmetal(nt):
    """Dark trim frames, pins, vents: blued gunmetal, bright worn edges, grime in the creases."""
    N, L, n = nodes(nt); b = N["Principled BSDF"]; tc = n("ShaderNodeTexCoord")
    nz = n("ShaderNodeTexNoise", Scale=9.0, Detail=8.0); L.new(tc.outputs["Object"], nz.inputs["Vector"])
    crease = pointiness(n, L, 0.42, 0.5); edge = pointiness(n, L, 0.55, 0.64)
    c = mix_rgb(n, L, crease, (0.025, 0.026, 0.03, 1), (0.085, 0.09, 0.1, 1))
    c = mix_rgb(n, L, edge, c, (0.42, 0.43, 0.46, 1))
    L.new(c, b.inputs["Base Color"])
    r = n("ShaderNodeMapRange", **{"To Min": 0.26, "To Max": 0.46}); L.new(nz.outputs["Fac"], r.inputs["Value"]); L.new(r.outputs["Result"], b.inputs["Roughness"])
    b.inputs["Metallic"].default_value = 0.9

def _add_wear(nt, wear_to):
    """Edge-chip layer on top of an existing Principled setup (used for the red armour over v1's flame-relief red)."""
    N, L, n = nodes(nt); b = N["Principled BSDF"]; tc = n("ShaderNodeTexCoord")
    edge = pointiness(n, L, 0.66, 0.76)
    nz = n("ShaderNodeTexNoise", Scale=38.0, Detail=6.0); L.new(tc.outputs["Object"], nz.inputs["Vector"])
    br = n("ShaderNodeMapRange", **{"From Min": 0.52, "From Max": 0.62}); L.new(nz.outputs["Fac"], br.inputs["Value"])
    chip = n("ShaderNodeMath"); chip.operation = 'MULTIPLY'; L.new(edge, chip.inputs[0]); L.new(br.outputs["Result"], chip.inputs[1])
    prev = b.inputs["Base Color"].links[0].from_socket
    L.new(mix_rgb(n, L, chip.outputs["Value"], prev, wear_to + (1,)), b.inputs["Base Color"])

def _red_v2(nt):
    mat_red(nt); _add_wear(nt, (0.3, 0.29, 0.29))

for name, build, met in (("WhiteV2", mat_plate_v2((0.8, 0.81, 0.85), (0.36, 0.37, 0.42), 0.3, (0.24, 0.42)), 0.3),
                         ("RedV2", _red_v2, 0.55), ("Gunmetal", mat_gunmetal, 0.9)):
    m = bpy.data.materials.new(name); m.use_nodes = True; build(m.node_tree); MATS[name] = m; METAL[name] = met

# ------------------------------------------------------------------ v2 geometry helpers
def plate_with_trim(P, pts2, centre, u, v, w, depth, mat, trim="Gunmetal", grow=1.08, trim_depth=None, chamfer=0.01):
    """A faceted plate (2D outline extruded along w) seated inside a larger, darker trim frame."""
    cx = sum(p[0] for p in pts2) / len(pts2); cy = sum(p[1] for p in pts2) / len(pts2)
    big = [(cx + (x - cx) * grow, cy + (y - cy) * grow) for x, y in pts2]
    P.prism(big, centre - w * 0.004, u, v, w, trim_depth or depth * 0.7, trim, chamfer=chamfer * 0.6)
    P.prism(pts2, centre, u, v, w, depth, mat, chamfer=chamfer)

def pin(P, c, axis, r, L, mat="Gunmetal"):
    """A short cylinder (joint pin / rivet) along axis, centred on c."""
    u, v = frame_for(axis)
    P.loft([(c - axis * L / 2, u, v, r, r, 2.0), (c + axis * L / 2, u, v, r, r, 2.0)], mat, n=10)

def facet_segment(P, seg, mat, last=False, plate=1.0, hint=X, spine_mat=None):
    """8-sided (faceted) finger plate with a raised lip and, on the back, a narrow spine plate; angular tip on the last."""
    a, b, hw, ht, d = seg
    u, v = frame_for(d, hint)                      # u = toward the palm, -u = back of the finger
    L = (b - a).length
    hw, ht = hw * plate, ht * plate
    e = 2.0; n = 8; ph = math.pi / 8
    secs = [(a - d * 0.02, u, v, ht * 0.86, hw * 0.86, e), (a - d * 0.02, u, v, ht * 1.14, hw * 1.14, e),
            (a + d * L * 0.09, u, v, ht * 1.14, hw * 1.14, e), (a + d * L * 0.12, u, v, ht * 1.0, hw * 1.0, e),
            (a + d * L * 0.62, u, v, ht * 0.97, hw * 0.97, e)]
    if last:
        for t, k in ((0.8, 0.93), (0.92, 0.7), (1.0, 0.36), (1.04, 0.08)):
            secs.append((a + d * L * t - u * ht * 0.15 * (t - 0.8) * 4, u, v, ht * k, hw * k, e))
    else:
        secs.append((b + d * 0.01, u, v, ht * 0.95, hw * 0.95, e))
    P.loft(secs, mat, n=n, phase=ph)
    # spine plate on the back (outside) of the segment: a narrow chamfered strip, slightly proud
    sp = spine_mat or "Gunmetal"
    c = a + d * L * 0.16 - u * ht * 1.02
    half_l = L * (0.32 if last else 0.36)
    pts = [(-hw * 0.32, 0.0), (hw * 0.32, 0.0), (hw * 0.24, half_l * 2), (0.0, half_l * 2.15), (-hw * 0.24, half_l * 2)]
    P.prism(pts, c, v, d, -u, ht * 0.16, sp, chamfer=0.004)

# ------------------------------------------------------------------ v2 builders
def back_plating(G, plate_mat, trim="Gunmetal", x0=-0.212, scale=1.0):
    """Layered back-of-hand armour around the dial: wrist plate, two side wings, knuckle plate - each in a trim frame."""
    w, u, v = -X, Y, Z                            # outward = -X, plate outline in the Y/Z plane
    s = scale
    plates = [
        # wrist plate (above the dial): wide angular shield
        [(-0.3, -0.02), (0.3, -0.02), (0.34, 0.06), (0.16, 0.1), (-0.16, 0.1), (-0.34, 0.06)],
        # knuckle plate (below the dial)
        [(-0.4, -0.6), (0.4, -0.6), (0.42, -0.5), (0.2, -0.45), (-0.2, -0.45), (-0.42, -0.5)],
        # side wings either side of the dial
        [(0.27, -0.1), (0.42, -0.14), (0.44, -0.42), (0.3, -0.44), (0.26, -0.3)],
        [(-0.27, -0.1), (-0.42, -0.14), (-0.44, -0.42), (-0.3, -0.44), (-0.26, -0.3)],
    ]
    for pts in plates:
        pts = [(y * s, z) for y, z in pts]
        plate_with_trim(G, pts, Vector((x0, 0, 0)), u, v, w, 0.034, plate_mat, trim, grow=1.07, trim_depth=0.022)
    # raised ridge on the knuckle plate (plate-on-plate depth) and a smaller second tier on each wing
    G.prism([(-0.3 * s, -0.555), (0.3 * s, -0.555), (0.16 * s, -0.49), (-0.16 * s, -0.49)], Vector((x0 - 0.034, 0, 0)), u, v, w, 0.018, trim, chamfer=0.006)
    for sg in (1, -1):
        G.prism([(sg * 0.31 * s, -0.17), (sg * 0.39 * s, -0.19), (sg * 0.4 * s, -0.38), (sg * 0.32 * s, -0.39)], Vector((x0 - 0.034, 0, 0)), u, v, w, 0.014, trim, chamfer=0.005)

def knuckle_guards(G, segs_by_finger, mat="Gunmetal"):
    for f, segs in segs_by_finger:
        a = segs[0][0]; hw = f[3]
        c = a + Vector((-0.17, 0, 0.0))
        pts = [(-hw * 1.05, 0.05), (hw * 1.05, 0.05), (hw * 1.2, -0.03), (0, -0.1), (-hw * 1.2, -0.03)]
        G.prism(pts, c, Y, Z, -X, 0.05, mat, chamfer=0.008)

def palm_thruster(G, C, core_mat, centre=Vector((0.215, 0.02, -0.3)), r=0.15):
    """The fire source: a vented nozzle ring in the palm, glowing core inside (separate Neon part)."""
    w, u, v = X, Y, Z
    G.loft([(centre - w * 0.01, u, v, r * 1.12, r * 1.12, 2.0), (centre + w * 0.03, u, v, r * 1.12, r * 1.12, 2.0),
            (centre + w * 0.045, u, v, r * 1.02, r * 1.02, 2.0), (centre + w * 0.045, u, v, r * 0.82, r * 0.82, 2.0),
            (centre + w * 0.0, u, v, r * 0.78, r * 0.78, 2.0)], "Gunmetal", n=24, cap0=True, cap1=False)
    for i in range(8):                                            # radial vanes inside the nozzle
        a = i * math.pi / 4
        rad = u * math.cos(a) + v * math.sin(a); tan = -u * math.sin(a) + v * math.cos(a)
        G.box(centre + w * 0.02 + rad * r * 0.5, (rad, tan, w), (r * 0.27, 0.007, 0.02), "Gunmetal")
    C.loft([(centre + w * 0.005, u, v, r * 0.76, r * 0.76, 2.0), (centre + w * 0.018, u, v, r * 0.5, r * 0.5, 2.0)], core_mat, n=24)

def cuff_lames(P, plate_mat, half, e, bands, trim="Gunmetal"):
    """Overlapping bracer lames: each band is a little wider than the one above it, so its top edge tucks under."""
    for z0, z1, extra in bands:
        cuff_ring(P, z0, z1, half + extra, 0.05, plate_mat, e=e, lip=0.0, flare=0.02)
        # trim lip only on the lower (wrist-side) edge, where it overlaps the next lame
        cuff_ring(P, z0 - 0.005, z0 + 0.035, half + extra + 0.012, 0.03, trim, e=e, lip=0.0, flare=0.02)

def exhaust_vents(P, C, core_mat, half, z, k=0, spread=0.2):
    """Two slotted exhaust vents on one flat side of the cuff, glowing slots behind steel slats."""
    for tt in (-spread, spread):
        p, nrm, t = on_face(half + 0.06, k, tt, z)
        P.box(p, (t, Z, nrm), (0.075, 0.13, 0.025), "Gunmetal", chamfer=0.008)
        for j in range(4):
            P.box(p + nrm * 0.03 + Z * (-0.09 + j * 0.06), (t, Z, nrm), (0.06, 0.012, 0.012), "Gunmetal")
        C.box(p + nrm * 0.022, (t, Z, nrm), (0.058, 0.11, 0.006), core_mat)

def build_base_v2():
    G = Part("Base_Glove", ["Fabric", "WhiteV2", "Steel", "Gunmetal"]); C = Part("Base_Core", ["CoreBlue"])
    glove_body(G, "Fabric")
    segs_all = []
    for fi, f in enumerate(FINGERS):
        segs = finger_segments(f); segs_all.append((f, segs))
        for i, s in enumerate(segs):
            joint(G, 1 + fi * 3 + i, 0 if i == 0 else fi * 3 + i, s)
            facet_segment(G, s, "WhiteV2", last=(i == 2))
            if i > 0:                                              # joint pins on both sides
                u, v = frame_for(s[4], X)
                for sd in (-1, 1): pin(G, s[0] + v * s[2] * 1.12 * sd, v, 0.022, 0.03)
        G.seg = 0
        G.sphere(segs[0][0], f[3] * 1.05, "Fabric", squash=(1.0, 1.0, 0.9), seg=12, ring=8)
    ts = thumb_segments()
    for i, s in enumerate(ts[1:]):
        joint(G, 13 + i, 0 if i == 0 else 13, s, hint=Vector((0.3, -1, 0)))
        facet_segment(G, s, "WhiteV2", last=(i == 1), hint=Vector((0.3, -1, 0)))
    G.seg = 0
    knuckle_guards(G, segs_all)
    back_plating(G, "WhiteV2")
    dial(G, Vector((-0.235, 0.03, -0.28)), 0.25, 0.17, "Gunmetal", "Steel", "Steel", C, "CoreBlue", depth=0.05)
    palm_thruster(G, C, "CoreBlue")
    return G.finish(), C.finish()

def build_base_cuff_v2():
    P = Part("Base_Cuff", ["WhiteV2", "Steel", "Fabric", "Gunmetal"]); C = Part("Base_CuffCore", ["CoreBlue"])
    half, e = 0.6, 8.0
    cuff_lames(P, "WhiteV2", half, e, [(0.2, 0.36, 0.0), (0.06, 0.24, 0.02), (-0.06, 0.1, 0.04)])
    exhaust_vents(P, C, "CoreBlue", half, 0.18, k=0)
    P.loft([(Vector((0, 0, -0.04)), X, Y, half - 0.04, half - 0.04, e), (Vector((0, 0, 0.38)), X, Y, half - 0.05, half - 0.05, e)], "Fabric", n=40, cap0=False, cap1=False)
    wrist_skirt(P, half, e, "Fabric")
    return P.finish(), C.finish()

def build_awakened_v2():
    G = Part("Awk_Glove", ["RedV2", "Steel", "Fabric", "Gunmetal"]); C = Part("Awk_Core", ["CoreFlame"])
    glove_body(G, "Fabric")
    segs_all = []
    for fi, f in enumerate(FINGERS):
        segs = finger_segments(f); segs_all.append((f, segs))
        for i, s in enumerate(segs):
            joint(G, 1 + fi * 3 + i, 0 if i == 0 else fi * 3 + i, s)
            if i == 2: facet_segment(G, s, "Steel", last=True, plate=1.05, spine_mat="RedV2")
            else: facet_segment(G, s, "RedV2", plate=1.08)
            if i > 0:
                u, v = frame_for(s[4], X)
                for sd in (-1, 1): pin(G, s[0] + v * s[2] * 1.2 * sd, v, 0.024, 0.032, "Steel")
        G.seg = 0
    ts = thumb_segments()
    joint(G, 13, 0, ts[1], hint=Vector((0.3, -1, 0))); facet_segment(G, ts[1], "RedV2", plate=1.08, hint=Vector((0.3, -1, 0)))
    joint(G, 14, 13, ts[2], hint=Vector((0.3, -1, 0))); facet_segment(G, ts[2], "Steel", last=True, plate=1.05, hint=Vector((0.3, -1, 0)), spine_mat="RedV2")
    G.seg = 0
    knuckle_guards(G, segs_all, "Steel")
    back_plating(G, "RedV2", trim="Gunmetal", x0=-0.214, scale=1.04)
    # palm plate around the thruster (red, in a trim frame)
    plate_with_trim(G, [(-0.33, -0.1), (0.33, -0.1), (0.36, -0.5), (0.0, -0.56), (-0.36, -0.5)], Vector((0.208, 0, 0)), Y, Z, X, 0.02, "RedV2", grow=1.05)
    dial(G, Vector((-0.25, 0.03, -0.27)), 0.27, 0.18, "Steel", "Steel", "RedV2", C, "CoreFlame", depth=0.06, studs=4, ticks=20)
    palm_thruster(G, C, "CoreFlame", centre=Vector((0.23, 0.02, -0.3)), r=0.16)
    return G.finish(), C.finish()

def build_awakened_cuff_v2():
    P = Part("Awk_Cuff", ["RedV2", "Steel", "Fabric", "Gunmetal"]); C = Part("Awk_CuffCore", ["CoreFlame"])
    half, e = 0.6, 8.0
    cuff_lames(P, "RedV2", half + 0.02, e, [(0.82, 1.06, 0.0), (0.6, 0.86, 0.012), (0.38, 0.64, 0.024), (0.18, 0.42, 0.036)])
    cuff_ring(P, -0.06, 0.2, half + 0.06, 0.05, "Steel", e=e, lip=0.0, flare=0.0)          # steel wrist band
    for k in range(4):
        for tt in (-0.36, -0.12, 0.12, 0.36):
            p, nrm, t = on_face(half + 0.06, k, tt, 0.07)
            P.sphere(p, 0.022, "Gunmetal", squash=(1, 1, 0.55), axes=(t, Z, nrm), seg=8, ring=5)
    # flame fin on the outside of the bracer: a swept, chamfered blade rising toward the elbow (our own shape)
    fin = [(-0.07, 0.3), (0.09, 0.32), (0.03, 0.6), (0.17, 0.98), (-0.03, 0.84), (-0.1, 0.55)]
    p0, nrm, t = on_face(half + 0.075, 0, 0.0, 0.0)
    plate_with_trim(P, fin, p0, t, Z, nrm, 0.04, "RedV2", grow=1.1, chamfer=0.012)
    exhaust_vents(P, C, "CoreFlame", half + 0.02, 0.62, k=1, spread=0.22)                    # vents on the palm-side face
    for k in (2, 3):                                                                          # side domes with flame rings (v1)
        p, nrm, t = on_face(half + 0.06, k, 0.0, 0.08)
        P.sphere(p, 0.13, "Steel", squash=(1, 1, 0.55), axes=(t, Z, nrm), seg=18, ring=10)
        C.loft([(p + nrm * 0.066, t, Z, 0.05, 0.05, 2), (p + nrm * 0.078, t, Z, 0.038, 0.038, 2)], "CoreFlame", n=16)
    P.loft([(Vector((0, 0, -0.04)), X, Y, half - 0.04, half - 0.04, e), (Vector((0, 0, 1.06)), X, Y, half - 0.05, half - 0.05, e)], "Fabric", n=40, cap0=False, cap1=False)
    wrist_skirt(P, half + 0.06, e, "Steel")
    return P.finish(), C.finish()

base_glove, base_core = build_base_v2()
base_cuff, base_cuffcore = build_base_cuff_v2()
awk_glove, awk_core = build_awakened_v2()
enlarge(base_glove, base_core, awk_glove, awk_core)
awk_cuff, awk_cuffcore = build_awakened_cuff_v2()
for o in (base_glove, base_core, base_cuff, base_cuffcore, awk_glove, awk_core, awk_cuff, awk_cuffcore):
    print("V2", o.name, "tris", sum(len(p.vertices) - 2 for p in o.data.polygons))

# ================================================================== bake + split + mirror + export (v2 -> Roblox)
# v1's bake_object / mirrored / marker / export helpers (defined after v1's build calls, so exec that block too)
exec(_v1.split("# ================================================================== bake + mirror + export (skipped by preview.py)")[1].split('if not globals().get("PREVIEW"):')[0])
if not globals().get("PREVIEW"):
    import json
    bake_object(base_glove, "XG2_BaseGlove"); bake_object(base_cuff, "XG2_BaseCuff")
    bake_object(awk_glove, "XG2_AwkGlove"); bake_object(awk_cuff, "XG2_AwkCuff")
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
    json.dump(rig, open(os.path.join(HERE, "gauntlet_joints_v2.json"), "w"), indent=1)
    export(pieces + [marker("Wrist")], os.path.join(HERE, "XGlovesV2_roblox.glb"))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "XGlovesV2.blend"))
    print("exported v2", len(pieces))
