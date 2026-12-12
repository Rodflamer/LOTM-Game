# Roblox Animation Engine and Scripting API (as of Nov 2026)

Status legend: CURRENT = in current docs/announcements; OUTDATED = old behaviour that has been replaced; UNVERIFIED = from forum posts or memory, check in Studio.

Primary doc sources: the raw creator-docs YAML on GitHub (`Roblox/creator-docs`) has the full descriptions. The rendered create.roblox.com reference pages came back as bare signatures when fetched.

## 1. Animator / AnimationTrack: playback, weights, priority, blending, track counts

### Takeaway
Load each animation once per Animator and cache the track. Priority decides per joint which track wins. Weight blends tracks of the same priority, and a higher-priority track with weight below 1 leaves the rest of the weight to lower priorities. Each Animator can hold at most 256 tracks, and loading a new track for every action is the classic leak.

### Cited Findings
**Method defaults and behaviour (CURRENT)**
- `Play(fadeTime=0.1, weight=1, speed=1)`: weight ramps from 0 to `weight` over `fadeTime`. Speed 2 plays twice as fast. Calling Play on a track that is already playing restarts it, so check `IsPlaying` first. — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml)
- `Stop(fadeTime=0.1)`: weight fades to 0 over `fadeTime` whatever the starting weight. After Stop, further Stop/AdjustWeight calls "will not work as expected", so call Play again to make a fading track adjustable. — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml)
- Gotcha: `Stop(0)` on Motor6Ds with `MaxVelocity = 0` freezes the joints. Raise MaxVelocity so they snap back. — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml)
- `AdjustWeight(weight=1, fadeTime=0.1)` moves `WeightCurrent` toward `WeightTarget`. At weight 0 the track shows no movement. Never compare WeightCurrent/WeightTarget with `==`. Use a small epsilon; the doc example uses 0.001. — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml); [AnimationTrack page](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack)
- `AdjustSpeed(speed=1)`: positive plays forward, negative plays backward, 0 pauses. Real duration is `Length / speed`. `Speed` itself is read-only. — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml)
- `TimePosition` (seconds) can be written, but only while the track is playing. To freeze on a pose: Play, `AdjustSpeed(0)`, then set TimePosition. — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml)
- `Looped` defaults to the Animation Editor setting and can be changed at runtime. A change made while the track is playing takes effect after the current cycle ends. Looping also works in reverse playback. — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml)
- `GetTimeOfKeyframe(name)`, `GetParameter`, `SetParameter`, `GetParameterDefaults` exist. The parameter methods drive Animation Graphs (section 6). — [AnimationTrack page](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack)

**Priority enum (CURRENT).** Lowest to highest: `Core` (value 1000, reserved for Roblox defaults and catalog bundles), `Idle` (0), `Movement` (1), `Action` (2), `Action2` (3), `Action3` (4), `Action4` (5). The numeric values do not match the ordering: Core has the largest value but the lowest priority. — [AnimationPriority.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/enums/AnimationPriority.yaml)

