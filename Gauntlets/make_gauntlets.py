# Ember Gauntlets (2026-11-20): "make the gauntlets for roblox players using this reference the black glove variant is
# the base state and the red is the awakened". Our own design inspired by the user's references (not a copy: no
# lettering or crest; the dial carries the user's four-point star sigil from the hand cannon).
#   blender -b --factory-startup -P make_gauntlets.py
# Lessons applied (GUN_MODELLING_GUIDE.md, "Gauntlets, rigs and hard surface"):
#   * smooth lofted glove body + SEPARATE overlapping armour pieces (Infinity Gauntlet)
#   * fingers = 3 tapered plated segments with raised lips, one fixed relaxed curl (no finger bones in R15)
#   * crisp edges from smooth shading + sharp-by-angle (DeLorean Edge Split), no soft bevels
#   * several looks in ONE MeshPart: every material bakes into one atlas
#   * left modelled, right mirrored; glove (Hand) and cuff (LowerArm) are separate parts; glow = separate Neon parts
# Units: built for a 1 x 1 stud blocky forearm; scaled per axis at runtime. Origin = the wrist centre.
# Blender axes (left hand hanging at the side): fingers -Z, back of hand -X (outside), palm +X, thumb +Y (forward).
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
TEX = os.path.join(HERE, "textures"); os.makedirs(TEX, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(7)

# ------------------------------------------------------------------ geometry helpers
def sup(c, s, e):
    f = lambda t: math.copysign(abs(t) ** (2.0 / e), t)
    return f(c), f(s)

class Part:
    """One output object built from several bmesh pieces, each with a material index."""
    def __init__(self, name, mats):
        self.name, self.mats, self.bm = name, mats, bmesh.new()
        self.seg = 0                                   # finger rig: which segment new faces belong to (0 = palm)
        self.layer = self.bm.faces.layers.int.new("seg")
    def mi(self, mat): return self.mats.index(mat)
    def loft(self, secs, mat, n=24, cap0=True, cap1=True, phase=0.0):
        """secs: list of (centre, u_axis, v_axis, hu, hv, exponent). Quad rings, optional fan caps."""
        bm, rings = self.bm, []
        for (c, u, v, hu, hv, e) in secs:
            ring = []
            for i in range(n):
                a = 2 * math.pi * i / n + phase
                x, y = sup(math.cos(a), math.sin(a), e)
                ring.append(bm.verts.new(c + u * (x * hu) + v * (y * hv)))
            rings.append(ring)
        k = self.mi(mat); faces = []
        for r0, r1 in zip(rings, rings[1:]):
            for i in range(n):
                j = (i + 1) % n
                f = bm.faces.new((r0[i], r0[j], r1[j], r1[i])); f.material_index = k; f[self.layer] = self.seg; faces.append(f)
        for ring, cap, c, flip in ((rings[0], cap0, secs[0][0], True), (rings[-1], cap1, secs[-1][0], False)):
            if not cap: continue
            m = bm.verts.new(c)
            for i in range(n):
                j = (i + 1) % n
                f = bm.faces.new((ring[j], ring[i], m) if flip else (ring[i], ring[j], m)); f.material_index = k; f[self.layer] = self.seg; faces.append(f)
        return faces
    def box(self, centre, axes, half, mat, chamfer=0.0):
        """Oriented box (axes = 3 unit vectors) with an optional flat 1-segment chamfer."""
        bm2 = bmesh.new()
        bmesh.ops.create_cube(bm2, size=1.0)
        for vt in bm2.verts:
            p = vt.co
            vt.co = centre + axes[0] * (p.x * 2 * half[0]) + axes[1] * (p.y * 2 * half[1]) + axes[2] * (p.z * 2 * half[2])
        if chamfer > 0:
            bmesh.ops.bevel(bm2, geom=list(bm2.edges), offset=chamfer, segments=1, affect='EDGES', profile=0.5)
        self.merge(bm2, mat)
    def prism(self, pts2, centre, u, v, w, depth, mat, chamfer=0.0):
        """Extrude a 2D outline (in the u/v plane) along w by depth."""
        bm2 = bmesh.new()
        a = [bm2.verts.new(centre + u * x + v * y) for x, y in pts2]
        b = [bm2.verts.new(centre + u * x + v * y + w * depth) for x, y in pts2]
        bm2.faces.new(list(reversed(a))); bm2.faces.new(b)
        for i in range(len(a)):
            j = (i + 1) % len(a); bm2.faces.new((a[i], a[j], b[j], b[i]))
        bmesh.ops.recalc_face_normals(bm2, faces=bm2.faces)
        if chamfer > 0:
            top = [e for e in bm2.edges if all((vv.co - centre).dot(w) > depth * 0.99 for vv in e.verts)]
            bmesh.ops.bevel(bm2, geom=top, offset=chamfer, segments=1, affect='EDGES', profile=0.5)
        self.merge(bm2, mat)
    def sphere(self, centre, r, mat, squash=(1, 1, 1), axes=None, seg=12, ring=8):
        bm2 = bmesh.new(); bmesh.ops.create_uvsphere(bm2, u_segments=seg, v_segments=ring, radius=r)
        ax = axes or (Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1)))
        for vt in bm2.verts:
            p = vt.co.copy()
            vt.co = centre + ax[0] * p.x * squash[0] + ax[1] * p.y * squash[1] + ax[2] * p.z * squash[2]
        self.merge(bm2, mat)
    def merge(self, bm2, mat):
        me = bpy.data.meshes.new("tmp"); bm2.to_mesh(me); bm2.free()
        for p in me.polygons: p.material_index = self.mi(mat)
        n0 = len(self.bm.faces)
        self.bm.from_mesh(me); bpy.data.meshes.remove(me)
        self.bm.faces.ensure_lookup_table()
        for i in range(n0, len(self.bm.faces)): self.bm.faces[i][self.layer] = self.seg
    def finish(self, smooth_angle=38):
        me = bpy.data.meshes.new(self.name)
        bmesh.ops.remove_doubles(self.bm, verts=self.bm.verts, dist=1e-6)
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces)
        self.bm.to_mesh(me); self.bm.free()
        ob = bpy.data.objects.new(self.name, me); bpy.context.scene.collection.objects.link(ob)
        for m in self.mats: me.materials.append(MATS[m])
        bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(smooth_angle))
        print(self.name, "tris", sum(len(p.vertices) - 2 for p in me.polygons))
        return ob

