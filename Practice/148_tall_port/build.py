# Practice 148: the port recipe (144-147) with a TALLER port for steep branches: 2 columns x ROWS rows deleted,
# branch has 2*(2+ROWS) sides so its ring matches the hole. Env: P148E (elevation deg), P148R (rows 2 or 3), P148K.
import bpy, bmesh, math, os
from mathutils import Vector
E = float(os.environ.get('P148E', '75')); ROWS = int(os.environ.get('P148R', '2')); K = float(os.environ.get('P148K', '1.25'))
F = 0.3; N = 12; R = 0.2; RB = 0.085
NB = 2 * (2 + ROWS)
H = K * RB / math.cos(math.radians(E))
Z = [0.0] + [1.0 - H + 2 * H * i / ROWS for i in range(ROWS + 1)] + [2.0]
BUDGET = {"Tree_port": 240}
bm = bmesh.new()
rings = [[bm.verts.new((R * math.cos(2 * math.pi * j / N), R * math.sin(2 * math.pi * j / N), z)) for j in range(N)] for z in Z]
port = set()
for i in range(len(Z) - 1):
    for j in range(N):
        f = bm.faces.new((rings[i][j], rings[i][(j + 1) % N], rings[i + 1][(j + 1) % N], rings[i + 1][j]))
        if 1 <= i <= ROWS and j in (N - 1, 0): port.add(f)
def strip(loop):
    n = len(loop)
    for k in range((n - 2) // 2): bm.faces.new((loop[k], loop[k + 1], loop[n - 2 - k], loop[n - 1 - k]))
strip(rings[0][::-1]); strip(rings[-1])
inner = [rings[i][0] for i in range(2, ROWS + 1)]
mid = Vector((R, 0, 1.0))
for v in (rings[1][N - 1], rings[1][1], rings[ROWS + 1][N - 1], rings[ROWS + 1][1]):
    v.co = v.co.lerp(mid, F); xy = Vector((v.co.x, v.co.y)).normalized() * R; v.co.x, v.co.y = xy.x, xy.y
for f in port: bm.faces.remove(f)
for v in inner: bm.verts.remove(v)
hole = [e for e in bm.edges if e.is_boundary]
axis = Vector((math.cos(math.radians(E)), 0, math.sin(math.radians(E))))
side = Vector((0, 1, 0)); up = axis.cross(side)
base = Vector((R + 0.06, 0, 1.0))
br = []
for k, (t, r) in enumerate(((0.0, RB), (0.3, 0.075), (0.75, 0.06))):
    c = base + axis * t
    pts = [c + r * (math.cos(2 * math.pi * m / NB) * side + math.sin(2 * math.pi * m / NB) * up) for m in range(NB)]
    if k == 0: pts = [q + axis * ((R + 0.03 - q.x) / axis.x) for q in pts]
    br.append([bm.verts.new(q) for q in pts])
for k in range(len(br) - 1):
    for m in range(NB): bm.faces.new((br[k][m], br[k][(m + 1) % NB], br[k + 1][(m + 1) % NB], br[k + 1][m]))
strip(br[-1])
ring0 = [e for e in bm.edges if e.is_boundary and e not in hole]
bmesh.ops.bridge_loops(bm, edges=hole + ring0)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Tree_port"); bm.to_mesh(me)
o = bpy.data.objects.new("Tree_port", me); bpy.context.scene.collection.objects.link(o)
