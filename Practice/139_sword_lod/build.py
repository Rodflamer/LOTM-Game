# Practice 139: A DISTANCE LOD FOR THE GREATSWORD (137). LOD0 = 137 as built. LOD1 = grip 8 -> 4 sides, blade section
# 4 -> 2 per side, 3 -> 2 blade rings, pommel plain cube. Error = how far LOD0's surface is from LOD1's (sampled verts
# + face centres, nearest-point distance via BVH), per piece, and what that is in pixels at a distance.
import bpy, bmesh, os, math
from mathutils.bvhtree import BVHTree
SRC = open(os.path.join(os.path.dirname(__file__), "sword_lib.py")).read()
def make(pfx, grip_n, blade_k, rings, pom):
    g = {"PFX": pfx, "GRIP_N": grip_n, "BLADE_K": blade_k, "RINGS": rings, "POM_BEVEL": pom, "__file__": __file__}
    exec(SRC, g)
make("L0_", 8, 4, 3, True); make("L1_", 4, 2, 2, False)
BUDGET = {"L1_Grip": 20, "L1_Guard": 40, "L1_Pommel": 12, "L1_Blade": 40, "L0_Grip": 40, "L0_Guard": 40, "L0_Pommel": 60, "L0_Blade": 80}
def tree(o):
    b = bmesh.new(); b.from_mesh(o.data); t = BVHTree.FromBMesh(b); b.free(); return t
tot0 = tot1 = 0
for piece in ("Grip", "Guard", "Pommel", "Blade"):
    a, b = bpy.data.objects["L0_" + piece], bpy.data.objects["L1_" + piece]
    tb = tree(b); pts = [v.co for v in a.data.vertices] + [p.center for p in a.data.polygons]
    err = max((tb.find_nearest(p)[0] - p).length for p in pts)
    t0 = sum(len(p.vertices) - 2 for p in a.data.polygons); t1 = sum(len(p.vertices) - 2 for p in b.data.polygons)
    tot0 += t0; tot1 += t1
    print("LOD %-6s | tris %3d -> %3d | max surface error %.4f" % (piece, t0, t1, err))
print("LOD total %d -> %d (%.0f%%)" % (tot0, tot1, 100 * tot1 / tot0))
# pixels: 1080p, 70 deg vertical FOV; px per stud at distance D = 1080 / (2 D tan 35)
for D in (20, 40, 80):
    print("LOD at %d studs 1 px = %.3f studs" % (D, 2 * D * math.tan(math.radians(35)) / 1080))
