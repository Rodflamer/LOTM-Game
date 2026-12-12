# Roblox versions of the v5 maps (2026-11-20): "its a gun so it should look metallic".
# Roblox metal needs full metalness, low roughness and a mid-grey colour map (metal colour = what it reflects);
# the Blender bakes were tuned for Cycles (metalness 0.55-0.9, roughness up to 0.6, dark albedo) and read as matte.
#   python make_roblox_maps.py   -> textures/RBX_*.png
import os
from PIL import Image, ImageEnhance
T = os.path.join(os.path.dirname(os.path.abspath(__file__)), "textures")
def scaled(src, dst, k, add=0):
    im = Image.open(os.path.join(T, src)).convert("RGB")
    im = im.point(lambda v: max(0, min(255, int(v * k + add))))
    im.save(os.path.join(T, dst))
scaled("HC5_Barrels_Color.png", "RBX_Barrels_Color.png", 1.15, 0)       # brushed steel, mid grey
scaled("HC5_Barrels_Roughness.png", "RBX_Barrels_Roughness.png", 0.6)  # ~0.12-0.24: polished, streaky
scaled("HC5_Frame_Color.png", "RBX_Frame_Color.png", 1.6, 8)            # dark blued steel
scaled("HC5_Frame_Roughness.png", "RBX_Frame_Roughness.png", 0.6)      # ~0.2-0.35
scaled("HC5_Accent_Roughness.png", "RBX_Accent_Roughness.png", 0.7)
for name, v in (("RBX_Metal100.png", 255), ("RBX_Metal85.png", 217)):
    Image.new("RGB", (16, 16), (v, v, v)).save(os.path.join(T, name))
print("ok")
