# Practice 13: three-legged stool, ONE object (seat + splayed legs + rungs merged), UVs by Blender's Smart UV Project,
# then packed by model_check (PACK = True). Question: is the automatic unwrap good enough for a prop like this?
# model_check's UV stage reports bounds, fill, overlap and texel density.
import bpy, bmesh, math
from mathutils import Vector, Matrix

BUDGET = {"Stool": 300}
PACK = True
UV_MARGIN = 0.012

def mat(name, rgb, rough=0.65):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    return m

WOOD = mat("Wood", (0.5, 0.33, 0.17))
bm = bmesh.new()

# seat: 10-sided disc 3.5 cm thick, slightly dished top (centre 6 mm lower)
N, R, Z0, T = 10, 0.18, 0.45, 0.035
bot = [bm.verts.new((R * math.cos(2 * math.pi * k / N), R * math.sin(2 * math.pi * k / N), Z0)) for k in range(N)]
top = [bm.verts.new((R * math.cos(2 * math.pi * k / N), R * math.sin(2 * math.pi * k / N), Z0 + T)) for k in range(N)]
mid = [bm.verts.new((0.55 * R * math.cos(2 * math.pi * k / N), 0.55 * R * math.sin(2 * math.pi * k / N), Z0 + T - 0.004)) for k in range(N)]
cen = bm.verts.new((0, 0, Z0 + T - 0.006))
for k in range(N):
    j = (k + 1) % N
    bm.faces.new((bot[k], bot[j], top[j], top[k]))     # rim
    bm.faces.new((top[k], top[j], mid[j], mid[k]))     # outer top ring
    bm.faces.new((mid[k], mid[j], cen))                # dish
bm.faces.new(bot[::-1])                                # flat underside

# legs: 3 tapered square posts splayed 12 deg outwards, top inside the seat underside (welded visually, not merged)
def post(base, top_, wb, wt):
    d = (top_ - base).normalized()
    side = d.cross(Vector((0, 0, 1)))
    if side.length < 1e-6:
        side = Vector((1, 0, 0))
    side.normalize()
    fwd = d.cross(side).normalized()
    ring = lambda c, w: [bm.verts.new(c + (side * sx + fwd * sy) * w / 2) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    a, b = ring(base, wb), ring(top_, wt)
    for i in range(4):
        bm.faces.new((a[i], a[(i + 1) % 4], b[(i + 1) % 4], b[i]))
    bm.faces.new(a[::-1])
    bm.faces.new(b)
legs = []
for k in range(3):
    ang = 2 * math.pi * k / 3 + math.pi / 6
    top_ = Vector((0.11 * math.cos(ang), 0.11 * math.sin(ang), Z0 + 0.01))
    base = Vector((0.2 * math.cos(ang), 0.2 * math.sin(ang), 0.0))
    post(base, top_, 0.034, 0.03)
    legs.append((base, top_))
# rungs between the legs at 18 cm
for k in range(3):
    (b0, t0), (b1, t1) = legs[k], legs[(k + 1) % 3]
    u = 0.18 / (Z0 + 0.01)
    post(b0.lerp(t0, u), b1.lerp(t1, u), 0.018, 0.018)

bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Stool")
bm.to_mesh(me)
bm.free()
o = bpy.data.objects.new("Stool", me)
o.data.materials.append(WOOD)
bpy.context.scene.collection.objects.link(o)
for p in me.polygons:
    p.use_smooth = False

# Smart UV Project (angle limit 66 deg, island margin 0: packing is done by model_check)
bpy.context.view_layer.objects.active = o
o.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.0, scale_to_bounds=False)
bpy.ops.object.mode_set(mode="OBJECT")
