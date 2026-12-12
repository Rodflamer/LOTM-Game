# Practice 147: 146's port recipe at other branch elevations (env P147E deg, P147K ring-spacing factor). 146 (145 + corners re-projected onto the trunk cylinder, r = R): 144: a branch joined to a trunk by a PORT (a 2x2 quad patch removed from the trunk, the branch's base
# ring bridged into the 8-vert hole) instead of a boolean (125a: boolean + triangulate = 8 slivers, 12 poles).
import bpy, bmesh, math
from mathutils import Vector, Matrix
import os
PROJECT = os.environ.get('P144', '1') == '1'
BUDGET = {"Tree_port": 200}
bm = bmesh.new()
E = float(os.environ.get('P147E', '45')); K = float(os.environ.get('P147K', '1.25'))
H = K * 0.085 / math.cos(math.radians(E))
N = 12; R = 0.2; Z = [0.0, 1.0 - H, 1.0, 1.0 + H, 2.0]
rings = [[bm.verts.new((R*math.cos(2*math.pi*j/N), R*math.sin(2*math.pi*j/N), z)) for j in range(N)] for z in Z]
J0 = N - 1                       # port spans columns 11,0,1 -> centred on angle 0 (+X)
port = set()
for i in range(len(Z)-1):
    for j in range(N):
        a, b = rings[i][j], rings[i][(j+1) % N]; c, d = rings[i+1][(j+1) % N], rings[i+1][j]
        f = bm.faces.new((a, b, c, d))
        if i in (1, 2) and j in (J0, 0): port.add(f)
def strip(loop):                 # 133a quad-strip cap over an even loop
    n = len(loop)
    for k in range((n-2)//2):
        bm.faces.new((loop[k], loop[k+1], loop[n-2-k], loop[n-1-k]))
strip(rings[0][::-1]); strip(rings[-1])
centre = rings[2][0]
F = float(os.environ.get('P145F', '0'))
for v in (rings[1][N-1], rings[1][1], rings[3][N-1], rings[3][1]):
    v.co = v.co.lerp(centre.co, F)
    xy = Vector((v.co.x, v.co.y)); xy = xy.normalized() * R
    v.co.x, v.co.y = xy.x, xy.y
for f in port: bm.faces.remove(f)
bm.verts.remove(centre)
hole = [e for e in bm.edges if e.is_boundary]
# branch: 45 deg up along +X, base ring just outside the trunk, 3 rings, quad-strip tip cap
axis = Vector((math.cos(math.radians(E)), 0, math.sin(math.radians(E))))
side = Vector((0, 1, 0)); up = axis.cross(side)
base = Vector((R + 0.06, 0, 1.0))
br = []
for k, (t, r) in enumerate(((0.0, 0.085), (0.3, 0.075), (0.75, 0.06))):
    c = base + axis * t
    pts = [c + r*(math.cos(2*math.pi*m/8)*side + math.sin(2*math.pi*m/8)*up) for m in range(8)]
    if PROJECT and k == 0:       # base ring projected along the branch axis onto a vertical plane just off the trunk
        pts = [q + axis * ((R + 0.03 - q.x) / axis.x) for q in pts]
    br.append([bm.verts.new(q) for q in pts])
for k in range(len(br)-1):
    for m in range(8):
        bm.faces.new((br[k][m], br[k][(m+1) % 8], br[k+1][(m+1) % 8], br[k+1][m]))
strip(br[-1])
ring0 = [e for e in bm.edges if e.is_boundary and e not in hole]
bmesh.ops.bridge_loops(bm, edges=hole + ring0)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Tree_port"); bm.to_mesh(me)
o = bpy.data.objects.new("Tree_port", me); bpy.context.scene.collection.objects.link(o)
