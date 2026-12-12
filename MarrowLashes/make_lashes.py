"""Marrow Lashes (original design). blender -b -P make_lashes.py -- [draft] [stills|clip|all]
Four muscular tendrils from a bone growth on the lumbar spine: wine-black muscle strands with magenta-crimson crests, smoke-grey rib lames
down the back of each one, glowing red veins in the grooves, a hooked bone sickle with a small spur at the tip.
Every tendril is one straight skinned mesh with 16 bones. Character front = +Y (Blender), studs."""
import bpy, bmesh, math, json, os, sys
from mathutils import Vector as V, Matrix as M, Quaternion as Q
HERE = os.path.dirname(os.path.abspath(__file__)); A = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
draft = "draft" in A; what = next((a for a in A if a in ("stills", "clip", "all")), "stills")
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; VL = bpy.context.view_layer
NB, RINGS, SIDES, STR = 16, 64, 20, 5
def smooth(a, c, x): x = max(0, min(1, (x - a) / (c - a))); return x * x * (3 - 2 * x)

# ---------------------------------------------------------------- materials
def node(nt, t, **kw):
    n = nt.nodes.new(t)
    for k, v in kw.items(): setattr(n, k, v)
    return n
def muscle():
    m = bpy.data.materials.new("Muscle"); m.use_nodes = True; nt = m.node_tree; L = nt.links; bs = nt.nodes["Principled BSDF"]
    at = node(nt, "ShaderNodeAttribute", attribute_name="mask"); sp = node(nt, "ShaderNodeSeparateColor"); L.new(at.outputs["Color"], sp.inputs[0])
    uv = node(nt, "ShaderNodeUVMap"); mp = node(nt, "ShaderNodeMapping"); mp.inputs["Scale"].default_value = (46, 5, 1); L.new(uv.outputs[0], mp.inputs[0])
    nz = node(nt, "ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 1.0; nz.inputs["Detail"].default_value = 6; nz.inputs["Distortion"].default_value = .4; L.new(mp.outputs[0], nz.inputs["Vector"])
    rp = node(nt, "ShaderNodeValToRGB"); e = rp.color_ramp.elements
    e[0].position, e[0].color = .30, (.004, .0008, .0016, 1); e[1].position, e[1].color = .72, (.042, .0025, .009, 1); L.new(nz.outputs["Fac"], rp.inputs[0])
    tip = node(nt, "ShaderNodeMix", data_type="RGBA"); tip.inputs["B"].default_value = (.035, .0018, .010, 1); cr = node(nt, "ShaderNodeMix", data_type="RGBA"); cr.inputs["B"].default_value = (.30, .006, .075, 1); L.new(rp.outputs[0], cr.inputs["A"])
    cm = node(nt, "ShaderNodeMath", operation="MULTIPLY"); L.new(sp.outputs[2], cm.inputs[0]); cn = node(nt, "ShaderNodeMath", operation="MULTIPLY_ADD"); cn.inputs[1].default_value = 1.1; cn.inputs[2].default_value = .25; L.new(nz.outputs["Fac"], cn.inputs[0]); L.new(cn.outputs[0], cm.inputs[1])
    c2 = node(nt, "ShaderNodeValToRGB"); c2.color_ramp.elements[0].position = .30; c2.color_ramp.elements[1].position = .82; L.new(cm.outputs[0], c2.inputs[0]); L.new(c2.outputs[0], cr.inputs["Factor"])
    L.new(cr.outputs["Result"], tip.inputs["A"])
    mr = node(nt, "ShaderNodeMapRange"); mr.inputs["From Min"].default_value = .55; mr.inputs["From Max"].default_value = .95; L.new(sp.outputs[1], mr.inputs["Value"]); L.new(mr.outputs[0], tip.inputs["Factor"])
    L.new(tip.outputs["Result"], bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value = .26; bs.inputs["Coat Weight"].default_value = .6; bs.inputs["Coat Roughness"].default_value = .12
    bs.inputs["Subsurface Weight"].default_value = .08; bs.inputs["Subsurface Radius"].default_value = (.06, .04, .08)
    bp = node(nt, "ShaderNodeBump"); bp.inputs["Strength"].default_value = .55; bp.inputs["Distance"].default_value = .03; L.new(nz.outputs["Fac"], bp.inputs["Height"]); L.new(bp.outputs[0], bs.inputs["Normal"])
    # nerves: thin, broken, pulsing along the length
    n2 = node(nt, "ShaderNodeTexNoise"); n2.inputs["Scale"].default_value = 1; m2 = node(nt, "ShaderNodeMapping"); m2.inputs["Scale"].default_value = (9, 11, 1); L.new(uv.outputs[0], m2.inputs[0]); L.new(m2.outputs[0], n2.inputs["Vector"])
    pw = node(nt, "ShaderNodeMath", operation="POWER"); pw.inputs[1].default_value = 2.6; L.new(sp.outputs[0], pw.inputs[0]); na = node(nt, "ShaderNodeMath", operation="MULTIPLY_ADD"); na.inputs[1].default_value = .8; na.inputs[2].default_value = .5; L.new(n2.outputs["Fac"], na.inputs[0]); th = node(nt, "ShaderNodeMath", operation="MULTIPLY"); L.new(pw.outputs[0], th.inputs[0]); L.new(na.outputs[0], th.inputs[1])
    r2 = node(nt, "ShaderNodeValToRGB"); e = r2.color_ramp.elements; e[0].position = .46; e[1].position = .62; L.new(th.outputs[0], r2.inputs[0])
    ph = node(nt, "ShaderNodeValue"); ph.name = "phase"; ph.outputs[0].default_value = 0
    k = node(nt, "ShaderNodeMath", operation="MULTIPLY_ADD"); k.inputs[1].default_value = -13; L.new(sp.outputs[1], k.inputs[0]); L.new(ph.outputs[0], k.inputs[2])
    sn = node(nt, "ShaderNodeMath", operation="SINE"); L.new(k.outputs[0], sn.inputs[0])
    pu = node(nt, "ShaderNodeMapRange"); pu.inputs["From Min"].default_value = -1; pu.inputs["To Min"].default_value = .35; pu.inputs["To Max"].default_value = 1.6; L.new(sn.outputs[0], pu.inputs["Value"])
    em = node(nt, "ShaderNodeMath", operation="MULTIPLY"); L.new(r2.outputs[0], em.inputs[0]); L.new(pu.outputs[0], em.inputs[1])
    bs.inputs["Emission Color"].default_value = (1.0, .006, .022, 1); L.new(em.outputs[0], bs.inputs["Emission Strength"]); return m
def bone():
    m = bpy.data.materials.new("Bone"); m.use_nodes = True; nt = m.node_tree; L = nt.links; bs = nt.nodes["Principled BSDF"]
    tc = node(nt, "ShaderNodeTexCoord"); nz = node(nt, "ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 9; nz.inputs["Detail"].default_value = 9; L.new(tc.outputs["Object"], nz.inputs["Vector"])
    rp = node(nt, "ShaderNodeValToRGB"); e = rp.color_ramp.elements; e[0].position, e[0].color = .34, (.075, .075, .085, 1); e[1].position, e[1].color = .66, (.36, .345, .33, 1); L.new(nz.outputs["Fac"], rp.inputs[0])
    bv = node(nt, "ShaderNodeBevel"); bv.samples = 6; bv.inputs["Radius"].default_value = .03; g = node(nt, "ShaderNodeNewGeometry"); d = node(nt, "ShaderNodeVectorMath", operation="DOT_PRODUCT"); L.new(bv.outputs[0], d.inputs[0]); L.new(g.outputs["Normal"], d.inputs[1])
    r2 = node(nt, "ShaderNodeValToRGB"); r2.color_ramp.elements[0].position = .90; r2.color_ramp.elements[1].position = .985; L.new(d.outputs["Value"], r2.inputs[0])
    mx = node(nt, "ShaderNodeMix", data_type="RGBA"); mx.inputs["A"].default_value = (.52, .50, .46, 1); L.new(rp.outputs[0], mx.inputs["B"]); L.new(r2.outputs[0], mx.inputs["Factor"]); L.new(mx.outputs["Result"], bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value = .42; bp = node(nt, "ShaderNodeBump"); bp.inputs["Strength"].default_value = .4; bp.inputs["Distance"].default_value = .02; L.new(nz.outputs["Fac"], bp.inputs["Height"]); L.new(bp.outputs[0], bs.inputs["Normal"]); return m
def plain(n, c, r=.6, emit=0):
    m = bpy.data.materials.new(n); m.use_nodes = True; bs = m.node_tree.nodes["Principled BSDF"]; bs.inputs["Base Color"].default_value = (*c, 1); bs.inputs["Roughness"].default_value = r
    if emit: bs.inputs["Emission Color"].default_value = (*c, 1); bs.inputs["Emission Strength"].default_value = emit
    return m
MUS, BON = muscle(), bone(); SKIN, CLOTH, PANTS, EYE = plain("Skin", (.40, .30, .24)), plain("Cloth", (.055, .06, .07), .8), plain("Pants", (.035, .037, .045), .85), plain("Eye", (.02, .02, .025))

# ---------------------------------------------------------------- one tendril, straight along +Z, back (dorsal) = +X
def radius(s, r):                                      # thick root, a muscle belly, long taper
    return r * (.78 + .34 * smooth(0, .12, s) * (1 - smooth(.12, .5, s)) + .12 * math.sin(min(s, .6) / .6 * math.pi)) * (1 - .78 * smooth(.38, 1, s) ** 1.35)
def tendril(name, L, R, twist):
    bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); cl = bm.verts.layers.float_color.new("mask"); sl = bm.verts.layers.float.new("s"); rl = bm.verts.layers.float.new("rigid")
    rows = []
    for i in range(RINGS + 1):
        s = i / RINGS; rr = radius(s, R); row = []
        for j in range(SIDES):
            a = 2 * math.pi * j / SIDES; c = math.cos(STR * a); tw = twist * s
            swell = 1 + .06 * math.sin(s * 34 + (j // 4) * 1.7) * (1 - s)                       # uneven bundles, not a smooth tube
            q = rr * (1 + .13 * (c - .25)) * swell
            v = bm.verts.new((q * math.cos(a + tw) * 1.0, q * math.sin(a + tw) * .86, s * L))
            v[cl] = (max(0, -c) ** 2, s, max(0, c), 1); v[sl] = s; row.append(v)
        rows.append(row)
    for i in range(RINGS):
        for j in range(SIDES):
            k = (j + 1) % SIDES; f = bm.faces.new((rows[i][j], rows[i][k], rows[i + 1][k], rows[i + 1][j])); f.smooth = True
            for lp, (u, w) in zip(f.loops, ((j, i), (j + 1, i), (j + 1, i + 1), (j, i + 1))): lp[uvl].uv = (u / SIDES, w / RINGS * 4)
    for row, sgn in ((rows[0], -1), (rows[-1], 1)): bm.faces.new(row if sgn > 0 else row[::-1])
    def solid(rings, s, cap=True):
        vs = [[bm.verts.new(p) for p in r] for r in rings]
        for r in vs:
            for v in r: v[cl] = (0, s, 0, 1); v[sl] = s; v[rl] = 1
        n = len(vs[0]); fs = []
        for a, b_ in zip(vs, vs[1:]):
            for j in range(n): fs.append(bm.faces.new((a[j], a[(j + 1) % n], b_[(j + 1) % n], b_[j])))
        if cap: fs += [bm.faces.new(vs[0][::-1]), bm.faces.new(vs[-1])]
        for f in fs: f.material_index = 1; f.smooth = False
    # rib lames: separate saddles down the back, ribs reaching round the sides, a raked keel; gaps between them show the nerves
    N = 13
    for k in range(N):
        s = .045 + .86 * (k / (N - 1)) ** .94; rr = radius(s, R) * 1.17; ln = L * .030 * (1 - .35 * s)
        span = 1.18 - .25 * s; arc = [-span, -span * .62, -span * .25, 0, span * .25, span * .62, span]
        def ring(z, lift, inner, sc):
            pts = []
            for a in arc:
                keel = (1 - abs(a) / span) ** 2; q = rr + (lift * (.5 + keel * 1.2) if not inner else -.012)
                pts.append(V((q * math.cos(a * sc), q * math.sin(a * sc) * .86, s * L + z + (-.55 * ln * abs(a) / span))))
            return pts
        t = .055 * (1 - .5 * s)
        fr, mid, bk = ring(-ln, t * .5, 0, 1), ring(0, t, 0, 1), ring(ln * .9, t * .7, 0, .86)
        for r_ in (bk,): r_[3] += V((t * 1.7, 0, ln * .9))                                        # the keel rakes towards the tip
        inn = [ring(-ln, 0, 1, 1), ring(0, 0, 1, 1), ring(ln * .9, 0, 1, .86)]
        solid([fr + inn[0][::-1], mid + inn[1][::-1], bk + inn[2][::-1]], s)
    # sickle: a flat curved bone blade, hooked towards the belly, with one notch, and a small opposing spur
    r1 = radius(1, R); BL = .72 * (R / .3)
    def blade(prof, w0):
        rings = []
        for x, z, h, w in prof:
            rings.append([V((x + h, 0, L + z)), V((x, w * w0, L + z)), V((x - h, 0, L + z)), V((x, -w * w0, L + z))])
        solid(rings, 1)
    blade([(0, -.10 * BL, r1 * 1.0, 1), (.03 * BL, .05 * BL, r1 * 1.75, 1.0), (.05 * BL, .26 * BL, r1 * 1.55, .8), (.045 * BL, .36 * BL, r1 * 1.22, .7), (.02 * BL, .46 * BL, r1 * 1.30, .6), (-.07 * BL, .72 * BL, r1 * .9, .45), (-.22 * BL, .95 * BL, r1 * .42, .3), (-.40 * BL, 1.08 * BL, r1 * .04, .06)], r1 * .62)
    blade([(-r1 * .7, -.04 * BL, r1 * .42, 1), (-r1 * 1.7, .07 * BL, r1 * .30, .8), (-r1 * 2.5, .25 * BL, r1 * .03, .1)], r1 * .36)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); ss = [(v[sl], v[rl]) for v in bm.verts]; tris = sum(len(f.verts) - 2 for f in bm.faces)
    op = sum(1 for e in bm.edges if len(e.link_faces) != 2); bm.free()
    me.materials.append(MUS); me.materials.append(BON); o = bpy.data.objects.new(name, me); S.collection.objects.link(o)
    ad = bpy.data.armatures.new(name + "_Rig"); ar = bpy.data.objects.new(name + "_Rig", ad); S.collection.objects.link(ar); VL.objects.active = ar
    bpy.ops.object.mode_set(mode="EDIT"); prev = None
    for i in range(NB):
        e = ad.edit_bones.new("B%02d" % i); e.head, e.tail = (0, 0, L * i / NB), (0, 0, L * (i + 1) / NB); e.align_roll(V((1, 0, 0))); e.parent = prev; e.use_connect = prev is not None; prev = e
    bpy.ops.object.mode_set(mode="OBJECT"); vg = [o.vertex_groups.new(name="B%02d" % i) for i in range(NB)]
    for i, (s, rig) in enumerate(ss):
        x = max(0, min(NB - 1, s * NB - .5)); a = int(x); t = smooth(0, 1, x - a); c = min(a + 1, NB - 1)
        if rig and s < 1: a = c = int(round(x)); t = 0
        vg[a].add([i], 1 - t if c != a else 1, "REPLACE")
        if c != a and t > 0: vg[c].add([i], t, "REPLACE")
    md = o.modifiers.new("a", "ARMATURE"); md.object = ar; o.parent = ar
    print("LASH", name, "tris", tris, "open", op); return dict(o=o, ar=ar, L=L)

# ---------------------------------------------------------------- R15 player (measured rest sizes)
parts = json.load(open(os.path.join(HERE, "..", "Rigs", "r15_rest.json")))["parts"]
def rb(p): return V((p[0], -p[2], p[1]))
for n, p in parts.items():
    if n == "HumanoidRootPart": continue
    bpy.ops.mesh.primitive_cube_add(size=1, location=rb(p["pos"])); o = bpy.context.object; o.name = n
    o.scale = (p["size"][0], p["size"][2], p["size"][1]); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    m = o.modifiers.new("b", "BEVEL"); m.width = .22 if n == "Head" else .09; m.segments = 5
    for f in o.data.polygons: f.use_smooth = True
    o.data.materials.append(SKIN if n == "Head" or "Hand" in n or "LowerArm" in n else PANTS if "Leg" in n or "Foot" in n or n == "LowerTorso" else CLOTH)
hp, hs = rb(parts["Head"]["pos"]), parts["Head"]["size"]
for sx in (-.2, .2):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.075, segments=16, ring_count=8, location=hp + V((sx, hs[2] / 2 - .005, .06))); o = bpy.context.object; o.scale = (1, .25, 1.35); o.data.materials.append(EYE)
lt = parts["LowerTorso"]; LT = rb(lt["pos"]); BACK = LT.y - lt["size"][2] / 2; ut = parts["UpperTorso"]; WAIST = LT.z + lt["size"][1] / 2
FLOOR = min(rb(p["pos"]).z - p["size"][1] / 2 for p in parts.values())
# lumbar growth: a bone plate with a spine ridge and four sockets
bm = bmesh.new()
def lump(c, r, sc, seg=14):
    m_ = M.Translation(c) @ M.Diagonal((*sc, 1)); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=r, matrix=m_)
GZ = WAIST + .06
for k in range(6):                                                     # lumbar vertebrae with side processes and a back spur
    z = GZ + .50 - k * .20; q = 1 - abs(k - 2.5) * .09
    lump(V((0, BACK - .04, z)), .15 * q, (1.15, .75, .62))
    lump(V((0, BACK - .16, z - .05)), .10 * q, (.42, 1.25, .55))
    for sx in (-1, 1): lump(V((sx * .19 * q, BACK - .02, z + .02)), .12 * q, (1.35, .42, .40))
me = bpy.data.meshes.new("Spine"); bm.to_mesh(me); bm.free(); me.materials.append(BON); o = bpy.data.objects.new("Spine", me); S.collection.objects.link(o)
rm = o.modifiers.new("r", "REMESH"); rm.mode = "VOXEL"; rm.voxel_size = .022; sm = o.modifiers.new("s", "SMOOTH"); sm.iterations = 5; rm.use_smooth_shade = True
SOCK = {"UR": V((.36, BACK + .06, GZ + .26)), "UL": V((-.36, BACK + .06, GZ + .26)), "LR": V((.42, BACK + .06, GZ - .36)), "LL": V((-.42, BACK + .06, GZ - .36))}
for k, c in SOCK.items():
    up = k[0] == "U"; bpy.ops.mesh.primitive_torus_add(major_radius=.355 if up else .29, minor_radius=.065, major_segments=22, minor_segments=8, location=c + V((0, -.12, 0)))
    o = bpy.context.object; sx = 1 if k[1] == "R" else -1; o.rotation_euler = V((sx * .42, -.82, .34 if up else -.12)).to_track_quat("Z", "X").to_euler(); o.data.materials.append(BON)
    for f in o.data.polygons: f.use_smooth = True
T = {"UR": tendril("UR", 6.6, .40, 2.4), "UL": tendril("UL", 6.6, .40, -2.4), "LR": tendril("LR", 5.2, .32, -2.0), "LL": tendril("LL", 5.2, .32, 2.0)}

# ---------------------------------------------------------------- posing: directions along the length, integrated, so the length never changes
REST = {"UR": [(.45, -.85, .35), (.75, -.35, .75), (.75, .0, 1.0), (.55, .80, .80), (.25, 1.0, -.10), (.15, .60, -.90)],
        "LR": [(.60, -.80, -.10), (.95, -.35, .10), (1.0, .10, -.25), (.75, .45, -.75), (.35, .75, -.55), (.0, 1.0, .10)]}
STRIKE = {"UR": [(.40, -.85, .30), (.80, -.10, .75), (.30, .75, .60), (-.12, 1.0, .02), (-.10, 1.0, -.08), (-.10, 1.0, -.10)],
          "UL": [(.45, -.85, .40), (.75, -.50, .75), (.55, -.10, 1.0), (.0, .75, 1.0), (-.30, 1.0, .25), (-.2, .85, -.55)],
          "LR": [(.60, -.80, -.10), (1.0, -.1, .0), (.75, .70, -.1), (.1, 1.0, .05), (-.02, 1.0, .0), (.0, 1.0, .0)],
          "LL": [(.60, -.80, -.10), (1.0, -.35, .0), (1.0, .0, -.5), (.60, .20, -1.0), (.40, .30, -1.0), (.2, .7, -.4)]}
COIL = {"UR": [(.5, -.85, .2), (.75, -.55, .4), (.35, -.45, 1.0), (-.65, -.35, .85), (-.85, -.40, -.4), (.3, -.75, -.75)],
        "LR": [(.6, -.8, -.1), (.8, -.6, -.3), (.25, -.65, -.9), (-.8, -.5, -.3), (-.4, -.7, .75), (.7, -.5, .4)]}
def direction(ks, s):
    x = s * (len(ks) - 1); i = min(int(x), len(ks) - 2); t = x - i; P = [V(k).normalized() for k in ks]
    a, p, q, d = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
    return (.5 * ((2 * p) + (q - a) * t + (2 * a - 5 * p + 4 * q - d) * t * t + (3 * p - a - 3 * q + d) * t ** 3)).normalized()
def pose(keys, ph=0, amp=.0):
    for n, tn in T.items():
        sx = 1 if n[1] == "R" else -1; ks = keys.get(n) or keys[n[0] + "R"]; off = {"UR": 0, "UL": 1.9, "LR": 3.4, "LL": 5.0}[n]
        seg = tn["L"] / NB; pos = SOCK[n].copy(); prev = None; dors = V((0, 0, 1)) if True else None; mats = []
        for i in range(NB):
            s = (i + .5) / NB; d = direction(ks, s); d = V((d.x * sx, d.y, d.z))
            w = amp * smooth(0, .75, s)                                                           # the wave travels out to the tip, each joint late
            d = Q((0, 0, 1), w * math.sin(ph + off - s * 4.2)) @ d; d = Q((1, 0, 0), w * .7 * math.sin(ph * 1 + off * 1.3 - s * 4.8 + 1)) @ d
            d.normalize()
            dors = dors if prev is None else prev.rotation_difference(d) @ dors
            x = (dors - d * dors.dot(d)).normalized()                                            # dorsal side
            z = x.cross(d); mats.append((pos.copy(), x, d, z)); pos = pos + d * seg; prev = d; dors = x
        ar = tn["ar"]; r0 = ar.data.bones["B00"].matrix_local.to_3x3()
        for i, (p, x, d, z) in enumerate(mats):
            pb = ar.pose.bones["B%02d" % i]; rest = ar.data.bones[pb.name].matrix_local.to_3x3()
            F = M((x, d.cross(x), d)).transposed()                                                # mesh axes: X dorsal, Z along
            pb.matrix = M.Translation(p) @ (F @ rest).to_4x4(); VL.update()
        tn["tip"] = mats[-1][0]

# ---------------------------------------------------------------- scene
S.render.engine = "CYCLES"; S.cycles.samples = 24 if draft else 72; S.cycles.use_denoising = True
try:
    pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = "OPTIX"; pr.get_devices()
    for d in pr.devices: d.use = d.type == "OPTIX"
    S.cycles.device = "GPU"
except Exception as e: print(e)
S.render.resolution_x, S.render.resolution_y = (720, 720) if draft else (1300, 1300); S.view_settings.view_transform = "AgX"; S.view_settings.look = "AgX - Medium High Contrast"
w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.17, .19, .22, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .55
bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, FLOOR)); bpy.context.object.data.materials.append(plain("Floor", (.10, .105, .12), .9))
def light(loc, e, size, col=(1, 1, 1)):
    d = bpy.data.lights.new("l", "AREA"); d.energy = e; d.size = size; d.color = col; o = bpy.data.objects.new("l", d); S.collection.objects.link(o); o.location = loc; o.rotation_euler = (V((0, 0, 0)) - V(loc)).to_track_quat("-Z", "Y").to_euler()
