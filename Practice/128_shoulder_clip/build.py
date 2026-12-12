# Practice 128: MODELLING A BLOCKY ARM SO IT CAN SWING INWARD (A119: the default blocky upper arm digs 0.44 into the
# chest when rolled 30 deg in). Front-view 2D study (the roll happens in the XY plane):
# torso = box x in [-0.706, 0.706]; arm = 0.723 wide x 1.14 tall box hanging at x = 1.067, its top at the torso top.
# Variables: pivot depth below the arm top (d), and rounding of the arm's top-inner corner (radius c, a quarter
# circle). Roll inward theta about the pivot; overlap = deepest arm point inside the torso (x < 0.706, below its top).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Arm_rounded": 200}
W, H, AX, TX = 0.723, 1.141, 1.067, 0.706

def outline(c, n=24, ax=None):
    ax = AX if ax is None else ax
    """arm outline points (x, y), y=0 at the arm top, hanging down; top-inner corner rounded by c"""
    x0, x1 = ax - W / 2, ax + W / 2; pts = []
    for i in range(n + 1):                                   # bottom, outer side, top
        t = i / n; pts += [(x0 + (x1 - x0) * t, -H), (x1, -H * (1 - t)), (x1 - (x1 - x0 - c) * t, 0.0)]
    for i in range(n + 1):                                   # inner side
        pts.append((x0, -c - (H - c) * i / n))
    for i in range(n + 1):                                   # rounded corner, centre (x0 + c, -c)
        a = math.pi / 2 + (math.pi / 2) * i / n
        pts.append((x0 + c + c * math.cos(a), -c + c * math.sin(a)))
    return pts

def overlap(d, c, theta, ax=None):
    ax = AX if ax is None else ax
    piv = (ax, -d); s, co = math.sin(math.radians(theta)), math.cos(math.radians(theta)); worst = 0.0
    for x, y in outline(c, ax=ax):
        dx, dy = x - piv[0], y - piv[1]
        rx, ry = piv[0] + dx * co + dy * s, piv[1] - dx * s + dy * co     # rotate toward -x (inward) for theta > 0
        if rx < TX and ry < 0.0:                                         # inside the torso (below shoulder top)
            worst = max(worst, min(TX - rx, -ry))
    return worst

print("CLIP  pivot depth d | corner round c | overlap at roll 15 / 30 / 45 deg")
for d in (0.15, 0.36, 0.6):
    for c in (0.0, 0.2, 0.36):
        print("CLIP  d %.2f c %.2f | %.3f / %.3f / %.3f" % (d, c, overlap(d, c, 15), overlap(d, c, 30), overlap(d, c, 45)))
# pivot moved outward (toward the arm's outer half) as a third fix
for dx in (0.0, 0.15, 0.3):
    print("CLIP  gap: arm moved out by %.2f (d 0.36, c 0) | %.3f / %.3f / %.3f" % (dx, *[overlap(0.36, 0.0, th, AX + dx) for th in (15, 30, 45)]))

# audit object: the blocky arm with a rounded top-inner edge (bevel on that one edge, 4 segments)
bm = bmesh.new(); r = bmesh.ops.create_cube(bm, size=1.0)
bmesh.ops.scale(bm, vec=(W, 0.878, H), verts=r["verts"])
edge = [e for e in bm.edges if all(v.co.x < 0 and v.co.z > 0 for v in e.verts)]
bmesh.ops.bevel(bm, geom=edge, offset=0.2, segments=4, profile=0.5, affect='EDGES')
me = bpy.data.meshes.new("Arm_rounded"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Arm_rounded", me); bpy.context.scene.collection.objects.link(o)
