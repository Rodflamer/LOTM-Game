# 141: verify the quad-warp metric: 5 planks, 4 segments each, twisted 0/2/5/10/20 deg per segment
import bpy, bmesh, math
from mathutils import Vector, Matrix
BUDGET = {}
for i, tw in enumerate((0, 2, 5, 10, 20)):
    bm = bmesh.new()
    rows = []
    for k in range(5):
        R = Matrix.Rotation(math.radians(tw * k), 3, 'Y')
        rows.append([bm.verts.new(R @ Vector((x, k * 0.25, 0)) + Vector((i * 0.6, 0, 0))) for x in (-0.15, 0.15)])
    for k in range(4):
        bm.faces.new((rows[k][0], rows[k][1], rows[k + 1][1], rows[k + 1][0]))
    me = bpy.data.meshes.new(f"Twist_{tw}"); bm.to_mesh(me)
    o = bpy.data.objects.new(f"Twist_{tw}", me); bpy.context.scene.collection.objects.link(o)
    BUDGET[o.name] = 8
