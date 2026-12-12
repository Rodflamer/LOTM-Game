# Practice 152: 151's unwrap under a checker texture, plus two numbers density_range can't see:
# (1) ANISOTROPY: per face, the ratio between its edges' UV/3D length scales (1.0 = squares stay square);
# (2) total seam length in metres and the share of it on the hidden side (trunk back / branch underside).
import bpy, bmesh, os, math
from mathutils import Vector
HERE = os.path.dirname(__file__)
os.environ.setdefault("P150M", "ANGLE_BASED")
ns = {"__file__": os.path.join(HERE, "..", "151_flare_cut", "build.py")}
exec(open(ns["__file__"]).read(), ns)
for k in ("PACK", "UV_MARGIN", "BUDGET"): globals()[k] = ns[k]
o = bpy.data.objects["UV_flare"]
mat = bpy.data.materials.new("Checker"); mat.use_nodes = True
nt = mat.node_tree; bsdf = nt.nodes["Principled BSDF"]
ck = nt.nodes.new("ShaderNodeTexChecker"); ck.inputs["Scale"].default_value = 16
ck.inputs["Color1"].default_value = (0.9, 0.9, 0.9, 1); ck.inputs["Color2"].default_value = (0.15, 0.3, 0.8, 1)
uvn = nt.nodes.new("ShaderNodeUVMap")
nt.links.new(uvn.outputs["UV"], ck.inputs["Vector"]); nt.links.new(ck.outputs["Color"], bsdf.inputs["Base Color"])
o.data.materials.clear(); o.data.materials.append(mat)
bm = bmesh.new(); bm.from_mesh(o.data); lay = bm.loops.layers.uv.active
ani = []
for f in bm.faces:
    s = []
    for l in f.loops:
        d3 = (l.link_loop_next.vert.co - l.vert.co).length; du = (l.link_loop_next[lay].uv - l[lay].uv).length
        if d3 > 1e-6: s.append(du / d3)
    ani.append(max(s) / min(s))
ani.sort()
view = Vector((0, -1, 0))  # front camera looks along +Y at the model? use 'hidden' = normal pointing away from main viewer (-Y side)
seam_len = 0; hidden = 0
for e in bm.edges:
    if not e.seam: continue
    L = e.calc_length(); seam_len += L
    n = sum((f.normal for f in e.link_faces), Vector()).normalized()
    if n.x < -0.3 or n.z < -0.3: hidden += L      # back of trunk (-X, away from branch) or underside
print("ANISO median %.2f p90 %.2f max %.2f" % (ani[len(ani)//2], ani[int(len(ani)*0.9)], ani[-1]))
print("SEAM_LEN %.2f m, hidden %.0f%%" % (seam_len, 100 * hidden / seam_len))
bm.free()