def frame_for(d, hint=Vector((1, 0, 0))):
    d = d.normalized(); u = (hint - d * hint.dot(d)).normalized(); v = d.cross(u); return u, v

X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))

# ------------------------------------------------------------------ the hand layout (shared by both states)
KNUCKLE_Z = -0.56
# (name, knuckle y, segment lengths, half-width, curl angles (deg), splay toward +Y (deg))
FINGERS = [("index", 0.29, (0.30, 0.21, 0.17), 0.088, (8, 16, 12), 5),
           ("middle", 0.095, (0.33, 0.23, 0.18), 0.092, (9, 17, 12), 1),
           ("ring", -0.10, (0.31, 0.22, 0.17), 0.088, (11, 18, 13), -3),
           ("pinky", -0.28, (0.24, 0.17, 0.15), 0.078, (14, 20, 14), -8)]

def palm_x(z):          # back-of-hand surface (x, negative) and palm surface along the hand
    return -0.2, 0.2

def finger_segments(f, scale=1.0):
    """Yield (start, end, half-width, half-thickness, axis_hint) for each segment of a curled finger."""
    name, ky, lens, hw, curl, splay = f
    p = Vector((0.0, ky, KNUCKLE_Z + 0.05)); ang = 0.0; out = []
    sp = math.radians(splay)
    for i, L in enumerate(lens):
        ang += math.radians(curl[i])
        d = Vector((math.sin(ang), math.sin(sp) * 0.35, -math.cos(ang))).normalized()
        q = p + d * L * scale
        taper = 1.0 - 0.07 * i
        out.append((p.copy(), q.copy(), hw * taper, hw * 0.92 * taper, d))
        p = q
    return out

def thumb_segments():
    base = Vector((0.12, 0.36, -0.2))
    dirs = [Vector((0.55, 0.6, -0.58)), Vector((0.62, 0.38, -0.68)), Vector((0.72, 0.15, -0.68))]
    lens = (0.2, 0.2, 0.16); out = []; p = base
    for i, (d, L) in enumerate(zip(dirs, lens)):
        d = d.normalized(); q = p + d * L
        out.append((p.copy(), q.copy(), 0.1 * (1 - 0.06 * i), 0.092 * (1 - 0.06 * i), d)); p = q
    return out

def plated_segment(P, seg, mat, tip_mat=None, last=False, lip=1.13, n=18, plate=1.0, hint=X):
    a, b, hw, ht, d = seg
    u, v = frame_for(d, hint)            # u ~ thickness (toward palm), v ~ width
    L = (b - a).length
    hw, ht = hw * plate, ht * plate
    secs = [(a - d * 0.02, u, v, ht * 0.86, hw * 0.86, 3.2),
            (a - d * 0.02, u, v, ht * lip, hw * lip, 3.2),            # raised lip ring (overlaps the joint)
            (a + d * L * 0.08, u, v, ht * lip, hw * lip, 3.2),
            (a + d * L * 0.11, u, v, ht * 1.0, hw * 1.0, 3.2),
            (a + d * L * 0.6, u, v, ht * 0.98, hw * 0.98, 3.0)]
    if last:
        for t, k in ((0.82, 0.95), (0.93, 0.78), (0.99, 0.48), (1.02, 0.12)):
            secs.append((a + d * L * t, u, v, ht * k, hw * k, 2.6))
        P.loft(secs, mat, n=n, cap0=True, cap1=True)
    else:
        secs.append((b + d * 0.01, u, v, ht * 0.95, hw * 0.95, 3.0))
        P.loft(secs, mat, n=n, cap0=True, cap1=True)

JOINTS = {}     # glove name -> list of {seg, name, parent, pivot, d, u} in Blender coords (before enlarge)
SEG_NAMES = {0: "Palm"}
for _fi in range(4):
    for _i in range(3): SEG_NAMES[1 + _fi * 3 + _i] = "F%d%d" % (_fi, _i)
SEG_NAMES[13], SEG_NAMES[14] = "T1", "T2"
def joint(P, seg_id, parent, s, hint=X):
    d = s[4].normalized(); u, v = frame_for(d, hint)
    JOINTS.setdefault(P.name, []).append({"seg": seg_id, "name": SEG_NAMES[seg_id], "parent": SEG_NAMES[parent],
                                          "pivot": list(s[0]), "d": list(d), "u": list(u)})
    P.seg = seg_id

