# X-Gloves v5 (2026-11-22): GAME-READY. The same v3 design (unchanged), retopologised to a Roblox budget, with every
# small detail BAKED from the v4 mesh (the "high poly") onto it instead of modelled.
# Why (user, 2026-11-22): "the model has FAR too many vertices ... minimize the verts and optimize the topology, understand
# tri count in proportion to roblox, and use retopology to add details on top".
# v4 = 70,008 tris for the 8 left-hand pieces (140k with both hands). Roblox caps a MeshPart at 20k and a rigid
# accessory at 4k; a glove that is ~1.5 studs across wants a few thousand at most.
# What changes from v4 (study notes: Obsidian "Modelling/Game-ready modelling for Roblox"):
#   game topology, not subdivision topology: these pieces never deform (they are rigid, riding finger bones), so
#     - caps are plain flat faces (triangulated), no support loops and no quad grids (those only matter for subdivision)
#     - coplanar faces are dissolved and re-triangulated (flat faces carry no edges that do not change the silhouette)
#     - curves get segments from their SIZE: about one edge per 0.08 units of circumference, 6..24, never v4's 24..48
#     - spheres are low quad-spheres; chamfers are 1 segment and only where they catch a highlight (>= 0.012)
#   details that do not change the silhouette are NOT modelled (rivets, hex bolts, dial ticks, bezel teeth, small studs:
#     anything under 0.05 units) - they come from the bake: normal map + colour + roughness + metalness, all
#     baked from the v4 mesh with selected-to-active
#   maps are 1024x1024, supersampled from a 2048 bake (512 made the thin gold edges 1-2 px wide -> camouflage blotches)
# Same pieces, finger segments (the "seg" face attribute), joints and names as v4, so the Studio templates still fit.
#   blender -b --factory-startup -P make_gauntlets_v5.py           (PREVIEW = True in globals: low build only)
import bpy, bmesh, math, os, json
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else globals().get("HERE")
_v4 = open(os.path.join(HERE, "make_gauntlets_v4.py"), encoding="utf-8").read()
exec(_v4.split("# ------------------------------------------------------------------ build (the v3 design, unchanged) + bake + export as v4")[0])
_v3 = open(os.path.join(HERE, "make_gauntlets_v3.py"), encoding="utf-8").read()
_v3tail = _v3.split("base_glove, base_core = build_base_v3()", 1)[1]

def build_all():
    bg, bc = build_base_v3()
    bcu, bcc = build_base_cuff_v3()
    ag, ac = build_awakened_v3()
    enlarge(bg, bc, ag, ac)
    acu, acc = build_awakened_cuff_v3()
    return [bg, bc, bcu, bcc, ag, ac, acu, acc]

# the v4 primitives (the HIGH poly)
HI_PRIMS = dict(loft=Part.loft, box=Part.box, prism=Part.prism, sphere=Part.sphere, finish=Part.finish)

# ------------------------------------------------------------------ LOW primitives (game topology)
DETAIL = 0.05             # anything smaller than this (largest extent) is baked, not modelled
EDGE = 0.1                # target edge length round a curve
def low_n(n, r):
    k = int(round(2 * math.pi * r / EDGE))
    k = max(8 if n >= 8 else n, min(24, k, n))         # 8 sides minimum: 6 read as hexagonal bars (fingers)
    if r >= 0.15: k = max(k, min(n, 20))               # big round hero features (the dial, the palm thruster) stay round
    return k + (k % 2)
def _extent(points):
    xs = [p.x for p in points]; ys = [p.y for p in points]; zs = [p.z for p in points]
    return max(max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs))

def _same_sec(a, b, tol=2e-3):
    return (a[0] - b[0]).length < tol and abs(a[3] - b[3]) < tol and abs(a[4] - b[4]) < tol
def _between(a, b, c, tol=2e-3):
    """b lies on the straight line from a to c (centre AND radii), so its ring adds no shape"""
    d = c[0] - a[0]
    if d.length < 1e-9: return False
    t = (b[0] - a[0]).dot(d) / d.length_squared
    if not (0 < t < 1): return False
    if ((a[0] + d * t) - b[0]).length > tol: return False
    return abs(a[3] + (c[3] - a[3]) * t - b[3]) < tol and abs(a[4] + (c[4] - a[4]) * t - b[4]) < tol
