"""blender -b ShockRam_game.blend -P rig_shockram.py
Splits latches / hose couplings, builds an armature per hand with a CTRL bone, tests poses, exports GLBs + rig_data.json, saves ShockRam_rigged.blend"""
import bpy, bmesh, math, json, os
from mathutils import Vector as V, Matrix as M
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); S = bpy.context.scene; VL = bpy.context.view_layer
W, FY, HY, DY, YW, EL, DA = .76, .40, .60, .60, 1.10, .02, .64; WR = EL - (YW + 1.75) * FY
def fit(p): return V((1.5 + p[2] * W, WR - (p[1] - YW) * (FY if p[1] < YW else HY), p[0] * W))
def b(r): return V((r[0], -r[2], r[1]))
def rb(v): return [v.x, v.z, -v.y]
JS = json.load(open(os.path.join(HERE, "export", "joints_r15.json")))
VL.update()
# ---------------------------------------------------------------- split, right hand only; the left is mirrored again
for o in [o for o in S.objects if o.type == "MESH" and o.name.startswith("L_")]: bpy.data.objects.remove(o)
OB = {o.name[2:]: o for o in S.objects if o.type == "MESH" and o.name.startswith("R_")}
def split(o, key):
    """key(centre) -> new piece name or None (stay)"""
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table(); seen = set(); groups = {}
    for v in bm.verts:
        if v in seen: continue
        st, isl = [v], []
        seen.add(v)
        while st:
            a = st.pop(); isl.append(a)
            for e in a.link_edges:
                c = e.other_vert(a)
                if c not in seen: seen.add(c); st.append(c)
        c = sum((o.matrix_world @ x.co for x in isl), V()) / len(isl)
        groups.setdefault(key(c, len(isl)), set()).update(x.index for x in isl)
    for k, idx in groups.items():
        if k is None: continue
        q = o.copy(); q.data = o.data.copy(); S.collection.objects.link(q); q.name = q.data.name = "R_" + k; OB[k] = q
        b2 = bmesh.new(); b2.from_mesh(q.data); b2.verts.ensure_lookup_table()
        bmesh.ops.delete(b2, geom=[x for x in b2.verts if x.index not in idx], context="VERTS"); b2.to_mesh(q.data); b2.free()
    bmesh.ops.delete(bm, geom=[x for x in bm.verts if any(k is not None and x.index in i for k, i in groups.items())], context="VERTS")
    bm.to_mesh(o.data); left = len(bm.verts); bm.free(); return left
LY = {"LatchRear1": -1.05, "LatchRear2": -.62, "LatchCuff": .62}
zl = {k: b(fit((0, y, 0))).z for k, y in LY.items()}
split(OB["Latches"], lambda c, n: min(zl, key=lambda k: abs(zl[k] - c.z)))
bpy.data.objects.remove(OB.pop("Latches"))
capx = [b(fit((.72, -.06, s * .42))) for s in (-1, 1)]
split(OB["DrumMount"], lambda c, n: "HosePlugs" if n == 20 and min(abs(c.z - b(V((0, WR - ((DA - YW) * FY + (-.06 - DA) * DY), 0))).z) + 0, 9) < .06 and abs(c.y - b(V((0, 0, .72 * W))).y) < .12 else None)
assert "HosePlugs" in OB, "no plugs"
for n, o in OB.items():                                                             # origins back to the centre
    c = sum((V(x) for x in o.bound_box), V()) / 8; o.data.transform(M.Translation(-c)); o.matrix_world = o.matrix_world @ M.Translation(c)
VL.update()
LEFT = {}
for n, o in OB.items():
    q = o.copy(); q.data = o.data.copy(); q.data.transform(M.Scale(-1, 4, V((1, 0, 0)))); q.data.flip_normals()
    l = o.matrix_world.translation; q.matrix_world = M.Translation((-l.x, l.y, l.z)); q.name = q.data.name = "L_" + n; S.collection.objects.link(q); LEFT[n] = q
