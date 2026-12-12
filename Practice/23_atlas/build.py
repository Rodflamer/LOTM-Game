# Practice 23: three props (crate, barrel, sack) sharing ONE texture atlas and ONE material. New technique: ATLASING.
# In Roblox each MeshPart with its own texture is its own draw + its own texture download; props that share one atlas
# (and one SurfaceAppearance/Texture) batch and stream once. Steps: Smart UV each prop, pack ALL of them together in
# one 0-1 space (multi-object edit mode), then measure ACROSS the props: overlap between any islands, fill, and
# whether texel density is consistent between the props (a small sack must not get the same texture area as a crate).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Crate": 60, "Barrel": 200, "Sack": 200}
ATLAS = bpy.data.materials.new("PropsAtlas")
ATLAS.use_nodes = True
ATLAS.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.5, 0.38, 0.25, 1)

def obj(name, bm, smooth=False, x=0.0):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(ATLAS)
    bpy.context.scene.collection.objects.link(o)
    for p in me.polygons:
        p.use_smooth = smooth
    o.location.x = x
    return o

# crate: a bevelled box 0.6 m
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=0.6)
bmesh.ops.translate(bm, vec=(0, 0, 0.3), verts=bm.verts)
bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.02, segments=1, affect="EDGES")
crate = obj("Crate", bm, x=0.0)
# barrel: 10-sided bulging lathe 0.75 m
bm = bmesh.new()
N, prof = 10, [(0.25, 0.0), (0.29, 0.2), (0.3, 0.37), (0.29, 0.55), (0.25, 0.75)]
rings = [[bm.verts.new((r * math.cos(2 * math.pi * k / N), r * math.sin(2 * math.pi * k / N), z)) for k in range(N)] for r, z in prof]
for a, b in zip(rings, rings[1:]):
    for k in range(N):
        bm.faces.new((a[k], a[(k + 1) % N], b[(k + 1) % N], b[k]))
bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
barrel = obj("Barrel", bm, smooth=True, x=0.9)
# sack: a squashed, lumpy sphere 0.45 m
bm = bmesh.new()
bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=7, radius=0.22)
for v in bm.verts:
    v.co.z = v.co.z * 0.75 + 0.17 + 0.02 * math.sin(v.co.x * 40)
    if v.co.z > 0.3:
        v.co.x *= 0.6; v.co.y *= 0.6            # tied neck
sack = obj("Sack", bm, smooth=True, x=1.7)

props = [crate, barrel, sack]
# 1) Smart UV each prop separately
for o in props:
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.0, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")
# 2) pack ALL props together into one 0-1 atlas (multi-object edit mode keeps relative island scale = shared density)
bpy.ops.object.select_all(action="DESELECT")
for o in props:
    o.select_set(True)
bpy.context.view_layer.objects.active = crate
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT")
# Smart UV scaled each prop to ITS OWN 0-1 first (v1: crate 1.61, barrel 1.05, sack 0.35 = a 4.6x density gap).
# Average Island Scale across ALL selected objects makes texels per metre equal before packing.
bpy.ops.uv.average_islands_scale()
bpy.ops.uv.pack_islands(margin=0.01, rotate=True)
bpy.ops.object.mode_set(mode="OBJECT")

# 3) measure across the atlas: overlap between ANY props' islands, fill, per-prop texel density (3D area / UV area)
RAS = 256
grid = bytearray(RAS * RAS)
dens = {}
for o in props:
    me = o.data
    uvl = me.uv_layers.active.data
    ratios = []
    for p in me.polygons:
        pts = [uvl[li].uv.copy() for li in p.loop_indices]
        a = abs(sum(pts[i].x * pts[(i + 1) % len(pts)].y - pts[(i + 1) % len(pts)].x * pts[i].y for i in range(len(pts)))) / 2
        if a > 1e-12:
            ratios.append(p.area / a)
        for i in range(1, len(pts) - 1):
            A, B, C = pts[0], pts[i], pts[i + 1]
            den = (B.y - C.y) * (A.x - C.x) + (C.x - B.x) * (A.y - C.y)
            if abs(den) < 1e-14:
                continue
            for y in range(max(0, int(min(A.y, B.y, C.y) * RAS)), min(RAS - 1, int(max(A.y, B.y, C.y) * RAS)) + 1):
                for x in range(max(0, int(min(A.x, B.x, C.x) * RAS)), min(RAS - 1, int(max(A.x, B.x, C.x) * RAS)) + 1):
                    px, py = (x + 0.5) / RAS, (y + 0.5) / RAS
                    l1 = ((B.y - C.y) * (px - C.x) + (C.x - B.x) * (py - C.y)) / den
                    l2 = ((C.y - A.y) * (px - C.x) + (A.x - C.x) * (py - C.y)) / den
                    if l1 >= 0 and l2 >= 0 and l1 + l2 <= 1:
                        grid[y * RAS + x] = min(255, grid[y * RAS + x] + 1)
    ratios.sort()
    dens[o.name] = ratios[len(ratios) // 2]
m = sum(dens.values()) / len(dens)
print("ATLAS 3 props, 1 material | fill %.2f | overlap px %d | median texel density per prop (vs mean): %s" % (
    sum(1 for v in grid if v) / (RAS * RAS), sum(1 for v in grid if v > 1), ", ".join("%s %.2f" % (k, v / m) for k, v in dens.items())))
