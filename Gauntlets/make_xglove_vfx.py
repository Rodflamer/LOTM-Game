# X-Gloves ability VFX meshes (2026-11-20). Rule: every effect = Roblox particles + Blender meshes.
#   blender -b --factory-startup -P make_xglove_vfx.py
# Unit-sized, scaled at runtime. Long axis +Y (forward), rings flat in the XY plane. A "Wrist" marker cube at the origin.
#   XBeam      - X-Burner: hollow cone, narrow at the palm, widening, with twisting flame ridges
#   FlameRing  - flat crown ring with flame tongues on the rim (impacts, Burning Axle blast, awaken shockwave)
#   FlameJet   - short flame cone ending in tongues (propulsion jets, the X-Burner's soft stabiliser flame, forehead flame)
#   IceCluster - jagged ice prisms radiating from a point (Zero Point Breakthrough freeze)
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(27)

def obj(name, bm, smooth=True, angle=50):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    for p in me.polygons: p.use_smooth = smooth
    if smooth:
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(angle))
    print(name, "tris", sum(len(p.vertices) - 2 for p in me.polygons))
    return o

def rings_to_faces(bm, rings, close_end=False):
    n = len(rings[0])
    for r0, r1 in zip(rings, rings[1:]):
        for i in range(n):
            j = (i + 1) % n; bm.faces.new((r0[i], r0[j], r1[j], r1[i]))
    if close_end:
        c = bm.verts.new(sum((v.co for v in rings[-1]), Vector()) / n)
        for i in range(n): bm.faces.new((rings[-1][i], rings[-1][(i + 1) % n], c))

def xbeam():
    bm = bmesh.new(); N, M = 36, 28; rings = []
    for k in range(M + 1):
        y = k / M
        base = 0.16 + 0.84 * (y ** 0.6)
        ring = []
        for i in range(N):
            a = 2 * math.pi * i / N
            r = base * (1 + 0.09 * math.sin(6 * a + 9 * y) + 0.05 * math.sin(13 * a - 17 * y))
            ring.append(bm.verts.new((r * math.cos(a), y, r * math.sin(a))))
        rings.append(ring)
    rings_to_faces(bm, rings)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("XBeam", bm)

