# Twin-barrel hand cannon v4 - full gun anatomy built with gunkit (see Guns/GUN_MODELLING_GUIDE.md).
# Keeps the user's design (twin square barrels, purple stripe bar + cross with bolts, bevelled rear circle,
# black + purple) and adds everything both reference guns share: proud barrel crowns, recoil-guide housing,
# front sight on a base + rear sight with a notch + 3 dots, cocking serrations, ejection port with chamber hood,
# exposed knurled hammer in the rear circle, ambi safety, slide stop, takedown lever, mag release, pins,
# frame pocket with raised checkered grip panels, grooved backstrap and front strap, beavertail, thin trigger
# guard, trigger on a pin, flared mag well, magazine baseplate, lanyard loop, accessory rail, seam lines.
#   blender -b --factory-startup -P make_pistol_v4.py
import bpy, math, os, sys
sys.path.insert(0, r"C:\Users\tyren\OneDrive\Documents\RobloxAssets\Guns")
from gunkit import Kit

HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
K = Kit(scale=0.0044, origin=(420, 300))
M = K.mat
M_BARREL = M("Gunmetal",   (0.16, 0.16, 0.175), 0.85, 0.34)
M_FRAME  = M("BlackFrame", (0.018, 0.018, 0.02), 0.4, 0.45)
M_PANEL  = M("GripPanel",  (0.012, 0.012, 0.014), 0.0, 0.62)
M_ACC    = M("Purple",     (0.36, 0.07, 0.72), 0.55, 0.3)
M_STEEL  = M("Steel",      (0.32, 0.32, 0.34), 1.0, 0.26)
M_WEB    = M("Recess",     (0.01, 0.01, 0.012), 0.5, 0.6)
M_DOT    = M("SightDot",   (0.9, 0.9, 0.85), 0.0, 0.4, emit=(0.6, 0.6, 0.55))
BT, FT = 0.13, 0.115            # barrel / frame half thickness (studs)

# ================================================================== barrels ("slide" group)
def barrel(name, y0, y1, x1, cy):
    b = K.box(name, 40, y0, x1, y1, -BT, BT, M_BARREL)
    K.cut(b, [K.box("st", 44, y1 - 14, x1 - 4, y1 - 6, BT - 0.012, BT + 0.1),          # stepped side flat
              K.box("st", 44, y1 - 14, x1 - 4, y1 - 6, -BT - 0.1, -BT + 0.012)])
    tip = K.cyl("tip", K.wp(34, cy), 'X', 0.1, K.u(16), 40)                            # barrel crown proud of the face
    K.add(b, [tip])
    K.bore(b, 26, cy, 0.07, r_counter=0.085, cb_depth=0.02)
    return K.chamfer(b, 0.02)
up = barrel("UpperBarrel", 92, 144, 616, 118)
lo = barrel("LowerBarrel", 178, 230, 602, 204)
K.serrations(up, (540, 553, 566, 579), 118, 38, 7, 18, 0.016, BT)
hood = K.ejection_port(up, 470, 528, 92, 118, BT, 0.07, hood_m=M_STEEL)
rib = K.chamfer(K.box("Rib", 70, 86, 646, 92.5, -0.055, 0.055, M_BARREL), 0.008)
fs = K.front_sight("FrontSight", 52, 64, 92, 14, 0.022, M_BARREL)
barrels = K.join("Barrels", [up, lo, rib, fs], M_BARREL)

web = K.box("Web", 44, 140, 616, 182, -0.09, 0.09, M_WEB)
guide = K.cyl("guide", K.wp(40, 161), 'X', 0.062, K.u(14), 32)                        # recoil-guide housing
K.add(web, [guide])
K.cut(web, [K.cyl("rod", K.wp(33, 161), 'X', 0.032, 0.04, 24)])
K.chamfer(web, 0.008)

# ================================================================== frame
BACK = [('C', 776, 300, 796, 372, 790, 460)]
FRONT = [('M', 676, 454), ('Q', 656, 394, 654, 330)]
frame_pts = K.outline([('M', 590, 92), ('H', 744), ('V', 194),
                       ('Q', 762, 202, 780, 212), ('Q', 790, 220, 782, 228), ('Q', 768, 232, 754, 242)] + BACK +
                      [('L', 788, 466), ('H', 684), ('L', 676, 454),
                       ('Q', 656, 394, 654, 330), ('Q', 656, 292, 640, 266), ('L', 632, 256),
                       ('H', 560), ('Q', 518, 256, 504, 246), ('L', 500, 230), ('H', 590)], 14)