PROFILE_TOL = 0.015      # a ring survives only if dropping it would move the silhouette by more than this
def _sec_dev(a, b, c):
    """how far ring b is from the straight interpolation between rings a and c (centre + both radii)"""
    d = c[0] - a[0]
    t = 0.5 if d.length < 1e-9 else max(0.0, min(1.0, (b[0] - a[0]).dot(d) / d.length_squared))
    if d.length < 1e-9:      # rings stacked at one spot (a flat shoulder): keep only if radii really differ
        return max(abs(b[3] - a[3]), abs(b[4] - a[4]), abs(b[3] - c[3]), abs(b[4] - c[4]))
    cdev = ((a[0] + d * t) - b[0]).length
    return max(cdev, abs(a[3] + (c[3] - a[3]) * t - b[3]), abs(a[4] + (c[4] - a[4]) * t - b[4]))
def cull_secs(secs, tol=PROFILE_TOL):
    """drop duplicate rings (a 'lip' of 0), then Douglas-Peucker the profile: keep the fewest rings that hold the
    silhouette within tol (retopology of a profile)"""
    out = [secs[0]]
    for s in secs[1:]:
        if not _same_sec(out[-1], s): out.append(s)
    if len(out) <= 2: return out
    def dp(lo, hi):
        if hi - lo < 2: return [lo, hi]
        best, idx = -1.0, None
        for i in range(lo + 1, hi):
            dv = _sec_dev(out[lo], out[i], out[hi])
            if dv > best: best, idx = dv, i
        if best <= tol: return [lo, hi]
        left = dp(lo, idx); right = dp(idx, hi)
        return left[:-1] + right
    return [out[i] for i in dp(0, len(out) - 1)]

def _loft5(self, secs, mat, n=24, cap0=True, cap1=True, phase=0.0):
    rad = max(max(s[3], s[4]) for s in secs)
    span = _extent([s[0] for s in secs]) if len(secs) > 1 else 0.0
    if max(2 * rad, span) < DETAIL: return []
    secs = cull_secs(secs)              # (a looped profile keeps its two ends, so the bridge below still closes it)
    if len(secs) < 2: return []
    nL = low_n(n, rad)
    if max(s[5] for s in secs) >= 4:                             # squarish bands: flat sides need no segments
        nL = min(nL, 16)                                         # (ALL bands of one cuff share 16, so their corners line up)
    bm, rings = self.bm, []
    for (c, u, v, hu, hv, e) in secs:
        ring = []
        for i in range(nL):
            a = 2 * math.pi * i / nL + phase
            x, y = sup(math.cos(a), math.sin(a), e)
            ring.append(bm.verts.new(c + u * (x * hu) + v * (y * hv)))
        rings.append(ring)
    # drop sections that add nothing to the silhouette (collinear with their neighbours)
    k = self.mi(mat); faces = []
    def face(vs):
        f = bm.faces.new(vs); f.material_index = k; f[self.layer] = self.seg; faces.append(f); return f
    def band(r0, r1):
        for i in range(nL):
            j = (i + 1) % nL
            face((r0[i], r0[j], r1[j], r1[i]))
    for r0, r1 in zip(rings, rings[1:]): band(r0, r1)
    if not cap0 and not cap1:
        c0, cL = secs[0][0], secs[-1][0]
        r0_, r1_ = max(secs[0][3], secs[0][4]), max(secs[-1][3], secs[-1][4])
        bridge = len(secs) >= 3 and (c0 - cL).length < 0.6 * (r0_ + r1_) / 2 and min(r0_, r1_) / max(r0_, r1_, 1e-9) > 0.8
        if bridge:
            band(rings[-1], rings[0])                    # the profile closes on itself (cuff bands, ring bands)
        else:
            # an open sleeve (the cuff lining, the wrist skirt): a thin closed shell, as v4 - NEVER a lid over the arm hole
            inner_rings = []
            same_plane = (c0 - cL).length < 1e-6
            if len(secs) == 2 and same_plane:
                u_, v_ = secs[0][1], secs[0][2]; nrm = u_.cross(v_).normalized()
                for ring in rings: inner_rings.append([bm.verts.new(vt.co - nrm * T_SHELL) for vt in ring])
            else:
                for ring, s in zip(rings, secs):
                    cc = s[0]; r = max(max(s[3], s[4]), 1e-6)
                    for vt in ring: vt.co = cc + (vt.co - cc) * (1 - 0.003 / r)
                    inner_rings.append([bm.verts.new(cc + (vt.co - cc) * (1 - T_SHELL / r)) for vt in ring])
            for r0, r1 in zip(inner_rings, inner_rings[1:]): band(r1, r0)
            band(rings[0], inner_rings[0]); band(inner_rings[-1], rings[-1])
    else:
        face(list(reversed(rings[0])))                   # flat caps (an open end of a sleeve becomes a closed solid too)
        face(list(rings[-1]))
    return faces

