# Practice 66: SMALL DETAILS - boolean them in, FLOAT them, or leave them to the texture? A 1 x 0.6 x 0.05 m armour
# panel with 8 rivets (2 cm wide, 6 sides, 6 mm tall).
#   boolean union  : rivets merged into the panel (Exact solver), the panel's top face is cut around every rivet
#   floaters       : rivets are separate closed little prisms resting on the panel, panel stays a plain box
#   texture only   : plain box, rivets painted/normal-mapped
# Measured: tris, ngons/slivers created, worst triangle angle; and the distance where a rivet drops below 2 px
# (40a: px = size_studs * 780 / distance_studs, 70 deg FOV at 1080p; 1 stud = 0.28 m).
import bpy, bmesh, math

BUDGET = {"Panel": 12, "Rivets": 176}
PW, PD, PT = 1.0, 0.6, 0.05
RD, RH, SIDES = 0.01, 0.006, 6
POS = [(x, y) for x in (-0.42, -0.14, 0.14, 0.42) for y in (-0.24, 0.24)]

def box(name):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(PW, PD, PT), verts=bm.verts)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    return o

def rivets(name, sink=0.0):
    bm = bmesh.new()
    for x, y in POS:
        r = bmesh.ops.create_cone(bm, cap_ends=True, segments=SIDES, radius1=RD, radius2=RD * 0.7, depth=RH + sink)
        bmesh.ops.translate(bm, vec=(x, y, PT / 2 + (RH - sink) / 2), verts=r["verts"])
    top = [f for f in bm.faces if len(f.verts) > 4 and f.calc_center_median().z > PT / 2 + RH / 2]
    bmesh.ops.poke(bm, faces=top)                       # domed-looking top: centre vertex
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], ngon_method="BEAUTY")   # hidden bottom: 4 tris, not 6
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    return o

def stats(me):
    bm = bmesh.new(); bm.from_mesh(me)
    ng = sum(1 for f in bm.faces if len(f.verts) > 4)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    angs = []
    for f in bm.faces:
        c = [v.co for v in f.verts]
        for k in range(3):
            d1, d2 = c[k - 1] - c[k], c[(k + 1) % 3] - c[k]
            angs.append(math.degrees(d1.angle(d2)) if d1.length > 1e-9 and d2.length > 1e-9 else 0)
    t = len(bm.faces); bm.free()
    return t, ng, min(angs), sum(1 for a in angs if a < 4)

# 1. boolean union
pb = box("BoolPanel"); rv = rivets("BoolRivets", sink=0.002)
md = pb.modifiers.new("B", "BOOLEAN"); md.operation = "UNION"; md.object = rv; md.solver = "EXACT"
dg = bpy.context.evaluated_depsgraph_get()
ev = bpy.data.meshes.new_from_object(pb.evaluated_get(dg))
t, ng, mn, sl = stats(ev)
print("DETAIL boolean union : tris %4d | ngons before triangulation %d | worst angle %5.2f deg | slivers <4deg %d" % (t, ng, mn, sl))
bpy.data.objects.remove(pb); bpy.data.objects.remove(rv); bpy.data.meshes.remove(ev)

# 2. floaters (kept as the audit objects)
p = box("Panel"); r = rivets("Rivets")
t1, _, m1, s1 = stats(p.data); t2, _, m2, s2 = stats(r.data)
hidden = len(POS) * (SIDES - 2)
print("DETAIL floaters      : tris %4d (panel %d + rivets %d, of which %d hidden bottom tris) | worst angle %5.2f deg | slivers %d"
      % (t1 + t2, t1, t2, hidden, min(m1, m2), s1 + s2))
print("DETAIL texture only  : tris %4d" % t1)
size_st = 2 * RD / 0.28
for px in (4, 2, 1):
    print("DETAIL rivet %.3f studs wide is %d px at %5.1f studs" % (size_st, px, size_st * 780 / px))
