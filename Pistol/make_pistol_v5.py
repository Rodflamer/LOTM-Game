# Twin-barrel hand cannon v5 (2026-11-20) - v4 (the user's preferred design, sharp flat chamfers) upgraded with
# what the Crimson Reaper Scythe taught:
#   * TEXTURE BEATS FLAT COLOUR: every main part gets a procedural material baked to Color / Emission / Roughness /
#     Normal maps (what Roblox gets as a SurfaceAppearance):
#       Barrels  - brushed gunmetal, streaks running along the barrels, lighter worn edges
#       Frame    - dark worn metal, lighter edges, mottled roughness
#       Accent   - purple metal with glowing purple energy veins (the scythe's lava cracks, in purple)
#   * GLOWING INLAYS cut into the metal (the scythe's emissive band / lens): energy lines engraved along both sides of
#     both barrels, and a four-point-star sigil inlaid in the grip medallion.
#   * Keep the edges SHARP (flat chamfers) - the soft-bevel experiment (old v5) was rejected.
# This v5 replaces the old v5 experiment.
#   blender -b --factory-startup -P make_pistol_v5.py
import bpy, math, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = HERE

# ---------------------------------------------------------------- 1. the v4 geometry, unchanged
src = open(os.path.join(HERE, "make_pistol_v4.py"), encoding="utf-8").read()
src = src.split("K.flat_and_report(K.col)")[0]
exec(compile(src, "make_pistol_v4.py", "exec"))      # defines K, materials, BT, FT, and the objects

# ---------------------------------------------------------------- 2. engraved energy lines + medallion sigil
M_GLOW = K.mat("EnergyGlow", (0.45, 0.12, 0.9), 0.2, 0.3, emit=(0.62, 0.22, 1.0))
LINES = [(60, 222, 129), (462, 600, 131),            # upper barrel: before and after the cross (y = drawing units)
         (60, 222, 216), (462, 590, 216)]            # lower barrel
GW, GD = 3.4, 0.013                                   # groove width (units) and depth (studs)
cutters, inlays = [], []
for x0, x1, y in LINES:
    for side in (1, -1):
        t_out = side * (BT + 0.1); t_in = side * (BT - GD)
        cutters.append(K.box("g", x0, y - GW / 2, x1, y + GW / 2, min(t_in, t_out), max(t_in, t_out)))
        a, b = side * (BT - GD), side * (BT - 0.004)
        inlays.append(K.box("line", x0 + 2, y - GW / 2 + 0.6, x1 - 2, y + GW / 2 - 0.6, min(a, b), max(a, b), M_GLOW))
barrels = bpy.data.objects["Barrels"]
K.cut(barrels, cutters)
lines = K.join("EnergyLines", inlays, M_GLOW)

# four-point star sigil in the medallion's inner recess, both sides
def star(cx, cy, r_out, r_in, n=4, rot=0.0):
    pts = []
    for i in range(2 * n):
        r = r_out if i % 2 == 0 else r_in
        a = rot + math.pi * i / n
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts
sig = K.prism("Sigil", star(722, 352, 13.5, 4.2, 4, math.pi / 2), FT + 0.036, FT + 0.047, M_GLOW)
ring = K.prism("SigilRing", [(722 + 11 * math.cos(a * math.pi / 24), 352 + 11 * math.sin(a * math.pi / 24)) for a in range(48)],
               FT + 0.036, FT + 0.041, M_GLOW)
K.cut(ring, [K.prism("ri", [(722 + 9.4 * math.cos(a * math.pi / 24), 352 + 9.4 * math.sin(a * math.pi / 24)) for a in range(48)],
                     FT + 0.02, FT + 0.06)])
sigil = K.mirror_y(K.join("Sigil", [sig, ring], M_GLOW))

