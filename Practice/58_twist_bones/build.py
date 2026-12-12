# Practice 58: FOREARM TWIST and the CANDY-WRAPPER. Linear blend skinning (what Roblox uses: no dual quaternions)
# averages vertex POSITIONS from each bone, so a twist blended between two bones cuts the chord and the limb pinches.
# A forearm (24 sides x 20 rings, 0.26 m, radius 0.04) is twisted at the wrist by 90 and 160 deg (pronation range).
# Rigs: hand weight only near the wrist / one linear ramp elbow->wrist / + 1 twist bone / + 2 twist bones /
# + 3 twist bones; and dual-quaternion as the reference (no pinch). Measured: worst ring radius (fraction of rest)
# and how evenly the twist is spread (largest twist step between neighbouring rings).
import bpy, bmesh, math

BUDGET = {"Forearm": 1010}   # 960 side tris + 44 strip-cap tris
SIDES, RINGS, LEN, R = 24, 20, 0.26, 0.04

def weights(z, rig):
    """bone influences at height z (0 = elbow, 1 = wrist): list of (twist fraction of the bone, weight)"""
    if rig == "wrist_only":                    # hand bone only over the last 15%
        w = min(max((z - 0.85) / 0.15, 0), 1)
        return [(0.0, 1 - w), (1.0, w)]
    nb = {"ramp": 0, "twist1": 1, "twist2": 2, "twist3": 3}[rig]
    # bones evenly along the forearm, each twisting by its own position fraction; tent weights between neighbours
    pos = [k / (nb + 1) for k in range(nb + 2)]        # 0 .. 1, bone k carries twist pos[k]
    for k in range(len(pos) - 1):
        if pos[k] <= z <= pos[k + 1]:
            t = (z - pos[k]) / (pos[k + 1] - pos[k])
            return [(pos[k], 1 - t), (pos[k + 1], t)]
    return [(1.0, 1.0)]

def skin(p, z, theta, rig, dq=False):
    infl = weights(z, rig)
    if dq:   # dual-quaternion (pure rotation about the bone axis): blend the ANGLE, so radius is kept
        a = sum(f * w for f, w in infl) * theta
        return (p[0] * math.cos(a) - p[1] * math.sin(a), p[0] * math.sin(a) + p[1] * math.cos(a))
    x = y = 0.0
    for f, w in infl:
        a = f * theta
        x += w * (p[0] * math.cos(a) - p[1] * math.sin(a))
        y += w * (p[0] * math.sin(a) + p[1] * math.cos(a))
    return (x, y)

for theta_deg in (90, 160):
    th = math.radians(theta_deg)
    row = []
    for rig in ("wrist_only", "ramp", "twist1", "twist2", "twist3", "dualquat"):
        worst, step = 1.0, 0.0
        prev = None
        for k in range(RINGS + 1):
            z = k / RINGS
            p = (R, 0.0)
            q = skin(p, z, th, "ramp" if rig == "dualquat" else rig, dq=(rig == "dualquat"))
            worst = min(worst, math.hypot(*q) / R)
            ang = math.degrees(math.atan2(q[1], q[0]))
            if prev is not None:
                step = max(step, abs(ang - prev))
            prev = ang
        row.append("%s r %.2f step %.0f" % (rig, worst, step))
    print("TWIST %3d deg | %s" % (theta_deg, " | ".join(row)))

# audit object: the forearm tube itself (open ends capped with strips)
bm = bmesh.new()
rings = [[bm.verts.new((R * math.cos(2 * math.pi * i / SIDES), R * math.sin(2 * math.pi * i / SIDES), LEN * k / RINGS)) for i in range(SIDES)] for k in range(RINGS + 1)]
for k in range(RINGS):
    for i in range(SIDES):
        bm.faces.new((rings[k][i], rings[k][(i + 1) % SIDES], rings[k + 1][(i + 1) % SIDES], rings[k + 1][i]))
for ring, flip in ((rings[0], True), (rings[-1], False)):
    i, j, turn = 0, SIDES - 1, 0
    while j - i > 1:
        t = (ring[i], ring[i + 1], ring[j]) if turn == 0 else (ring[i], ring[j - 1], ring[j])
        if turn == 0: i += 1
        else: j -= 1
        turn ^= 1
        bm.faces.new(t[::-1] if flip else t)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Forearm"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Forearm", me)
bpy.context.scene.collection.objects.link(o)
