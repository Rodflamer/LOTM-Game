"""3D fire meshes (2026-11-21) for the X-Gloves: real flame geometry, animated in Roblox like the ice stomp formation.
Reference: the user's stylised Unreal fire (white-hot core, thin curling orange edges, curled flame bits breaking away)
and a toon fire blob (glowing core, detached drops). All shapes are original, generated here.
Objects (origin at the BASE of each flame, +Z up in Blender = +Y in Roblox):
  FireBodyA, FireBodyB  lumpy flame with 4-5 twisting tongues (nested in Roblox as orange shell / yellow / white core)
  FireLick              one thin curved tongue (the licks that rise, stretch and die)
  FireCurl              a curled flame petal / shard (the bits that break away and tumble up)
  FireDrop              a small teardrop (detached drops)
Run: blender -b --factory-startup -P make_fire3d.py   -> fire3d.glb + fire3d_preview.png
"""
import bpy, bmesh, math, random, os
from mathutils import Vector, noise

OUT = os.path.dirname(os.path.abspath(__file__))
random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)


def new_obj(name, bm):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    for p in me.polygons:
        p.use_smooth = True
    return ob


def tube(bm, height, bend, phase, rad0, ox, oy, z0, wob=0.08, segs=18, ring_n=12):
    """a tapered curved tongue (round base, sharp tip) added to bm"""
    rings = []
    for i in range(segs + 1):
        t = i / segs
        c = Vector((ox + bend * math.sin(t * 2.6 + phase) * t + wob * math.sin(t * 7 + phase * 2),
                    oy + bend * 0.5 * math.cos(t * 2.2 + phase) * t, z0 + t * height))
        rad = rad0 * (math.sin(min(t * 2.2, 1) * math.pi / 2) ** 0.4) * (1 - t) ** 1.25 + 0.002
        ring = [bm.verts.new(c + Vector((math.cos(k / ring_n * 6.2832) * rad, math.sin(k / ring_n * 6.2832) * rad * 0.8, 0)))
                for k in range(ring_n)]
        rings.append(ring)
    for i in range(segs):
        for k in range(ring_n):
            bm.faces.new((rings[i][k], rings[i][(k + 1) % ring_n], rings[i + 1][(k + 1) % ring_n], rings[i + 1][k]))
    bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])


def flame_body(name, tongues, seed, height=2.6):
    """a rounded bulb at the base with several curving tongues climbing out of it (overlapping solids)"""
    rnd = random.Random(seed)
    bm = bmesh.new()
    sph = bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=16, radius=0.62)
    for v in sph["verts"]:
        v.co.z = v.co.z * 0.85 + 0.55
        n = noise.noise(v.co * 2.2 + Vector((seed, seed * 2, 0)))
        v.co.x *= 1 + 0.1 * n; v.co.y *= 1 + 0.1 * n
    # the main central tongue + a ring of side tongues of different heights, leaning out and curling
    tube(bm, height, 0.25, rnd.uniform(0, 6), 0.5, 0, 0, 0.35)
    for i in range(tongues):
        a = i / tongues * 6.2832 + rnd.uniform(-0.4, 0.4)
        r = 0.28
        tube(bm, height * rnd.uniform(0.45, 0.8), rnd.uniform(0.25, 0.5) * rnd.choice([-1, 1]), a,
             rnd.uniform(0.28, 0.4), math.cos(a) * r, math.sin(a) * r, rnd.uniform(0.3, 0.6))
    return new_obj(name, bm)


def lick(name):
    """one thin tongue: a tapered tube bent into an S curve, round base, sharp tip"""
    bm = bmesh.new()
    segs, ring_n = 18, 10
    rings = []
    for i in range(segs + 1):
        t = i / segs
        c = Vector((0.35 * math.sin(t * 3.2) * t, 0.08 * math.sin(t * 5), t * 2.2))
        rad = 0.32 * (math.sin(min(t * 1.6, 1) * math.pi / 2) ** 0.5) * (1 - t) ** 1.1 + 0.002
        ring = []
        for k in range(ring_n):
            a = k / ring_n * math.pi * 2
            ring.append(bm.verts.new(c + Vector((math.cos(a) * rad * 0.65, math.sin(a) * rad, 0))))
        rings.append(ring)
    for i in range(segs):
        for k in range(ring_n):
            a, b = rings[i][k], rings[i][(k + 1) % ring_n]
            c, d = rings[i + 1][(k + 1) % ring_n], rings[i + 1][k]
            bm.faces.new((a, b, c, d))
    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    return new_obj(name, bm)


