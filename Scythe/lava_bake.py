# Lava-crack PBR bake (lesson from Mjolnir.blend: the detail and the glow live in baked texture maps).
# exec()'d by make_scythe_v5.py after the parts are joined by material. Needs bpy, math, OUT in scope.
#
#  1. Smart-UV-unwrap the part.
#  2. Give it a procedural material: black metal, glowing crimson cracks (Voronoi distance-to-edge, warped by
#     noise, masked into patches so the veins cluster), lighter worn edges (Pointiness), crack grooves (Bump).
#  3. Bake Colour / Emission / Roughness / Normal to 1024 px PNGs in Scythe/textures/.
#  4. Swap in an image-texture material built only from those maps: what Roblox will get as a SurfaceAppearance.
import os

def lava_bake(ob, tag, res=1024, seed=0.0, scale=7.0, width=0.045, patch_lo=0.42, patch_hi=0.62):
    tex_dir = OUT + "\\textures"; os.makedirs(tex_dir, exist_ok=True)
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.use_denoising = False
    sc.render.bake.margin = 6
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(55), island_margin=0.006, scale_to_bounds=True)
    bpy.ops.object.mode_set(mode='OBJECT')

    m = bpy.data.materials.new(tag + "_proc"); m.use_nodes = True; nt = m.node_tree; N = nt.nodes; L = nt.links
    bsdf = N["Principled BSDF"]
    tc = N.new("ShaderNodeTexCoord")
    mp = N.new("ShaderNodeMapping"); mp.inputs["Location"].default_value = (seed, seed * 0.7, seed * 1.3)
    L.new(tc.outputs["Object"], mp.inputs["Vector"])
    warp = N.new("ShaderNodeTexNoise"); warp.inputs["Scale"].default_value = scale * 0.6; warp.inputs["Detail"].default_value = 4
    L.new(mp.outputs["Vector"], warp.inputs["Vector"])
    mixv = N.new("ShaderNodeMix"); mixv.data_type = 'VECTOR'; mixv.inputs["Factor"].default_value = 0.22
    L.new(mp.outputs["Vector"], mixv.inputs["A"]); L.new(warp.outputs["Color"], mixv.inputs["B"])
    vor = N.new("ShaderNodeTexVoronoi"); vor.feature = 'DISTANCE_TO_EDGE'; vor.inputs["Scale"].default_value = scale
    L.new(mixv.outputs["Result"], vor.inputs["Vector"])
    crack = N.new("ShaderNodeMapRange"); crack.inputs["From Min"].default_value = 0.0; crack.inputs["From Max"].default_value = width
    crack.inputs["To Min"].default_value = 1.0; crack.inputs["To Max"].default_value = 0.0
    L.new(vor.outputs["Distance"], crack.inputs["Value"])
    # patches: the veins gather in some areas and fade in others (the reference is not cracked evenly)
    patch = N.new("ShaderNodeTexNoise"); patch.inputs["Scale"].default_value = scale * 0.18; patch.inputs["Detail"].default_value = 2
    L.new(mp.outputs["Vector"], patch.inputs["Vector"])
    pm = N.new("ShaderNodeMapRange"); pm.inputs["From Min"].default_value = patch_lo; pm.inputs["From Max"].default_value = patch_hi
    L.new(patch.outputs["Fac"], pm.inputs["Value"])
    lava = N.new("ShaderNodeMath"); lava.operation = 'MULTIPLY'; L.new(crack.outputs["Result"], lava.inputs[0]); L.new(pm.outputs["Result"], lava.inputs[1])
    # worn edges from curvature
    geo = N.new("ShaderNodeNewGeometry")
    wear = N.new("ShaderNodeMapRange"); wear.inputs["From Min"].default_value = 0.57; wear.inputs["From Max"].default_value = 0.68
    L.new(geo.outputs["Pointiness"], wear.inputs["Value"])
    # colour: black metal -> worn dark-crimson edges -> crimson cracks
    c1 = N.new("ShaderNodeMix"); c1.data_type = 'RGBA'
    c1.inputs["A"].default_value = (0.016, 0.011, 0.013, 1); c1.inputs["B"].default_value = (0.09, 0.02, 0.03, 1)
    L.new(wear.outputs["Result"], c1.inputs["Factor"])
    c2 = N.new("ShaderNodeMix"); c2.data_type = 'RGBA'; c2.inputs["B"].default_value = (0.55, 0.02, 0.07, 1)
    L.new(c1.outputs["Result"], c2.inputs["A"]); L.new(lava.outputs["Value"], c2.inputs["Factor"])
    L.new(c2.outputs["Result"], bsdf.inputs["Base Color"])
    # emission: the cracks glow
    em = N.new("ShaderNodeMix"); em.data_type = 'RGBA'; em.inputs["A"].default_value = (0, 0, 0, 1); em.inputs["B"].default_value = (1.0, 0.04, 0.14, 1)
    L.new(lava.outputs["Value"], em.inputs["Factor"]); L.new(em.outputs["Result"], bsdf.inputs["Emission Color"])
    bsdf.inputs["Emission Strength"].default_value = 1.0
    # roughness: glossy metal, rougher inside cracks, a little noise
    rn = N.new("ShaderNodeTexNoise"); rn.inputs["Scale"].default_value = scale * 3; L.new(mp.outputs["Vector"], rn.inputs["Vector"])
    r1 = N.new("ShaderNodeMapRange"); r1.inputs["To Min"].default_value = 0.22; r1.inputs["To Max"].default_value = 0.42
    L.new(rn.outputs["Fac"], r1.inputs["Value"])
    r2 = N.new("ShaderNodeMath"); r2.operation = 'MAXIMUM'; L.new(r1.outputs["Result"], r2.inputs[0])
    r3 = N.new("ShaderNodeMath"); r3.operation = 'MULTIPLY'; r3.inputs[1].default_value = 0.7; L.new(lava.outputs["Value"], r3.inputs[0])
    L.new(r3.outputs["Value"], r2.inputs[1]); L.new(r2.outputs["Value"], bsdf.inputs["Roughness"])
    bsdf.inputs["Metallic"].default_value = 0.85
    # normal: cracks cut in as grooves
    bump = N.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.55; bump.inputs["Distance"].default_value = 0.004
    inv = N.new("ShaderNodeMath"); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1.0; L.new(crack.outputs["Result"], inv.inputs[1])
    L.new(inv.outputs["Value"], bump.inputs["Height"]); L.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    ob.data.materials.clear(); ob.data.materials.append(m)

    maps = {}
    for kind, btype, cs in (("Color", 'DIFFUSE', 'sRGB'), ("Emission", 'EMIT', 'sRGB'), ("Roughness", 'ROUGHNESS', 'Non-Color'), ("Normal", 'NORMAL', 'Non-Color')):
        img = bpy.data.images.new(f"{tag}_{kind}", res, res); img.colorspace_settings.name = cs
        node = N.new("ShaderNodeTexImage"); node.image = img; N.active = node
        kw = dict(type=btype)
        if btype == 'DIFFUSE': kw["pass_filter"] = {'COLOR'}
        bpy.ops.object.bake(**kw)
        img.filepath_raw = f"{tex_dir}\\{tag}_{kind}.png"; img.file_format = 'PNG'; img.save()
        maps[kind] = img; N.remove(node)
    # final material made only from the baked maps
    f = bpy.data.materials.new(tag); f.use_nodes = True; ft = f.node_tree; fb = ft.nodes["Principled BSDF"]
    def tex(kind):
        n = ft.nodes.new("ShaderNodeTexImage"); n.image = maps[kind]; return n
    ft.links.new(tex("Color").outputs["Color"], fb.inputs["Base Color"])
    ft.links.new(tex("Roughness").outputs["Color"], fb.inputs["Roughness"])
    nm = ft.nodes.new("ShaderNodeNormalMap"); ft.links.new(tex("Normal").outputs["Color"], nm.inputs["Color"]); ft.links.new(nm.outputs["Normal"], fb.inputs["Normal"])
    ft.links.new(tex("Emission").outputs["Color"], fb.inputs["Emission Color"]); fb.inputs["Emission Strength"].default_value = 2.5
    fb.inputs["Metallic"].default_value = 0.85
    old = ob.data.materials[0]; ob.data.materials.clear(); ob.data.materials.append(f); f.name = tag
    sc.cycles.samples = 96; sc.cycles.use_denoising = True
    print("baked", tag, [m.filepath_raw for m in maps.values()])