# ---------------------------------------------------------------- joints: name -> parent, kind, pivot, axis (Roblox space, right), rest limits
F = ("Index", "Middle", "Ring", "Little", "Thumb"); JT = {}
def jt(n, par, kind, piv, ax, lo=0, hi=0, pieces=None): JT[n] = dict(parent=par, kind=kind, pivot=list(piv), axis=list(ax), lo=lo, hi=hi, pieces=pieces if pieces is not None else [n])
jt("Forearm", None, "root", (1.5, .05064, 0), (1, 0, 0), pieces=["Sleeve", "Keel", "CoilCore", "HosePlugs"] + ["Coil%d" % k for k in range(1, 9)])
jt("Wrist", "Forearm", "ball", (1.5, WR, 0), (0, 0, 1), pieces=["Hand"])
for f in F:
    for k in (1, 2, 3):
        n = "%s_%d" % (f, k); jt(n, "Wrist" if k == 1 else "%s_%d" % (f, k - 1), "hinge", JS[n]["pivot"], JS[n]["axis"])
for s in ("ShellRear", "ShellCuff"):
    for t in "RL": jt(s + t, "Forearm", "hinge", JS[s + t + "_hinge"]["pivot"], JS[s + t + "_hinge"]["axis"], 0, 48)
for k, y in LY.items(): jt(k, "ShellCuffL" if k == "LatchCuff" else "ShellRearL", "hinge", fit((-.15, y, .82 if k == "LatchCuff" else .70)), (0, 1, 0), 0, 100)
jt("DrumMount", "ShellCuffR", "weld", JS["Drum"]["pivot"], (0, -1, 0))
jt("Drum", "DrumMount", "hinge", JS["Drum"]["pivot"], (0, -1, 0), 0, 360)
for k in (1, 2, 3): jt("Ram%d" % k, "Drum", "slide", rb(OB["Ram%d" % k].matrix_world.translation), (0, -1, 0), 0, JS["Rams"]["stroke"])
assert sorted(p for j in JT.values() for p in j["pieces"]) == sorted(OB), set(OB) ^ {p for j in JT.values() for p in j["pieces"]}
# finger angles added to the rest curl, degrees, for open (-1) and fist (+1)
OPEN = {f: (34, 42, 36) for f in F}; OPEN["Thumb"] = (4, 14, 14)
FIST = {f: (34, 42, 26) for f in F}; FIST["Thumb"] = (6, 16, 16)
fp = os.path.join(HERE, "fist_found.json")
if os.path.exists(fp): FIST = {k: tuple(v) for k, v in json.load(open(fp)).items()}
# ---------------------------------------------------------------- armatures
def mirror(v): return V((-v.x, v.y, v.z))
def axisL(v): return V((v.x, -v.y, -v.z))
RIGS = {}
PROPS = [("fist", 0, -1, 1)] + [(f.lower(), 0, -1, 1) for f in F] + [("ram", 0, 0, 1), ("ram1", 0, 0, 1), ("ram2", 0, 0, 1), ("ram3", 0, 0, 1), ("drum_spin", 0, -360, 360), ("open", 0, 0, 1), ("charge", 8, 0, 8)]
for tag, obs in (("R", OB), ("L", LEFT)):
    ad = bpy.data.armatures.new("ShockRam_Rig_" + tag); A = bpy.data.objects.new(ad.name, ad); S.collection.objects.link(A); VL.objects.active = A
    bpy.ops.object.select_all(action="DESELECT"); A.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
    for n, j in JT.items():
        e = ad.edit_bones.new(n); p, ax = b(j["pivot"]), b(j["axis"]).normalized()
        if tag == "L": p, ax = mirror(p), axisL(ax)
        if j["kind"] in ("hinge", "weld", "slide") and not n[:-2] in F:                   # bone lies along its axis
            d = V((0, 0, -1)) if (j["kind"] == "slide" and tag == "L") else ax
            e.head, e.tail = p, p + d * .22
        else:
            kids = [k for k, q in JT.items() if q["parent"] == n and k[:-2] == n[:-2]]
            t = b(JT[kids[0]]["pivot"]) if kids else None
            if t is not None and tag == "L": t = mirror(t)
            if t is None: t = p + ((e.parent.tail - e.parent.head).normalized() * .16 if False else V((0, 0, -.2)))
            if n.endswith("_3") and n[:-2] in F:
                q = ad.edit_bones[n[:-1] + "2"]; t = p + (p - q.head).normalized() * .14
            e.head, e.tail = p, t
            y = (e.tail - e.head).normalized(); x = (ax - y * ax.dot(y)).normalized(); e.align_roll(x.cross(y))
        if j["parent"]: e.parent = ad.edit_bones[j["parent"]]
    c = ad.edit_bones.new("CTRL"); p = V((2.6, 0, -.3)) if tag == "R" else V((-2.6, 0, -.3)); c.head, c.tail = p, p + V((0, 0, .5)); c.parent = ad.edit_bones["Forearm"]
    bpy.ops.object.mode_set(mode="POSE")
    C = A.pose.bones["CTRL"]
    for n, d, lo, hi in PROPS: C[n] = float(d); C.id_properties_ui(n).update(min=lo, max=hi, soft_min=lo, soft_max=hi)
    C.lock_location = C.lock_rotation = C.lock_scale = (True,) * 3
    def drv(pb, path, i, expr, vs):
        d = pb.driver_add(path, i).driver; d.type = "SCRIPTED"; d.expression = expr
        for v in vs:
            q = d.variables.new(); q.name = v; q.targets[0].id = A; q.targets[0].data_path = 'pose.bones["CTRL"]["%s"]' % v
    for n, j in JT.items():
        pb = A.pose.bones[n]; pb.rotation_mode = "XYZ"
        if n[:-2] in F:
            f, k = n[:-2], int(n[-1]) - 1; o_, c_ = math.radians(OPEN[f][k]), math.radians(FIST[f][k]); v = f.lower()
            if f == "Thumb": drv(pb, "rotation_euler", 0, "-(max(-1,min(1,max(fist+thumb,fist+index) if fist+index>0 else fist+thumb))*(%.5f if (max(fist+thumb,fist+index) if fist+index>0 else fist+thumb)>0 else %.5f))" % (c_, o_), ["fist", "index", "thumb"])
            else: drv(pb, "rotation_euler", 0, "-(max(-1,min(1,fist+%s))*(%.5f if fist+%s>0 else %.5f))" % (v, c_, v, o_), ["fist", v]); pb.lock_location = (True,) * 3; pb.lock_rotation = (True,) * 3
        elif n.startswith("Shell"): drv(pb, "rotation_euler", 1, "max(0,min(1,(open-.35)/.65))*%.5f" % math.radians(j["hi"]), ["open"])
        elif n.startswith("Latch"): drv(pb, "rotation_euler", 1, "max(0,min(1,open/.35))*%.5f" % math.radians(j["hi"]), ["open"])
        elif n == "Drum": drv(pb, "rotation_euler", 1, "(ram*60+drum_spin)*%.8f" % math.radians(1), ["ram", "drum_spin"])
        elif n.startswith("Ram"): drv(pb, "location", 1, "max(0,min(1,ram+%s))*%.5f" % (n.lower(), j["hi"]), ["ram", n.lower()])
        elif n == "Wrist":
            k = pb.constraints.new("LIMIT_ROTATION"); k.owner_space = "LOCAL"; k.use_transform_limit = True
            for c_, lo, hi in (("x", -10, 10), ("y", -10, 10), ("z", -10, 10)): setattr(k, "use_limit_" + c_, True); setattr(k, "min_" + c_, math.radians(lo)); setattr(k, "max_" + c_, math.radians(hi))
        if j["kind"] not in ("root", "ball"): pb.lock_scale = (True,) * 3
    bpy.ops.object.mode_set(mode="OBJECT"); RIGS[tag] = A; A.show_in_front = True
    for nm, names in (("Arm and wrist", ("Forearm", "Wrist", "CTRL")), ("Driven", [n for n in JT if n not in ("Forearm", "Wrist")])):
        col = ad.collections.new(nm)
        for n in names: col.assign(ad.bones[n])
    ad.collections["Driven"].is_visible = False
    VL.update()
    for n, j in JT.items():
        for pc in j["pieces"]:
            o = obs[pc]; mw = o.matrix_world.copy(); o.parent = A; o.parent_type = "BONE"; o.parent_bone = n; o.matrix_parent_inverse = (A.matrix_world @ A.pose.bones[n].matrix @ M.Translation((0, A.pose.bones[n].length, 0))).inverted()
            VL.update(); o.matrix_world = mw
            o.color = (1, 1, 1, 1)
            if pc.startswith("Coil") and pc != "CoilCore":
                d = o.driver_add("color", 0).driver; d.type = "SCRIPTED"; d.expression = "1.0 if charge>=%s else .04" % pc[4:]; q = d.variables.new(); q.name = "charge"; q.targets[0].id = A; q.targets[0].data_path = 'pose.bones["CTRL"]["charge"]'
