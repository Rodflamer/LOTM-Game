# Practice 54: HOW MANY SIDES DOES A CYLINDER NEED? Two separate errors, measured against a true circle:
#   silhouette: the polygon's flat edge sits inside the circle by r(1 - cos(pi/N)) -> visible as a corner on the outline,
#               converted to PIXELS for a cylinder whose radius covers R_px on screen;
#   shading:    smooth shading interpolates the two corner normals across each flat face (then normalises), so the lit
#               normal at a point differs from the true circle normal there; measured as the worst angle (deg) and the
#               resulting change in a Lambert term for a light at 60 deg.
# Then the rule: the fewest sides that keep the outline error under 0.5 px (sub-pixel) at a given on-screen radius.
import bpy, bmesh, math

BUDGET = {"Pipe16": 96, "Pipe8": 48}

def errors(n):
    sil = 1 - math.cos(math.pi / n)                       # as a fraction of the radius
    worst = 0.0
    for k in range(101):                                  # walk across one face
        s = k / 100
        a0, a1 = 0.0, 2 * math.pi / n
        p = ((1 - s) * math.cos(a0) + s * math.cos(a1), (1 - s) * math.sin(a0) + s * math.sin(a1))   # point on the flat face
        true_ang = math.atan2(p[1], p[0])                 # the circle normal at that angle
        nx, ny = (1 - s) * math.cos(a0) + s * math.cos(a1), (1 - s) * math.sin(a0) + s * math.sin(a1)  # lerped normal
        lit_ang = math.atan2(ny, nx)
        # where the surface REALLY should be at this screen position uses the true angle of the point; the lerped normal
        # and the point share the same direction, so compare against where an evenly-parametrised arc would be
        arc_ang = s * (a1 - a0)
        worst = max(worst, abs(math.degrees(lit_ang - arc_ang)))
    # Lambert change from the worst angle with the light 60 deg off the normal
    lam = abs(math.cos(math.radians(60)) - math.cos(math.radians(60 + worst)))
    return sil, worst, lam

print("SIDES   N | outline err (x r) | px at r=10 / 25 / 50 / 100 / 250 px | shading worst deg | lambert d")
for n in (6, 8, 12, 16, 24, 32, 48):
    sil, w, lam = errors(n)
    print("SIDES %3d | %.4f            | %s | %5.2f | %.3f" % (n, sil, " / ".join("%5.2f" % (sil * r) for r in (10, 25, 50, 100, 250)), w, lam))
for r in (10, 25, 50, 100, 250):
    n = math.ceil(math.pi / math.acos(1 - 0.5 / r))
    n4 = 4 * math.ceil(n / 4)
    print("SIDES_RULE radius %3d px on screen -> min %3d sides for <0.5 px outline (round to multiple of 4: %d)" % (r, n, n4))

def pipe(name, n, r=0.06, h=0.5):
    bm = bmesh.new()
    lo = [bm.verts.new((r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n), 0)) for i in range(n)]
    hi = [bm.verts.new((v.co.x, v.co.y, h)) for v in lo]
    for i in range(n):
        bm.faces.new((lo[i], lo[(i + 1) % n], hi[(i + 1) % n], hi[i]))
    for ring, flip in ((lo, True), (hi, False)):   # strip caps (52a/45a: no fan pole)
        i, j, turn = 0, n - 1, 0
        while j - i > 1:
            t = (ring[i], ring[i + 1], ring[j]) if turn == 0 else (ring[i], ring[j - 1], ring[j])
            if turn == 0: i += 1
            else: j -= 1
            turn ^= 1
            bm.faces.new(t[::-1] if flip else t)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons:
        p.use_smooth = abs(p.normal.z) < 0.5
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    return o
pipe("Pipe16", 16).location.x = -0.1
pipe("Pipe8", 8).location.x = 0.1
