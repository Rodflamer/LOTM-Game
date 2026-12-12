# Practice 33: hex nut. New technique: the SHARP-ANGLE THRESHOLD (auto smooth) as a measured trade.
# Every hard edge splits its vertices in the exported mesh (one copy per normal), so the threshold sets both the
# GPU vertex count and the shading quality. Swept 15..90 deg on a chamfered hex nut with a 16-sided bore:
#   verts  = unique (position, normal) pairs = what the GLB/Roblox actually stores
#   flat-face error = how far the corner normals on the 6 flat sides and 2 caps lean from the true face normal
#                     (a flat face shaded with bent normals shows a gradient), area-weighted mean and worst
#   bore error = the 16-sided bore should look ROUND: lean between its corner normals and the true radial normal
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"HexNut": 300}
R_OUT, R_IN, H, CH = 0.5, 0.26, 0.35, 0.04   # across-corners radius, bore radius, height, chamfer

bm = bmesh.new()
def ring(n, r, z, rot=0): return [bm.verts.new((r * math.cos(rot + 2 * math.pi * i / n), r * math.sin(rot + 2 * math.pi * i / n), z)) for i in range(n)]
def bridge(A, B):
    for i in range(len(A)): bm.faces.new((A[i], A[(i + 1) % len(A)], B[(i + 1) % len(B)], B[i]))
# outer hex with a chamfer at top and bottom (6 sides), bore 16 sides; caps bridge hex(6) -> bore(16) via 16-gon hex resample
def hex16(r, z):   # 16 points ON the hexagon (so caps are quads between matching rings)
    pts = []
    for i in range(16):
        a = 2 * math.pi * i / 16; k = math.floor(a / (math.pi / 3)); a0, a1 = k * math.pi / 3, (k + 1) * math.pi / 3
        p0, p1 = Vector((math.cos(a0), math.sin(a0))), Vector((math.cos(a1), math.sin(a1))); d = Vector((math.cos(a), math.sin(a)))
        # intersect ray d with segment p0-p1
        e = p1 - p0; t = (p0.x * e.y - p0.y * e.x) / (d.x * e.y - d.y * e.x)
        pts.append(bm.verts.new((d.x * t * r, d.y * t * r, z)))
    return pts
ob0, ot0 = hex16(R_OUT, CH), hex16(R_OUT, H - CH)
cb, ct = hex16(R_OUT - CH, 0), hex16(R_OUT - CH, H)
ib, it = ring(16, R_IN, 0), ring(16, R_IN, H)
bridge(ob0, ot0); bridge(ot0, ct); bridge(cb, ob0)       # sides + chamfers
bridge(ct, it); bridge(ib, cb); bridge(it, ib)           # caps + bore
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
# the 16-point hex sides are collinear runs: dissolve nothing (keeps quads); recalc normals outward
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("HexNut"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("HexNut", me); bpy.context.scene.collection.objects.link(o)
for p in me.polygons: p.use_smooth = True

def measure(angle):
    me.set_sharp_from_angle(angle=math.radians(angle))
    cn = me.corner_normals
    keys = set()
    flat_e = flat_w = flat_max = 0.0; bore = 0.0
    for p in me.polygons:
        c = p.center; is_bore = Vector((c.x, c.y)).length < R_IN + 0.01 and 0.01 < c.z < H - 0.01
        for li in p.loop_indices:
            v = me.loops[li].vertex_index; n = Vector(cn[li].vector)
            keys.add((v, round(n.x, 3), round(n.y, 3), round(n.z, 3)))
            if is_bore:
                co = me.vertices[v].co; true = Vector((-co.x, -co.y, 0)).normalized()
                bore = max(bore, math.degrees(n.angle(true)))
            else:
                a = math.degrees(n.angle(p.normal)); flat_e += a * p.area; flat_w += p.area; flat_max = max(flat_max, a)
    return len(keys), flat_e / flat_w, flat_max, bore

print("NUT %d verts in the mesh, %d tris" % (len(me.vertices), sum(len(p.vertices) - 2 for p in me.polygons)))
for ang in (15, 25, 30, 35, 45, 60, 90):
    v, fm, fx, b = measure(ang)
    print("NUT sharp above %2d deg: %3d stored verts | flat-face normal lean mean %.1f worst %.1f deg | bore lean worst %.1f deg" % (ang, v, fm, fx, b))
me.set_sharp_from_angle(angle=math.radians(30))