VL.update()
# glow in the preview materials, dimmed per coil
for k in ("Arm", "Hand"):
    m = bpy.data.materials["ShockRam_" + k]; n, l = m.node_tree.nodes, m.node_tree.links; bs = n["Principled BSDF"]
    t = n.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(HERE, "textures", "ShockRam_%s_Emit.png" % k), check_existing=True); t.image.colorspace_settings.name = "Non-Color"
    mx = n.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.inputs["A"].default_value = (0, 0, 0, 1); mx.inputs["B"].default_value = (.16, .045, .95, 1); l.new(t.outputs[0], mx.inputs["Factor"]); l.new(mx.outputs["Result"], bs.inputs["Emission Color"])
    a = n.new("ShaderNodeObjectInfo"); sp = n.new("ShaderNodeSeparateColor"); l.new(a.outputs["Color"], sp.inputs[0]); mu = n.new("ShaderNodeMath"); mu.operation = "MULTIPLY"; mu.inputs[1].default_value = 2.6; l.new(sp.outputs[0], mu.inputs[0]); l.new(mu.outputs[0], bs.inputs["Emission Strength"])
# ---------------------------------------------------------------- tests
def pose(tag, wrist=(0, 0, 0), **kw):
    A = RIGS[tag]; C = A.pose.bones["CTRL"]
    for n, d, lo, hi in PROPS: C[n] = float(kw.get(n, d))
    A.pose.bones["Wrist"].rotation_euler = [math.radians(x) for x in wrist]; A.update_tag(); VL.update()
    dg = bpy.context.evaluated_depsgraph_get(); return {n: o.evaluated_get(dg).matrix_world.copy() for n, o in (OB if tag == "R" else LEFT).items()}