def curl(name):
    """a curled flame petal: a thin sheet with thickness, bent into a hook with a pointed tip"""
    bm = bmesh.new()
    nu, nv = 14, 6
    grid = []
    for i in range(nu + 1):
        u = i / nu
        ang = u * 2.4                      # how far the hook curls
        R = 0.6 * (1 - 0.4 * u)
        cx, cz = math.sin(ang) * R, (1 - math.cos(ang)) * R + u * 0.6
        w = 0.35 * math.sin(min(u * 1.3, 1) * math.pi) ** 0.6 * (1 - u) ** 0.4 + 0.003
        row = []
        for j in range(nv + 1):
            s = (j / nv - 0.5) * 2
            row.append(Vector((cx, s * w, cz + 0.05 * s * s)))
        grid.append(row)
    top = [[bm.verts.new(p + Vector((0, 0, 0.025))) for p in row] for row in grid]
    bot = [[bm.verts.new(p - Vector((0, 0, 0.025))) for p in row] for row in grid]
    for i in range(nu):
        for j in range(nv):
            bm.faces.new((top[i][j], top[i + 1][j], top[i + 1][j + 1], top[i][j + 1]))
            bm.faces.new((bot[i][j + 1], bot[i + 1][j + 1], bot[i + 1][j], bot[i][j]))
    for i in range(nu):
        bm.faces.new((top[i][0], bot[i][0], bot[i + 1][0], top[i + 1][0]))
        bm.faces.new((top[i + 1][nv], bot[i + 1][nv], bot[i][nv], top[i][nv]))
    for j in range(nv):
        bm.faces.new((top[0][j + 1], bot[0][j + 1], bot[0][j], top[0][j]))
        bm.faces.new((top[nu][j], bot[nu][j], bot[nu][j + 1], top[nu][j + 1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return new_obj(name, bm)


def drop(name):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=12, radius=0.5)
    for v in bm.verts:
        h = (v.co.z + 0.5)
        k = 1 - 0.85 * max(0, h - 0.5) * 2
        v.co.x *= k; v.co.y *= k
        v.co.z = v.co.z * (1 + 0.9 * max(0, h - 0.5))
        v.co.z += 0.5
    return new_obj(name, bm)


objs = [flame_body("FireBodyA", 4, 1, 2.6), flame_body("FireBodyB", 5, 2, 2.9),
        lick("FireLick"), curl("FireCurl"), drop("FireDrop")]
for o in objs:
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.shade_smooth()
    o.select_set(False)
    print(o.name, len(o.data.polygons), "faces", tuple(round(d, 2) for d in o.dimensions))

# export
for o in objs: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "fire3d.glb"), export_format="GLB", use_selection=True,
                          export_apply=True, export_yup=True)

# preview: nested body (orange / yellow / white emission) + the parts laid out
def mat(name, col, strength):
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    e = nt.nodes.new("ShaderNodeEmission"); e.inputs[0].default_value = col; e.inputs[1].default_value = strength
    o = nt.nodes.new("ShaderNodeOutputMaterial"); nt.links.new(e.outputs[0], o.inputs[0])
    return m
M = {"o": mat("o", (1, 0.25, 0.02, 1), 3), "y": mat("y", (1, 0.7, 0.15, 1), 4), "w": mat("w", (1, 0.97, 0.85, 1), 6)}
def show(src, loc, scale, m, rot=0):
    o = src.copy(); o.data = src.data.copy(); bpy.context.scene.collection.objects.link(o)
    o.location = loc; o.scale = (scale,) * 3; o.rotation_euler = (0, 0, rot); o.data.materials.append(M[m])
A, B, L, C, D = objs
show(A, (0, 0, 0), 1.0, "o"); show(B, (0, 0, 0.02), 0.72, "y", 0.7); show(A, (0, 0, 0.05), 0.42, "w", 1.9)
show(B, (3.2, 0, 0), 1.0, "o"); show(L, (5.6, 0, 0), 1.0, "y"); show(C, (7.2, 0, 0.5), 1.4, "o"); show(D, (8.8, 0, 0.3), 1.2, "w")
for o in objs: o.hide_render = True
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"
try:
    sc.eevee.use_bloom = True
except Exception:
    pass
w = bpy.data.worlds.new("w"); w.color = (0.02, 0.02, 0.025); sc.world = w
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam)
cam.location = (4.4, -11, 2.2); cam.rotation_euler = (math.radians(85), 0, 0); sc.camera = cam
cam.data.lens = 30
sc.render.resolution_x, sc.render.resolution_y = 1400, 600
sc.render.filepath = os.path.join(OUT, "fire3d_preview.png")
bpy.ops.render.render(write_still=True)
print("done")