def star2d(r_out, r_in, n=4, rot=0.0):
    pts = []
    for i in range(2 * n):
        r = r_out if i % 2 == 0 else r_in; a = rot + math.pi * i / n
        pts.append((math.cos(a) * r, math.sin(a) * r))
    return pts

# ------------------------------------------------------------------ materials (procedural, baked later)
def nodes(nt):
    N, L = nt.nodes, nt.links
    def n(kind, **inputs):
        x = N.new(kind)
        for k, v in inputs.items():
            if isinstance(v, bpy.types.NodeSocket): L.new(v, x.inputs[k])
            else: x.inputs[k].default_value = v
        return x
    return N, L, n

def pointiness(n, L, lo, hi):
    geo = n("ShaderNodeNewGeometry"); w = n("ShaderNodeMapRange", **{"From Min": lo, "From Max": hi})
    L.new(geo.outputs["Pointiness"], w.inputs["Value"]); return w.outputs["Result"]

def mix_rgb(n, L, fac, a, b, blend='MIX'):
    m = n("ShaderNodeMix"); m.data_type = 'RGBA'; m.blend_type = blend
    for k, v in (("A", a), ("B", b)):
        if isinstance(v, bpy.types.NodeSocket): L.new(v, m.inputs[k])
        else: m.inputs[k].default_value = tuple(v)[:3] + (1.0,)
    if isinstance(fac, bpy.types.NodeSocket): L.new(fac, m.inputs["Factor"])
    else: m.inputs["Factor"].default_value = fac
    return m.outputs["Result"]

def mat_fabric(nt):
    """Black woven combat-glove fabric: fine weave bump, matte, slightly lighter worn ridges."""
    N, L, n = nodes(nt); b = N["Principled BSDF"]; tc = n("ShaderNodeTexCoord")
    w1 = n("ShaderNodeTexWave", Scale=95.0, Distortion=0.6); w1.wave_type = 'BANDS'; w1.bands_direction = 'X'
    w2 = n("ShaderNodeTexWave", Scale=95.0, Distortion=0.6); w2.wave_type = 'BANDS'; w2.bands_direction = 'Z'
    L.new(tc.outputs["Object"], w1.inputs["Vector"]); L.new(tc.outputs["Object"], w2.inputs["Vector"])
    weave = n("ShaderNodeMath"); weave.operation = 'MAXIMUM'; L.new(w1.outputs["Fac"], weave.inputs[0]); L.new(w2.outputs["Fac"], weave.inputs[1])
    mott = n("ShaderNodeTexNoise", Scale=7.0, Detail=5.0); L.new(tc.outputs["Object"], mott.inputs["Vector"])
    wear = pointiness(n, L, 0.52, 0.62)
    col = mix_rgb(n, L, wear, (0.018, 0.018, 0.022, 1), (0.07, 0.07, 0.08, 1))
    sh = n("ShaderNodeMapRange", **{"To Min": 0.8, "To Max": 1.2}); L.new(mott.outputs["Fac"], sh.inputs["Value"])
    g = n("ShaderNodeCombineColor"); [L.new(sh.outputs["Result"], g.inputs[k]) for k in ("Red", "Green", "Blue")]
    L.new(mix_rgb(n, L, 1.0, col, g.outputs["Color"], 'MULTIPLY'), b.inputs["Base Color"])
    r = n("ShaderNodeMapRange", **{"To Min": 0.72, "To Max": 0.9}); L.new(weave.outputs["Value"], r.inputs["Value"]); L.new(r.outputs["Result"], b.inputs["Roughness"])
    b.inputs["Metallic"].default_value = 0.0
    bump = n("ShaderNodeBump", Strength=0.45, Distance=0.002); L.new(weave.outputs["Value"], bump.inputs["Height"]); L.new(bump.outputs["Normal"], b.inputs["Normal"])

def mat_plate(nt, base=(0.78, 0.79, 0.83), grime=(0.38, 0.39, 0.44), metal=0.35, rough=(0.22, 0.42)):
    """Lacquered armour plate: dirt gathers in the creases (low pointiness), edges catch light, faint brushed streaks."""
    N, L, n = nodes(nt); b = N["Principled BSDF"]; tc = n("ShaderNodeTexCoord")
    st = n("ShaderNodeMapping", Scale=(40.0, 40.0, 3.0)); L.new(tc.outputs["Object"], st.inputs["Vector"])
    nz = n("ShaderNodeTexNoise", Scale=2.0, Detail=8.0); L.new(st.outputs["Vector"], nz.inputs["Vector"])
    crease = pointiness(n, L, 0.42, 0.5)          # 0 in creases, 1 elsewhere
    edge = pointiness(n, L, 0.56, 0.66)
    c = mix_rgb(n, L, crease, grime, base)
    c = mix_rgb(n, L, edge, c, tuple(min(1, x * 1.18) for x in base[:3]) + (1,))
    sh = n("ShaderNodeMapRange", **{"To Min": 0.92, "To Max": 1.06}); L.new(nz.outputs["Fac"], sh.inputs["Value"])
    g = n("ShaderNodeCombineColor"); [L.new(sh.outputs["Result"], g.inputs[k]) for k in ("Red", "Green", "Blue")]
    L.new(mix_rgb(n, L, 1.0, c, g.outputs["Color"], 'MULTIPLY'), b.inputs["Base Color"])
    r = n("ShaderNodeMapRange", **{"To Min": rough[0], "To Max": rough[1]}); L.new(nz.outputs["Fac"], r.inputs["Value"]); L.new(r.outputs["Result"], b.inputs["Roughness"])
    b.inputs["Metallic"].default_value = metal
    bump = n("ShaderNodeBump", Strength=0.08, Distance=0.001); L.new(nz.outputs["Fac"], bump.inputs["Height"]); L.new(bump.outputs["Normal"], b.inputs["Normal"])

