# Practice 140: AN AUTOMATIC FAN-CAP REPAIR (132a: 10 of 13 pole failures were triangle fans; 133a: quad strip is the fix).
# For every earlier failing build: run it, take its audit objects, find each pole whose faces are all triangles (a fan
# centre), dissolve it into one n-gon, re-fill that n-gon as a quad strip (133a). Report before/after per object.
import bpy, bmesh, os, math
HERE = os.path.dirname(__file__); ROOT = os.path.join(HERE, "..")
BUILDS = ["100_radial_uvs", "103_vcol_gradient", "108_cylinder_shading", "109_can_rim", "115_capsule",
          "118_mirror_seam", "119_sweep_frames", "122_adaptive_rings", "123_per_bend_rings", "124_taper_reduction"]
BUDGET = {}

def strip_fill(bm, f):
    loop = [l.vert for l in f.loops]; n = len(loop)
    bm.faces.remove(f)
    for i in range((n - 1) // 2):
        a, b, c, d = loop[i], loop[i + 1], loop[n - 2 - i], loop[n - 1 - i]
        if b is c: bm.faces.new((a, b, d))
        else: bm.faces.new((a, b, c, d))
    if n % 2 == 1:  # odd: one triangle left in the middle
        k = (n - 1) // 2; bm.faces.new((loop[k - 1], loop[k], loop[k + 1])) if False else None

def repair(bm):
    fixed, skipped = 0, 0
    for v in [v for v in bm.verts if len(v.link_edges) >= 6]:
        if not v.is_valid: continue
        if all(len(f.verts) == 3 for f in v.link_faces) and not v.is_boundary:
            res = bmesh.ops.dissolve_verts(bm, verts=[v])
            ng = [f for f in bm.faces if len(f.verts) >= 6]
            # the new n-gon is the one now holding the old fan's ring; fill the largest new one
            if ng:
                f = max(ng, key=lambda f: len(f.verts))
                if len(f.verts) % 2 == 0: strip_fill(bm, f)
                fixed += 1
        else:
            skipped += 1
    return fixed, skipped

def stats(me):
    bm = bmesh.new(); bm.from_mesh(me)
    t = sum(len(f.verts) - 2 for f in bm.faces); p = sum(len(v.link_edges) >= 6 for v in bm.verts)
    nm = sum(not e.is_manifold for e in bm.edges)
    npl = 0
    for f in bm.faces:
        if len(f.verts) >= 4:
            c = f.calc_center_median()
            if max(abs((v.co - c).dot(f.normal)) for v in f.verts) > 1e-3: npl += 1
    bm.free(); return t, p, nm, npl

for b in BUILDS:
    before = set(o.name for o in bpy.data.objects)
    g = {"__file__": os.path.join(ROOT, b, "build.py"), "__name__": "x"}
    try:
        exec(open(g["__file__"]).read(), g)
    except Exception as e:
        print("FIX %-22s build error %s" % (b, e)); continue
    new = [o for o in bpy.data.objects if o.name not in before and o.type == "MESH" and o.name in g.get("BUDGET", {})]
    for o in new:
        t0, p0, _, _ = stats(o.data)
        bm = bmesh.new(); bm.from_mesh(o.data); fx, sk = repair(bm)
        me = bpy.data.meshes.new("FIX_" + o.name); bm.to_mesh(me); bm.free()
        t1, p1, nm1, np1 = stats(me)
        print("FIX %-22s %-20s | tris %4d -> %4d | poles6 %2d -> %2d | fans fixed %d, other poles %d | nonplanar quads %d | nonmanifold %d"
              % (b, o.name, t0, t1, p0, p1, fx, sk, np1, nm1))
        n = bpy.data.objects.new("FIX_" + o.name, me); bpy.context.scene.collection.objects.link(n)
        BUDGET["FIX_" + o.name] = g["BUDGET"][o.name]
    for o in [o for o in bpy.data.objects if o.name not in before and not o.name.startswith("FIX_")]:
        bpy.data.objects.remove(o)
