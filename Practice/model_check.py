import math
# Practice loop model check (2026-11-30). Builds a model script, audits game topology, renders clay + wire + colour.
#   blender -b --factory-startup -P model_check.py -- <build.py> <outdir>
# The build script makes mesh objects (anything in the scene counts) and may set BUDGET = {name: max_tris}.
# Metrics per object: game_tris (after triangulation), ngons (>4 sides, fine on flat caps if planar), nonmanifold
# (open / >2-face edges), poles6 (verts with 6+ edges, 132a), slivers (inner angle < 4 deg), doubles (verts < 1e-4 apart), nonplanar ngons, size (m).
import bpy, bmesh, sys, os, json, math
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
BUILD, OUTD = os.path.abspath(args[0]), os.path.abspath(args[1])
os.makedirs(OUTD, exist_ok=True)
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
G = {"__file__": BUILD, "BUDGET": {}}
exec(open(BUILD, encoding="utf-8").read(), G)
BUDGET = G.get("BUDGET", {})

def min_angle(f):
    vs = [v.co for v in f.verts]
    m = 180.0
    for i in range(len(vs)):
        a, b, c = vs[i - 1], vs[i], vs[(i + 1) % len(vs)]
        d1, d2 = a - b, c - b
        if d1.length < 1e-9 or d2.length < 1e-9:
            return 0.0
        m = min(m, math.degrees(d1.angle(d2)))
    return m

res = {}
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]

# ---- UV stage (2026-12-02): optional packing, then bounds / overlap / texel density for every mesh that has UVs.
# build.py may set PACK = True (pack each object's islands into 0-1 with a margin) and UV_MARGIN (default 0.01).
def uv_report(o, raster=256):
    me = o.data
    if not me.uv_layers:
        return None
    uvl = me.uv_layers.active.data
    lo, hi = [1e9, 1e9], [-1e9, -1e9]
    grid = bytearray(raster * raster)
    ratios = []
    aniso = []
    for p in me.polygons:
        pts = [uvl[li].uv.copy() for li in p.loop_indices]
        for q in pts:
            lo = [min(lo[0], q.x), min(lo[1], q.y)]
            hi = [max(hi[0], q.x), max(hi[1], q.y)]
        a = 0.0
        for i in range(len(pts)):
            a += pts[i].x * pts[(i + 1) % len(pts)].y - pts[(i + 1) % len(pts)].x * pts[i].y
        a = abs(a) / 2
        if a > 1e-12:
            ratios.append(p.area / a)
        # anisotropy (153): largest / smallest UV-to-3D edge scale in this face; 1.0 = squares stay square
        sc = []
        for i, li in enumerate(p.loop_indices):
            v1, v2 = me.vertices[p.vertices[i]].co, me.vertices[p.vertices[(i + 1) % len(p.vertices)]].co
            d3 = (v2 - v1).length
            if d3 > 1e-7: sc.append((pts[(i + 1) % len(pts)] - pts[i]).length / d3)
        if sc and min(sc) > 1e-9: aniso.append(max(sc) / min(sc))
        # rasterise the polygon (fan triangles) by pixel centres; count pixels covered more than once = overlap
        for i in range(1, len(pts) - 1):
            A, B, C = pts[0], pts[i], pts[i + 1]
            x0, x1 = max(0, int(min(A.x, B.x, C.x) * raster)), min(raster - 1, int(max(A.x, B.x, C.x) * raster))
            y0, y1 = max(0, int(min(A.y, B.y, C.y) * raster)), min(raster - 1, int(max(A.y, B.y, C.y) * raster))
            den = (B.y - C.y) * (A.x - C.x) + (C.x - B.x) * (A.y - C.y)
            if abs(den) < 1e-14:
                continue
            for y in range(y0, y1 + 1):
                for x in range(x0, x1 + 1):
                    px, py = (x + 0.5) / raster, (y + 0.5) / raster
                    l1 = ((B.y - C.y) * (px - C.x) + (C.x - B.x) * (py - C.y)) / den
                    l2 = ((C.y - A.y) * (px - C.x) + (A.x - C.x) * (py - C.y)) / den
                    if l1 >= 0 and l2 >= 0 and l1 + l2 <= 1:
                        g = y * raster + x
                        grid[g] = min(255, grid[g] + 1)
    covered = sum(1 for v in grid if v > 0)
    overlap = sum(1 for v in grid if v > 1)
    m = sum(ratios) / len(ratios) if ratios else 1
    return dict(uv_bounds=[round(lo[0], 3), round(lo[1], 3), round(hi[0], 3), round(hi[1], 3)],
                in_0_1=lo[0] >= -1e-4 and lo[1] >= -1e-4 and hi[0] <= 1 + 1e-4 and hi[1] <= 1 + 1e-4,
                uv_fill=round(covered / (raster * raster), 3), uv_overlap_px=overlap,
                density_range=[round(min(ratios) / m, 2), round(max(ratios) / m, 2)] if ratios else None,
                aniso_p90=round(sorted(aniso)[int(len(aniso) * 0.9)], 2) if aniso else None,
                aniso_max=round(max(aniso), 2) if aniso else None)

if G.get("PACK"):
    for o in meshes:
        if not o.data.uv_layers:
            continue
        bpy.ops.object.select_all(action="DESELECT")
        o.select_set(True)
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.select_all(action="SELECT")
        bpy.ops.uv.pack_islands(margin=G.get("UV_MARGIN", 0.01), rotate=True)
        bpy.ops.object.mode_set(mode="OBJECT")
