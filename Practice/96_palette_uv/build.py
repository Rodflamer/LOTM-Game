# Practice 96: FLAT-COLOUR LOW-POLY PROPS, how to colour them. A mushroom (stem, red cap, white spots, tan gills) in
# 4 colours. Ways to give it colour, compared on GPU vertex count (unique position + normal + UV, 52a) and on how many
# texture pixels are needed:
#   none        one colour, no UV (the floor: what the shape alone costs)
#   palette     every face's UVs COLLAPSED onto one point in its colour's swatch of a tiny palette texture
#   unwrap      a normal smart-project unwrap + a painted texture (seams everywhere)
#   parts       one MeshPart per colour (Roblox Color per part): the vertex total of all parts, and draw calls
# each under smooth and flat shading.
import bpy, bmesh, math

BUDGET = {"Mushroom_palette": 200}
SW = {0: (0.125, 0.5), 1: (0.375, 0.5), 2: (0.625, 0.5), 3: (0.875, 0.5)}   # 4x1 swatches of a 4x1 px texture

def mushroom():
    bm = bmesh.new()
    st = bmesh.ops.create_cone(bm, cap_ends=True, segments=8, radius1=0.12, radius2=0.09, depth=0.56)["verts"]
    bmesh.ops.translate(bm, vec=(0, 0, 0.28), verts=st)   # top cap sits 0.06 inside the cap shell (hidden, but no coplanar double with the gills)
    bmesh.ops.poke(bm, faces=[f for f in bm.faces if len(f.verts) > 4])   # closed stem: 8-gon caps -> fans
    for f in bm.faces:
        f.material_index = 0
    cap = bmesh.new()
    bmesh.ops.create_uvsphere(cap, u_segments=12, v_segments=8, radius=0.4)
    bmesh.ops.delete(cap, geom=[v for v in cap.verts if v.co.z < -1e-4], context="VERTS")
    edge = [e for e in cap.edges if e.is_boundary]
    fill = bmesh.ops.edgeloop_fill(cap, edges=edge)["faces"]
    bmesh.ops.poke(cap, faces=fill)
    bmesh.ops.scale(cap, vec=(1, 1, 0.6), verts=cap.verts)
    bmesh.ops.translate(cap, vec=(0, 0, 0.5), verts=cap.verts)
    for f in cap.faces:
        c = f.calc_center_median()
        if c.z < 0.5 + 1e-3:
            f.material_index = 3                      # gills underside
        else:
            f.material_index = 1
    # spots: 6 cap faces in the second ring from the bottom, every other one
    upper = sorted([f for f in cap.faces if f.material_index == 1], key=lambda f: f.calc_center_median().z)
    ring = upper[:12]
    for k, f in enumerate(sorted(ring, key=lambda f: math.atan2(f.calc_center_median().y, f.calc_center_median().x))):
        if k % 2 == 0:
            f.material_index = 2
    me = bpy.data.meshes.new("t"); cap.to_mesh(me); cap.free()
    bm.from_mesh(me); bpy.data.meshes.remove(me)
    return bm

def gpu_verts(me, use_uv=True):
    me.calc_loop_triangles()
    cn = me.corner_normals
    uv = me.uv_layers.active.data if (use_uv and me.uv_layers.active) else None
    keys = set()
    for l in me.loops:
        n = cn[l.index].vector
        k = (l.vertex_index, round(n.x, 3), round(n.y, 3), round(n.z, 3))
        if uv:
            k += (round(uv[l.index].uv.x, 4), round(uv[l.index].uv.y, 4))
        keys.add(k)
    return len(keys), len(me.loop_triangles)

def make(name, smooth, mode):
    bm = mushroom()
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons:
        p.use_smooth = smooth
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    if mode == "palette":
        uvl = me.uv_layers.new(name="UV")
        for p in me.polygons:
            for li in p.loop_indices:
                uvl.data[li].uv = SW[p.material_index]
    elif mode == "unwrap":
        me.uv_layers.new(name="UV")
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)
        bpy.ops.object.mode_set(mode="OBJECT")
        o.select_set(False)
    return o

for smooth in (True, False):
    sh = "smooth" if smooth else "flat"
    o = make("tmp", smooth, "none"); base, tris = gpu_verts(o.data, False)
    # parts: split by colour, sum vertices of each part
    bm = bmesh.new(); bm.from_mesh(o.data)
    parts = 0
    for m in range(4):
        b2 = bm.copy()
        bmesh.ops.delete(b2, geom=[f for f in b2.faces if f.material_index != m], context="FACES")
        me2 = bpy.data.meshes.new("p"); b2.to_mesh(me2); b2.free()
        for p in me2.polygons:
            p.use_smooth = smooth
        parts += gpu_verts(me2, False)[0]
        bpy.data.meshes.remove(me2)
    bm.free(); bpy.data.objects.remove(o)
    o = make("tmp", smooth, "palette"); pal = gpu_verts(o.data)[0]; bpy.data.objects.remove(o)
    o = make("tmp", smooth, "unwrap"); unw = gpu_verts(o.data)[0]; bpy.data.objects.remove(o)
    print("PALETTE %-6s tris %d | gpu verts: one colour %d | palette %d (+%d%%) | unwrap %d (+%d%%) | 4 parts %d (+%d%%, 4 draw calls)"
          % (sh, tris, base, pal, 100 * (pal - base) // base, unw, 100 * (unw - base) // base, parts, 100 * (parts - base) // base))

o = make("Mushroom_palette", True, "palette")
