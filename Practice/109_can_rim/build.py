# Practice 109: 108a's open question. A ROUNDED-RIM can: bevel + sharp edges, and does an ngon cap rescue weighted
# normals? Reuses 108's measure (side = radial ideal, cap = flat ideal, bevel band skipped).
import bpy, bmesh, math, os
from mathutils import Vector
src = open(os.path.join(os.path.dirname(__file__), "..", "108_cylinder_shading", "build.py")).read()
exec(src.split("cases = [")[0])          # N, R, H, B, make(), measure()
BUDGET = {"Can_b1_sharpcap": 192}

def build(name, bevel=1, poke=True, sharp_cap=False, sharp_side=False, weighted=False, smooth=True):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=N, radius1=R, radius2=R, depth=H)
    rims = [e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-6 and abs(abs(e.verts[0].co.z) - H / 2) < 1e-6]
    if bevel:
        bmesh.ops.bevel(bm, geom=rims, offset=B, segments=bevel, affect="EDGES", profile=0.5)
    if poke:
        bmesh.ops.poke(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    for p in me.polygons:
        p.use_smooth = smooth
    for e in me.edges:
        a, b = me.vertices[e.vertices[0]].co, me.vertices[e.vertices[1]].co
        if abs(a.z - b.z) > 1e-6:
            continue
        on_cap_rim = abs(abs(a.z) - H / 2) < 1e-6 and min(a.xy.length, b.xy.length) > R - B - 1e-3
        on_side_rim = abs(abs(a.z) - (H / 2 - B)) < 1e-4 and min(a.xy.length, b.xy.length) > R - 1e-4
        if (sharp_cap and on_cap_rim) or (sharp_side and on_side_rim):
            e.use_edge_sharp = True
    if weighted:
        bpy.context.view_layer.objects.active = o; o.select_set(True)
        w = o.modifiers.new("W", "WEIGHTED_NORMAL"); w.mode = "FACE_AREA"; w.weight = 50; w.keep_sharp = True
        bpy.ops.object.modifier_apply(modifier="W"); o.select_set(False)
    return o

cases = [("b1_smooth_ref", dict()),
         ("b1_sharpcap", dict(sharp_cap=True)),
         ("b1_sharp_both", dict(sharp_cap=True, sharp_side=True)),
         ("b2_sharpcap", dict(bevel=2, sharp_cap=True)),
         ("b3_sharpcap", dict(bevel=3, sharp_cap=True)),
         ("b1_ngoncap_weighted", dict(poke=False, weighted=True)),
         ("b2_ngoncap_weighted", dict(bevel=2, poke=False, weighted=True)),
         ("b1_poked_weighted_ref", dict(weighted=True))]
for name, kw in cases:
    o = build("Can_" + name, **kw)
    t, g, r = measure(o)
    s, c = r["side"], r["cap"]
    # the bevel band itself: how much does its shading turn across? (max angle between neighbouring band corner normals)
    print("RIM %-22s tris %3d | gpu verts %3d | side off>2 %5.1f%% worst %5.1f | cap off>2 %5.1f%% worst %5.1f" %
          (name, t, g, 100 * s[1] / max(s[0], 1e-9), s[2], 100 * c[1] / max(c[0], 1e-9), c[2]))
    if name != "b1_sharpcap":
        bpy.data.objects.remove(o)
    else:
        o.name = "Can_b1_sharpcap"; o.data.name = "Can_b1_sharpcap"
