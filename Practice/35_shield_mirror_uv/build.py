# Practice 35: kite shield. New technique: MIRRORED (OVERLAPPING) UVs, measured.
# A symmetric prop can let its left half reuse the right half's texture space: both halves map to the same UV
# island, so the texture spends its pixels on half the surface. Compared, both packed into 0-1 with the same margin:
#   A unique UVs (whole shield unwrapped and packed)
#   B mirrored UVs (right half unwrapped and packed, left half's UVs = the right half's, mirrored)
# Measured: texel density (px per metre at 1024), UV fill, overlap share, and the seam on the centre line
# (UV distance between the two sides' corners at the same centre-line vertex: 0 = the halves meet without a seam).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Shield": 400}
W, H, BULGE, T = 0.5, 0.75, 0.08, 0.03   # half-width, half-height, front bulge, thickness

def outline(n=10):
    # right-half kite outline from top centre, round shoulder, down to the bottom point
    pts = []
    for i in range(n + 1):
        u = i / n
        if u < 0.35:   # top edge curving to the shoulder
            a = (u / 0.35) * math.pi / 2
            pts.append((W * math.sin(a), H * 0.55 + 0.15 * H * math.cos(a)))
        else:           # taper to the point
            k = (u - 0.35) / 0.65
            pts.append((W * (1 - k) ** 1.3, H * 0.55 - (H * 1.55) * k))
    return pts

def build_half():
    bm = bmesh.new()
    pts = outline()
    rows = 4
    grid = []
    for j in range(rows + 1):          # from the centre line (x=0) outward to the outline
        f = j / rows
        row = []
        for (x, z) in pts:
            xx = x * f
            y = -BULGE * (1 - f * f)   # front face bulges toward -Y... modelled facing +Y below (rotated at the end)
            row.append(bm.verts.new((xx, y, z)))
        grid.append(row)
    for j in range(rows):
        for i in range(len(pts) - 1):
            a, b, c, d = grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i]
            if j == 0 and False: pass
            bm.faces.new((a, b, c, d))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    return bm

def make(mirrored_uv):
    bm = build_half()
    me = bpy.data.meshes.new("Shield"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("Shield", me); bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o; o.select_set(True)
    if mirrored_uv: unwrap_pack()
    m = o.modifiers.new("M", "MIRROR"); m.use_axis[0] = True; m.use_mirror_merge = True; m.merge_threshold = 1e-4
    bpy.ops.object.modifier_apply(modifier="M")
    if not mirrored_uv: unwrap_pack()
    s = o.modifiers.new("S", "SOLIDIFY"); s.thickness = T; s.offset = 1
    bpy.ops.object.modifier_apply(modifier="S")
    return o

def unwrap_pack():
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.0)
    bpy.ops.uv.pack_islands(margin=0.01)
    bpy.ops.object.mode_set(mode="OBJECT")
def stats(o, label):
    me = o.data; uv = me.uv_layers.active.data
    area3 = sum(p.area for p in me.polygons)
    def uvarea(p):
        cs = [uv[li].uv for li in p.loop_indices]; s = 0
        for i in range(len(cs)): s += cs[i].x * cs[(i + 1) % len(cs)].y - cs[(i + 1) % len(cs)].x * cs[i].y
        return abs(s) / 2
    uva = sum(uvarea(p) for p in me.polygons)
    # raster fill + overlap at 256
    N = 256; grid = [0] * (N * N)
    for p in me.polygons:
        cs = [uv[li].uv for li in p.loop_indices]
        xs = [c.x for c in cs]; ys = [c.y for c in cs]
        for gx in range(max(0, int(min(xs) * N)), min(N, int(max(xs) * N) + 1)):
            for gy in range(max(0, int(min(ys) * N)), min(N, int(max(ys) * N) + 1)):
                px, py = (gx + 0.5) / N, (gy + 0.5) / N; inside = False
                for i in range(len(cs)):
                    a, b = cs[i], cs[(i + 1) % len(cs)]
                    if (a.y > py) != (b.y > py) and px < (b.x - a.x) * (py - a.y) / (b.y - a.y) + a.x: inside = not inside
                if inside: grid[gy * N + gx] += 1
    used = sum(1 for g in grid if g); over = sum(1 for g in grid if g > 1)
    dens = 1024 * math.sqrt(uva / area3)   # px per metre if each face's UV area were spread evenly
    print("MIRRORUV %-10s faces %d | 3D area %.3f m2 | texel density %.0f px/m at 1024 | UV fill %.0f%% | overlapping %.0f%% of used texels" % (label, len(me.polygons), area3, dens, 100 * used / (N * N), 100 * over / max(1, used)))
    return dens

o = make(True)
dB = stats(o, "mirrored")
uv = o.data.uv_layers.active.data; spread = 0; by_v = {}
for p in o.data.polygons:
    for li in p.loop_indices:
        v = o.data.loops[li].vertex_index
        if abs(o.data.vertices[v].co.x) < 1e-5: by_v.setdefault(v, []).append(uv[li].uv.copy())
for v, us in by_v.items(): spread = max(spread, max((a - b).length for a in us for b in us))
print("MIRRORUV mirrored centre-line UV spread %.4f (0 = no seam: both sides sample the same texel)" % spread)
bpy.data.objects.remove(o)
o = make(False)
dA = stats(o, "unique")
print("MIRRORUV density gain from mirroring: x%.2f (texture memory for the same density: %.0f%%)" % (dB / dA, 100 * (dA / dB) ** 2))
bpy.data.objects.remove(o)
o = make(True)   # keep the mirrored version
