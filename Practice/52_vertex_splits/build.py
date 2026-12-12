# Practice 52: VERTEX SPLITS. The GPU (and Roblox's mesh format) stores one vertex per unique
# (position, normal, UV) combination. Every UV seam and every hard edge splits vertices. Blender's vertex count
# hides this. Measured on a barrel (16 sides x 6 rings + caps):
#   gpu_verts = unique (vertex, rounded corner normal, rounded uv) over all face corners
# Variants: smooth + cylinder unwrap; + hard rims ON the seams; + hard edge on a band ring NOT on a seam;
# flat shading; Smart UV Project (many islands); smooth with no seams (one island, for reference).
import bpy, bmesh, math

BUDGET = {"Barrel": 260}
SEG, RINGS, R, H = 16, 6, 0.3, 0.8

def barrel_bm():
    bm = bmesh.new()
    rings = []
    for k in range(RINGS + 1):
        z = H * k / RINGS
        r = R * (1 + 0.12 * math.sin(math.pi * k / RINGS))     # bulge
        rings.append([bm.verts.new((r * math.cos(2 * math.pi * i / SEG), r * math.sin(2 * math.pi * i / SEG), z)) for i in range(SEG)])
    for k in range(RINGS):
        A, B = rings[k], rings[k + 1]
        for i in range(SEG):
            bm.faces.new((A[i], A[(i + 1) % SEG], B[(i + 1) % SEG], B[i]))
    bm.faces.new(rings[0][::-1])
    bm.faces.new(rings[-1])
    bmesh.ops.poke(bm, faces=[f for f in bm.faces if len(f.verts) > 4])   # 16-gon caps -> fans (game-ready)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def make(name, uv_mode, sharp_rims=False, sharp_band=False, flat=False):
    bm = barrel_bm()
    uvl = bm.loops.layers.uv.new("UVMap")
    for f in bm.faces:
        side = abs(f.normal.z) < 0.7
        for l in f.loops:
            co = l.vert.co
            if uv_mode == "none":
                l[uvl].uv = (0, 0)
            elif side:
                # cylinder unwrap with ONE vertical seam at angle 0: faces touching the seam use u=1 on their far side
                a = math.atan2(co.y, co.x) % (2 * math.pi)
                fc = f.calc_center_median()
                if math.atan2(fc.y, fc.x) % (2 * math.pi) > math.pi and a < 1e-6:
                    a = 2 * math.pi
                l[uvl].uv = (a / (2 * math.pi), 0.3 + 0.7 * co.z / H)
            else:
                off = 0.0 if f.normal.z < 0 else 0.5
                l[uvl].uv = (off + 0.25 + co.x * 0.4, 0.15 + co.y * 0.4)
    for e in bm.edges:
        zs = [v.co.z for v in e.verts]
        rim = all(abs(z) < 1e-6 for z in zs) or all(abs(z - H) < 1e-6 for z in zs)
        band = all(abs(z - H * 2 / RINGS) < 1e-6 for z in zs)
        e.smooth = not ((sharp_rims and rim) or (sharp_band and band))
    for f in bm.faces:
        f.smooth = not flat
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    if uv_mode == "smart":
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)
        bpy.ops.object.mode_set(mode="OBJECT")
        o.select_set(False)
    return o

def gpu_verts(o):
    me = o.data
    cn = me.corner_normals
    uv = me.uv_layers.active.data
    keys = set()
    for l in me.loops:
        n = cn[l.index].vector
        u = uv[l.index].uv
        keys.add((l.vertex_index, round(n.x, 3), round(n.y, 3), round(n.z, 3), round(u.x, 4), round(u.y, 4)))
    return len(keys)

variants = [("no seams, smooth (reference)", dict(uv_mode="none")),
            ("cylinder UV, smooth", dict(uv_mode="cyl")),
            ("cylinder UV + hard rims (on seams)", dict(uv_mode="cyl", sharp_rims=True)),
            ("cylinder UV + hard band (off seams)", dict(uv_mode="cyl", sharp_rims=True, sharp_band=True)),
            ("cylinder UV, flat shaded", dict(uv_mode="cyl", flat=True)),
            ("smart UV project, hard rims", dict(uv_mode="smart", sharp_rims=True))]
for i, (label, kw) in enumerate(variants):
    o = make("V%d" % i, **kw)
    tris = sum(len(p.vertices) - 2 for p in o.data.polygons)
    g = gpu_verts(o)
    print("SPLITS %-38s blender verts %3d | gpu verts %3d | x%.2f | verts/tri %.2f" % (label, len(o.data.vertices), g, g / len(o.data.vertices), g / tris))
    if i == 2:
        o.name = "Barrel"; o.data.name = "Barrel"
        mt = bpy.data.materials.new("Oak"); mt.use_nodes = True
        mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.45, 0.28, 0.14, 1)
        o.data.materials.append(mt)
    else:
        bpy.data.objects.remove(o)
