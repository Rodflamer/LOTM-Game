# Authoring good animation in code, and checking its quality automatically

Researched 2026-11-30. Some sources could not be read: docs.blender.org returned 403, the Roblox animation/import page returned 404, and the CurveAnimation key-type pages were not reached. Lines under "Inferences" come from general practice and reasoning, not from the cited pages. Treat them as hypotheses to test.

## 1. Building KeyframeSequence / CurveAnimation by script in Roblox

### Takeaway
A script can build a KeyframeSequence (Keyframe > nested Pose per joint, with EasingStyle/EasingDirection per pose) or a CurveAnimation (Folder per joint holding Position Vector3Curve + Rotation RotationCurve/EulerRotationCurve). Either can be previewed without uploading: RegisterKeyframeSequence / RegisterAnimationClip return a temporary hash ContentId to put on an Animation. Permanent use still needs an upload.

### Cited Findings
- `KeyframeSequenceProvider:RegisterKeyframeSequence(kfs)` returns a ContentId to assign to `Animation.AnimationId`. The official sample is titled "Create temporary animation". `GetKeyframeSequenceAsync(assetId)` yields and fetches the KeyframeSequence of an existing animation asset (sample wraps it in pcall and iterates `GetKeyframes()`). `RegisterActiveKeyframeSequence` has the same signature, and the page does not explain how it differs. The class itself is marked **Deprecated**, but those three methods are not, and all need the "Animation" capability — [KeyframeSequenceProvider](https://create.roblox.com/docs/reference/engine/classes/KeyframeSequenceProvider)
- `AnimationClipProvider` methods: `GetAnimationClipAsync(assetId) -> AnimationClip` (yields), `GetAnimationsAsync(userId)`, `RegisterAnimationClip(clip) -> ContentId`, `RegisterActiveAnimationClip(clip) -> ContentId`, `GetClipEvaluatorAsync -> ClipEvaluator`. The page has no samples and does not explain ownership rules — [AnimationClipProvider](https://create.roblox.com/docs/reference/engine/classes/AnimationClipProvider)
- CurveAnimation is a subtype of AnimationClip (Length, Loop, Priority). Each joint is a `Folder` in a tree that mirrors the Motor6D/Bone hierarchy, holding `Position` (Vector3Curve) and `Rotation` (EulerRotationCurve or RotationCurve). Face animation goes in a Folder named after the FaceControls instance, with one FloatCurve per property. Partial hierarchies are allowed, and a root folder such as `UpperTorso` can match any matching sub-tree. `RegisterAnimationClip()` gives a temporary hash ID for local testing — [CurveAnimation](https://create.roblox.com/docs/reference/engine/classes/CurveAnimation.md)
- Pose: its CFrame is applied through `Motor6D.Transform`, and C0/C1 stay unchanged. The pose is matched to a part by **name**. Poses nest by joint hierarchy, and a pose's CFrame drives the motor joining its part to its parent part. In R15 the root is HumanoidRootPart, and the LowerTorso Pose drives the motor named "Root". Properties are EasingStyle, EasingDirection and Weight (MaskWeight is deprecated). Doc samples build a blank Keyframe by walking Motor6Ds from PrimaryPart and use `CubicV2`/`Out` — [Pose](https://create.roblox.com/docs/reference/engine/classes/Pose.md)
- PoseEasingStyle values: Linear (0, default), Constant (1), Elastic (2), Cubic (3, **deprecated**), Bounce (4), CubicV2 (5, recommended). The easing sets the curve used to reach the **next** pose — [PoseEasingStyle](https://create.roblox.com/docs/reference/engine/enums/PoseEasingStyle.md); [Pose](https://create.roblox.com/docs/reference/engine/classes/Pose.md)
- Common devforum pitfall: setting a Pose's CFrame to a part's *world* CFrame displays wrongly. It must be the motor-local offset, derived from C0/C1/Transform. The thread's code is unresolved — [devforum: static pose to keyframe](https://devforum.roblox.com/t/converting-a-r6-rig-models-static-pose-in-workspace-into-a-keyframe/2134261); see also [CFrame to animation translated incorrectly](https://devforum.roblox.com/t/cframe-to-animation-is-translated-incorrectly-sideways-etc/3020797)
- Playback means feeding Pose.CFrame into Motor6D.Transform — [devforum: Playing Keyframe Sequences](https://devforum.roblox.com/t/playing-keyframe-sequences/2521926)

### Inferences
- KeyframeSequence easing is a fixed per-pose preset (no custom tangents). The finest control on that path is to **bake densely**: a key every frame or every 2 frames at 30/60 fps with Linear easing, with the easing computed in Python/Luau. Sparse keys with CubicV2 ease-in-out make every move ease identically, which is the "robotic" tell.
- CurveAnimation curves hold per-channel keys. FloatCurveKey has Interpolation (Constant/Linear/Cubic) and Left/RightTangent in the engine API, so CurveAnimation is the route if custom tangents are wanted. Not verified this session (key-type page not read).
- Pose.CFrame = `C0:Inverse() * partOffset...`. The safe way is to pose a live rig by setting `Motor6D.Transform` and then read `motor.Transform` straight into the Pose, so no world-to-local math is ever written.
- `GetKeyframeSequenceAsync` on Roblox's default R15 animation ids (or any animation the place may load) is how real timing gets read, by dumping keyframe times and pose CFrames to JSON.

### Gaps
- Which assets `GetKeyframeSequenceAsync` / `GetAnimationClipAsync` may read (others' assets, catalog emotes) was not stated in the docs read.
- How long a registered hash ID lasts, and whether it works in live servers or only in Studio, is not documented on the pages read.

## 2. Blender bpy: keys, interpolation, export

### Takeaway
Every keyframe point in bpy has its own `interpolation` (CONSTANT, LINEAR, BEZIER, and Penner easings SINE…ELASTIC), `easing` (AUTO/EASE_IN/EASE_OUT/EASE_IN_OUT) and handle types. These give hand-tunable tangents, which are then baked for FBX export with Bake Animation on and leaf bones off, and imported through Animation Editor > Import > From FBX Animation onto an R15 rig.

### Cited Findings
- `Keyframe.interpolation` enum: CONSTANT, LINEAR, BEZIER, SINE, QUAD, CUBIC, QUART, QUINT, EXPO, CIRC, BACK, BOUNCE, ELASTIC. `easing`: AUTO, EASE_IN, EASE_OUT, EASE_IN_OUT. `handle_left_type`/`handle_right_type`: FREE, ALIGNED, VECTOR, AUTO, AUTO_CLAMPED (AUTO_CLAMPED = smooth, with direction changing only at keys, i.e. no overshoot between keys). Changing `co` also moves the handles — [Blender API Keyframe (2.93)](https://docs.blender.org/api/2.93/bpy.types.Keyframe.html) (current page returned 403, so check enum names on your version)
- Roblox FBX export from Blender: Apply Scalings = FBX Unit Scale, uncheck Add Leaf Bones, enable **Bake Animation** for keyframed animation, and make the timeline Start/End cover the whole clip. Import: R15 rig in workspace > Avatar > Clip Editor > select rig > ⋯ > Import > From FBX Animation. To get an asset id for an emote, convert to CurveAnimation and publish — [Export requirements](https://create.roblox.com/docs/art/modeling/export-requirements.md); [Emote export](https://create.roblox.com/docs/avatar/emotes/export.md)

### Inferences
- Rotation mode: author bone rotations in quaternion (or check Euler continuity) and convert to the Roblox CFrame per frame. The R15 Rigify rig in this repo already exports straight to KeyframeSequence (see memory r15-rigify-rig), so going through FBX is optional.
- F-curve modifiers (Noise for a subtle idle, Cycles for loops) are evaluated on export only when Bake Animation is on. A Cycles modifier with matching first and last keys gives a seamless loop.
- NLA strips let actions be stacked (base walk + additive arm swing) before baking. That is useful for layering procedural overlap on top of key poses.

### Gaps
- Retargeting tools (Rokoko, Auto-Rig Pro, built-in) were not researched due to the call budget.

## 3. Representing poses in data: libraries, mirroring, overlap, arcs, breakdowns, easing

### Takeaway
Store poses as named dicts of per-joint rotations (a pose library). Build motion from key poses plus breakdowns, then add overlap by time-offsetting child joints and/or running a spring-damper over the keyed curve. Hand-made feel comes from asymmetric, per-joint easing and timing, not from one global ease.

### Cited Findings
- Follow-through and overlapping action: different body parts move at different times, and appendages keep going and settle after the main action stops — [Wikipedia: Follow through and overlapping action](https://www.wikipedia.org/wiki/Follow_through_and_overlapping_action)
- Code approach: a spring-damper (spring pulls toward the target, damper resists) integrated per frame and applied to the output of keyed animation, so rotations do not snap — [Three.js procedural animation lesson](https://masterallarts.pages.dev/learn/threejs-from-zero/s3-05-procedural-animation/)
- Research on Blender automates overlap as a procedural F-Curve approach that combines **keyframe offsets with mass-spring-damper simulation** on F-curve data, which is non-destructive — [search summary, Blender F-curve overlap paper](https://ejournal.unidayan.ac.id/index.php/JIU/article/download/2678/420) (summary only, not read in full)
- Houdini KineFX secondary motion applies a Spring effect to a joint group, driven by world-space movement — [Houdini secondary motion](https://www.sidefx.com/docs/houdini/character/kinefx/secondarymotion.html). Toon Boom's spring node warns that the spring reacts to the whole parent chain and can cause unwanted results — [Toon Boom Dynamic Spring](https://docs.toonboom.com/help/harmony-24/premium/reference/node/constraint/dynamic-spring-node.html)
- Composable "follow" rigs for secondary motion layered on performed animation — [Willett et al. 2017, Princeton](https://gfx.cs.princeton.edu/pubs/Willett_2017_SMF/paper.pdf)

### Inferences (practical recipe for an agent)
- **Pose library:** `{"name": {"UpperTorso": [rx,ry,rz], ...}}` in degrees in joint-local space. To mirror, swap Left*/Right* keys and negate the Y and Z rotation (or whichever axes are not the sagittal-plane normal for the rig). Check this with a symmetric T-pose round trip.
- **Breakdowns / favouring:** do not lerp at 50%. Put the breakdown at 30-40% of the way in time but at 60-70% of the value (favouring the destination for a snap, or the source for a slow start). Add an arc offset by pushing the hand or the wrist's parent off the straight line in the breakdown.
- **Overlap by drag:** delay each child joint by 1-3 frames per level of hierarchy (torso, then upper arm, then lower arm, then hand) and slightly lower its amplitude, or run a critically/under-damped spring (ζ about 0.5-0.8) over the child channels. Hair, cloth and weapons get the most lag.
- **Easing:** use a custom cubic bezier per segment instead of the same CubicV2 everywhere. Attacks are a fast anticipation hold, a very short strike (2-4 frames), then a long ease-out settle with a small overshoot (5-10%). Baking densely gets around Roblox's fixed preset easings.
- **Asymmetry:** offset left and right limbs by a frame or two and vary amplitudes by 5-15% to avoid twinning.

### Gaps
- No primary source found with measured numbers for "good" overlap delays or favouring ratios. The numbers above are common animator rules of thumb.

## 4. Automatic quality checks

### Takeaway
The motion-generation literature gives concrete, computable metrics: foot skate (foot speed while in contact), skate ratio, contact consistency and jerk (peak / area under jerk). These map directly onto checks on joint world positions sampled per frame from Blender or from a Roblox rig.

### Cited Findings
- NVIDIA Kimodo benchmark definitions:
  - `foot_skate_from_height` = mean toe velocity on frames where toe height < **0.05 m** (m/s, lower is better).
  - `foot_skate_max_vel` = worst slip.
  - `foot_skate_ratio` = fraction of contact frames (toe < 0.05 m on this and the next frame) where toe speed > **0.2 m/s**, based on the GMD metric.
  - `foot_contact_consistency` = agreement with a heuristic detector (velocity < **0.15 m/s**, height < **0.10 m**).
  - Constraint errors are end-effector and keyframe distances.
  - Source: [Kimodo metrics](https://research.nvidia.com/labs/sil/projects/kimodo/docs/benchmark/metrics.html)
- Foot skating is commonly defined as average foot velocity during expected-contact frames. **Jerk** (the derivative of acceleration) is the smoothness indicator, using Peak Jerk and Area Under Jerk (AUJ) — [Motion Generation survey, arXiv 2507.05419](https://arxiv.org/pdf/2507.05419). AUJ sums the absolute difference between the motion's instantaneous jerk and the dataset's average jerk — [arXiv 2605.12778](https://arxiv.org/pdf/2605.12778)
- Distribution metrics (FMD/FID) can miss high-frequency jitter, and jitter can even inflate them, so jerk should be a core metric — [PhysDrift, arXiv 2606.19935](https://arxiv.org/pdf/2606.19935). FMD does not scale proportionally with foot-skating intensity — [Maiorca et al. MIG 2023](https://orbi.umons.ac.be/bitstream/20.500.12907/46745/1/mig23-7.pdf)
- There is no standardised metric for physical plausibility, and thresholds differ between papers — [Human Motion Generation survey, arXiv 2307.10894](https://arxiv.org/pdf/2307.10894)

### Inferences (checks to script; Roblox units: 1 stud ≈ 0.28 m, so scale the thresholds)
- **Pops:** per joint, flag frames where angular acceleration or jerk is more than about 4× that joint's median. Also flag quaternion sign flips (dot < 0 between neighbouring frames), which cause 360° spins.
- **Foot slide:** a foot is in contact when its height < ~0.2 stud and speed is low. Report its horizontal drift in studs over each contact span. For a walk, compare the planted-foot speed against the root speed.
- **Arcs:** for the hand, weapon tip and head, fit the path and measure curvature changes or "kinks" (angle between successive velocity vectors). Straight-line segments between keys show missing breakdowns.
- **Twinning:** correlation between left and right limb curves after mirroring and time-shifting. A peak correlation at zero lag above 0.95 means twinned.
- **Overshoot / settle:** check that the end pose is reached through an overshoot of a few percent and not a dead stop. Measure frames from the last key to velocity < ε.
- **Loop seam:** pose, velocity and acceleration at frame 0 against the last frame. Differences should be near 0.
- **Contact frames:** confirm the weapon or fist reaches the target position on the hit frame (end-effector constraint error, as in Kimodo).
- **Silhouette:** render an orthographic black silhouette per key pose and reject poses whose silhouette area or limb separation is low (limbs inside the torso outline).
- **Holds:** flag frames where every joint's velocity is ~0 for more than 6 frames (a dead hold) unless it is meant to be a "moving hold".

### Gaps
- No ready-made open tool was found that scores keyframed (non-mocap) game animation for the 12 principles. All of the above has to be scripted.

## 5. Learning from existing animations

### Takeaway
Real timing can be pulled into code. `GetKeyframeSequenceAsync` / `GetAnimationClipAsync` fetch the pose data of existing animation ids, which can be dumped to JSON for key times, amplitudes and easing. Open mocap (CMU) gives reference numbers for velocities and contact durations.

### Cited Findings
- GetKeyframeSequenceAsync sample: fetch `rbxassetid://507771019` and print each keyframe's Time — [KeyframeSequenceProvider](https://create.roblox.com/docs/reference/engine/classes/KeyframeSequenceProvider)
- GetAnimationClipAsync returns an AnimationClip (KeyframeSequence or CurveAnimation) for a ContentId — [AnimationClipProvider](https://create.roblox.com/docs/reference/engine/classes/AnimationClipProvider)
- A community project converts game-asset FBX animations to SMPL to build a combat-motion dataset and trains MotionGPT/MLD/MDM on it — [AnimationGPT (GitHub)](https://github.com/fyyakaxyy/AnimationGPT)

### Inferences
- Dump Roblox's default R15 Animate script anims (walk/run/idle/jump/fall) and some catalog emotes. Record keys per second, the share of Constant vs CubicV2 vs Linear, and per-joint amplitude ranges, then use them as targets for the checks in section 4.
- CMU mocap (BVH) can be read in Blender (BVH import) and the jerk and foot-contact stats measured as a "human baseline".

### Gaps
- Permissions for reading other creators' or catalog animations were not confirmed. CMU mocap specifics were not fetched this session.

## 6. AI / ML generation tools

### Takeaway
Text-to-motion models (MDM, MotionGPT and successors, NVIDIA Kimodo) produce SMPL-skeleton mocap-like motion that would need retargeting to R15. They suit locomotion and everyday actions more than stylised anime combat. Roblox Studio's MCP in this environment exposes a **`generate_animation`** tool (text prompt to R15 animation, 1-30 s, also R6-to-R15 upscaling), which is the most direct option. Cascadeur has a Python API but no clear scripting hook for AutoPhysics.

### Cited Findings
- MotionGPT treats motion as discrete VQ-VAE tokens and models motion and text as one language — [MotionGPT](https://arxiv.org/html/2306.14795v1); [MotionGPT-2](https://arxiv.org/html/2410.21747v1). MDM variants output SMPL pose parameters (local rotations) directly, which avoids test-time fitting — [Multi-Track Timeline Control, arXiv 2401.08559](https://arxiv.org/pdf/2401.08559)
- Searches found no Roblox doc or devforum post announcing text-to-animation in Assistant/MCP. Roblox's 2026 AI docs list mesh, material, texture and procedural-model generation — [AI on Roblox](https://create.roblox.com/docs/ai/accelerated-workflows); [Assistant/MCP updates](https://devforum.roblox.com/t/assistant-updates-mesh-generation-new-mcp-server-tools-screenshot-tool-and-more/4527258). However, the locally connected Roblox Studio MCP server lists a tool, `generate_animation`, described as "Generates new R15+ animations from a prompt, or upscales an existing R6 animation to R15", with params textPrompt, duration (1-30 s), inputAssetId and instance_path (local tool schema seen 2026-11-30; not yet tested)
- A third-party tool, Metain, has a beta Animation Editor that extracts video motion into Roblox keyframes — [devforum: Metain](https://devforum.roblox.com/t/welcome-to-metain/4557413)
- Cascadeur scripting uses the `csc` Python module (Python 3.8, since 2022.1EA). The session interface can drive AutoPosing controllers. No dedicated AutoPhysics class was found, only menu actions such as "Switch Frozen Auto Physics" through `call_action`, which Cascadeur plans to phase out — [Cascadeur Python API](https://cascadeur.com/python-api/index.html); [Python scripting in Cascadeur](https://cascadeur.com/help/tools/animation_tools/python_scripting_in_cascadeur)

### Inferences
- The best use of ML output is as a **timing/blocking reference or base layer**: generate with `generate_animation`, read it back as a KeyframeSequence/CurveAnimation, then apply the section 4 checks and section 3 stylisation (stronger anticipation, holds, smears) in code.
- Cascadeur AutoPhysics would need the GUI (or call_action), so it does not fit a fully headless agent well.

### Gaps
- `generate_animation` output quality, style control and whether it can be read back with GetAnimationClipAsync have not been tested. Searches found no public docs for it.
- Retargeting from SMPL to R15 has no standard public pipeline in the sources found.
