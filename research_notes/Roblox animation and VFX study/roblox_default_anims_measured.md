# Roblox default R15 animations, measured in Studio (2026-11-30)

Source: `AnimationClipProvider:GetAnimationClipAsync` on Roblox's own default Animate ids, read in "script testingg" (Edit). These are first-hand measurements, not web claims. Angles are `Pose.CFrame:ToEulerAnglesXYZ()` in degrees: p = pitch (X), y = yaw (Y), r = roll (Z). ty = Pose translation Y in studs. Sign convention seen in these clips: + pitch on an upper arm or upper leg = swung FORWARD; - pitch on a lower leg = knee FLEXED; + pitch on a lower arm = elbow bent.

## How they are built
- Every default clip is a KeyframeSequence **baked on every frame with Linear easing** (motion capture/baked curves, no sparse hand keys):
  - run 913376220: 24 fps, 16 keys, 0.625 s, looped. One stride = 0.667 s, so 1.5 strides/s and 3 steps/s at its authored speed (normalised speed 1 = 16 studs/s).
  - walk 913402848: 24 fps, 26 keys (some doubled times), 0.625 s, looped.
  - idle 507766666: 60 fps, 259 keys, 4.3 s, looped.
  - jump 507765000: 24 fps, 27 keys, 1.08 s, not looped.
  - fall 507767968: 24 fps, 20 keys, 0.79 s, looped.
- Fingers are animated too (idle and jump curl the fingers by up to about 70°).

## Default RUN, every frame (right side, plus left thigh)
| t | LowerTorso p/y/r, ty | UpperTorso | Head | R UpperArm | R LowerArm | R UpperLeg | R LowerLeg | R Foot | L UpperLeg |
|---|---|---|---|---|---|---|---|---|---|
| 0.00 | -7/-6/1, 0.00 | -13/14/0 | 20/-2/0 | 28/19/19 | 84 | 1 | -38 | 4 | 55 |
| 0.08 | -8/-2/0, +0.13 | -5/15/1 | 14 | 11/22/21 | 110 | -16 | -34 | -29 | 58 |
| 0.17 | -6/4/0, -0.05 | -10/6/3 | 17 | -8 | 93 | 3 | -99 | -26 | 50 |
| 0.25 | -9/9/-5, **-0.24** | -13/-8/8 | 20 | -25 | 70 | 59 | **-143** | -11 | 30 |
| 0.33 | -12/8/0, +0.06 | 0/-17/3 | 12 | **-65** | 86 | **71** | -107 | -4 | -15 |
| 0.38 | -12/8/0, +0.12 | 3/-17/2 | 10 | **-70** | 89 | 68 | -77 | -8 | -18 |
| 0.46 | -10/5/-1, +0.02 | -1/-12/2 | 15 | -44 | 84 | 38 | -3 | -7 | -4 |
| 0.54 | -9/-4/0, -0.16 | -14/5/0 | 23 | 1 | 71 | 38 | -49 | 19 | 24 |
| 0.62 | -7/-6/1, 0.00 | -13/14/0 | 20 | 28 | 84 | -2 | -38 | 4 | 55 |

Read-outs:
- **Pelvis:** leans forward 7-12°, twists ±9° (yaw), rises and falls twice per stride, from -0.24 to +0.13 studs (0.37 studs peak to peak).
- **Chest against hips:** the chest twists the other way at about twice the hips' amount: chest yaw +15 to -17 while the hips go -6 to +9.
- **Head:** pitched back +10 to +23° relative to the chest. It counters the chest so the gaze stays level.
- **Arms:**
  - The upper arm swings from +28 forward to -70 back, about 100° in all, and more backward than forward.
  - It is also yawed up to 23° and rolled out up to 24°, so the arm swings across the body, not straight.
  - The elbow never opens past 67° and closes to 110° on the forward swing.
- **Legs:**
  - The thigh goes from +71 forward to -19 back.
  - The knee folds up to **143°** on the swing (heel near the backside) and almost straightens (-3°) just before contact.
  - The foot goes from -31 to +20.
- **Opposition:** the right arm is furthest back (-70) when the right thigh is furthest forward (+71).

## Default WALK ranges (p = pitch, y = yaw, r = roll)
- LowerTorso: pitch -3 to 0, yaw -3 to 6, roll ±3, bob ty -0.16 to 0.01.
- UpperTorso: pitch -6 to -3, yaw -7 to 4.
- Head: pitch 3 to 8.
- UpperArm: pitch -9 to 12 (small); the swing is mostly in yaw (-65 to -14 left, 2 to 52 right), so arms swing across a relaxed body. Roll up to 28. LowerArm 27 to 82.
- UpperLeg: 3 to 53. LowerLeg: -93 to -2. Foot: -18 to 26.

## Default IDLE ranges (4.3 s loop)
- LowerTorso: still in rotation, but its height drifts from -0.20 to -0.08 (a slow breathing/weight dip).
- UpperTorso: pitch -7 to 0, yaw -5 to 12.
- Head: big, slow looks: yaw -43 to 55, pitch -18 to 8.
- Arms hang slightly bent (LowerArm 10 to 34). The knees stay soft (LowerLeg -49 to -24) and the thighs flexed 13 to 40: never locked straight.
- The fingers curl and relax (up to about 68°).

## Default JUMP ranges (1.08 s)
- LowerTorso height: -0.61 (crouch) to +0.87 (stretch).
- The arms throw up to +112° pitch.
- Thighs 2 to 72, knees to -95, chest pitch -18 to 0, head -25 to 8.

## Compared with my v623 procedural Kairos run
- Knee fold: mine peaks at 120°, Roblox's at 143°.
- Thigh back: mine reaches -32°, Roblox's -19°.
- Thigh forward: mine reaches +72-85°, Roblox's +71°.
- Arms: mine +55 to -65 in pitch only; Roblox adds yaw (across the body) and roll.
- Chest counter-twist: mine 11°, Roblox's about 17° against 9° of hip twist.
- Pelvis bob: mine is about 0.16 studs, Roblox's 0.37 studs peak to peak.

## Live Animate script (read from the character in Play, 2026-11-30, 28,802 chars)
- `jumpAnimDuration = 0.31`, `toolTransitionTime = 0.1`, `fallTransitionTime = 0.2`.
- Fades (`playAnimation` calls): walk 0.2, idle 0.2 (0.1 on one path), jump 0.1, climb 0.1, fall 0.2, swim 0.4, swimidle 0.4, sit 0.5, toolnone 0.1 at Idle priority.
- Moving counts only above 0.75 × heightScale studs/s (`speedThreshold`).
- `setRunSpeed`: speed goes through `rootMotionCompensation` (speed / 16 / heightScale), then:
  - At 0.5 or below, only walk plays (weight 1), time-warped by speed / 0.5.
  - Between 0.5 and 1, walk fades out and run fades in linearly; both play at time-warp 1.
  - At 1 or above, only run plays, time-warped by speed / 1.
  - The other track keeps a "smallButNotZero" weight rather than 0.
  - Both tracks are always playing; only their weights and speeds change.
- So at WalkSpeed 58-86 the default run plays at 3.6-5.4x (confirmed).
