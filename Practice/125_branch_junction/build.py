# Practice 125: A BRANCH JOINING A TRUNK (tree, pipe tee, horn on a head, limb on a body). Trunk n12 r0.2 h2, branch
# n8 r0.08 len 0.8 at 45 deg. Three joins: (a) OVERLAP: two closed meshes, branch end buried in the trunk;
# (b) BOOLEAN union (exact) as it comes; (c) boolean + cleanup (triangulate the n-gons, dissolve degenerate).
# Measured with the audit's own checks on each, plus hidden area (interior faces the player can never see).
import bpy, bmesh, math
from mathutils import Vector, Matrix

def cyl(name, n, r, h, mat):
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=n, radius1=r, radius2=r, depth=h)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); o.matrix_world = mat; return o

def trunk(name): return cyl(name, 12, 0.2, 2.0, Matrix.Translation((0, 0, 1.0)))
def branch(name):
    m = Matrix.Translation((0.05, 0, 1.0)) @ Matrix.Rotation(math.radians(45), 4, 'Y') @ Matrix.Translation((0, 0, 0.4))
    return cyl(name, 8, 0.08, 0.8, m)

def apply_all(o):
    bpy.context.view_layer.objects.active = o
    for mo in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=mo.name)
    o.data.transform(o.matrix_world); o.matrix_world = Matrix()

# (a) overlap: join two closed meshes without a boolean
t = trunk("Tree_overlap"); b = branch("tmpb")
for ob in (t, b): ob.data.transform(ob.matrix_world); ob.matrix_world = Matrix()
bh = sum(q.area for q in b.data.polygons if Vector((q.center.x, q.center.y, 0)).length < 0.2 * math.cos(math.pi / 12) - 1e-4)
bt = sum(q.area for q in b.data.polygons)
print("JNC overlap: branch area buried inside the trunk %.4f of %.4f (%.0f%%)" % (bh, bt, 100 * bh / bt))
bpy.ops.object.select_all(action='DESELECT'); t.select_set(True); b.select_set(True); bpy.context.view_layer.objects.active = t
bpy.ops.object.join()
# hidden area: faces of the branch whose centre is inside the trunk

# (b) boolean union
t2 = trunk("Tree_boolean"); b2 = branch("cutter")
mo = t2.modifiers.new("B", 'BOOLEAN'); mo.operation = 'UNION'; mo.solver = 'EXACT'; mo.object = b2
apply_all(t2); bpy.data.objects.remove(b2)

# (c) boolean + cleanup
t3 = trunk("Tree_bool_clean"); b3 = branch("cutter2")
mo = t3.modifiers.new("B", 'BOOLEAN'); mo.operation = 'UNION'; mo.solver = 'EXACT'; mo.object = b3
apply_all(t3); bpy.data.objects.remove(b3)
bm = bmesh.new(); bm.from_mesh(t3.data)
bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=1e-4)
side = [f for f in bm.faces if len(f.verts) > 4 and abs(f.normal.z) < 0.99]          # keep flat caps as n-gons? no: triangulate all n-gons
bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], quad_method='BEAUTY', ngon_method='BEAUTY')
bm.to_mesh(t3.data); bm.free()

BUDGET = {"Tree_overlap": 300, "Tree_boolean": 300, "Tree_bool_clean": 300}
for o in (t, t2, t3):
    o.location.x += {"Tree_overlap": 0, "Tree_boolean": 1.5, "Tree_bool_clean": 3.0}[o.name]