FLAME_IMG = os.path.join(TEX, "flame_mask.png")
def make_flame_mask():
    if not os.path.exists(FLAME_IMG):
        import subprocess; subprocess.run(["python", os.path.join(HERE, "flame_mask.py")], check=True)

def mat_red(nt):
    """Awakened red armour: deep lacquered crimson metal, flame-tongue relief (raised, brighter orange-red), worn edges."""
    mat_plate(nt, base=(0.62, 0.035, 0.02), grime=(0.16, 0.01, 0.008), metal=0.55, rough=(0.2, 0.34))
    N, L, n = nodes(nt); b = N["Principled BSDF"]; tc = n("ShaderNodeTexCoord")
    sep = n("ShaderNodeSeparateXYZ"); L.new(tc.outputs["Object"], sep.inputs["Vector"])
    u = n("ShaderNodeMapRange", **{"From Min": -0.6, "From Max": 0.6}); L.new(sep.outputs["Y"], u.inputs["Value"])
    v = n("ShaderNodeMapRange", **{"From Min": -1.2, "From Max": 1.2}); L.new(sep.outputs["Z"], v.inputs["Value"])
    cv = n("ShaderNodeCombineXYZ"); L.new(u.outputs["Result"], cv.inputs["X"]); L.new(v.outputs["Result"], cv.inputs["Y"])
    img = n("ShaderNodeTexImage"); img.image = bpy.data.images.load(FLAME_IMG); img.image.colorspace_settings.name = 'Non-Color'
    img.extension = 'CLIP'; L.new(cv.outputs["Vector"], img.inputs["Vector"])
    # only on the outer side (x < -0.05): the flames sit on the back of the hand and the outside of the bracer
    side = n("ShaderNodeMapRange", **{"From Min": -0.05, "From Max": -0.2}); L.new(sep.outputs["X"], side.inputs["Value"])
    fl = n("ShaderNodeMath"); fl.operation = 'MULTIPLY'; L.new(img.outputs["Color"], fl.inputs[0]); L.new(side.outputs["Result"], fl.inputs[1])
    prev = b.inputs["Base Color"].links[0].from_socket
    L.new(mix_rgb(n, L, fl.outputs["Value"], prev, (0.95, 0.22, 0.04, 1)), b.inputs["Base Color"])
    prevn = b.inputs["Normal"].links[0].from_node
    bump = n("ShaderNodeBump", Strength=0.9, Distance=0.01); L.new(fl.outputs["Value"], bump.inputs["Height"])
    L.new(prevn.outputs["Normal"], bump.inputs["Normal"]); L.new(bump.outputs["Normal"], b.inputs["Normal"])

def mat_steel(nt):
    N, L, n = nodes(nt); b = N["Principled BSDF"]; tc = n("ShaderNodeTexCoord")
    st = n("ShaderNodeMapping", Scale=(60.0, 60.0, 2.0)); L.new(tc.outputs["Object"], st.inputs["Vector"])
    nz = n("ShaderNodeTexNoise", Scale=1.5, Detail=10.0); L.new(st.outputs["Vector"], nz.inputs["Vector"])
    crease = pointiness(n, L, 0.42, 0.5); edge = pointiness(n, L, 0.56, 0.66)
    c = mix_rgb(n, L, crease, (0.2, 0.2, 0.22, 1), (0.55, 0.56, 0.6, 1))
    c = mix_rgb(n, L, edge, c, (0.78, 0.79, 0.83, 1))
    sh = n("ShaderNodeMapRange", **{"To Min": 0.85, "To Max": 1.1}); L.new(nz.outputs["Fac"], sh.inputs["Value"])
    g = n("ShaderNodeCombineColor"); [L.new(sh.outputs["Result"], g.inputs[k]) for k in ("Red", "Green", "Blue")]
    L.new(mix_rgb(n, L, 1.0, c, g.outputs["Color"], 'MULTIPLY'), b.inputs["Base Color"])
    r = n("ShaderNodeMapRange", **{"To Min": 0.18, "To Max": 0.36}); L.new(nz.outputs["Fac"], r.inputs["Value"]); L.new(r.outputs["Result"], b.inputs["Roughness"])
    b.inputs["Metallic"].default_value = 0.95
    bump = n("ShaderNodeBump", Strength=0.15, Distance=0.001); L.new(nz.outputs["Fac"], bump.inputs["Height"]); L.new(bump.outputs["Normal"], b.inputs["Normal"])

def mat_core(color, strength):
    def build(nt):
        N, L, n = nodes(nt); b = N["Principled BSDF"]
        b.inputs["Base Color"].default_value = color; b.inputs["Emission Color"].default_value = color
        b.inputs["Emission Strength"].default_value = strength; b.inputs["Roughness"].default_value = 0.1
    return build

