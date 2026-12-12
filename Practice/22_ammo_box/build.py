# Practice 22: ammo box. New technique: HARD-SURFACE SHADING on a low-poly budget, measured.
# The same box (body + lid band) in three shadings:
#   A "Sharp":           no bevel, flat faces                     -> razor edges catch no light (reads as CG)
#   B "BevelSmooth":     1-segment bevel, all smooth              -> big faces shade as gradients (the classic artefact)
#   C "BevelWeighted":   1-segment bevel + Weighted Normal mod    -> big faces flat, the chamfer carries the highlight
# Measured on the big faces: the worst angle between a corner normal and its face normal (0 = flat shading),
# and the triangle cost of each.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"AmmoBox": 160}

def mat(name, rgb, metal=0.5, rough=0.4):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    return m
OLIVE = mat("Olive", (0.25, 0.3, 0.15))

def box(name, bevel, smooth, weighted):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(0.5, 0.25, 0.3), verts=bm.verts)
    bmesh.ops.translate(bm, vec=(0, 0, 0.15), verts=bm.verts)
    if bevel:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.012, segments=1, affect="EDGES", profile=0.5)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(OLIVE)
    bpy.context.scene.collection.objects.link(o)
    for p in me.polygons:
        p.use_smooth = smooth
    if weighted:
        w = o.modifiers.new("W", "WEIGHTED_NORMAL")
        w.mode = "FACE_AREA"
        w.keep_sharp = True
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier="W")
    return o

def big_face_error(o):
    me = o.data
    cn = me.corner_normals
    areas = sorted(p.area for p in me.polygons)
    cut = areas[-6] * 0.5          # "big faces" = the six box sides (and anything at least half their size)
    worst = 0.0
    for p in me.polygons:
        if p.area >= cut:
            for li in p.loop_indices:
                worst = max(worst, math.degrees(Vector(cn[li].vector).angle(p.normal)))
    return worst

res = []
for name, bev, sm, wn in (("Sharp", False, False, False), ("BevelSmooth", True, True, False), ("AmmoBox", True, True, True)):
    o = box(name, bev, sm, wn)
    tris = sum(len(p.vertices) - 2 for p in o.data.polygons)
    res.append((name, tris, big_face_error(o)))
    if name != "AmmoBox":
        bpy.data.objects.remove(o)
for name, tris, err in res:
    print("SHADE %-12s %3d tris | worst corner-normal vs face-normal on the big faces: %.1f deg" % (name, tris, err))
