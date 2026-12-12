# Character Animation Set: Per-Clip Timing and Pose Recipes

Scope: the full clip set a game character needs, with durations at 30 and 60 fps, key poses, loop rules, what each body part does, and common mistakes. Sourced numbers are cited inline. Lines marked **[practice, unsourced]** are common industry practice that I could not find a citable source for. Use them as starting values only. Conversion rule used throughout: frames@60 = 2 x frames@30; seconds = frames / fps.

---

## 1. Idle (relaxed and combat), breathing, fidgets, keeping a loop alive

### Takeaway
No source I could find gives a breathing period or amplitude in numbers. The sourced guidance is structural: a base breathing loop, hips driving overlap up the spine and into the arms, offset timing per body part, fidgets layered so the character is never fully still, and macro variation over 3 to 6 loops.

### Cited Findings
- Start with a "base loop": a breathing cycle with back-and-forth motion or tensing and relaxing that loops cleanly and forms the "ground texture" — [AnimSchool blog, Breathing Life into Idle Animations](https://blog.animschool.edu/2024/06/14/breathing-life-into-idle-animations)
- Hips drive the motion; overlap travels up the spine and into the arms — [AnimSchool](https://blog.animschool.edu/2024/06/14/breathing-life-into-idle-animations)
- Build idles from layers: base up/down body motion, then a slight head shake, then jingling accessories, and make the layers complement each other — [AnimSchool](https://blog.animschool.edu/2024/06/14/breathing-life-into-idle-animations)
- Add macro variations that play out over about 3 to 6 loops. Blend and overlap fidgets so the character is never fully still. Don't repeat the same fidget several times — [AnimSchool](https://blog.animschool.edu/2024/06/14/breathing-life-into-idle-animations)
- Offset timing between belly, chest, shoulders and head for a natural result. Use Maya's post-infinity cycle, then bake keys for editing — [Animation Mentor blog (search snippet)](https://www.animationmentor.com/?p=87282)
- Enable pre- and post-infinity cycling and align the end and start frames — [Tripo idle guide (search snippet)](https://www.tripo3d.ai/blog/collect/mastering-idle-animation-creation-for-games-kmuj_bldn6e)
- Roblox's Animate script has two idle slots (Animation1 and Animation2) with weights, so a rare idle variant plays more or less often — [Roblox docs, Use animations](https://create.roblox.com/docs/animation/using)

### Inferences
- Recipe (practice-based starting values) **[practice, unsourced]**:
  - Relaxed idle loop: 2 to 4 s (60 to 120 f @30, 120 to 240 f @60). One breath per loop, or two.
  - Breathing: chest/UpperTorso rises 1 to 3 degrees of pitch plus a tiny shoulder lift. The hips sink a few millimetres on the exhale, then the head counter-rotates so the eyes stay level.
  - Offsets: chest leads, shoulders 2 to 4 f later, head 2 to 4 f after that, hands/fingers last. Offset the *same* curve rather than authoring new keys, so the loop stays closed.
  - Weight: most weight on one leg (contrapposto). Hip tilts down on the free-leg side and the shoulders tilt the opposite way. A weight shift to the other leg can be a separate "idle break" clip.
  - Combat idle: shorter and quicker (1 to 2 s), knees bent, weapon up, a small bounce. Breathing is faster and shallower, and the eyes lock forward. It is the hub pose that every attack starts and ends on, so make it neutral and readable.
  - Fidgets/idle breaks: separate one-shot clips (look around, roll the shoulder, adjust the weapon, 2 to 5 s) triggered after N loops at random. Don't bake them into the loop.
  - For a Roblox fidget, use idle Animation2 with a low weight, or a script that plays a one-shot every 8 to 20 s.
- Keeping it alive: give curves different periods (for example breathing every 60 f, sway every 120 f) where all periods divide the loop length evenly, so the loop closes but doesn't look metronomic.

### Gaps
- No primary source quantifies breathing rate or amplitude for game idles. Jonathan Cooper's *Game Anim* idle chapter was not accessible online.

---

## 2. Walk / jog / run / sprint cycles

### Takeaway
A full walk cycle (two steps) is about 30 to 40 f @30 (about 1 to 1.3 s). A run is 16 to 20 f @30 (about 0.5 to 0.67 s). A sprint is 12 to 16 f @30, with a 15 to 30 degree forward lean. Key poses per step are contact, down (lowest), passing, and up (highest).

### Cited Findings
- Standard 30 fps walk: 30 to 40 frames (1 to 1.3 s) per cycle — [MoCap Online walk guide (search snippet)](https://mocaponline.com/blogs/mocap-news/walk-cycle-animation)
- Normal gait is 10 to 20 frames per *step* at 30 fps; half a second per step is about average — [Adobe walk cycle article (search snippet)](https://www.adobe.com/uk/creativecloud/animation/discover/animation-walk-cycle.html)
- Run: 16 to 20 frames per cycle at 30 fps (about 0.5 s per full stride). Sprint: 12 to 16 frames. Sprint lean 15 to 30 degrees; a standard run has only a slight forward lean — [MoCap Online run guide](https://mocaponline.com/blogs/mocap-news/run-cycle-animation)
- UE5 blend-space speed reference: idle 0, walk about 150 cm/s, run about 400 cm/s, sprint about 600 cm/s. Example forward run covers 180 cm per loop — [MoCap Online run guide](https://mocaponline.com/blogs/mocap-news/run-cycle-animation)
- Run cycle 20 to 30 frames in a Gamasutra tutorial (30-frame example). Hips drop on the landing side, the spine counter-rotates against the hips, the head stays upright, and arms swing opposite the legs — [Game Developer, Animating the Run Cycle](https://www.gamedeveloper.com/art/animating-the-run-cycle)
- Slow walk key-pose layout at 30 fps (60-frame, 2 s loop): Contact A f1, Down A f8, Passing A f15, Up A f23, Contact B f30, Down B f38, Passing B f45, Up B f53, and f60 equals f1 — [CG Typhoon 30fps walk](https://cgtyphoon.com/animation/human-walk-cycle-animation-for-30-fps/)
- Walk mistakes: foot sliding, missing down pose (weightless), stiff torso, arm moving with its same-side leg, too much bounce, perfect symmetry, and a pause from a duplicated final frame — [CG Typhoon](https://cgtyphoon.com/animation/human-walk-cycle-animation-for-30-fps/)
- Run/locomotion mistakes: loop points not matched to foot contacts, stride length that differs between directional variants (causes sliding), mismatched root-motion axes, stretching a jog clip to sprint speed instead of authoring a sprint, and checking the loop in the DCC preview instead of in-game played three times in a row — [MoCap Online run guide](https://mocaponline.com/blogs/mocap-news/run-cycle-animation)
- Run arm styles by character: a frightened runner's arms flail upward, and a runner carrying a heavy load holds the arms out front with little swing. Avoid "twins" (identical left and right sides) — [Game Developer](https://www.gamedeveloper.com/art/animating-the-run-cycle)
- Running reaches the air on the "up" phase. The NES Mega Man run is a 4-frame loop, and Super Metroid's Samus run is a 10-frame loop at 2 video frames per drawing — [search summary of gamedev.net thread](https://gamedev.net/forums/topic/642655-understanding-2d-walkingrun-animation-in-games/5059674/)
- Roblox Animate script: walk and run are blended by speed. `normalizedWalkSpeed = 0.5`, `normalizedRunSpeed = 1`, run playback scale is `speed/16` (16 studs/s = default WalkSpeed), and walk fades in over 0.2 s — [DevForum copy of Animate script](https://devforum.roblox.com/t/animations-broken-on-custom-rig/2312178)

### Inferences
- Recipe table (cycle = two steps):

| Gait | f @30 | f @60 | s | Lean | Hip bob | Arms |
|---|---|---|---|---|---|---|
| Walk | 30 to 40 (32 is typical) | 60 to 80 | 1.0 to 1.3 | ~0 to 3 deg | small, low at down, high at up | relaxed swing, elbows slightly bent, lag shoulder by 1 to 2 f |
| Jog | ~20 to 24 [practice] | 40 to 48 | ~0.7 to 0.8 | ~5 to 10 deg [practice] | medium, short airborne phase | elbows ~90 deg |
| Run | 16 to 20 | 32 to 40 | 0.5 to 0.67 | slight | large, two airborne phases | strong pump, hands to chest height |
| Sprint | 12 to 16 | 24 to 32 | 0.4 to 0.53 | 15 to 30 deg | lower overall, long flight | big fast pump, flat or bladed hands |

- Per step at 30 fps in a 32-frame walk, with contacts on f0 and f16: down f4, pass f8, up f12 **[practice, scaled from the CG Typhoon layout]**.
- Body parts: the hips rotate (yaw) toward the forward leg and the chest counter-rotates. The hip rolls down on the swing-leg side at the pass. The head stabilises (counter-animates the bob). The toes roll heel to ball to toe-off.
- On Roblox, author run so that one loop covers the distance a character travels at 16 studs/s × loop length, because the Animate script scales playback by speed/16. Otherwise the feet slide.

### Gaps
- No citable degree values for arm swing or hip bob in centimetres. No primary source pins jog frame counts.

---

## 3. Turn in place, crouch, climb

### Takeaway
I found no primary timing sources for these clips. Only the Roblox Animate script parameters for climb are documented.

### Cited Findings
- Climb in Roblox is played via `animateScript.climb.ClimbAnim` and fades in over 0.1 s. Its playback scales with climb speed using `scale = 5.0` (that is, speed/5) — [DevForum Animate script](https://devforum.roblox.com/t/animations-broken-on-custom-rig/2312178); [Roblox docs](https://create.roblox.com/docs/animation/using)

### Inferences
- **[practice, unsourced]** starting values:
  - Turn 90: 15 to 20 f @30. Turn 180: 20 to 30 f @30. Lead with the eyes and head, then the chest, then the hips, then the feet (two or three steps). Root-rotate on the planted foot.
  - Crouch enter/exit: 6 to 10 f @30. Crouch idle loop 2 to 3 s. Crouch walk is about a 36 to 40 f cycle with the hip lowered and short strides.
  - Climb loop: 20 to 30 f @30 per hand-over-hand cycle (two reaches), authored to cover 5 studs/s × loop length so hands don't slide.

### Gaps
- No sourced turn-in-place or crouch durations.

---

## 4. Jump start / air / apex / fall / landing

### Takeaway
Keep the anticipation crouch to 1 to 4 frames, or the jump feels laggy. Hold a stretch pose for 3 to 5 frames after takeoff, hang at the apex for 2 to 4 frames, use a looping fall pose, and give a light landing 4 to 8 frames at 60 fps. Hard landings take longer. Roblox's own jump clip plays for 0.31 s before handing off to fall.

### Cited Findings
- Anticipation crouch 2 to 4 frames max for responsive jumps (8 frames feels delayed). Takeoff: the first 3 to 5 frames show maximum stretch. Apex hang about 2 to 4 frames. Full jump arc 20 to 40 frames @60. Light landing about 4 to 8 frames total (0 to 2 compression, 3 to 5 recovery, 6 to 8 blend to run/idle). Frame counts halve at 30 fps — [MoCap Online platformer guide](https://mocaponline.com/blogs/mocap-news/platformer-animation-guide)
- Shovel Knight-style anticipation is about 4 to 6 frames, while Celeste and Hollow Knight use roughly zero. Common mistakes: an 8-frame crouch, the jump starting one frame late, and landing states held too long — [MoCap Online platformer guide](https://mocaponline.com/blogs/mocap-news/platformer-animation-guide)
- Alternative figures: anticipation 1 to 3 frames, landing 2 to 4 frames, full jump 15 to 30 frames (2D sprite context) — [Charios, 2D jump-animation anatomy](https://charios.com/blog/2d-jump-animation-anatomy) (sources disagree)
- Pattern: pre-lift-off frames are anticipation on the ground, the physics arc runs from lift-off to landing, then landing frames act as recovery — [GitHub SideScroll PR #46](https://github.com/olifj1/SideScroll/pull/46)
- Cooper: stretch vertically during the fast part of the jump, squash at the apex and on landing, and keep volume roughly constant. Where bones can't scale, suggest it with limb extension at takeoff and landing. Designers want minimal anticipation; too long removes player agency — [Game Developer, 12 principles (excerpt from Cooper's Game Anim)](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Roblox Animate script: `jumpAnimDuration = 0.31` (jump clip runs 0.31 s, then fall), `fallTransitionTime = 0.2`, and jump fades in over 0.1 s. Fall only plays when the jump clip has finished — [DevForum Animate copy](https://devforum.roblox.com/t/animations-broken-on-custom-rig/2312178). Other copies show 0.3/0.3, so check the live script in Studio — [search summary of DevForum threads](https://devforum.roblox.com/t/falling-animation-not-playing/3273545)
- Landing screen shake 3 to 5 frames — [MoCap Online platformer guide](https://mocaponline.com/blogs/mocap-news/platformer-animation-guide)

### Inferences
- Clip split for Roblox, where the physics launch is instant, so anticipation must be near zero or play *while* rising:
  - **Jump start** 0.31 s (about 9 f @30 / 19 f @60). Frames 0 to 2: legs extend and toes point, arms throw up (stretch). Frames 3 to 9: knees tuck, arms settle. End on the first fall pose.
  - **Air/apex**: a held pose with slight tuck. The arms float up as velocity approaches zero.
  - **Fall loop**: 0.5 to 1 s loop. Arms up and out, legs slightly bent and reaching down, small flail offsets. Blend in over 0.2 s.
  - **Land light**: 4 to 8 f @60 (2 to 4 f @30). Knee and hip compression on frames 0 to 2, then up.
  - **Land heavy** (from a high fall): 12 to 20 f @30 **[practice, unsourced]**. Deep squat, one hand may touch the ground, the head dips then recovers, with camera shake. Allow a cancel into movement after about 6 f.
- Body parts: hips lead the takeoff, the chest and head trail by 1 to 2 f, and the arms drive up (they generate the "lift" read). On landing, feet first, then knees, then hips; the spine and head compress 1 to 2 f later (overlap).

### Gaps
- No sourced number for heavy-landing recovery.

---

## 5. Dodge / roll / dash (i-frames)

### Takeaway
FromSoftware games give a medium roll about 11 to 14 i-frames at 30 fps (about 0.37 to 0.47 s). The invincibility starts a few frames after the roll begins and ends before it finishes, with vulnerable recovery after.

### Cited Findings
- Elden Ring: light/medium roll 14 i-frames, heavy roll 13 (16 to 17 with certain talismans). Backstep 7 to 8 i-frames. The wiki's baseline is 30 fps — [Elden Ring wiki.gg, Invincibility Frames](https://eldenring.wiki.gg/wiki/Invincibility_Frames)
- Dark Souls 1: 11 i-frames for all rolls except the Dark Wood Grain Ring flip (13) — [Dark Souls wiki (search snippet)](https://darksouls.fandom.com/wiki/Rolling); contradicted by Fextralife, which gives 9 slow / 11 medium / 13 fast / 15 DWGR — [Fextralife DS2 Agility (search snippet)](https://darksouls2.wiki.fextralife.com/Agility)
- DS1 rolls also have "instability frames" where you take 1.4x damage — [Dark Souls wiki (search snippet)](https://darksouls.fandom.com/wiki/Rolling)
- I-frames begin moments after the start and end moments before the end of the roll (player anecdote) — [Steam discussion](https://steamcommunity.com/app/211420/discussions/0/1471966894871183628)
- Dodges are typically authored in four directions (forward, back, left, right) plus a roll — [MoCap Online combat guide](https://mocaponline.com/blogs/mocap-news/combat-animation-game-dev-guide)

### Inferences
- Recipe **[practice; i-frame proportion derived from the Elden Ring figure]**:
  - **Roll**: total 20 to 30 f @30 (0.67 to 1 s). Startup 2 to 3 f (duck the head, round the spine), i-frames about 12 to 14 f, then recovery 6 to 10 f, cancellable into a run in the last few frames. Body: tuck the chin, shoulders lead, and the far shoulder touches the ground first; tuck knees to chest, then unfold onto one foot.
  - **Dash/sidestep** (battlegrounds style): 8 to 14 f @30. Lean hard into the direction (15 to 30 deg like a sprint) and keep the feet trailing. Spend 2 to 4 f in a stretched travel pose, then a 3 to 5 f skid stop with the opposite lean. I-frames about half of the travel.
  - **Backstep**: 10 to 15 f @30. About 7 to 8 i-frames at 30 fps is the Elden Ring reference.
- Readable poses: one strong silhouette during travel (low, long and directional). Avoid a symmetrical "ball" from the camera's view.

### Gaps
- Total roll durations including recovery were not in any source I could open.

---

## 6. Equip / unequip / weapon idles (sword, gun, gauntlet, staff; two-handed grips)

### Takeaway
There is little published timing data. One measured game example puts the holster at 1.05 s and the draw at 0.9 s. Sourced rules: use hand IK when a clip is reused on a weapon with a different grip point, retarget only within the same weapon category, and end poses near the next start pose.

### Cited Findings
- One measured example: holster 1.05 s, draw 0.9 s (game title unclear in the result) — [Gamepur (search snippet)](https://gamepur.com/?p=337619)
- Players complain about slow firearm draws in Kingdom Come II and STALKER 2. STALKER lets upgrades shorten pull time — [Steam KCD2](https://steamcommunity.com/app/1771300/discussions/0/601895828709250602); [Steam STALKER 2](https://steamcommunity.com/app/1643320/discussions/0/4626981579416239897)
- Hand IK is required when a clip is used with a weapon that has a different grip point. Match the weapon category when retargeting (one-handed to one-handed); retargeting one-handed sword clips to a two-handed greatsword without correction is a mistake — [MoCap Online combat guide](https://mocaponline.com/blogs/mocap-news/combat-animation-game-dev-guide)
- Roblox Animate's tool transition is `toolTransitionTime = 0.1` s — [DevForum Animate copy](https://devforum.roblox.com/t/animations-broken-on-custom-rig/2312178)

### Inferences
- **[practice, unsourced]** recipes, timed for responsive action games, so shorter than the measured 0.9 s:
  - **Sword draw (hip/back)**: 12 to 20 f @30. The hand reaches the hilt (4 to 6 f), the blade clears (fastest part, 2 to 4 f), the tip arcs into the guard (overshoot 1 to 2 f, settle). The swap of the weapon's parent from sheath to hand happens on the "clear" frame.
  - **Holster**: about 1.2x the draw. The tip finds the sheath mouth, then slows in.
  - **Gun draw/spin**: 8 to 15 f @30. Hand to grip, clear the holster, the muzzle rises on a straight line to the target, and the support hand meets the gun 2 f later.
  - **Gauntlets**: an equip is a "fist clench / knuckle crack" flourish, 15 to 25 f, with fingers closing in a cascade from pinky to index.
  - **Staff/two-handed**: both hands are IK-locked to the shaft. The lead hand drives and the rear hand follows with a 1 to 2 f lag. The shaft angle in the idle should cross the body diagonally (readable silhouette).
- Weapon idles: like the combat idle, but the weapon carries the overlap (the tip lags the wrist by 2 to 4 f). Loop 1.5 to 3 s. Key the grip as IK so the hands never drift off the weapon.

### Gaps
- No authoritative cross-game survey of draw/holster times.

---

## 7. Attacks (light / heavy), block, parry

### Takeaway
Cooper's rules: anticipation as short as the design allows (longer for heavy attacks and for enemy telegraphs), fast in and slow out, a cancel/control-return frame before the clip ends, and strong held poses in follow-through for readability. Light chains allow early exit; heavy attacks have little or none.

### Cited Findings
- Designers want minimal anticipation; animators want more. Too long feels unresponsive. Enemy attacks need longer telegraphs. Bigger, higher-damage moves get longer anticipation (risk vs reward) — [Game Developer, Cooper's 12 principles](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- On a punch, the torso and head lead and the arm snaps forward just before impact. Weight is sold in the follow-through (fast in, slow out) while input response stays immediate. A sword at full speed from frame 1 looks weightless — [Game Developer, Cooper](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Animators should be able to mark a frame where the player regains control; the follow-through only plays out if there is no input — [Game Developer, Cooper](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- A move that takes 2 frames instead of 5 reads as faster — [Game Developer, Cooper](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Every attack needs early-exit frames. Heavy attacks in a chain should have fewer or none. End poses should be close to the next attack's start pose. Root-lock attacks or use procedural root adjustment to stop sliding. Light-attack chains have 1 to 3 variants — [MoCap Online combat guide](https://mocaponline.com/blogs/mocap-news/combat-animation-game-dev-guide)
- Platformer reference: attack startup 1 to 2 frames, strike animation 4 to 6 frames, hit stop 0 to 3 frames @60 — [MoCap Online platformer guide](https://mocaponline.com/blogs/mocap-news/platformer-animation-guide)
- Hit-stop suggestion: light 2 to 3 f, medium 4 to 6 f, heavy 8 to 12 f — [GameDesignerX (search snippet)](https://gamedesignerx.com/blog/hit-feedback-in-frames-designing-impact-with-hit-stop-shake-and-knockback); MoCap Online suggests 1 to 3 frames — [combat guide](https://mocaponline.com/blogs/mocap-news/combat-animation-game-dev-guide) (sources disagree; scale by attack weight)

### Inferences
- Recipe at 30 fps **[practice, consistent with the Cooper rules above]**:

| Clip | Anticipation | Active (strike) | Recovery | Cancel window | Total @30 | @60 |
|---|---|---|---|---|---|---|
| Light (M1) | 2 to 4 f | 2 to 3 f | 6 to 10 f | from end of active + 2 f | 10 to 16 f | 20 to 32 |
| Heavy | 8 to 15 f (telegraph) | 3 to 4 f | 12 to 20 f | late or none | 25 to 40 f | 50 to 80 |
| Block enter | 2 to 4 f, then a held loop (1 to 2 s, small breathing) | | exit 4 to 6 f | | | |
| Block impact | 6 to 10 f pushback, arms absorb and feet slide back | | | | | |
| Parry | 3 to 5 f snap to deflect pose, 10 to 15 f recover | | | | | |

- Body order on a strike: feet plant, then hips rotate, then the chest, then the shoulder, then the elbow, then the wrist/weapon (each 1 f behind at 30 fps). The weapon tip arrives last and fastest. Smear frames (stretched limb or weapon) on the 1 to 2 fastest frames.
- On heavy attacks hold the anticipation pose (a "moving hold", 2 to 4 f of slow drift) so the telegraph reads.

### Gaps
- No primary AAA frame-data table for third-person melee (non-fighting-game) was found.

---

## 8. Hit reacts (light / heavy), knockdown, get-up, death

### Takeaway
Fighting-game data gives about 11 f hitstun for lights and 19 f for heavies @60, and blockstun about 2 f less. Animation guides give a light recoil of 5 to 10 f and a stagger of 10 to 20 f. Knockdown and get-up assets vary widely (for example a 90 f knockdown, 60 f on-ground idle and 30 f get-up in one mocap pack).

### Cited Findings
- KOF-style values: lights 11 f hitstun / 9 f blockstun; heavies 19 f / 17 f; specials 19/17; a knockdown attack CD has 21 f blockstun — [Dream Cancel, Hitstun and Blockstun miniguide](https://dreamcancel.com/?p=2146)
- Light hit: a sharp recoil of 5 to 10 frames. Medium stagger 10 to 20 frames. Heavy hits: full body displacement, often airborne frames or a ground bounce — [Charios, 2D fighting-game animation (search snippet)](https://charios.com/blog/2d-fighting-game-animation-deep-dive)
- One commercial mocap sequence: knockdown 90 f, on-ground idle 60 f, get-up 30 f. Another product: knockdown 3 s, heavy stagger 2.5 s — [search summary, Fab listings](https://www.fab.com/listings/9ebfb207-2997-4ae9-bef5-500a9b75e1dc?lang=en)
- Hit reactions should be directional (front, back, left, right), and a full library adds 20 to 40 clips — [MoCap Online combat guide](https://mocaponline.com/blogs/mocap-news/combat-animation-game-dev-guide)

### Inferences
- Recipe **[practice; durations anchored on the sources above]**:
  - **Hit react light**: 8 to 12 f @30 (16 to 24 @60). Frame 0 is already the extreme (no anticipation: the body snaps away from the hit direction, the head whips 1 f later), then ease back to the combat idle. Make 2 to 4 variants plus directional versions, and add on top of locomotion if possible.
  - **Hit react heavy / stagger**: 15 to 25 f @30. A 1 to 2 step stumble back, the arms fly forward (overlap), and the root moves.
  - **Knockdown**: 20 to 40 f @30. Launch or fall, then a ground hit with a 2 to 3 f bounce (squash), then settle. Loop an on-ground idle (1 to 2 s) if the design keeps them down.
  - **Get-up**: 20 to 40 f @30 (the 30 f mocap example sits here). Roll to one side, then a hand pushes, then a knee comes under the hips, then stand into the combat idle. Give a front-down and a back-down version. I-frames during get-up are common in action games **[unsourced]**.
  - **Death**: a one-shot 30 to 90 f @30 ending in a stable ground pose (no loop). Often blended to a ragdoll partway. A heavy death can reuse the knockdown start.
- Body order on reactions is reversed from attacks: the hit body part moves first and the extremities trail.

### Gaps
- No sourced get-up i-frame values or death-clip durations.

---

## 9. Emotes / taunts and personality

### Takeaway
Only Roblox's emote plumbing is documented: emotes fade in over 0.1 s and loop with 0.15 s re-fades, and moving cancels them. No sourced timing norms exist.

### Cited Findings
- `EMOTE_TRANSITION_TIME = 0.1`, emote repeat fade 0.15. The emote is cancelled when the character moves faster than 0.75 studs/s (or than WalkSpeed if the character moved during the emote) — [DevForum Animate copy](https://devforum.roblox.com/t/animations-broken-on-custom-rig/2312178)
- Keep exaggeration levels consistent across a project; simple poses and clear silhouettes help readability — [Game Developer, Cooper](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)

### Inferences
- **[practice]** Taunts: 1.5 to 4 s one-shots with 3 to 5 strong held poses. Personality comes from the idle pose (posture, where the weight sits, hand placement), the rhythm of the walk (bouncy vs heavy), and which fidgets are chosen. The emote set should reuse those signature traits.

### Gaps
- No sourced research on emote length norms.

---

## 10. Looping rules and transitions / blend durations

### Takeaway
Close loops by matching the last frame to the first, but don't play the duplicate frame (export or set the loop to end one frame earlier). Set loop points on matched foot contacts and test in-engine three loops in a row. Roblox's default fades are 0.1 s for jump/climb/tool/idle-init, 0.2 s for walk/run/idle/fall, 0.4 s for swim and 0.5 s for sit.

### Cited Findings
- Copy the first pose to the end, then export only up to the frame before it (frames 1 to 29 for a 30-frame cycle). Re-copy the first frame to the end if the first pose changes — [Game Developer, Animating the Run Cycle](https://www.gamedeveloper.com/art/animating-the-run-cycle)
- A duplicated final frame causes a pause; the last frame should match frame 1 and not be shown twice — [CG Typhoon](https://cgtyphoon.com/animation/human-walk-cycle-animation-for-30-fps/)
- Set loop points on matching foot contacts rather than frame 0 and the last frame. Enable Loop Time/Loop Pose (Unity) or Loop (Unreal). Test three consecutive plays at in-game frame rate — [MoCap Online run guide](https://mocaponline.com/blogs/mocap-news/run-cycle-animation)
- Roblox Animate fades: idle 0.1 (init) / 0.2 (after running stops); walk/run 0.2; jump 0.1; fall 0.2; climb 0.1; swim and swim-idle 0.4; sit 0.5; tool 0.1; emote 0.1 (repeat 0.15) — [DevForum Animate copy](https://devforum.roblox.com/t/animations-broken-on-custom-rig/2312178)
- Setting fades to 0 gives sharp, unblended transitions — [search summary, DevForum](https://devforum.roblox.com/t/how-can-i-make-the-animation-transitions-animate-not-be-linear/3275091)
- End poses near the next start pose avoid jarring blends — [MoCap Online combat guide](https://mocaponline.com/blogs/mocap-news/combat-animation-game-dev-guide)
- Landing blend-out into run/idle at frames 6 to 8 (@60) — [MoCap Online platformer guide](https://mocaponline.com/blogs/mocap-news/platformer-animation-guide)

### Inferences
- Blend table (seconds) **[Roblox defaults where cited; others are practice]**:

| From to To | Fade |
|---|---|
| idle to walk/run | 0.2 (Roblox) |
| walk/run to idle | 0.2 (Roblox) |
| any to jump | 0.1 (Roblox) |
| jump to fall | 0.2 (Roblox) |
| fall to land | 0.05 to 0.1 (practice: landing must read instantly) |
| land to idle/run | 0.1 to 0.15 (≈ frames 6 to 8 @60) |
| locomotion to attack | 0 to 0.05 (attacks must respond instantly) |
| attack to combat idle | 0.1 to 0.2 |
| any to hit react | 0 to 0.05 (snap) |
| any to dodge/dash | 0 to 0.05 |
| combat idle to block | 0.05 to 0.1 |
| equip/unequip | 0.1 (Roblox tool) |
| sit | 0.5 (Roblox) |

- Roblox specifics: AnimationTrack loops replay keyframes 0 to Length, so put the duplicate closing pose exactly at the end time and keep it identical to frame 0. Interpolation then wraps cleanly with no held frame. Mark loop clips Looped=true and one-shots false. Set the priority so attacks and reacts (Action) override locomotion (Movement), and idles stay Idle/Core.
- Additive or partial layering (upper-body attack over lower-body run) avoids blending whole-body clips during movement.

### Gaps
- Mixamo standard-clip durations were not checked (Mixamo pages need a login). Jonathan Cooper's book chapters on transitions were not accessible; only the Game Developer excerpt was.
