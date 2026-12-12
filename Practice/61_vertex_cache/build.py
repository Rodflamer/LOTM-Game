# Practice 61: TRIANGLE ORDER and the POST-TRANSFORM VERTEX CACHE. The GPU caches recently shaded vertices; a
# triangle whose corners are still cached costs nothing to re-shade. Same mesh, different index ORDER, very
# different vertex-shader work. Measured: ACMR = vertices shaded / triangles (ideal ~0.5 for a big grid,
# worst 3.0) under a FIFO cache of 16 and 32 entries, and ATVR = shaded / unique verts (1.0 = each vert once).
# Orders: random (worst case, e.g. after a careless boolean or join), Blender's face order after triangulate,
# scanline rows, and a Forsyth-style greedy optimiser (pick the next tri whose verts score best: in cache + few
# remaining uses).
import bpy, bmesh, random

BUDGET = {"CacheGrid": 1800}

def grid_tris(n):
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=n, y_segments=n, size=1.0)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.verts.index_update()
    tris = [tuple(v.index for v in f.verts) for f in bm.faces]
    return bm, tris

def acmr(tris, size):
    cache, shaded = [], 0
    for t in tris:
        for v in t:
            if v not in cache:
                shaded += 1
                cache.append(v)
                if len(cache) > size:
                    cache.pop(0)
    nv = len({v for t in tris for v in t})
    return shaded / len(tris), shaded / nv

def scanline(tris, bm):
    co = {v.index: v.co for v in bm.verts}
    return sorted(tris, key=lambda t: (round(min(co[v].y for v in t), 5), min(co[v].x for v in t)))

def forsyth(tris, size=32):
    # Tom Forsyth's linear-speed vertex cache optimisation (2006), simplified
    uses = {}
    for i, t in enumerate(tris):
        for v in t:
            uses.setdefault(v, []).append(i)
    remaining = {v: len(l) for v, l in uses.items()}
    pos = {}
    def score(v):
        if remaining[v] == 0:
            return -1.0
        s = 0.0
        p = pos.get(v, -1)
        if p >= 0:
            s = 0.75 if p < 3 else (1 - (p - 3) / (size - 3)) ** 1.5
        return s + 2.0 * remaining[v] ** -0.5
    done = [False] * len(tris)
    out, cache = [], []
    tscore = [sum(score(v) for v in t) for t in tris]
    best = max(range(len(tris)), key=lambda i: tscore[i])
    while best is not None:
        t = tris[best]
        done[best] = True
        out.append(t)
        for v in t:
            remaining[v] -= 1
            if v in cache:
                cache.remove(v)
            cache.insert(0, v)
        evicted = cache[size:]
        cache = cache[:size]
        pos = {v: i for i, v in enumerate(cache)}
        for v in evicted:
            pos.pop(v, None)
        best, bs = None, -1e9
        touched = set()
        for v in cache + evicted:
            for i in uses[v]:
                if not done[i] and i not in touched:
                    touched.add(i)
                    tscore[i] = sum(score(w) for w in tris[i])
                    if tscore[i] > bs:
                        bs, best = tscore[i], i
        if best is None:
            rest = [i for i in range(len(tris)) if not done[i]]
            best = rest[0] if rest else None
    return out

for n in (10, 30):
    bm, tris = grid_tris(n)
    rnd = tris[:]; random.Random(1).shuffle(rnd)
    orders = [("random", rnd), ("blender", tris), ("scanline", scanline(tris, bm)), ("forsyth", forsyth(tris))]
    for size in (16, 32):
        row = " | ".join("%s ACMR %.2f ATVR %.2f" % (nm, *acmr(o, size)) for nm, o in orders)
        print("CACHE grid %dx%d (%d tris) cache %d | %s" % (n, n, len(tris), size, row))
    bm.free()

# audit object: the 30x30 grid (quads kept; the order lesson applies at export)
bm = bmesh.new()
bmesh.ops.create_grid(bm, x_segments=30, y_segments=30, size=1.0)
me = bpy.data.meshes.new("CacheGrid"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("CacheGrid", me)
bpy.context.scene.collection.objects.link(o)