frame = K.prism("Frame", frame_pts, -FT, FT, M_FRAME)
notch_c = K.P(730, 108); notch_r = K.u(24)
K.cut(frame, [K.cyl("notch", (notch_c[0], 0, notch_c[1]), 'Y', notch_r, 0.5, 48),
              K.box("hchan", 704, 84, 748, 150, -0.056, 0.056),                          # hammer channel
              K.box("seam", 590, 231, 744, 234, FT - 0.006, FT + 0.1),                   # slide/frame seam lines
              K.box("seam", 590, 231, 744, 234, -FT - 0.1, -FT + 0.006)])
PANEL = [('M', 668, 268), ('L', 744, 252), ('C', 762, 302, 782, 370, 776, 448), ('L', 694, 448),
         ('Q', 674, 392, 668, 330), ('L', 668, 268)]
K.pocket(frame, PANEL, FT, 0.012, grow=3)
K.strap_grooves(frame, [('M', 754, 242)] + BACK, (-0.075, -0.045, -0.015, 0.015, 0.045, 0.075), 0.014, 5,
                y_range=(290, 470), outward=-1, along=True)
K.strap_grooves(frame, FRONT, (), 0, 3.5, y_range=(342, 448), outward=-1, along=False, n=6, gw_units=4)
K.round_circle_rim(frame, notch_c, notch_r, FT)
K.chamfer(frame, 0.018, 60)

guard = K.trigger_guard("Guard",
    [('M', 512, 250), ('Q', 492, 252, 490, 278), ('L', 490, 304), ('Q', 492, 332, 520, 334), ('H', 614),
     ('Q', 642, 332, 656, 300), ('L', 660, 258), ('H', 512)],
    [('M', 522, 240), ('L', 522, 258), ('Q', 504, 260, 503, 280), ('L', 503, 302), ('Q', 505, 320, 524, 321),
     ('H', 610), ('Q', 630, 320, 642, 296), ('L', 646, 258), ('L', 646, 240), ('H', 522)], 0.07, M_FRAME)
rsight = K.rear_sight("RearSight", 648, 690, 92, 14, 0.065, 0.02, M_FRAME)
wellflare = K.chamfer(K.prism("MagWell", [(678, 452), (790, 452), (793, 464), (676, 464)], -(FT + 0.02), FT + 0.02, M_FRAME), 0.01)
magbase = K.chamfer(K.prism("MagBase", [(674, 464), (796, 464), (800, 476), (796, 484), (676, 484), (670, 476)], -0.135, 0.135, M_FRAME), 0.012)
rail = K.rail("Rail", 110, 300, 230, 14, 0.085, M_FRAME)
frame = K.join("Frame", [frame, guard, rsight, wellflare, magbase, rail], M_FRAME)

# ================================================================== grip panels (+ medallion)
panel = K.grip_panel("GripPanels", PANEL, FT - 0.012, FT + 0.026, M_PANEL, checker=(16, 32, 3.2, 0.008),
                     screws=((708, 276), (736, 430)))
K.mirror_y(panel)
medal = K.chamfer(K.cyl("Medallion", K.wp(722, 352, FT + 0.034), 'Y', K.u(23), 0.016, 48), 0.006, 50)
K.cut(medal, [K.cyl("mi", K.wp(722, 352, FT + 0.048), 'Y', K.u(15), 0.012, 48)])
K.mirror_y(medal); medal.data.materials.clear(); medal.data.materials.append(M_ACC)

