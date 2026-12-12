# X-Gloves v4 (2026-11-21): the v3 DESIGN, unchanged, rebuilt with topology ~10x cleaner than v3.1.
# (The user rejected a design revamp: "return the design to v3 but adjust the topology to be 10x cleaner".)
# v3.1 audit (72 pieces): 1632 triangles, 1072 n-gons, 24 poles(6+), 2272 non-manifold (open) edges.
# Every defect is fixed WHERE IT IS MADE, not cleaned up afterwards:
#   caps        all-quad caps: a support loop inset next to the rim, then a QUAD DISK (an m x m grid mapped onto the disc,
#               boundary 4m = n) when n % 4 == 0, rows of quads (a strip) for other even n, one triangle only for odd n.
#   open shells nothing is left open: a profile whose two ends meet (cuff bands, the sky-ring band, the dial glass ring) is
#               BRIDGED end to end into a closed ring; sleeves / washers / the wrist skirt get a real 0.012 thickness and
#               closed rims; a single open end becomes a recessed WELL with a quad floor (glows / gems sit in front of it).
#   chamfers    2-segment chamfers (1 segment made a triangle at every box corner; 2 gives an all-quad corner patch and a
#               tighter highlight).
#   outlines    prism caps filled with quads: a centre fan of quads for star shapes (the dial star), strips for convex
#               plates, triangulate + join-to-quads for the few concave outlines.
#   finish      merge by distance, dissolve degenerate, delete loose, any n-gon left -> quads; then v3.1's triangulate
#               (beauty) + weighted normals before the bake.
#   blender -b --factory-startup -P make_gauntlets_v4.py      (PREVIEW = True in globals: build only, no bake/export)
import bpy, bmesh, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else globals().get("HERE")
_v31 = open(os.path.join(HERE, "make_gauntlets_v31.py"), encoding="utf-8").read()
exec(_v31.split("# ------------------------------------------------------------------ build + bake + export, renamed to v3.1")[0])

T_SHELL = 0.012           # thickness given to every formerly open sleeve / washer
CAP_INSET4 = 0.86         # the support loop next to every cap rim (as v3.1)

def _plane_axes(c, ring):
    """Two in-plane axes for a planar ring of verts around c (from its own geometry)."""
    p0 = ring[0].co - c
    u = p0.normalized() if p0.length > 1e-9 else Vector((1, 0, 0))
    nrm = Vector((0, 0, 0))
    for i in range(len(ring)):
        a, b = ring[i].co - c, ring[(i + 1) % len(ring)].co - c
        nrm += a.cross(b)
    nrm = nrm.normalized() if nrm.length > 1e-12 else Vector((0, 0, 1))
    v = nrm.cross(u).normalized()
    return u, v, nrm

