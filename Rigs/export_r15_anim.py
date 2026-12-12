# Exports the animation on R15_Rigify.blend's "rig" to a Roblox KeyframeSequence (a Luau builder you run in Studio).
#   blender -b R15_Rigify.blend --enable-autoexec -P export_r15_anim.py -- <ActionName> <out_dir> [sample_fps=30]
# It reads the R15 blocks' world transforms each sampled frame, converts Blender -> Roblox axes, and solves every
# joint's Transform from the real R15 joint frames:  T = (Part0 * C0)^-1 * (Part1 * C1)
# so what plays in Roblox is exactly what the blocks do in Blender (rotations about the true R15 joints).
import bpy, sys, os, json
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:]
ACTION, OUTDIR = args[0], args[1]
SAMPLE_FPS = float(args[2]) if len(args) > 2 else 30.0
EASING = args[3] if len(args) > 3 else "Linear"          # Pose easing between sampled keys (Cubic for sparse keys)
LOOP = len(args) > 4 and args[4].lower() == "loop"
HERE = os.path.dirname(bpy.data.filepath)
REST = json.load(open(os.path.join(HERE, "r15_rest.json")))
scn = bpy.context.scene
rig = bpy.data.objects["rig"]
act = bpy.data.actions.get(ACTION)
if not act: raise SystemExit(f"no action named {ACTION}; actions: {[a.name for a in bpy.data.actions]}")
rig.animation_data_create(); rig.animation_data.action = act

A = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))          # Roblox -> Blender axes (orthonormal, det +1)
AT = A.transposed()
def to_roblox(mw):                                        # Blender world matrix -> Roblox 4x4 (rotation + position)
    r = AT @ mw.to_3x3() @ A
    p = AT @ mw.translation
    m = r.to_4x4(); m.translation = p
    return m
def tr(v):
    m = Matrix.Identity(4); m.translation = Vector(v); return m

start, end = int(act.frame_range[0]), int(act.frame_range[1])
step = max(1, round(scn.render.fps / SAMPLE_FPS))
frames = list(range(start, end + 1, step))
if frames[-1] != end: frames.append(end)
keys = []
for f in frames:
    scn.frame_set(f)
    W = {n: to_roblox(bpy.data.objects[n].matrix_world) for n in REST["parts"]}
    poses = {}
    for j in REST["joints"]:
        T = (W[j["part0"]] @ tr(j["c0"])).inverted() @ (W[j["part1"]] @ tr(j["c1"]))
        r = T.to_3x3()
        # Roblox joints only ROTATE about fixed pivots. The default R15 part positions disagree with their
        # attachments by up to ~0.08 studs, which shows up as a constant translation here: drop it. Only the
        # Root joint (hips) may move, measured relative to its rest offset.
        if j["name"] == "Root":
            p0, p1 = REST["parts"][j["part0"]]["pos"], REST["parts"][j["part1"]]["pos"]
            rest_t = Vector([p1[i] + j["c1"][i] - p0[i] - j["c0"][i] for i in range(3)])
            p = T.translation - rest_t
        else:
            p = Vector((0, 0, 0))
        c = [round(p.x, 4), round(p.y, 4), round(p.z, 4)] + [round(r[i][k], 4) for i in range(3) for k in range(3)]
        if max(abs(v - w) for v, w in zip(c, [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1])) > 2e-4:   # identity = rest, omit
            poses[j["part1"]] = [0 if v == 0 else v for v in c]
    keys.append({"time": round((f - start) / scn.render.fps, 4), "poses": poses})

os.makedirs(OUTDIR, exist_ok=True)
json.dump({"name": ACTION, "keys": keys}, open(os.path.join(OUTDIR, ACTION + ".json"), "w"))
# Luau builder: ReplicatedStorage.CustomAnims.<name> KeyframeSequence, Poses nested by the R15 joint tree
children = {}
for j in REST["joints"]: children.setdefault(j["part0"], []).append(j["part1"])
CHILDREN_LUA = "{" + ", ".join('["%s"] = {%s}' % (p, ", ".join('"%s"' % c for c in cs)) for p, cs in children.items()) + "}"
lines = [f'-- {ACTION}: exported from R15_Rigify.blend ({len(keys)} keyframes)',
         'local folder = game.ReplicatedStorage:FindFirstChild("CustomAnims") or Instance.new("Folder")',
         'folder.Name = "CustomAnims"; folder.Parent = game.ReplicatedStorage',
         f'local old = folder:FindFirstChild("{ACTION}"); if old then old:Destroy() end',
         'local kfs = Instance.new("KeyframeSequence"); kfs.Name = "' + ACTION + '"; kfs.Loop = ' + ("true" if LOOP else "false") + '; kfs.Priority = Enum.AnimationPriority.Action',
         'local function pose(parent, name, c)',
         '\tlocal p = Instance.new("Pose"); p.Name = name; p.Weight = 1',
         '\tp.EasingStyle = Enum.PoseEasingStyle.' + EASING + '; p.EasingDirection = Enum.PoseEasingDirection.InOut',
         '\tif c then p.CFrame = CFrame.new(table.unpack(c)) end',
         '\tp.Parent = parent; return p',
         'end',
         'local K = {']
for k in keys:
    body = ", ".join(f'{n}={{{",".join(str(v) for v in c)}}}' for n, c in k["poses"].items())
    lines.append(f'\t{{{k["time"]}, {{{body}}}}},')
lines += ['}',
          'for _, k in ipairs(K) do',
          '\tlocal kf = Instance.new("Keyframe"); kf.Time = k[1]',
          '\tlocal function build(parent, name)',
          '\t\tlocal p = pose(parent, name, k[2][name])',
          '\t\tfor _, child in ipairs((' + CHILDREN_LUA + ')[name] or {}) do build(p, child) end',
          '\tend',
          '\tbuild(kf, "HumanoidRootPart")',
          '\tkf.Parent = kfs',
          'end',
          'kfs.Parent = folder',
          f'return "built {ACTION}: " .. #kfs:GetKeyframes() .. " keyframes, " .. kfs:GetKeyframes()[#kfs:GetKeyframes()].Time .. " s"']
open(os.path.join(OUTDIR, ACTION + ".lua"), "w").write("\n".join(lines))
print("EXPORTED", ACTION, len(keys), "keys ->", os.path.join(OUTDIR, ACTION + ".lua"))
