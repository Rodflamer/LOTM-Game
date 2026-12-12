# Practice 102: BAKING WITH OVERLAPPED UVs (checks 100a/101a's UNVERIFIED note). 101a's rim: 5 wedges share one UV
# patch. Cycles AO is baked (128 x 64, 32 samples) three ways:
#   overlap   all 5 wedges in the patch: every texel is written by several faces
#   offset    wedges 2..5 moved +1 in u (outside the image): only wedge 1 bakes ("the usual fix")
#   unique    each wedge squeezed into its own fifth of the image: the TRUE AO of every wedge, for reference
# in two scenes: the rim alone (5-fold symmetric surroundings) and with a box next to wedge 1 (asymmetric).
# Measured: mean |overlap - offset| over covered texels; and how different the wedges really are (unique: mean
# |wedge k - wedge 1|), i.e. how wrong ANY shared patch must be.
import bpy, bmesh, math

BUDGET = {"Rim_overlap": 160}
S, N, RI, RO, D = 20, 5, 0.9, 1.0, 0.2
WEDGE = 2 * math.pi / N
W, H = 128, 64

def rim():
    bm = bmesh.new()
    ang = [2 * math.pi * i / S for i in range(S)]
    rows = [[bm.verts.new((r * math.cos(a), r * math.sin(a), z)) for a in ang] for r, z in ((RI, -D / 2), (RI, D / 2), (RO, D / 2), (RO, -D / 2))]
    kinds = {}
    names = ("inner", "top", "outer", "bottom")
    for i in range(S):
        j = (i + 1) % S
        for k in range(4):
            a, b = rows[k], rows[(k + 1) % 4]
            kinds[bm.faces.new((a[i], a[j], b[j], b[i]))] = names[k]
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm, kinds

def prof_v(kind, co):
    r = math.hypot(co.x, co.y); z = co.z
    return {"inner": z + D / 2, "top": D + (r - RI), "outer": D + (RO - RI) + (D / 2 - z), "bottom": 2 * D + (RO - RI) + (RO - r)}[kind]

def make_obj(mode):
    bm, kinds = rim()
    uv = bm.loops.layers.uv.new("UV")
    U, V = 1.26, 0.6
    for f in bm.faces:
        c = f.calc_center_median()
        w = int((math.atan2(c.y, c.x) % (2 * math.pi)) // WEDGE)
        for l in f.loops:
            co = l.vert.co
            th = (math.atan2(co.y, co.x) - w * WEDGE) % (2 * math.pi)
            if th > WEDGE + 1e-6:
                th -= 2 * math.pi
            u = th * math.hypot(co.x, co.y) / U
            v = prof_v(kinds[f], co) / V
            if mode == "offset":
                u += w
            elif mode == "unique":
                u = (u + w) / N
            l[uv].uv = (u * 0.98 + 0.01, v * 0.98 + 0.01)
    me = bpy.data.meshes.new("Rim_" + mode); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("Rim_" + mode, me)
    bpy.context.scene.collection.objects.link(o)
    return o

def bake(o):
    img = bpy.data.images.new("bake", W, H, alpha=True)
    img.pixels[:] = [0.0] * (W * H * 4)
    mat = bpy.data.materials.new("m"); mat.use_nodes = True
    tex = mat.node_tree.nodes.new("ShaderNodeTexImage"); tex.image = img
    mat.node_tree.nodes.active = tex
    o.data.materials.append(mat)
    for ob in bpy.context.scene.objects:
        ob.select_set(False)
    o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.bake(type="AO", margin=0)
    px = list(img.pixels)
    bpy.data.images.remove(img)
    return [(px[4 * i], px[4 * i + 3]) for i in range(W * H)]

sc = bpy.context.scene
sc.render.engine = "CYCLES"; sc.cycles.samples = 32; sc.cycles.device = "CPU"
for occluded in (False, True):
    box = None
    if occluded:
        bpy.ops.mesh.primitive_cube_add(size=0.4, location=(1.2 * math.cos(WEDGE / 2), 1.2 * math.sin(WEDGE / 2), 0))
        box = bpy.context.active_object
    res = {}
    for mode in ("overlap", "offset", "unique"):
        o = make_obj(mode)
        res[mode] = bake(o)
        bpy.data.objects.remove(o)
    a, b = res["overlap"], res["offset"]
    cov = [i for i in range(W * H) if a[i][1] > 0.5 and b[i][1] > 0.5]
    diff = sum(abs(a[i][0] - b[i][0]) for i in cov) / max(len(cov), 1)
    worst = max((abs(a[i][0] - b[i][0]) for i in cov), default=0)
    # unique: compare each wedge's fifth to wedge 1's fifth, texel by texel
    u = res["unique"]; cw = W // N
    wd = []
    for k in range(1, N):
        d = [abs(u[y * W + x][0] - u[y * W + k * cw + x][0]) for y in range(H) for x in range(cw) if u[y * W + x][1] > 0.5 and u[y * W + k * cw + x][1] > 0.5]
        wd.append(sum(d) / max(len(d), 1))
    print("BAKE %-9s | overlap vs offset: mean |diff| %.3f, worst %.3f over %d texels | true wedge k vs wedge 1 (unique): %s"
          % ("occluded" if occluded else "symmetric", diff, worst, len(cov), " ".join("%.3f" % x for x in wd)))
    if box:
        bpy.data.objects.remove(box)

o = make_obj("overlap"); o.name = "Rim_overlap"; o.data.name = "Rim_overlap"
