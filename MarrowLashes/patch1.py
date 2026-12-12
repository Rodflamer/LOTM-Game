s=open('make_lashes.py',encoding='utf8').read()
def r(a,b):
    global s
    if a not in s: print('MISS',a[:60])
    s=s.replace(a,b)
r('* (1 - .80 * smooth(.30, 1, s) ** 1.15)','* (1 - .78 * smooth(.38, 1, s) ** 1.35)')
r('e[0].position = .34; e[1].position = .50; L.new(th','e[0].position = .40; e[1].position = .52; L.new(th')
r('pu.inputs["To Min"].default_value = .5; pu.inputs["To Max"].default_value = 3.0','pu.inputs["To Min"].default_value = .25; pu.inputs["To Max"].default_value = 1.5')
r('(1.0, .36, .04, 1)','(1.0, .22, .008, 1)')
r('tendril("UR", 5.4, .30, 2.4), "UL": tendril("UL", 5.4, .30, -2.4), "LR": tendril("LR", 4.3, .235, -2.0), "LL": tendril("LL", 4.3, .235, 2.0)','tendril("UR", 6.6, .40, 2.4), "UL": tendril("UL", 6.6, .40, -2.4), "LR": tendril("LR", 5.2, .32, -2.0), "LL": tendril("LL", 5.2, .32, 2.0)')
a=s.index('for k in range(5): lump('); b=s.index('SOCK = {')
s=s[:a]+'''for k in range(6):                                                     # lumbar vertebrae with side processes and a back spur
    z = GZ + .50 - k * .20; q = 1 - abs(k - 2.5) * .09
    lump(V((0, BACK - .04, z)), .15 * q, (1.15, .75, .62))
    lump(V((0, BACK - .16, z - .05)), .10 * q, (.42, 1.25, .55))
    for sx in (-1, 1): lump(V((sx * .19 * q, BACK - .02, z + .02)), .12 * q, (1.35, .42, .40))
me = bpy.data.meshes.new("Spine"); bm.to_mesh(me); bm.free(); me.materials.append(BON); o = bpy.data.objects.new("Spine", me); S.collection.objects.link(o)
rm = o.modifiers.new("r", "REMESH"); rm.mode = "VOXEL"; rm.voxel_size = .022; sm = o.modifiers.new("s", "SMOOTH"); sm.iterations = 5; rm.use_smooth_shade = True
'''+s[b:]
r('V((.27, BACK + .02, GZ + .20))','V((.36, BACK + .06, GZ + .26))'); r('V((-.27, BACK + .02, GZ + .20))','V((-.36, BACK + .06, GZ + .26))')
r('V((.34, BACK + .02, GZ - .24))','V((.42, BACK + .06, GZ - .36))'); r('V((-.34, BACK + .02, GZ - .24))','V((-.42, BACK + .06, GZ - .36))')
r('major_radius=.27 if up else .215, minor_radius=.075','major_radius=.355 if up else .29, minor_radius=.065'); r('location=c + V((0, -.05, 0))','location=c + V((0, -.12, 0))')
r('(.60, .05, 1.0), (.10, .85, .80), (-.10, 1.0, -.15), (.10, .55, -1.0)]','(.75, .0, 1.0), (.55, .80, .80), (.25, 1.0, -.10), (.15, .60, -.90)]')
r('(16, .5, 1)), MID + V((0, 0, .3)), 50','(16, .5, 1)), MID + V((0, 0, .3)), 62'); r('V((0, 16, 1.2)), MID + V((0, 0, .3)), 50','V((0, 16, 1.2)), MID + V((0, 0, .2)), 62'); r('V((9, -13, 4)), MID + V((0, 0, .3)), 50','V((8, -12.5, 3.4)), MID + V((0, 0, .2)), 62')
r('g + V((2.0, -4.6, 1.4)), g, 60','g + V((2.2, -5.6, 1.6)), g, 60'); r('T["UR"]["tip"] + V((2.2, 1.6, .5)), T["UR"]["tip"] + V((0, .1, -.1)), 60','T["UR"]["tip"] + V((3.4, 1.4, .5)), T["UR"]["tip"] + V((0, .15, -.1)), 60')
r('V((11, 8, 3)), V((.2, 1.6, .2)), 46','V((11, 7, 3)), V((.2, 1.6, .2)), 50'); r('V((5.5, -13, 3)), MID, 52','V((5.5, -13, 3)), MID, 62')
open('make_lashes.py','w',encoding='utf8').write(s)
