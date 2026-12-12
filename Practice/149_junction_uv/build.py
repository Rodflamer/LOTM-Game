# Practice 149: UV-unwrap the 146 branch junction two ways and compare islands, stretch (density range) and fill.
# (a) Smart UV Project (automatic), (b) hand seams: trunk back line + cap rims, the hole rim (branch + bridge = own island),
# branch underside line, branch tip-cap rim. Both packed by model_check (PACK).
import bpy, bmesh, os, math
from mathutils import Vector
os.environ.setdefault('P145F', '0.3')
HERE = os.path.dirname(__file__)
ns = {"__file__": os.path.join(HERE, "..", "146_port_on_surface", "build.py")}
exec(open(ns["__file__"]).read(), ns)
src = bpy.data.objects["Tree_port"]
PACK = True; UV_MARGIN = 0.01
BUDGET = {}
def copy(name):
    o = src.copy(); o.data = src.data.copy(); o.name = name; o.data.name = name
    bpy.context.scene.collection.objects.link(o); BUDGET[name] = 200; return o
a = copy("UV_smart"); b = copy("UV_seams")
bpy.data.objects.remove(src)
def edit(o):
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
edit(a); bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.01); bpy.ops.object.mode_set(mode="OBJECT")
# hand seams
bm = bmesh.new(); bm.from_mesh(b.data)
R = 0.2
def trunk(v): return abs(Vector((v.co.x, v.co.y)).length - R) < 1e-4
axis = Vector((math.cos(math.radians(45)), 0, math.sin(math.radians(45)))); up = axis.cross(Vector((0, 1, 0)))
bridge = {f for f in bm.faces if any(trunk(v) for v in f.verts) and any(not trunk(v) for v in f.verts)}
seams = 0
for e in bm.edges:
    v1, v2 = e.verts; s = False
    if trunk(v1) and trunk(v2):
        if v1.co.x < -0.19 and v2.co.x < -0.19 and abs(v1.co.y) < 1e-3 and abs(v2.co.y) < 1e-3: s = True      # back line
        if abs(v1.co.z - v2.co.z) < 1e-6 and v1.co.z in (0.0, 2.0) and not any(len(f.verts) and all(abs(v.co.z - v1.co.z) < 1e-6 for v in f.verts) for f in []): pass
        lf = e.link_faces
        caps = [f for f in lf if all(abs(v.co.z - v1.co.z) < 1e-6 for v in f.verts)]
        if 0 < len(caps) < len(lf): s = True                                                                   # cap rim
        if any(f in bridge for f in lf) and any(f not in bridge for f in lf): s = True                          # hole rim
    else:
        d = (v2.co - v1.co).normalized()
        mid = (v1.co + v2.co) / 2
        if abs(d.dot(axis)) > 0.5 or any(f in bridge for f in e.link_faces) and not (trunk(v1) and trunk(v2)):
            # longitudinal branch/bridge edge: seam on the underside (most negative 'up' at this axial position)
            pass
    if s: e.seam = True; seams += 1
# underside line: for each branch/bridge longitudinal edge pick, per segment, the lowest one
long_edges = [e for e in bm.edges if not (trunk(e.verts[0]) and trunk(e.verts[1])) and abs((e.verts[1].co - e.verts[0].co).normalized().dot(axis)) > 0.3]
groups = {}
for e in long_edges:
    key = round(((e.verts[0].co + e.verts[1].co) / 2).dot(axis), 2)
    lo = ((e.verts[0].co + e.verts[1].co) / 2).dot(up)
    if key not in groups or lo < groups[key][0]: groups[key] = (lo, e)
for lo, e in groups.values(): e.seam = True; seams += 1
# branch tip cap rim: edges of the last ring = edges between a face lying ~perpendicular to the axis and a side face
for e in bm.edges:
    lf = e.link_faces
    if len(lf) == 2 and not (trunk(e.verts[0]) and trunk(e.verts[1])):
        n = [abs(f.normal.dot(axis)) for f in lf]
        if (n[0] > 0.9) != (n[1] > 0.9): e.seam = True; seams += 1
bm.to_mesh(b.data); bm.free()
print("SEAMS", seams, "underside groups", len(groups))
edit(b); bpy.ops.uv.unwrap(method="ANGLE_BASED", margin=0.01); bpy.ops.object.mode_set(mode="OBJECT")
for o in (a, b):
    me = o.data; uv = me.uv_layers.active.data
    # islands: faces joined by edges whose UVs are shared (same loop uv on both sides)
    bm2 = bmesh.new(); bm2.from_mesh(me); lay = bm2.loops.layers.uv.active; bm2.faces.ensure_lookup_table()
    seen = set(); isl = 0
    for f in bm2.faces:
        if f.index in seen: continue
        isl += 1; st = [f]; seen.add(f.index)
        while st:
            g = st.pop()
            for l in g.loops:
                for l2 in l.edge.link_loops:
                    h = l2.face
                    if h.index in seen or h is g: continue
                    # shared if both end uvs match
                    a1, a2 = l[lay].uv, l.link_loop_next[lay].uv
                    b1, b2 = l2[lay].uv, l2.link_loop_next[lay].uv
                    if ((a1 - b2).length < 1e-5 and (a2 - b1).length < 1e-5) or ((a1 - b1).length < 1e-5 and (a2 - b2).length < 1e-5):
                        seen.add(h.index); st.append(h)
    print("ISLANDS", o.name, isl)
    o.location.x += 0 if o is a else 1.5
