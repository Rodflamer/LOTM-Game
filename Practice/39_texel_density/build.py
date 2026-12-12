# Practice 39: TEXEL DENSITY. A lantern-ish prop with parts of very different sizes (big body, small cap, thin handle)
# is unwrapped four ways and each is measured: area-weighted texel density spread (coefficient of variation of
# sqrt(uvArea/3dArea) per face), UV space used, and the resulting px/stud at a 512 texture.
# Uneven density = some parts blurry and others crisp on the same texture.
import bpy, bmesh, math

BUDGET = {"Lantern": 700}

def build():
    bm = bmesh.new()
    def cyl(r, h, z, seg, cap=True):
        res = bmesh.ops.create_cone(bm, cap_ends=cap, segments=seg, radius1=r, radius2=r, depth=h)
        bmesh.ops.translate(bm, vec=(0, 0, z + h / 2), verts=res["verts"])
    cyl(0.25, 0.6, 0.0, 12)          # body
    cyl(0.29, 0.06, -0.03, 12)       # base ring
    cyl(0.29, 0.06, 0.6, 12)         # top ring
    res = bmesh.ops.create_cone(bm, cap_ends=True, segments=12, radius1=0.27, radius2=0.05, depth=0.18)
    bmesh.ops.translate(bm, vec=(0, 0, 0.75), verts=res["verts"])   # cap
    # handle: a thin torus arc made of a 6-sided tube along a half circle
    R, rr, SU, SV = 0.16, 0.015, 10, 6
    rings = []
    for i in range(SU + 1):
        a = math.pi * i / SU
        c = (R * math.cos(a), 0, 0.84 + R * math.sin(a))
        n = (math.cos(a), 0, math.sin(a))
        rings.append([bm.verts.new((c[0] + n[0] * rr * math.cos(2 * math.pi * j / SV), rr * math.sin(2 * math.pi * j / SV), c[2] + n[2] * rr * math.cos(2 * math.pi * j / SV))) for j in range(SV)])
    for i in range(SU):
        for j in range(SV):
            bm.faces.new((rings[i][j], rings[i + 1][j], rings[i + 1][(j + 1) % SV], rings[i][(j + 1) % SV]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Lantern"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("Lantern", me)
    bpy.context.scene.collection.objects.link(o)
    return o

def measure(o):
    me = o.data
    uvl = me.uv_layers.active.data
    ds, ws, uvtot = [], [], 0.0
    for p in me.polygons:
        uv = [uvl[li].uv for li in p.loop_indices]
        a = 0.0
        for k in range(1, len(uv) - 1):
            a += abs((uv[k].x - uv[0].x) * (uv[k + 1].y - uv[0].y) - (uv[k + 1].x - uv[0].x) * (uv[k].y - uv[0].y)) / 2
        uvtot += a
        if p.area > 1e-9:
            ds.append(math.sqrt(a / p.area)); ws.append(p.area)
    W = sum(ws); mean = sum(d * w for d, w in zip(ds, ws)) / W
    sd = math.sqrt(sum(w * (d - mean) ** 2 for d, w in zip(ds, ws)) / W)
    lo = min(ds); hi = max(ds)
    # px per stud at 512: density is uv-units per metre; 1 stud = 0.28 m
    return mean * 512 * 0.28, sd / mean, uvtot, hi / max(lo, 1e-9)

def unwrap(o, how):
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    if how == "smart":
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02, scale_to_bounds=False)
    elif how == "smart_avg":
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)
        bpy.ops.uv.average_islands_scale()
        bpy.ops.uv.pack_islands(margin=0.01, rotate=True)
    elif how == "cube":
        bpy.ops.uv.cube_project(cube_size=1.0)
    elif how == "cube_avg":
        bpy.ops.uv.cube_project(cube_size=1.0)
        bpy.ops.uv.average_islands_scale()
        bpy.ops.uv.pack_islands(margin=0.01, rotate=True)
    bpy.ops.object.mode_set(mode="OBJECT")

keep = None
for how in ("smart", "smart_avg", "cube", "cube_avg"):
    o = build()
    unwrap(o, how)
    px, cv, used, rng = measure(o)
    print("TEXEL %-9s px/stud@512 %.1f | density spread (CV) %.3f | worst/best face %.2fx | UV space used %.0f%%" % (how, px, cv, rng, used * 100))
    if how != "smart_avg":
        bpy.data.objects.remove(o)
