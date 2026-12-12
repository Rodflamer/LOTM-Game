# Practice 80: TRIANGULATE BEFORE BAKING. A tangent-space normal map stores the high-poly normal RELATIVE to the low
# poly's interpolated vertex normal. If the baker splits a quad along one diagonal and the engine (or the GLB exporter)
# splits it along the other, the interpolated normal under the map differs, so the decoded normal is wrong by that
# difference. Measured on single quads with 4 smooth vertex normals:
#   sphere patches of 10 / 30 / 60 deg (UV-sphere style quads: 10 deg ~ a 36-segment sphere, 60 deg ~ a 6-segment one)
#   a "bevel corner" quad: 3 normals equal, 1 tilted 45 deg (a quad touching a smoothed bevel)
# error = angle between the two diagonals' interpolated normals (mean / worst over the quad), and the worst change in
# lambert shading N.L for a light 45 deg off the face normal.
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"SpherePatch_tris": 2}

def sph(az, el):
    return Vector((math.cos(el) * math.cos(az), math.cos(el) * math.sin(az), math.sin(el)))

def interp(n, u, v, diag):
    # quad corners: 0 (0,0), 1 (1,0), 2 (1,1), 3 (0,1); diag "02" splits 0-2, "13" splits 1-3
    if diag == "02":
        if u >= v:   # tri 0,1,2
            w = (1 - u, u - v, v); ids = (0, 1, 2)
        else:        # tri 0,2,3
            w = (1 - v, u, v - u); ids = (0, 2, 3)
    else:
        if u + v <= 1:   # tri 0,1,3
            w = (1 - u - v, u, v); ids = (0, 1, 3)
        else:            # tri 1,2,3
            w = (1 - v, u + v - 1, 1 - u); ids = (1, 2, 3)
    r = n[ids[0]] * w[0] + n[ids[1]] * w[1] + n[ids[2]] * w[2]
    return r.normalized()

def measure(n):
    face = (n[0] + n[1] + n[2] + n[3]).normalized()
    # light 45 deg off the face normal, along a direction perpendicular to it
    perp = face.cross(Vector((0, 0, 1)) if abs(face.z) < 0.9 else Vector((1, 0, 0))).normalized()
    Ld = (face + perp).normalized()
    K = 32
    errs, dl = [], 0.0
    for i in range(K + 1):
        for j in range(K + 1):
            u, v = i / K, j / K
            a, b = interp(n, u, v, "02"), interp(n, u, v, "13")
            errs.append(math.degrees(a.angle(b, 0)))
            dl = max(dl, abs(a.dot(Ld) - b.dot(Ld)))
    return sum(errs) / len(errs), max(errs), dl

print("BAKETRI case | mean error | worst error | worst shading change (N.L)")
for deg in (10, 30, 60):
    h = math.radians(deg) / 2
    n = [sph(-h, -h), sph(h, -h), sph(h, h), sph(-h, h)]
    m, w, dl = measure(n)
    print("BAKETRI sphere patch %2d deg | %5.2f deg | %5.2f deg | %.3f" % (deg, m, w, dl))
for lo, hi in ((0, 30), (40, 70), (60, 85)):
    a = math.radians(15)
    n = [sph(-a, math.radians(lo)), sph(a, math.radians(lo)), sph(a, math.radians(hi)), sph(-a, math.radians(hi))]
    m, w, dl = measure(n)
    print("BAKETRI UV-sphere quad el %2d-%2d deg (30 x 30) | %5.2f deg | %5.2f deg | %.3f" % (lo, hi, m, w, dl))
up = Vector((1, 0, 0))
tilt = Vector((math.cos(math.radians(45)), 0, math.sin(math.radians(45))))
n = [up, up, tilt, up]
m, w, dl = measure(n)
print("BAKETRI bevel corner (1 of 4 normals at 45) | %5.2f deg | %5.2f deg | %.3f" % (m, w, dl))
n = [up, tilt, up, tilt]
m, w, dl = measure(n)
print("BAKETRI twisted (opposite corners at 45) | %5.2f deg | %5.2f deg | %.3f" % (m, w, dl))

# audit object: the 30-deg sphere patch, triangulated (the "triangulate before baking" fix: the baker and the engine
# then use the same diagonal because there is no choice left)
bm = bmesh.new()
h = math.radians(15)
vs = [bm.verts.new(sph(a, e)) for a, e in ((-h, -h), (h, -h), (h, h), (-h, h))]
bm.faces.new(vs)
bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="FIXED")
me = bpy.data.meshes.new("SpherePatch_tris"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("SpherePatch_tris", me)
bpy.context.scene.collection.objects.link(o)
