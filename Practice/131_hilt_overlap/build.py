# Practice 131: A TWO-HANDED HILT BUILT FROM OVERLAPPING PIECES, WITH THE OVERLAP AUDITED (129a's BVH check in use).
# Grip long enough for two blocky hands 0.25 apart (A122) + margins; guard and pommel overlap the grip ends.
# Report per piece tris, BVH face pairs per piece pair (declared overlaps), and how much grip length is hidden.
import bpy, bmesh, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree

HAND_W, GAP = 0.28, 0.25            # blocky hand height along the grip (0.28) and centre gap
GRIP_L = GAP + HAND_W + 2 * 0.06    # two hands + 0.06 margins each end
BUDGET = {"Grip": 40, "Guard": 40, "Pommel": 60}

def link(name, bm):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o

# grip: 8-sided cylinder (130a: 8 sides is the cheap round), ends buried 0.04 into guard and pommel
bm = bmesh.new()
bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=8, radius1=0.07, radius2=0.07, depth=GRIP_L + 0.08)
grip = link("Grip", bm)
# guard: chamfered bar across the top of the grip
bm = bmesh.new(); r = bmesh.ops.create_cube(bm, size=1.0)
bmesh.ops.scale(bm, vec=(0.7, 0.16, 0.1), verts=r["verts"])
bmesh.ops.bevel(bm, geom=[e for e in bm.edges if abs(e.verts[0].co.x - e.verts[1].co.x) > 0.5], offset=0.03, segments=1, affect='EDGES')
bmesh.ops.translate(bm, vec=(0, 0, GRIP_L / 2 + 0.05), verts=bm.verts)
guard = link("Guard", bm)
# pommel: low-poly sphere at the bottom
# v1 was an 8x5 UV sphere: 64 tris (over budget) with two 8-valence poles; v2 = a cube with every edge chamfered
bm = bmesh.new(); r = bmesh.ops.create_cube(bm, size=0.19)
bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.045, segments=1, affect='EDGES')
bmesh.ops.translate(bm, vec=(0, 0, -GRIP_L / 2 - 0.06), verts=bm.verts)
pommel = link("Pommel", bm)

def tree(o):
    bm = bmesh.new(); bm.from_mesh(o.data); t = BVHTree.FromBMesh(bm); bm.free(); return t
T = {o.name: tree(o) for o in (grip, guard, pommel)}
for a, b in (("Grip", "Guard"), ("Grip", "Pommel"), ("Guard", "Pommel")):
    print("HILT  overlap %s/%s: %d face pairs" % (a, b, len(T[a].overlap(T[b]))))
vis = GRIP_L
print("HILT  grip length %.3f (hands need %.3f), visible between guard and pommel %.3f" % (GRIP_L, GAP + HAND_W, GRIP_L + 0.08 - 0.04 - (0.1 - 0.06 + 0.04)))
for o in (grip, guard, pommel):
    print("HILT  %s tris %d" % (o.name, sum(len(p.vertices) - 2 for p in o.data.polygons)))