def flame_ring():
    bm = bmesh.new(); N, T = 96, 12; outer, inner, top_o, top_i = [], [], [], []
    for i in range(N):
        a = 2 * math.pi * i / N
        ph = (i % (N // T)) / (N // T)                     # 0..1 across one tongue
        tongue = math.sin(math.pi * ph) ** 2.5
        ro = 0.82 + 0.28 * tongue + 0.02 * math.sin(a * 31)
        ri = 0.62
        sw = 0.12 * tongue * math.sin(math.pi * ph * 2)   # tongues curl sideways
        ao = a + sw
        outer.append(bm.verts.new((ro * math.cos(ao), ro * math.sin(ao), 0.0)))
        inner.append(bm.verts.new((ri * math.cos(a), ri * math.sin(a), 0.0)))
        top_o.append(bm.verts.new((ro * 0.97 * math.cos(ao), ro * 0.97 * math.sin(ao), 0.05)))
        top_i.append(bm.verts.new((ri * 1.02 * math.cos(a), ri * 1.02 * math.sin(a), 0.05)))
    for i in range(N):
        j = (i + 1) % N
        bm.faces.new((top_i[i], top_i[j], top_o[j], top_o[i]))       # top
        bm.faces.new((inner[i], outer[i], outer[j], inner[j]))       # bottom
        bm.faces.new((outer[i], top_o[i], top_o[j], outer[j]))       # rim
        bm.faces.new((inner[j], top_i[j], top_i[i], inner[i]))       # inner wall
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("FlameRing", bm, angle=60)

def flame_jet():
    bm = bmesh.new(); N, M, T = 32, 20, 8; rings = []
    for k in range(M + 1):
        y = k / M
        ring = []
        for i in range(N):
            a = 2 * math.pi * i / N
            ph = (i % (N // T)) / (N // T)
            tongue = math.sin(math.pi * ph) ** 2
            r = (0.3 + 0.7 * math.sin(math.pi * min(1, y * 1.15) * 0.5)) * (1 - y ** 3 * (0.85 - 0.6 * tongue))
            yy = y * (0.75 + 0.25 * tongue) if y > 0.6 else y          # tongues reach further
            tw = 0.35 * y * y                                          # twist toward the tip
            ring.append(bm.verts.new((r * 0.5 * math.cos(a + tw), yy, r * 0.5 * math.sin(a + tw))))
        rings.append(ring)
    rings_to_faces(bm, rings, close_end=True)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("FlameJet", bm)

def ice_cluster():
    bm = bmesh.new()
    def shard(base, d, length, r):
        d = d.normalized(); u = d.orthogonal().normalized(); v = d.cross(u)
        ring0 = [bm.verts.new(base + (u * math.cos(a) + v * math.sin(a)) * r) for a in [i * math.pi / 3 for i in range(6)]]
        ring1 = [bm.verts.new(base + d * length * 0.72 + (u * math.cos(a) + v * math.sin(a)) * r * 0.9) for a in [i * math.pi / 3 for i in range(6)]]
        tip = bm.verts.new(base + d * length)
        bm.faces.new(list(reversed(ring0)))
        for i in range(6):
            j = (i + 1) % 6
            bm.faces.new((ring0[i], ring0[j], ring1[j], ring1[i])); bm.faces.new((ring1[i], ring1[j], tip))
    shard(Vector((0, 0, 0)), Vector((0, 0, 1)), 1.0, 0.16)
    for k in range(9):
        a = k * 2 * math.pi / 9 + random.uniform(-0.2, 0.2)
        tilt = random.uniform(0.35, 0.8)
        d = Vector((math.cos(a) * tilt, math.sin(a) * tilt, 1.0))
        shard(Vector((math.cos(a) * 0.12, math.sin(a) * 0.12, 0)), d, random.uniform(0.45, 0.85), random.uniform(0.07, 0.12))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("IceCluster", bm, smooth=False)

def flame_plume():
    """Flamethrower plume for flight: thin at the palm, swelling, twisting, breaking into ragged tongues. +Z, length 1."""
    bm = bmesh.new(); N, M, T = 28, 30, 7; rings = []
    for k in range(M + 1):
        y = k / M
        ring = []
        for i in range(N):
            a = 2 * math.pi * i / N
            ph = (i % (N // T)) / (N // T); tongue = math.sin(math.pi * ph) ** 2
            body = 0.08 + 0.42 * math.sin(math.pi * min(1.0, y * 1.6) * 0.5)
            fray = 1 - max(0.0, (y - 0.7) / 0.3) ** 1.5 * (0.9 - 0.7 * tongue)
            r = body * fray * (1 + 0.12 * math.sin(5 * a + 14 * y) + 0.06 * math.sin(11 * a - 23 * y))
            yy = y * (0.85 + 0.15 * tongue) if y > 0.7 else y
            tw = 1.2 * y
            ring.append(bm.verts.new((r * math.cos(a + tw), yy, r * math.sin(a + tw))))
        rings.append(ring)
    rings_to_faces(bm, rings, close_end=True)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("FlamePlume", bm)

def flame_wing():
    """Three swept flame blades fanning from one root (shoulder flares while flying). Blades run along +Y, spread in X,
    thin in Z (ridge in the middle, edges thin - small parts are little blades too)."""
    bm = bmesh.new()
    for k, (ang, L, w) in enumerate(((-28, 0.75, 0.13), (0, 1.0, 0.16), (28, 0.8, 0.13))):
        a = math.radians(ang); M = 10; left, right, mid, midb = [], [], [], []
        for j in range(M + 1):
            t = j / M
            curve = 0.18 * t * t * (1 if ang >= 0 else -1) + 0.06 * math.sin(t * math.pi)
            cx, cy = math.sin(a) * t * L + curve, math.cos(a) * t * L
            hw = w * math.sin(math.pi * min(1, t * 1.3 + 0.05)) * (1 - t) ** 0.6
            nx, ny = math.cos(a), -math.sin(a)
            left.append(bm.verts.new((cx - nx * hw, cy - ny * hw, 0)))
            right.append(bm.verts.new((cx + nx * hw, cy + ny * hw, 0)))
            mid.append(bm.verts.new((cx, cy, 0.035 * (1 - t))))
            midb.append(bm.verts.new((cx, cy, -0.035 * (1 - t))))
        for j in range(M):
            bm.faces.new((left[j], left[j + 1], mid[j + 1], mid[j])); bm.faces.new((mid[j], mid[j + 1], right[j + 1], right[j]))
            bm.faces.new((midb[j], midb[j + 1], left[j + 1], left[j])); bm.faces.new((right[j], right[j + 1], midb[j + 1], midb[j]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("FlameWing", bm, angle=70)

def shock_cone():
    """Open shockwave cone: apex at the origin, opening along +Z to radius 1, rippled rim (punch impacts)."""
    bm = bmesh.new(); N, M = 40, 12; rings = []
    for k in range(1, M + 1):
        y = k / M
        r = y ** 0.8 * (1 + 0.06 * math.sin(y * 12))
        ring = []
        for i in range(N):
            a = 2 * math.pi * i / N
            rr = r * (1 + (0.12 * math.sin(8 * a) if k == M else 0))
            ring.append(bm.verts.new((rr * math.cos(a), y, rr * math.sin(a))))
        rings.append(ring)
    rings_to_faces(bm, rings)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("ShockCone", bm)

def bloom_orb():
    """Impact bloom (the reference short's white-hot flashes): a lumpy fireball sphere, radius 1, soft bumps so the
    neon edge isn't a perfect ball."""
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1.0)
    for v in bm.verts:
        n = v.co.normalized()
        bump = 0.09 * math.sin(5 * n.x + 2) * math.sin(4 * n.y + 1) + 0.06 * math.sin(9 * n.z + 3 * n.x)
        v.co = n * (1 + bump)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("BloomOrb", bm)

def arc_swoosh():
    """Golden crescent swoosh for punch impacts: a 160-degree ribbon of a ring (radius 1) lying in XZ, thick in the
    middle, tapering to points at both ends, with a slight ridge. The arc opens toward -Z (centre at +Z end)."""
    bm = bmesh.new(); N = 40; outer, inner, top, bot = [], [], [], []
    for i in range(N + 1):
        t = i / N
        a = math.radians(-80 + 160 * t)
        w = 0.22 * math.sin(math.pi * t) ** 0.8          # width tapers to points
        h = 0.04 * math.sin(math.pi * t)
        c, s_ = math.sin(a), math.cos(a)
        outer.append(bm.verts.new(((1 + w * 0.5) * c, 0, (1 + w * 0.5) * s_)))
        inner.append(bm.verts.new(((1 - w * 0.5) * c, 0, (1 - w * 0.5) * s_)))
        top.append(bm.verts.new((c, h, s_)))
        bot.append(bm.verts.new((c, -h, s_)))
    for i in range(N):
        j = i + 1
        bm.faces.new((outer[i], outer[j], top[j], top[i])); bm.faces.new((top[i], top[j], inner[j], inner[i]))
        bm.faces.new((inner[i], inner[j], bot[j], bot[i])); bm.faces.new((bot[i], bot[j], outer[j], outer[i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("ArcSwoosh", bm, angle=70)

def flame_spiral():
    """Two flame ribbons twisting round the +Z axis (length 1, radius 0.5) - wraps a flaming fist, the X-Burner and the
    awakening pillar. Ribbons are thin blades (ridge + thin edges), widening then frayed at the end."""
    bm = bmesh.new(); M = 60
    for k in range(2):
        L, R, T = [], [], []
        for i in range(M + 1):
            t = i / M
            a = 2 * math.pi * (1.6 * t) + k * math.pi
            r = 0.5 * (0.35 + 0.65 * math.sin(math.pi * min(1, t * 1.3)) ** 0.7)
            c = Vector((r * math.cos(a), r * math.sin(a), t))
            tang = Vector((-math.sin(a), math.cos(a), 0.25)).normalized()
            w = 0.09 * math.sin(math.pi * t) ** 0.6
            L.append(bm.verts.new(c - Vector((0, 0, 1)) * w)); R.append(bm.verts.new(c + Vector((0, 0, 1)) * w))
            T.append(bm.verts.new(c * 1.0 + Vector((math.cos(a), math.sin(a), 0)) * 0.025))
        for i in range(M):
            j = i + 1
            bm.faces.new((L[i], L[j], T[j], T[i])); bm.faces.new((T[i], T[j], R[j], R[i]))
            bm.faces.new((R[i], R[j], L[j], L[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("FlameSpiral", bm, angle=70)

objs = [xbeam(), flame_ring(), flame_jet(), ice_cluster(), flame_plume(), flame_wing(), shock_cone(), bloom_orb(), arc_swoosh(), flame_spiral()]
me = bpy.data.meshes.new("Wrist"); b = bmesh.new(); bmesh.ops.create_cube(b, size=0.02); b.to_mesh(me); b.free()
w = bpy.data.objects.new("Wrist", me); bpy.context.scene.collection.objects.link(w)
# spread them out so they don't overlap in the import, offsets recorded relative to the marker in Studio
for i, o in enumerate(objs): o.location.x = 3 * (i + 1)
bpy.ops.object.select_all(action='DESELECT')
for o in objs + [w]: o.select_set(True)
bpy.context.view_layer.objects.active = w
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "XGloveVFX_roblox.glb"), export_format='GLB', use_selection=True, export_apply=True, export_image_format='NONE')

# preview render: neon-ish emission
sc = bpy.context.scene
for o, col in zip(objs, ((1, 0.45, 0.08), (1, 0.55, 0.1), (1, 0.7, 0.2), (0.6, 0.85, 1.0), (1, 0.5, 0.1), (1, 0.6, 0.15), (1, 0.8, 0.5), (1, 0.95, 0.8), (1, 0.8, 0.25), (1, 0.55, 0.12))):
    m = bpy.data.materials.new(o.name); m.use_nodes = True; bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = col + (1,); bsdf.inputs["Emission Color"].default_value = col + (1,)
    bsdf.inputs["Emission Strength"].default_value = 0.0 if o.name == "IceCluster" else 2.0
    if o.name == "IceCluster": bsdf.inputs["Roughness"].default_value = 0.1; bsdf.inputs["Transmission Weight"].default_value = 0.6
    o.data.materials.append(m)
objs[0].rotation_euler.x = 0; objs[1].rotation_euler.x = math.radians(70)
sc.render.engine = 'CYCLES'; sc.cycles.samples = 32; sc.view_settings.view_transform = 'Standard'
sc.render.resolution_x, sc.render.resolution_y = 3000, 700
wd = bpy.data.worlds.new("W"); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes["Background"].inputs["Color"].default_value = (0.05, 0.05, 0.07, 1)
ld = bpy.data.lights.new("K", 'AREA'); ld.energy = 900; ld.size = 6; lo = bpy.data.objects.new("K", ld); lo.location = (7, -6, 6); sc.collection.objects.link(lo)
lo.location = (12, -8, 8); lo.rotation_euler = (Vector((12, 0, 0)) - lo.location).to_track_quat('-Z', 'Y').to_euler()
cd = bpy.data.cameras.new("C"); cam = bpy.data.objects.new("C", cd); sc.collection.objects.link(cam); sc.camera = cam
for o in objs[4:]: o.rotation_euler.x = math.radians(-60)
cam.location = (16, -18, 8); cam.rotation_euler = (Vector((16, 0.4, 0.3)) - cam.location).to_track_quat('-Z', 'Y').to_euler(); cd.lens = 30
sc.render.filepath = os.path.join(HERE, "xglove_vfx_meshes.png"); bpy.ops.render.render(write_still=True)
print("done")