UVR = {o.name: uv_report(o) for o in meshes}
print("UV", json.dumps({k: v for k, v in UVR.items() if v}))
for o in meshes:
    dg = bpy.context.evaluated_depsgraph_get()
    me = o.evaluated_get(dg).to_mesh()
    bm = bmesh.new()
    bm.from_mesh(me)
    nonplanar = 0
    for f in bm.faces:
        if len(f.verts) > 4:
            n = f.normal
            c = f.calc_center_median()
            if max(abs((v.co - c).dot(n)) for v in f.verts) > 1e-3:
                nonplanar += 1
    # 141a: quad warp = angle between the two triangles of a quad (worst of both diagonals); scale-free
    folds = []; devs = []
    for f in bm.faces:
        if len(f.verts) == 4:
            nn = f.normal; cc = f.calc_center_median()
            devs.append(max(abs((v.co - cc).dot(nn)) for v in f.verts))   # 143a: out-of-plane distance (m)
            a, b, c, d = (v.co for v in f.verts)
            w = 0.0
            for t1, t2 in (((a, b, c), (a, c, d)), ((a, b, d), (b, c, d))):
                n1 = (t1[1] - t1[0]).cross(t1[2] - t1[0]); n2 = (t2[1] - t2[0]).cross(t2[2] - t2[0])
                if n1.length > 1e-12 and n2.length > 1e-12:
                    w = max(w, math.degrees(n1.angle(n2)))
            folds.append(w)
    dims = o.dimensions
    r = dict(
        game_tris=sum(len(f.verts) - 2 for f in bm.faces),
        ngons=sum(1 for f in bm.faces if len(f.verts) > 4),
        nonplanar_ngons=nonplanar,
        nonmanifold=sum(1 for e in bm.edges if not e.is_manifold),
        slivers=sum(1 for f in bm.faces if min_angle(f) < 4.0),
        doubles=len(bmesh.ops.find_doubles(bm, verts=bm.verts, dist=1e-4)["targetmap"]),
        warped_quads=sum(1 for w in folds if w > 5.0),   # 141a: report only, not in "clean"
        max_quad_dev_m=round(max(devs), 4) if devs else 0,   # 143a: judge warp by distance (vs pixel size, 139a)
        warped_quads_dev=sum(1 for d in devs if d > 0.005),
        max_quad_fold=round(max(folds), 1) if folds else 0,
        poles6=sum(1 for v in bm.verts if len(v.link_edges) >= 6),   # 132a: topology rule, no 6+ poles
        size_m=[round(dims.x, 3), round(dims.y, 3), round(dims.z, 3)],
    )
    b = BUDGET.get(o.name)
    r["budget"] = b
    r["over_budget"] = bool(b and r["game_tris"] > b)
    r["clean"] = r["nonmanifold"] == 0 and r["slivers"] == 0 and r["doubles"] == 0 and r["nonplanar_ngons"] == 0 and r["poles6"] == 0 and not r["over_budget"]
    res[o.name] = r
    bm.free()
    o.evaluated_get(dg).to_mesh_clear()
res["TOTAL_TRIS"] = sum(r["game_tris"] for r in res.values() if isinstance(r, dict))
json.dump(res, open(os.path.join(OUTD, "audit.json"), "w"), indent=1)
print("AUDIT", json.dumps(res))

# ---- renders: colour (the build's own materials), clay + wireframe overlay; 3 views
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"
sc.render.resolution_x, sc.render.resolution_y = 640, 640
sc.render.film_transparent = False
w = bpy.data.worlds.new("W") if not sc.world else sc.world
sc.world = w
w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.16, 0.17, 0.19, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = 0.9
mn, mx = Vector((1e9,) * 3), Vector((-1e9,) * 3)
for o in meshes:
    for c in o.bound_box:
        p = o.matrix_world @ Vector(c)
        mn = Vector(map(min, mn, p))
        mx = Vector(map(max, mx, p))
ctr, rad = (mn + mx) / 2, max((mx - mn).length / 2, 0.05)
cam_d = bpy.data.cameras.new("C")
cam_d.type = "ORTHO"
cam_d.ortho_scale = rad * 2.3
cam = bpy.data.objects.new("C", cam_d)
sc.collection.objects.link(cam)
sc.camera = cam
sun = bpy.data.objects.new("S", bpy.data.lights.new("S", "SUN"))
sun.data.energy = 3.5
sun.rotation_euler = (math.radians(50), math.radians(10), math.radians(35))
sc.collection.objects.link(sun)

def shoot(name, d):
    d = Vector(d).normalized()
    cam.location = ctr + d * rad * 4
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(OUTD, name)
    bpy.ops.render.render(write_still=True)

VIEWS = {"front": (0.0001, -1, 0.15), "side": (1, 0.0001, 0.15), "persp": (0.8, -0.9, 0.6)}
for v, d in VIEWS.items():
    shoot("col_" + v + ".png", d)
clay = bpy.data.materials.new("Clay")
clay.use_nodes = True
clay.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.6, 0.58, 0.55, 1)
ink = bpy.data.materials.new("Ink")
ink.use_nodes = True
ink.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.02, 0.03, 0.05, 1)
for o in meshes:
    o.data.materials.clear()
    o.data.materials.append(clay)
    wcopy = o.copy()
    wcopy.data = o.data.copy()
    sc.collection.objects.link(wcopy)
    wcopy.data.materials.clear()
    wcopy.data.materials.append(ink)
    md = wcopy.modifiers.new("W", "WIREFRAME")
    md.thickness = rad * 0.006
    md.use_replace = True
for v, d in VIEWS.items():
    shoot("wire_" + v + ".png", d)
print("RENDERED", OUTD)