make_flame_mask()
MATS, METAL = {}, {}
for name, build, met in (("Fabric", mat_fabric, 0.0), ("White", mat_plate, 0.35), ("Red", mat_red, 0.55), ("Steel", mat_steel, 0.95),
                         ("CoreBlue", mat_core((0.08, 0.25, 0.9, 1), 3.0), 0.0), ("CoreFlame", mat_core((1.0, 0.45, 0.06, 1), 6.0), 0.0)):
    m = bpy.data.materials.new(name); m.use_nodes = True; build(m.node_tree); MATS[name] = m; METAL[name] = met

# ------------------------------------------------------------------ builders
def glove_body(P, mat, s=1.0):
    """The hand under the armour: lofted from the wrist (z 0.06) to the knuckles, back flatter than the palm."""
    secs = []
    for z, hx, hy, cx in ((0.06, 0.19, 0.33, 0.0), (0.0, 0.2, 0.35, 0.0), (-0.12, 0.215, 0.4, 0.01), (-0.3, 0.215, 0.44, 0.02),
                          (-0.46, 0.2, 0.45, 0.02), (-0.56, 0.17, 0.43, 0.02), (-0.6, 0.12, 0.38, 0.02)):
        secs.append((Vector((cx, 0, z)), X, Y, hx * s, hy * s, 3.4))
    P.loft(secs, mat, n=36)
    # thumb mound (fabric) on the palm side
    P.loft([(Vector((0.04, 0.3, -0.08)), X, Y, 0.12 * s, 0.1 * s, 2.4), (Vector((0.1, 0.4, -0.2)), X, Y, 0.13 * s, 0.11 * s, 2.4),
            (Vector((0.15, 0.45, -0.3)), X, Y, 0.1 * s, 0.09 * s, 2.4)], mat, n=16)