# ================================================================== action parts
hammer = K.hammer("Hammer", (724, 136), M_STEEL, half_t=0.05)
safety = K.lever("Safety", [(694, 150), (716, 144), (744, 148), (746, 160), (718, 168), (696, 164)], FT - 0.002, FT + 0.02, M_FRAME, pivot=(704, 156))
K.mirror_y(safety)
stop = K.lever("SlideStop", [(548, 238), (628, 234), (638, 224), (654, 224), (656, 240), (634, 250), (548, 250)], FT - 0.002, FT + 0.018, M_FRAME, pivot=(558, 244))
take = K.lever("Takedown", [(508, 234), (534, 234), (538, 242), (532, 248), (510, 248)], FT - 0.002, FT + 0.016, M_FRAME, pivot=(516, 241))
mrel = K.chamfer(K.cyl("MagRelease", K.wp(662, 270), 'Y', 0.034, 2 * FT + 0.03, 24), 0.006, 50)
levers = K.join("Levers", [safety, stop, take, mrel], M_FRAME)
trig = K.trigger("Trigger", [('M', 600, 258), ('Q', 608, 288, 586, 312)], 9, 5, 0.032, M_STEEL, pin=(600, 262))
pins = K.pins("Pins", [(700, 200), (624, 244), (690, 236)], 4, FT, M_STEEL)
loop = K.lanyard_loop("Lanyard", 772, 492, 7, 1.6, M_STEEL)
bracket = K.chamfer(K.box("lb", 766, 482, 778, 488, -0.02, 0.02, M_STEEL), 0.003)
steel = K.join("SteelParts", [hood, loop, bracket, pins], M_STEEL)
dots = K.sight_dots("SightDots", [(63.6, 79, 0.0), (690.5, 84, 0.042), (690.5, 84, -0.042)], 0.012, M_DOT)

# ================================================================== purple accents + bolts (unchanged design)
stripe = K.chamfer(K.box("Stripe", 56, 150, 616, 172, BT - 0.005, BT + 0.03, M_ACC), 0.007)
CROSS = [(312, 78), (372, 78), (372, 134), (456, 134), (456, 188), (372, 188), (372, 244), (312, 244),
         (312, 188), (228, 188), (228, 134), (312, 134)]
cross = K.prism("Cross", CROSS, BT - 0.005, BT + 0.05, M_ACC)
CORNERS = [(312, 134), (372, 134), (312, 188), (372, 188)]
K.cut(cross, [K.cyl("rc", K.wp(x, y, BT + 0.15), 'Y', K.u(22), 0.27, 48) for x, y in CORNERS])
K.chamfer(cross, 0.01)
acc = K.mirror_y(K.join("Accent", [stripe, cross], M_ACC))
parts = []
for i, (x, y) in enumerate(CORNERS):
    b = K.cyl("bolt", K.wp(x, y, BT + 0.032), 'Y', K.u(15), 0.04, 32)
    X, Z = K.P(x, y); sx, sz = (0.064, 0.012) if i in (0, 3) else (0.012, 0.064)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(X, BT + 0.052, Z)); s_ = bpy.context.active_object
    s_.scale = (sx, 0.02, sz); bpy.ops.object.transform_apply(scale=True)
    K.cut(b, [s_]); K.chamfer(b, 0.008, 50); parts.append(b)
for x in (90, 190, 490, 590):
    s_ = K.chamfer(K.cyl("screw", K.wp(x, 161, BT + 0.033), 'Y', 0.02, 0.012, 16), 0.004, 50); parts.append(s_)
bolts = K.mirror_y(K.join("Bolts", parts, M_STEEL))

K.flat_and_report(K.col)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "PistolV4.glb"), export_format='GLB', export_apply=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "PistolV4.blend"))

shot = K.studio_lights_and_camera()
shot(os.path.join(HERE, "v4_side.png"), (0.0, -9, 0.1), (0.0, 0, 0.1), 50)
shot(os.path.join(HERE, "v4_34.png"), (-4.2, -4.6, 2.4), (0.0, 0, 0.05), 50)
shot(os.path.join(HERE, "v4_rear.png"), (2.9, -2.3, 1.7), (1.25, 0, 0.6), 50)
shot(os.path.join(HERE, "v4_grip.png"), (2.9, -2.6, 0.0), (1.25, 0, -0.35), 50)
shot(os.path.join(HERE, "v4_muzzle.png"), (-2.9, -1.4, 1.0), (-1.6, 0, 0.7), 50)
shot(os.path.join(HERE, "v4_back.png"), (3.5, 1.4, 0.6), (1.3, 0, -0.1), 50)
shot(os.path.join(HERE, "v4_right.png"), (2.6, 4.4, 1.6), (0.3, 0, 0.3), 50)
print("done")
