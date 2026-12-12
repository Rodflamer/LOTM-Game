# Practice 59: THIN GEOMETRY ALIASING. Wires, antennae, ropes, sword edges and railings become thinner than a pixel at
# distance. Without enough anti-aliasing samples they break into dashes and flicker as they move. A 200 px long,
# slightly sloped (2 deg) bar of width w px is rasterised at 20 sub-pixel offsets (as if drifting), with 1 sample per
# pixel and with 4x rotated-grid MSAA. Measured per width:
#   gaps    = share of the bar's columns with NOTHING drawn (the "dashed line" look)
#   flicker = frame-to-frame change of total drawn coverage across offsets (std / mean): shimmer while moving
import bpy, bmesh, math

BUDGET = {"Antenna": 64}
LENGTH, SLOPE = 200, math.radians(2)
RG4 = [(0.375, 0.125), (0.875, 0.375), (0.125, 0.625), (0.625, 0.875)]   # 4x rotated grid sample positions
CENTER = [(0.5, 0.5)]

def raster(w, dy, samples):
    cols_hit = 0
    cover = 0.0
    tan = math.tan(SLOPE)
    for x in range(LENGTH):
        hit = False
        ymid = 10 + dy + (x + 0.5) * tan
        for y in range(int(ymid - w - 2), int(ymid + w + 3)):
            c = 0
            for sx, sy in samples:
                py = y + sy
                cy = 10 + dy + (x + sx) * tan
                if abs(py - cy) * math.cos(SLOPE) <= w / 2:
                    c += 1
            if c:
                hit = True
                cover += c / len(samples)
        cols_hit += hit
    return 1 - cols_hit / LENGTH, cover

print("THIN width px | 1 spp: gaps / flicker / coverage vs true | 4x MSAA: gaps / flicker / coverage vs true")
for w in (0.25, 0.5, 0.75, 1.0, 1.5, 2.0, 3.0):
    out = []
    for samples in (CENTER, RG4):
        gs, cs = [], []
        for k in range(20):
            g, c = raster(w, k / 20, samples)
            gs.append(g); cs.append(c)
        mean = sum(cs) / len(cs)
        sd = (sum((c - mean) ** 2 for c in cs) / len(cs)) ** 0.5
        out.append("%4.0f%% / %5.1f%% / %4.2f" % (100 * sum(gs) / len(gs), 100 * sd / max(mean, 1e-9), mean / (w * LENGTH)))
    print("THIN %5.2f px | %s | %s" % (w, out[0], out[1]))

# rule: px width of a part = diameter_studs * 780 / distance (40a, 70 deg FOV at 1080p)
for d_st, name in ((0.1, "antenna 0.1 stud"), (0.2, "rope 0.2 stud"), (0.05, "wire 0.05 stud")):
    print("THIN_RULE %-17s is 1 px wide at %3.0f studs, 2 px at %3.0f studs" % (name, d_st * 780, d_st * 390))

# audit object: an antenna (base + 6-sided mast, capped)
bm = bmesh.new()
bmesh.ops.create_cone(bm, cap_ends=True, segments=8, radius1=0.08, radius2=0.06, depth=0.06)
mast = bmesh.new()
bmesh.ops.create_cone(mast, cap_ends=True, segments=6, radius1=0.012, radius2=0.008, depth=1.0)
bmesh.ops.translate(mast, vec=(0, 0, 0.535), verts=mast.verts)
me_tmp = bpy.data.meshes.new("t"); mast.to_mesh(me_tmp); mast.free()
bm.from_mesh(me_tmp); bpy.data.meshes.remove(me_tmp)
bmesh.ops.poke(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
me = bpy.data.meshes.new("Antenna"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Antenna", me)
bpy.context.scene.collection.objects.link(o)
