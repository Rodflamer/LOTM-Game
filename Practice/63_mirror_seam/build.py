# Practice 63: THE MIRROR SEAM. Model half, mirror the rest: the centre-line vertices must sit EXACTLY on x = 0.
# After sculpt nudges, proportional edits or a scale, they drift a little (here: random -2..+2 mm on a 0.5 m head-sized
# ball, about what a grab-brush stroke does). Mirror modifier settings compared after apply:
#   open edges      = centre edges left unwelded (a crack you can see light through, and an open shell for the audit)
#   max gap         = widest crack between the two halves (mm)
#   overlap verts   = centre verts that crossed to the wrong side (the halves interpenetrate: z-fighting strip)
#   seam shading    = worst smooth-normal break across the centre line (deg): a visible line down the face
import bpy, bmesh, math, random
from mathutils import Vector

BUDGET = {"HeadMirrored": 440}   # 6x6 per cube face = 432 tris
JIT = 0.002

def half_ball(jitter, seed=3):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=5, use_grid_fill=True)
    for v in bm.verts:
        v.co = v.co.normalized() * 0.25
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.x < -1e-6], context="VERTS")
    rnd = random.Random(seed)
    for v in bm.verts:
        if abs(v.co.x) < 1e-6:
            v.co.x = rnd.uniform(-jitter, jitter)
    return bm

def run(name, jitter, merge=True, thr=0.001, clip=False, snap=False):
    bm = half_ball(jitter)
    if snap:   # the fix: select centre verts (|x| < 5 mm) and set x = 0 before mirroring
        for v in bm.verts:
            if abs(v.co.x) < 0.005:
                v.co.x = 0.0
    if clip:   # clipping keeps centre verts from crossing; emulate its effect on drifted verts (x < 0 -> 0)
        for v in bm.verts:
            if v.co.x < 0:
                v.co.x = 0.0
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons:
        p.use_smooth = True
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    md = o.modifiers.new("M", "MIRROR"); md.use_mirror_merge = merge; md.merge_threshold = thr
    dg = bpy.context.evaluated_depsgraph_get()
    ev = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    o.modifiers.clear(); o.data = ev
    bm = bmesh.new(); bm.from_mesh(o.data)
    bm.normal_update()
    openE = [e for e in bm.edges if e.is_boundary]
    gap = 0.0
    bverts = {v for e in openE for v in e.verts}
    for v in bverts:
        gap = max(gap, 2 * abs(v.co.x))
    overlap = sum(1 for v in bverts if v.co.x < -1e-7)   # original-side centre verts that crossed below x = 0
    # seam shading: smooth vertex normal near the centre should have ~0 x component (symmetry)
    worst = 0.0
    for v in bm.verts:
        if abs(v.co.x) < 0.004:
            n = v.normal
            worst = max(worst, math.degrees(math.asin(min(1.0, abs(n.x)))))
    print("MIRROR %-24s tris %3d | open edges %3d | max gap %4.1f mm | crossed verts %2d | seam normal tilt %4.1f deg"
          % (name, sum(len(f.verts) - 2 for f in bm.faces), len(openE), gap * 1000, overlap, worst))
    bm.free()
    return o

cases = [("exact, merge 1mm", dict(jitter=0.0)),
         ("drift, no merge", dict(jitter=JIT, merge=False)),
         ("drift, merge 1mm", dict(jitter=JIT)),
         ("drift, merge 5mm", dict(jitter=JIT, thr=0.005)),
         ("drift, clip + merge 1mm", dict(jitter=JIT, clip=True)),
         ("drift, snap x=0 + merge", dict(jitter=JIT, snap=True))]
for nm, kw in cases:
    o = run(nm.replace(" ", "_").replace(",", "").replace("=", "").replace("+", "and"), **kw)
    if nm.startswith("drift, snap"):
        o.name = "HeadMirrored"; o.data.name = "HeadMirrored"
    else:
        bpy.data.objects.remove(o)
