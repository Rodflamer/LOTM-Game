# A blocky R15 Roblox character wearing the Ember Gauntlets, mounted with the SAME maths as EmberGauntletsServer
# (glove uniform scale min(arm X, Z, 0.8 * arm Y); cuff per-axis to the forearm, awakened cuff height <= arm Y / 1.12).
#   blender -b EmberGauntlets.blend -P render_character.py
# Blender axes = Roblox (X right, Z up, character faces +Y): the gauntlet design frame matches the left hand directly.
import bpy, bmesh, os, math, sys
from mathutils import Vector
HERO = "--" in sys.argv and "hero" in sys.argv[sys.argv.index("--") + 1:]
HERE = os.path.dirname(bpy.data.filepath)
OUT = os.path.join(HERE, "character"); os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene
src = {o.name: o for o in sc.objects if o.type == 'MESH'}
for o in src.values(): o.hide_render = True

def mat(name, rgb, rough=0.5, metal=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = rgb + (1,); b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal
    return m
SKIN = mat("Skin", (0.62, 0.42, 0.3), 0.55)
SHIRT = mat("Shirt", (0.02, 0.02, 0.025), 0.7)
PANTS = mat("Pants", (0.035, 0.04, 0.06), 0.75)
SHOE = mat("Shoe", (0.012, 0.012, 0.014), 0.5)
HAIR = mat("Hair", (0.16, 0.08, 0.035), 0.6)
EYE = mat("Eye", (0.01, 0.01, 0.01), 0.3)

def block(name, size, centre, m, bevel=0.06):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
    if bevel: bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=3, affect='EDGES', profile=0.5)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    o = bpy.data.objects.new(name, me); o.location = centre; sc.collection.objects.link(o); me.materials.append(m)
    return o

# classic blocky R15 proportions (studs)
ARM = Vector((1.0, 1.0, 1.05))        # LowerArm X, Z(depth), Y(length) -> here (x, y, z)
def character(cx, state):
    parts = []
    parts.append(block("LowerLeg", (0.95, 0.95, 2.0), (cx - 0.5, 0, 1.0), PANTS, 0.04))
    parts.append(block("LowerLeg", (0.95, 0.95, 2.0), (cx + 0.5, 0, 1.0), PANTS, 0.04))
    parts.append(block("Foot", (0.97, 1.05, 0.3), (cx - 0.5, 0.04, 0.15), SHOE, 0.06))
    parts.append(block("Foot", (0.97, 1.05, 0.3), (cx + 0.5, 0.04, 0.15), SHOE, 0.06))
    parts.append(block("Torso", (2.0, 1.0, 2.0), (cx, 0, 3.0), SHIRT, 0.05))
    parts.append(block("Head", (1.2, 1.2, 1.2), (cx, 0, 4.62), SKIN, 0.22))
    parts.append(block("Hair", (1.28, 1.3, 0.42), (cx, -0.04, 5.12), HAIR, 0.15))
    for ex in (-0.24, 0.24):                                       # eyes on the face (+Y)
        parts.append(block("Eye", (0.13, 0.04, 0.2), (cx + ex, 0.61, 4.72), EYE, 0.02))
    parts.append(block("Mouth", (0.3, 0.04, 0.05), (cx, 0.61, 4.36), EYE, 0.01))
    for side in (-1, 1):
        ax = cx + side * 1.5
        parts.append(block("UpperArm", (1.0, 1.0, 1.17), (ax, 0, 3.415), SHIRT, 0.05))
        parts.append(block("LowerArm", (0.98, 0.98, 1.05), (ax, 0, 2.305), SKIN, 0.04))
    # gauntlets (the real Hand is hidden in game)
    s = min(ARM.x, ARM.y, ARM.z * 0.8)
    pre = "Base" if state == "base" else "Awk"
    for side, suf in ((-1, "_L"), (1, "_R")):
        wrist = Vector((cx + side * 1.5, 0, 1.78))
        for key in ("Glove", "Core", "Cuff", "CuffCore"):
            name = pre + key + suf
            if name not in src: continue
            o = src[name].copy(); sc.collection.objects.link(o); o.hide_render = False
            if "Cuff" in key:
                ys = (ARM.x + ARM.y) / 2
                if pre == "Awk": ys = min(ys, ARM.z / 1.12)
                o.scale = (ARM.x, ARM.y, ys)
            else:
                o.scale = (s, s, s)
            o.location = wrist
            parts.append(o)
    if HERO:   # right arm punches forward, back of the hand (the dial) facing up
        piv = bpy.data.objects.new("Shoulder", None); piv.location = (cx + 1.5, 0, 3.8); sc.collection.objects.link(piv)
        bpy.context.view_layer.update()
        for o in parts:
            if o.location.x > cx + 1.0 and o.location.z < 4.2 and o.name.split(".")[0] not in ("Torso",):
                if o.type == 'MESH' and (o.name.startswith(("UpperArm", "LowerArm")) or o.name.endswith(("_R")) or "_R." in o.name):
                    o.parent = piv; o.matrix_parent_inverse = piv.matrix_world.inverted()
        piv.rotation_mode = 'ZYX'; piv.rotation_euler = (math.radians(90), 0, math.radians(90))
    return parts

character(-2.6, "base")
character(2.6, "awakened")

sc.render.engine = 'CYCLES'; sc.cycles.samples = 96; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'Standard'
sc.render.film_transparent = False
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.09, 0.09, 0.11, 1); w.node_tree.nodes["Background"].inputs["Strength"].default_value = 1.0
# ground
g = block("Ground", (30, 30, 0.2), (0, 0, -0.1), mat("Ground", (0.13, 0.13, 0.15), 0.8), 0)
for name, loc, energy, size in (("Key", (-5, 7, 9), 2600, 6), ("Rim", (6, -6, 6), 1500, 4), ("Fill", (6, 8, 2), 700, 6)):
    ld = bpy.data.lights.new(name, 'AREA'); ld.energy = energy; ld.size = size
    lo = bpy.data.objects.new(name, ld); lo.location = loc; sc.collection.objects.link(lo)
    lo.rotation_euler = (Vector((0, 0, 2.5)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
cd = bpy.data.cameras.new("Cam"); cam = bpy.data.objects.new("Cam", cd); sc.collection.objects.link(cam); sc.camera = cam
def shot(name, loc, at, lens, res=(1600, 1000)):
    sc.render.resolution_x, sc.render.resolution_y = res
    cam.location = loc; cd.lens = lens
    cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(OUT, name + ".png"); bpy.ops.render.render(write_still=True)
if HERO:
    shot("hero_34", (7.5, 13, 5.2), (0, 1.5, 3.0), 45)
    shot("hero_close_base", (-0.4, 7.2, 5.4), (-1.1, 3.3, 3.75), 50, (1200, 1000))
    shot("hero_close_awk", (4.8, 7.2, 5.4), (4.1, 3.3, 3.75), 50, (1200, 1000))
    raise SystemExit
shot("pair_front", (0, 15, 3.6), (0, 0, 2.6), 50)
shot("pair_34", (-9, 12, 4.5), (0, 0, 2.5), 50)
shot("base_hands", (-5.4, 4.2, 2.2), (-3.4, 0, 1.4), 50, (1200, 1000))
shot("awk_hands", (5.4, 4.2, 2.2), (3.4, 0, 1.4), 50, (1200, 1000))
shot("pair_back", (0, -15, 3.6), (0, 0, 2.6), 50)
print("done")
