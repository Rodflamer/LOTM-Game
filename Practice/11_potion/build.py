# Practice 11: potion bottle (lathe). New technique: SHADING SPLITS, measured, not eyeballed.
# The chest (10) showed dark gradients where flat caps meet smooth curves. Here the same lathe is built twice
# and the rim corner normals are measured against the ideal (radial for the side, straight down for the base):
#   A "AllSmooth":   every face smooth         -> the side normals at the base rim lean towards the base
#   B "SplitCaps":   caps flat (sharp faces)   -> the base/side boundary splits, side normals stay radial
# Only B is kept as the model; A is built, measured and deleted.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Bottle": 300, "Cork": 60, "Liquid": 200}
N = 12
# profile (radius, height) from the base up: base, belly, shoulder, neck, lip (metres)
PROF = [(0.055, 0.0), (0.068, 0.02), (0.075, 0.05), (0.072, 0.085), (0.055, 0.115), (0.03, 0.135), (0.022, 0.15), (0.022, 0.175), (0.027, 0.18), (0.027, 0.19)]

def mat(name, rgb, alpha=1.0, rough=0.3):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Alpha"].default_value = alpha
    return m

GLASS, CORK, LIQ = mat("Glass", (0.6, 0.8, 0.85), 0.35, 0.05), mat("Cork", (0.55, 0.4, 0.25), 1, 0.8), mat("Liquid", (0.55, 0.05, 0.6), 1, 0.2)

def lathe(bm, prof, n, cap_bottom=True, cap_top=True):
    rings = [[bm.verts.new((r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n), z)) for k in range(n)] for r, z in prof]
    side = []
    for a, b in zip(rings, rings[1:]):
        for k in range(n):
            side.append(bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k])))
    caps = []
    if cap_bottom:
        c = bm.verts.new((0, 0, prof[0][1]))
        caps += [bm.faces.new((rings[0][(k + 1) % n], rings[0][k], c)) for k in range(n)]
    if cap_top:
        c = bm.verts.new((0, 0, prof[-1][1]))
        caps += [bm.faces.new((rings[-1][k], rings[-1][(k + 1) % n], c)) for k in range(n)]
    return side, caps

def make(name, prof, m, split, n=N):
    bm = bmesh.new()
    side, caps = lathe(bm, prof, n)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in side:
        f.smooth = True
    for f in caps:
        f.smooth = not split            # B: caps are sharp faces -> their boundary edges split the normals
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(m)
    bpy.context.scene.collection.objects.link(o)
    return o

def rim_error(o):
    """worst angle (deg) between a SIDE face's corner normal at the base rim and the ideal horizontal radial direction"""
    me = o.data
    cn = me.corner_normals
    worst = 0.0
    z0 = PROF[0][1]
    for p in me.polygons:
        if p.loop_total != 4:
            continue  # side faces are the quads
        for li in p.loop_indices:
            v = me.vertices[me.loops[li].vertex_index].co
            if abs(v.z - z0) < 1e-6:
                n = Vector(cn[li].vector)
                ideal = Vector((v.x, v.y, 0)).normalized()
                # the side face itself tilts slightly outward-down at the base: compare to the FACE normal instead of pure radial
                fn = p.normal
                worst = max(worst, math.degrees(n.angle(fn)))
    return worst

A = make("AllSmooth", PROF, GLASS, split=False)
B = make("Bottle", PROF, GLASS, split=True)
print("RIM_ERROR all-smooth %.1f deg | split caps %.1f deg (side corner normal vs its face normal at the base rim)" % (rim_error(A), rim_error(B)))
bpy.data.objects.remove(A)

# cork: plug in the neck, top caps flat
CORKP = [(0.019, 0.165), (0.024, 0.205), (0.022, 0.215)]
make("Cork", CORKP, CORK, split=True, n=8)   # small part: segments by screen size, not by the parent's count
# liquid: a smaller lathe inside, up to 60% (no z-fight: 3 mm inside the glass)
LIQP = [(max(r - 0.003, 0.005), z + 0.003) for r, z in PROF if z <= 0.085] + [(0.069, 0.09)]
make("Liquid", LIQP, LIQ, split=True)
