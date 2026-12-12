# Practice 111: 110a found Catmull-Clark shrinks a 1 x 1 x 0.3 box to 0.84 x 0.84 x 0.25. Ways to hit the brief size
# and control the shape at level 2 (192 tris, same topology): oversize the cage, or edge CREASE (sharpens the subdivided
# edge, no extra loops). Measured: final size per axis, flat top (share of the top's projected area whose normal is
# within 5 deg of up: how "firm" it reads), and tris.
import bpy, bmesh, math

BUDGET = {"Cushion_crease": 200}

def cushion(scale_xy=1.0, scale_z=1.0, crease=0.0, name="c"):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(scale_xy, scale_xy, 0.3 * scale_z), verts=bm.verts)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    if crease:
        a = me.attributes.new("crease_edge", "FLOAT", "EDGE")
        for i in range(len(me.edges)):
            a.data[i].value = crease
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    m = o.modifiers.new("S", "SUBSURF"); m.levels = 2; m.render_levels = 2
    return o

def measure(o):
    dg = bpy.context.evaluated_depsgraph_get()
    bm = bmesh.new(); bm.from_object(o, dg)
    xs = [v.co.x for v in bm.verts]; zs = [v.co.z for v in bm.verts]
    sx, sz = max(xs) - min(xs), max(zs) - min(zs)
    top = sum(f.calc_area() * f.normal.z for f in bm.faces if f.normal.z > 0)
    flat = sum(f.calc_area() * f.normal.z for f in bm.faces if f.normal.z > math.cos(math.radians(5)))
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    bm.free()
    return sx, sz, flat / top, tris

K = 1 / 0.84
cases = [("plain", {}), ("oversize 1/0.84", dict(scale_xy=K, scale_z=K)),
         ("crease 0.3", dict(crease=0.3)), ("crease 0.6", dict(crease=0.6)), ("crease 0.8", dict(crease=0.8)),
         ("crease 1.0", dict(crease=1.0))]
for nm, kw in cases:
    o = cushion(name=nm, **kw)
    sx, sz, fl, t = measure(o)
    print("CREASE %-16s size %.3f x %.3f (brief 1.000 x 0.300) | flat top %4.0f%% | tris %d" % (nm, sx, sz, 100 * fl, t))
    bpy.data.objects.remove(o)

# solve: oversize so the result matches the brief, for each crease
for cr in (0.0, 0.3, 0.6):
    o = cushion(crease=cr, name="probe"); sx, sz, _, _ = measure(o); bpy.data.objects.remove(o)
    o = cushion(scale_xy=1 / sx, scale_z=0.3 / sz, crease=cr, name="fit"); fx, fz, fl, t = measure(o); bpy.data.objects.remove(o)
    print("CREASE fit crease %.1f: cage %.3f x %.3f -> result %.3f x %.3f | flat top %4.0f%%" % (cr, 1 / sx, 0.3 * 0.3 / sz, fx, fz, 100 * fl))

# audit object: crease 0.3 fitted to the brief, subdivision applied (the game mesh)
o = cushion(name="p");
o2 = cushion(crease=0.3, name="probe2"); sx, sz, _, _ = measure(o2); bpy.data.objects.remove(o2); bpy.data.objects.remove(o)
o = cushion(scale_xy=1 / sx, scale_z=0.3 / sz, crease=0.3, name="Cushion_crease")
bpy.context.view_layer.objects.active = o; o.select_set(True)
bpy.ops.object.modifier_apply(modifier="S")
for p in o.data.polygons:
    p.use_smooth = True