# ---------------------------------------------------------------- 3. baked materials
def bake_part(ob, tag, build, res=1024, metallic=0.85, emit_strength=2.0):
    tex_dir = os.path.join(OUT, "textures"); os.makedirs(tex_dir, exist_ok=True)
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.use_denoising = False
    sc.render.bake.margin = 6
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(55), island_margin=0.004, scale_to_bounds=True)
    bpy.ops.object.mode_set(mode='OBJECT')
    m = bpy.data.materials.new(tag + "_proc"); m.use_nodes = True
    build(m.node_tree)
    ob.data.materials.clear(); ob.data.materials.append(m)
    N = m.node_tree.nodes; maps = {}
    for kind, btype, cs in (("Color", 'DIFFUSE', 'sRGB'), ("Emission", 'EMIT', 'sRGB'), ("Roughness", 'ROUGHNESS', 'Non-Color'), ("Normal", 'NORMAL', 'Non-Color')):
        img = bpy.data.images.new(f"{tag}_{kind}", res, res); img.colorspace_settings.name = cs
        node = N.new("ShaderNodeTexImage"); node.image = img; N.active = node
        kw = dict(type=btype)
        pb = N["Principled BSDF"]; met = pb.inputs["Metallic"].default_value
        if btype == 'DIFFUSE':                 # Cycles scales diffuse colour by (1 - metallic): bake it at metallic 0
            kw["pass_filter"] = {'COLOR'}; pb.inputs["Metallic"].default_value = 0.0
        bpy.ops.object.bake(**kw)
        pb.inputs["Metallic"].default_value = met
        img.filepath_raw = os.path.join(tex_dir, f"{tag}_{kind}.png"); img.file_format = 'PNG'; img.save()
        maps[kind] = img; N.remove(node)
    f = bpy.data.materials.new(tag); f.use_nodes = True; ft = f.node_tree; fb = ft.nodes["Principled BSDF"]
    def tex(kind):
        n = ft.nodes.new("ShaderNodeTexImage"); n.image = maps[kind]; return n
    ft.links.new(tex("Color").outputs["Color"], fb.inputs["Base Color"])
    ft.links.new(tex("Roughness").outputs["Color"], fb.inputs["Roughness"])
    nm = ft.nodes.new("ShaderNodeNormalMap"); ft.links.new(tex("Normal").outputs["Color"], nm.inputs["Color"]); ft.links.new(nm.outputs["Normal"], fb.inputs["Normal"])
    ft.links.new(tex("Emission").outputs["Color"], fb.inputs["Emission Color"]); fb.inputs["Emission Strength"].default_value = emit_strength
    fb.inputs["Metallic"].default_value = metallic
    ob.data.materials.clear(); ob.data.materials.append(f)
    print("baked", tag)

def nodes(nt):
    N, L = nt.nodes, nt.links
    def n(kind, **inputs):
        x = N.new(kind)
        for k, v in inputs.items():
            if isinstance(v, bpy.types.NodeSocket): L.new(v, x.inputs[k])
            else: x.inputs[k].default_value = v
        return x
    return N, L, n

def wear_mask(n, L, lo=0.56, hi=0.66):
    geo = n("ShaderNodeNewGeometry")
    w = n("ShaderNodeMapRange", **{"From Min": lo, "From Max": hi})
    L.new(geo.outputs["Pointiness"], w.inputs["Value"])
    return w.outputs["Result"]