def dial(P, centre, r_out, r_in, ring_mat, star_mat, stud_mat, core_part, core_mat, depth=0.05, studs=4, ticks=16):
    """Back-of-hand dial: a raised ring around a domed core lens with the four-point star on top. Normal = -X."""
    w, u, v = -X, Y, Z
    # ring (washer): outer wall + top + inner wall
    rings = []
    for (r, h) in ((r_out * 0.94, -0.02), (r_out, 0.0), (r_out, depth), (r_out * 0.96, depth * 1.25), (r_in * 1.04, depth * 1.25),
                   (r_in, depth), (r_in, 0.004)):
        rings.append((centre + w * h, u, v, r, r, 2.0))
    P.loft(rings, ring_mat, n=40, cap0=False, cap1=True)
    # core lens (separate Neon part), slightly domed
    # 2026-11-20: the dome used to reach depth*1.15 and poked through the star (base at depth*0.9) in Roblox.
    # It now tops out at depth*0.82, just under the star (matches the Studio fix: Core X *0.71, sunk 0.145 of its thickness).
    core_part.loft([(centre + w * 0.0, u, v, r_in * 1.01, r_in * 1.01, 2.0), (centre + w * depth * 0.55, u, v, r_in * 1.01, r_in * 1.01, 2.0),
                    (centre + w * depth * 0.74, u, v, r_in * 0.7, r_in * 0.7, 2.0), (centre + w * depth * 0.82, u, v, r_in * 0.25, r_in * 0.25, 2.0)],
                   core_mat, n=32)
    # the star sits over the lens on four thin spokes
    P.prism(star2d(r_in * 0.92, r_in * 0.26, 4, math.pi / 2), centre + w * depth * 0.9, u, v, w, depth * 0.55, star_mat, chamfer=0.006)
    # studs on the ring at the diagonals, tick blocks between
    for i in range(studs):
        a = math.pi / 4 + i * math.pi / 2
        c = centre + w * depth * 1.25 + (u * math.cos(a) + v * math.sin(a)) * (r_in + r_out) / 2
        P.sphere(c, (r_out - r_in) * 0.38, stud_mat, squash=(1, 1, 0.6), axes=(u, v, w), seg=10, ring=6)
    for i in range(ticks):
        a = i * 2 * math.pi / ticks
        if i % (ticks // studs) == ticks // studs // 2: continue
        rad = u * math.cos(a) + v * math.sin(a); tan = -u * math.sin(a) + v * math.cos(a)
        c = centre + w * (depth * 1.25 + 0.004) + rad * (r_in + r_out) / 2
        P.box(c, (rad, tan, w), ((r_out - r_in) * 0.28, 0.006, 0.006), stud_mat)

def cuff_ring(P, z0, z1, half, thick, mat, e=4.0, n=40, lip=0.0, flare=0.0):
    """Hollow band around the forearm (superellipse section, 1x1 forearm => half ~0.55)."""
    o0, o1 = half + flare, half
    secs = [(Vector((0, 0, z0)), X, Y, o0 - thick, o0 - thick, e), (Vector((0, 0, z0)), X, Y, o0 + lip, o0 + lip, e),
            (Vector((0, 0, z0 + 0.03)), X, Y, o0 + lip, o0 + lip, e), (Vector((0, 0, z0 + 0.04)), X, Y, o0, o0, e),
            (Vector((0, 0, z1 - 0.04)), X, Y, o1, o1, e), (Vector((0, 0, z1 - 0.03)), X, Y, o1 + lip, o1 + lip, e),
            (Vector((0, 0, z1)), X, Y, o1 + lip, o1 + lip, e), (Vector((0, 0, z1)), X, Y, o1 - thick, o1 - thick, e)]
    P.loft(secs, mat, n=n, cap0=False, cap1=False)
    # inner wall
    P.loft([(Vector((0, 0, z1)), X, Y, o1 - thick, o1 - thick, e), (Vector((0, 0, z0)), X, Y, o0 - thick, o0 - thick, e)], mat, n=n, cap0=False, cap1=False)

FACES = [(-X, Y), (X, -Y), (Y, X), (-Y, -X)]      # (outward normal, tangent) of the cuff's four flat sides
def on_face(half, k, t, z):
    nrm, tan = FACES[k]; return nrm * half + tan * t + Z * z, nrm, tan

def wrist_skirt(P, half, e, mat, z0=-0.06):
    """Close the forearm's open end: taper from the cuff's bottom edge in to a rounded wrist opening just larger than
    the glove's wrist (a blocky R15 forearm is a 1x1 box, so without this its flat end shows around the glove)."""
    P.loft([(Vector((0, 0, z0)), X, Y, half - 0.01, half - 0.01, e), (Vector((0, 0, z0 - 0.05)), X, Y, half - 0.08, half - 0.08, e),
            (Vector((0, 0, z0 - 0.12)), X, Y, 0.34, 0.46, 4.0), (Vector((0, 0, z0 - 0.17)), X, Y, 0.23, 0.37, 3.2),
            (Vector((0, 0, z0 - 0.15)), X, Y, 0.2, 0.33, 3.2)], mat, n=40, cap0=False, cap1=False)

def on_cuff(half, e, a, z, out=0.0):
    """Point and outward frame on a superellipse cuff surface at angle a, height z."""
    c, s = math.cos(a), math.sin(a)
    x, y = sup(c, s, e); p = Vector((x * half, y * half, z))
    # numeric normal
    x2, y2 = sup(math.cos(a + 0.01), math.sin(a + 0.01), e)
    t = Vector(((x2 - x) * half, (y2 - y) * half, 0)).normalized(); nrm = t.cross(Z).normalized()
    if nrm.dot(Vector((x, y, 0))) < 0: nrm = -nrm
    return p + nrm * out, nrm, t

# ------------------------------------------------------------------ BASE state (black glove, white plated fingers)
def build_base():
    G = Part("Base_Glove", ["Fabric", "White", "Steel"]); C = Part("Base_Core", ["CoreBlue"])
    glove_body(G, "Fabric")
    for fi, f in enumerate(FINGERS):
        segs = finger_segments(f)
        for i, s in enumerate(segs):
            joint(G, 1 + fi * 3 + i, 0 if i == 0 else fi * 3 + i, s)
            plated_segment(G, s, "White", last=(i == 2))
        # a fabric knuckle under the first plate
        G.seg = 0
        a = segs[0][0]
        G.sphere(a + Vector((0, 0, 0.0)), f[3] * 1.05, "Fabric", squash=(1.0, 1.0, 0.9), seg=12, ring=8)
    ts = thumb_segments()
    for i, s in enumerate(ts[1:]):
        joint(G, 13 + i, 0 if i == 0 else 13, s, hint=Vector((0.3, -1, 0)))
        plated_segment(G, s, "White", last=(i == 1), hint=Vector((0.3, -1, 0)))
    G.seg = 0
    dial(G, Vector((-0.215, 0.03, -0.28)), 0.25, 0.17, "White", "Steel", "Steel", C, "CoreBlue", depth=0.05)
    return G.finish(), C.finish()

def build_base_cuff():
    P = Part("Base_Cuff", ["White", "Steel", "Fabric"])
    half, e = 0.6, 8.0
    cuff_ring(P, -0.06, 0.34, half, 0.05, "White", e=e, lip=0.02, flare=0.015)
    # chevron studs on the four flat sides (raised V marks)
    for k in range(4):
      for tt in (-0.27, 0.0, 0.27):
        p, nrm, t = on_face(half + 0.005, k, tt, 0.14)
        for side in (-1, 1):
            d = (t * side * 0.55 + Z * 0.85).normalized()
            q = p + t * side * 0.028 + Z * 0.0
            P.box(q, (d, d.cross(nrm).normalized(), nrm), (0.055, 0.012, 0.012), "Steel", chamfer=0.004)
    # fabric sleeve visible above the band (inside, to hide the arm/glove seam)
    P.loft([(Vector((0, 0, -0.04)), X, Y, half - 0.04, half - 0.04, e), (Vector((0, 0, 0.36)), X, Y, half - 0.05, half - 0.05, e)], "Fabric", n=40, cap0=False, cap1=False)
    wrist_skirt(P, half, e, "Fabric")
    return P.finish()

# ------------------------------------------------------------------ AWAKENED state (red armour, steel, flame core)
def build_awakened():
    G = Part("Awk_Glove", ["Red", "Steel", "Fabric"]); C = Part("Awk_Core", ["CoreFlame"])
    glove_body(G, "Fabric")
    # red armour shell over the back of the hand: a thicker lofted plate on the -X half
    secs = []
    for z, hy, th in ((0.04, 0.37, 0.06), (-0.1, 0.43, 0.065), (-0.3, 0.47, 0.07), (-0.46, 0.48, 0.065), (-0.56, 0.45, 0.05)):
        secs.append((Vector((-0.2, 0, z)), X, Y, th, hy, 5.0))
    G.loft(secs, "Red", n=32)
    # palm plate (smaller)
    G.loft([(Vector((0.21, 0, -0.08)), X, Y, 0.03, 0.3, 5), (Vector((0.22, 0, -0.3)), X, Y, 0.035, 0.36, 5), (Vector((0.21, 0, -0.5)), X, Y, 0.03, 0.34, 5)], "Red", n=24)
    for fi, f in enumerate(FINGERS):
        segs = finger_segments(f)
        for i, s in enumerate(segs):
            joint(G, 1 + fi * 3 + i, 0 if i == 0 else fi * 3 + i, s)
            if i == 2: plated_segment(G, s, "Steel", last=True, plate=1.05)
            else: plated_segment(G, s, "Red", plate=1.08, lip=1.16)
        G.seg = 0
        G.sphere(segs[0][0], f[3] * 1.15, "Steel", squash=(1.0, 1.0, 0.85), seg=12, ring=8)        # steel knuckle caps
    ts = thumb_segments()
    joint(G, 13, 0, ts[1], hint=Vector((0.3, -1, 0)))
    plated_segment(G, ts[1], "Red", plate=1.08, lip=1.16, hint=Vector((0.3, -1, 0)))
    joint(G, 14, 13, ts[2], hint=Vector((0.3, -1, 0)))
    plated_segment(G, ts[2], "Steel", last=True, plate=1.05, hint=Vector((0.3, -1, 0)))
    G.seg = 0
    dial(G, Vector((-0.275, 0.03, -0.27)), 0.27, 0.18, "Steel", "Steel", "Red", C, "CoreFlame", depth=0.06, studs=4, ticks=20)
    return G.finish(), C.finish()

def build_awakened_cuff():
    P = Part("Awk_Cuff", ["Red", "Steel", "Fabric"]); C = Part("Awk_CuffCore", ["CoreFlame"])
    half, e = 0.6, 8.0
    # layered red bracer: three overlapping bands, each flaring toward the wrist
    cuff_ring(P, 0.24, 0.6, half + 0.03, 0.05, "Red", e=e, lip=0.015, flare=0.015)
    cuff_ring(P, 0.56, 0.86, half + 0.02, 0.05, "Red", e=e, lip=0.015, flare=0.015)
    cuff_ring(P, 0.82, 1.06, half + 0.01, 0.05, "Red", e=e, lip=0.02, flare=0.01)
    # steel wrist band with rivets
    cuff_ring(P, -0.06, 0.24, half + 0.04, 0.05, "Steel", e=e, lip=0.0, flare=0.0)
    for row, z in ((0, 0.05), (1, 0.15)):
        for k in range(4):
            for tt in (-0.36, -0.12, 0.12, 0.36):
                if k >= 2 and abs(tt) < 0.2: continue                    # leave room for the side domes
                p, nrm, t = on_face(half + 0.04, k, tt + (0.06 if row else -0.06), z)
                P.sphere(p, 0.022, "Steel", squash=(1, 1, 0.55), axes=(t, Z, nrm), seg=8, ring=5)
    # steel domes on both sides of the wrist (thumb side and little-finger side) with a flame core ring
    for k in (2, 3):
        p, nrm, t = on_face(half + 0.04, k, 0.0, 0.1)
        P.sphere(p, 0.15, "Steel", squash=(1, 1, 0.55), axes=(t, Z, nrm), seg=18, ring=10)
        C.loft([(p + nrm * 0.075, t, Z, 0.06, 0.06, 2), (p + nrm * 0.09, t, Z, 0.045, 0.045, 2)], "CoreFlame", n=16)
    P.loft([(Vector((0, 0, -0.04)), X, Y, half - 0.04, half - 0.04, e), (Vector((0, 0, 1.06)), X, Y, half - 0.05, half - 0.05, e)], "Fabric", n=40, cap0=False, cap1=False)
    wrist_skirt(P, half + 0.04, e, "Steel")
    return P.finish(), C.finish()

def enlarge(*obs):
    for o in obs:
        o.scale = (1.06, 1.08, 1.18)
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
base_glove, base_core = build_base()
base_cuff = build_base_cuff()
awk_glove, awk_core = build_awakened()
enlarge(base_glove, base_core, awk_glove, awk_core)
awk_cuff, awk_cuffcore = build_awakened_cuff()

# ================================================================== bake + mirror + export (skipped by preview.py)
def bake_object(ob, tag, res=1024):
    """Bake every material of ob into ONE atlas: Color (diffuse colour, metallic 0), Roughness, Normal, Metalness."""
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.use_denoising = False
    sc.render.bake.margin = 6
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(55), island_margin=0.003, scale_to_bounds=True)
    bpy.ops.object.mode_set(mode='OBJECT')
    mats = [s.material for s in ob.material_slots]
    out = {}
    for kind, btype, cs in (("Color", 'DIFFUSE', 'sRGB'), ("Roughness", 'ROUGHNESS', 'Non-Color'), ("Normal", 'NORMAL', 'Non-Color'), ("Metalness", 'EMIT', 'Non-Color')):
        img = bpy.data.images.new(f"{tag}_{kind}", res, res); img.colorspace_settings.name = cs
        restore = []
        for m in mats:
            N = m.node_tree.nodes; L = m.node_tree.links; pb = N["Principled BSDF"]
            node = N.new("ShaderNodeTexImage"); node.image = img; N.active = node; r = None
            if btype == 'DIFFUSE':
                r = ("met", pb.inputs["Metallic"].default_value); pb.inputs["Metallic"].default_value = 0.0
            if btype == 'EMIT':                    # metalness: temporarily output a constant emission of the material's metallic
                outn = N["Material Output"]; old = outn.inputs["Surface"].links[0].from_socket
                em = N.new("ShaderNodeEmission"); v = METAL[m.name]; em.inputs["Color"].default_value = (v, v, v, 1)
                L.new(em.outputs["Emission"], outn.inputs["Surface"]); r = ("emit", old, em)
            restore.append((m, node, r))
        kw = dict(type=btype)
        if btype == 'DIFFUSE': kw["pass_filter"] = {'COLOR'}
        bpy.ops.object.bake(**kw)
        for m, node, r in restore:
            N = m.node_tree.nodes
            if r and r[0] == "met": N["Principled BSDF"].inputs["Metallic"].default_value = r[1]
            if r and r[0] == "emit": m.node_tree.links.new(r[1], N["Material Output"].inputs["Surface"]); N.remove(r[2])
            N.remove(node)
        img.filepath_raw = os.path.join(TEX, f"{tag}_{kind}.png"); img.file_format = 'PNG'; img.save(); out[kind] = img
    # preview material from the baked maps only (what Roblox gets)
    f = bpy.data.materials.new(tag); f.use_nodes = True; ft = f.node_tree; fb = ft.nodes["Principled BSDF"]
    def tex(kind):
        n = ft.nodes.new("ShaderNodeTexImage"); n.image = out[kind]; return n
    ft.links.new(tex("Color").outputs["Color"], fb.inputs["Base Color"])
    ft.links.new(tex("Roughness").outputs["Color"], fb.inputs["Roughness"])
    ft.links.new(tex("Metalness").outputs["Color"], fb.inputs["Metallic"])
    nm = ft.nodes.new("ShaderNodeNormalMap"); ft.links.new(tex("Normal").outputs["Color"], nm.inputs["Color"]); ft.links.new(nm.outputs["Normal"], fb.inputs["Normal"])
    ob.data.materials.clear(); ob.data.materials.append(f)
    print("baked", tag)