def overlaps(tag, mw):
    obs = OB if tag == "R" else LEFT; T = {}
    for n, o in obs.items(): T[n] = (BVHTree.FromPolygons([mw[n] @ v.co for v in o.data.vertices], [list(p.vertices) for p in o.data.polygons]))
    k = sorted(T); r = {}
    for i, a in enumerate(k):
        for c in k[i + 1:]:
            h = len(T[a].overlap(T[c]))
            if h: r[a, c] = h
    return r
REST = {t: {n: o.matrix_world.copy() for n, o in d.items()} for t, d in (("R", OB), ("L", LEFT))}
for t in "RL":
    mw = pose(t); e = max((mw[n].translation - REST[t][n].translation).length for n in mw); print("TEST", t, "rest error", round(e, 6))
base = overlaps("R", REST["R"])
def test(name, **kw):
    r = overlaps("R", pose("R", **kw)); new = {k: v for k, v in r.items() if k not in base}; print("TEST", name, new or "clean"); return new
if "search" in os.environ.get("SR", ""):
    import itertools
    A = RIGS["R"]; J_ = {n: M(A.pose.bones[n].matrix_basis) for n in JT}; names = [n for n in OB if n[:-2] in F] + ["Hand"]
    def fk(angles):
        out = {}
        W_ = {}
        for n, j in JT.items():
            if n[:-2] in F or n == "Wrist":
                bl = A.data.bones[n].matrix_local; R = bl @ M.Rotation(-math.radians(angles.get(n, 0)), 4, "X") @ bl.inverted()
                W_[n] = (W_[j["parent"]] if j["parent"] in W_ else M()) @ R
        for n in names: out[n] = W_["Wrist" if n == "Hand" else n] @ REST["R"][n]
        return out
    def hits(mw, sel):
        T = {n: BVHTree.FromPolygons([mw[n] @ v.co for v in OB[n].data.vertices], [list(p.vertices) for p in OB[n].data.polygons]) for n in sel}
        return sum(len(T[a].overlap(T[c])) for a, c in itertools.combinations(sorted(sel), 2) if (a, c) not in base)
    best = {}
    for f in F[:4]:
        sel = [f + "_%d" % k for k in (1, 2, 3)] + ["Hand"]; bb = (-1, None)
        for x in itertools.product(range(10, 45, 4), range(10, 55, 4), range(0, 40, 4)):
            if sum(x) <= bb[0]: continue
            if all(hits(fk({f + "_%d" % (k + 1): x[k] * t for k in range(3)}), sel) == 0 for t in (1, .8, .6, .4, .2)): bb = (sum(x), x)
        best[f] = bb[1]; print("TEST search", f, bb)
    m = [min(best[f][k] for f in F[:4]) for k in range(3)]; best = {f: best[f] for f in F[:4]}
    sel = names; bb = (-999, None); ang = {f + "_%d" % (k + 1): best[f][k] for f in F[:4] for k in range(3)}
    for x in itertools.product(range(-40, 12, 4), range(-20, 24, 8), range(-12, 24, 8)):
        sc = x[0] + .6 * x[1] + .6 * x[2]
        if sc <= bb[0]: continue
        if all(hits(fk({**{k: v * t for k, v in ang.items()}, **{"Thumb_%d" % (k + 1): x[k] * t for k in range(3)}}), sel) == 0 for t in (1, .75, .5, .25)): bb = (sc, x)
    best["Thumb"] = bb[1]; print("TEST search thumb", bb); json.dump(best, open(fp, "w")); raise SystemExit
