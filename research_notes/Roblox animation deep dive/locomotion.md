# Locomotion: building a good run / walk / sprint cycle for Roblox R15 (keyframed and procedural)

Researched 2026-11-26. Purpose: rebuild the procedural super-speed sprint (WalkSpeed 58-86, Motor6D.Transform each frame) that currently "looks horrible".
Note on evidence: biomechanics numbers below are cited. Animator "rule of thumb" numbers were poorly covered by reachable sources (Animator's Survival Kit, Animation Mentor and the Rosen GDC video are not fetchable as text), so most per-joint degree targets are in **Inferences**, marked as craft knowledge to tune by eye.

## 1. Run cycle key poses and what each body part does; run vs walk

### Takeaway
A run is Contact -> Down -> Push(off) -> Peak/Flight -> next Contact, for each step. It differs from a walk by having NO double support and two "double float" (both feet off the ground) phases per stride. The lowest body point is the Down pose, just after contact, and the highest is the flight peak. Hips and shoulders counter-rotate, arms swing opposite the legs, and the head stays level and lags the impact by a few frames.

### Cited Findings
- Run key poses: "Contact > Down > Push > Peak > Contact". Walk core poses: contact, down, passing, up. — [AnimSchool blog: Key Poses of a Run Cycle](https://blog.animschool.edu/?p=634)
- Contact: the front foot touches down. In a realistic run it lands on the ball of the foot, near the centre of mass, with the feet closer together. In an exaggerated run it lands further out, on the heel. The contact leg should be (near) straight to show the weight shift. — [AnimSchool](https://blog.animschool.edu/?p=634)
- Down: the lowest, most "squashed" pose, with the ground leg bent. Push: driving off into the air; some runs are already airborne here. Peak: the highest point, fully in the air, knees roughly where they were in Push. — [AnimSchool](https://blog.animschool.edu/?p=634)
- Walk vs run: running replaces walking's double support with "two periods of double float at the beginning and the end of the swing phase". In running, toe-off happens before 50% of the gait cycle, and stance is about 40% of the cycle for a limb. — [Novacheck 1998 "The biomechanics of running" (PDF)](https://core.ac.uk/download/357229176.pdf), via search summary
- As speed increases, swing time increases, stance time decreases, double float increases and cycle time shortens. — [Novacheck 1998](https://core.ac.uk/download/357229176.pdf), via search summary
- Running joint values (secondary summary of Novacheck): hip about 50 deg flexion at initial contact, extending through stance; knee peaks at about 125 deg flexion in mid-swing (the foot kicking up behind); ankle reaches about 25 deg plantarflexion early in swing. — [Novacheck 1998](https://core.ac.uk/download/357229176.pdf) via search summary (not verified against the tables)
- Hips: block in the forward and up/down motion first, then rotation. The hip drops on the landing side and rises on the lifting side. Shoulder and hip lines oppose each other ("the upper shoulder line works opposite to the lower pelvic line"). Keep a strong line of action. — [Zirpolo, "Animating the Run Cycle", Game Developer](https://gamedeveloper.com/art/animating-the-run-cycle)
- Arms swing opposite the legs. Head bobs on each footfall "a few frames behind" the foot impact, usually stays upright and looks where it's running whatever the lower body does. Avoid "twins" (mirrored, identical limb motion). Check in silhouette. — [Zirpolo, Game Developer](https://gamedeveloper.com/art/animating-the-run-cycle)
- Down poses keep the arms close to the body. The opposite arm starts forward as the leg comes in front. — [Adobe run-cycle guide](https://www.adobe.com/uk/creativecloud/animation/discover/animation-run-cycle.html)

### Inferences
Craft knowledge, to tune by eye. In this R15 frame, + pitch means a limb swings forward.
- **Contact** (frame 0 of a step): front thigh about +25..35 deg forward, knee nearly straight (5..15 deg bend), foot just under or slightly ahead of the hips. Back leg extended behind (thigh -20..-30 deg), knee 20..40 deg, toe just leaving the ground. Arms at their widest: the arm opposite the front leg swings back (shoulder -40..-60 deg), the other forward (+30..+50 deg). Elbows about 80..100 deg. Pelvis at mid height.
- **Down** (+1..2 frames at 24 fps): the lowest pelvis point. Stance knee bends to about 35..50 deg, the torso leans and compresses slightly (spine pitch +3..5 deg extra), arms pass close to the body, head lags (still dipping). This pose gives the run its weight. A procedural run without it looks floaty.
- **Push / toe-off**: stance leg drives nearly straight behind (thigh -25..-35 deg, knee 10..20 deg). The swing knee is high in front (thigh +50..75 deg, knee 90..110 deg). Pelvis rising.
- **Peak / flight**: highest pelvis point, both feet off the ground. The trailing foot kicks up behind toward the buttocks (knee 100..125 deg, matching the Novacheck mid-swing figure). The leading thigh starts to drop toward the next contact.
- **Walk differences**: one foot always on the ground with a double-support moment. Highest point at Passing, lowest at Down. Little or no forward lean. Arms mostly straight (elbow 10..30 deg), swing ±15..25 deg. Knee lift is low.

### Gaps
- No reachable source gave authoritative per-pose joint angles in degrees for animated runs. The values above are craft estimates, so verify them visually.
- The Animator's Survival Kit (Richard Williams) run charts weren't available as text.

## 2. Typical numbers: timing, bob, lean, counter-rotation, knee, kick, head

### Takeaway
Real elite sprinting runs at about 4.6-4.7 steps/s with about 2.1-2.25 m steps, about 0.09 s contact and about 0.12 s flight (flight is longer than contact at top speed). Animated runs use 4-8 frames per step at 24 fps, and walks about 12 frames per step. Faster top speed comes mostly from a more "front-side" leg action: more thigh flexion in front, less extension behind, and a tighter folded swing knee.

### Cited Findings
- Elite US 100 m sprinters (practice runs): males 4.71 steps/s, 2.25 m step length, 0.090 s contact, 0.124 s flight. Females 4.62 Hz, 2.08 m, 0.095 s, 0.123 s. — [PMC8580521](https://pmc.ncbi.nlm.nih.gov/articles/PMC8580521)
- Contact time for elite sprinters is typically 0.08-0.10 s, and shorter contact goes with higher top speed. Flight time is 0.11-0.13 s and is not significantly related to top speed. Velocity = step length x step frequency. — [PMC8580521](https://pmc.ncbi.nlm.nih.gov/articles/PMC8580521)
- Elite athletes differ individually in whether they rely more on step frequency or step length. — [Salo et al. 2011, PubMed 20980924](https://pubmed.ncbi.nlm.nih.gov/20980924/)
- Top-speed thigh/knee kinematics (98 intercollegiate sprinters; groups split by speed). Max thigh flexion in swing is about 63-76 deg (higher in the faster "TF" groups, about 76). Max thigh extension behind is about -28 to -35 deg. Swing-knee angle at contralateral touchdown is 49-68 deg (a smaller angle means a tighter fold, and the faster groups have about 49-52). Faster athletes use a "front-side" strategy. — [Clark et al. 2025, Frontiers in Sports and Active Living](https://www.frontiersin.org/journals/sports-and-active-living/articles/10.3389/fspor.2025.1535798/full)
- Faster runners land with a smaller COM-to-foot angle (the foot lands closer under the body) and contact the ground with the forefoot. — [Clark et al. 2025](https://www.frontiersin.org/journals/sports-and-active-living/articles/10.3389/fspor.2025.1535798/full)
- Frame counts: run cycle "12-16 frames per cycle" vs 24 for a walk (Ulster blog, via search). Adobe says an eight-frame run with contacts at frames 1 and 5. One stylised guide says "8-12 frames per step for many stylized runs at 24 fps" (low-authority). Walk: about 12 frames per step, 24 per cycle. — [Adobe](https://www.adobe.com/uk/creativecloud/animation/discover/animation-run-cycle.html); [Ulster blog](https://blogs.ulster.ac.uk/scottmoore/?p=1864); [Cursa guide](https://cursa.app/en/page/character-animation-starter-kit-run-cycles-and-faster-locomotion-basics); [Wikipedia: Walk cycle](https://en.wikipedia.org/wiki/Walk_cycle)
- A 1999 game-animation guide assumed 20-30 frame run cycles at 30 fps. — [Zirpolo, Game Developer](https://gamedeveloper.com/art/animating-the-run-cycle)
- Real sprinting has a slight forward lean (about 5-10 deg), while the anime "Naruto run" tilts 30-45 deg. This is a LOW-QUALITY source (SEO page) and is not confirmed elsewhere. — [Alibaba "product insights"](https://www.alibaba.com/product-insights/why-do-anime-characters-run-with-arms-back-exploring-the-naruto-run-physics.html)

### Inferences
Conversions and craft numbers.
- Real sprint at about 4.7 steps/s: about 5 frames per step at 24 fps, 6.4 at 30 fps, about 13 at 60 fps. A jog at about 2.6-3 steps/s is 8-9 frames per step at 24 fps, which matches the classic "8 frames per step" run.
- **Cadence table** to aim for: walk 1.8-2.0 steps/s, jog 2.6-2.9, run 3.0-3.5, sprint 4.0-4.7. Never animate above about 5 steps/s, because beyond that the legs just vibrate (see section 5).
- **Hip (pelvis) vertical bob** per step: walk about 3-5% of leg length (R15 leg about 2 studs, so about 0.05-0.1 studs). Jog/run about 0.15-0.25 studs. Sprint about 0.1-0.15 studs. Real sprinters bob LESS at top speed, but keep some or it reads as gliding. The bob runs at 2x stride frequency (once per step): lowest just after contact (Down), highest in flight.
- **Torso pitch forward**: walk 0-3 deg, jog 5-8, sprint 10-15. Accelerating sprint 20-45 deg, decaying back over about 1 s. Stylised anime dash 30-50 deg.
- **Counter-rotation** about the vertical axis: pelvis yaw ±5-10 deg toward the forward leg, chest/shoulders ±8-15 deg the opposite way. Head counter-yaws to stay facing forward (near 0 net yaw). Pelvis roll (hip drop on the swing side) ±3-6 deg.
- **Knee**: about 10 deg at contact, 35-50 deg at Down, swing-leg kick-up 100-125 deg (cited Novacheck peak). Back-leg toe-off extension: thigh -25..-35 deg (matches Clark).
- **Arms** in a run/sprint: elbow held at about 80-100 deg (sprint slightly tighter, about 70-90), shoulder swing about +45 forward / -60 back at a sprint and ±30 at a jog. The hand comes to about chin/shoulder height in front and to the hip pocket behind. Hands mostly fore/aft with only a slight inward cross.
- **Head**: keep its world pitch about constant. Counter the torso lean (neck pitch = -0.6..-0.8 x torso lean) and add a 1-3 deg nod that lags the impact by 1-2 frames at 24 fps.

### Gaps
- No primary source found for trunk lean in degrees at max-velocity sprinting, or for vertical COM oscillation at sprint speed. Physio-pedia was blocked (403).
- No authoritative "frames per step" for a sprint in game animation.

## 3. Overlap and secondary motion

### Takeaway
What makes a cycle read as alive is offsets, not amplitude. The head lags the impact. The spine works opposite the pelvis. Limbs are not mirrored "twins". Feet travel in an arc (a rolling loop), and the body compresses at Down.

### Cited Findings
- Head bob lags the foot impact by a few frames. The spine/shoulder line works opposite the pelvic line. Avoid twins. Animate one leg, copy it to the other and offset it. Use squash and stretch for weight. — [Zirpolo, Game Developer](https://gamedeveloper.com/art/animating-the-run-cycle)
- Down is the most "squashed" pose. — [AnimSchool](https://blog.animschool.edu/?p=634)
- Keep elbow angles readable and avoid "mushy, collapsing arms" that blur at speed. Increase forward lean as speed increases. — [Cursa guide (low authority)](https://cursa.app/en/page/character-animation-starter-kit-run-cycles-and-faster-locomotion-basics)

### Inferences
- Phase offsets to apply procedurally, as a fraction of a stride (1.0 = full L+R cycle):
  - Arms lag the opposite leg by 0.03-0.06.
  - Chest yaw lags pelvis yaw by about 0.05.
  - Head nod lags the pelvis bob by about 0.08-0.12 of a step.
  - Forearm (elbow) lags the upper arm by about 0.05. Swing the elbow slightly more open on the backswing and more closed on the forward swing. Don't hold a fixed 90.
- **Foot arc**: express each foot's path as a loop in the sagittal plane, not as a hip angle sine. Plant the foot, slide it back linearly at ground speed (stance), then lift it on a fast, high recovery arc (heel to buttock, knee drives forward), then reach and drop. Solve hip/knee from that foot target with 2-bone IK. This one change removes most of the "pendulum legs" look.
- **Compression at Down**: drop the pelvis, add 3-5 deg of extra torso pitch, and let the shoulders dip slightly, all within 1-2 frames after contact. Recover over the push.
- Asymmetry: give the left and right sides small amplitude differences (±5-10%) so it doesn't look mirrored.

### Gaps
- Exact overlap frame counts are a craft convention. No quantitative source was found.

## 4. Procedural locomotion technique (phase, blending, lean, springs, curves, common mistakes)

### Takeaway
Drive the cycle phase from distance travelled divided by stride length, not from time. Blend idle/walk/run/sprint poses by speed with normalised weights. Get variety from shaped (non-sine) curves plus a small set of key poses (Rosen's Overgrowth uses about 4 per cycle). Put lean, bank and landing reactions on critically damped springs. Roblox's own Animate script already demonstrates the speed-normalised blend and timewarp pattern.

### Cited Findings
- David Rosen, GDC 2014 "Animation Bootcamp: An Indie Approach to Procedural Animation": simple procedural techniques for fluid, interactive animation with very few keyframes (Overgrowth, Receiver, Black Shades). The whole game reportedly used about 13 keyframes. — [GDC Vault](https://gdcvault.com/play/1020049/Animation-Bootcamp-An-Indie-Approach); [Unity forum thread](https://discussions.unity.com/t/an-indie-approach-to-procedural-animation-gdc-video-talk/538228)
- A reimplementation of Rosen's approach: the walk and run are each just 4 keyframes (pass and reach for left and right), almost entirely interpolated, with mid-animation blending between walk/run/crouch. — [TAMU CSC474 student demo](https://people.engr.tamu.edu/sueda/courses/CSC474/2016W/demos/ismithgr/index.html)
- Another reimplementation blended between cycles by interpolating joint angles in proportion to the input rate. — [TAMU CSCE450 project](https://people.engr.tamu.edu/sueda/courses/CSCE450/2022F/projects/Peter_Castelein/index.html)
- Overgrowth is a hybrid (keyed poses plus procedural), not purely procedural. — [Polycount](https://polycount.com/discussion/comment/2093437)
- Rune Skovbo Johansen's Locomotion System blends walk/run cycles by velocity using a velocity map (weights go to the cycles nearest the current velocity). It auto-synchronises leg stance timing across cycles, then fixes the legs with IK and heel/toe raycasts. Tips: cycles should have roughly constant foot speed while planted, and cross-fade to non-controlled animations (jumps) so feet don't stick. — [runevision blog, locomotion](https://blog.runevision.com/search/label/locomotion); [Johansen thesis PDF](https://runevision.com/thesis/rune_skovbo_johansen_thesis.pdf)
- Roblox default R15 Animate `setRunSpeed`: `normalizedWalkSpeed = 0.5` (established empirically for the default walk), `normalizedRunSpeed = 1`. At or below 0.5 the walk weight is 1 and timeWarp = speed/0.5. Between 0.5 and 1 it cross-fades walk to run linearly. Above 1 the run weight is 1 and timeWarp = speed/1. The weight is applied to both tracks with AdjustWeight and the speed with AdjustSpeed. The input is `rootMotionCompensation(speed)`. — [DevForum: Run/Walk not blending](https://devforum.roblox.com/t/runwalk-not-blending-in-roblox-rigs-based-on-walkspeed-like-in-player-characters/3814471)
- The default script effectively normalises by 16 studs/s (speed/16). The closer to 16, the more weight goes to the run. — [DevForum: Change running animation trigger speed](https://devforum.roblox.com/t/change-running-animation-trigger-speed/1450249); [DevForum: Animation scaling with walkspeed](https://devforum.roblox.com/t/animation-scaling-with-walkspeed/2069625)
- AdjustSpeed is a multiplier on playback (1 = normal) and should be called after Play(). — [Roblox docs: AdjustSpeed](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack/AdjustSpeed); [DevForum](https://devforum.roblox.com/t/change-the-speed-of-an-animation/868110)
- Roblox has no engine root-motion feature. Community advice is to drive Motor6D.Transform, and procedural walks are commonly sine-driven with raycast/IK foot planting. Foot sliding with the default R15 walk is a common complaint. — [DevForum root-motion thread](https://devforum.roblox.com/t/help-with-root-motion-animating-the-humanoidrootpart/1556616/7); [R6 IKPF](https://devforum.roblox.com/t/r6-ikpf-inverse-kinematics-procedural-footplanting/1472311); [DevForum procedural movement](https://devforum.roblox.com/t/procedural-movement-animation/2937836)

### Inferences
This is the recipe for our sprint.
- **Phase from distance**: each frame do `phase += horizontalSpeed * dt / strideLength` (stride = 2 steps), `phase %= 1`. Pick `strideLength = speed / cadence(speed)`. When the foot is planted, its ground speed then equals the body speed by construction, so there's no sliding.
- **Cadence must saturate**: `cadence = lerp(1.8, 4.5, smoothstep(0, 40, speed))` steps/s, capped at about 4.5-5, with stride length taking up the rest. At WalkSpeed 86 with a 4.5 step/s cap, step length is about 19 studs (about 4 body heights). That's physically absurd, which is exactly why super-speed needs a STYLISED pose rather than a literal cycle (see section 5). Hide the gap with blur/afterimages and a long flight phase.
- **Blending**: keep pose sets (idle, jog, sprint, superSprint). Compute weights from speed with smoothstep cross-fades, like Roblox's 0.5/1.0 normalised scheme, and lerp every joint's CFrame target by weight. All the cycles share one phase variable so they stay synced (contact at phase 0 and 0.5 in every set).
- **Shaped curves, not sin**: use separate curves per channel.
  - Pelvis height: `-|sin(pi*2*phase*... )|`-style, with a sharp dip at contact and a rounded top in flight. Use something like `bob = 1 - (1 - |sin|)^2` or a hand-keyed curve sampled from a small table.
  - Thigh swing: a fast forward recovery and a slower, linear backward stance sweep (asymmetric). Stance takes about 30-40% of the phase at a sprint (cited: stance about 40% of the cycle for running, less when faster).
  - Knee: a near-zero plateau at contact, a dip at Down, a big spike in recovery.
  - The easiest robust option is a few keyed poses per step (contact, down, push, flight, like Rosen's 4-key approach), interpolated with Catmull-Rom over phase.
- **Lean and bank via springs**: `leanPitch = spring(k_accel * forwardAccel + k_speed * speed)`, clamped to about 45 deg. `bankRoll = spring(k_turn * speed * yawRate)`, clamped to about 25-30 deg. Lean the whole upper body from the root, not just the waist. Use a critically damped spring (about 6-10 Hz for lean, 3-5 Hz for bank) so it settles without wobble. Add a landing dip spring for jumps and stops.
- **Upper/lower split**: layer the arms on the run phase plus a small lag, and let the torso carry the spring lean. Keep the head on a "stabiliser" that holds world-level pitch and the camera direction.
- **Common mistakes that make procedural runs look bad** (likely our "horrible" causes):
  1. Every joint as `sin(t)` in perfect sync: no lag, no hold, mechanical. Use shaped curves and phase offsets.
  2. No pelvis bob, or a bob at stride frequency instead of step frequency (it must be 2x).
  3. Stiff torso: no counter-rotation, no lean, no compression at Down.
  4. Arms swinging from the shoulder with straight or locked elbows, or crossing the body. Bend the elbows about 90 and drive them fore/aft.
  5. Wrong axes or signs on R15 Motor6D: each joint's C0 frame differs, so a "pitch" on LeftHip is not the same local axis as on LeftShoulder. Verify each axis with a single test angle before layering.
  6. Cadence scaling linearly with speed (legs blur into a vibration at 60-86 studs/s) instead of capping cadence and growing the stride and pose.
  7. No flight phase: both feet always near the ground. At a run, both must leave the ground for about 40-60% of each step.
  8. Writing Transform without disabling or overriding the Animator, so it fights the default Animate run track. Stop the default tracks or set their weight to 0.
  9. Using time-based phase, so the feet slide when speed changes.
  10. Knee bending sideways: the knee must only flex about the knee hinge axis.

### Gaps
- I couldn't access the Rosen GDC video or slides text. His spring/bounce specifics (for example how he times the bounce to the cycle) are not confirmed here.
- The exact `rootMotionCompensation` body (believed to divide by 16 x a height scale) wasn't quoted in the fetched excerpt.

## 5. Super speed / anime sprint styles; what reads at very high speed

### Takeaway
At superhuman speed a literal leg cycle stops reading: the cadence can't rise enough and the stride becomes impossible. Stylised runs fix this with an exaggerated, mostly HELD pose (strong forward lean, arms swept back or pumping hard) plus a slow, readable leg cycle and VFX (speed lines, blur, afterimages) doing the speed communication. Sources here are weak, so treat it as a design direction.

### Cited Findings
- Naruto run: aggressive forward tilt of about 30-45 deg vs about 5-10 deg real. Arms back is a stylisation that is cheap to animate (a held upper body). LOW-QUALITY source. — [Alibaba product-insights page](https://www.alibaba.com/product-insights/why-is-naruto-running-a-thing-practical-animation-shortcuts-explained.html)
- At speed, characters need a stronger forward lean "to feel like they're driving ahead". Keep elbows readable. Effects like speed lines, dust and blurred limbs are common, and the face stays readable. Low authority. — [Cursa guide](https://cursa.app/en/page/character-animation-starter-kit-run-cycles-and-faster-locomotion-basics)

### Inferences
Design guidance for WalkSpeed 58-86.
- **Choose one style** and commit to it:
  - (a) "Naruto/ninja dash": torso pitch 40-50 deg forward, head counter-pitched up to look ahead. Arms held straight back and slightly out (shoulder -70..-90 deg, elbow 10-20 deg), with a tiny flutter instead of a swing. Legs on a big low-cadence cycle (about 3.5-4 steps/s) with long flight.
  - (b) "Flash/superhero sprint": torso 20-30 deg. Arms pump hard with elbows at about 90 and a big amplitude (+60/-70). Very high knee lift (thigh +80..90). The cadence cap at about 4.5-5 steps/s is visually maxed. The look relies on afterimages.
  - (c) "Sandevistan/Edgerunners": a normal sprint pose, but the world slows. Render the run at a near-real cadence relative to the slowed time, and leave ghost afterimages every 0.05-0.1 s. This fits the KairosSpine Sandevistan already in the project.
- **Cadence capping** is the key fix. Hold the leg cadence at about 4-4.5 steps/s above WalkSpeed about 35, and let pose exaggeration (lean, knee height, stride angle) and VFX scale with speed instead. Faster limbs only look like jitter at 60 fps. At 4.5 steps/s and 60 fps there are about 13 frames per step, which is readable.
- **Fewer, stronger poses**: at top speed, bias the shaped curves to linger in the two most readable poses (full-extension contact and tucked flight) and snap through the passing positions. That's an "anime smear" timing that reads faster than an even sine.
- **Ground contact**: at very high speed, cut stance to about 25% of each step and give flight about 75%. Optionally replace foot plants with dust puffs at contact, with no IK needed.
- **Banking**: up to about 25-35 deg roll into turns at top speed, on a spring. Lean into acceleration on start and pitch back (brake pose) on stop.
- **Camera/FX**: add FOV kick plus radial speed lines/blur to sell the speed, and the user's own wind emitters (per project rule) for the trail. No Trail instances, per the project rule.

### Gaps
- No credible primary source (animator interviews, sakuga breakdowns) was found for Naruto run or Flash sprint angles. The numbers are design estimates.
- No reliable write-up was found on how specific Roblox battlegrounds games (The Strongest Battlegrounds, Jujutsu Shenanigans) build their dash/sprint anims.

## 6. How Roblox games handle sprint animations

### Takeaway
The standard Roblox pattern is a keyframed run track swapped in or blended by speed, with playback speed = speed / (anim's authored speed). Roblox's own Animate does exactly this (walk below 0.5 normalised, cross-fade to 1.0, then timewarp the run). Sprint systems typically play a dedicated sprint track when sprinting and scale it with AdjustSpeed.

### Cited Findings
- Default Animate: `setRunSpeed` cross-fades walk and run with AdjustWeight and timewarps both with AdjustSpeed, using normalised thresholds 0.5 and 1.0 (16 studs/s = 1.0). — [DevForum](https://devforum.roblox.com/t/runwalk-not-blending-in-roblox-rigs-based-on-walkspeed-like-in-player-characters/3814471)
- Developers scale custom animations by `walkspeed/16`. Some raise the run threshold by editing the normalised speeds, or remove the speed-scaling line to stop automatic matching. — [DevForum: Do animations adjust to speed](https://devforum.roblox.com/t/do-animations-adjust-to-speed/663580); [DevForum: Help with blending](https://devforum.roblox.com/t/help-with-blending-running-and-walking-animations/2484698); [DevForum: raise thresholds](https://devforum.roblox.com/t/how-to-make-the-thresholds-for-walking-and-running-to-higher-to-reflect-higher-walkspeeds/2773850)
- Newer default R15 animations add strafing/backpedal. Custom directional anims need a "LinearVelocity" attribute covering 4 quadrants, and the walk/run were updated to blend with strafing. — [DevForum announcement](https://devforum.roblox.com/t/default-r15-player-animations-now-include-strafing-and-backpedaling-beta/1999236)
- Community "Better Animate" scripts offer dynamic run/walk playback toggled by a `UseDynamicWalk` attribute. — [DevForum](https://devforum.roblox.com/t/version-1132-better-roblox-animate-script-r15-and-r6/2871306)

### Inferences
- For a super-speed ability, a hybrid usually beats pure procedural: author a keyframed sprint cycle (4-8 key poses, as in Rosen) and play it with `AdjustSpeed(min(speed/authoredSpeed, capRatio))`. That caps the cadence. Then layer procedural spring lean/bank and head stabilisation on top via Motor6D.Transform after the Animator step (RunService.Stepped/PreSimulation ordering), or as a C0 offset.
- If we stay fully procedural, reuse the same structure: shared distance-driven phase, a key-pose table per gait, Catmull-Rom over phase, smoothstep weights by speed, and springs for lean and bank.

### Gaps
- No public technical breakdowns found from the top Roblox battlegrounds games. Their methods are inferred from the general community pattern.