**Blending rules**
- When two tracks move the same limb differently, the higher priority shows. At equal priority, the track weights combine the animations. The doc adds that "In most cases blending animations is not required and using Priority is more suitable." — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml)
- Per-joint rule from the weighted-blend fix: if higher-priority track A has weight 1.0, lower-priority track B does not contribute to any joint A also animates. If A's weight is below 1.0, B contributes enough to bring the total weight per joint up to 1.0. Joints A does not key are left to lower tracks. — [Animation Engine Runtime Changes thread](https://devforum.roblox.com/t/animation-engine-runtime-changes-and-fixes/1320674/1) (via search summary of the thread)
- OUTDATED, legacy blend bug: four same-priority tracks at weight 0.5 used to blend 0.125/0.125/0.25/0.5. The fix makes them 0.25 each, and a new track now blends evenly with an older one of the same priority and weight instead of overriding it. The fix was rolled out through `Workspace.AnimationWeightedBlendFix` (opt-in, then opt-out; phase 3 removal had "no set date" as of March 2022). Thread dated June 29, 2021, updated March 2022. Roblox's advice: move animations that relied on the old stacking to Action2, or stop the overridden track. — [Animation Engine Runtime Changes thread](https://devforum.roblox.com/t/animation-engine-runtime-changes-and-fixes/1320674/1)
- Action2-4 were added in that same 2021-22 work. — [same thread](https://devforum.roblox.com/t/animation-engine-runtime-changes-and-fixes/1320674/1); [Action2-4 problems thread](https://devforum.roblox.com/t/new-animation-priorities-causes-serious-problems-action2-action3-action4/1689233/3)
- Memory: catalog-style animations are stored as quaternions, using 40% of the old memory, which the post says can give "30% or more" better animation performance on mobile. — [same thread](https://devforum.roblox.com/t/animation-engine-runtime-changes-and-fixes/1320674/1)

**Track counts**
- "Calling LoadAnimation() always creates a new AnimationTrack instance which may impact game performance if overused." Use `Animator:GetTrackByAnimationId(id)` to find a track that is already loaded; it returns the first match or nil and never creates one. — [Animator.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Animator.yaml)
- Hard cap: "AnimationTrack limit of 256 tracks for one Animator exceeded, new animations will not be played." The usual cause is calling LoadAnimation on every punch or action. Fix: load once, reuse, and `:Destroy()` tracks you are finished with. Forum posters disagree on whether stopped tracks are freed automatically. — [DevForum 2577096](https://devforum.roblox.com/t/2577096); [DevForum 1516426](https://devforum.roblox.com/t/animation-track-limit-of-256-do-animations-unload/1516426)
- `LoadAnimation` errors if the Animator is not yet in Workspace (it needs AnimationClipProvider). — [Animator.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Animator.yaml)
- OUTDATED: `Humanoid:LoadAnimation` / `AnimationController:LoadAnimation` are deprecated in favour of `Animator:LoadAnimation`. The Using Animations guide uses the Animator. — [Using animations](https://create.roblox.com/docs/animation/using.md)

### Inferences
- Practical layering: locomotion on Movement, upper-body actions on Action. Animate only the joints each clip needs; keys on legs in an attack clip override walking legs. Put hit-reacts and stuns on Action2+ so they beat attacks.
- For speed-matched locomotion, use AdjustSpeed every frame rather than reloading tracks.

### Gaps
- There is no official numeric "reasonable track count" beyond the 256 cap. No doc states the per-joint rule beyond the forum thread, and I could not open that post's exact wording directly; the per-joint text came via a search summary.

## 2. Replication, ownership and animation permissions

### Takeaway
A client can play animations on its own character, and they replicate, as long as the Animator was created by the server. NPC and other non-character animators must be driven from the server, unless the client network-owns the model. Since August 2025, animations can be shared with users, groups and specific experiences through Creator Hub permissions. Before that, an animation only loaded in experiences owned by its own owner.

### Cited Findings
- "All replication of playing AnimationTracks is handled through the Animator instance." If the Animator sits under a player's Humanoid or AnimationController in their Character, animations the client starts replicate to the server and other clients. — [Animator.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Animator.yaml)
- The Animator must be created on the server: "If an Animator is created locally, then AnimationTracks loaded with that Animator will not replicate." — [Animator.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Animator.yaml)
- Non-character Animators must load and play on the server to replicate. When a client owns a model (its own character, or one assigned with `SetNetworkOwner`), LoadAnimation also loads the animation on the server. — [Animator.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Animator.yaml)
- Several AnimationTrack properties are Not Replicated. Historically, Priority changes made in Lua did not replicate between client and server; Roblox said in 2021-22 it would fix this. — [Runtime Changes thread](https://devforum.roblox.com/t/animation-engine-runtime-changes-and-fixes/1320674/1). Status of that fix: UNVERIFIED.
- Under Server Authority, `Workspace.AuthorityMode = Server`, the server simulates the graph and the owning client predicts. Under Automatic, graph parameters replicate peer to peer with "one send interval plus network latency" of delay. — [Graph Editor doc](https://create.roblox.com/docs/animation/graph-editor.md)
- Permissions history: an animation is "locked to experiences owned by users who also own those animations", which is why a user-owned animation breaks in a group game. The guide says to republish animations to the group before transferring an experience. — [Transfer animations](https://create.roblox.com/docs/projects/transfer-animations); [User-owned anim in group game thread](https://devforum.roblox.com/t/cant-import-user-owned-animations-in-a-group-owned-experience/3989573)
- Aug 21, 2025 (CURRENT): animations moved onto the asset privacy/permissions system. The Creator Hub asset page has a Permissions sidebar with Collaborators (connections and groups) and Experiences tabs, and access can be revoked at any time. Limits at launch: sharing is private only, with no public animations; sharing animations inside shared models and packages was "planned next"; Open Cloud cookie-less animation upload was in progress. — [Sharing Animation Assets with Connections and Groups](https://devforum.roblox.com/t/sharing-animation-assets-with-connections-and-groups/3892540)
- Roblox staff said that once sharing is enabled, animations should behave like sounds and keep permission after an experience transfer. This was stated as an intention. — [Expanded Sharing for Assets p2](https://devforum.roblox.com/t/expanded-sharing-for-assets/3641687?page=2)
- Animations are excluded from the general Asset Privacy default setting ("have their own creation defaults"). A failed permission check shows a clickable error in Output. — [Asset privacy doc](https://create.roblox.com/docs/projects/assets/privacy.md)
- Roadmap: "Share custom animations through Creator Store" slipped from Early 2026 to Mid 2026. — [Creator Roadmap 2026 Spring Update](https://devforum.roblox.com/t/creator-roadmap-2026-spring-update/4625473). Marketplace animation packs had a "[Full Release] Create and Sell Animation Packs on Marketplace" thread. — [thread](https://devforum.roblox.com/t/full-release-create-and-sell-animation-packs-on-marketplace/4861803)

### Inferences
- Pattern: player-character actions go in a LocalScript (instant, replicated). NPCs get a server Script, or client playback for client-only cosmetic effects.
- For group games, upload animations to the group, or grant the experience access in the Permissions tab.

### Gaps
- No primary source found for Roblox-owned or catalog animation ids, which in practice load anywhere.
- I could not confirm whether public animation sharing or Creator Store animation sharing shipped by Nov 2026.

## 3. Animation events and KeyframeMarkers

### Takeaway
Use `GetMarkerReachedSignal(name)` for gameplay timing, and `Ended`, not `Stopped`, for cleanup.

### Cited Findings
- `GetMarkerReachedSignal(name)` fires only when the named KeyframeMarker is reached. The name is the marker's, not the keyframe's. The signal passes the marker's value string. — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml); [AnimationTrack page](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack)
- `KeyframeReached` is deprecated ("superseded by GetMarkerReachedSignal"). It fired for keyframes not named "Keyframe". — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml)
- `Stopped` fires when playback ends, but the track "might still animate the subject while the animation fades out". The rendered reference lists it as deprecated. `Ended` fires once the fade-out is done and the rig is in a neutral pose; in the doc example, it fires 3 s after `Stop(3)`. — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml); [AnimationTrack page](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack)
- `DidLoop` fires on the update after a loop completes. It may also fire at the end of a non-looped track, but "should not be relied upon". — [AnimationTrack.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationTrack.yaml)
- `Animator.AnimationPlayed(track)` fires for every Play on tracks the Animator owns. — [Animator.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Animator.yaml)
- In Animation Graphs, marker events travel up from their node carrying a weight. If the weight reaches 0, the event is silenced. Events that reach the top fire `GetMarkerReachedSignal` on the track. — [Graph Editor doc](https://create.roblox.com/docs/animation/graph-editor.md)

### Inferences
- Markers fire wherever the track plays: on the owning client for player characters. For authoritative hitboxes, fire a remote from the marker and validate on the server, or time the hit on the server.
- Disconnect marker connections, or keep one per cached track, to avoid leaks. The doc's loop example stresses disconnecting.

### Gaps
- No doc states whether markers fire on observing clients for replicated tracks, or whether they fire when TimePosition jumps over them.

## 4. Default Animate script

### Takeaway
Animate is a LocalScript in the character. Its `walk` state plays walk and run tracks together and cross-fades by speed. Swap ids by editing the Animation children under Animate, from a server script, after `CharacterAppearanceLoaded`. The exact numbers below are partly UNVERIFIED; copy the live script from a Play session to confirm them.

### Cited Findings
- Child names to override: `run.RunAnim`, `walk.WalkAnim`, `jump.JumpAnim`, `idle.Animation1`, `idle.Animation2`, `fall.FallAnim`, `swim.Swim`, `swimidle.SwimIdle`, `climb.ClimbAnim`. Recommended method: a server Script waits for `CharacterAppearanceLoaded`, stops playing tracks, then sets each `AnimationId`. — [Using animations](https://create.roblox.com/docs/animation/using.md)
- With several Animations under one state, the script picks one at random, weighted by a `Weight` NumberValue: probability = weight / total. For example, idle weights 5 and 10 give about 1/3 and 2/3. — [Using animations](https://create.roblox.com/docs/animation/using.md)
- Animate also has a `toolnone` state, a `ScaleDampeningPercent` NumberValue and a `PlayEmote` BindableFunction; a community rewrite expects all three. — [magicoal-nerb gist](https://gist.github.com/magicoal-nerb/3e5828ae4e53219a8dfdd91917a76fe8)
- R15 `onRunning` code, as quoted on DevForum: `local heightScale = if userAnimateScaleRun then getHeightScale() else 1`, a speed threshold of `0.75`, `if speed > speedThreshold * heightScale then`, `local scale = 16.0 -- modify this for the threshold`, `setAnimationSpeed(speed / scale)`. The R15 Strafing variant drops the `scale` line and uses `updateVelocity`. — [R15 Strafing Run/Walk Threshold Change](https://devforum.roblox.com/t/r15-strafing-runwalk-threshold-change/3020381)
- Community copies of the Animate script show `getRigScale()` returning `Figure:GetScale()` when the `UserAnimateScaleRun` flag is on, and an older/R6-style `onRunning` using `speed > 11` -> `speed/43` and `speed > 0.01` -> `speed/14.5`. — [DevForum 3987278](https://devforum.roblox.com/t/walkrun-anmation-change-based-on-walkspeed/3987278/1)
- A community rewrite mirrors the default: `speedScale = (speed/16) * 1.25`, divided by `heightScale = (1 + (HipHeight - 2) * percent * 0.5) * character:GetScale()`. Climb uses `speed/heightScale/5`. Jump plays with a 0.2 fade. Freefall waits 0.3 s, then plays with a 0.3 fade. Tool `toolnone` uses a 0.2 fade. — [magicoal-nerb gist](https://gist.github.com/magicoal-nerb/3e5828ae4e53219a8dfdd91917a76fe8)
- The default script's walk/run blend works like this: as WalkSpeed approaches 16, the run track gains weight and the walk track loses it, with `normalizedWalkSpeed = 0.5` and `normalizedRunSpeed = 1`. — [search summary of DevForum Animate threads](https://devforum.roblox.com/t/how-to-make-the-thresholds-for-walking-and-running-to-higher-to-reflect-higher-walkspeeds/2773850)
- Animation playback speed scales with HipHeight through height scaling. — [DevForum 2300827](https://devforum.roblox.com/t/2300827)

**UNVERIFIED reconstruction of the default R15 logic, from memory and consistent with the snippets above:**
```lua
-- getHeightScale: 1 if not Humanoid.AutomaticScalingEnabled, else
--   1 + (HipHeight - 2) * ScaleDampeningPercent / 2   (HipHeight/2 if no dampening value)
-- rootMotionCompensation(speed) = (speed * 1.25) / getHeightScale()
-- setRunSpeed(s):  r = rootMotionCompensation(s)       -- s = humanoidSpeed/16
--   r <= 0.5      -> walk weight 1, walk speed r/0.5, run weight ~0.0001
--   0.5 < r < 1   -> crossfade t=(r-0.5)/0.5: walk 1-t, run t, both speed 1
--   r >= 1        -> run weight 1, run speed r
-- onRunning(speed): if speed > 0.75*heightScale: playAnimation("walk", 0.2); setAnimationSpeed(speed/16)
```
Under this reconstruction, on a default-height rig walk-only ends near 6.4 studs/s, the crossfade finishes at 12.8 studs/s, and at the default WalkSpeed 16 the run clip plays at about 1.25x.

### Inferences
- To change thresholds, fork Animate: copy it from a running character into StarterCharacterScripts as `Animate`. Disable it by deleting it or setting `Disabled = true` on the character's Animate. A full custom controller can then drive the Humanoid state events (`Running`, `Jumping`, `FreeFalling`, `Climbing`, `StateChanged`) itself.
- Your own locomotion clips need roughly the same stride speed as the defaults: walk authored for about 8 studs/s at speed 1 and run for about 12.8-16 studs/s, or feet will skate. (Inferred from the 0.5/1 normalisation.)

### Gaps
- I could not fetch the full official Animate source online; it is not hosted in the docs. Confirm the numbers by copying `Animate` out of a Play-mode character in Studio.

## 5. Joints: Motor6D, AnimationConstraint, Transform, Bones

### Takeaway
Procedural animation goes into `.Transform`, multiplied onto what the Animator wrote, in `RunService.PreSimulation`. C0/C1 should stay static. The R15 Avatar Joint Upgrade swaps Motor6D for AnimationConstraint. It is live as opt-in since Jan 2026, with default-on targeted for H2 2026, and it breaks `IsA("Motor6D")` checks and all C0/C1 writes.

### Cited Findings
- `Motor6D.Transform`: "The internal CFrame that is manipulated when a Motor6D is being animated." Roblox recommends it over C0/C1 for custom animation. It is applied "as a batch in a parallel job after RunService.PreSimulation, immediately before physics steps", and the Animator overwrites it every frame "after RunService.PreAnimation and before RunService.PreSimulation". Set it manually in PreSimulation. Transform is Hidden and Not Replicated. — [Motor6D.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Motor6D.yaml); [Motor6D page](https://create.roblox.com/docs/reference/engine/classes/Motor6D)
- Frame order: PreRender (client), then PreAnimation (adjust speed or priority here; then "the engine proceeds to run these animations, updating the joint transforms"), then PreSimulation (after animations step; replaces deprecated `Stepped`), then physics (may substep), then PostSimulation/Heartbeat. `Stepped` and `RenderStepped` are deprecated. — [RunService.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/RunService.yaml)
- Standard joint relation, from general Roblox knowledge and not stated on the Motor6D page: `Part1.CFrame = Part0.CFrame * C0 * Transform * C1:Inverse()`. — Gap: no doc formula found.
- AnimationConstraint "is the replacement for Motor6D in R15 player character rigs". It inherits Constraint. On it, `C0/C1/Part0/Part1` are read-only aliases of `Attachment0.CFrame`, `Attachment1.CFrame` and the attachments' parents: "Do not attempt to write to them." `Transform` works like Motor6D.Transform and the Animator writes it every frame. `IsKinematic` defaults to true, matching Motor6D. Setting it to false turns on force-driven simulation using `LinearStrength`/`AngularStrength` (default 1, meaning 60 Hz target frequency; values well above 1 can go unstable), damping, `MaxForce` and `MaxTorque`. — [AnimationConstraint.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationConstraint.yaml)
- Migration: use `FindFirstChildWhichIsA("AnimationConstraint")` and fall back to Motor6D. `IsA("Motor6D")` is false for these joints. Don't edit `RigAttachment.CFrame`, which hurts retargeting and performance. Recommended procedural pattern: `neck.Transform = computeNeckRotation() * neck.Transform` in PreSimulation, skipped while `animator.EvaluationThrottled` is true. Don't set C0 on the server; evaluate on the client and sync with Attributes or an UnreliableRemoteEvent. — [AnimationConstraint.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationConstraint.yaml)
- Rollout: `StarterPlayer.AvatarJointUpgrade` went live on Jan 26, 2026. Phase 1 is disabled by default (opt-in). Phase 2, targeted for H2 2026, enables it by default; it is a "Breaking Change" with a temporary opt-out. Phase 3 (TBD) removes the property. Writing C0/C1/Part0/Part1 "will error". Only characters from the player spawn flow or HumanoidDescription creation are upgraded, not existing NPCs. R6 is not affected. Joints also get BallSocketConstraints. Performance impact is "little to no effect". — [AJU now live](https://devforum.roblox.com/t/avatar-joint-upgrade-for-physically-simulated-character-movement-is-now-live/4298561)
- Docs conflict: the AnimationConstraint page says AJU is "the default for new experiences", while the Jan 2026 post says Phase 1 is disabled by default. This probably reflects Phase 2 rolling out after January; check your place's StarterPlayer property. — [AnimationConstraint.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/AnimationConstraint.yaml) vs [AJU now live](https://devforum.roblox.com/t/avatar-joint-upgrade-for-physically-simulated-character-movement-is-now-live/4298561)
- Known AJU issue: custom extra Motor6Ds on R15-style rigs are not converted, but the original Motor6Ds are destroyed, which breaks scripts. — [Avatar spawning issues with AJU](https://devforum.roblox.com/t/avatar-spawning-issues-with-avatarjointupgrade-enabled/4783193) (via search summary)
- Bones: "non-rendered objects that drive the movement of one or more parts". They inherit Attachment. `Bone.Transform` is set by the Animator on skinned meshes and can be written "in the same way as Motor6D.Transform". `TransformedCFrame` (local) and `TransformedWorldCFrame` (world, not parallel-safe) give the animated pose, while `WorldCFrame` returns the un-animated rest pose. Bones are not replicated. — [Bone.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Bone.yaml)
- `Animator:ApplyJointVelocities(motors)` computes velocities from playing tracks and applies them to each `Part1`, which is useful when switching to ragdoll. It skips joints whose parts share an assembly, so disable or remove rigid joints first. — [Animator.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Animator.yaml)

### Inferences
- Joint lookup that works on both rig types: `joint = part:FindFirstChildWhichIsA("AnimationConstraint") or part:FindFirstChildWhichIsA("Motor6D")`, then only touch `.Transform`.
- Any code in this project that writes `Neck.C0` for look-at, or `RightShoulder.C0` for aim, will error once Phase 2 arrives on R15 player characters. Move it to Transform in PreSimulation.

### Gaps
- No explicit doc formula for C0 * Transform * C1. Phase 2 actual ship date not confirmed.

## 6. IKControl

### Takeaway
IKControl is a runtime solver from ChainRoot to EndEffector toward a Target. It comes in four types, has spring smoothing (SmoothTime 0.05 s), and blends with Weight. Use it for foot planting (Position/Transform on leg chains) and look-at (LookAt on head or torso). Constraints on the rig limit how joints bend.

### Cited Findings
- Types: `Transform` (full 6-DoF), `Position`, `Rotation`, `LookAt`. LookAt points an axis, forward by default, at the Target, and `EndEffectorOffset` picks which axis. — [IKControl.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/IKControl.yaml)
- `ChainRoot` is the highest part moved. "Avoid setting ChainRoot as the actual root of the character." `EndEffector` is a BasePart, Bone or Attachment whose pivot moves to the Target. A Target moved by physics or a script is re-solved every frame. — [IKControl.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/IKControl.yaml); [IK guide](https://create.roblox.com/docs/animation/inverse-kinematics.md)
- `Pole` defaults to nil. With nil, the solver auto-bends elbows and knees on arm and leg chains only; other chains may bend unpredictably without a Pole. — [IKControl.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/IKControl.yaml)
- `Weight` is 0-1 (default 1, clamped). Weight 0 does not fully disable the control because SmoothTime and Pole still act, so use `Enabled = false`. `SmoothTime` defaults to 0.05 s (critically damped spring; 0 means no smoothing). `Offset` and `EndEffectorOffset` default to identity. `Priority` defaults to 0; higher values solve later and can override. — [IKControl.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/IKControl.yaml)
- Methods: `GetChainCount()` (segments; 0 means an invalid chain; node indices 1..count+1), `GetChainLength()` (studs, max reach), `GetNodeLocalCFrame(i)` and `GetNodeWorldCFrame(i)` (1-based from ChainRoot), `GetRawFinalTarget()` and `GetSmoothedFinalTarget()`. — [IKControl.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/IKControl.yaml)
- Doc sample: Target is an Attachment on HumanoidRootPart, EndEffector is LeftHand, ChainRoot is LeftUpperArm, and the IKControl is parented to the Humanoid. — [IKControl page](https://create.roblox.com/docs/reference/engine/classes/IKControl)
- Limits: add a HingeConstraint for the elbow (attachments on ElbowRigAttachments, matching orientations; a red arrow means they conflict) and a BallSocketConstraint for the wrist (`LimitsEnabled`, `UpperAngle = 80`). Constraint attachments must match the joint, and the constraint must share the IKControl's parent Model. IK is suited to "feet interact realistically on different surfaces and slopes". — [IK guide](https://create.roblox.com/docs/animation/inverse-kinematics.md); [IKControl Joint Constraint beta](https://devforum.roblox.com/t/ikcontrol-joint-constraint-beta/2227050)

### Inferences
- Foot planting: one IKControl per leg (ChainRoot UpperLeg, EndEffector Foot, Type Position, or Transform to also match the slope). Each frame, raycast down from the foot and move a Target attachment to the hit point plus ankle height. Lower the root (HipHeight or root Transform) by the largest leg drop, and scale Weight down while airborne. Run it on the owning client.
- Look-at: Type LookAt, ChainRoot UpperTorso, EndEffector Head, with a low Weight on the torso control and a higher one on the head (using Priority) for a natural spread.

### Gaps
- The docs do not say whether IKControl results replicate, or how IK orders against AnimationTrack evaluation and PreSimulation Transform edits. IKControl appears to apply after animation, but no doc found confirms it.

## 7. Animation Graph, state machines, Adaptive Animation, Capture and AI generation

### Takeaway
Animation Graphs reached full release on Jul 15, 2026 and run in live games. They load like clips (same asset id path) and are driven by `track:SetParameter`. State machine nodes came later as a separate beta. Adaptive Animation (retargeting) is fully released. Body capture is video upload (R15, under 15 s), face capture uses a webcam, and Prompt-to-Animation is a roadmap item for Late 2026.

### Cited Findings
- Animation Graphs full release, Jul 15, 2026: nodes include Clip, Sequence, Random Sequence, Blend1D, Blend2D, Select, Priority Select, Mask (isolates joints), Over/Add/Subtract (layering and additive), and Graph Output. "You can swap a clip and a graph in your code, and they will function identically." "Your existing LoadAnimation scripts will continue to function." Graphs "run live in your active games", which removes the beta's Studio-only playback. "Graphs and their parameters replicate automatically in both Server and non-Server Authority modes." No runtime performance numbers were given. — [Full Release: Animation Graphs](https://devforum.roblox.com/t/full-release-animation-graphs-create-complex-character-motion-visually/4739840)
- Runtime: publish the graph to get an asset id, set it as `Animation.AnimationId`, run `Animator:LoadAnimation`, then `Play()`. Call `track:SetParameter("WalkSpeed", 16)`; multiple calls in one frame coalesce, last write wins. Who calls it: the server for NPCs, the client for player characters in Automatic mode, both in Server mode. Transitions support only Linear and CubicV2 easing. `PreviewInStudio` is not supported in Server authority. — [Graph Editor doc](https://create.roblox.com/docs/animation/graph-editor.md)
- State machines group animation nodes into named states (Idle/Walk/Run/Jump) with transitions on conditions and an Entry transition. The Graph Editor page says it is in beta, enabled under File > Beta Features > Animation Graph. A beta topic "Introducing State Machines and Luau Expressions for Animation Graphs" exists. A third-party blog says state machines entered Studio beta Oct 8, 2026 and are Studio-only while in beta (UNVERIFIED). — [Graph Editor state machines](https://create.roblox.com/docs/animation/graph-editor-state-machine); [gamineai blog (third-party)](https://gamineai.com/blog/stop-shipping-roblox-animation-graph-state-machines-to-live-2026)
- Bug report: the Animation Graph beta conflicts with R6 ragdoll recovery and corrupts joints. — [DevForum 4563859](https://devforum.roblox.com/t/animation-graph-beta-conflicts-with-r6-ragdoll-recovery-and-causes-rigjoint-corruption-after-combat-animations/4563859)
- Adaptive Animation plays one animation across custom rigs and proportions. It generates `HumanoidRigDescription` (plus `DigitsRigDescription` per hand), needs at least 15 joints mapped to Roblox's standard 15-joint skeleton, and has an Enforce T-pose tool. Studio Beta was May 5, 2026; full release about Jul 2, 2026. — [Adaptive Animation docs](https://create.roblox.com/docs/characters/adaptive-animation); [beta thread](https://devforum.roblox.com/t/studio-beta-adaptive-animation-seamlessly-play-animations-across-various-rigs/4116008?page=5); [Spring roadmap](https://devforum.roblox.com/t/creator-roadmap-2026-spring-update/4625473)
- Animation Capture: Body takes an uploaded video (single continuous shot, under 15 s, stable camera) and produces R15 keyframes. Face records from a webcam onto animation-compatible heads; a consent prompt is shown, and face animations cannot be imported. Both run from the Animation/Clip Editor. — [Animation capture doc](https://create.roblox.com/docs/animation/capture); [Live Animation Creator beta](https://devforum.roblox.com/t/live-animation-creator-beta/1908284/256)
- AI: "Prompt-to-Animation (Late 2026): Use text prompts to produce new complex avatar animations or modify existing ones." Shipped items: Animation Clip Editor Importer and full-body (finger) R15 avatars. — [Creator Roadmap 2026 Spring Update](https://devforum.roblox.com/t/creator-roadmap-2026-spring-update/4625473)

### Inferences
- For locomotion, a graph with Blend1D on speed, driven by SetParameter from the client, can replace the Animate walk/run blend and replicates without extra work. Combat moves can stay as plain clips on Action priorities.

### Gaps
- No official confirmation of the state machine beta date or of live-game support. Unknown whether Prompt-to-Animation has shipped as of Nov 2026. (The local Roblox Studio MCP exposes a `generate_animation` tool, so some AI generation exists in tooling; not researched.)

## 8. Performance

### Takeaway
The main costs are track churn, the number of animated rigs, and per-frame Lua that writes Transforms. The engine throttles remote characters by distance and budget unless you opt out.

### Cited Findings
- `Animator.PreferLodEnabled` defaults to true. The engine may lower evaluation frequency for remotely simulated characters based on distance, screen coverage and frame budget. Set it to false for important NPCs. `Workspace.ClientAnimatorThrottlingMode` overrides globally. `Animator.EvaluationThrottled` is true when the previous pose was reused this frame; skip procedural offsets then. — [Animator.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Animator.yaml)
- LoadAnimation creates a new track every call, and the cap is 256 per Animator. — [Animator.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Animator.yaml); [DevForum 2577096](https://devforum.roblox.com/t/2577096)
- Motor6D.Transform writes are batched in a parallel job, and joint and IK properties are Read Parallel. — [Motor6D.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Motor6D.yaml); [IKControl page](https://create.roblox.com/docs/reference/engine/classes/IKControl)
- Preload with `ContentProvider:PreloadAsync` to avoid a first-play hitch. — [AnimationTrack page](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack)
- AJU base upgrade has "little to no effect" on performance. Quaternion keyframe storage gives 40% memory and 30%+ mobile performance. — [AJU now live](https://devforum.roblox.com/t/avatar-joint-upgrade-for-physically-simulated-character-movement-is-now-live/4298561); [Runtime Changes](https://devforum.roblox.com/t/animation-engine-runtime-changes-and-fixes/1320674/1)
- `Animator:StepAnimations(dt)` is plugin or command-bar only, for edit-mode preview; LocalScripts and Scripts cannot call it. — [Animator.yaml](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/Animator.yaml)

### Inferences
- Many NPCs: keep animation on the server only where it must replicate, or play cosmetic NPC animation per client. Leave PreferLod on, and gate procedural PreSimulation work by distance and by EvaluationThrottled.

### Gaps
- No official numbers for per-rig animation cost or a recommended maximum count of simultaneous tracks.
