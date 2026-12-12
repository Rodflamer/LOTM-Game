# Practice 137: A TWO-HANDED GREATSWORD FROM THIS WEEK'S RULES, audited as one kit.
# Grip sized for two blocky hands (131a), 8-sided with quad-strip caps (133a), pommel = chamfered cube (131a),
# guard = chamfered bar, blade = lenticular section (106a) ending in a tip LINE (136a), overlaps declared (129a).
import bpy, bmesh, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree


GRIP_L = 0.25 + 0.28 + 2 * 0.06                    # 131a
BL, BW, BT = 3.2, 0.32, 0.05                        # blade length, half width... (full width 0.32, thickness 0.05)

def link(name, bm):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o

def strip(bm, loop):                                # 133a quad-strip cap over an even loop
    n = len(loop)
    for i in range(n // 2 - 1): bm.faces.new((loop[i], loop[i + 1], loop[n - 2 - i], loop[n - 1 - i]))

# grip
bm = bmesh.new(); n = GRIP_N; z0, z1 = -GRIP_L / 2 - 0.04, GRIP_L / 2 + 0.04
lo = [bm.verts.new((0.07 * math.cos(2 * math.pi * i / n), 0.07 * math.sin(2 * math.pi * i / n), z0)) for i in range(n)]
hi = [bm.verts.new((v.co.x, v.co.y, z1)) for v in lo]
for i in range(n): bm.faces.new((lo[i], lo[(i + 1) % n], hi[(i + 1) % n], hi[i]))
strip(bm, hi); strip(bm, lo[::-1])
grip = link(PFX + "Grip", bm)
# guard
bm = bmesh.new(); r = bmesh.ops.create_cube(bm, size=1.0); bmesh.ops.scale(bm, vec=(0.9, 0.18, 0.12), verts=r["verts"])
bmesh.ops.bevel(bm, geom=[e for e in bm.edges if abs(e.verts[0].co.x - e.verts[1].co.x) > 0.5], offset=0.035, segments=1, affect='EDGES')
bmesh.ops.translate(bm, vec=(0, 0, GRIP_L / 2 + 0.06), verts=bm.verts)
guard = link(PFX + "Guard", bm)
# pommel
bm = bmesh.new(); bmesh.ops.create_cube(bm, size=0.2)
bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.045, segments=1, affect='EDGES') if POM_BEVEL else None
bmesh.ops.translate(bm, vec=(0, 0, -GRIP_L / 2 - 0.06), verts=bm.verts)
pommel = link(PFX + "Pommel", bm)
# blade: lenticular section (4 per side), 2 length rings + taper, tip line (136a)
bm = bmesh.new(); k = BLADE_K; W2, T2 = BW / 2, BT / 2; R = (W2 ** 2 + T2 ** 2) / (2 * T2)
xs = [-W2 + 2 * W2 * j / k for j in range(k + 1)]
yt = lambda x: math.sqrt(R * R - x * x) - (R - T2)
zb = GRIP_L / 2 + 0.08
def ring(s, z):
    top = [bm.verts.new((x * s, yt(x) * s, z)) for x in xs]
    bot = [bm.verts.new((x * s, -yt(x) * s, z)) for x in xs[1:-1]]
    return top, bot
rings = [ring(1.0, zb), ring(0.92, zb + BL * 0.55), ring(0.75, zb + BL * 0.92)] if RINGS == 3 else [ring(1.0, zb), ring(0.75, zb + BL * 0.92)]
loops = [t + b[::-1] for t, b in rings]; m = len(loops[0])
for a, b in zip(loops, loops[1:]):
    for i in range(m): bm.faces.new((a[i], a[(i + 1) % m], b[(i + 1) % m], b[i]))
strip(bm, loops[0][::-1])
T = [bm.verts.new((x * 0.75 * 0.05, 0, zb + BL)) for x in xs]
top1, bot1 = rings[-1][0], [rings[-1][0][0]] + rings[-1][1] + [rings[-1][0][-1]]
for j in range(k):
    bm.faces.new((top1[j], top1[j + 1], T[j + 1], T[j])); bm.faces.new((bot1[j + 1], bot1[j], T[j], T[j + 1]))
blade = link(PFX + "Blade", bm)
for p in blade.data.polygons: p.use_smooth = True

def tree(o):
    b = bmesh.new(); b.from_mesh(o.data); t = BVHTree.FromBMesh(b); b.free(); return t
objs = [grip, guard, pommel, blade]; Tt = {o.name: tree(o) for o in objs}
for i, a in enumerate(objs):
    for b in objs[i + 1:]:
        c = len(Tt[a.name].overlap(Tt[b.name]))
        if c: print("GS  overlap %s/%s %d face pairs" % (a.name, b.name, c))
print("GS  length %.2f studs-ish (m), total tris %d" % (zb + BL + GRIP_L / 2 + 0.16, sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs)))