def brushed_gunmetal(nt):
    N, L, n = nodes(nt); bsdf = N["Principled BSDF"]
    tc = n("ShaderNodeTexCoord")
    st = n("ShaderNodeMapping", Scale=(1.5, 120.0, 120.0))           # streaks run along X (the barrels)
    L.new(tc.outputs["Object"], st.inputs["Vector"])
    nz = n("ShaderNodeTexNoise", Scale=1.0, Detail=10.0, Roughness=0.6); L.new(st.outputs["Vector"], nz.inputs["Vector"])
    streak = n("ShaderNodeMapRange", **{"From Min": 0.35, "From Max": 0.65}); L.new(nz.outputs["Fac"], streak.inputs["Value"])
    scratch_m = n("ShaderNodeMapping", Scale=(6.0, 6.0, 6.0)); L.new(tc.outputs["Object"], scratch_m.inputs["Vector"])
    vs = n("ShaderNodeTexVoronoi", Scale=18.0); vs.feature = 'DISTANCE_TO_EDGE'; L.new(scratch_m.outputs["Vector"], vs.inputs["Vector"])
    scr = n("ShaderNodeMapRange", **{"From Min": 0.0, "From Max": 0.012, "To Min": 0.35, "To Max": 0.0}); L.new(vs.outputs["Distance"], scr.inputs["Value"])
    wear = wear_mask(n, L)
    base = n("ShaderNodeMix"); base.data_type = 'RGBA'; base.inputs["A"].default_value = (0.17, 0.17, 0.185, 1); base.inputs["B"].default_value = (0.4, 0.4, 0.43, 1)
    L.new(wear, base.inputs["Factor"])
    sh = n("ShaderNodeMapRange", **{"To Min": 0.82, "To Max": 1.15}); L.new(streak.outputs["Result"], sh.inputs["Value"])
    g = n("ShaderNodeCombineColor"); [L.new(sh.outputs["Result"], g.inputs[k]) for k in ("Red", "Green", "Blue")]
    mul = n("ShaderNodeMix"); mul.data_type = 'RGBA'; mul.blend_type = 'MULTIPLY'; mul.inputs["Factor"].default_value = 1.0
    L.new(base.outputs["Result"], mul.inputs["A"]); L.new(g.outputs["Color"], mul.inputs["B"])
    lit = n("ShaderNodeMix"); lit.data_type = 'RGBA'; lit.blend_type = 'ADD'; lit.inputs["B"].default_value = (0.25, 0.25, 0.27, 1)
    L.new(scr.outputs["Result"], lit.inputs["Factor"]); L.new(mul.outputs["Result"], lit.inputs["A"])
    L.new(lit.outputs["Result"], bsdf.inputs["Base Color"])
    r = n("ShaderNodeMapRange", **{"To Min": 0.2, "To Max": 0.4}); L.new(streak.outputs["Result"], r.inputs["Value"])
    L.new(r.outputs["Result"], bsdf.inputs["Roughness"])
    bsdf.inputs["Metallic"].default_value = 0.9
    bump = n("ShaderNodeBump", Strength=0.25, Distance=0.001); L.new(streak.outputs["Result"], bump.inputs["Height"]); L.new(bump.outputs["Normal"], bsdf.inputs["Normal"])

def worn_black(nt):
    N, L, n = nodes(nt); bsdf = N["Principled BSDF"]
    tc = n("ShaderNodeTexCoord")
    mott = n("ShaderNodeTexNoise", Scale=9.0, Detail=6.0); L.new(tc.outputs["Object"], mott.inputs["Vector"])
    wear = wear_mask(n, L, 0.55, 0.64)
    col = n("ShaderNodeMix"); col.data_type = 'RGBA'; col.inputs["A"].default_value = (0.017, 0.017, 0.02, 1); col.inputs["B"].default_value = (0.13, 0.13, 0.15, 1)
    L.new(wear, col.inputs["Factor"]); L.new(col.outputs["Result"], bsdf.inputs["Base Color"])
    r = n("ShaderNodeMapRange", **{"To Min": 0.32, "To Max": 0.58}); L.new(mott.outputs["Fac"], r.inputs["Value"])
    r2 = n("ShaderNodeMath"); r2.operation = 'SUBTRACT'; L.new(r.outputs["Result"], r2.inputs[0])
    w2 = n("ShaderNodeMath"); w2.operation = 'MULTIPLY'; w2.inputs[1].default_value = 0.18; L.new(wear, w2.inputs[0]); L.new(w2.outputs["Value"], r2.inputs[1])
    L.new(r2.outputs["Value"], bsdf.inputs["Roughness"])
    bsdf.inputs["Metallic"].default_value = 0.55
    bump = n("ShaderNodeBump", Strength=0.12, Distance=0.002); L.new(mott.outputs["Fac"], bump.inputs["Height"]); L.new(bump.outputs["Normal"], bsdf.inputs["Normal"])

