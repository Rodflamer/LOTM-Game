# Practice 85: CAP TOPOLOGY OF A TOOTHED (CONCAVE) OUTLINE - a 12-tooth gear face.
# Four ways to fill the same 48-vertex outline, measured after triangulation:
#   A ngon (beauty)      one 48-gon, triangulated by the engine (what an untouched ngon cap becomes)
#   B centre fan         poke to the centre (gear is star-shaped, so it is valid)
#   C tooth quads        each tooth is its own quad; the 24-vertex root circle is one ngon, beauty-triangulated
#   D tooth quads + ring C plus an inset ring of quads at 0.6 r; the small inner 24-gon is beauty-triangulated
# min angle / tris under 15 deg = slivers (bad shading interpolation, bad for baking 80a); longest edge / r.
import bpy, bmesh, math

BUDGET = {"Gear": 300}
T, RR, RT, H = 12, 0.8, 1.0, 0.25
P = 2 * math.pi / T

def outline():
    pts = []
    for k in range(T):
        a = k * P
        pts += [(RR, a), (RT, a + 0.3 * P), (RT, a + 0.5 * P), (RR, a + 0.8 * P)]
    return [(r * math.cos(a), r * math.sin(a), 0.0) for r, a in pts]

def cap(bm, z, mode):
    vs = [bm.verts.new((x, y, z)) for x, y, _ in outline()]
    faces = []
    if mode == "A":
        faces.append(bm.faces.new(vs))
    elif mode == "B":
        c = bm.verts.new((0, 0, z))
        for i in range(len(vs)):
            faces.append(bm.faces.new((c, vs[i], vs[(i + 1) % len(vs)])))
    else:
        root = []
        for k in range(T):
            q = vs[4 * k:4 * k + 4]
            faces.append(bm.faces.new(q))
            root += [q[0], q[3]]
        if mode == "D":
            inner = [bm.verts.new((v.co.x * 0.6, v.co.y * 0.6, z)) for v in root]
            n = len(root)
            for i in range(n):
                faces.append(bm.faces.new((root[i], root[(i + 1) % n], inner[(i + 1) % n], inner[i])))
            root = inner
        if mode in "EF":
            inner = [bm.verts.new((0.55 * math.cos(k * P + 0.4 * P), 0.55 * math.sin(k * P + 0.4 * P), z)) for k in range(T)]
            for k in range(T):
                r0, r3, nx = root[2 * k], root[2 * k + 1], root[(2 * k + 2) % len(root)]
                faces.append(bm.faces.new((inner[k], r0, r3)))
                faces.append(bm.faces.new((inner[k], r3, nx, inner[(k + 1) % T])))
            if mode == "E":
                c = bm.verts.new((0, 0, z))
                for k in range(T):
                    faces.append(bm.faces.new((c, inner[k], inner[(k + 1) % T])))
            else:
                faces.append(bm.faces.new(inner))
            return vs, faces
        faces.append(bm.faces.new(root))
    return vs, faces

def stats(bm):
    bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
    mn, bad, longest = 180, 0, 0
    for f in bm.faces:
        c = [v.co for v in f.verts]
        a = min(math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k])) for k in range(3))
        mn = min(mn, a); bad += a < 15
        longest = max(longest, max((c[k] - c[k - 1]).length for k in range(3)))
    return len(bm.faces), mn, bad, longest

bm = bmesh.new(); vs = [bm.verts.new(p) for p in outline()[:4]]; bm.faces.new(vs)
print("GEARCAP tooth quad alone: tris %d min angle %.1f" % stats(bm)[:2]); bm.free()

for mode in "ABCDEF":
    bm = bmesh.new()
    cap(bm, 0, mode)
    t, mn, bad, lg = stats(bm)
    bm.free()
    print("GEARCAP %s tris %3d | min angle %5.1f | tris < 15 deg %3d | longest edge %.2f r" % (mode, t, mn, bad, lg / RT))

# audit object: solid gear, caps = E, side wall quads
bm = bmesh.new()
top_vs, _ = cap(bm, H, "E")
bot_vs, bf = cap(bm, 0.0, "E")
for f in bf:
    f.normal_flip()
n = len(top_vs)
for i in range(n):
    bm.faces.new((bot_vs[i], bot_vs[(i + 1) % n], top_vs[(i + 1) % n], top_vs[i]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Gear"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Gear", me)
bpy.context.scene.collection.objects.link(o)
