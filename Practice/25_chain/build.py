# Practice 25: a hanging chain. New technique: INSTANCING ALONG A CURVE, with an interlock check.
# Oval links (a torus stretched along its length, 8 x 6 segments) are placed along a catenary every `pitch`,
# each turned 90 deg about the curve relative to the last, oriented by the curve tangent. A chain only looks right
# if neighbouring links INTERLOCK without their solid rings intersecting: measured with BVH overlap between every
# pair of neighbouring links (must be 0 triangle pairs) and the gap between their nearest surfaces.
# The spacing is tried at three values to find the pitch that interlocks cleanly.
import bpy, bmesh, math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

BUDGET = {"Chain": 2600}
L_IN, W_IN, WIRE = 0.05, 0.022, 0.0075   # inner half-length, inner half-width, wire radius (m)
SU, SV = 8, 6

def link_bm():
    bm = bmesh.new()
    rings = []
    for i in range(SU):
        a = 2 * math.pi * i / SU
        # path round the oval (a stadium shape), centre line of the wire
        cx, cz = (W_IN + WIRE) * math.cos(a), (L_IN + WIRE) * math.sin(a)
        tx, tz = -(W_IN + WIRE) * math.sin(a), (L_IN + WIRE) * math.cos(a)
        t = Vector((tx, 0, tz)).normalized()
        n = Vector((0, 1, 0)).cross(t).normalized()
        b = Vector((0, 1, 0))
        rings.append([bm.verts.new(Vector((cx, 0, cz)) + n * WIRE * math.cos(2 * math.pi * j / SV) + b * WIRE * math.sin(2 * math.pi * j / SV)) for j in range(SV)])
    for i in range(SU):
        A, B = rings[i], rings[(i + 1) % SU]
        for j in range(SV):
            bm.faces.new((A[j], B[j], B[(j + 1) % SV], A[(j + 1) % SV]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def catenary(s, span=1.0, sag=0.25):
    # parametric hanging curve from (-span/2, top) to (span/2, top), s in 0..1
    x = (s - 0.5) * span
    a = span * span / (8 * sag)
    return Vector((x, 0, a * (math.cosh(x / a) - 1) - sag + 1.2))

def place(pitch):
    # walk the curve by arc length, one link every `pitch`
    pts, s, acc, prev = [catenary(0)], 0.0, 0.0, catenary(0)
    while s < 1:
        s += 0.0005
        p = catenary(min(s, 1))
        acc += (p - prev).length
        prev = p
        if acc >= pitch:
            pts.append(p)
            acc = 0.0
    mats = []
    for k in range(len(pts) - 1):
        c = (pts[k] + pts[k + 1]) / 2
        z = (pts[k + 1] - pts[k]).normalized()          # link length along the curve
        x = z.cross(Vector((0, 1, 0))).normalized()
        y = z.cross(x)
        if k % 2:                                        # every other link turned 90 deg about the curve
            x, y = y, -x
        mats.append(Matrix(((x.x, y.x, z.x, c.x), (x.y, y.y, z.y, c.y), (x.z, y.z, z.z, c.z), (0, 0, 0, 1))) @ Matrix.Rotation(math.radians(90), 4, "X") @ Matrix.Rotation(math.radians(90), 4, "X").inverted())
    return mats

def check(mats):
    trees, verts = [], []
    for M in mats:
        bm = link_bm()
        bmesh.ops.transform(bm, matrix=M, verts=bm.verts)
        trees.append(BVHTree.FromBMesh(bm))
        verts.append([v.co.copy() for v in bm.verts])
        bm.free()
    hits = sum(len(trees[k].overlap(trees[k + 1])) for k in range(len(trees) - 1))
    gap = min(min(trees[k + 1].find_nearest(v)[3] for v in verts[k]) for k in range(len(trees) - 1))
    return hits, gap

# inner length of a link = 2*L_IN = 0.10 m; links interlock when the pitch is about inner length - 2*wire
results = []
for pitch in (0.06, 0.075, 0.09):
    mats = place(pitch)
    h, g = check(mats)
    results.append((pitch, len(mats), h, g))
best = min((r for r in results if r[2] == 0), key=lambda r: abs(r[3] - 0.004), default=results[-1])
for p, n, h, g in results:
    print("CHAIN pitch %.3f m: %d links, intersecting triangle pairs %d, nearest gap between neighbours %.4f m" % (p, n, h, g))

bm = bmesh.new()
for M in place(best[0]):
    lb = link_bm()
    bmesh.ops.transform(lb, matrix=M, verts=lb.verts)
    me_tmp = bpy.data.meshes.new("tmp"); lb.to_mesh(me_tmp); lb.free()
    bm.from_mesh(me_tmp); bpy.data.meshes.remove(me_tmp)
me = bpy.data.meshes.new("Chain")
bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Chain", me)
mt = bpy.data.materials.new("Iron"); mt.use_nodes = True
b = mt.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (0.3, 0.3, 0.32, 1); b.inputs["Metallic"].default_value = 0.9
o.data.materials.append(mt)
bpy.context.scene.collection.objects.link(o)
for p in me.polygons:
    p.use_smooth = True
print("CHAIN chosen pitch %.3f m" % best[0])
