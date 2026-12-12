# Ember Crystal fire (2026-11-21, X-Gloves Phase 3 style 3): faceted "flame crystals" built like the Ice Stomp blades.
# Each shard = a bent, twisting 6-sided prism that bulges then tapers to a sharp tip (a flame tongue cut from crystal).
# Flat shaded, sharp facets. UVs: each side of the prism -> one tone column of fire_crystal_color.png (u), height -> v.
# Run:  blender -b -P make_fire_crystal.py
import bpy, bmesh, math, os, json
from mathutils import Vector, Matrix

OUT = os.path.dirname(os.path.abspath(__file__))
SIDES = 6
RINGS = [0.0, 0.12, 0.3, 0.5, 0.68, 0.84, 1.0]

for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)

def shard(name, H, r0, bend, curl, twist, bulge, sidesK):
    """H height, r0 base radius, bend = lean at the tip, curl = hook of the last 30 %, twist (rad) over the height."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    rings = []
    for t in RINGS:
        # profile: bulge low, then a sharp taper (tip collapses to a point)
        prof = (1 + bulge * math.sin(math.pi * min(1, t / 0.55)) * (1 - t)) * (1 - t) ** 0.85
        r = r0 * prof
        # spine: lean grows with t^2, the hook bends the tip back over in the last part
        x = bend * H * t * t + curl * H * max(0, t - 0.7) ** 2 * 6
        z = 0.15 * bend * H * math.sin(t * math.pi)
        y = H * t - curl * H * max(0, t - 0.75) ** 2 * 2
        ang0 = twist * t
        ring = []
        if t >= 1.0:
            ring = [bm.verts.new((x, z, y))]          # Blender is Z-up: height goes on Z
        else:
            for j in range(SIDES):
                a = ang0 + j / SIDES * math.tau
                rr = r * sidesK[j % len(sidesK)]
                ring.append(bm.verts.new((x + math.cos(a) * rr, z + math.sin(a) * rr, y)))
        rings.append((t, ring))
    for k in range(len(rings) - 1):
        t0, a = rings[k]; t1, b = rings[k + 1]
        for j in range(SIDES):
            u0, u1 = j / SIDES + 0.01, (j + 1) / SIDES - 0.01
            if len(b) == 1:
                f = bm.faces.new((a[j], a[(j + 1) % SIDES], b[0]))
                coords = [(u0, t0), (u1, t0), ((u0 + u1) / 2, t1)]
            else:
                f = bm.faces.new((a[j], a[(j + 1) % SIDES], b[(j + 1) % SIDES], b[j]))
                coords = [(u0, t0), (u1, t0), (u1, t1), (u0, t1)]
            for loop, c in zip(f.loops, coords): loop[uv].uv = c
    cap = bm.faces.new(list(reversed(rings[0][1])))
    for loop in cap.loops: loop[uv].uv = (0.5, 0.01)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    return ob

specs = {
    # name: H, r0, bend, curl, twist, bulge, per-side radius pattern (irregular = crystalline)
    "FlameShardA": (4.0, 0.42, 0.22, 0.0, 0.9, 0.35, [1.0, 0.82, 0.95, 0.78, 1.0, 0.86]),   # tall leaning tongue
    "FlameShardB": (2.6, 0.5, 0.12, 0.0, 0.5, 0.45, [1.0, 0.9, 0.8, 1.0, 0.88, 0.8]),        # short and fat
    "FlameShardC": (3.6, 0.4, 0.18, 0.09, 1.3, 0.3, [0.95, 0.8, 1.0, 0.84, 0.9, 1.0]),       # hooked tip
    "FlameShardD": (1.8, 0.28, 0.25, 0.0, 0.7, 0.25, [1.0, 0.8, 0.92, 0.85, 1.0, 0.8]),      # small sliver
}
man = {}
xo = 0
for name, s in specs.items():
    ob = shard(name, *s)
    ob.location = (xo, 0, 0); xo += 2.0
    bb = [ob.matrix_world @ Vector(c) for c in ob.bound_box]
    man[name] = {"min": [min(v[i] for v in bb) for i in range(3)], "max": [max(v[i] for v in bb) for i in range(3)], "tris": sum(len(p.vertices) - 2 for p in ob.data.polygons)}
bpy.ops.object.select_all(action="SELECT")
path = os.path.join(OUT, "FireCrystal.glb")
bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True)
json.dump(man, open(os.path.join(OUT, "fire_crystal.json"), "w"), indent=1)
print("EXPORTED", path, man)
