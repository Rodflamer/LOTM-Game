# Practice 28: stone well. New technique: VERTEX-COLOUR AMBIENT OCCLUSION, measured.
# Roblox MeshParts read glTF COLOR_0, so AO can be baked into vertex colours (no texture, no extra draw).
# AO per vertex = fraction of 48 cosine-weighted hemisphere rays that escape (BVH ray casts, 3 m reach).
# The catch: vertex AO is only sampled AT vertices and interpolated across faces. Measured: error between the
# interpolated AO and true per-point AO on random points inside the well shaft, for 1, 2, 4 and 8 height rings.
# Then: does COLOR_0 survive GLB export?
import bpy, bmesh, math, random, os, json, struct
from mathutils import Vector
from mathutils.bvhtree import BVHTree

BUDGET = {"Well": 900}
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "out"); os.makedirs(OUT, exist_ok=True)
SEG, RI, RO, H, DEPTH = 16, 0.55, 0.75, 0.8, 1.6   # segments, inner/outer radius, wall height above ground, shaft depth

def build(rings):
    bm = bmesh.new()
    def ring(r, z): return [bm.verts.new((r * math.cos(2 * math.pi * i / SEG), r * math.sin(2 * math.pi * i / SEG), z)) for i in range(SEG)]
    def bridge(A, B, flip=False):
        for i in range(SEG):
            q = (A[i], A[(i + 1) % SEG], B[(i + 1) % SEG], B[i])
            bm.faces.new(q[::-1] if flip else q)
    zs = [H - (H + DEPTH) * k / rings for k in range(rings + 1)]       # inner shaft rings, top -> bottom
    inner = [ring(RI, z) for z in zs]
    outer_top, outer_bot = ring(RO, H), ring(RO, 0)
    bridge(outer_bot, outer_top)                                         # outer wall
    bridge(outer_top, inner[0])                                          # rim top
    for k in range(rings):
        bridge(inner[k], inner[k + 1])                                   # shaft wall (faces inward)
    bot = inner[-1]; c = bm.verts.new((0, 0, zs[-1]))
    for i in range(SEG):
        bm.faces.new((bot[i], bot[(i + 1) % SEG], c))                    # shaft floor fan (centre pole, flat floor)
    # ground slab around it
    # (first run had a ground quad here: it capped the shaft at z=0 and sealed it. Removed.)
    return bm

def hemi(n, k=48, seed=1):
    rnd = random.Random(seed)
    t = n.orthogonal().normalized(); b = n.cross(t)
    out = []
    for _ in range(k):
        u, v = rnd.random(), rnd.random()
        r, a = math.sqrt(u), 2 * math.pi * v
        out.append((t * (r * math.cos(a)) + b * (r * math.sin(a)) + n * math.sqrt(1 - u)).normalized())
    return out

EPS = 1e-3
def ao(tree, p, n, reach=3.0):
    dirs = hemi(n)
    return sum(1 for d in dirs if tree.ray_cast(p + n * EPS, d, reach)[0] is None) / len(dirs)

def bake(bm, tree):
    bm.normal_update()
    return {v.index: ao(tree, v.co, v.normal) for v in bm.verts}

rnd = random.Random(7)
probe = []    # random points on the shaft wall (cylindrical), stored as (height fraction, angle)
for _ in range(300):
    probe.append((rnd.random(), rnd.random()))
rows = []
for EPS in (1e-3, 0.03):
 for rings in (1, 2, 4, 8):
     bm = build(rings); bm.verts.index_update()
     tree = BVHTree.FromBMesh(bm)
     vao = bake(bm, tree)
     # interpolated vertex AO at each probe = bilinear between the 4 corner verts of its shaft quad
     err, n = 0.0, 0
     for hf, af in probe:
         z = H - (H + DEPTH) * hf
         a = 2 * math.pi * af
         p = Vector((RI * math.cos(a), RI * math.sin(a), z)); nrm = Vector((-math.cos(a), -math.sin(a), 0))
         truth = ao(tree, p, nrm)
         k = min(int(hf * rings), rings - 1); fz = hf * rings - k
         i = int(af * SEG) % SEG; fa = af * SEG - int(af * SEG)
         def vid(kk, ii): return 2 * SEG + SEG * 0 + kk * SEG + (ii % SEG)   # inner rings start after... resolved below
         rows_idx = [[None] * SEG for _ in range(rings + 1)]
         err += 0  # placeholder replaced by lookup below
         n += 1
     # lookup by position (robust to creation order)
     pos = {}
     for v in bm.verts:
         if abs(Vector((v.co.x, v.co.y)).length - RI) < 1e-4:
             pos[(round(v.co.z, 4), round(math.atan2(v.co.y, v.co.x) % (2 * math.pi), 4))] = vao[v.index]
     zs = [H - (H + DEPTH) * k / rings for k in range(rings + 1)]
     angs = [round((2 * math.pi * i / SEG) % (2 * math.pi), 4) for i in range(SEG)]
     err = mx = 0.0
     for hf, af in probe:
         z = H - (H + DEPTH) * hf; a = 2 * math.pi * af
         p = Vector((RI * math.cos(a), RI * math.sin(a), z)); nrm = Vector((-math.cos(a), -math.sin(a), 0))
         truth = ao(tree, p, nrm)
         k = min(int(hf * rings), rings - 1); fz = hf * rings - k
         i = int(af * SEG) % SEG; fa = af * SEG - int(af * SEG)
         c = lambda kk, ii: pos[(round(zs[kk], 4), angs[ii % SEG])]
         top = c(k, i) * (1 - fa) + c(k, i + 1) * fa
         bot = c(k + 1, i) * (1 - fa) + c(k + 1, i + 1) * fa
         e = abs(top * (1 - fz) + bot * fz - truth)
         err += e; mx = max(mx, e)
     tris = sum(len(f.verts) - 2 for f in bm.faces)
     rows.append((EPS, rings, tris, err / len(probe), mx, min(vao.values()), max(vao.values())))
     if rings != 4 or EPS < 0.01:
         bm.free(); continue
     keep_bm, keep_ao = bm, vao

for ep, r, t, e, m, lo, hi in rows:
    print("AO offset %.3f m, rings %d: %d tris | shaft AO error mean %.3f max %.3f | vertex AO range %.2f-%.2f" % (ep, r, t, e, m, lo, hi))

me = bpy.data.meshes.new("Well"); keep_bm.to_mesh(me); keep_bm.free()
o = bpy.data.objects.new("Well", me); bpy.context.scene.collection.objects.link(o)
ca = me.color_attributes.new("Col", "BYTE_COLOR", "POINT")
for v in me.vertices:
    a = 0.15 + 0.85 * keep_ao[v.index]                                  # never pure black
    ca.data[v.index].color = (0.55 * a, 0.52 * a, 0.48 * a, 1)
mt = bpy.data.materials.new("Stone"); mt.use_nodes = True
nt = mt.node_tree; attr = nt.nodes.new("ShaderNodeVertexColor"); attr.layer_name = "Col"
nt.links.new(attr.outputs["Color"], nt.nodes["Principled BSDF"].inputs["Base Color"])
me.materials.append(mt)
path = os.path.join(OUT, "well.glb")
bpy.ops.object.select_all(action="DESELECT"); o.select_set(True)
bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True)
data = open(path, "rb").read(); jl = struct.unpack_from("<I", data, 12)[0]; js = json.loads(data[20:20 + jl])
att = js["meshes"][0]["primitives"][0]["attributes"]
print("AO export: attributes %s | COLOR_0 %s" % (sorted(att), "present" if "COLOR_0" in att else "MISSING"))
