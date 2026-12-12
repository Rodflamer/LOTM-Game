# Practice 112: SOLIDIFY ON CURVED SHELLS (shields, armour plates, pipes bent tight). Thickness 0.05 given to:
#   cap   : a gentle sphere-cap shield, R 2, 40 deg, 8 x 8 quads
#   bend  : a tight 90 deg bend, inner radius 0.08 (like a pauldron edge or a curled plate), 12 x 4 quads
#   saddle: a hyperbolic plate z = 0.4(x^2 - y^2) on 1 x 1, 8 x 8 quads (corners twist)
# Options: Simple vs Simple + Even thickness vs Complex mode, offset -1 (inward) vs +1 (outward).
# Measured: real thickness (nearest distance from every shell vertex to the other side, sampled with a BVH over the
# opposite surface) min/max as a ratio of 0.05, tris, non-manifold edges and self-overlap (inner faces crossing).
import bpy, bmesh, math
from mathutils.bvhtree import BVHTree
from mathutils import Vector

T = 0.05
BUDGET = {"Shield_even": 320}

def grid(nu, nv, f):
    bm = bmesh.new()
    vs = [[bm.verts.new(f(i / nu, j / nv)) for j in range(nv + 1)] for i in range(nu + 1)]
    for i in range(nu):
        for j in range(nv):
            bm.faces.new((vs[i][j], vs[i + 1][j], vs[i + 1][j + 1], vs[i][j + 1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def cap(u, v):
    a, b = math.radians(-20 + 40 * u), math.radians(-20 + 40 * v)
    d = Vector((math.sin(a), math.sin(b), 1)).normalized()
    return d * 2.0
def bend(u, v):
    a = math.radians(90 * u)
    r = 0.08
    return (r * math.cos(a), r * math.sin(a), 0.4 * v)
def saddle(u, v):
    x, y = u - 0.5, v - 0.5
    return (x, y, 0.4 * (x * x - y * y))

def ridge(u, v):
    x = u - 0.5
    return (x, v - 0.5, 0.6 * abs(x))      # a folded plate: 100 deg between the two halves
shapes = {"cap": (8, 8, cap), "bend": (12, 4, bend), "saddle": (8, 8, saddle), "ridge": (8, 4, ridge)}

def solid(shape, mode, even, offset, keep=False):
    nu, nv, f = shapes[shape]
    bm = grid(nu, nv, f)
    me = bpy.data.meshes.new(shape); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(shape, me); bpy.context.scene.collection.objects.link(o)
    m = o.modifiers.new("S", "SOLIDIFY")
    m.thickness = T; m.offset = offset; m.use_even_offset = even; m.solidify_mode = mode
    dg = bpy.context.evaluated_depsgraph_get()
    out = bmesh.new(); out.from_object(o, dg)
    if not keep:
        bpy.data.objects.remove(o); bpy.data.meshes.remove(me)
    return out, o

def thickness(bm, shape):
    nu, nv, f = shapes[shape]
    g = grid(nu, nv, f); orig = BVHTree.FromBMesh(g); g.free()
    A, Bs = [], []
    for fc in bm.faces:
        d = orig.find_nearest(fc.calc_center_median())[3]
        if d < 0.25 * T: A.append(fc)
        elif d > 0.75 * T: Bs.append(fc)
    def tree(fs):
        sub = bmesh.new(); m = {}
        for fc in fs:
            sub.faces.new([m.setdefault(v, sub.verts.new(v.co)) for v in fc.verts])
        t = BVHTree.FromBMesh(sub); sub.free(); return t
    ta, tb = tree(A), tree(Bs)
    ds = [tb.find_nearest(v.co)[3] for fc in A for v in fc.verts] + [ta.find_nearest(v.co)[3] for fc in Bs for v in fc.verts]
    return min(ds) / T, max(ds) / T, len(ta.overlap(tb)), len(A), len(Bs)

for shape, (nu, nv, _) in shapes.items():
    for mode, even, off in (("EXTRUDE", False, -1), ("EXTRUDE", True, -1), ("EXTRUDE", True, 1), ("NON_MANIFOLD", False, -1), ("NON_MANIFOLD", False, 1)):
        bm, _ = solid(shape, mode, even, off)
        tris = sum(len(f.verts) - 2 for f in bm.faces)
        nm = sum(1 for e in bm.edges if not e.is_manifold)
        try:
            mn, mx, over, na, nb = thickness(bm, shape)
            th = "thick %.2f-%.2f | overlap pairs %d | faces %d/%d" % (mn, mx, over, na, nb)
        except Exception as ex:
            th = "thick n/a (%s)" % ex
        label = ("Simple" if mode == "EXTRUDE" else "Complex") + (" even" if even else "") + (" in" if off < 0 else " out")
        print("SOLID %-6s %-18s tris %3d | nonmanifold %d | %s" % (shape, label, tris, nm, th))
        bm.free()

bm, o = solid("cap", "EXTRUDE", True, -1, keep=True)
bpy.context.view_layer.objects.active = o; o.select_set(True)
bpy.ops.object.modifier_apply(modifier="S")
o.name = "Shield_even"; o.data.name = "Shield_even"
bm.free()
