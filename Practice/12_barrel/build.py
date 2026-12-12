# Practice 12: wooden barrel. New technique: UVs, MEASURED. None of models 1-11 had UVs, so none could take a texture.
# The barrel body is a bulging lathe (12 staves x 6 rings). Its UVs are laid out two ways and measured:
#   A "Cylinder": one wrap, u = k/12 (seam on one stave edge), v = arc length  -> texels stretch with the radius
#   B "Staves":   every stave is its own island, its width at each ring proportional to that ring's radius
#                 (a trapezoid-ish strip, like the real planks)                -> uniform texel density
# Metric: per face, 3D area / UV area, normalised to the mean. 1.00 everywhere = uniform texel density.
# Caps are planar projections at the same density; hoops are separate cylinders with their own UVs.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Barrel": 340, "Hoops": 200}
PACK = True   # model_check packs the islands into 0-1
N = 12
PROF = [(0.27, 0.0), (0.30, 0.15), (0.32, 0.30), (0.32, 0.45), (0.30, 0.60), (0.27, 0.75)]  # radius, height (m)

def mat(name, rgb, metal=0.0, rough=0.7):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    return m

WOOD, IRON = mat("Wood", (0.45, 0.28, 0.14)), mat("Iron", (0.2, 0.2, 0.22), 0.7, 0.45)

def arc_lengths(prof):
    s = [0.0]
    for (r0, z0), (r1, z1) in zip(prof, prof[1:]):
        s.append(s[-1] + math.hypot(r1 - r0, z1 - z0))
    return s

def barrel(mode):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    rings = [[bm.verts.new((r * math.cos(2 * math.pi * k / N), r * math.sin(2 * math.pi * k / N), z)) for k in range(N)] for r, z in PROF]
    S = arc_lengths(PROF)
    TX = 1.0 / (2 * math.pi * 0.32)          # texels per metre (whole circumference at the bulge = 1 UV unit)
    side = []
    for i in range(len(PROF) - 1):
        for k in range(N):
            f = bm.faces.new((rings[i][k], rings[i][(k + 1) % N], rings[i + 1][(k + 1) % N], rings[i + 1][k]))
            side.append(f)
            for lp in f.loops:
                ii = i if lp.vert in rings[i] else i + 1
                kk = rings[ii].index(lp.vert)
                if kk == 0 and lp.vert is rings[ii][0] and lp.vert is not f.verts[0] and k == N - 1:
                    kk = N  # the closing column: u = 1, not 0 (that is the seam)
                if k == N - 1 and kk == 0:
                    kk = N
                r = PROF[ii][0]
                if mode == "Cylinder":
                    u = kk / N
                else:  # stave islands: each stave centred in its own column, width proportional to the ring radius
                    w = 2 * math.pi * r / N * TX               # stave width in UV at this ring
                    col = k * (2 * math.pi * 0.32 / N * TX) * 1.08   # column pitch (widest stave + 8% padding)
                    u = col + (w / 2 if kk != k else -w / 2) + (2 * math.pi * 0.32 / N * TX) * 0.54
                v = S[ii] * TX
                lp[uv].uv = (u, v)
    caps = []
    for ring, z, sgn in ((rings[0], PROF[0][1], -1), (rings[-1], PROF[-1][1], 1)):
        f = bm.faces.new(ring[::-1] if sgn < 0 else ring)
        caps.append(f)
        for lp in f.loops:  # planar projection at the same density, placed beside the staves
            co = lp.vert.co
            lp[uv].uv = (1.5 + co.x * TX + (0.6 if sgn > 0 else 0), 0.3 + co.y * TX)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in side:
        f.smooth = True
    for f in caps:
        f.smooth = False
    me = bpy.data.meshes.new("Barrel" + mode)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new("Barrel" if mode == "Staves" else "BarrelA", me)
    o.data.materials.append(WOOD)
    bpy.context.scene.collection.objects.link(o)
    return o

def density(o, only_quads=True):
    me = o.data
    uvl = me.uv_layers.active.data
    ratios = []
    for p in me.polygons:
        if only_quads and p.loop_total != 4:
            continue
        pts = [uvl[li].uv for li in p.loop_indices]
        a_uv = 0.0
        for i in range(len(pts)):
            x0, y0 = pts[i]
            x1, y1 = pts[(i + 1) % len(pts)]
            a_uv += x0 * y1 - x1 * y0
        a_uv = abs(a_uv) / 2
        if a_uv > 1e-12:
            ratios.append(p.area / a_uv)
    m = sum(ratios) / len(ratios)
    rs = [r / m for r in ratios]
    return min(rs), max(rs)

A = barrel("Cylinder")
B = barrel("Staves")
a0, a1 = density(A)
b0, b1 = density(B)
print("UV_DENSITY cylinder wrap %.2f..%.2f | stave islands %.2f..%.2f (3D/UV area per face, 1.00 = uniform)" % (a0, a1, b0, b1))
bpy.data.objects.remove(A)

# hoops: two iron bands, 4 mm proud of the wood at their height (no z-fight), each a closed ring tube
def hoop(bm, z, r, h=0.05, t=0.008, n=N):
    rin, rout = r + 0.004, r + 0.004 + t
    v = [[bm.verts.new((rr * math.cos(2 * math.pi * k / n), rr * math.sin(2 * math.pi * k / n), zz)) for k in range(n)] for rr, zz in ((rin, z - h / 2), (rout, z - h / 2), (rout, z + h / 2), (rin, z + h / 2))]
    for a in range(4):
        b = (a + 1) % 4
        for k in range(n):
            bm.faces.new((v[a][k], v[a][(k + 1) % n], v[b][(k + 1) % n], v[b][k]))
bm = bmesh.new()
hoop(bm, 0.12, 0.297)
hoop(bm, 0.63, 0.297)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Hoops")
bm.to_mesh(me)
bm.free()
o = bpy.data.objects.new("Hoops", me)
o.data.materials.append(IRON)
bpy.context.scene.collection.objects.link(o)
