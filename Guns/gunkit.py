# gunkit - reusable Blender (bpy/bmesh) parts for modelling Roblox guns headlessly.
# Learned from the user's reference guns (pistola1.blend, Beretta M9 pistol.blend); see GUN_MODELLING_GUIDE.md.
#
# Usage from a gun script (run with: blender -b --factory-startup -P make_xxx.py):
#   import sys; sys.path.insert(0, r"C:\Users\tyren\OneDrive\Documents\RobloxAssets\Guns")
#   from gunkit import *
#   K = Kit(scale=0.0044, origin=(420, 300))     # side-view drawing units -> studs
#
# Conventions
#   * Every shape is drawn in a SIDE VIEW in "drawing units" (like an SVG: x toward the grip, y DOWN),
#     converted by K.P(x, y) -> Blender (X, Z). Y is the gun's thickness (+Y = the gun's right side).
#   * Thickness values (t0/t1, half widths) are in studs.
#   * Hard-surface finish: flat 1-segment chamfers (K.chamfer), flat shading. Round bevels only where asked.
#   * One material per finished object so each object becomes one Roblox MeshPart; keep each < 20k tris.
import bpy, bmesh, math

class Kit:
    def __init__(self, scale=0.0044, origin=(420, 300), collection=None, soft=False):
        """soft=False: flat 1-segment chamfers + flat shading (pistola1 style).
        soft=True : rounded 3-segment bevels with hardened normals + smooth shading (M2 / Beretta style, the
                    game-ready stand-in for bevel + subdivision surface)."""
        self.S = scale; self.ox, self.oy = origin
        self.col = collection or bpy.context.collection
        self.soft = soft

    # ------------------------------------------------------------ coordinates
    def P(self, x, y): return ((x - self.ox) * self.S, (self.oy - y) * self.S)
    def wp(self, x, y, t=0.0): X, Z = self.P(x, y); return (X, t, Z)
    def u(self, n): return n * self.S                                  # drawing units -> studs

    # ------------------------------------------------------------ materials
    @staticmethod
    def mat(name, rgb, metal=0.8, rough=0.35, emit=None):
        m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
        m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (*rgb, 1); b.inputs["Metallic"].default_value = metal
        b.inputs["Roughness"].default_value = rough
        if emit:
            b.inputs["Emission Color"].default_value = (*emit, 1); b.inputs["Emission Strength"].default_value = 2.0
        return m

    # ------------------------------------------------------------ 2D outlines
    @staticmethod
    def outline(cmds, seg=10):
        """Mini SVG path, absolute coords: ('M',x,y) ('L',x,y) ('H',x) ('V',y) ('Q',cx,cy,x,y) ('C',c1x,c1y,c2x,c2y,x,y)."""
        pts = []; cur = None
        for c in cmds:
            k = c[0]
            if k in 'ML': cur = (c[1], c[2]); pts.append(cur)
            elif k == 'H': cur = (c[1], cur[1]); pts.append(cur)
            elif k == 'V': cur = (cur[0], c[1]); pts.append(cur)
            elif k == 'Q':
                p0, p1, p2 = cur, (c[1], c[2]), (c[3], c[4])
                for i in range(1, seg + 1):
                    t = i / seg
                    pts.append(tuple((1 - t) ** 2 * p0[j] + 2 * (1 - t) * t * p1[j] + t * t * p2[j] for j in range(2)))
                cur = p2
            elif k == 'C':
                p0, p1, p2, p3 = cur, (c[1], c[2]), (c[3], c[4]), (c[5], c[6])
                for i in range(1, seg + 1):
                    t = i / seg
                    pts.append(tuple((1 - t) ** 3 * p0[j] + 3 * (1 - t) ** 2 * t * p1[j] + 3 * (1 - t) * t * t * p2[j] + t ** 3 * p3[j] for j in range(2)))
                cur = p3
        while len(pts) > 1 and math.dist(pts[0], pts[-1]) < 1e-6: pts.pop()
        return pts

    @staticmethod
    def offset_poly(pts, d):
        """Offset a closed polygon inward (d > 0, for a counter-clockwise-in-screen polygon flip the sign) by miter."""
        n = len(pts); out = []
        area = sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n))
        s = 1 if area > 0 else -1
        for i in range(n):
            p0, p1, p2 = pts[i - 1], pts[i], pts[(i + 1) % n]
            def nrm(a, b):
                dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy) or 1
                return (-dy / L * s, dx / L * s)
            n1, n2 = nrm(p0, p1), nrm(p1, p2)
            m = (n1[0] + n2[0], n1[1] + n2[1]); L = math.hypot(*m) or 1; m = (m[0] / L, m[1] / L)
            cosh = max(0.35, m[0] * n1[0] + m[1] * n1[1])
            out.append((p1[0] + m[0] * d / cosh, p1[1] + m[1] * d / cosh))
        return out

    # ------------------------------------------------------------ solids
    def _link(self, name, bm, m):
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
        if m: me.materials.append(m)
        ob = bpy.data.objects.new(name, me); self.col.objects.link(ob); return ob

    def prism(self, name, pts2d, t0, t1, m=None, raw=False):
        """Side-view polygon extruded across the thickness from t0 to t1 (studs)."""
        bm = bmesh.new()
        conv = (lambda p: p) if raw else (lambda p: self.P(*p))
        lo = [bm.verts.new((X, t0, Z)) for X, Z in map(conv, pts2d)]
        hi = [bm.verts.new((X, t1, Z)) for X, Z in map(conv, pts2d)]
        bm.faces.new(lo[::-1]); bm.faces.new(hi)
        for i in range(len(lo)):
            j = (i + 1) % len(lo); bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
        return self._link(name, bm, m)

    def box(self, name, x0, y0, x1, y1, t0, t1, m=None):
        return self.prism(name, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)], t0, t1, m)

    def cyl(self, name, center, axis, r, depth, segs=32, m=None):
        bpy.ops.mesh.primitive_cylinder_add(vertices=segs, radius=r, depth=depth, location=center)
        ob = bpy.context.active_object; ob.name = name
        if axis == 'Y': ob.rotation_euler = (math.radians(90), 0, 0)
        if axis == 'X': ob.rotation_euler = (0, math.radians(90), 0)
        bpy.ops.object.transform_apply(rotation=True)
        if m: ob.data.materials.append(m)
        return ob

    def capsule(self, name, cx, cy, length, width, ang_deg, t0, t1, m=None):
        """Round-ended slot in the side view, centre (cx, cy), long axis rotated ang_deg from vertical."""
        r = width / 2; half = max(0.0, length / 2 - r); a = math.radians(ang_deg); pts = []
        for k in range(9):
            q = math.pi * k / 8; pts.append((r * math.cos(q), -half - r * math.sin(q)))
        for k in range(9):
            q = math.pi + math.pi * k / 8; pts.append((r * math.cos(q), half - r * math.sin(q)))
        pts = [(cx + x * math.cos(a) - y * math.sin(a), cy + x * math.sin(a) + y * math.cos(a)) for x, y in pts]
        return self.prism(name, pts, t0, t1, m)

    def strip(self, name, path_pts, w0, w1, half_t, m=None):
        """A blade/rod following a side-view polyline, width tapering w0 -> w1 (drawing units), thickness 2*half_t."""
        bm = bmesh.new(); prev = None; n = len(path_pts)
        for i, (x, y) in enumerate(path_pts):
            a = path_pts[max(i - 1, 0)]; b = path_pts[min(i + 1, n - 1)]
            dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy) or 1; nx, ny = -dy / L, dx / L
            w = (w0 + (w1 - w0) * i / max(n - 1, 1)) / 2
            pa, pb = self.P(x + nx * w, y + ny * w), self.P(x - nx * w, y - ny * w)
            vs = [bm.verts.new((pa[0], -half_t, pa[1])), bm.verts.new((pb[0], -half_t, pb[1])),
                  bm.verts.new((pb[0], half_t, pb[1])), bm.verts.new((pa[0], half_t, pa[1]))]
            if prev:
                for k in range(4): bm.faces.new((prev[k], vs[k], vs[(k + 1) % 4], prev[(k + 1) % 4]))
            else: bm.faces.new(vs[::-1])
            prev = vs
        bm.faces.new(prev)
        return self._link(name, bm, m)

    # ------------------------------------------------------------ modifiers
    @staticmethod
    def apply(ob, md):
        bpy.context.view_layer.objects.active = ob; bpy.ops.object.modifier_apply(modifier=md.name)

    def cut(self, target, cutters):
        for c in cutters:
            md = target.modifiers.new("cut", 'BOOLEAN'); md.operation = 'DIFFERENCE'; md.object = c; md.solver = 'EXACT'
            self.apply(target, md); bpy.data.objects.remove(c, do_unlink=True)
        return target

    def add(self, target, others):
        for c in others:
            md = target.modifiers.new("add", 'BOOLEAN'); md.operation = 'UNION'; md.object = c; md.solver = 'EXACT'
            self.apply(target, md); bpy.data.objects.remove(c, do_unlink=True)
        return target

    def chamfer(self, ob, width, angle=40, segs=None):
        """Edge finish. Flat 1-segment chamfer, or (Kit.soft) a rounded bevel with hardened normals:
        thin highlights along every edge like the M2 (bevel + subsurf) and the Beretta."""
        md = ob.modifiers.new("Bevel", 'BEVEL'); md.width = width
        md.limit_method = 'ANGLE'; md.angle_limit = math.radians(angle); md.use_clamp_overlap = True
        if self.soft:
            md.segments = segs or 3; md.profile = 0.5; md.harden_normals = True
            ob.data.shade_smooth()
        else:
            md.segments = segs or 1
        self.apply(ob, md); return ob

    def rivets(self, name, pts, r_units, t, m, dome=0.6, segs=12):
        """Row of domed rivets/screw heads on a face at thickness t (both sides: mirror the result)."""
        rs = []
        for x, y in pts:
            bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=6, radius=self.u(r_units), location=self.wp(x, y, t))
            o = bpy.context.active_object; o.scale = (1, dome, 1); bpy.ops.object.transform_apply(scale=True)
            o.data.shade_smooth(); rs.append(o)
        return self.join(name, rs, m)

    def round_circle_rim(self, ob, center_xz, r, half_t, width=0.035, segs=5):
        """Rounded bevel ONLY on the rim edges of a circular cut (centre in Blender X/Z, radius in studs)."""
        me = ob.data
        bw = me.attributes.get("bevel_weight_edge") or me.attributes.new("bevel_weight_edge", 'FLOAT', 'EDGE')
        for e in me.edges:
            a, b = me.vertices[e.vertices[0]].co, me.vertices[e.vertices[1]].co
            da = math.hypot(a.x - center_xz[0], a.z - center_xz[1]); db = math.hypot(b.x - center_xz[0], b.z - center_xz[1])
            if abs(da - r) < 2e-3 and abs(db - r) < 2e-3 and abs(abs(a.y) - half_t) < 1e-4 and abs(abs(b.y) - half_t) < 1e-4:
                bw.data[e.index].value = 1.0
        md = ob.modifiers.new("Rim", 'BEVEL'); md.limit_method = 'WEIGHT'; md.width = width; md.segments = segs
        self.apply(ob, md); return ob

    def join(self, name, obs, m=None):
        obs = [o for o in obs if o]
        bpy.ops.object.select_all(action='DESELECT')
        for o in obs: o.select_set(True)
        bpy.context.view_layer.objects.active = obs[0]
        bpy.ops.object.join(); ob = obs[0]; ob.name = name; ob.data.name = name
        if m: ob.data.materials.clear(); ob.data.materials.append(m)
        return ob

    def to_origin(self, ob):
        bpy.context.scene.cursor.location = (0, 0, 0)
        bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
        bpy.ops.object.origin_set(type='ORIGIN_CURSOR')

    def mirror_y(self, ob):
        """Duplicate across the gun's centre plane (for parts modelled on the +Y side only)."""
        self.to_origin(ob)
        md = ob.modifiers.new("mir", 'MIRROR'); md.use_axis[0] = False; md.use_axis[1] = True; self.apply(ob, md)
        return ob

    # ------------------------------------------------------------ gun parts (the shared anatomy)
    def serrations(self, target, xs, cy, length, width, ang, depth, half_t, both=True):
        """Cocking serrations: round-ended slots cut `depth` studs into the side faces at +/-half_t."""
        cs = []
        for x in xs:
            cs.append(self.capsule("ser", x, cy, length, width, ang, half_t - depth, half_t + 0.2))
            if both: cs.append(self.capsule("ser", x, cy, length, width, ang, -half_t - 0.2, -half_t + depth))
        return self.cut(target, cs)

    def bore(self, target, x_face, cy, r_bore, r_counter=None, cb_depth=0.03):
        """Crowned bore drilled along -X from the muzzle face at drawing x_face."""
        X, Z = self.P(x_face, cy); cs = []
        if r_counter: cs.append(self.cyl("cb", (X, 0, Z), 'X', r_counter, cb_depth, 40))
        cs.append(self.cyl("bore", (X, 0, Z), 'X', r_bore, 0.8, 40))
        return self.cut(target, cs)

    def front_sight(self, name, x0, x1, y_base, height, half_w, m, base_h=6, base_extra=6):
        """Blade post on a dovetail base."""
        base = self.box(name + "Base", x0 - base_extra, y_base - base_h, x1 + base_extra, y_base + 0.5, -half_w * 2, half_w * 2, m)
        post = self.prism(name + "Post", [(x0, y_base - base_h), (x1, y_base - base_h), (x1 - 2, y_base - base_h - height),
                                          (x0 + 2, y_base - base_h - height)], -half_w, half_w, m)
        self.chamfer(base, 0.006); self.chamfer(post, 0.004)
        return self.join(name, [base, post], m)

    def rear_sight(self, name, x0, x1, y_base, height, half_w, notch_w, m):
        """Two-ear rear sight with a square notch (drawing units for x/height, studs for half widths)."""
        rs = self.prism(name, [(x0, y_base), (x1, y_base), (x1, y_base - height), (x1 - 8, y_base - height - 2),
                               (x0 + 8, y_base - height - 2), (x0, y_base - height + 4)], -half_w, half_w, m)
        self.cut(rs, [self.box("notch", x0 - 5, y_base - height - 6, x1 + 5, y_base - height * 0.45, -notch_w, notch_w)])
        return self.chamfer(rs, 0.005)

    def sight_dots(self, name, pts, r, m):
        """Small dots on rear-facing sight faces: pts = [(x_face, y, t), ...]; disc along X."""
        ds = [self.cyl("dot", self.wp(x, y, t), 'X', r, 0.008, 16) for x, y, t in pts]
        return self.join(name, ds, m)

    def ejection_port(self, target, x0, x1, y0, y1, half_t, depth, hood_m=None):
        """Window cut into the +Y side/top of a slide or barrel, with a recessed chamber hood inside."""
        self.cut(target, [self.box("port", x0, y0 - 8, x1, y1, half_t - depth, half_t + 0.3)])
        if hood_m:
            hood = self.box("Hood", x0 + 3, y0 + 3, x1 - 3, y1 + 2, half_t - depth - 0.06, half_t - depth + 0.012, hood_m)
            return self.chamfer(hood, 0.004)

    def hammer(self, name, pivot, m, half_t=0.05, knurl=5):
        """Exposed hammer: body round at the pivot, spur rising back with knurled grooves and a ring hole."""
        px, py = pivot
        pts = self.outline([('M', px - 12, py + 14), ('Q', px - 16, py, px - 8, py - 12), ('L', px + 6, py - 30),
                            ('Q', px + 12, py - 40, px + 24, py - 44), ('L', px + 34, py - 40), ('Q', px + 30, py - 30, px + 20, py - 24),
                            ('L', px + 14, py - 4), ('Q', px + 12, py + 12, px, py + 16), ('L', px - 12, py + 14)], 6)
        h = self.prism(name, pts, -half_t, half_t, m)
        cs = [self.cyl("ring", self.wp(px + 8, py - 18), 'Y', self.u(4.5), 2 * half_t + 0.2, 20)]
        for i in range(knurl):
            cs.append(self.capsule("kn", px + 16 + i * 3.6, py - 41 + i * 0.6, 14, 1.6, 60, -half_t - 0.1, half_t + 0.1))
        self.cut(h, cs); self.chamfer(h, 0.004, 50)
        pin = self.cyl(name + "Pin", self.wp(px, py), 'Y', self.u(4), 2 * half_t + 0.02, 16)
        return self.join(name, [h, pin], m)

    def lever(self, name, pts, t0, t1, m, pivot=None, pin_r=4, ch=0.004):
        """Flat lever/paddle on the +Y side (mirror it if ambidextrous), optional pivot pin head."""
        lv = self.prism(name, pts, t0, t1, m); self.chamfer(lv, ch, 50)
        parts = [lv]
        if pivot:
            parts.append(self.cyl("pv", self.wp(pivot[0], pivot[1], t1 + 0.004), 'Y', self.u(pin_r), 0.012, 16))
        return self.join(name, parts, m)

    def trigger_guard(self, name, outer_cmds, inner_cmds, half_t, m, ch=0.01):
        g = self.prism(name, self.outline(outer_cmds, 10), -half_t, half_t, m)
        self.cut(g, [self.prism("gh", self.outline(inner_cmds, 10), -0.4, 0.4)])
        return self.chamfer(g, ch, 50)

    def trigger(self, name, path_cmds, w0, w1, half_t, m, pin=None):
        t = self.strip(name, self.outline(path_cmds, 10), w0, w1, half_t, m)
        parts = [t]
        if pin: parts.append(self.cyl("tp", self.wp(*pin), 'Y', self.u(3.5), 2 * half_t + 0.12, 16))
        return self.join(name, parts, m)

    def grip_panel(self, name, cmds, t_base, t_top, m, checker=(15, 32, 3.2, 0.008), screws=(), screw_r=5.5, ch=0.01):
        """Raised grip panel on the +Y side: chamfered, cross-cut checkering, screws. Mirror for the left side.
        checker = (spacing, angle_deg, groove_width, depth) or None."""
        pts = self.outline(cmds, 12); p = self.prism(name, pts, t_base, t_top, m)
        if checker:
            sp, ang, gw, dep = checker
            xs = [q[0] for q in pts]; ys = [q[1] for q in pts]
            cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
            span = max(max(xs) - min(xs), max(ys) - min(ys)) * 1.5
            n = int(span / sp / 2) + 1; cs = []
            for sgn in (1, -1):
                for i in range(-n, n + 1):
                    cs.append(self.capsule("ck", cx + i * sp, cy, span * 1.4, gw, ang * sgn, t_top - dep, t_top + 0.1))
            self.cut(p, cs)
        self.chamfer(p, ch, 45)
        sc = [self.cyl("scr", self.wp(x, y, t_top + 0.004), 'Y', self.u(screw_r), 0.014, 20) for x, y in screws]
        for s in sc: self.chamfer(s, 0.003, 50)
        return self.join(name, [p] + sc, m)

    def pocket(self, target, cmds, half_t, depth, grow=3):
        """Recess in both side faces shaped like a panel outline, `grow` units bigger (the frame pocket a panel sits in)."""
        pts = self.offset_poly(self.outline(cmds, 12), -grow)
        return self.cut(target, [self.prism("pk", pts, half_t - depth, half_t + 0.3), self.prism("pk", pts, -half_t - 0.3, -half_t + depth)])

    def strap_grooves(self, target, curve_cmds, ys_t, groove_w, depth_units, y_range=None, outward=+1, along=False, n=8, gw_units=3.0):
        """Grooves on a strap (the extruded edge faces) following a side-view curve.
        along=True : grooves run ALONG the curve (backstrap style), one per thickness offset in ys_t (studs).
        along=False: n short grooves ACROSS the strap (front-strap finger grooves), each gw_units wide."""
        pts = self.outline(curve_cmds, 30)
        if y_range: pts = [q for q in pts if y_range[0] <= q[1] <= y_range[1]]
        cs = []
        def nrm(i):
            a = pts[max(i - 1, 0)]; b = pts[min(i + 1, len(pts) - 1)]
            dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy) or 1; return (-dy / L * outward, dx / L * outward), (dx / L, dy / L)
        if along:
            outer = []; inner = []
            for i, q in enumerate(pts):
                (nx, ny), _ = nrm(i)
                outer.append((q[0] + nx * 12, q[1] + ny * 12)); inner.append((q[0] - nx * depth_units, q[1] - ny * depth_units))
            for yc in ys_t:
                cs.append(self.prism("sg", outer + inner[::-1], yc - groove_w / 2, yc + groove_w / 2))
        else:
            for k in range(n):
                i = int((k + 0.5) / n * (len(pts) - 1)); q = pts[i]; (nx, ny), (tx, ty) = nrm(i); h = gw_units / 2
                quad = [(q[0] + tx * h - nx * depth_units, q[1] + ty * h - ny * depth_units),
                        (q[0] - tx * h - nx * depth_units, q[1] - ty * h - ny * depth_units),
                        (q[0] - tx * h + nx * 12, q[1] - ty * h + ny * 12), (q[0] + tx * h + nx * 12, q[1] + ty * h + ny * 12)]
                cs.append(self.prism("fg", quad, -1, 1))
        return self.cut(target, cs)

    def rail(self, name, x0, x1, y_top, height, half_w, m, slot_every=14, slot_w=6, slot_depth=6):
        """Accessory rail under the barrel/dust cover with transverse slots."""
        r = self.box(name, x0, y_top, x1, y_top + height, -half_w, half_w, m)
        cs = [self.box("rs", x, y_top + height - slot_depth, x + slot_w, y_top + height + 4, -half_w - 0.1, half_w + 0.1)
              for x in range(int(x0 + slot_every / 2), int(x1 - slot_w), slot_every)]
        self.cut(r, cs); return self.chamfer(r, 0.006)

    def lanyard_loop(self, name, cx, cy, r_units, tube_units, m):
        bpy.ops.mesh.primitive_torus_add(major_radius=self.u(r_units), minor_radius=self.u(tube_units),
                                         major_segments=24, minor_segments=8, location=self.wp(cx, cy))
        t = bpy.context.active_object; t.name = name; t.rotation_euler = (math.radians(90), 0, 0)
        bpy.ops.object.transform_apply(rotation=True); t.data.materials.append(m); return t

    def pins(self, name, pts, r_units, half_t, m, proud=0.012):
        ps = [self.cyl("pin", self.wp(x, y), 'Y', self.u(r_units), 2 * (half_t + proud), 16) for x, y in pts]
        for p in ps: self.chamfer(p, 0.003, 50)
        return self.join(name, ps, m)

    # ------------------------------------------------------------ finishing
    def flat_and_report(self, col=None):
        rep = []
        for ob in list((col or self.col).objects):
            if ob.type != 'MESH': continue
            if not self.soft:
                ob.data.polygons.foreach_set("use_smooth", [False] * len(ob.data.polygons))
            tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
            rep.append((ob.name, tris, tuple(round(d, 3) for d in ob.dimensions)))
            print(f"{ob.name:14s} {tris:6d} tris  {rep[-1][2]}" + ("   !! OVER 20k - split it" if tris > 20000 else ""))
        return rep

    def studio_lights_and_camera(self):
        sc = bpy.context.scene
        sc.render.engine = 'CYCLES'; sc.cycles.samples = 64; sc.cycles.use_denoising = True
        w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
        w.node_tree.nodes["Background"].inputs[0].default_value = (0.42, 0.42, 0.44, 1)
        def target(p):
            e = bpy.data.objects.new("T", None); e.location = p; self.col.objects.link(e); return e
        def aim(ob, p):
            c = ob.constraints.new('TRACK_TO'); c.target = target(p); c.track_axis = 'TRACK_NEGATIVE_Z'; c.up_axis = 'UP_Y'
        for nm, loc, pw in (("Key", (-2, -3, 4), 450), ("Rim", (3, 3, 2), 300), ("Fill", (2, -3, -1), 90)):
            ld = bpy.data.lights.new(nm, 'AREA'); ld.energy = pw; ld.size = 2
            lo = bpy.data.objects.new(nm, ld); lo.location = loc; self.col.objects.link(lo); aim(lo, (0, 0, 0))
        cam = bpy.data.cameras.new("Cam"); co = bpy.data.objects.new("Cam", cam); self.col.objects.link(co); sc.camera = co
        def shot(path, loc, at, lens=50, res=(1400, 1000)):
            co.constraints.clear(); co.location = loc; aim(co, at); cam.lens = lens
            sc.render.resolution_x, sc.render.resolution_y = res
            sc.render.filepath = path; bpy.ops.render.render(write_still=True)
        return shot
