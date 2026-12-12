# Practice 142: find the warped quads of the 137 greatsword blade (141a: 4 quads, 14.5 deg) and triangulate each
# along the diagonal that keeps the solid convex.
import bpy, bmesh, os, math
HERE = os.path.dirname(__file__); ROOT = os.path.join(HERE, "..")
ns = {"__file__": os.path.join(ROOT, "137_greatsword", "build.py")}
exec(open(ns["__file__"]).read(), ns)
BUDGET = dict(ns["BUDGET"])
o = bpy.data.objects["GS_Blade"]
bm = bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table()
def fold(t1, t2):
    n1 = (t1[1]-t1[0]).cross(t1[2]-t1[0]); n2 = (t2[1]-t2[0]).cross(t2[2]-t2[0])
    return math.degrees(n1.angle(n2))
todo = []
for f in bm.faces:
    if len(f.verts) != 4: continue
    a, b, c, d = (v.co.copy() for v in f.verts)
    fac = fold((a, b, c), (a, c, d)); fbd = fold((a, b, d), (b, c, d))
    w = max(fac, fbd)
    if w <= 5: continue
    nabc = (b-a).cross(c-a)
    convex_ac = (d-a).dot(nabc) < 0                     # d behind plane abc -> split a-c folds outward (convex)
    short_ac = (c-a).length < (d-b).length
    def ang(t):
        r = []
        for i in range(3):
            u = t[(i+1)%3]-t[i]; w2 = t[(i+2)%3]-t[i]; r.append(math.degrees(u.angle(w2)))
        return min(r)
    print("MINANG", f.index, "a-c", round(min(ang((a,b,c)), ang((a,c,d))), 2), "b-d", round(min(ang((a,b,d)), ang((b,c,d))), 2),
          "corner angles", [round(math.degrees((f.verts[(i+1)%4].co-f.verts[i].co).angle(f.verts[(i-1)%4].co-f.verts[i].co)),1) for i in range(4)])
    ctr = f.calc_center_median()
    print("WARP", f.index, "ctr", [round(x, 3) for x in ctr], "fold", round(w, 1),
          "diag a-c", round((c-a).length, 3), "b-d", round((d-b).length, 3),
          "convex", "a-c" if convex_ac else "b-d", "shorter", "a-c" if short_ac else "b-d")
    todo.append((f, convex_ac))
for f, ac in todo:
    v = list(f.verts)
    bm.faces.remove(f)
    if ac: bm.faces.new((v[0], v[1], v[2])); bm.faces.new((v[0], v[2], v[3]))
    else: bm.faces.new((v[0], v[1], v[3])); bm.faces.new((v[1], v[2], v[3]))
bm.normal_update()
me = bpy.data.meshes.new("GS_Blade_fixed"); bm.to_mesh(me)
o2 = bpy.data.objects.new("GS_Blade_fixed", me); o2.matrix_world = o.matrix_world
bpy.context.scene.collection.objects.link(o2)
BUDGET["GS_Blade_fixed"] = BUDGET["GS_Blade"]
