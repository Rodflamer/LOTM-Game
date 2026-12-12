# Practice 70: FLOATER CARDS ON CURVED SURFACES (follow-up to 66). A label, plate or emblem card floats a small gap
# eps above a curved body (arm, barrel, pipe). A flat card touches only at its middle: its edges lift off (visible
# gap/shadow), or, if pushed down, its middle sinks into the body. Bending the card into n flat segments whose
# corners sit on radius R + eps: each segment's middle sags by R'(1 - cos(a/2n)), and must stay ABOVE the surface.
# Measured: worst lift / worst sink for a flat card, and the segments needed so every point of the card stays within
# 0 .. 2*eps of the surface (never inside, never visibly floating).
import bpy, bmesh, math

BUDGET = {"Emblem_curved": 16}
EPS = 0.002     # 2 mm float

def flat(R, w):
    # flat card touching the body at its middle (raised by eps): edge lift above the surface
    half = w / 2
    lift = math.hypot(R + EPS, half) - R
    return lift

def segments_needed(R, w):
    Rp = R + EPS
    a = w / R
    for n in range(1, 65):
        sag = Rp * (1 - math.cos(a / (2 * n)))
        if Rp - sag > R and sag <= EPS:          # chord middle still above the surface, and within 2*eps band
            return n, sag
    return None, None

print("CARD body radius | card width | flat card: edge lift (mm) | segments for 0..2 mm band | tris")
for R, body in ((0.05, "forearm"), (0.15, "pipe"), (0.5, "barrel")):
    for w in (0.05, 0.10, 0.20):
        n, sag = segments_needed(R, w)
        print("CARD %-7s R %.2f | w %.2f | %6.1f | %s" % (body, R, w, 1000 * flat(R, w),
              "%2d segments (sag %.2f mm) | %d" % (n, 1000 * sag, 2 * n) if n else "n/a"))

# audit object: a 0.20 m emblem on the 0.5 m barrel, bent with the needed segments, UV 0..1 along its width
R, W, H = 0.5, 0.20, 0.08
n, _ = segments_needed(R, W)
bm = bmesh.new()
uvl = bm.loops.layers.uv.new("UVMap")
cols = []
for i in range(n + 1):
    a = -W / R / 2 + (W / R) * i / n
    x, y = (R + EPS) * math.sin(a), (R + EPS) * math.cos(a)
    cols.append((bm.verts.new((x, y, -H / 2)), bm.verts.new((x, y, H / 2)), i / n))
for (b0, t0, u0), (b1, t1, u1) in zip(cols, cols[1:]):
    f = bm.faces.new((b0, b1, t1, t0))
    for l, uv in zip(f.loops, ((u0, 0), (u1, 0), (u1, 1), (u0, 1))):
        l[uvl].uv = uv
me = bpy.data.meshes.new("Emblem_curved"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Emblem_curved", me); bpy.context.scene.collection.objects.link(o)
print("CARD audit emblem: %d segments, %d tris" % (n, 2 * n))
