# Practice 50: THE 4-INFLUENCE LIMIT. Roblox skinned meshes keep at most 4 bone influences per vertex. A tail (tube,
# 40 rings x 10 sides, 2 m) is driven by an 8-bone chain with smooth distance-falloff weights (as auto/heat weights
# give: many bones per vertex). The same pose (each bone bent 14 deg = 98 deg total curl) is skinned with linear blend
# using: all weights / top 4 renormalised (what Roblox will keep) / top 2 / top 4 after SMOOTHING the weights into a
# narrower falloff first. Measured: max and mean vertex error vs the all-weights result, volume-ish (mean radius) loss,
# and how many verts had > 4 influences to begin with.
import bpy, bmesh, math
from mathutils import Vector, Matrix

BUDGET = {"Tail": 900}
RINGS, SIDES, LENGTH, R0 = 40, 10, 2.0, 0.12
NB = 8
BL = LENGTH / NB

verts = []
for i in range(RINGS + 1):
    z = LENGTH * i / RINGS; r = R0 * (1 - 0.6 * z / LENGTH)
    for j in range(SIDES):
        a = 2 * math.pi * j / SIDES
        verts.append(Vector((r * math.cos(a), r * math.sin(a), z)))

def weights(sigma):
    W = []
    for v in verts:
        w = [math.exp(-((v.z - (b + 0.5) * BL) / (sigma * BL)) ** 2) for b in range(NB)]
        s = sum(w); W.append([x / s for x in w])
    return W

def prune(W, k, cutoff=1e-3):
    out = []
    for w in W:
        idx = sorted(range(NB), key=lambda b: -w[b])[:k]
        nw = [w[b] if b in idx else 0.0 for b in range(NB)]
        s = sum(nw); out.append([x / s for x in nw])
    return out

def pose(angle_deg):
    # chain along +Z, each joint at b*BL bends about X by angle
    mats = []; acc = Matrix.Identity(4)
    for b in range(NB):
        j = Vector((0, 0, b * BL))
        acc = acc @ Matrix.Translation(j) @ Matrix.Rotation(math.radians(angle_deg), 4, "X") @ Matrix.Translation(-j)
        mats.append(acc.copy())
    return mats

def skin(W, mats):
    out = []
    for v, w in zip(verts, W):
        p = Vector()
        for b in range(NB):
            if w[b] > 0: p += (mats[b] @ v) * w[b]
        out.append(p)
    return out

def ring_radius(P):
    rs = []
    for i in range(RINGS + 1):
        ring = P[i * SIDES:(i + 1) * SIDES]
        c = sum(ring, Vector()) / SIDES
        rs.append(sum((p - c).length for p in ring) / SIDES)
    return rs

mats = pose(14)
Wfull = weights(0.9)
over4 = sum(1 for w in Wfull if sum(1 for x in w if x > 1e-3) > 4)
ref = skin(Wfull, mats); rref = ring_radius(ref)
rest_r = ring_radius(verts)
print("INFL verts %d | verts with >4 influences (w>0.001) in the smooth weights: %d (%.0f%%)" % (len(verts), over4, 100 * over4 / len(verts)))
for label, W in (("top 4 renormalised", prune(Wfull, 4)), ("top 2 renormalised", prune(Wfull, 2)),
                 ("narrower falloff (sigma .45) then top 4", prune(weights(0.45), 4))):
    P = skin(W, mats)
    err = [(a - b).length for a, b in zip(P, ref)]
    rr = ring_radius(P)
    shrink = max(1 - a / b for a, b in zip(rr, rest_r))
    print("INFL %-40s max err %.4f m mean %.4f m | worst ring radius loss vs rest %.1f%% (all-weights: %.1f%%)" % (
        label, max(err), sum(err) / len(err), 100 * shrink, 100 * max(1 - a / b for a, b in zip(rref, rest_r))))
# keep a mesh for the audit
bm = bmesh.new(); bv = [bm.verts.new(v) for v in verts]
for i in range(RINGS):
    for j in range(SIDES):
        bm.faces.new((bv[i * SIDES + j], bv[i * SIDES + (j + 1) % SIDES], bv[(i + 1) * SIDES + (j + 1) % SIDES], bv[(i + 1) * SIDES + j]))
bm.faces.new(bv[:SIDES][::-1]); bm.faces.new(bv[-SIDES:])
bmesh.ops.poke(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
me = bpy.data.meshes.new("Tail"); bm.to_mesh(me); bm.free()
bpy.context.scene.collection.objects.link(bpy.data.objects.new("Tail", me))
