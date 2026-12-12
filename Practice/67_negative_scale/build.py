# Practice 67: NEGATIVE SCALE and INSIDE-OUT MESHES. Mirroring a part by scaling it -1 is the classic way to make the
# left glove from the right one. Roblox culls back faces, so an inside-out mesh shows its INSIDE (you see through
# the near side to the far wall). Five ways to mirror an asymmetric part, then each is exported to GLB and
# re-imported (what Studio gets). Measured: signed volume (negative = inside-out), share of faces whose normal points
# away from the centre, after export.
import bpy, bmesh, os
from mathutils import Matrix

BUDGET = {"GloveL_fixed": 60}
OUT = os.path.join(os.path.dirname(bpy.path.abspath("//") or os.getcwd()), "")

def part(name):
    # asymmetric 'glove': a box with a thumb block on +X
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(0.3, 0.12, 0.35), verts=bm.verts)
    t = bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(0.1, 0.08, 0.12), verts=t["verts"])
    bmesh.ops.translate(bm, vec=(0.2, 0, 0.0), verts=t["verts"])
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    return o

def check(me, mat=Matrix()):
    bm = bmesh.new(); bm.from_mesh(me); bm.transform(mat)
    bm.normal_update()
    vol = bm.calc_volume(signed=True)
    inward = 0
    for f in bm.faces:
        c = f.calc_center_median()
        # each box face: compare with the centre of its own shell (two shells: main box, thumb)
        ctr = sum((v.co for v in f.verts[0].link_faces[0].verts), f.verts[0].co * 0) / 4
        shell = [v.co for v in bm.verts if (v.co - c).length < 0.6]
        cen = sum(shell, c * 0) / len(shell)
        inward += f.normal.dot(c - cen) < 0
    n = len(bm.faces); bm.free()
    return vol, inward / n

def select_only(o):
    for x in bpy.context.scene.objects:
        x.select_set(False)
    o.select_set(True); bpy.context.view_layer.objects.active = o

def roundtrip(o, tag):
    path = os.path.join(bpy.app.tempdir, tag + ".glb")
    select_only(o)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True)
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    imp = [x for x in bpy.data.objects if x not in before and x.type == "MESH"][0]
    r = check(imp.data, imp.matrix_world)
    det = imp.matrix_world.to_3x3().determinant()
    raw = check(imp.data)[0]        # the mesh DATA as stored in the file, no node transform
    bpy.data.objects.remove(imp)
    return r[0], r[1], det, raw

rows = []
a = part("A_scale_unapplied"); a.scale.x = -1
rows.append(("object scale -1, NOT applied", a))
b = part("B_scale_applied"); b.scale.x = -1; select_only(b); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
rows.append(("object scale -1, Apply Scale", b))
c = part("C_data_mirror")
bm = bmesh.new(); bm.from_mesh(c.data); bmesh.ops.scale(bm, vec=(-1, 1, 1), verts=bm.verts); bm.to_mesh(c.data); bm.free()
rows.append(("vertices scaled -1 in edit/bmesh", c))
d = part("GloveL_fixed")
bm = bmesh.new(); bm.from_mesh(d.data); bmesh.ops.scale(bm, vec=(-1, 1, 1), verts=bm.verts)
bmesh.ops.reverse_faces(bm, faces=bm.faces); bm.to_mesh(d.data); bm.free()
rows.append(("vertices scaled -1 + flip normals", d))
e = part("E_mirror_mod")
m = e.modifiers.new("M", "MIRROR"); m.use_axis[0] = True; m.use_bisect_axis[0] = False
dg = bpy.context.evaluated_depsgraph_get(); ev = bpy.data.meshes.new_from_object(e.evaluated_get(dg))
e.modifiers.clear(); e.data = ev
rows.append(("Mirror modifier (both sides kept)", e))

for label, o in rows:
    v0, i0 = check(o.data, o.matrix_world)
    v1, i1, det, raw = roundtrip(o, o.name)
    print("NEGSCALE %-34s | Blender object det %+.0f, mesh-data volume %+.4f | GLB: node det %+.0f, stored mesh volume %+.4f"
          % (label, o.matrix_world.to_3x3().determinant(), check(o.data)[0], det, raw))
for label, o in rows:
    if o.name != "GloveL_fixed":
        bpy.data.objects.remove(o)
