# Practice 15: boulder with LEVELS OF DETAIL, measured. New technique: LOD chain + two-sided surface deviation.
# LOD0: subdivided icosphere displaced by layered (deterministic) noise and flattened underneath, flat-shaded.
# LOD1/LOD2: Decimate (collapse) to 50% and 15%. Each LOD is measured against LOD0 with a BVH tree in both directions
# (LOD verts -> LOD0 surface and LOD0 verts -> LOD surface): the max is the silhouette error in metres. The rule of
# thumb tested: an LOD is fine while its error stays under ~1 pixel at the distance it is shown.
import bpy, bmesh, math, random
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree

BUDGET = {"Rock_LOD0": 1300, "Rock_LOD1": 650, "Rock_LOD2": 200}
random.seed(7)
R = 0.5

def mat(name, rgb):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = 0.9
    return m

STONE = mat("Stone", (0.42, 0.4, 0.37))

bm = bmesh.new()
bmesh.ops.create_icosphere(bm, subdivisions=3, radius=R)
for v in bm.verts:
    d = v.co.normalized()
    n = 0.0
    for octave, amp in ((1.6, 0.22), (3.5, 0.09), (7.0, 0.035)):   # big lumps, facets, chips
        n += amp * noise.noise(d * octave + Vector((3.1, 1.7, 5.3)))
    r = R * (1 + n)
    p = d * r
    p.z = max(p.z, -0.28)          # flattened base so it sits on the ground
    p.x *= 1.25                    # longer than wide
    v.co = p
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Rock_LOD0")
bm.to_mesh(me)
bm.free()
lod0 = bpy.data.objects.new("Rock_LOD0", me)
lod0.data.materials.append(STONE)
bpy.context.scene.collection.objects.link(lod0)
for p in me.polygons:
    p.use_smooth = False

def make_lod(name, ratio, dx):
    o = lod0.copy()
    o.data = lod0.data.copy()
    o.name = o.data.name = name
    bpy.context.scene.collection.objects.link(o)
    md = o.modifiers.new("D", "DECIMATE")
    md.decimate_type = "COLLAPSE"
    md.ratio = ratio
    md.use_collapse_triangulate = True
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier="D")
    return o

def bvh(o):
    bm = bmesh.new()
    bm.from_mesh(o.data)
    t = BVHTree.FromBMesh(bm)
    vs = [v.co.copy() for v in bm.verts]
    bm.free()
    return t, vs

lods = [make_lod("Rock_LOD1", 0.5, 1.4), make_lod("Rock_LOD2", 0.15, 2.8)]
t0, v0 = bvh(lod0)
size = max(lod0.dimensions)
for o in lods:
    t1, v1 = bvh(o)
    a = max(t0.find_nearest(v)[3] for v in v1)    # LOD verts off the original surface
    b = max(t1.find_nearest(v)[3] for v in v0)    # original detail the LOD lost
    err = max(a, b)
    tris = sum(len(p.vertices) - 2 for p in o.data.polygons)
    # distance at which this error is under 1 px on a 1080p screen with a 70 deg vertical FOV
    px_angle = math.radians(70) / 1080
    dist = err / math.tan(px_angle)
    print("LOD %s: %d tris, deviation %.1f mm (%.1f%% of size) -> under 1 px beyond %.1f m (%.0f studs)" % (
        o.name, tris, err * 1000, 100 * err / size, dist, dist / 0.28))
for i, o in enumerate(lods):          # lay the LODs out beside LOD0 for the renders
    o.location.x = (i + 1) * 1.6
