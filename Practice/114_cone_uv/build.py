# Practice 114: UNWRAPPING A CONE FRUSTUM (lamp shade, bucket, gun barrel taper, horn). A frustum unrolls EXACTLY onto a
# flat annular sector (zero stretch), but the sector is curved and wastes atlas space. A rectangle strip fills the
# square but stretches the narrow end. Measured for a frustum r 0.5 -> 0.25, height 0.6, 16 sides:
#   density spread = max / min of (UV area / 3D area) over faces (1 = even texel density)
#   aniso         = worst ratio of the two UV scale directions in one face (1 = no squash)
#   fill          = UV area / the 0-1 square after fitting the islands (aspect kept)
import bpy, bmesh, math

N, R1, R2, H = 16, 0.5, 0.25, 0.6
BUDGET = {"Frustum_sector2": 64}
SL = math.hypot(R1 - R2, H)                       # slant length
RO = R1 * SL / (R1 - R2)                          # unrolled outer radius (apex distance to the bottom rim)
RI = RO - SL
PHI = 2 * math.pi * R1 / RO                       # sector angle

def frustum():
    bm = bmesh.new()
    b = [bm.verts.new((R1 * math.cos(2 * math.pi * i / N), R1 * math.sin(2 * math.pi * i / N), 0)) for i in range(N)]
    t = [bm.verts.new((R2 * math.cos(2 * math.pi * i / N), R2 * math.sin(2 * math.pi * i / N), H)) for i in range(N)]
    faces = [bm.faces.new((b[i], b[(i + 1) % N], t[(i + 1) % N], t[i])) for i in range(N)]
    return bm, faces

def assign(bm, faces, fn):
    uv = bm.loops.layers.uv.new("UV")
    for i, f in enumerate(faces):
        for lp in f.loops:
            v = lp.vert
            top = v.co.z > H / 2
            k = round(math.atan2(v.co.y, v.co.x) / (2 * math.pi) * N) % N
            if k != i:
                k = i + 1                               # this face's second column (the last face closes the seam at N)
            lp[uv].uv = fn(k, top)
    return uv

def fit(bm, uv):
    us = [lp[uv].uv.copy() for f in bm.faces for lp in f.loops]
    mnx, mny = min(u.x for u in us), min(u.y for u in us)
    s = max(max(u.x for u in us) - mnx, max(u.y for u in us) - mny)
    for f in bm.faces:
        for lp in f.loops:
            lp[uv].uv = ((lp[uv].uv.x - mnx) / s, (lp[uv].uv.y - mny) / s)

def stats(bm, uv):
    dens, aniso, uva = [], 1.0, 0.0
    for f in bm.faces:
        a3 = f.calc_area()
        lps = list(f.loops)
        # UV polygon area (shoelace)
        a2 = abs(sum(lps[i][uv].uv.x * lps[i - 1][uv].uv.y - lps[i - 1][uv].uv.x * lps[i][uv].uv.y for i in range(len(lps)))) / 2
        uva += a2
        dens.append(a2 / a3)
        # edge-length ratios: bottom edge vs slant edge, UV vs 3D
        for i in range(len(lps)):
            e3 = (lps[i].vert.co - lps[i - 1].vert.co).length
            e2 = (lps[i][uv].uv - lps[i - 1][uv].uv).length
            lps[i].tag = False
        sc = [(lps[i][uv].uv - lps[i - 1][uv].uv).length / (lps[i].vert.co - lps[i - 1].vert.co).length for i in range(len(lps))]
        aniso = max(aniso, max(sc) / min(sc))
    return max(dens) / min(dens), aniso, uva

def sector(start, count):
    def fn(k, top):
        r = RI if top else RO
        a = PHI * (k - start) / N - PHI * count / N / 2 + math.pi / 2
        return (r * math.cos(a), r * math.sin(a))
    return fn

def strip(k, top):
    return (k / N * 2 * math.pi * R1, SL if top else 0.0)       # width = bottom circumference

def strip_mid(k, top):
    return (k / N * 2 * math.pi * (R1 + R2) / 2, SL if top else 0.0)   # width = mid circumference

for name, fn in (("sector (1 island)", sector(0, N)), ("strip, bottom width", strip), ("strip, mid width", strip_mid)):
    bm, faces = frustum()
    uv = assign(bm, faces, fn)
    fit(bm, uv)
    sp, an, fill = stats(bm, uv)
    print("CONEUV %-22s density spread %.2f | aniso %.2f | fill %4.0f%% of the square | seams 1" % (name, sp, an, 100 * fill))
    bm.free()

# two half-sectors (seams 2): each half is a flatter arc; place them side by side mirrored (top of one against the other)
bm, faces = frustum()
uv = bm.loops.layers.uv.new("UV")
half = PHI / 2
for i, f in enumerate(faces):
    side = 0 if i < N // 2 else 1
    for lp in f.loops:
        v = lp.vert
        top = v.co.z > H / 2
        k = round(math.atan2(v.co.y, v.co.x) / (2 * math.pi) * N) % N
        if k != i:
            k = i + 1
        kk = k - (0 if side == 0 else N // 2)
        r = RI if top else RO
        a = half * kk / (N // 2) - half / 2 + math.pi / 2
        x, y = r * math.cos(a), r * math.sin(a)
        if side == 1:                      # second half beside the first, no overlap
            x = x + 2 * RO * math.sin(half / 2) + 0.02
        lp[uv].uv = (x, y)
fit(bm, uv)
sp, an, fill = stats(bm, uv)
print("CONEUV %-22s density spread %.2f | aniso %.2f | fill %4.0f%% of the square | seams 2" % ("2 nested half-sectors", sp, an, 100 * fill))
bmesh.ops.triangulate(bm, faces=bm.faces[:])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Frustum_sector2"); bm.to_mesh(me); bm.free()
for p in me.polygons:
    p.use_smooth = True
o = bpy.data.objects.new("Frustum_sector2", me)
bpy.context.scene.collection.objects.link(o)
print("CONEUV unrolled sector: outer r %.3f inner r %.3f angle %.0f deg" % (RO, RI, math.degrees(PHI)))
