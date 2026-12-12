# Blade metal texture (exec'd by make_scythe_v6.py; needs bpy, math, OUT in scope).
# The blade has real UVs from its construction: u = along the blade (0 root -> 1 tip), v = across (0 spine -> 1 edge).
# A procedural crimson-steel material is written in that UV space, then baked to Color / Emission / Roughness / Normal:
#   * colour graded dark at the spine -> crimson at the flat, bright at the edge band
#   * brushed-metal streaks running ALONG the blade (noise squashed across v), in colour, roughness and a faint bump
#   * the wavy hamon line (same waves as the geometry used in v4) separates the polished crimson from the glowing edge
#   * emission only in the edge band, strongest at the edge
import os

def _bake_maps(ob, m, tag, res, metallic, emit_strength):
    tex_dir = OUT + "\\textures"; os.makedirs(tex_dir, exist_ok=True)
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.use_denoising = False
    sc.render.bake.margin = 6
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    ob.data.materials.clear(); ob.data.materials.append(m)
    N = m.node_tree.nodes; maps = {}
    for kind, btype, cs in (("Color", 'DIFFUSE', 'sRGB'), ("Emission", 'EMIT', 'sRGB'), ("Roughness", 'ROUGHNESS', 'Non-Color'), ("Normal", 'NORMAL', 'Non-Color')):
        img = bpy.data.images.new(f"{tag}_{kind}", res, res); img.colorspace_settings.name = cs
        node = N.new("ShaderNodeTexImage"); node.image = img; N.active = node
        kw = dict(type=btype)
        if btype == 'DIFFUSE': kw["pass_filter"] = {'COLOR'}
        bpy.ops.object.bake(**kw)
        img.filepath_raw = f"{tex_dir}\\{tag}_{kind}.png"; img.file_format = 'PNG'; img.save()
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
    sc.cycles.samples = 96; sc.cycles.use_denoising = True
    print("baked", tag)

def metal_bake(ob, tag, res=1024):
    m = bpy.data.materials.new(tag + "_proc"); m.use_nodes = True; nt = m.node_tree; N = nt.nodes; L = nt.links
    bsdf = N["Principled BSDF"]
    tc = N.new("ShaderNodeTexCoord"); sep = N.new("ShaderNodeSeparateXYZ"); L.new(tc.outputs["UV"], sep.inputs["Vector"])
    u, v = sep.outputs["X"], sep.outputs["Y"]
    def math_node(op, a, b=None, c=None):
        n = N.new("ShaderNodeMath"); n.operation = op
        for i, x in enumerate((a, b, c)):
            if x is None: continue
            if isinstance(x, (int, float)): n.inputs[i].default_value = x
            else: L.new(x, n.inputs[i])
        return n.outputs["Value"]
    # hamon line h(u) = 0.70 + 0.045 sin(2pi 7u) + 0.02 sin(2pi 17u + 1.3)
    s1 = math_node('SINE', math_node('MULTIPLY', u, 2 * math.pi * 7.0))
    s2 = math_node('SINE', math_node('ADD', math_node('MULTIPLY', u, 2 * math.pi * 17.0), 1.3))
    h = math_node('ADD', math_node('ADD', math_node('MULTIPLY', s1, 0.025), math_node('MULTIPLY', s2, 0.012)), 0.87)
    dd = math_node('SUBTRACT', v, h)
    edge = N.new("ShaderNodeMapRange"); edge.interpolation_type = 'SMOOTHSTEP'
    edge.inputs["From Min"].default_value = -0.012; edge.inputs["From Max"].default_value = 0.018; L.new(dd, edge.inputs["Value"])
    # brushed streaks along the length
    cmb = N.new("ShaderNodeCombineXYZ"); L.new(math_node('MULTIPLY', u, 3.0), cmb.inputs["X"]); L.new(math_node('MULTIPLY', v, 150.0), cmb.inputs["Y"])
    nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 1.0; nz.inputs["Detail"].default_value = 10; nz.inputs["Roughness"].default_value = 0.6
    L.new(cmb.outputs["Vector"], nz.inputs["Vector"])
    streak = N.new("ShaderNodeMapRange"); streak.inputs["From Min"].default_value = 0.35; streak.inputs["From Max"].default_value = 0.65
    L.new(nz.outputs["Fac"], streak.inputs["Value"])
    # colour: spine -> flat gradient, then the bright edge band
    ramp = N.new("ShaderNodeValToRGB"); L.new(v, ramp.inputs["Fac"]); cr = ramp.color_ramp
    cr.elements[0].position = 0.0; cr.elements[0].color = (0.05, 0.004, 0.012, 1)
    cr.elements[1].position = 0.86; cr.elements[1].color = (0.62, 0.03, 0.1, 1)
    mid_el = cr.elements.new(0.5); mid_el.color = (0.26, 0.008, 0.04, 1)
    bright = N.new("ShaderNodeMix"); bright.data_type = 'RGBA'; bright.inputs["B"].default_value = (0.75, 0.1, 0.2, 1)
    L.new(ramp.outputs["Color"], bright.inputs["A"]); L.new(edge.outputs["Result"], bright.inputs["Factor"])
    shade = N.new("ShaderNodeMapRange"); shade.inputs["To Min"].default_value = 0.68; shade.inputs["To Max"].default_value = 1.3
    L.new(streak.outputs["Result"], shade.inputs["Value"])
    mul = N.new("ShaderNodeMix"); mul.data_type = 'RGBA'; mul.blend_type = 'MULTIPLY'; mul.inputs["Factor"].default_value = 1.0
    L.new(bright.outputs["Result"], mul.inputs["A"])
    gray = N.new("ShaderNodeCombineColor"); [L.new(shade.outputs["Result"], gray.inputs[k]) for k in ("Red", "Green", "Blue")]
    L.new(gray.outputs["Color"], mul.inputs["B"]); L.new(mul.outputs["Result"], bsdf.inputs["Base Color"])
    # roughness: polished, streaky; the edge band a touch glossier
    rgh = N.new("ShaderNodeMapRange"); rgh.inputs["To Min"].default_value = 0.12; rgh.inputs["To Max"].default_value = 0.34
    L.new(streak.outputs["Result"], rgh.inputs["Value"])
    L.new(math_node('SUBTRACT', rgh.outputs["Result"], math_node('MULTIPLY', edge.outputs["Result"], 0.06)), bsdf.inputs["Roughness"])
    bsdf.inputs["Metallic"].default_value = 0.92
    # emission: edge band, strongest at the edge
    ew = math_node('MULTIPLY', edge.outputs["Result"], math_node('POWER', v, 8.0))
    em = N.new("ShaderNodeMix"); em.data_type = 'RGBA'; em.inputs["A"].default_value = (0, 0, 0, 1); em.inputs["B"].default_value = (1.0, 0.05, 0.2, 1)
    L.new(ew, em.inputs["Factor"]); L.new(em.outputs["Result"], bsdf.inputs["Emission Color"]); bsdf.inputs["Emission Strength"].default_value = 1.0
    # faint bump from the streaks
    bump = N.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.25; bump.inputs["Distance"].default_value = 0.001
    L.new(streak.outputs["Result"], bump.inputs["Height"]); L.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    _bake_maps(ob, m, tag, res, metallic=0.92, emit_strength=0.9)