def quad_fill(bm, ring, c, face):
    """Fill a closed, planar, roughly convex ring of verts (CCW or CW) with quads. Returns the new faces."""
    n = len(ring)
    out = []
    if n == 3: return [face(ring)]
    if n == 4: return [face(ring)]
    if n % 4 == 0 and n >= 8:
        m = n // 4
        u, v, _ = _plane_axes(c, ring)
        Ru = max(abs((p.co - c).dot(u)) for p in ring); Rv = max(abs((p.co - c).dot(v)) for p in ring)
        k = 0.62
        G = [[None] * (m + 1) for _ in range(m + 1)]
        for a in range(m + 1):
            for b in range(m + 1):
                s = -1 + 2 * a / m; t = -1 + 2 * b / m
                x = s * math.sqrt(max(0.0, 1 - t * t / 2)); y = t * math.sqrt(max(0.0, 1 - s * s / 2))
                G[a][b] = bm.verts.new(c + u * (x * Ru * k) + v * (y * Rv * k))
        for a in range(m):
            for b in range(m):
                out.append(face((G[a][b], G[a + 1][b], G[a + 1][b + 1], G[a][b + 1])))
        bnd = [G[a][0] for a in range(m)] + [G[m][b] for b in range(m)] + [G[a][m] for a in range(m, 0, -1)] + [G[0][b] for b in range(m, 0, -1)]
        ang = lambda p: math.atan2((p.co - c).dot(v), (p.co - c).dot(u))
        ra = [ang(p) for p in ring]; ba = [ang(p) for p in bnd]
        # ring direction vs boundary direction (both CCW in u/v if the ring's angles increase)
        inc = sum(((ra[(i + 1) % n] - ra[i] + math.pi) % (2 * math.pi) - math.pi) for i in range(n)) > 0
        if not inc: bnd = bnd[::-1]; ba = ba[::-1]
        best, bo = 1e9, 0
        for o in range(n):
            err = sum(abs((ra[i] - ba[(i + o) % n] + math.pi) % (2 * math.pi) - math.pi) for i in range(0, n, max(1, n // 8)))
            if err < best: best, bo = err, o
        for i in range(n):
            j = (i + 1) % n
            out.append(face((ring[i], ring[j], bnd[(j + bo) % n], bnd[(i + bo) % n])))
        return out
    # rows of quads (+ one triangle for odd n): try every rotation / ear and keep the split whose worst corner angle is
    # widest, so long thin outlines (the finger spine arrows) get the triangle at the tip and no slivers
    def worst(polys):
        w = 180.0
        for q in polys:
            vs = [p.co for p in q]
            for i in range(len(vs)):
                d1, d2 = vs[i - 1] - vs[i], vs[(i + 1) % len(vs)] - vs[i]
                if d1.length < 1e-12 or d2.length < 1e-12: return 0.0
                w = min(w, math.degrees(d1.angle(d2)))
        return w
    def strip(rr):
        m_ = len(rr)
        return [(rr[i], rr[i + 1], rr[m_ - 2 - i], rr[m_ - 1 - i]) for i in range(m_ // 2 - 1)]
    best, plan = -1.0, None
    for o in range(n):
        rr = ring[o:] + ring[:o]
        if n % 2 == 1:
            polys = [(rr[-1], rr[0], rr[1])] + strip(rr[1:])            # ear at rr[0], strip the rest (even count)
        else:
            polys = strip(rr)
        sc = worst(polys)
        if sc > best: best, plan = sc, polys
    for q in plan: out.append(face(q))
    return out

# ------------------------------------------------------------------ Part.loft: quad caps, no open ends
def _loft4(self, secs, mat, n=24, cap0=True, cap1=True, phase=0.0):
    bm, rings = self.bm, []
    for (c, u, v, hu, hv, e) in secs:
        ring = []
        for i in range(n):
            a = 2 * math.pi * i / n + phase
            x, y = sup(math.cos(a), math.sin(a), e)
            ring.append(bm.verts.new(c + u * (x * hu) + v * (y * hv)))
        rings.append(ring)
    k = self.mi(mat); faces = []
    def face(vs):
        f = bm.faces.new(vs); f.material_index = k; f[self.layer] = self.seg; faces.append(f); return f
    def band(r0, r1):
        for i in range(n):
            j = (i + 1) % n
            face((r0[i], r0[j], r1[j], r1[i]))
    for r0, r1 in zip(rings, rings[1:]): band(r0, r1)
    rad = lambda s: max(s[3], s[4])
    def cap(ring, c):
        if max((vt.co - c).length for vt in ring) < 0.04:                    # tiny caps (pins, rivets, fuel-line joints):
            quad_fill(bm, ring, c, face); return                              # a support loop there is invisible, just cost
        inner = [bm.verts.new(c + (vt.co - c) * CAP_INSET4) for vt in ring]   # support loop next to the rim
        band(ring, inner)
        quad_fill(bm, inner, c, face)
    def well(ring, c, back):
        """a single open end -> a short recessed well with a quad floor (behind whatever sits in the opening)"""
        lip = [bm.verts.new(c + (vt.co - c) * 0.9) for vt in ring]
        band(ring, lip)
        floor_c = c + back
        floor = [bm.verts.new(vt.co + back) for vt in lip]
        band(lip, floor)
        cap(floor, floor_c)
    if not cap0 and not cap1:
        c0, cL = secs[0][0], secs[-1][0]
        same_plane = (c0 - cL).length < 1e-6
        ratio = min(rad(secs[0]), rad(secs[-1])) / max(rad(secs[0]), rad(secs[-1]), 1e-9)
        bridge = len(secs) >= 3 and (c0 - cL).length < 0.6 * (rad(secs[0]) + rad(secs[-1])) / 2 and ratio > 0.8
        if bridge:
            band(rings[-1], rings[0])                                         # the profile closes on itself
        else:
            # give it a real thickness: an inner shell + closed rims
            inner_rings = []
            if len(secs) == 2 and same_plane:
                u_, v_ = secs[0][1], secs[0][2]; nrm = u_.cross(v_).normalized()
                for ring in rings: inner_rings.append([bm.verts.new(vt.co - nrm * T_SHELL) for vt in ring])
            else:
                for ring, s in zip(rings, secs):
                    cc = s[0]; r = max(rad(s), 1e-6)
                    for vt in ring: vt.co = cc + (vt.co - cc) * (1 - 0.003 / r)     # 0.003 clear of whatever it sits in
                    inner_rings.append([bm.verts.new(cc + (vt.co - cc) * (1 - T_SHELL / r)) for vt in ring])
            for r0, r1 in zip(inner_rings, inner_rings[1:]): band(r1, r0)
            band(rings[0], inner_rings[0]); band(inner_rings[-1], rings[-1])
    else:
        axis = (secs[-1][0] - secs[0][0])
        depth = min(0.03, max(0.006, axis.length * 0.4))
        ax = axis.normalized() if axis.length > 1e-9 else (secs[0][1].cross(secs[0][2])).normalized()
        if cap0: cap(rings[0], secs[0][0])
        else: well(rings[0], secs[0][0], ax * depth)
        if cap1: cap(rings[-1], secs[-1][0])
        else: well(rings[-1], secs[-1][0], -ax * depth)
    return faces
Part.loft = _loft4

# cuff_ring: v1 built an outer profile + a separate inner wall. Now the profile loft is bridged end to end (= the inner
# wall), so the separate wall would be a duplicate.
def cuff_ring(P, z0, z1, half, thick, mat, e=4.0, n=40, lip=0.0, flare=0.0):
    o0, o1 = half + flare, half
    secs = [(Vector((0, 0, z0)), X, Y, o0 - thick, o0 - thick, e), (Vector((0, 0, z0)), X, Y, o0 + lip, o0 + lip, e),
            (Vector((0, 0, z0 + 0.03)), X, Y, o0 + lip, o0 + lip, e), (Vector((0, 0, z0 + 0.04)), X, Y, o0, o0, e),
            (Vector((0, 0, z1 - 0.04)), X, Y, o1, o1, e), (Vector((0, 0, z1 - 0.03)), X, Y, o1 + lip, o1 + lip, e),
            (Vector((0, 0, z1)), X, Y, o1 + lip, o1 + lip, e), (Vector((0, 0, z1)), X, Y, o1 - thick, o1 - thick, e)]
    P.loft(secs, mat, n=n, cap0=False, cap1=False)

# ------------------------------------------------------------------ Part.box: 2-segment chamfer (all-quad corners)
def _box4(self, centre, axes, half, mat, chamfer=0.0):
    bm2 = bmesh.new(); bmesh.ops.create_cube(bm2, size=1.0)
    for vt in bm2.verts:
        p = vt.co
        vt.co = centre + axes[0] * (p.x * 2 * half[0]) + axes[1] * (p.y * 2 * half[1]) + axes[2] * (p.z * 2 * half[2])
    if chamfer >= 0.005:                       # (sub-0.005 chamfers - bezel teeth, slats - are invisible; they cost ~50 tris each)
        ch = min(chamfer, 0.45 * min(half) * 2)
        bmesh.ops.bevel(bm2, geom=list(bm2.edges), offset=ch, segments=2, affect='EDGES', profile=0.5, clamp_overlap=True)
    self.merge(bm2, mat)
Part.box = _box4

# ------------------------------------------------------------------ Part.prism: quad caps, chamfer on the top rim only
def _is_convex(pts):
    s = 0
    for i in range(len(pts)):
        a, b, c = pts[i], pts[(i + 1) % len(pts)], pts[(i + 2) % len(pts)]
        cr = (b[0] - a[0]) * (c[1] - b[1]) - (b[1] - a[1]) * (c[0] - b[0])
        if abs(cr) < 1e-12: continue
        if s == 0: s = 1 if cr > 0 else -1
        elif (cr > 0) != (s > 0): return False
    return True
def _star_shaped(pts):
    cx = sum(p[0] for p in pts) / len(pts); cy = sum(p[1] for p in pts) / len(pts)
    ang = [math.atan2(p[1] - cy, p[0] - cx) for p in pts]
    d = [((ang[(i + 1) % len(ang)] - ang[i] + math.pi) % (2 * math.pi) - math.pi) for i in range(len(ang))]
    return all(x > 1e-6 for x in d) or all(x < -1e-6 for x in d), (cx, cy)

def _prism4(self, pts2, centre, u, v, w, depth, mat, chamfer=0.0):
    pts2 = list(pts2)
    if len(pts2) % 2 == 1 and chamfer <= 0:    # odd outline -> an extra point on the longest edge so the caps are all quads
        # (NOT on chamfered outlines: the bevel turns that 180-degree corner into slivers + poles)
        L_ = [math.dist(pts2[i], pts2[(i + 1) % len(pts2)]) for i in range(len(pts2))]
        i_ = max(range(len(pts2)), key=lambda i: L_[i]); j_ = (i_ + 1) % len(pts2)
        pts2.insert(i_ + 1, ((pts2[i_][0] + pts2[j_][0]) / 2, (pts2[i_][1] + pts2[j_][1]) / 2))
    bm2 = bmesh.new()
    a = [bm2.verts.new(centre + u * x + v * y) for x, y in pts2]
    b = [bm2.verts.new(centre + u * x + v * y + w * depth) for x, y in pts2]
    for i in range(len(a)):
        j = (i + 1) % len(a); bm2.faces.new((a[i], a[j], b[j], b[i]))
    top = bm2.faces.new(b)
    if chamfer > 0:
        rim = [e for e in top.edges]
        bmesh.ops.bevel(bm2, geom=rim, offset=chamfer, segments=2, affect='EDGES', profile=0.5, clamp_overlap=True)
        top = max((f for f in bm2.faces if f.normal.dot(w) > 0.99 or f.normal.dot(w) < -0.99), key=lambda f: f.calc_area())
    def fill(face_or_verts, ctr_off):
        if isinstance(face_or_verts, list): vs = face_or_verts; old = None
        else: vs = list(face_or_verts.verts); old = face_or_verts
        pts = [((vt.co - centre).dot(u), (vt.co - centre).dot(v)) for vt in vs]
        if old is not None: bmesh.ops.delete(bm2, geom=[old], context='FACES_ONLY')
        mk = lambda q: bm2.faces.new(q)
        n = len(vs)
        star, (cx, cy) = _star_shaped(pts)
        if _is_convex(pts):
            c = sum((vt.co for vt in vs), Vector()) / n
            quad_fill(bm2, vs, c, mk)
        elif star and n % 2 == 0:
            c = bm2.verts.new(centre + u * cx + v * cy + w * ctr_off)
            for k in range(0, n, 2):
                mk((c, vs[k], vs[(k + 1) % n], vs[(k + 2) % n]))
        else:
            # split into two CONVEX pieces with one diagonal from a reflex corner, both pieces with an even count when
            # possible; keep the split with the widest worst angle. Fallback: triangulate + join.
            best, pick = -1.0, None
            for i in range(n):
                for j in range(n):
                    if abs(i - j) < 2 or (i == 0 and j == n - 1) or (j == 0 and i == n - 1): continue
                    A = [vs[(i + k) % n] for k in range(((j - i) % n) + 1)]
                    Bv = [vs[(j + k) % n] for k in range(((i - j) % n) + 1)]
                    pa = [((vt.co - centre).dot(u), (vt.co - centre).dot(v)) for vt in A]
                    pb = [((vt.co - centre).dot(u), (vt.co - centre).dot(v)) for vt in Bv]
                    if not (_is_convex(pa) and _is_convex(pb)): continue
                    odd = (len(A) % 2) + (len(Bv) % 2)
                    sc = (180 - odd * 60)
                    if sc > best: best, pick = sc, (A, Bv)
            if pick:
                for piece in pick:
                    c = sum((vt.co for vt in piece), Vector()) / len(piece)
                    quad_fill(bm2, piece, c, mk)
                return
            f = bm2.faces.new(vs)
            res = bmesh.ops.triangulate(bm2, faces=[f], quad_method='BEAUTY', ngon_method='BEAUTY')
            bmesh.ops.join_triangles(bm2, faces=res["faces"], angle_face_threshold=math.radians(180), angle_shape_threshold=math.radians(180), cmp_seam=False, cmp_sharp=False, cmp_uvs=False, cmp_vcols=False, cmp_materials=False)
    fill(top, (top.verts[0].co - centre).dot(w))
    fill(list(reversed(a)), 0.0)
    bmesh.ops.recalc_face_normals(bm2, faces=bm2.faces)
    self.merge(bm2, mat)
Part.prism = _prism4
_merge0 = Part.merge
def _merge4(self, bm2, mat):
    bmesh.ops.remove_doubles(bm2, verts=bm2.verts, dist=1e-6)       # weld inside this one shape only
    _merge0(self, bm2, mat)
Part.merge = _merge4

# ------------------------------------------------------------------ finish: nothing above 4 sides survives
_finish31 = Part.finish
def _finish4(self, smooth_angle=38):
    # NO global merge-by-distance: it welded separate parts that merely touch (the cuff lining to the lames, two plates on
    # the back of the hand) into 8-edge poles. Every shape is already welded on its own when it is built.
    bm = self.bm
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=1e-7)
    loose = [v for v in bm.verts if not v.link_faces]
    if loose: bmesh.ops.delete(bm, geom=loose, context='VERTS')
    ng = [f for f in bm.faces if len(f.verts) > 4]
    if ng:
        res = bmesh.ops.triangulate(bm, faces=ng, quad_method='BEAUTY', ngon_method='BEAUTY')
        bmesh.ops.join_triangles(bm, faces=res["faces"], angle_face_threshold=math.radians(40), angle_shape_threshold=math.radians(180), cmp_seam=False, cmp_sharp=False, cmp_uvs=False, cmp_vcols=False, cmp_materials=True)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(self.name)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(self.name, me); bpy.context.scene.collection.objects.link(ob)
    for m in self.mats: me.materials.append(MATS[m])
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(smooth_angle))
    t = ob.modifiers.new("Triangulate", 'TRIANGULATE'); t.quad_method = 'BEAUTY'; t.ngon_method = 'BEAUTY'; t.keep_custom_normals = True
    w = ob.modifiers.new("WeightedNormal", 'WEIGHTED_NORMAL'); w.mode = 'FACE_AREA'; w.weight = 50; w.keep_sharp = True
    print(self.name, "tris", sum(len(p.vertices) - 2 for p in me.polygons))
    return ob
Part.finish = _finish4

# ------------------------------------------------------------------ build (the v3 design, unchanged) + bake + export as v4
_v3 = open(os.path.join(HERE, "make_gauntlets_v3.py"), encoding="utf-8").read()
_tail = "base_glove, base_core = build_base_v3()" + _v3.split("base_glove, base_core = build_base_v3()", 1)[1]
for a_, b_ in (("XG3_", "XG4_"), ("XGlovesV3_roblox.glb", "XGlovesV4_roblox.glb"), ("XGlovesV3.blend", "XGlovesV4.blend"),
               ("gauntlet_joints_v3.json", "gauntlet_joints_v4.json"), ("V3 TRIS", "V4 TRIS"), ("exported v3", "exported v4")):
    _tail = _tail.replace(a_, b_)
exec(_tail)