def _sphere5(self, centre, r, mat, squash=(1, 1, 1), axes=None, seg=12, ring=8):
    if 2 * r * max(squash) < DETAIL: return
    bm2 = bmesh.new(); bmesh.ops.create_cube(bm2, size=2.0)
    cuts = 1 if r * max(squash) < 0.16 else 2
    bmesh.ops.subdivide_edges(bm2, edges=bm2.edges[:], cuts=cuts, use_grid_fill=True)
    ax = axes or (Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1)))
    for vt in bm2.verts:
        p = vt.co.normalized() * r
        vt.co = centre + ax[0] * p.x * squash[0] + ax[1] * p.y * squash[1] + ax[2] * p.z * squash[2]
    bmesh.ops.recalc_face_normals(bm2, faces=bm2.faces)
    self.merge(bm2, mat)

def _box5(self, centre, axes, half, mat, chamfer=0.0):
    if 2 * max(half) < DETAIL: return
    bm2 = bmesh.new(); bmesh.ops.create_cube(bm2, size=1.0)
    for vt in bm2.verts:
        p = vt.co
        vt.co = centre + axes[0] * (p.x * 2 * half[0]) + axes[1] * (p.y * 2 * half[1]) + axes[2] * (p.z * 2 * half[2])
    if chamfer >= 0.012:
        ch = min(chamfer, 0.45 * min(half) * 2)
        bmesh.ops.bevel(bm2, geom=list(bm2.edges), offset=ch, segments=1, affect='EDGES', profile=0.5, clamp_overlap=True)
    self.merge(bm2, mat)

def _prism5(self, pts2, centre, u, v, w, depth, mat, chamfer=0.0):
    xs = [p[0] for p in pts2]; ys = [p[1] for p in pts2]
    if max(max(xs) - min(xs), max(ys) - min(ys), abs(depth)) < DETAIL: return
    bm2 = bmesh.new()
    a = [bm2.verts.new(centre + u * x + v * y) for x, y in pts2]
    b = [bm2.verts.new(centre + u * x + v * y + w * depth) for x, y in pts2]
    bm2.faces.new(list(reversed(a))); bm2.faces.new(b)
    for i in range(len(a)):
        j = (i + 1) % len(a); bm2.faces.new((a[i], a[j], b[j], b[i]))
    bmesh.ops.recalc_face_normals(bm2, faces=bm2.faces)
    if chamfer >= 0.012:
        top = [e for e in bm2.edges if all((vv.co - centre).dot(w) > depth * 0.99 for vv in e.verts)]
        bmesh.ops.bevel(bm2, geom=top, offset=chamfer, segments=1, affect='EDGES', profile=0.5, clamp_overlap=True)
    self.merge(bm2, mat)

def _finish5(self, smooth_angle=35):
    bm = self.bm
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=1e-7)
    loose = [v for v in bm.verts if not v.link_faces]
    if loose: bmesh.ops.delete(bm, geom=loose, context='VERTS')
    # flat areas keep no edges that do not change the shape: merge coplanar faces, then triangulate them cleanly
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(0.5), use_dissolve_boundaries=False, verts=bm.verts[:], edges=bm.edges[:],
                             delimit={'MATERIAL'})
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], quad_method='BEAUTY', ngon_method='BEAUTY')
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(self.name)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(self.name, me); bpy.context.scene.collection.objects.link(ob)
    for m in self.mats: me.materials.append(MATS[m])
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(smooth_angle))
    t = ob.modifiers.new("Triangulate", 'TRIANGULATE'); t.quad_method = 'BEAUTY'; t.ngon_method = 'BEAUTY'; t.keep_custom_normals = True
    w = ob.modifiers.new("WeightedNormal", 'WEIGHTED_NORMAL'); w.mode = 'FACE_AREA'; w.weight = 50; w.keep_sharp = True
    print(self.name, "low tris", sum(len(p.vertices) - 2 for p in me.polygons))
    return ob

