# Practice 151: 150 + a seam on the branch base ring (bridge faces | branch faces), so the flare is its own island.
# Practice 150: fix 149's hand unwrap. The underside seam is now ONE connected path (Dijkstra over branch/bridge
# edges from the lowest hole-rim vertex to the lowest tip-cap vertex, cost = length x (1 + 8 x height above the
# lowest point)), instead of one 'lowest edge' per axial slice. Report islands with face counts.
import bpy, bmesh, os, math, heapq
from mathutils import Vector
os.environ.setdefault('P145F', '0.3')
HERE = os.path.dirname(__file__)
ns = {"__file__": os.path.join(HERE, "..", "146_port_on_surface", "build.py")}
exec(open(ns["__file__"]).read(), ns)
src = bpy.data.objects["Tree_port"]; src.name = "UV_flare"; src.data.name = "UV_flare"
PACK = True; UV_MARGIN = 0.01; BUDGET = {"UV_flare": 200}
o = src
bm = bmesh.new(); bm.from_mesh(o.data)
R = 0.2
def trunk(v): return abs(Vector((v.co.x, v.co.y)).length - R) < 1e-4
axis = Vector((math.cos(math.radians(45)), 0, math.sin(math.radians(45)))); up = axis.cross(Vector((0, 1, 0)))
if up.z < 0: up = -up
bridge = {f for f in bm.faces if any(trunk(v) for v in f.verts) and any(not trunk(v) for v in f.verts)}
tipcap = {f for f in bm.faces if not any(trunk(v) for v in f.verts) and abs(f.normal.dot(axis)) > 0.9}
n_s = 0
def seam(e):
    global n_s
    if not e.seam: e.seam = True; n_s += 1
for e in bm.edges:
    v1, v2 = e.verts; lf = e.link_faces
    if trunk(v1) and trunk(v2):
        if v1.co.x < -0.19 and v2.co.x < -0.19 and abs(v1.co.y) < 1e-3 and abs(v2.co.y) < 1e-3: seam(e)
        caps = [f for f in lf if all(abs(v.co.z - v1.co.z) < 1e-6 for v in f.verts)]
        if 0 < len(caps) < len(lf): seam(e)
        if any(f in bridge for f in lf) and any(f not in bridge for f in lf): seam(e)
    elif len(lf) == 2 and ((lf[0] in tipcap) != (lf[1] in tipcap)): seam(e)
if os.environ.get("P151CUT", "1") == "1":
    for e in bm.edges:
        lf = e.link_faces
        if len(lf) == 2 and ((lf[0] in bridge) != (lf[1] in bridge)) and not (trunk(e.verts[0]) and trunk(e.verts[1])): seam(e)
rim = {v for f in bridge for v in f.verts if trunk(v)}
tip = {v for f in tipcap for v in f.verts}
base = min(v.co.dot(up) for v in bm.verts)
start = min(rim, key=lambda v: v.co.dot(up)); goal = min(tip, key=lambda v: v.co.dot(up))
dist = {start: 0}; prev = {}; pq = [(0, start.index, start)]
while pq:
    d, _, v = heapq.heappop(pq)
    if v is goal: break
    if d > dist[v]: continue
    for e in v.link_edges:
        w = e.other_vert(v)
        if trunk(w) and w is not start and not (trunk(v) and False): 
            if trunk(w): continue
        if any(f in tipcap for f in e.link_faces) and all(f in tipcap for f in e.link_faces): continue
        h = ((v.co + w.co) / 2).dot(up) - base
        nd = d + e.calc_length() * (1 + 8 * h)
        if nd < dist.get(w, 1e9): dist[w] = nd; prev[w] = (v, e); heapq.heappush(pq, (nd, w.index, w))
path = 0; v = goal
while v in prev:
    v, e = prev[v]; seam(e); path += 1
bm.to_mesh(o.data); bm.free()
print("SEAMS", n_s, "path_edges", path)
bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.unwrap(method=os.environ.get("P150M","ANGLE_BASED"), margin=0.01); bpy.ops.object.mode_set(mode="OBJECT")
bm2 = bmesh.new(); bm2.from_mesh(o.data); lay = bm2.loops.layers.uv.active
seen = set(); sizes = []
for f in bm2.faces:
    if f.index in seen: continue
    st = [f]; seen.add(f.index); n = 0
    while st:
        g = st.pop(); n += 1
        for l in g.loops:
            for l2 in l.edge.link_loops:
                h = l2.face
                if h.index in seen or h is g: continue
                a1, a2 = l[lay].uv, l.link_loop_next[lay].uv; b1, b2 = l2[lay].uv, l2.link_loop_next[lay].uv
                if ((a1 - b2).length < 1e-5 and (a2 - b1).length < 1e-5) or ((a1 - b1).length < 1e-5 and (a2 - b2).length < 1e-5):
                    seen.add(h.index); st.append(h)
    sizes.append(n)
print("ISLANDS", sorted(sizes, reverse=True))
# flipped UV faces (negative signed area) = folded flaps
flip = 0
for f in bm2.faces:
    p = [l[lay].uv for l in f.loops]; a = sum(p[i].x * p[(i+1) % len(p)].y - p[(i+1) % len(p)].x * p[i].y for i in range(len(p)))
    if a < 0: flip += 1
print("FLIPPED_UV_FACES", flip, "of", len(bm2.faces))
# density per island (3D area / UV area, normalised to the whole mesh mean)
isl_of = {}; k = 0; seen2 = set()
for f in bm2.faces:
    if f.index in seen2: continue
    st = [f]; seen2.add(f.index)
    while st:
        g = st.pop(); isl_of[g.index] = k
        for l in g.loops:
            for l2 in l.edge.link_loops:
                h = l2.face
                if h.index in seen2 or h is g: continue
                a1, a2 = l[lay].uv, l.link_loop_next[lay].uv; b1, b2 = l2[lay].uv, l2.link_loop_next[lay].uv
                if ((a1 - b2).length < 1e-5 and (a2 - b1).length < 1e-5) or ((a1 - b1).length < 1e-5 and (a2 - b2).length < 1e-5):
                    seen2.add(h.index); st.append(h)
    k += 1
def uva(f):
    p = [l[lay].uv for l in f.loops]; return abs(sum(p[i].x * p[(i+1) % len(p)].y - p[(i+1) % len(p)].x * p[i].y for i in range(len(p)))) / 2
tot = sum(f.calc_area() for f in bm2.faces) / sum(uva(f) for f in bm2.faces)
for i in range(k):
    fs = [f for f in bm2.faces if isl_of[f.index] == i]
    r = [f.calc_area() / uva(f) / tot for f in fs if uva(f) > 1e-12]
    print("ISL", i, len(fs), "island_scale %.2f" % (sum(f.calc_area() for f in fs) / sum(uva(f) for f in fs) / tot), "inner %.2f-%.2f" % (min(r), max(r)))
