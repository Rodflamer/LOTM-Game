# Practice 92: SHADING THE TIP OF A CONE (spikes, horns, teeth, claws). A smooth-shaded cone whose side triangles all
# meet at ONE apex vertex gets one averaged normal there, pointing straight up the axis, so every side triangle
# interpolates from the right side normal at its base to "straight up" at the tip: a dark/bright smear along the spike.
# Variants, 12 sides, half-angle 15 deg (a sharp spike):
#   shared apex          one vertex, averaged normal (what a plain smooth cone gives)
#   split apex           one apex vertex PER side face, each with that face's own side-direction normal
#   tiny cap (0.05 h)    truncated just below the tip, small cap ring (no pole)
#   flat shaded          reference: faceted
# Measured over barycentric samples on the side triangles: shading-normal error vs the TRUE cone normal at that
# point (deg), area-weighted mean and share of area > 5 deg; plus GPU vertex count.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Spike": 40}
S, H, HALF = 12, 1.0, math.radians(15)
R = H * math.tan(HALF)

def true_n(p):
    ang = math.atan2(p.y, p.x)
    return Vector((math.cos(ang) * math.cos(HALF), math.sin(ang) * math.cos(HALF), math.sin(HALF)))

def side_n(ang):
    return Vector((math.cos(ang) * math.cos(HALF), math.sin(ang) * math.cos(HALF), math.sin(HALF)))

def tris(kind):
    """list of (positions[3], normals[3])"""
    out = []
    for i in range(S):
        a0, a1 = 2 * math.pi * i / S, 2 * math.pi * (i + 1) / S
        b0 = Vector((R * math.cos(a0), R * math.sin(a0), 0)); b1 = Vector((R * math.cos(a1), R * math.sin(a1), 0))
        n0, n1 = side_n(a0), side_n(a1)
        apex = Vector((0, 0, H))
        if kind == "shared":
            out.append(((b0, b1, apex), (n0, n1, Vector((0, 0, 1)))))
        elif kind == "split":
            out.append(((b0, b1, apex), (n0, n1, side_n((a0 + a1) / 2))))
        elif kind == "flat":
            fn = (b1 - b0).cross(apex - b0).normalized()
            out.append(((b0, b1, apex), (fn, fn, fn)))
        elif kind == "cap":
            k = 0.95
            t0 = Vector((b0.x * (1 - k), b0.y * (1 - k), H * k)); t1 = Vector((b1.x * (1 - k), b1.y * (1 - k), H * k))
            out.append(((b0, b1, t1), (n0, n1, n1)))
            out.append(((b0, t1, t0), (n0, n1, n0)))
    return out

def measure(kind):
    tot = bad = errsum = 0.0
    K = 10
    for P, N in tris(kind):
        area = (P[1] - P[0]).cross(P[2] - P[0]).length / 2
        cnt = b = es = 0
        for i in range(K + 1):
            for j in range(K + 1 - i):
                u, v = i / K, j / K; w = 1 - u - v
                p = P[0] * u + P[1] * v + P[2] * w
                if Vector((p.x, p.y)).length < 1e-6: continue
                n = (N[0] * u + N[1] * v + N[2] * w).normalized()
                e = math.degrees(n.angle(true_n(p)))
                es += e; b += e > 5; cnt += 1
        tot += area; bad += area * b / cnt; errsum += area * es / cnt
    return errsum / tot, 100 * bad / tot

gpu = {"shared": S * 2 + 1, "split": S * 2 + S, "cap": S * 2 + S, "flat": S * 3}
for kind in ("shared", "split", "cap", "flat"):
    m, b = measure(kind)
    print("CONETIP %-6s mean shading error %5.2f deg | side area > 5 deg off %5.1f%% | gpu verts (sides only) %d" % (kind, m, b, gpu[kind]))

# audit object: ONE apex vertex (closed, manifold), with custom split normals giving each side face its own apex normal
bm = bmesh.new()
base = [bm.verts.new((R * math.cos(2 * math.pi * i / S), R * math.sin(2 * math.pi * i / S), 0)) for i in range(S)]
apex = bm.verts.new((0, 0, H))
for i in range(S):
    bm.faces.new((base[i], base[(i + 1) % S], apex))
c = bm.verts.new((0, 0, 0))
for i in range(S):
    bm.faces.new((base[(i + 1) % S], base[i], c))
me = bpy.data.meshes.new("Spike"); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
loopn = []
for p in me.polygons:
    for li in p.loop_indices:
        v = me.vertices[me.loops[li].vertex_index].co
        if p.normal.z < -0.99:
            loopn.append((0, 0, -1))                       # flat base cap
        elif v.z > H - 1e-6:
            ctr = p.center; ang = math.atan2(ctr.y, ctr.x)
            loopn.append(tuple(side_n(ang)))               # split apex normal per face
        else:
            loopn.append(tuple(side_n(math.atan2(v.y, v.x))))
me.normals_split_custom_set(loopn)
o = bpy.data.objects.new("Spike", me); bpy.context.scene.collection.objects.link(o)
