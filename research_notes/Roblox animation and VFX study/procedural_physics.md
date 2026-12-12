# Procedural and Physics-Based Character Animation in Roblox: A Technical Cookbook

Researched 2026-11-30. Roblox doc pages fetched through their `.md` variants, since the HTML reference pages came back as stubs. Anything marked "background knowledge" is standard math or my prior knowledge that I did not re-verify this session. Treat those parts as unsourced.

## Springs and damping (critically damped springs, second-order dynamics f/zeta/r, secondary motion, tuning)

### Takeaway
Use two spring tools. The first is the exact critically damped spring parameterised by **halflife** (Holden). It is stable at any dt and is used for smoothing, follow, inertialization and aim. The second is t3ssel8r's **second-order dynamics** (f, zeta, r) when you want personality: overshoot, anticipation or wobble on heads, tails, weapons and capes. Clamp k2 for stability and handle rotations with a quaternion variant that flips the target to the shorter path.

### Cited Findings
- **Exact damper, frame-rate independent:** `x = lerp(x, g, 1 - 2^(-dt/halflife))`. This replaces the naive `lerp(x, g, k*dt)`, which depends on dt. Fast approximation: `exp(-x) ≈ 1/(1 + x + 0.48x² + 0.235x³)` — [Holden, Spring-It-On](https://theorangeduck.com/page/spring-roll-call)
- **Spring damper (semi-implicit Euler):** `v += dt*s*(g-x) + dt*d*(q-v); x += dt*v`. This becomes unstable for large dt or stiff parameters. The exact solution has under-, critically and over-damped cases — [Holden](https://theorangeduck.com/page/spring-roll-call)
- **Parameter conversions:** `d = 4·ln2/halflife`, `s = (2πf)²`, damping ratio `ζ = d/(2√s)`. ζ<1 is under-damped, ζ=1 critical, ζ>1 over-damped — [Holden](https://theorangeduck.com/page/spring-roll-call)
- **Critically damped exact update** (x, v, goal x_g, goal velocity v_g, halflife):
  `y = 2·ln2/halflife; j0 = x - x_g; j1 = v + j0*y; e = exp(-y*dt); x = e*(j0 + j1*dt) + x_g; v = e*(v - j1*y*dt)`. This is the zero-goal-velocity form. With goal velocity, use `c = x_g + 4*v_g/d` in place of x_g — [Holden](https://theorangeduck.com/page/spring-roll-call)
- **Other Holden variants:**
  - Double spring: two chained springs at halflife/2 each, for an S-curve start and end.
  - Timed spring: reaches the goal at a given time. Lag is `halflife/ln2`.
  - Velocity spring: approaches at a fixed speed.
  - Quaternion springs: use the angle-axis difference.
  - Extrapolation: `x + (v/y)(1 - e^(-y·dt))`.
  - Source: [Holden](https://theorangeduck.com/page/spring-roll-call)
- **Inertialization via a decay spring:** at the moment of a clip switch, store `off_x = (src_x + off_x) - dst_x` and `off_v = (src_v + off_v) - dst_v`. Each frame, decay the offset toward 0 with the zero-goal spring and output `in + off`. No transition time needs storing — [Holden](https://theorangeduck.com/page/spring-roll-call)
- **t3ssel8r second-order dynamics:** f = natural frequency (ωn = 2πf), ζ = damping, r = response, which scales the transfer-function zero. r=0 is a plain spring. r=1 follows the target immediately. r>1 overshoots. r<0 moves backwards first, giving anticipation. Integrated with semi-implicit Euler — [Patreon notes via search](https://www.patreon.com/posts/procedural-video-82487305); [VRChat port docs](https://chemicalcrux.github.io/vrc-docs/docs/code/best.crux.animator-dynamics/sources/second-order-dynamics); [video](https://yt.dorper.me/v/yt/KPoeNZZ6H4s)
- **Constants and update for second-order dynamics:**
  - Constants: `k1 = ζ/(πf)`, `k2 = 1/(2πf)²`, `k3 = r·ζ/(2πf)`.
  - Input velocity `xd = (x - xPrev)/dt`, unless you supply it.
  - Stable clamp: `k2s = max(k2, dt²/2 + dt·k1/2, dt·k1)`.
  - Update: `y += dt·yd; yd += dt·(x + k3·xd - y - k1·yd)/k2s`.
  - Quaternion variant: negate the target if `dot(q, target) < 0`, then normalise.
  - Source: [Andicraft gist](https://gist.github.com/Andicraft/ab605dda924a0321e755abf8f573ebd7)
- **Roblox community library:** a DevForum resource implements the same dynamics as an open-source module — [Calculon Episode 4](https://devforum.roblox.com/t/calculon%E2%84%A2-episode-4-dynamics-beyond-interpolation-using-post-grad-mathematics-free-open-source/4618297)
- **IKControl.SmoothTime uses a critically damped spring internally.** The default is 0.05 s and 0 disables it. This is the same spring idea built into the engine — [IKControl reference](https://create.roblox.com/docs/reference/engine/classes/IKControl.md)
- **AnimationConstraint has physical spring parameters:**
  - LinearStrength and AngularStrength run 0 to 1, where 1 means 60 Hz. Values well above 1 destabilise the simulation.
  - LinearDamping and AngularDamping are damping ratios ζ: 1 is critical and below 1 oscillates.
  - Source: [AnimationConstraint reference](https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint.md)

### Inferences
- **Luau port of second-order dynamics** (from the gist math). Works per-number, or per-Vector3 since Vector3 supports + - * /:
  ```lua
  local SOD = {}; SOD.__index = SOD
  function SOD.new(f, z, r, x0)
    local w = 2*math.pi*f
    return setmetatable({k1=z/(math.pi*f), k2=1/(w*w), k3=r*z/w, xp=x0, y=x0, yd=x0*0}, SOD)
  end
  function SOD:Update(dt, x, xd)
    if dt <= 0 then return self.y end
    xd = xd or (x - self.xp)/dt; self.xp = x
    local k2 = math.max(self.k2, dt*dt/2 + dt*self.k1/2, dt*self.k1)
    self.y += dt*self.yd
    self.yd += dt*(x + self.k3*xd - self.y - self.k1*self.yd)/k2
    return self.y
  end
  ```
- **Tuning starting points** (background knowledge, from t3ssel8r's examples; tune by eye):

  | Use | f | ζ | r |
  |---|---|---|---|
  | Head look-follow | ~2 | 0.6–0.8 | 0–0.5 |
  | Weapon sway or recoil return | 3–5 | 0.4–0.6 | 1–2, snappy with overshoot |
  | Tail or cape bones | 1–2 | 0.2–0.4 | 0, floppy |
  | Anticipation (wind-up before a move) | — | — | -0.5 to -1 |

  Use the halflife spring when you want "no personality, just smooth".
- **Secondary motion recipe:**
  - Each frame, feed the spring the bone's target world position or orientation from the animation.
  - Take the lagged spring output and convert it to a local rotation offset relative to the animated pose.
  - Write that offset into Transform.
  - For chains (tail, cape), use one spring per bone and feed each child the parent's output, so the lag cascades.
- **Rotations:** spring the look direction vector (Vector3) and rebuild the CFrame with `CFrame.lookAt`. This avoids building a full quaternion spring. Quaternion springs per Holden use the angle-axis of `q_goal * q⁻¹`.

### Gaps
- I could not open t3ssel8r's Patreon notes directly. The pole-zero-matching variant for large dt (mentioned in the video) is not in the gist, and I did not verify it.

## Procedural layering on top of keyframed clips (additive offsets, lean, look-at, aim, breathing; Animator ordering, avoiding accumulation)

### Takeaway
The Animator overwrites joint `Transform` every frame **after RunService.PreAnimation and before PreSimulation**. Write procedural offsets in **PreSimulation**, multiplying onto the freshly animated Transform (`joint.Transform = joint.Transform * offset`). Because the Animator rewrites Transform each frame, nothing accumulates, provided you never read back last frame's procedural result. On upgraded avatars, the joint is an **AnimationConstraint** rather than a Motor6D.

### Cited Findings
- **Motor6D.Transform:** "The internal CFrame that is manipulated when a Motor6D is being animated." It is recommended for custom animation instead of C0/C1. The Animator overwrites it "after RunService.PreAnimation and before RunService.PreSimulation". It "can be set manually using RunService.PreSimulation". Writes are batched in a parallel job after PreSimulation, just before physics — [Motor6D reference](https://create.roblox.com/docs/reference/engine/classes/Motor6D.md)
- **Motor6D is superseded for avatars.** It is "Superseded by AnimationConstraint for avatar/character rigs". With AvatarJointUpgrade, R15 players spawn with AnimationConstraints, so `FindFirstChildOfClass("Motor6D")` finds nothing. Motor6D is still fine for mechanical rigs — [Motor6D reference](https://create.roblox.com/docs/reference/engine/classes/Motor6D.md)
- **AvatarJointUpgrade** (announced 2026-01-26, live):
  - R15 gets AnimationConstraint plus BallSocketConstraint.
  - Setting C0/C1/Part0/Part1 on these joints **errors**; use Attachments instead. `IsA("Motor6D")` checks fail.
  - Phase 2 (default Enabled, breaking) is targeted for H2 2026. Phase 3 removes the opt-out.
  - It only applies to player-spawned or HumanoidDescription characters, not existing NPCs.
  - Source: [DevForum announcement](https://devforum.roblox.com/t/avatar-joint-upgrade-for-physically-simulated-character-movement-is-now-live/4298561)
- **AnimationConstraint.Transform** is "The internal CFrame that is manipulated when the constraint is being animated", which the Animator overwrites each frame — [AnimationConstraint reference](https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint.md)
- **IKControl is another layer.** It overrides the animated pose for the parts between ChainRoot and EndEffector, blended by Weight (0–1). Priority orders multiple controls, and higher values resolve later. Offset can be animated for procedural motion such as typing on a keyboard — [IKControl reference](https://create.roblox.com/docs/reference/engine/classes/IKControl.md)
- **Animation Graph additive layers.** The Graph Editor has an **Add** node (Base plus Additive inputs), and parameters are driven via `AnimationTrack:SetParameter(name, value)` — [Graph Editor docs](https://create.roblox.com/docs/animation/graph-editor)

### Inferences
- **Layering template** (client, LocalScript; handles both joint types):
  ```lua
  local function getJoint(part, name) -- AnimationConstraint on upgraded rigs, else Motor6D
    return part:FindFirstChild(name)  -- e.g. UpperTorso.Waist / Head.Neck; check IsA("AnimationConstraint") or IsA("Motor6D")
  end
  RunService.PreSimulation:Connect(function(dt)
    local lean = leanSpring:Update(dt, targetLean)              -- spring-smoothed scalar
    waist.Transform = waist.Transform * CFrame.Angles(0, 0, lean) -- post-multiply = local space of the joint
    neck.Transform  = neck.Transform * lookOffset              -- look-at offset in joint space
  end)
  ```
- **Order of operations** (background knowledge, consistent with the docs above):
  - Animator writes the clip pose.
  - Your PreSimulation offsets apply.
  - IKControl resolves, and its documentation says it overrides the chain it controls.
  - Physics runs.
  - Avoid writing Transform from RenderStepped or Heartbeat. The Animator will overwrite it, or you are a frame late.
- **Lean or bank:** take the angle from the lateral acceleration, or from the signed angle between velocity and the desired move direction, clamped to about ±15°. Smooth it with a halflife spring of about 0.1–0.15 s, then apply it to the root or waist joint.
- **Breathing:** a sine offset at 0.2–0.3 Hz on the waist pitch and the clavicle or upper arm, a few tenths of a degree.
- **Aim offset:** split the yaw and pitch toward the aim point across the waist (≈40%), neck (≈60%) and arm joints. Compute it in each joint's parent space; see the rotation section.
- **Never** do `joint.Transform = joint.Transform * offset` with state carried over from last frame on a joint the Animator does NOT drive (no track touching it). There the Transform persists and the offset compounds. Store the base pose yourself and write `base * offset`.

### Gaps
- I did not find an official statement on whether IKControl resolves before or after user PreSimulation writes. Test it empirically.
- The RunService reference page content did not load (only signatures came back).

## IK (two-bone math, foot planting, hand IK to weapons, IKControl patterns and gotchas, FABRIK/CCD)

### Takeaway
For most limbs, use the built-in **IKControl**. Choose a Type (Transform, Position, Rotation or LookAt), set ChainRoot to the upper arm or upper leg (never the character root), and give it a Pole for knee or elbow direction. Put Weight and SmoothTime under spring control. Hand-roll two-bone or FABRIK only for custom chains or full control.

### Cited Findings
- **IKControlType values:** Transform (0), Position (1), Rotation (2), LookAt (3) — [enum reference](https://create.roblox.com/docs/reference/engine/enums/IKControlType)
- **IKControl properties:**
  - ChainRoot: "Avoid setting ChainRoot as the actual root of the character because that produces unrealistic results."
  - EndEffector: a BasePart, Motor6D, Bone or Attachment.
  - Target: any CFrame source, re-read every frame.
  - Pole: "the underlying solver will make the parts bend towards it". If nil, it auto-picks elbow or knee for arms and legs, but other chains may bend wrong.
  - Weight: 0–1. It does not disable the control; use Enabled for that.
  - SmoothTime: default 0.05, a critically damped spring.
  - Priority: higher values resolve later.
  - EndEffectorOffset: changes which effector axis points at the target.
  - LookAt type: the forward axis by default.
  - Source: [IKControl reference](https://create.roblox.com/docs/reference/engine/classes/IKControl.md)
- **Quick setup:** an Attachment on the HumanoidRootPart as the Target, the IKControl parented under the Humanoid, Type Transform, EndEffector LeftHand, ChainRoot LeftUpperArm — [IK guide](https://create.roblox.com/docs/animation/inverse-kinematics)
- **Joint limits via constraints:**
  - Use a HingeConstraint on the elbow or knee and a BallSocketConstraint with LimitsEnabled on the wrist (example UpperAngle 80).
  - Constraint attachments must sit on the same parts as the joint's Part0/Part1 and match C0/C1.
  - The constraint and the IKControl must share the same parent Model.
  - A red arrow in the constraint visual means the orientations conflict.
  - Source: [IK guide](https://create.roblox.com/docs/animation/inverse-kinematics)
- **IKControl history:** beta 2022-09-28. Works on R15, R6, Rthro and skinned meshes. Runtime-creatable. Parent it to a Humanoid or AnimationController — [beta announcement](https://devforum.roblox.com/t/inverse-kinematics-control-instance-for-animation-is-now-in-beta/1999010)
- **Foot planting** (from search snippets):
  - Raycast per foot and point the leg IK target at the hit.
  - Roblox IK engineers advise annotating clips with events or markers for when the foot is planted, and warn about timing when raycasting from the pre-IK animated foot position.
  - IKControls created in a LocalScript do not replicate, so do it client-side for each visible character.
  - R6 results with IKControl are reported as poor; R15 works.
  - Sources: [Using IKControl to make Footplant](https://devforum.roblox.com/t/using-ikcontrol-to-make-footplant/2186480), [Procedural Foot-Planting with IKControls](https://devforum.roblox.com/t/procedural-foot-planting-with-ikcontrols/2190661), [R6 IKPF](https://devforum.roblox.com/t/r6-ikpf-inverse-kinematics-procedural-footplanting/1472311?page=2), [open-source R15 IKPF](https://devforum.roblox.com/t/free-r15-ikpf-system-inverse-kinematics-procedural-footplanting/706574/1)

### Inferences
- **Two-bone IK math** (standard law of cosines; background knowledge, not from a fetched source):
  - Let upper length a, lower length b, and root-to-target distance d. Clamp d to `[|a-b|+ε, a+b-ε]`.
  - Root angle off the target line: `α = acos((a² + d² - b²)/(2ad))`.
  - Interior knee or elbow angle: `β = acos((a² + b² - d²)/(2ab))`. Bend = π - β.
  - The bend plane is spanned by (target - root) and (pole - root).
  - Upper bone direction = rotate (target - root).Unit by α about the plane normal toward the pole.
  - Then convert the world bone CFrames to joint Transforms: `Transform = (Part0.CFrame * C0):Inverse() * desiredPart1World * C1:Inverse()`. On AnimationConstraint, use Attachment0/1 CFrames in place of C0/C1.
- **Foot planting recipe:**
  - Each frame, per foot, raycast down from the hip-height point above the animated foot, excluding the character.
  - Set an Attachment Target at the hit position plus the ankle height.
  - Align the foot up axis to the hit normal: `CFrame.fromMatrix(pos, right, normal)`.
  - Lower the hip (root or HipHeight offset) by the larger of the two leg drops, so the low foot can reach.
  - Fade IK Weight to 0 in the air and during swing phases (from markers or foot height).
  - For stairs, raycast slightly ahead of the foot (velocity × small dt) and clamp the step-up.
- **Hand IK to weapons:**
  - Put an Attachment "LeftGrip" on the weapon model.
  - IKControl Type Transform: EndEffector LeftHand, ChainRoot LeftUpperArm, Target LeftGrip, Pole an Attachment behind and below the elbow.
  - The right hand stays animated. Weight 1 while holding, spring to 0 on reload or unequip.
- **FABRIK** (Aristidou & Lasenby 2011; background knowledge) for tails and tentacles:
  - Backward pass: set the tip to the target. For each joint toward the root, `p_i = p_{i+1} + (p_i - p_{i+1}).Unit * len_i`.
  - Forward pass: pin the root, then `p_{i+1} = p_i + (p_{i+1} - p_i).Unit * len_i`.
  - Repeat 5–10 times or until the error is below ε.
  - Then orient each segment with `CFrame.lookAt(p_i, p_{i+1})` and convert to Bone or joint transforms.
- **CCD:** from the tip-most joint to the root, rotate each joint so the effector points at the target. It is cheaper but curls toward the tip. Good for tentacles grabbing things.
- **Follow-the-leader tails with no target:** pull each point to `parent + (p - parent).Unit*len` each frame. Add spring lag for whip.
- **Gotcha:** IKControl on a part whose joint has a BallSocket and IsKinematic=false (ragdoll) behaves unpredictably. Disable IK while ragdolled (inference).

### Gaps
- I could not confirm whether IKControl respects AnimationConstraint-based joints identically to Motor6D joints after AvatarJointUpgrade. Test this.
- I did not fetch the full Roblox staff post with marker-based foot-plant guidance; that content came from search snippets.

## Procedural locomotion (stride/phase from distance, foot placement prediction, multi-legged walkers, body bob, starts/stops)

### Takeaway
Drive the gait phase from **distance travelled, not time** (Rosen's "wheel" idea). Step a foot when its planted point is further than a threshold from its rest point, predicting the rest point ahead by velocity. Keep diagonal legs in alternating groups. Derive body height and tilt from the average of the feet.

### Cited Findings
- **Rosen's talk:** GDC 2014 Animation Bootcamp "An Indie Approach to Procedural Animation" (Wolfire). It uses simple procedural techniques to get fluid, interactive animation from very few keyframes (Overgrowth, Receiver, Black Shades) — [Unity forum link to talk](https://discussions.unity.com/t/an-indie-approach-to-procedural-animation-gdc-video-talk/538228); [GDC Vault](https://gdcvault.com/play/1020583)
- **Rosen's later Gibbon work** models the centre of mass first, then maps it to a 5-point rig, then to a 14-point rig with IK — [Game Developer deep dive](https://www.gamedeveloper.com/programming/deep-dive-physics-based-animation-in-i-gibbon-beyond-the-trees-i-)
- **Overgrowth** blends keyed poses with procedural work rather than being purely procedural — [polycount discussion via search](https://polycount.com/discussion/comment/2093086)
- **A DevForum community tutorial exists** for procedural animation — [Procedural Animation thread](https://devforum.roblox.com/t/procedural-animation/4014790) (not opened)

### Inferences
- **Stride from distance** (background knowledge of the Rosen talk; verify against the video):
  - `phase = (phase + speed*dt / strideLength) % 1`.
  - `strideLength` grows with speed (e.g. `lerp(2, 5, speed/maxSpeed)` studs), so cadence rises sub-linearly.
  - Play the walk clip with `track.TimePosition = phase * track.Length` and speed 0, or set `track:AdjustSpeed(speed/clipNativeSpeed)`.
  - This stops foot sliding.
- **Body bob:** `rootOffsetY = -bobAmp * |sin(2π·phase)|` (two dips per cycle). Sway: `sin(2π·phase) * swayAmp` on the roll axis. Scale both by speed/maxSpeed.
- **Multi-legged walker (spider)**, per leg:
  - Keep a `planted` world point and a `rest` point in body space.
  - Predict the rest point: `restWorld + velocity * stepTime * 0.5`, then raycast it to the ground.
  - If `(planted - predicted).Magnitude > stepThreshold` and the opposite group is grounded, start a step.
  - Over `stepTime` (≈0.1–0.2 s), lerp the foot from the old to the new point with an arc: `+ up * sin(π·t) * stepHeight`.
  - Legs use two-bone IK or FABRIK to the foot point.
  - Body height = average foot height + rest height. Body up = normal of a plane fitted to the feet (cross of diagonals), spring-smoothed.
- **Starts and stops:**
  - Anticipation on start: second-order dynamics with r<0 on the root lean, or a short lean-back.
  - Overshoot on stop: ζ≈0.5 on the torso pitch.
  - When stopping, finish the current step and then plant both feet. Do not freeze mid-stride.
- **Roblox wiring:** run on the client per visible character in PreSimulation (or with IKControl Targets updated there). The server only replicates velocity and position.

### Gaps
- I could not retrieve the Rosen talk's exact technical content (keyframe counts, interpolation curves); the summary above is from memory.
- I did not open specific DevForum spider-walker showcases.

## Active ragdolls and physics animation (BallSocket replacement, blending, get-up, AlignOrientation active ragdoll)

### Takeaway
In 2026 the native route is **AvatarJointUpgrade**. R15 joints become AnimationConstraint plus BallSocketConstraint. Set `IsKinematic=false` (with MaxTorque, AngularStrength and AngularDamping) for physically driven, still-animated joints: an "active ragdoll". Disable or weaken the AnimationConstraints for a limp ragdoll. The legacy route is replacing Motor6Ds with BallSocketConstraints plus an AlignOrientation per limb, which is driven from a hidden animated clone.

### Cited Findings
- **AnimationConstraint:** "Aligns two BaseParts with an animate-able kinematic or force-based joint".
  - `IsKinematic=true` follows Transform perfectly.
  - `false` follows with forces and torques capped by MaxForce and MaxTorque.
  - It enables "ragdoll physics, arm strength, and other physically simulated character movement without rebuilding the rig".
  - Source: [AnimationConstraint reference](https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint.md)
- **AvatarJointUpgrade:**
  - Joints default to IsKinematic=true. Setting false makes them respond to physics within their limits.
  - Disabling or weakening the AnimationConstraints lets the BallSockets tumble the character.
  - The example disables `CharacterBreakJointsOnDeath` for an instant death ragdoll.
  - Known issue: choppy replication on remote characters that mix kinematic and physical joints while the torso is animated.
  - R6 is unsupported; add the constraints by script instead.
  - Source: [announcement](https://devforum.roblox.com/t/avatar-joint-upgrade-for-physically-simulated-character-movement-is-now-live/4298561)
- **Community active-ragdoll findings:**
  - BallSocketConstraints have no actuators, so pair each with an AlignOrientation.
  - One tutorial drives each limb's AlignOrientation from a hidden animated clone and prefers AlignOrientation over SpringConstraint or AlignPosition.
  - Loose limbs collapse unless they are stiff.
  - AlignOrientation alone can lock the facing.
  - Sources: [muscles/forces thread](https://devforum.roblox.com/t/musclesforces-with-constraint-rigs/104294/4), [How to achieve active ragdoll](https://devforum.roblox.com/t/how-to-achieve-active-ragdoll-in-roblox/3146642), [Active Ragdoll example](https://devforum.roblox.com/t/active-ragdoll-example-and-testplace-pls-submit-feedback/2419449), [floppy character stand up](https://devforum.roblox.com/t/how-do-i-make-my-floppy-character-stand-up-properly/3552132)
- **Get-up and fling problems:** setting the Humanoid to the GettingUp state on the client is suggested. Another suggestion is to play a get-up animation while the joints stay physics-controlled during the transition (search snippets, unverified) — [ragdoll-standing transition](https://devforum.roblox.com/t/how-do-i-make-a-ragdoll-standing-transition-smoother/3171976), [Ragdoll flinging when gets up](https://devforum.roblox.com/t/ragdoll-flinging-when-gets-up/1601326)

### Inferences
- **Native active ragdoll** (AJU):
  - On hit, set the limb joints to `IsKinematic=false`. Tune `AngularStrength` (0.3–0.8) and `AngularDamping` (≈1).
  - Keep the Animator playing, so limbs chase the animated pose but get knocked around.
  - Ramp the strength back to 1 and then set IsKinematic=true to recover.
  - Hit reaction = an impulse on the hit part plus a strength dip on that chain.
- **Full ragdoll:**
  - Set Humanoid state Physics (or disable GettingUp and Running states) on the network owner.
  - Disable the AnimationConstraints or set MaxTorque=0.
  - Keep the HumanoidRootPart non-colliding or massless to avoid flings.
  - Set network ownership to the player for their own character.
- **Get-up blend:**
  - Choose a face-up or face-down get-up clip from `UpperTorso.CFrame.LookVector.Y`.
  - Teleport the HumanoidRootPart under the pelvis, aligned to its yaw.
  - Start the clip at time 0 with the joints kinematic.
  - Inertialize the pose difference (Holden's offset decay) or ramp AngularStrength from low to high over ~0.3 s, rather than snapping.
- **Legacy (Motor6D) ragdoll:** for each Motor6D, create Attachments at C0 and C1, a BallSocketConstraint (LimitsEnabled, TwistLimitsEnabled) and optionally an AlignOrientation (RigidityEnabled false, MaxTorque tuned). Then set `Motor6D.Enabled=false`.

### Gaps
- I found no official Roblox get-up recipe. The AJU post does not cover getting up.
- I did not verify AnimationConstraint strength values numerically in Studio.

## Rotation math pitfalls (Euler order, gimbal lock, slerp, CFrame:Lerp, parent vs local space, accumulation)

### Takeaway
Compose rotations with CFrame multiplication, not Euler-angle addition. **Post-multiply** (`cf * rot`) to rotate in local space and **pre-multiply** (`rot * cf`) for world or parent space. Re-derive per-frame offsets from the clean animated base every frame. Use `CFrame:Lerp` (which slerps rotation) or a spring for smoothing, made frame-rate independent with the exact damper alpha.

### Cited Findings
- **Quaternion interpolation:** flip the target quaternion when the dot product is negative to take the shorter path, and normalise after integrating — [Andicraft gist](https://gist.github.com/Andicraft/ab605dda924a0321e755abf8f573ebd7)
- **Smoothing alpha:** `alpha = 1 - 2^(-dt/halflife)` makes lerp-based smoothing frame-rate independent; constant-alpha lerp is not — [Holden](https://theorangeduck.com/page/spring-roll-call)
- **Joint Transform is relative to the joint frame.** Transform is the joint-space offset recommended over C0/C1 — [Motor6D reference](https://create.roblox.com/docs/reference/engine/classes/Motor6D.md)

### Inferences (background knowledge of the Roblox CFrame API)
- `CFrame.Angles(x, y, z)` applies Z, then Y, then X (= `fromEulerAnglesXYZ`). `CFrame.fromOrientation(x, y, z)` uses YXZ order (Roblox Orientation). YXZ is the safest for yaw/pitch aim because pitch is applied in the yawed frame. Gimbal lock appears at pitch ±90°.
- `CFrame:Lerp` interpolates rotation spherically, so it is fine for small or medium deltas. For springs, operate on axis-angle: `local axis, ang = (goal * cur:Inverse()):ToAxisAngle()`.
- **World rotation in joint space:** to apply a world-space rotation R to a joint, convert it into the joint's parent frame: `local Rl = jointWorld:Inverse() * R * jointWorld` (rotation part only), then `Transform = Transform * Rl`. This is the classic bug when aim offsets go sideways on a leaning torso.
- **Look-at in joint space:** convert the world target into Part0 space with `(Part0.CFrame * C0):PointToObjectSpace(target)`, then build the rotation from that local direction.
- **Accumulation bug:** `Transform *= CFrame.Angles(...)` on a joint that no track animates grows unbounded each frame. Write `Transform = base * offset`, where `offset` comes from springs and state rather than from the previous Transform. The same applies to C0: cache the original C0 once.
- **Normalise CFrames** that are integrated over time (`cf:Orthonormalize()`) to prevent drift.

### Gaps
- I did not fetch the Roblox CFrame reference to quote the Euler-order documentation verbatim.

## Animation Graphs in Roblox (state machines, blend spaces)

### Takeaway
Roblox now has a node-based **Animation Graph Editor** (Avatar tab, Graph Editor). Its nodes include Clip, Add (additive), Select/Priority Select/Sequence/Random Sequence, a State Machine, and Graph Output Pose. Graphs publish as an AnimationGraphDefinition asset that you load like an Animation and drive with `AnimationTrack:SetParameter`. Docs were updated October 2026. I found no blend-space (1D/2D) node documentation.

### Cited Findings
- **Graph Editor nodes:** Clip (Animation ID, weight, speed, play mode), Add (Base + Additive), Select, Priority Select, Sequence, Random Sequence, Graph Output Pose, and Parameter nodes. The full list is in `Enum.AnimationNodeType` — [Graph Editor](https://create.roblox.com/docs/animation/graph-editor)
- **Playing a graph from Luau:**
  - Create an `Animation` with the published graph's AnimationId.
  - `animator:LoadAnimation(anim)`, then `track:Play()`.
  - `track:SetParameter("humanoidSpeed", speed)`, e.g. from a RunService.Stepped loop.
  - Use `GetMarkerReachedSignal` for markers that reach the top of the graph.
  - Source: [Graph Editor](https://create.roblox.com/docs/animation/graph-editor)
- **Replication:**
  - `Workspace.AuthorityMode` sets the mode. In Automatic mode, SetParameter replicates with a delay, and multiple sets in one frame are last-writer-wins. In Server mode, the server simulates and the owner predicts.
  - "Create Animate script" generates an Animate ModuleScript with RunClient and RunServer.
  - Transition easing supports only Linear and CubicV2.
  - PreviewInStudio is not supported in Server authority mode.
  - Source: [Graph Editor](https://create.roblox.com/docs/animation/graph-editor)
- **State machines:**
  - States can be clips, blend nodes or nested state machines, and input names must match state names. EntryState sets the starting state.
  - Transitions have From/To (an unset From means Any) and a Duration (default 0.15 s).
  - Conditions are an Expression (e.g. `not Grounded`, `Speed >= 12`) or Finished (Finished or BeforeFinished).
  - Priority runs 0–65535; ties are chosen randomly.
  - The OnceAndHold play mode is needed for Fall and Land holds.
  - Events pass through only from the active state.
  - Source: [Graph Editor state machines](https://create.roblox.com/docs/animation/graph-editor-state-machine)

### Inferences
- Procedural layers (springs, IK, lean) still go on top in PreSimulation. The graph replaces Animate-script state logic and clip blending, not procedural motion.
- Use parameters like Speed, Grounded and AimPitch from gameplay code. Set them once per frame to avoid the last-writer-wins issue.
- The Add node is the official way to do authored additive layers (breathing or recoil clips) over locomotion.

### Gaps
- There is no documentation found for 1D/2D blend-space nodes, layer masks or an IK node in the graph. The beta or release status and exact release date are not stated on the fetched pages.
- I did not fetch the `Enum.AnimationNodeType` list.
