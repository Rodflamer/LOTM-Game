# Practice 09: bearded hand axe. New technique: a BLADE AS A THICKNESS FIELD.
# The head is a grid over its side profile (x from the eye to the edge, v from bottom to top contour), with the two
# faces offset by +-thickness(x)/2. Thickness tapers 24 mm at the eye to 1 mm at the cutting edge, so the bevel is
# real geometry, not a texture. Rims join the two faces round the outline, so it is one closed shell.
# The haft is a gently curved oval sweep (centre line as a function, like the bow).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Head": 320, "Haft": 200, "Wedge": 24}

def mat(name, rgb, metal=0.0, rough=0.5):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    return m

STEEL, WOOD = mat("Steel", (0.55, 0.56, 0.6), 0.6, 0.35), mat("Wood", (0.35, 0.22, 0.12), 0.0, 0.7)

def obj(name, bm, m, smooth=False):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(m)
    for p in o.data.polygons:
        p.use_smooth = smooth
    bpy.context.scene.collection.objects.link(o)
    return o

def ss(x):
    x = max(0.0, min(1.0, x))
    return x * x * (3 - 2 * x)

# ---------------------------------------------------------------- head (x along the blade, z up, y = thickness)
L = 0.15          # eye centre to cutting edge
NX, NV = 12, 1    # stations along the blade; ONE across the height: thickness only changes along x, so height cuts were wasted
HAFT_TOP = 0.70   # head sits at the top of the haft
def top(x):      # top contour rises slightly towards the edge
    return 0.028 + 0.012 * x / L
def bottom(x):   # the beard: drops away in the outer half, hooking down at the edge
    return -0.028 - 0.075 * ss((x / L - 0.35) / 0.65) ** 1.4
def thick(x):    # 24 mm at the eye -> 1 mm at the edge, mostly in the last 40% (a convex bevel)
    u = x / L
    return 0.001 + 0.023 * (1 - ss((u - 0.15) / 0.85)) ** 1.6

bm = bmesh.new()
side = {}
for s in (-1, 1):
    side[s] = []
    for i in range(NX + 1):
        x = -0.02 + (L + 0.02) * i / NX   # start 2 cm behind the eye centre (the poll)
        row = []
        for j in range(NV + 1):
            z = bottom(max(x, 0)) + (top(max(x, 0)) - bottom(max(x, 0))) * j / NV
            row.append(bm.verts.new(Vector((x, s * thick(max(x, 0)) / 2, HAFT_TOP + z))))
        side[s].append(row)
for s in (-1, 1):  # the two faces
    g = side[s]
    for i in range(NX):
        for j in range(NV):
            f = (g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1])
            bm.faces.new(f if s > 0 else f[::-1])
A, B = side[-1], side[1]
for i in range(NX):  # top and bottom rims
    bm.faces.new((A[i][NV], B[i][NV], B[i + 1][NV], A[i + 1][NV]))
    bm.faces.new((A[i][0], A[i + 1][0], B[i + 1][0], B[i][0]))
for j in range(NV):  # poll (back) and cutting edge (front, 1 mm wide strip)
    bm.faces.new((A[0][j], A[0][j + 1], B[0][j + 1], B[0][j]))
    bm.faces.new((A[NX][j], B[NX][j], B[NX][j + 1], A[NX][j + 1]))
obj("Head", bm, STEEL)

# ---------------------------------------------------------------- haft: curved oval sweep, flared at the butt
N, SEG = 8, 10
def centre(t):   # t 0 (butt) .. 1 (top); a slight S so it reads as a hand-cut haft
    return Vector((0.012 * math.sin(math.pi * t) - 0.006 * math.sin(2 * math.pi * t), 0, 0.02 + 0.71 * t))
def radius(t):   # 17 mm at the butt flare, 13 mm mid, 15 mm under the head
    return 0.013 + 0.005 * math.exp(-t * 18) + 0.002 * ss((t - 0.8) / 0.2)
bm = bmesh.new()
rings = []
for k in range(SEG + 1):
    t = k / SEG
    c = centre(t)
    d = (centre(min(1, t + 0.01)) - centre(max(0, t - 0.01))).normalized()
    n = Vector((0, 1, 0)).cross(d).normalized()   # in-plane normal
    b = d.cross(n)
    r = radius(t)
    rings.append([bm.verts.new(c + n * r * 1.25 * math.cos(2 * math.pi * a / N) + b * r * 0.8 * math.sin(2 * math.pi * a / N)) for a in range(N)])
for k in range(SEG):
    for a in range(N):
        bm.faces.new((rings[k][a], rings[k][(a + 1) % N], rings[k + 1][(a + 1) % N], rings[k + 1][a]))
bm.faces.new(rings[0][::-1])
bm.faces.new(rings[-1])
obj("Haft", bm, WOOD, smooth=True)

# ---------------------------------------------------------------- wedge on top of the haft (closes the eye visually)
bm = bmesh.new()
w, d, h = 0.004, 0.02, 0.012
vs = [bm.verts.new(Vector(p)) for p in ((-d / 2, -w, 0), (d / 2, -w, 0), (d / 2, w, 0), (-d / 2, w, 0), (-d / 2, 0, h), (d / 2, 0, h))]
z0 = HAFT_TOP + 0.027
for v in vs:
    v.co.z += z0
for f in ((0, 3, 2, 1), (0, 1, 5, 4), (2, 3, 4, 5), (1, 2, 5), (3, 0, 4)):
    bm.faces.new([vs[i] for i in f])
obj("Wedge", bm, WOOD)