for v in (-1, -.5, .25, .5, .75, 1): test("fist %s" % v, fist=v)
for v in (.15, .35, .6, 1): test("open %s" % v, open=v)
for v in (.25, .5, .75, 1): test("ram %s" % v, ram=v)
for v in (45, 90): test("spin %s" % v, drum_spin=v)
test("fist+ram", fist=1, ram=1)
for ax in range(3):
    for a in ((-10, 10), (-10, 10), (-10, -5))[ax]:
        w = [0, 0, 0]; w[ax] = a; test("wrist %s %+d" % ("XYZ"[ax], a), wrist=w)
for w in [(x, y, z) for x in (-10, 10) for y in (-10, 10) for z in (-10, 0)]: test("wrist %s + ram + fist" % (w,), wrist=w, ram=1, fist=1)
for f in F: test("only %s curl" % f, **{f.lower(): 1})
test("thumb out, others fist", fist=1, thumb=-1)
# mirror check: left pose = mirrored right pose
for kw in (dict(fist=1), dict(ram=1), dict(open=1), dict(fist=-1)):
    r, l = pose("R", **kw), pose("L", **kw); e = 0
    for n in r:
        for c in OB[n].bound_box:
            p = r[n] @ V(c); q = l[n] @ V((-c[0], c[1], c[2])); e = max(e, (V((-p.x, p.y, p.z)) - q).length)
    print("TEST mirror", kw, "max error", round(e, 6))
# ---------------------------------------------------------------- data for Roblox
cen = {n: rb(m.translation) for n, m in REST["R"].items()}
samp = {}
for nm, kw in (("fist", dict(fist=1)), ("flat", dict(fist=-1)), ("ram", dict(ram=1)), ("open", dict(open=1)), ("halfopen", dict(open=.5))):
    samp[nm] = dict(args=kw, R={n: rb(m.translation) for n, m in pose("R", **kw).items()}, L={n: rb(m.translation) for n, m in pose("L", **kw).items()})
pose("R"); pose("L")
json.dump(dict(joints=JT, centres=cen, open=OPEN, fist=FIST, samples=samp, lower_arm=[1.50001, -.22407, 0]), open(os.path.join(HERE, "export", "rig_data.json"), "w"), indent=1)
# ---------------------------------------------------------------- export (rest pose, unparented copies)
for t, d in (("R", OB), ("L", LEFT)):
    bpy.ops.object.select_all(action="DESELECT"); tmp = []
    for n, o in d.items():
        q = bpy.data.objects.new("tmp", o.data); S.collection.objects.link(q); q.matrix_world = REST[t][n]; q.select_set(True); tmp.append((q, o, o.name)); o.name = o.name + "_x"; q.name = tmp[-1][2]
    VL.objects.active = tmp[0][0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "export", "ShockRam_%s.glb" % t), export_format="GLB", use_selection=True, export_apply=True, export_yup=True, export_tangents=True)
    for q, o, n in tmp: bpy.data.objects.remove(q); o.name = n
    print("TEST export", t, len(d), "pieces", sum(sum(len(f.vertices) - 2 for f in o.data.polygons) for o in d.values()), "tris")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "ShockRam_rigged.blend"))
