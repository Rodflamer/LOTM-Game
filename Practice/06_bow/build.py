# Practice 06: recurve bow, 1.2 m tip to tip. Limbs swept along a curve in the YZ plane (string side = +Y),
# bending back toward the archer and flicking forward at the tips (the recurve). Flat tapering 4-sided section.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Limbs": 320, "String": 40, "Grip": 70}

def mat(name, rgb, rough=0.6):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    return m

WOOD, STRING, WRAP = mat("Wood", (0.45, 0.26, 0.12)), mat("String", (0.85, 0.82, 0.72), 0.9), mat("Wrap", (0.1, 0.06, 0.04), 0.85)

def curve(s):
    """centre line at parameter s in [-1, 1]: z along the bow, y toward the archer"""
    a = abs(s)
    y = 0.11 * a * a                                  # limbs bend back toward the string side
    r = max(0.0, a - 0.74) / 0.26                     # last 26% of each limb recurves forward
    y -= 0.075 * r * r
    return Vector((0.0, y, 0.6 * s))

def obj(name, bm, m):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    o.data.materials.append(m)
    bpy.context.scene.collection.objects.link(o)
    return o

# limbs: 25 stations from tip to tip; the section's thickness runs along the curve normal (in YZ), width along X
N = 25
bm = bmesh.new()
rings = []
for i in range(N):
    s = -1 + 2 * i / (N - 1)
    p = curve(s)
    d = (curve(min(1, s + 0.01)) - curve(max(-1, s - 0.01))).normalized()
    nrm = Vector((0, d.z, -d.y))                       # in-plane normal (perpendicular to the tangent)
    a = abs(s)
    w = 0.036 - 0.024 * a                              # width tapers toward the tips
    t = 0.026 - 0.016 * a if a > 0.12 else 0.034      # thicker riser around the grip
    rings.append([bm.verts.new(p + Vector((sx * w / 2, 0, 0)) + nrm * (st * t / 2)) for sx, st in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
for A, B in zip(rings, rings[1:]):
    for k in range(4):
        bm.faces.new((A[k], A[(k + 1) % 4], B[(k + 1) % 4], B[k]))
bm.faces.new(list(reversed(rings[0])))
bm.faces.new(rings[-1])
obj("Limbs", bm, WOOD)

# string: a 4-sided rod between the two tips, nudged to the string side of the tip
t0, t1 = curve(-1) + Vector((0, 0.008, 0.004)), curve(1) + Vector((0, 0.008, -0.004))
bm = bmesh.new()
axis = (t1 - t0).normalized()
side, up = Vector((1, 0, 0)), axis.cross(Vector((1, 0, 0))).normalized()
r = 0.0025
ends = [[bm.verts.new(c + side * r * math.cos(a) + up * r * math.sin(a)) for a in (0, math.pi / 2, math.pi, 3 * math.pi / 2)] for c in (t0, t1)]
for k in range(4):
    bm.faces.new((ends[0][k], ends[0][(k + 1) % 4], ends[1][(k + 1) % 4], ends[1][k]))
bm.faces.new(list(reversed(ends[0])))
bm.faces.new(ends[1])
obj("String", bm, STRING)

# grip wrap: octagonal sleeve over the riser
bm = bmesh.new()
gr = [[bm.verts.new(Vector((0.024 * math.cos(2 * math.pi * k / 8), 0.022 * math.sin(2 * math.pi * k / 8), z))) for k in range(8)] for z in (-0.06, 0.06)]
for k in range(8):
    bm.faces.new((gr[0][k], gr[0][(k + 1) % 8], gr[1][(k + 1) % 8], gr[1][k]))
bm.faces.new(list(reversed(gr[0])))
bm.faces.new(gr[1])
obj("Grip", bm, WRAP)
