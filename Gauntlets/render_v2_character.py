# v2 concept on a blocky R15 character (same mounting maths as the game) - wraps render_character.py.
#   blender -b v2_concept/XGloves_v2_concept.blend -P render_v2_character.py -- hero
import bpy, os, sys
HERE_G = os.path.dirname(os.path.abspath(__file__))
sc = bpy.context.scene
for o in list(sc.objects):
    if o.name.startswith("ArmProxy"): bpy.data.objects.remove(o)
ren = {"Base_Glove": "BaseGlove", "Base_Core": "BaseCore", "Base_Cuff": "BaseCuff", "Base_CuffCore": "BaseCuffCore",
       "Awk_Glove": "AwkGlove", "Awk_Core": "AwkCore", "Awk_Cuff": "AwkCuff", "Awk_CuffCore": "AwkCuffCore"}
for old, new in ren.items():
    o = sc.objects.get(old)
    if not o: continue
    o.location = (0, 0, 0); o.name = new + "_L"
    r = o.copy(); r.data = o.data.copy(); r.name = new + "_R"; sc.collection.objects.link(r)
    r.scale = (-1, 1, 1)
    bpy.ops.object.select_all(action='DESELECT'); r.select_set(True); bpy.context.view_layer.objects.active = r
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
for o in list(sc.objects):
    if o.type == 'LIGHT' or o.type == 'CAMERA': bpy.data.objects.remove(o)
src = open(os.path.join(HERE_G, "render_character.py"), encoding="utf-8").read()
# render_character keys on "Glove"/"Core"/"Cuff"/"CuffCore" names: BaseCuffCore is new in v2 (vents) - include it
exec(compile(src, "render_character.py", "exec"))