def purple_veins(nt, scale=6.0, width=0.022):
    N, L, n = nodes(nt); bsdf = N["Principled BSDF"]
    tc = n("ShaderNodeTexCoord")
    warp = n("ShaderNodeTexNoise", Scale=scale * 0.6, Detail=4.0); L.new(tc.outputs["Object"], warp.inputs["Vector"])
    mixv = n("ShaderNodeMix"); mixv.data_type = 'VECTOR'; mixv.inputs["Factor"].default_value = 0.22
    L.new(tc.outputs["Object"], mixv.inputs["A"]); L.new(warp.outputs["Color"], mixv.inputs["B"])
    vor = n("ShaderNodeTexVoronoi", Scale=scale); vor.feature = 'DISTANCE_TO_EDGE'; L.new(mixv.outputs["Result"], vor.inputs["Vector"])
    crack = n("ShaderNodeMapRange", **{"From Min": 0.0, "From Max": width, "To Min": 1.0, "To Max": 0.0}); L.new(vor.outputs["Distance"], crack.inputs["Value"])
    patch = n("ShaderNodeTexNoise", Scale=scale * 0.2, Detail=2.0); L.new(tc.outputs["Object"], patch.inputs["Vector"])
    pm = n("ShaderNodeMapRange", **{"From Min": 0.5, "From Max": 0.62}); L.new(patch.outputs["Fac"], pm.inputs["Value"])
    vein = n("ShaderNodeMath"); vein.operation = 'MULTIPLY'; L.new(crack.outputs["Result"], vein.inputs[0]); L.new(pm.outputs["Result"], vein.inputs[1])
    wear = wear_mask(n, L)
    c1 = n("ShaderNodeMix"); c1.data_type = 'RGBA'; c1.inputs["A"].default_value = (0.24, 0.045, 0.5, 1); c1.inputs["B"].default_value = (0.45, 0.2, 0.75, 1)
    L.new(wear, c1.inputs["Factor"])
    c2 = n("ShaderNodeMix"); c2.data_type = 'RGBA'; c2.inputs["B"].default_value = (0.62, 0.3, 1.0, 1)
    L.new(c1.outputs["Result"], c2.inputs["A"]); L.new(vein.outputs["Value"], c2.inputs["Factor"])
    L.new(c2.outputs["Result"], bsdf.inputs["Base Color"])
    em = n("ShaderNodeMix"); em.data_type = 'RGBA'; em.inputs["A"].default_value = (0, 0, 0, 1); em.inputs["B"].default_value = (0.55, 0.18, 1.0, 1)
    L.new(vein.outputs["Value"], em.inputs["Factor"]); L.new(em.outputs["Result"], bsdf.inputs["Emission Color"])
    bsdf.inputs["Emission Strength"].default_value = 1.0
    r = n("ShaderNodeMath"); r.operation = 'ADD'; r.inputs[0].default_value = 0.28
    rr = n("ShaderNodeMath"); rr.operation = 'MULTIPLY'; rr.inputs[1].default_value = 0.4; L.new(vein.outputs["Value"], rr.inputs[0]); L.new(rr.outputs["Value"], r.inputs[1])
    L.new(r.outputs["Value"], bsdf.inputs["Roughness"])
    bsdf.inputs["Metallic"].default_value = 0.6
    inv = n("ShaderNodeMath"); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1.0; L.new(crack.outputs["Result"], inv.inputs[1])
    bump = n("ShaderNodeBump", Strength=0.5, Distance=0.003); L.new(inv.outputs["Value"], bump.inputs["Height"]); L.new(bump.outputs["Normal"], bsdf.inputs["Normal"])

