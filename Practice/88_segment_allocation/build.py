# Practice 88: SPLITTING A SIDE-COUNT BUDGET ACROSS ROUND PARTS OF DIFFERENT RADII (a prop with a thin rod, a grip,
# a pommel, a barrel, a drum). Silhouette error of an n-sided cylinder = r (1 - cos(pi/n)) ~ r pi^2 / (2 n^2).
# Same total side count, three rules:
#   uniform    every part gets the same n
#   linear     n proportional to r (equal edge LENGTH everywhere)
#   sqrt       n proportional to sqrt(r) (equal silhouette ERROR everywhere: the error-optimal split)
# Measured: worst error (studs and px at 20 studs, 1080p 70 deg) and how much the worst part dominates.
import bpy, bmesh, math

RADII = [0.05, 0.1, 0.2, 0.4, 0.8]
TOTAL = 80                                   # sides summed over the 5 parts
PX = 1080 / (2 * math.tan(math.radians(35))) / 20
BUDGET = {"Props_sqrt": 80 * 2 * 2 + 5 * 2 * 16}   # side quads (2 tris) per ring pair, 1 segment, plus caps

def alloc(weights):
    w = [x / sum(weights) * TOTAL for x in weights]
    n = [max(3, round(x)) for x in w]
    while sum(n) > TOTAL: n[n.index(max(n))] -= 1
    while sum(n) < TOTAL: n[n.index(min(n))] += 1
    return n

def err(r, n): return r * (1 - math.cos(math.pi / n))

rules = {"uniform": alloc([1] * 5), "linear": alloc(RADII), "sqrt": alloc([math.sqrt(r) for r in RADII])}
for name, ns in rules.items():
    es = [err(r, n) for r, n in zip(RADII, ns)]
    print("SEGALLOC %-7s sides %s | worst %.4f studs = %.2f px at 20 studs | best %.4f | worst/best %5.1f" %
          (name, ns, max(es), max(es) * PX, min(es), max(es) / min(es)))
# what uniform would need to match the sqrt rule's worst error
target = max(err(r, n) for r, n in zip(RADII, rules["sqrt"]))
n_u = next(n for n in range(3, 200) if err(max(RADII), n) <= target)
print("SEGALLOC uniform needs %d sides per part (%d total) to match sqrt's worst error: %.1fx the budget" % (n_u, n_u * 5, n_u * 5 / TOTAL))
# minimum sides for 1 px at 20 / 50 studs
for r in RADII:
    need = [next(n for n in range(3, 400) if err(r, n) * 1080 / (2 * math.tan(math.radians(35))) / d <= 0.5) for d in (10, 20, 50)]
    print("SEGALLOC r %.2f: sides for <0.5 px error at 10/20/50 studs: %s" % (r, need))

# audit object: the 5 cylinders with the sqrt rule, side by side
bm = bmesh.new()
x = 0.0
for r, n in zip(RADII, rules["sqrt"]):
    g = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=n, radius1=r, radius2=r, depth=1.0)
    bmesh.ops.translate(bm, vec=(x + r, 0, 0), verts=g["verts"])
    x += 2 * r + 0.2
bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], quad_method="BEAUTY", ngon_method="BEAUTY")
me = bpy.data.meshes.new("Props_sqrt"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Props_sqrt", me); bpy.context.scene.collection.objects.link(o)
