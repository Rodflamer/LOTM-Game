# Practice 01: katana, game topology. Real size in metres (1 stud = 0.28 m). Blade along +Z, edge toward -Y.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Blade": 400, "Habaki": 40, "Tsuba": 140, "Tsuka": 220, "Kashira": 60}

def mat(name, rgb, metal=0.0, rough=0.5):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    return m

STEEL, IRON, WRAP, BRASS = mat("Steel", (0.78, 0.8, 0.83), 1, 0.25), mat("Iron", (0.07, 0.07, 0.08), 0.8, 0.45), mat("Wrap", (0.05, 0.04, 0.04), 0, 0.8), mat("Brass", (0.6, 0.45, 0.18), 1, 0.35)

def obj(name, bm, m):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(m)
    bpy.context.scene.collection.objects.link(o)
    for p in o.data.polygons:
        p.use_smooth = False
    return o

def loft(rings, cap0=True, cap1=True):
    """rings: list of vertex-coordinate lists (same count). A ring of 1 vertex = a point (fan)."""
    bm = bmesh.new()
    vr = [[bm.verts.new(c) for c in r] for r in rings]
    for a, b in zip(vr, vr[1:]):
        n = len(a)
        if len(b) == 1:
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[0]))
        elif len(a) == 1:
            for i in range(len(b)):
                bm.faces.new((a[0], b[(i + 1) % len(b)], b[i]))
        else:
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    if cap0 and len(vr[0]) > 2:
        bm.faces.new(list(reversed(vr[0])))
    if cap1 and len(vr[-1]) > 2:
        bm.faces.new(vr[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

# ---- blade: 0.70 m, sori 0.018 m, wedge section with shinogi ridges; kissaki converges to a point
L, N = 0.70, 13
rings = []
for i in range(N):
    s = i / (N - 1)
    z = 0.035 + L * s * 0.94
    w = 0.031 - 0.007 * s          # spine-to-edge width
    t = 0.0072 - 0.0022 * s        # thickness at the shinogi
    off = 0.018 * s * s            # curvature: the blade bends back toward the spine (+Y)
    y0 = off
    rings.append([
        Vector((0, y0 - w / 2, z)),                 # edge
        Vector((-t / 2, y0 + w * 0.18, z)),         # shinogi L
        Vector((-t * 0.32, y0 + w / 2, z)),         # spine L
        Vector((t * 0.32, y0 + w / 2, z)),          # spine R
        Vector((t / 2, y0 + w * 0.18, z)),          # shinogi R
    ])
# kissaki: the edge sweeps up to the point (yokote line at 0.94 L)
s = 1.0
tip = Vector((0, 0.018 + 0.012, 0.035 + L))
rings.append([tip])
blade = obj("Blade", loft(rings, cap0=True, cap1=False), STEEL)

# ---- habaki (collar): a tapered box hugging the blade root
def box_ring(z, hx, hy, y0=0.0):
    return [Vector((-hx, y0 - hy, z)), Vector((hx, y0 - hy, z)), Vector((hx, y0 + hy, z)), Vector((-hx, y0 + hy, z))]
obj("Habaki", loft([box_ring(0.0, 0.0062, 0.0175, 0.0), box_ring(0.036, 0.0052, 0.0165, 0.0)]), BRASS)

# ---- tsuba (guard): oval disc 0.078 x 0.084, 0.006 thick, 20 sides; flat caps are planar n-gons
def ellipse(z, rx, ry, n, y0=0.0):
    return [Vector((rx * math.cos(2 * math.pi * k / n), y0 + ry * math.sin(2 * math.pi * k / n), z)) for k in range(n)]
obj("Tsuba", loft([ellipse(-0.006, 0.039, 0.042, 20), ellipse(0.0, 0.039, 0.042, 20)]), IRON)

# ---- tsuka (grip): oval, 0.26 m, waisted in the middle (handle swell), 12 sides
rings = []
for z, k in ((-0.006, 1.0), (-0.09, 0.93), (-0.18, 0.95), (-0.262, 1.02)):
    rings.append(ellipse(z, 0.0135 * k, 0.0175 * k, 12))
obj("Tsuka", loft(rings), WRAP)

# ---- kashira (pommel cap): short domed oval
obj("Kashira", loft([ellipse(-0.262, 0.0145, 0.0185, 12), ellipse(-0.278, 0.0118, 0.0152, 12)]), IRON)
