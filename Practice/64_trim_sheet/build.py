# Practice 64: TRIM SHEET vs UNIQUE ATLAS for buildings. One 1024x1024 texture either way.
#   unique atlas: every face gets its own UV space (packed at ~75%) -> texel density falls as the building grows
#   trim sheet:   the texture is horizontal strips (plaster 512 px, brick base 256, cap moulding 128, frame 128) that
#                 tile along U; faces are mapped onto a strip -> density is FIXED by the strip height, any building size
# Measured: texel density (px/m; Roblox target ~ 256 px/m close up, 128 fine at mid range), what the trim sheet costs
# in triangles (edge loops at every strip boundary), and texture repeat period (visible tiling).
import bpy, bmesh, math

BUDGET = {"TrimWall": 40}
TEX = 1024
PACK = 0.75
STRIPS = {"plaster": (0, 512, 3.0), "base": (512, 768, 0.6), "cap": (768, 896, 0.25), "frame": (896, 1024, 0.15)}   # px rows, metres the strip covers

def building_area(rooms):
    # rooms in a row, each 4 x 4 m footprint, 3 m tall walls (outer walls only) + base + cap bands
    perim = 2 * (4 * rooms + 4)
    return perim * 3.0, perim

for rooms in (1, 4, 16):
    A, perim = building_area(rooms)
    uni = math.sqrt(PACK * TEX * TEX / A)
    trim = (STRIPS["plaster"][1] - STRIPS["plaster"][0]) / STRIPS["plaster"][2]
    print("TRIM %2d rooms: wall area %4.0f m2 | unique atlas %5.1f px/m | trim sheet %5.1f px/m (plaster), base %5.1f, repeats every %.1f m"
          % (rooms, A, uni, trim, 256 / 0.6, TEX / trim))

# audit object: a 4 x 3 m wall, 0.2 m thick, with loops at the strip boundaries; front face UV-mapped onto strips
W, H, T = 4.0, 3.0, 0.2
bands = [("base", 0.0, 0.6), ("plaster", 0.6, 2.75), ("cap", 2.75, 3.0)]
bm = bmesh.new()
uvl = bm.loops.layers.uv.new("UVMap")
zs = [0.0, 0.6, 2.75, 3.0]
front = [[bm.verts.new((x, 0, z)) for x in (0, W)] for z in zs]
back = [[bm.verts.new((x, T, z)) for x in (0, W)] for z in zs]
dens = []
for i, (nm, z0, z1) in enumerate(bands):
    r0, r1, metres = STRIPS[nm]
    px_per_m = (r1 - r0) / metres
    f = bm.faces.new((front[i][0], front[i][1], front[i + 1][1], front[i + 1][0]))
    for l in f.loops:
        x, _, z = l.vert.co
        # V: inside the strip (strip covers 'metres'; band height may be less -> crop, never stretch)
        v = (r0 + (z - z0) * px_per_m) / TEX
        u = x * px_per_m / TEX          # tiles along U at the same density
        l[uvl].uv = (u, 1 - v)
    dens.append((nm, px_per_m, (z1 - z0) * px_per_m <= (r1 - r0) + 1e-6))
    bm.faces.new((back[i][1], back[i][0], back[i + 1][0], back[i + 1][1]))
for i in range(len(zs) - 1):   # ends
    bm.faces.new((back[i][0], front[i][0], front[i + 1][0], back[i + 1][0]))
    bm.faces.new((front[i][1], back[i][1], back[i + 1][1], front[i + 1][1]))
bm.faces.new((front[-1][0], front[-1][1], back[-1][1], back[-1][0]))   # top
bm.faces.new((back[0][0], back[0][1], front[0][1], front[0][0]))       # bottom
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
print("TRIM wall bands: " + " | ".join("%s %.0f px/m fits strip %s" % d for d in dens))
me = bpy.data.meshes.new("TrimWall"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("TrimWall", me)
bpy.context.scene.collection.objects.link(o)
print("TRIM wall tris %d (a plain box wall: 12)" % sum(len(p.vertices) - 2 for p in me.polygons))
