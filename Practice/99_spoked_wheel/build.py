# Practice 99: A SPOKED WHEEL (5 spokes). Rim: rectangular ring, inner r 0.9, outer 1.0, depth 0.2. Hub r 0.2.
#   floater    closed rim + closed hub + 5 separate box spokes pushed into both (the kitbash way)
#   connected  rim and hub side counts are MULTIPLES of the spoke count, phased so a quad faces each spoke; that quad
#              is removed on both and the spoke bridges hub hole -> rim hole: one closed all-quad shell
# Also: which rim side counts can connect 5 spokes at all (spoke angle vs nearest rim quad centre).
import bpy, bmesh, math

BUDGET = {"Wheel_connected": 240}
N, S, SH = 5, 20, 10
RI, RO, RH, D = 0.9, 1.0, 0.2, 0.2

def ring(bm, segs, radii, phase):
    rows = []
    for r, z in radii:
        rows.append([bm.verts.new((r * math.cos(2 * math.pi * (i - 0.5) / segs + phase), r * math.sin(2 * math.pi * (i - 0.5) / segs + phase), z)) for i in range(segs)])
    return rows

def rim(bm):
    ib, it, ob, ot = ring(bm, S, [(RI, -D / 2), (RI, D / 2), (RO, -D / 2), (RO, D / 2)], 0)
    inner = {}
    for i in range(S):
        j = (i + 1) % S
        inner[i] = bm.faces.new((ib[i], it[i], it[j], ib[j]))      # faces inward
        bm.faces.new((ob[i], ob[j], ot[j], ot[i]))
        bm.faces.new((it[i], ot[i], ot[j], it[j]))
        bm.faces.new((ib[i], ib[j], ob[j], ob[i]))
    return inner

def hub(bm):
    b, t = ring(bm, SH, [(RH, -D / 2), (RH, D / 2)], 0)
    outer = {}
    for i in range(SH):
        j = (i + 1) % SH
        outer[i] = bm.faces.new((b[i], b[j], t[j], t[i]))
    caps = [bm.faces.new(t), bm.faces.new(b[::-1])]
    bmesh.ops.poke(bm, faces=caps)
    return outer

def stats(me):
    bm = bmesh.new(); bm.from_mesh(me)
    ngons = sum(len(f.verts) > 4 for f in bm.faces)
    nm = sum(not e.is_manifold for e in bm.edges)
    shells = len(bmesh.ops.find_doubles(bm, verts=[], dist=0)["targetmap"]) if False else None
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    angs = []
    for f in bm.faces:
        c = [v.co for v in f.verts]
        angs.append(min(math.degrees((c[k - 1] - c[k]).angle(c[(k + 1) % 3] - c[k])) for k in range(3)))
    # shells by flood fill
    seen, nsh = set(), 0
    for v in bm.verts:
        if v in seen:
            continue
        nsh += 1; stack = [v]
        while stack:
            x = stack.pop()
            if x in seen:
                continue
            seen.add(x); stack.extend(e.other_vert(x) for e in x.link_edges)
    n = len(bm.faces); bm.free()
    return n, ngons, nm, sum(a < 10 for a in angs), min(angs), nsh

def build(kind):
    bm = bmesh.new()
    inner = rim(bm)
    outer = hub(bm)
    if kind == "connected":
        for k in range(N):
            fr, fh = inner[k * S // N], outer[k * SH // N]
            er, eh = list(fr.edges), list(fh.edges)
            bmesh.ops.delete(bm, geom=[fr, fh], context="FACES_ONLY")
            bmesh.ops.bridge_loops(bm, edges=er + eh)
    else:
        for k in range(N):
            sp = bmesh.new()
            bmesh.ops.create_cube(sp, size=1.0)
            bmesh.ops.scale(sp, vec=(0.85, 0.08, 0.12), verts=sp.verts)
            bmesh.ops.translate(sp, vec=(0.55, 0, 0), verts=sp.verts)
            bmesh.ops.rotate(sp, cent=(0, 0, 0), matrix=__import__("mathutils").Matrix.Rotation(2 * math.pi * k / N, 3, "Z"), verts=sp.verts)
            tmp = bpy.data.meshes.new("s"); sp.to_mesh(tmp); sp.free(); bm.from_mesh(tmp); bpy.data.meshes.remove(tmp)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Wheel_" + kind); bm.to_mesh(me); bm.free()
    return me

for kind in ("floater", "connected"):
    me = build(kind)
    t, ng, nm, sl, mn, sh = stats(me)
    extra = " | buried: 5 spoke end-caps x2 = 20 tris + the rim/hub faces under them, intersecting shells" if kind == "floater" else ""
    print("WHEEL %-9s tris %3d | ngons %d | non-manifold %d | slivers %d | worst angle %4.1f | shells %d%s" % (kind, t, ng, nm, sl, mn, sh, extra))
    if kind == "floater":
        bpy.data.meshes.remove(me)
    else:
        o = bpy.data.objects.new("Wheel_connected", me)
        bpy.context.scene.collection.objects.link(o)

for s in (12, 15, 16, 18, 20, 24):
    offs = []
    for k in range(N):
        a = 360 * k / N
        q = 360 / s
        offs.append(abs((a + q / 2) % q - q / 2))
    print("WHEEL rim %2d sides, 5 spokes: worst spoke offset from a quad centre %4.1f deg (%s), %d quads between spokes"
          % (s, max(offs), "connects" if s % N == 0 else "can't connect symmetrically", s // N if s % N == 0 else 0))