def mirrored(ob, name):
    """Right-hand copy: mirror X (back of the hand faces +X on the right side), shares the UVs and maps."""
    c = ob.copy(); c.data = ob.data.copy(); c.name = name; bpy.context.scene.collection.objects.link(c)
    c.scale = (-1, 1, 1)
    bpy.ops.object.select_all(action='DESELECT'); c.select_set(True); bpy.context.view_layer.objects.active = c
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
    return c

def marker(name):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=0.02); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o

def export(objs, path):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_apply=True, export_image_format='NONE')

if not globals().get("PREVIEW"):
    bake_object(base_glove, "EG_BaseGlove"); bake_object(base_cuff, "EG_BaseCuff")
    bake_object(awk_glove, "EG_AwkGlove"); bake_object(awk_cuff, "EG_AwkCuff")
    import json
    S = Vector((1.06, 1.08, 1.18))                       # enlarge() scale, applied to the joints too
    def scaled(j):
        p = Vector(j["pivot"]) * S; d = (Vector(j["d"]) * S).normalized(); u = Vector(j["u"]) * S
        u = (u - d * u.dot(d)).normalized()
        return {"name": j["name"], "parent": j["parent"], "pivot": list(p), "d": list(d), "u": list(u)}
    def mirror_j(j):
        f = lambda v: [-v[0], v[1], v[2]]
        return {"name": j["name"], "parent": j["parent"], "pivot": f(j["pivot"]), "d": f(j["d"]), "u": f(j["u"])}
    def split(ob, base):
        """One object per finger segment (all keep the shared atlas UVs). Returns {segname: object}."""
        out = {}
        attr = ob.data.attributes["seg"]
        ids = sorted(set(v.value for v in attr.data))
        for sid in ids:
            c = ob.copy(); c.data = ob.data.copy(); bpy.context.scene.collection.objects.link(c)
            nm = base + "__" + SEG_NAMES[sid]; c.name = nm; c.data.name = nm
            bm = bmesh.new(); bm.from_mesh(c.data)
            lay = bm.faces.layers.int.get("seg")
            bmesh.ops.delete(bm, geom=[f for f in bm.faces if f[lay] != sid], context='FACES')
            bm.to_mesh(c.data); bm.free()
            out[SEG_NAMES[sid]] = c
        bpy.data.objects.remove(ob)
        return out
    def named(o, nm):
        o.name = nm; o.data.name = nm; return o
    rig = {}
    pieces = []
    for glove, core, cuff, extra, pre in ((base_glove, base_core, base_cuff, None, "Base"), (awk_glove, awk_core, awk_cuff, awk_cuffcore, "Awk")):
        js = [scaled(j) for j in JOINTS[glove.name]]
        parts = split(glove, pre + "Glove_L")
        L = list(parts.values()) + [named(core, pre + "Core_L"), named(cuff, pre + "Cuff_L")] + ([named(extra, pre + "CuffCore_L")] if extra else [])
        for o in L:
            pieces.append(o)
            r = mirrored(o, o.name.replace("_L", "_R")); r.data.name = r.name; pieces.append(r)
        rig[pre + "_L"] = js; rig[pre + "_R"] = [mirror_j(j) for j in js]
    json.dump(rig, open(os.path.join(HERE, "gauntlet_joints.json"), "w"), indent=1)
    wrist = marker("Wrist")
    allp = pieces + [wrist]
    export(allp, os.path.join(HERE, "EmberGauntlets_roblox.glb"))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "EmberGauntlets.blend"))
    print("exported")
