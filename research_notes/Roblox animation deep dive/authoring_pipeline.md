# Roblox Animation Authoring Tools and Pipelines (as of Nov 2026)

## R15 rig structure, proportions, body scales, R6

### Takeaway
The standard R15 rig has 15 body parts hanging off LowerTorso (Root > HumanoidRootNode > LowerTorso > UpperTorso / legs). Root and LowerTorso sit at 0,0,0, the character faces +Z with +Y up, and up to 37 optional extra bones (Spine, Chest, clavicles, digits) are now supported. Rthro, Rthro Narrow and Classic share the same bounding-box limits. Official docs fetched this session did not give the exact retargeting rules.

### Cited Findings
- 15 meshes named with a `_Geo` suffix: Head, UpperTorso, LowerTorso, Left/Right UpperArm, LowerArm, Hand, Left/Right UpperLeg, LowerLeg, Foot. — [Character specifications](https://create.roblox.com/docs/art/characters/specifications)
- Hierarchy: Root > HumanoidRootNode > LowerTorso > UpperTorso > (Head; LeftUpperArm > LeftLowerArm > LeftHand; same on the right). The legs (LeftUpperLeg > LeftLowerLeg > LeftFoot, same on the right) hang off LowerTorso. — [Character specifications](https://create.roblox.com/docs/art/characters/specifications)
- Root and LowerTorso bones must be at 0,0,0. Use an I-, A- or T-pose. Freeze transforms, pivots at 0,0,0, face +Z, up +Y. — [Character specifications](https://create.roblox.com/docs/art/characters/specifications)
- Advanced R15: up to 37 optional bones (for example UpperTorso > Spine > Chest > Head > HeadBase, and Chest > Left/RightClavicle > UpperArm). Each mesh with optional joints must be skinned to them. HumanoidRigDescription and DigitsRigDescription (one per hand) are added after import, and both detect bones by exact name. — [Character specifications](https://create.roblox.com/docs/art/characters/specifications)
- Skinning: at most 4 influences per vertex, no influence on Root, keep it symmetric. — [Character specifications](https://create.roblox.com/docs/art/characters/specifications)
- Grip attachments: RightGrip_Att and LeftGrip_Att sit on the hands, oriented perpendicular to the lower arm. Root_Att on LowerTorso must be at 0,0,0. — [Character specifications](https://create.roblox.com/docs/art/characters/specifications)
- Body scales: Normal maps to the importer rig type "Rthro", Slender to "Rthro Narrow", and Classic to "Default". All three use the same bounding-box limits. Total minimum is 1.0 x 4.0 x 0.5 studs and total maximum is 8.0 x 10.0 x 4.0 studs (W/L/D). Arm and leg length can be up to 4.5. — [Character specifications](https://create.roblox.com/docs/art/characters/specifications)
- Body triangle budget: 10,742 tris in total (head 4,000, torso 1,750, each limb 1,248). Textures go up to 2048x2048. — [Character specifications](https://create.roblox.com/docs/art/characters/specifications)
- Stud = 0.28 m (11.02 in), which matters for import scale. — [Animation Import Improvements (Aug 2026)](https://devforum.roblox.com/t/animation-import-improvements/4775593)
- Local project finding (the user's own tests, 2026-11-17): R15 joints on generated characters were AnimationConstraints whose C0/C1 frames came from RigAttachments. The default R15 rest data was off by about 0.08 studs per joint, so exporting rotations only (plus translation on Root) gave about 0.1-stud accuracy. — local memory note `r15-rigify-rig.md` / `RobloxAssets/Rigs/R15_Rigify.blend`

### Inferences
- Joint (Motor6D) names, from general Roblox knowledge and not re-verified against a doc page this session: Root (HumanoidRootPart > LowerTorso), Waist (LowerTorso > UpperTorso), Neck (UpperTorso > Head), Left/RightShoulder, Left/RightElbow, Left/RightWrist, Left/RightHip, Left/RightKnee, Left/RightAnkle. The joint lives inside the child part (for example UpperTorso.Waist). Animation tracks (Poses) are named after the child part, not the joint.
- Because animations store only per-joint rotations (plus Root translation), one R15 clip plays on Classic, Rthro and Rthro Narrow bodies. Different limb lengths change where hands end up, though, so contact poses (hands on weapon, feet planted) drift between body types.
- R6 (6 parts: Head, Torso, Left/Right Arm, Left/Right Leg; joints Neck, Left/Right Shoulder, Left/Right Hip, RootJoint) is a separate rig type. R6 clips do not play on R15 and the reverse is also true.

### Gaps
- No official page fetched this session lists the R15 Motor6D names, R6 structure, default classic part sizes, or official retargeting behaviour across scales (BodyHeightScale, BodyProportionScale, BodyTypeScale). Verify against create.roblox.com Humanoid and Avatar scaling docs.

## Roblox Animation Editor

### Takeaway
The Animation Editor is keyframe- and dope-sheet-based, defaults to 30 fps and a 1-second timeline, and has 5 easing styles, 3 directions and 7 priorities. Saving creates a KeyframeSequence. Opening the Curve Editor converts the clip to a CurveAnimation, which uses Euler angles by default and cannot be converted back. IK in the editor is baked into keyframes. Markers fire via GetMarkerReachedSignal.

### Cited Findings
- You open it from the Avatar tab. It works only on rigs (insert one with Rig Generator). For custom Motor6D rigs, the AssemblyRootPart should be the stationary part, and PrimaryPart does NOT set the root. — [Animation Editor docs](https://create.roblox.com/docs/animation/editor)
- 30 fps by default. Time shows as seconds:frames (0:15 = 0.5 s). The timeline defaults to 1:00 and you can extend it. R toggles Move/Rotate. — [Animation Editor docs](https://create.roblox.com/docs/animation/editor)
- Frame rate can be changed from the gear in the playback tools (a tutorial uses 24 fps). On import the editor tries to align to 30, then 24, then 60 fps. Users report 60 fps keys misaligning when a clip reloads at a lower rate (anecdotal). — [Animation Editor](https://create.roblox.com/docs/animation/editor); [custom framerate beta thread](https://devforum.roblox.com/t/new-set-custom-framerate-in-animation-editor-beta/392218)
- Easing styles: Linear (default), Constant (snap), CubicV2, Elastic, Bounce. Directions: In, Out, InOut. — [Animation Editor docs](https://create.roblox.com/docs/animation/editor)
- Automatic optimisation: 3 or more consecutive identical keys collapse, and tracks that hold only default values are removed. An "Optimize Keyframes" slider reduces keys on demand. — [Animation Editor docs](https://create.roblox.com/docs/animation/editor)
- Looping does not interpolate from the last key back to the first. Duplicate the first key at the end for a seamless loop. — [Animation Editor docs](https://create.roblox.com/docs/animation/editor)
- Priorities from highest to lowest: Action4, Action3, Action2, Action, Movement, Idle, Core. — [Animation Editor docs](https://create.roblox.com/docs/animation/editor)
- Save puts a KeyframeSequence in ServerStorage plus an AnimSaves ObjectValue on the rig. Move it to ReplicatedStorage for client access. Publish via ⋯ > Publish to Roblox, and choose the group in the Creator field for group games. To replace default run/jump animations, rename the final keyframe to "End" (case-sensitive). — [Animation Editor docs](https://create.roblox.com/docs/animation/editor)
- Curve Editor: separate X/Y/Z rotation tracks and rulers. Opening it converts a KeyframeSequence to a CurveAnimation after a prompt. KeyframeSequence uses quaternions, while CurveAnimation uses Euler by default (a Quaternion option exists). Euler conversion is irreversible and can differ near gimbal lock. Six Euler orders are available. Interpolation is Linear, Constant or Cubic, and only Cubic supports tangents. Bounce and Elastic have to be generated over two or more selected keys ("Generate Curve"). — [Curve Editor docs](https://create.roblox.com/docs/animation/curve-editor)
- IK in the editor is baked into keyframes and is not solved at runtime. Runtime IK uses the separate IKControl APIs. — [IK in Animation Editor announcement](https://devforum.roblox.com/t/new-to-animation-editor-inverse-kinematics/183507)
- Animation events are named markers on the timeline, caught with `AnimationTrack:GetMarkerReachedSignal(name)`. — [Using animations](https://create.roblox.com/docs/animation/using)
- Non-humanoid rigs play through an AnimationController plus an Animator. Humanoid rigs need an Animator under the Humanoid. — [Using animations](https://create.roblox.com/docs/animation/using)

### Inferences
- Keep weapon and combat clips as KeyframeSequences (quaternion) unless you need curve tangents. That avoids the irreversible Euler conversion and gimbal artefacts on fast spins.
- Community workaround for sub-frame timing: key at a higher rate (for example 120 fps) and use markers for hit frames (anecdotal, see the thread above).

### Gaps
- I found no official maximum clip length or keyframe-count limit in the fetched pages. Verify before authoring very long cutscene clips.
- I found no official statement on whether 60 fps is a first-class editor setting in 2026.

## Moon Animator 2

### Takeaway
Moon Animator 2 (by xsixx) is the de facto community animator, popular for cutscenes and complex multi-object scenes. It can animate rigs, any part's CFrame and properties, and cameras (CFrame + FOV), with easing on every key. Rig (Motor6D) animation exports as a normal animation, while CFrame, property and camera tracks need runtime players such as Moonlite or Moon2Cutscene.

### Cited Findings
- Features: Character Inserter, auto-keying on rotate, Easy Weld (rigs complex models), camera tracks (CFrame + FOV, subtitles), easing on any key, Looper, Mirror, Time Stretch, Wiggler, a marker track, AttachToPart, and `.xsixx` file management. Moon 2 cannot open Moon 1 saves, and Moon 1 is no longer sold. — [Getting Started with Moon Animator 2 (unofficial)](https://devforum.roblox.com/t/getting-started-with-moon-animator-2-unofficial/476330)
- Tips: avoid overusing linear easing, use FOV of about 20-50 for dialogue shots, and use RigEdit to rig. CFrame tracks "require scripts" rather than exporting like Motor6D tracks. — [Getting Started (unofficial)](https://devforum.roblox.com/t/getting-started-with-moon-animator-2-unofficial/476330)
- Runtime players for non-rig tracks: Moonlite by MaximumADHD (free), Moon2Cutscene (free, open source), Moon2Module (paid, made with xsixx's permission). — [npm @rbxts/moonlite](https://www.npmjs.org/package/@rbxts/moonlite); [Moon2Cutscene](https://devforum.roblox.com/t/moon2cutscene-play-moon-animator-2-files/3001411); [Moon2Module](https://devforum.roblox.com/t/moon2module-plugin-that-converts-your-moon-animator-projects-into-modulescripts/2975574)

### Inferences
- People pick Moon 2 over the built-in editor for multi-rig cutscenes, camera work, and animating weapons and props as free CFrame objects.

### Gaps
- No official xsixx documentation was found. Current price and licence, whether IK is supported, onion skinning, and exact KeyframeSequence export behaviour are all unverified.

## Blender to Roblox

### Takeaway
The official Roblox Blender plugin is an Open Cloud uploader for 3D objects, not an animation exporter. Animations go in as FBX through the Animation Editor's import (or the Universal 3D Importer, which since Aug 2026 auto-saves clips to AnimSaves). Bone names must match Roblox part and joint names, and the most common failures are axis/rest-pose rotation offsets and scale. The August 2026 import update added Rig Scale, Rest Pose Source, an R15/Custom rig type, and a Zeroed Rotations option.

### Cited Findings
- Roblox Blender plugin: an add-on linked to your Roblox account that moves "3D modeling objects" into Studio. It is open source on Open Cloud ([GitHub](https://github.com/Roblox/roblox-blender-plugin)). The docs mention no animation support. — [Roblox Blender plugin docs](https://create.roblox.com/docs/art/modeling/roblox-blender-plugin)
- Blender FBX export: Path Mode Copy with Embed Textures, Apply Scalings set to "FBX Unit Scale", "Add Leaf Bones" OFF, and Bake Animation ON only when exporting keyframes. — [Export requirements](https://create.roblox.com/docs/art/modeling/export-requirements)
- Aug 4, 2026 Animation Import Improvements: Universal Importer clips auto-save to AnimSaves. Rig Scale converts to studs (1 stud = 0.28 m). Rest Pose Source is selectable (the default was the first frame of the first track). Rig Type is R15 (humanoid features, emotes) or Custom. Rotation mode is "Imported Rig" or "Imported Rig (Zeroed Rotations)", and Zeroed may still be needed when Blender bones are not aligned to +Y. Community tips: uncheck NLA Strips and All Actions, and avoid bone names that match object names. — [Animation Import Improvements](https://devforum.roblox.com/t/animation-import-improvements/4775593)
- Common problems: Blender is Z-up and Roblox is Y-up. Users report clips importing with a -180° Motor6D transform or wrong Motor6D rotations, extra tracks for every MeshPart (delete stray Head/Torso tracks), and the importer treating the FBX as one big mesh. — [-180° Motor6D thread](https://devforum.roblox.com/t/animations-from-blender-rigs-import-into-roblox-with-180-degree-motor6d-transform/4020911); [wrong Motor6D rotations](https://devforum.roblox.com/t/exporting-blender-fbx-rig-to-roblox-imports-with-wrong-motor6-rotations/4115553)
- The community Blender Rig Exporter/Animation Importer exports the Roblox rig to Blender and re-imports the animation. Guidance: no leaf bones, keying set "Location and Rotation". Some users prefer the Animation Editor's own importer. — [Blender rig exporter/animation importer](https://devforum.roblox.com/t/blender-rig-exporteranimation-importer/34729)
- A community Motor6D + Bone pipeline with IK/FK switching exists. You can only export Motor6D-hierarchy rigs, so keep a separate export rig. — [Full Roblox-Blender rig pipeline](https://devforum.roblox.com/t/full-roblox-%E2%86%94-blender-rig-animation-pipeline-motor6d-bone-compatible-ikfk-ikfk-switching/4042154)
- Local project approach that works: a Rigify metarig fitted to the measured R15 joints drives an R15 armature with part-named bones (COPY_TRANSFORMS from the ORG bones). The exporter solves T = (Part0*C0)^-1 (Part1*C1) per joint, drops translation except on Root, and writes a KeyframeSequence. It was published via Open Cloud as assetType "Animation". Gotchas: Child Of with location off double-rotates, and Euler Copy Rotation flips at large angles. — local `RobloxAssets/Rigs/R15_Rigify.blend`, `export_r15_anim.py` (memory note r15-rigify-rig.md)

### Inferences
- A weapon or tool animated in Blender should be a bone or part in the same export rig, parented to the hand (or to UpperTorso or HumanoidRootPart for two-handed weapons), with a name matching the Motor6D Part1 you create in Studio. The clip then carries its track.
- Root motion: Roblox keyframes Root translation, but Humanoid movement does not consume root motion automatically. Usually you strip horizontal Root translation and move the character in script.

### Gaps
- I found no official doc page on the Animation Editor FBX import options or on root-motion handling.
- I found no official Rigify-to-R15 template. The approaches above are community or local.

## Animating tools and weapons with the character

### Takeaway
Roblox does not animate Tool handles natively, because the RightGrip weld is rigid. The standard approach is to replace or supplement the grip with a Motor6D (Part0 = RightHand, or a torso part, and Part1 = Handle or a weapon root part), animate that joint on a dummy in the editor, and create the same Motor6D at runtime so the track has a target.

### Cited Findings
- No native handle animation. The workaround is to animate manually, then use a script to delete the Tool grip and attach Motor6Ds. — [How to animate Tool Parts](https://devforum.roblox.com/t/how-to-animate-tool-parts-guns-knifes-etc/359484/1)
- Editor setup: put the tool in a dummy and add a Motor6D in RightHand (or duplicate RightWrist) with Part0 = RightHand and Part1 = Handle. The handle then shows up as a track. Use C1 to position it. — [How to animate a tool/object with a Dummy](https://devforum.roblox.com/t/how-to-animate-a-toolobject-with-a-dummy-in-the-animation-editor/232317)
- Gotchas: a Motor6D named "Handle" reportedly offsets a few studs, so rename it. Set the priority to Action or the clip may not play over others. Make a tool idle clip or the handle snaps back to the default C0/C1. — [same threads](https://devforum.roblox.com/t/how-to-animate-tool-parts-guns-knifes-etc/359484/1)
- Tool 6D is a community compatibility layer for animated tool handles. — [Tool 6D](https://devforum.roblox.com/t/tool-6d-tool-animation-compatibility-layer/2079783)

### Inferences
- Combat games often skip the Tool object entirely. They weld or Motor6D the weapon model to the hand or torso from a server script, set ownership via the character, and drive everything with Animator tracks, which avoids grip replication quirks.
- Tracks are matched by Part1 name, so the runtime Motor6D's Part1 name and its parent hierarchy must match what the clip was authored with.

### Gaps
- No official Roblox doc on tool Motor6D animation was found.

## Animation Capture and AI animation generation

### Takeaway
Studio has webcam Face Capture (up to 60 s, dynamic heads) and video-based Body Capture (Live Animation Creator: R15 only, .mp4/.mov, one person, under 15 s, about 1 minute to process), both behind beta toggles. I found no official text-to-animation feature in Studio. The March 2026 Assistant/MCP update covered meshes and materials only.

### Cited Findings
- Face Capture: webcam drives a dynamic head, up to 60 s per take. Enable it under File > Beta Features > Face Capture. — [Animation capture](https://create.roblox.com/docs/animation/capture)
- Body Capture: .mp4/.mov, a single continuous shot under 15 s, one well-lit person, stable camera, R15 only. Run it from Import > Live Animation Creator (beta) and keys appear in about 1 minute. — [Animation capture](https://create.roblox.com/docs/animation/capture); [Live Animation Creator beta](https://devforum.roblox.com/t/live-animation-creator-beta/1908284)
- The Mar 19, 2026 Assistant update added generate_mesh (default cap 10,000 tris), generate_material, screen_capture and insert_from_creator_store, with no animation generation. — [Assistant Updates](https://devforum.roblox.com/t/assistant-updates-mesh-generation-new-mcp-server-tools-screenshot-tool-and-more/4527258)
- Third party: Metain (web animator, video-to-Roblox keyframes, beta). — [Welcome to Metain](https://devforum.roblox.com/t/welcome-to-metain/4557413)

### Inferences
- This session's Roblox Studio MCP exposes a `generate_animation` tool, which suggests some AI animation generation exists through MCP or Assistant by late 2026. I found no public announcement or doc for it.

### Gaps
- I found no official announcement of text-to-animation in Studio. The `generate_animation` MCP tool needs its own check.

## Publishing, ownership, privacy

### Takeaway
You publish from the Animation Editor (Publish to Roblox) to your user or a chosen group. Animations are private to their owner by default. Since Aug 21, 2025 they can be shared with connections and groups (and granted per experience) from the Creator Hub Permissions page, but they cannot be made public. The opt-in privacy toggle covers images, decals and meshes only.

### Cited Findings
- Publish via ⋯ > Publish to Roblox and choose the group in Creator for group-owned games. — [Animation Editor](https://create.roblox.com/docs/animation/editor)
- Aug 21, 2025: Creator Hub asset config has a Permissions page with Collaborators (connections, groups) and Experiences tabs. Collaborators with permission can grant the animation to their own experiences, and the owner can revoke at any time. Public sharing is not available ("looking into" the Creator Store). Animations inside shared models and packages were planned next. Open Cloud animation upload without a cookie was "being worked on". — [Sharing Animation Assets with Connections and Groups](https://devforum.roblox.com/t/sharing-animation-assets-with-connections-and-groups/3892540)
- The asset privacy opt-in toggle applies only to images, decals and meshes. It is not retroactive, and for groups the group owner enables it. — [Asset privacy](https://create.roblox.com/docs/projects/assets/privacy)
- Local evidence: in Nov 2026 this project uploaded animations through Open Cloud (assetType "Animation", .rbxm made with Lune) and they played from the published ids. — local memory note r15-rigify-rig.md

### Inferences
- The practical rule: the animation's owner (user or group) must match the experience owner, or the animation must be granted to that experience. Otherwise LoadAnimation plays nothing in live servers. For group games, publish animations to the group.

### Gaps
- Whether Open Cloud animation upload is officially GA in 2026, and the current status of public or Creator Store animation sharing, could not be confirmed.