LO_PRIMS = dict(loft=_loft5, box=_box5, prism=_prism5, sphere=_sphere5, finish=_finish5)
def use(prims):
    for k, f in prims.items(): setattr(Part, k, f)

# ------------------------------------------------------------------ build LOW (and HIGH when baking)
use(LO_PRIMS)
LOW = build_all()
for o in LOW: o.name = o.name + "_LO"; o.data.name = o.name
base_glove, base_core, base_cuff, base_cuffcore, awk_glove, awk_core, awk_cuff, awk_cuffcore = LOW
TRIS = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in LOW}
print("V5 TRIS", TRIS, "TOTAL", sum(TRIS.values()))

if not globals().get("PREVIEW"):
    TEXD = os.path.join(HERE, "textures"); os.makedirs(TEXD, exist_ok=True)
    use(HI_PRIMS)
    HIGH = build_all()
    for o in HIGH: o.name = o.name + "_HI"; o.data.name = o.name
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.use_denoising = False
    sc.render.bake.margin = 8; sc.render.bake.use_selected_to_active = True
    sc.render.bake.cage_extrusion = 0.025; sc.render.bake.max_ray_distance = 0.05   # tighter: 0.035/0.09 caught neighbouring bands
    import numpy as np

    MATCHED = False      # per-material bake: tried 2026-11-22, it drops details of another material (dial ticks, bezel teeth)
    def bake_hi_to_lo(lo, hi, tag, res=2048, out_res=1024):
        """Bake hi -> lo: Color (diffuse colour), Roughness, Normal (OpenGL tangent space), Metalness."""
        for o in (lo, hi):
            for m in o.modifiers: pass
        bpy.ops.object.select_all(action='DESELECT'); lo.select_set(True); bpy.context.view_layer.objects.active = lo
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.005, scale_to_bounds=True)   # ~10 px gutters at 2048
        bpy.ops.object.mode_set(mode='OBJECT')
        bm_ = bpy.data.materials.new("Bake_" + tag); bm_.use_nodes = True
        N = bm_.node_tree.nodes
        # MATCHED ("exploded") bake: each material's low faces bake ONLY from the same material's high faces, all into one
        # shared atlas. First bake: rays from a low gold band hit the red lame under it -> black/gold camouflage.
        # The low copy is taken with its modifiers APPLIED, so it carries the full mesh's weighted normals into the pieces.
        dg = bpy.context.evaluated_depsgraph_get()
        def split_by_mat(ob, applied):
            out = {}
            src = ob.evaluated_get(dg) if applied else ob
            me_full = bpy.data.meshes.new_from_object(src, preserve_all_data_layers=True, depsgraph=dg) if applied else ob.data
            names = [s.material.name for s in ob.material_slots]
            for idx, nm in enumerate(names):
                me = me_full.copy()
                bmx = bmesh.new(); bmx.from_mesh(me)
                bmesh.ops.delete(bmx, geom=[f for f in bmx.faces if f.material_index != idx], context='FACES')
                bmx.to_mesh(me); bmx.free()
                if len(me.polygons) == 0: bpy.data.meshes.remove(me); continue
                c = bpy.data.objects.new(f"{ob.name}__{nm}", me); bpy.context.scene.collection.objects.link(c)
                c.matrix_world = ob.matrix_world
                if not applied:
                    for md in ob.modifiers:
                        nmd = c.modifiers.new(md.name, md.type)
                        for attr in ("quad_method", "ngon_method", "keep_custom_normals", "mode", "weight", "keep_sharp"):
                            if hasattr(md, attr): setattr(nmd, attr, getattr(md, attr))
                out[nm] = c
            return out
        lo_parts = split_by_mat(lo, True) if MATCHED else {}
        hi_parts = split_by_mat(hi, False) if MATCHED else {}
        for c in lo_parts.values():
            c.data.materials.clear(); c.data.materials.append(bm_)
        # material-ID mask (taken before the low's materials are replaced): the UV area of every face of a polished trim
        # material. Their shape is real geometry on the low, and a near-mirror metal turns a slightly noisy baked normal
        # into black reflection blotches (seen on the Awakened gold edges) -> those faces get a FLAT normal.
        FLAT_NORMAL = {"Gold", "Silver"}
        mnames = [s.material.name for s in lo.material_slots]
        uvl = lo.data.uv_layers.active.data
        flat_mask = np.zeros((res, res), dtype=np.float32)       # rows bottom-up, like Blender's pixels
        def raster_tri(a, b, c):
            xs = (a[0], b[0], c[0]); ys = (a[1], b[1], c[1])
            x0, x1 = max(0, int(min(xs)) - 1), min(res - 1, int(max(xs)) + 2)
            y0, y1 = max(0, int(min(ys)) - 1), min(res - 1, int(max(ys)) + 2)
            if x1 < x0 or y1 < y0: return
            gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
            d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
            if abs(d) < 1e-12: return
            l1 = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / d
            l2 = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / d
            inside = (l1 >= -0.02) & (l2 >= -0.02) & (1 - l1 - l2 >= -0.02)
            flat_mask[y0:y1 + 1, x0:x1 + 1][inside] = 1.0
        for poly in lo.data.polygons:
            if mnames[poly.material_index] in FLAT_NORMAL:
                pts = [(uvl[li].uv[0] * res, uvl[li].uv[1] * res) for li in poly.loop_indices]
                for k in range(1, len(pts) - 1): raster_tri(pts[0], pts[k], pts[k + 1])
        lo.data.materials.clear(); lo.data.materials.append(bm_)
        imgs = {}
        def target(kind, cs):
            img = bpy.data.images.new(f"{tag}_{kind}_bake", res, res, float_buffer=(kind == "Normal")); img.colorspace_settings.name = cs
            node = N.new("ShaderNodeTexImage"); node.image = img; N.active = node
            return img, node
        hmats = [s.material for s in hi.material_slots]
        def bake(kind, btype, cs, **kw):
            img, node = target(kind, cs)
            restore = []
            for m in hmats:
                Nm = m.node_tree.nodes; pb = Nm["Principled BSDF"]
                if btype == 'DIFFUSE':
                    restore.append(("met", m, pb.inputs["Metallic"].default_value)); pb.inputs["Metallic"].default_value = 0.0
                if btype == 'EMIT':
                    outn = Nm["Material Output"]; old = outn.inputs["Surface"].links[0].from_socket
                    em = Nm.new("ShaderNodeEmission"); v = METAL[m.name]; em.inputs["Color"].default_value = (v, v, v, 1)
                    m.node_tree.links.new(em.outputs["Emission"], outn.inputs["Surface"]); restore.append(("emit", m, old, em))
            if not MATCHED:
                bpy.ops.object.select_all(action='DESELECT'); hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo
                bpy.ops.object.bake(type=btype, use_selected_to_active=True, cage_extrusion=0.025,
                                    max_ray_distance=(0.05 if btype == 'NORMAL' else 0.12), margin=12, **kw)   # a miss bakes BLACK: colour/rough/metal reach further
            first = True
            for nm, lp in (lo_parts.items() if MATCHED else []):
                hp = hi_parts.get(nm)
                if hp is None: continue
                bpy.ops.object.select_all(action='DESELECT'); hp.select_set(True); lp.select_set(True); bpy.context.view_layer.objects.active = lp
                bpy.ops.object.bake(type=btype, use_selected_to_active=True, cage_extrusion=0.03, max_ray_distance=0.1,
                                    margin=3, use_clear=first, **kw)          # only same-material geometry: rays can reach further
                first = False
            for r in restore:
                if r[0] == "met": r[1].node_tree.nodes["Principled BSDF"].inputs["Metallic"].default_value = r[2]
                else: r[1].node_tree.links.new(r[2], r[1].node_tree.nodes["Material Output"].inputs["Surface"]); r[1].node_tree.nodes.remove(r[3])
            N.remove(node); imgs[kind] = img
        bake("Color", 'DIFFUSE', 'sRGB', pass_filter={'COLOR'})
        bake("Roughness", 'ROUGHNESS', 'Non-Color')
        bake("Normal", 'NORMAL', 'Non-Color', normal_space='TANGENT')
        bake("Metalness", 'EMIT', 'Non-Color')
        for c in list(lo_parts.values()) + list(hi_parts.values()):
            me_ = c.data; bpy.data.objects.remove(c); bpy.data.meshes.remove(me_)
        # colour x AO (cavities from the baked-away details read on the low mesh), then downsample to the game size
        def arr(img): return np.array(img.pixels[:], dtype=np.float32).reshape(res, res, 4)
        if flat_mask.any():
            nrm = arr(imgs["Normal"]); m_ = flat_mask[..., None]
            nrm[..., :3] = nrm[..., :3] * (1 - m_) + np.array([0.5, 0.5, 1.0], dtype=np.float32) * m_
            imgs["Normal"].pixels.foreach_set(nrm.ravel())
        # (no AO multiply: AO baked selected-to-active starts its rays INSIDE the high mesh and comes out nearly black -
        #  first bake: grey white plating, black blotches on the gold edges)
        out = {}
        for kind in ("Color", "Roughness", "Normal", "Metalness"):
            img = imgs[kind]
            fin = bpy.data.images.new(f"XG5_{tag}_{kind}", res, res); fin.colorspace_settings.name = img.colorspace_settings.name
            fin.pixels.foreach_set(np.array(img.pixels[:], dtype=np.float32))
            fin.scale(out_res, out_res)
            fin.filepath_raw = os.path.join(TEXD, f"XG5_{tag}_{kind}.png"); fin.file_format = 'PNG'; fin.save(); out[kind] = fin
        f = bpy.data.materials.new("XG5_" + tag); f.use_nodes = True; ft = f.node_tree; fb = ft.nodes["Principled BSDF"]
        def tex(kind):
            n_ = ft.nodes.new("ShaderNodeTexImage"); n_.image = out[kind]; return n_
        ft.links.new(tex("Color").outputs["Color"], fb.inputs["Base Color"])
        ft.links.new(tex("Roughness").outputs["Color"], fb.inputs["Roughness"])
        ft.links.new(tex("Metalness").outputs["Color"], fb.inputs["Metallic"])
        nm = ft.nodes.new("ShaderNodeNormalMap"); ft.links.new(tex("Normal").outputs["Color"], nm.inputs["Color"]); ft.links.new(nm.outputs["Normal"], fb.inputs["Normal"])
        lo.data.materials.clear(); lo.data.materials.append(f)
        print("baked", tag)

    pairs = ((LOW[0], HIGH[0], "BaseGlove"), (LOW[2], HIGH[2], "BaseCuff"), (LOW[4], HIGH[4], "AwkGlove"), (LOW[6], HIGH[6], "AwkCuff"))
    for lo, hi, tag in pairs: bake_hi_to_lo(lo, hi, tag)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "XGlovesV5_work.blend"))   # LOW + HIGH side by side (for renders)
    # ---------------------------------------------------- split by finger segment, mirror, export (as v4), then save
    exec(_v1.split("# ================================================================== bake + mirror + export (skipped by preview.py)")[1].split('if not globals().get("PREVIEW"):')[0])
    bake_object = None
    for o in HIGH: bpy.data.objects.remove(o)
    for o in LOW: o.name = o.name.replace("_LO", ""); o.data.name = o.name
    _tail5 = _v3tail.split('if not globals().get("PREVIEW"):', 1)[1]
    _tail5 = _tail5.split("    S = Vector((1.06, 1.08, 1.18))", 1)[1]
    _tail5 = "    S = Vector((1.06, 1.08, 1.18))" + _tail5
    for a_, b_ in (("XGlovesV3_roblox.glb", "XGlovesV5_roblox.glb"), ("XGlovesV3.blend", "XGlovesV5.blend"),
                   ("gauntlet_joints_v3.json", "gauntlet_joints_v5.json"), ("exported v3", "exported v5")):
        _tail5 = _tail5.replace(a_, b_)
    exec("if True:\n" + _tail5)
