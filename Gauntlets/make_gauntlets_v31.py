# X-Gloves v3.1 (2026-11-21): the SAME v3 design rebuilt with clean topology (lessons: Blender Guru donut tutorial +
# Polycount / Frank Polygon hard-surface threads, Obsidian "Topology for game meshes"):
#   1. Caps: no triangle fans (a 12-48 edge starfish pole on every cylinder/loft cap). Each cap is INSET once close to
#      its rim (a support loop right next to the crease -> a crisp, tight highlight) and the flat middle is one n-gon
#      (n-gons are fine on FLAT faces bounded by a support loop).
#   2. Spheres: quad-spheres (a subdivided cube pushed to a sphere) instead of UV spheres -> no 12-edge poles at the top
#      and bottom, even quads all over (rivets, studs, gems).
#   3. Shading: smooth-by-angle as before, then the mesh is triangulated deliberately (beauty) BEFORE the bake so the
#      baked normal map matches the triangles Roblox gets, and a Weighted Normal modifier (face area, keep sharp) makes
#      big flat plates shade flat instead of with gradient smudges from tiny neighbouring bevel faces.
#   4. Clean-up per object: merge by distance, delete loose, dissolve degenerate, consistent outward normals.
# Same pieces, joints, bounds and names as v3 (template Offset/BaseSize stay valid). Output: XGlovesV31_roblox.glb,
# textures/XG31_*, gauntlet_joints_v31.json, XGlovesV31.blend.
#   blender -b --factory-startup -P make_gauntlets_v31.py            (PREVIEW=1 in globals = build only, no bake)
import bpy, bmesh, math, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else globals().get("HERE")
_v3 = open(os.path.join(HERE, "make_gauntlets_v3.py"), encoding="utf-8").read()
_head, _tail = _v3.split("base_glove, base_core = build_base_v3()", 1)
exec(_head)                                                     # v1 + v2 + v3 helpers, materials and builders

# ------------------------------------------------------------------ topology patches on the shared Part class
CAP_INSET = 0.86          # inner ring at 86% of the rim: the support loop sits close to the cap's edge

def _loft(self, secs, mat, n=24, cap0=True, cap1=True, phase=0.0):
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
    for r0, r1 in zip(rings, rings[1:]):
        for i in range(n):
            j = (i + 1) % n
            face((r0[i], r0[j], r1[j], r1[i]))
    for ring, cap, c, flip in ((rings[0], cap0, secs[0][0], True), (rings[-1], cap1, secs[-1][0], False)):
        if not cap: continue
        inner = [bm.verts.new(c + (vt.co - c) * CAP_INSET) for vt in ring]        # support loop next to the rim
        for i in range(n):
            j = (i + 1) % n
            face((ring[j], ring[i], inner[i], inner[j]) if flip else (ring[i], ring[j], inner[j], inner[i]))
        face(list(reversed(inner)) if flip else list(inner))                         # flat n-gon middle
    return faces
Part.loft = _loft

def _sphere(self, centre, r, mat, squash=(1, 1, 1), axes=None, seg=12, ring=8):
    bm2 = bmesh.new(); bmesh.ops.create_cube(bm2, size=2.0)
    cuts = max(1, seg // 4 - 1)
    bmesh.ops.subdivide_edges(bm2, edges=bm2.edges[:], cuts=cuts, use_grid_fill=True)
    ax = axes or (Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1)))
    for vt in bm2.verts:
        p = vt.co.normalized() * r
        vt.co = centre + ax[0] * p.x * squash[0] + ax[1] * p.y * squash[1] + ax[2] * p.z * squash[2]
    bmesh.ops.recalc_face_normals(bm2, faces=bm2.faces)
    self.merge(bm2, mat)
Part.sphere = _sphere

_finish0 = Part.finish
def _finish(self, smooth_angle=38):
    bm = self.bm
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=1e-6)
    loose = [v for v in bm.verts if not v.link_faces]
    if loose: bmesh.ops.delete(bm, geom=loose, context='VERTS')
    ob = _finish0(self, smooth_angle)
    t = ob.modifiers.new("Triangulate", 'TRIANGULATE'); t.quad_method = 'BEAUTY'; t.ngon_method = 'BEAUTY'; t.keep_custom_normals = True
    w = ob.modifiers.new("WeightedNormal", 'WEIGHTED_NORMAL'); w.mode = 'FACE_AREA'; w.weight = 50; w.keep_sharp = True
    return ob
Part.finish = _finish

# ------------------------------------------------------------------ build + bake + export, renamed to v3.1
_tail = "base_glove, base_core = build_base_v3()" + _tail
for a, b in (("XG3_", "XG31_"), ("XGlovesV3_roblox.glb", "XGlovesV31_roblox.glb"), ("XGlovesV3.blend", "XGlovesV31.blend"),
             ("gauntlet_joints_v3.json", "gauntlet_joints_v31.json"), ("V3 TRIS", "V31 TRIS"), ("exported v3", "exported v3.1")):
    _tail = _tail.replace(a, b)
exec(_tail)