light((6, 8, 8), 1100, 4, (1, .96, .9)); light((-8, 4, 5), 650, 5, (.8, .88, 1)); light((-4, -9, 6), 1200, 4, (.85, .9, 1)); light((7, -7, 3), 700, 3, (1, .9, .8))
cam = bpy.data.cameras.new("c"); C = bpy.data.objects.new("c", cam); S.collection.objects.link(C); S.camera = C
def shot(name, loc, tgt, lens):
    cam.lens = lens; C.location = loc; C.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler(); S.render.filepath = os.path.join(HERE, "renders", name + ".png"); bpy.ops.render.render(write_still=True); print("DONE", name)
MID = V((0, 0, .2)); g = V((0, BACK - .2, GZ))
if what in ("stills", "all"):
    pose(REST, 0, .10)
    tips = [tn["tip"].z for tn in T.values()]; print("LASH lowest joint", round(min(min(p.z for p in [tn["tip"]]) for tn in T.values()), 2), "floor", round(FLOOR, 2))
    shot("front", V((0, 16, 1.2)), MID + V((0, 0, .2)), 62); shot("back34", V((8, -12.5, 3.4)), MID + V((0, 0, .2)), 62); shot("side", V((16, .5, 1)), MID + V((0, 0, .3)), 62)
    shot("root", g + V((2.2, -5.6, 1.6)), g, 60); shot("tip", T["UR"]["tip"] + V((3.4, 1.4, .5)), T["UR"]["tip"] + V((0, .15, -.1)), 60); shot("surface", g + V((3.2, -3.0, 1.2)), g + V((1.15, -.6, .55)), 70)
    pose(STRIKE, 0, .03); shot("strike", V((11, 7, 3)), V((.2, 1.6, .2)), 50)
    pose(COIL, 0, .05); shot("coil", V((5.5, -13, 3)), MID, 62)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "MarrowLashes.blend"))
if what in ("clip", "all"):
    os.makedirs(os.path.join(HERE, "renders", "clip"), exist_ok=True); S.cycles.samples = 20; S.render.resolution_x = S.render.resolution_y = 560; N = 60
    for f in range(N):
        ph = 2 * math.pi * f / N; pose(REST, ph, .30); MUS.node_tree.nodes["phase"].outputs[0].default_value = ph * 2
        S.render.image_settings.file_format = "PNG"; shot("clip/f%03d" % f, V((8, -13, 3.4)), MID + V((0, 0, .3)), 50)