def rubber_grip(nt):
    """Black stippled polymer grip: fine stipple bump, slightly lighter worn checker edges, matte."""
    N, L, n = nodes(nt); bsdf = N["Principled BSDF"]
    tc = n("ShaderNodeTexCoord")
    stip = n("ShaderNodeTexVoronoi", Scale=260.0); L.new(tc.outputs["Object"], stip.inputs["Vector"])
    sp = n("ShaderNodeMapRange", **{"From Min": 0.0, "From Max": 0.6}); L.new(stip.outputs["Distance"], sp.inputs["Value"])
    mott = n("ShaderNodeTexNoise", Scale=14.0, Detail=4.0); L.new(tc.outputs["Object"], mott.inputs["Vector"])
    wear = wear_mask(n, L, 0.62, 0.75)
    col = n("ShaderNodeMix"); col.data_type = 'RGBA'; col.inputs["A"].default_value = (0.016, 0.015, 0.018, 1); col.inputs["B"].default_value = (0.055, 0.052, 0.06, 1)
    L.new(wear, col.inputs["Factor"])
    tint = n("ShaderNodeMix"); tint.data_type = 'RGBA'; tint.blend_type = 'MULTIPLY'; tint.inputs["Factor"].default_value = 1.0
    sh = n("ShaderNodeMapRange", **{"To Min": 0.85, "To Max": 1.15}); L.new(mott.outputs["Fac"], sh.inputs["Value"])
    g = n("ShaderNodeCombineColor"); [L.new(sh.outputs["Result"], g.inputs[k]) for k in ("Red", "Green", "Blue")]
    L.new(col.outputs["Result"], tint.inputs["A"]); L.new(g.outputs["Color"], tint.inputs["B"])
    L.new(tint.outputs["Result"], bsdf.inputs["Base Color"])
    r = n("ShaderNodeMapRange", **{"To Min": 0.7, "To Max": 0.9}); L.new(sp.outputs["Result"], r.inputs["Value"])
    L.new(r.outputs["Result"], bsdf.inputs["Roughness"])
    bsdf.inputs["Metallic"].default_value = 0.05
    bump = n("ShaderNodeBump", Strength=0.35, Distance=0.0015); L.new(sp.outputs["Result"], bump.inputs["Height"]); L.new(bump.outputs["Normal"], bsdf.inputs["Normal"])

K.flat_and_report(K.col)
bake_part(bpy.data.objects["Barrels"], "HC5_Barrels", brushed_gunmetal, metallic=0.9, emit_strength=0.0)
bake_part(bpy.data.objects["Frame"], "HC5_Frame", worn_black, metallic=0.55, emit_strength=0.0)
bake_part(bpy.data.objects["Accent"], "HC5_Accent", purple_veins, metallic=0.6, emit_strength=2.5)
bake_part(bpy.data.objects["GripPanels"], "HC5_Grip", rubber_grip, metallic=0.05, emit_strength=0.0)

# Roblox gets the maps as separate Image assets on SurfaceAppearances (GLB-embedded textures failed to upload as a
# TexturePack), so: constant metalness maps, and a texture-free GLB with the UVs.
for tag, met in (("HC5_Barrels", 0.9), ("HC5_Frame", 0.55), ("HC5_Accent", 0.6), ("HC5_Grip", 0.05)):
    im = bpy.data.images.new(tag + "_Metalness", 16, 16); v = met
    im.pixels = [v, v, v, 1.0] * 256
    im.filepath_raw = os.path.join(OUT, "textures", tag + "_Metalness.png"); im.file_format = 'PNG'; im.save()
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "PistolV5_roblox.glb"), export_format='GLB', export_apply=True,
                          export_image_format='NONE')

bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "PistolV5.glb"), export_format='GLB', export_apply=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "PistolV5.blend"))

shot = K.studio_lights_and_camera()
bpy.context.scene.cycles.samples = 96
shot(os.path.join(HERE, "v5_side.png"), (0.0, -9, 0.1), (0.0, 0, 0.1), 50)
shot(os.path.join(HERE, "v5_34.png"), (-4.2, -4.6, 2.4), (0.0, 0, 0.05), 50)
shot(os.path.join(HERE, "v5_rear.png"), (2.9, -2.3, 1.7), (1.25, 0, 0.6), 50)
shot(os.path.join(HERE, "v5_grip.png"), (2.9, -2.6, 0.0), (1.25, 0, -0.35), 50)
shot(os.path.join(HERE, "v5_muzzle.png"), (-2.9, -1.4, 1.0), (-1.6, 0, 0.7), 50)
shot(os.path.join(HERE, "v5_back.png"), (3.5, 1.4, 0.6), (1.3, 0, -0.1), 50)
shot(os.path.join(HERE, "v5_right.png"), (2.6, 4.4, 1.6), (0.3, 0, 0.3), 50)
print("done")
