# Practice 29: fixing vertex-AO at hard corners (follow-up to 28). The well's worst AO error (~0.5) sat at the
# 90-degree corners (rim lip, shaft floor), where one averaged vertex normal serves two faces. Three fixes compared
# on the same 4-ring well (ray offset 3 cm), errors measured on 400 shaft points, and separately on the corner bands
# (top and bottom 10% of the shaft):
#   A  baseline: smooth vertex normals (what 28 shipped)
#   B  support loops: an extra ring 4 cm from each corner (+64 tris)
#   C  split corners: AO evaluated with the FACE normal at each corner (per-face-corner colour, CORNER domain)
#   D  B + C
import bpy, bmesh, math, random
from mathutils import Vector
from mathutils.bvhtree import BVHTree

BUDGET = {"Well": 900}
SEG, RI, RO, H, DEPTH, EPS = 16, 0.55, 0.75, 0.8, 1.6, 0.03

def build(zs):
    bm = bmesh.new()
    def ring(r, z): return [bm.verts.new((r * math.cos(2 * math.pi * i / SEG), r * math.sin(2 * math.pi * i / SEG), z)) for i in range(SEG)]
    def bridge(A, B):
        for i in range(SEG): bm.faces.new((A[i], A[(i + 1) % SEG], B[(i + 1) % SEG], B[i]))
    inner = [ring(RI, z) for z in zs]
    ot, ob = ring(RO, H), ring(RO, 0)
    bridge(ob, ot); bridge(ot, inner[0])
    for k in range(len(zs) - 1): bridge(inner[k], inner[k + 1])
    c = bm.verts.new((0, 0, zs[-1]))
    for i in range(SEG): bm.faces.new((inner[-1][i], inner[-1][(i + 1) % SEG], c))
    bm.normal_update()
    return bm

def hemi(n, k=48):
    rnd = random.Random(1); t = n.orthogonal().normalized(); b = n.cross(t); out = []
    for _ in range(k):
        u, v = rnd.random(), rnd.random(); r, a = math.sqrt(u), 2 * math.pi * v
        out.append((t * (r * math.cos(a)) + b * (r * math.sin(a)) + n * math.sqrt(1 - u)).normalized())
    return out
def ao(tree, p, n):
    return sum(1 for d in hemi(n) if tree.ray_cast(p + n * EPS, d, 3.0)[0] is None) / 48

base = [H - (H + DEPTH) * k / 4 for k in range(5)]
loops = sorted(set(base + [H - 0.04, -DEPTH + 0.04]), reverse=True)
rnd = random.Random(7); probe = [(rnd.random(), rnd.random()) for _ in range(400)]
rows, keep = [], None
for name, zs, split in (("A smooth normals", base, False), ("B support loops", loops, False),
                        ("C split corners", base, True), ("D loops + split", loops, True)):
    bm = build(zs); tree = BVHTree.FromBMesh(bm)
    vals = {}
    for v in bm.verts:
        if abs(Vector((v.co.x, v.co.y)).length - RI) < 1e-4:
            n = Vector((-v.co.x, -v.co.y, 0)).normalized() if split else v.normal   # split = the shaft face's own normal
            vals[(round(v.co.z, 4), round(math.atan2(v.co.y, v.co.x) % (2 * math.pi), 4))] = ao(tree, v.co, n)
    angs = [round((2 * math.pi * i / SEG) % (2 * math.pi), 4) for i in range(SEG)]
    e_all = e_cor = mx = 0.0; n_cor = 0
    for hf, af in probe:
        z = H - (H + DEPTH) * hf; a = 2 * math.pi * af
        p = Vector((RI * math.cos(a), RI * math.sin(a), z)); nrm = Vector((-math.cos(a), -math.sin(a), 0))
        truth = ao(tree, p, nrm)
        k = max(i for i in range(len(zs) - 1) if zs[i] >= z - 1e-9); fz = (zs[k] - z) / (zs[k] - zs[k + 1])
        i = int(af * SEG) % SEG; fa = af * SEG - int(af * SEG)
        cv = lambda kk, ii: vals[(round(zs[kk], 4), angs[ii % SEG])]
        est = (cv(k, i) * (1 - fa) + cv(k, i + 1) * fa) * (1 - fz) + (cv(k + 1, i) * (1 - fa) + cv(k + 1, i + 1) * fa) * fz
        e = abs(est - truth); e_all += e; mx = max(mx, e)
        if hf < 0.1 or hf > 0.9: e_cor += e; n_cor += 1
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    rows.append("AOFIX %-17s %3d tris | mean %.3f | corner bands mean %.3f | worst %.3f" % (name, tris, e_all / 400, e_cor / max(1, n_cor), mx))
    if name.startswith("D"): keep = bm
    else: bm.free()
for r in rows: print(r)
me = bpy.data.meshes.new("Well"); keep.to_mesh(me); keep.free()
bpy.context.scene.collection.objects.link(bpy.data.objects.new("Well", me))
