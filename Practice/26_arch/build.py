# Practice 26: stone arch. New technique: COLLISION PROXIES, measured.
# Roblox MeshParts collide with a simplified shape (CollisionFidelity Box / Hull / Default (decomposed) / Precise).
# An arch is the classic trap: a single convex hull fills the doorway, so players cannot walk through it.
# Compared by voxel sampling (point-in-mesh by ray parity): IoU with the real arch, and whether the doorway centre
# (where a player walks) is blocked. Proxies: the bounding Box, one convex Hull, and per-piece hulls (pillars +
# voussoir blocks), which is what a hand-made collision set or Roblox's decomposition approximates.
import bpy, bmesh, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree

BUDGET = {"Arch": 400}
W, H, D, T = 2.0, 2.6, 0.5, 0.35      # opening width, pillar height to the spring line, depth, stone thickness (m)
N = 9                                  # voussoirs in the half-circle

def box_bm(bm, c, sx, sy, sz, rot_y=0.0):
    from mathutils import Matrix
    M = Matrix.Translation(c) @ Matrix.Rotation(rot_y, 4, "Y")
    vs = [bm.verts.new(M @ Vector((x * sx / 2, y * sy / 2, z * sz / 2))) for x, y, z in
          ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1))]
    for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        bm.faces.new([vs[i] for i in f])
    return vs

pieces = []   # list of vertex lists (one per stone) for the per-piece hulls
bm = bmesh.new()
for sx in (-1, 1):   # pillars
    pieces.append([v.co.copy() for v in box_bm(bm, Vector((sx * (W / 2 + T / 2), 0, H / 2)), T, D, H)])
R = W / 2 + T / 2
for k in range(N):   # voussoirs round the half circle, each a box rotated to the arc
    a = math.pi * (k + 0.5) / N
    c = Vector((R * math.cos(a), 0, H + R * math.sin(a)))
    length = 2 * R * math.sin(math.pi / (2 * N)) * 0.98
    pieces.append([v.co.copy() for v in box_bm(bm, c, T, D, length, rot_y=-(a))])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Arch"); bm.to_mesh(me); bm.free()
arch = bpy.data.objects.new("Arch", me)
mt = bpy.data.materials.new("Stone"); mt.use_nodes = True
mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.5, 0.48, 0.44, 1)
arch.data.materials.append(mt)
bpy.context.scene.collection.objects.link(arch)

def hull_tree(points):
    bm = bmesh.new()
    vs = [bm.verts.new(p) for p in points]
    bmesh.ops.convex_hull(bm, input=vs)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    t = BVHTree.FromBMesh(bm); bm.free()
    return t

def inside(tree, p):   # ray parity along +X (offset to avoid edge hits)
    n, o, d = 0, p.copy(), Vector((1, 0.0137, 0.0071)).normalized()
    while True:
        hit = tree.ray_cast(o, d)
        if hit[0] is None:
            return n % 2 == 1
        n += 1
        o = hit[0] + d * 1e-5

real = BVHTree.FromObject(arch, bpy.context.evaluated_depsgraph_get())
allpts = [v.co.copy() for v in arch.data.vertices]
mn = Vector((min(p.x for p in allpts), min(p.y for p in allpts), min(p.z for p in allpts)))
mx = Vector((max(p.x for p in allpts), max(p.y for p in allpts), max(p.z for p in allpts)))
proxies = {
    "Box": lambda p: all(mn[i] <= p[i] <= mx[i] for i in range(3)),
    "Hull": (lambda t: (lambda p: inside(t, p)))(hull_tree(allpts)),
}
piece_trees = [hull_tree(pts) for pts in pieces]
proxies["Pieces"] = lambda p: any(inside(t, p) for t in piece_trees)

# voxel grid
STEP = 0.1
samples = []
x = mn.x + STEP / 2
while x < mx.x:
    z = mn.z + STEP / 2
    while z < mx.z:
        for y in (-D / 4, D / 4):
            samples.append(Vector((x, y, z)))
        z += STEP
    x += STEP
truth = [inside(real, p) for p in samples]
door = Vector((0, 0, 1.0))   # a player walking through, chest height
for name, f in proxies.items():
    inter = uni = 0
    for p, tr in zip(samples, truth):
        pr = f(p)
        inter += 1 if (pr and tr) else 0
        uni += 1 if (pr or tr) else 0
    print("COLLIDE %-6s IoU %.2f | doorway centre blocked: %s" % (name, inter / max(1, uni), f(door)))
