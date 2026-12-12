# AnimLab practice loops: lessons (2026-11-30)

Five practice loops in "script testingg" (saved v632), each built with `ReplicatedStorage.AnimLab`. Each loop: key poses -> bake every frame at 60 fps -> preview with no upload -> numbers -> quarter-speed film -> fix.

## The workflow that worked
1. **Write key poses**, with an easing on every segment and a per-part `lag` (in frames) for overlap down the chain.
2. **Check the numbers first** (`L.analyze`): ranges, pops (jerk spikes), dead holds, left/right twinning, loop seam.
3. **Freeze key frames and measure world positions** (track at speed 0, `TimePosition` set, then read the parts in HRP space). Check where the fist lands, where the hands are at the top, the sole heights and the silhouette span.
4. **Plant the feet** with `L.plant(spec, rig, {skip = airborne keys})`. It uses forward kinematics, the real floor, a bisected knee and a flat sole.
5. **Film at quarter speed** (`speed = 0.25`). Studio capture runs at about 11 fps, so fast moves are invisible at full speed. Run the idle underneath at Idle priority, or the rig snaps to a T-pose between clips.

## Loop 1: combat idle (1.6 s loop)
- **First version:**
  - 16-frame dead hold: every part shared the same key times with cubic ease-in-out, so the whole body stopped together.
  - Legs in sync (correlation 1.0).
  - Too upright.
- **Fix:** sine easing (shorter dwell at each end), the head and the back leg on their own key times, and a lower stance.
- **Result:** dead hold 0, legs correlation 0.56, seam 0.
- **Found later (Loop 3):** the front foot was 0.1 studs into the floor and the back foot 0.6 studs above it. Fixed by `plant()`: every foot now sits within 0.08 studs of the floor.

## Loop 2: M1 cross (0.62 s; Hit marker at 0.21, Cancel at 0.30)
- **The contact sheet looked plausible, but the measurement showed the fist landing at waist height (y -0.1) and off to the right (x 1.7).**
- **Cause:** the chest yaw sign was backwards. +yaw on the UpperTorso brings the RIGHT shoulder forward, so a right cross needs the chest at about +26 at contact.
- **Fix:** chest +26 and arm pitch 124 at contact, giving the fist at (0.4, 0.7, -2.6): centred, face height, in front.
- **Timing:** windup 0.07 s eased "out", strike eased "in" (speed rising into contact), held through a 0.06 s window, then a slow "out" recovery.
- **Overlap order:** hips, chest +2 frames, shoulder +3, elbow +4, fist +5 (60 fps).

## Loop 3: heavy two-handed slam (1.15 s; Hit marker at 0.59)
- **The measurements caught two problems:**
  - At the top, the hands were behind the head (z +1.9): arm pitch 170 plus an arched back over-rotates. Arms at 145 instead.
  - The knees snapped into the squat at 3,400°/s. Fix: legs start folding 0.08 s before impact and keep absorbing 0.06 s after it, eased "out". Peak dropped to 2,300°/s and reads as weight.
- **Hitstop:** freeze for 0.15 s on the Hit marker (`AdjustSpeed(0)`, then resume).
- **Arms:** a two-handed move can twin (correlation 0.9). Two frames of offset between the arms is enough.

## Loop 4: dash (0.75 s; markers Go, Brake, Cancel)
- **Readability:** the silhouette ratio (front-to-back span / height) is 1.31 on the travel pose (long and low) and 0.44 on the brake (tall and braced).
- **Contacts:** `plant()` found no solution for the brace, because a skidding foot lands heel-first with the toes up, not flat. Solve the thigh (55°) with the knee near straight (-15) and the foot at -40 instead.
- **Movement from code:** drive the character's displacement from the track's TimePosition (fast off the mark, easing into the skid) so it stays in step with the clip at any speed, including hitstop.

## Loop 5: heavy hit reaction (0.62 s)
- **Frame 0 is the extreme pose** (head back 38°, chest arched 24°, arms flung), played with zero fade. The victim shakes side to side during the 0.12 s freeze, decaying.
- **Overlap does the rest:** the head lags 2 frames and the arms 3-8 behind the hips, then the body recoils, stumbles forward and settles with "back" (overshoot).
- **Checks:** arms not twinned (0.15), no dead hold, feet planted.

## Rules confirmed by doing
- **Measure before filming:** sign errors (chest twist), floating feet and hands behind the head were all invisible or ambiguous in contact sheets.
- **Contact is a constraint, not a pose:** whenever the hips move, solve the legs again.
- **Spread key times, not just lag:** shared key times create dead holds and twinning.
- **Strikes:** ease "in" into contact, hold, then a long "out". Reactions: start at the extreme, zero fade.
- **Studio quirks:**
  - execute_luau's Client DM caches required modules, so clone the ModuleScript to load a new version.
  - Capture runs at about 11 fps, so review at quarter speed.
