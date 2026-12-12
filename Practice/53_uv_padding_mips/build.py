# Practice 53: UV ISLAND PADDING vs MIPMAPS. Far away, the GPU samples smaller mip levels where each texel
# averages 2^k x 2^k texels of the full texture, so colour from a neighbouring island (or the empty background)
# bleeds into an island's edges. How much margin does each mip level need, and does DILATION (filling the margin
# with the island's own edge colour, what bakers call "margin"/"bleed") fix it regardless of the gap?
# A 512 px atlas of 8x8 islands (checkerboard red/green on black) is built with gaps of 0..16 px; a box-filtered
# mip chain is made; every island is sampled bilinearly at its own edge (0.5 texel inside) at each level.
import bpy, bmesh, math
import numpy as np

BUDGET = {"Crate": 12}
W, CELLS = 512, 8
STRIDE = W // CELLS
COLS = [np.array([0.9, 0.15, 0.1]), np.array([0.1, 0.8, 0.2])]

def atlas(gap, dilate=False):
    img = np.zeros((W, W, 3))
    size = STRIDE - gap
    for j in range(CELLS):
        for i in range(CELLS):
            c = COLS[(i + j) % 2]
            if dilate:   # fill each cell fully: island + its share of the gaps around it
                x0, x1 = i * STRIDE - gap // 2, i * STRIDE + size + (gap - gap // 2)
                y0, y1 = j * STRIDE - gap // 2, j * STRIDE + size + (gap - gap // 2)
                img[max(0, y0):min(W, y1), max(0, x0):min(W, x1)] = c
            img[j * STRIDE:j * STRIDE + size, i * STRIDE:i * STRIDE + size] = c
    return img, size

def mips(img):
    chain = [img]
    while chain[-1].shape[0] > 1:
        a = chain[-1]
        chain.append((a[0::2, 0::2] + a[1::2, 0::2] + a[0::2, 1::2] + a[1::2, 1::2]) / 4)
    return chain

def bilinear(img, u, v):
    n = img.shape[0]
    x, y = u * n - 0.5, v * n - 0.5
    x0, y0 = int(math.floor(x)), int(math.floor(y))
    fx, fy = x - x0, y - y0
    def px(a, b):
        return img[min(max(b, 0), n - 1), min(max(a, 0), n - 1)]   # clamp to edge
    return (px(x0, y0) * (1 - fx) * (1 - fy) + px(x0 + 1, y0) * fx * (1 - fy) +
            px(x0, y0 + 1) * (1 - fx) * fy + px(x0 + 1, y0 + 1) * fx * fy)

def worst(chain, size, level):
    img = chain[level]
    e = 0.0
    h = 0.5 / W
    for j in range(1, CELLS - 1):          # inner islands only (atlas border handled by clamp anyway)
        for i in range(1, CELLS - 1):
            c = COLS[(i + j) % 2]
            u0, u1 = (i * STRIDE) / W + h, (i * STRIDE + size) / W - h
            v0, v1 = (j * STRIDE) / W + h, (j * STRIDE + size) / W - h
            for u, v in ((u0, (v0 + v1) / 2), (u1, (v0 + v1) / 2), ((u0 + u1) / 2, v0), ((u0 + u1) / 2, v1), (u0, v0), (u1, v1)):
                e = max(e, float(np.abs(bilinear(img, u, v) - c).max()))
    return e

LEVELS = [0, 1, 2, 3, 4, 5]
print("PADMIP %-16s %s" % ("gap (px of 512)", " ".join("mip%d(%dpx)" % (k, W >> k) for k in LEVELS)))
for gap, dil in ((0, False), (2, False), (4, False), (8, False), (16, False), (2, True), (8, True)):
    img, size = atlas(gap, dil)
    ch = mips(img)
    row = " ".join("%9.2f" % worst(ch, size, k) for k in LEVELS)
    print("PADMIP %-16s %s" % ("%d%s" % (gap, " +dilate" if dil else ""), row))

# audit object: a unit crate whose 6 faces are laid out as islands with an 8 px (of 512) gap
bm = bmesh.new()
bmesh.ops.create_cube(bm, size=0.6)
uvl = bm.loops.layers.uv.new("UVMap")
for n, f in enumerate(bm.faces):
    i, j = n % 3, n // 3
    s = (STRIDE * 2 - 8) / W
    ox, oy = i * STRIDE * 2 / W, j * STRIDE * 2 / W
    ax = max(range(3), key=lambda a: abs(f.normal[a]))
    a, b = [k for k in range(3) if k != ax]
    for l in f.loops:
        l[uvl].uv = (ox + (l.vert.co[a] / 0.6 + 0.5) * s, oy + (l.vert.co[b] / 0.6 + 0.5) * s)
me = bpy.data.meshes.new("Crate"); bm.to_mesh(me); bm.free()
o = bpy.data.objects.new("Crate", me)
mt = bpy.data.materials.new("Wood"); mt.use_nodes = True
mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.5, 0.35, 0.2, 1)
o.data.materials.append(mt)
bpy.context.scene.collection.objects.link(o)
