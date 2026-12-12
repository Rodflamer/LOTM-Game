# Practice 118: MIRROR SEAM. Half a model (a half UV-sphere head shape, 12x8) mirrored on X. The centre-line verts are
# nudged off x=0 by eps (what hand modelling leaves). Mirror modifier with merge threshold T and with/without clipping-
# style snapping. Measured on the applied result: seam verts merged, doubles left, open (boundary) edges, a crease
# where the two halves meet (max normal angle across the seam with smooth shading), and the width error.
import bpy, bmesh, math, random
from mathutils import Vector

BUDGET = {"Head_mirrored": 200}
random.seed(4)

def half(eps, signed):
    bm = bmesh.new(); N, M = 12, 8
    rings = []
    for j in range(1, M):
        lat = -math.pi/2 + math.pi*j/M
        ring = []
        for i in range(N//2 + 1):                      # 0..pi : x>=0 half
            lon = -math.pi/2 + math.pi*i/(N//2)
            x = math.cos(lat)*math.cos(lon); y = math.cos(lat)*math.sin(lon); z = math.sin(lat)
            if i in (0, N//2):
                x = (random.uniform(-eps, eps) if signed else random.uniform(0, eps))
            ring.append(bm.verts.new((x*0.5, y*0.5, z*0.6)))
        rings.append(ring)
    bot = bm.verts.new((0, 0, -0.6)); top = bm.verts.new((0, 0, 0.6))
    for j in range(len(rings)-1):
        for i in range(N//2):
            bm.faces.new((rings[j][i], rings[j][i+1], rings[j+1][i+1], rings[j+1][i]))
    for i in range(N//2):
        bm.faces.new((rings[0][i+1], rings[0][i], bot)); bm.faces.new((rings[-1][i], rings[-1][i+1], top))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm

def run(eps, T, signed, snap):
    bm = half(eps, signed)
    if snap:                                          # what Mirror "Clipping" / a snap-to-centre script does
        for v in bm.verts:
            if abs(v.co.x) < 0.01: v.co.x = 0.0
    me = bpy.data.meshes.new("h"); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    o = bpy.data.objects.new("h", me); bpy.context.scene.collection.objects.link(o)
    m = o.modifiers.new("M", 'MIRROR'); m.use_axis[0] = True; m.use_mirror_merge = True; m.merge_threshold = T
    dg = bpy.context.evaluated_depsgraph_get(); ev = o.evaluated_get(dg)
    bm2 = bmesh.new(); bm2.from_mesh(ev.to_mesh())
    open_e = sum(1 for e in bm2.edges if len(e.link_faces) < 2)
    doubles = 0
    vs = list(bm2.verts)
    for a in range(len(vs)):
        for b in range(a+1, len(vs)):
            if (vs[a].co - vs[b].co).length < 0.01: doubles += 1
    seam = [e for e in bm2.edges if len(e.link_faces) == 2 and all(abs(v.co.x) < 0.02 for v in e.verts)]
    crease = max([math.degrees(e.link_faces[0].normal.angle(e.link_faces[1].normal)) for e in seam] or [0])
    width_err = max(abs(v.co.x) for v in bm2.verts if abs(v.co.x) < 0.02)
    print("MIR eps %.4f %s T %.4f snap %-5s | verts %3d open edges %2d near-doubles %2d seam crease %5.1f deg centre off %.4f" %
          (eps, "+-" if signed else "+ ", T, snap, len(bm2.verts), open_e, doubles, crease, width_err))
    ev.to_mesh_clear(); bm2.free(); bpy.data.objects.remove(o); bpy.data.meshes.remove(me)

for signed in (False, True):
    for eps in (0.0, 0.0004, 0.002, 0.006):
        for T in (0.001, 0.01):
            run(eps, T, signed, False)
run(0.006, 0.001, True, True)

# audit object: the clean recipe (snapped centre, merge 0.001), applied
bm = half(0.006, True)
for v in bm.verts:
    if abs(v.co.x) < 0.01: v.co.x = 0.0
me = bpy.data.meshes.new("Head_mirrored"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
o = bpy.data.objects.new("Head_mirrored", me); bpy.context.scene.collection.objects.link(o)
m = o.modifiers.new("M", 'MIRROR'); m.use_mirror_merge = True; m.merge_threshold = 0.001
bpy.context.view_layer.objects.active = o; o.select_set(True)
bpy.ops.object.modifier_apply(modifier="M")
