# Practice 89: THREE "CENTRES" OF A WEAPON MESH, and why they differ. Roblox places an imported MeshPart's origin at
# the centre of its BOUNDING BOX (UNVERIFIED here, widely reported); physics uses the VOLUME centroid (centre of mass,
# uniform density); the hand holds the GRIP. For a war hammer (handle + head) and the same hammer with a long thin
# spike on top, measured: offsets between the three, and what a 360 deg spin about the wrong one does (the grip's
# orbit radius when the part spins about its origin = how far the hand would have to travel).
import bpy, bmesh, math
from mathutils import Vector

BUDGET = {"Hammer": 300}

def cyl(bm, r, h, z0, seg=12, x=0.0):
    g = bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r, depth=h)
    bmesh.ops.translate(bm, vec=(x, 0, z0 + h / 2), verts=g["verts"])

def box(bm, sx, sy, sz, c):
    g = bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=g["verts"])
    bmesh.ops.translate(bm, vec=c, verts=g["verts"])

def cone(bm, r, h, z0, seg=8):
    g = bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=0.0, depth=h)
    bmesh.ops.translate(bm, vec=(0, 0, z0 + h / 2), verts=g["verts"])

def hammer(spike):
    bm = bmesh.new()
    cyl(bm, 0.035, 0.80, 0.0)                    # handle, 0.8 m
    box(bm, 0.30, 0.12, 0.12, (0, 0, 0.86))      # head
    cyl(bm, 0.045, 0.06, -0.03)                  # pommel
    if spike:
        cone(bm, 0.03, 0.45, 0.92)               # long thin top spike
    return bm

def centres(bm):
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    vs = [v.co for v in bm.verts]
    lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    vol, c = 0.0, Vector()
    for f in bm.faces:                            # divergence theorem over closed shells
        a, b, d = (v.co for v in f.verts)
        v6 = a.dot(b.cross(d))
        vol += v6; c += v6 * (a + b + d) / 4
    return (lo + hi) / 2, c / vol, vol / 6, hi - lo

GRIP = Vector((0, 0, 0.15))                       # hand 15 cm above the butt
for spike in (False, True):
    bm = hammer(spike)
    bb, com, vol, size = centres(bm)
    bm.free()
    name = "hammer + spike" if spike else "hammer"
    print("PIVOT %-15s size %.2f m | bbox centre z %.3f | mass centre z %.3f | grip z %.3f | bbox-mass %.3f m | bbox-grip %.3f m" %
          (name, size.z, bb.z, com.z, GRIP.z, (bb - com).length, (bb - GRIP).length))
    for label, piv in (("bbox (import origin)", bb), ("mass centre", com)):
        r = (GRIP - piv).length
        print("PIVOT   spin about %-20s: hand orbit radius %.3f m = %.2f studs, %.2f studs travelled per turn" % (label, r, r / 0.28, 2 * math.pi * r / 0.28))

bm = hammer(False)
me = bpy.data.meshes.new("Hammer"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Hammer", me); bpy.context.scene.collection.objects.link(o)
