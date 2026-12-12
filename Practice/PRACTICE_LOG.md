# Modelling + animation practice loop (started 2026-11-30)

The user asked: "loop modeling and animation until I run out of my 5 hour usage". Each iteration does ONE curriculum item: a model and an animation, each checked with numbers, a render or film, and a written lesson. Next iteration: the first item not marked done.

## Tools
- **Model:** `Practice/<nn>_<name>/build.py` (bpy; sets BUDGET), then `blender -b --factory-startup -P Practice/model_check.py -- build.py outdir`, giving audit.json plus col_/wire_ renders. Blender: `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`.
  - Rules: game topology, a tri budget per piece, no open edges, no slivers or doubles, real-world size in metres (1 stud = 0.28 m).
  - **No uploads.** These are practice models; uploads are permanent.
- **Animation:** `ReplicatedStorage.AnimLab` in "script testingg" (`AnimLab/AnimLab.luau`).
  - Steps: spec, then `L.plant`, then `L.play` (speed 0 + `TimePosition` for measurements, speed 0.25 for film), then `L.analyze`.
  - Props are stand-in Parts welded with a Motor6D to RightHand (named "Handle"), sized to the model.
  - Read `AnimLab/LESSONS.md` first.
- Stop any Play test I started and save the place at the end of each iteration.

## Curriculum
| # | Model | Animation | Status |
|---|---|---|---|
| 1 | Katana (blade, guard, grip, pommel; <1.5k tris) | 1-hand diagonal slash M1 with the katana stand-in | done |
| 2 | Wooden crate (bevelled hard-surface basics; <300 tris) | Walk cycle at 8 studs/s (the speed Animate plays walk at), feet planted | done |
| 3 | Round shield (rim, boss, straps; <1.2k tris) | Block enter / hold / parry snap | done |
| 4 | Lantern (cage, glass, handle; <1k tris) | Run cycle at 16 studs/s against the measured default run | done |
| 5 | War hammer (<1.5k tris) | Heavy overhead swing with hitstop | done (not filmed: Studio disconnected) |
| 6 | Recurve bow (<1.2k tris) | Jump: anticipation, takeoff, apex, fall, land | model done; anim waiting for Studio |
| 7 | Spear (<1k tris) | 3-hit thrust combo with cancel markers | model done; anim waiting for Studio |
| 8 | Helmet (<1.5k tris) | Roundhouse kick | model done; anim waiting for Studio |
| 9 | Twin daggers (<800 tris each) | Fast 3-hit dagger combo | todo |
| 10 | Backpack (<1.5k tris) | Taunt / emote with strong held poses | todo |

## Log
(one entry per iteration: what was built, the numbers, what failed, the fix, the lesson)

### Iteration 1 (2026-11-30): katana + one-handed diagonal slash
**Model:** `01_katana/build.py`.
- 352 tris: blade 128, collar 12, guard 76, grip 92, pommel 44. Every piece clean: no open edges, slivers or doubles, n-gons only on planar caps.
- Real size: blade 0.70 m, grip 0.26 m.
- The blade is a 5-point wedge section (edge, two bevel ridges, two spine corners) lofted along a curve that bends back toward the spine, ending in a point.
- **Fixes:**
  - The pommel was over budget (68 > 60): two rings instead of three, giving 44.
  - model_check wrote renders to C:/01_katana because the output path was relative; now absolute. The stray C:/01_katana folder is left for the user to delete.
- **Lesson:** metallic materials render almost invisible in a studio render with no environment. For review renders, lower the metal value or add an environment light.

**Animation:** 0.62 s; Hit marker at 0.22, Cancel at 0.36.
- **The stand-in prop:** a grip and blade at real size, on a Motor6D named "Handle" from the RightHand. AnimLab's FK follows it.
- **First version, by hand-set Euler angles:** the windup put the tip down-left instead of up behind the shoulder, and the tip turned 50-100° per frame (a scribble).
- **Fix 1, solve by target:** set the hand position and blade direction at each key in HRP space, then coordinate descent on 6 arm channels hits each target (cost 0.011 or less).
- **Fix 2:** joint interpolation between solved keys still kinked (speed 334 -> 91 -> 165, turns up to 91°). So: design the hand path as a quadratic Bezier through the cut point, slerp the blade direction, time it with smoothstep (fastest at the cut), and solve the arm on EVERY frame of the cut, warm-started from the previous frame.
- **Fix 3:** the forearm and hand overlap delay (1-2 frames) pulled the solved arc apart (turns up to 159°). On a solved arc the follow-through belongs in the path itself, so no joint delay there.
- **Fix 4:** starting the windup with an ease-out from rest gave the tip a 219 studs/s jump on frame 1. Moves from rest ease IN.
- **Result:** the tip speed rises to a peak of 203 studs/s at the cut and falls away, turning 16-46° per frame (a smooth 110° arc). One deliberate 94° reversal at the top of the windup.
- **Tool fix:** AnimLab's jointOf scanned the whole rig on every FK call, which timed out per-frame solving. Joint lookups are now cached (AnimLab synced locally and in the place, v633).

**Lessons:**
- Weapons: author by TARGET (hand position + blade direction) and solve the joints. Never guess 3-axis shoulder and wrist Euler angles.
- Fast swings need a designed tip path solved per frame. Keys and interpolation alone kink.
- Joint-delay overlap goes on the body (hips, chest, head) and the off-hand, not on a solved weapon arm.
- Judge a swing by its tip path: speed should peak at contact, and the turn per frame should stay smooth (under about 50°).

### Iteration 2 (2026-11-30): crate + planted walk at 8 studs/s
**Model:** `02_crate/build.py`.
- 180 tris: panels 12, frame 168 (12 edge boards + 2 diagonal braces). Clean.
- **Fix:** butt-jointed boards had coincident corner vertices, so the doubles check failed. Side and vertical boards are now 2 mm shorter, so no vertices coincide (hidden overlaps are fine; coincident vertices are not).

**Animation:** walk, 38 frames = 0.633 s per stride.
- **Curriculum corrected:** the live Animate plays walk alone up to 8 studs/s (normalised 0.5) and run from 16, so a walk is authored for 8 studs/s, not 16.
- **Physics lesson:** 8 studs/s is about 2.24 m/s on R15 legs of about 0.56 m. Relative to leg length that is past where humans switch from walking to running, so a "walk" at Roblox speeds is really a jog.
- **Measured on this avatar:** leg 2.73 studs, hip height 2.20. Reach on the floor is only about ±0.8 studs in front of and behind the hip.
- **Measured: Roblox's own default walk slides.** At 8 studs/s its planted foot moves back at only about 6 studs/s (25% slip), and the foot travels 1.95 studs.
- **Solve per frame:**
  - **Stance:** the stance leg's thigh, knee and ankle are solved every frame so the foot sits on the floor and moves back at exactly 8 studs/s. Swing, hips and arms are keyed.
  - **Toe roll:** the last 45% of stance pins the TOE edge to the floor, which extends reach by the foot's length.
  - **Smoothness:** a cost term on the change from the previous frame removed a 3,100°/s ankle pop at the roll switch.
  - **Duty factor:** 0.36 at this speed, with short airborne moments.
- **Seam fix:** 0.625 s is 37.5 frames, so the loop could not close. Loop lengths must be a whole number of frames: 38/60.
- **Result:** contact within 0.03 studs of the floor, no pops, seam 0, mid-stance slip about 0. The first two frames of heel landing slow to 2-4 studs/s, traded for smoothness.

**Lessons:**
- Check the physics before keying: speed against leg length tells you whether the gait is a walk or a run, and reach decides how long a foot can stay down: stance time = reach × 2 / speed.
- Planted feet come from solving per frame against a moving contact point. Heel-flat-toe roll is part of the solve, not decoration.
- Loop lengths must be whole frames at the bake rate.
- The default Roblox walk slides about 25% at 8 studs/s. A custom walk can beat it, but only as a jog.

### Iteration 3 (2026-11-30): round shield + block / hold / parry
**Model:** `03_shield/build.py`.
- 522 tris: body 188 (flat back, 4-ring dome), rim 192 (24 × 4-sided hoop), boss 94, straps and grip 48. Clean.
- **Fix:** the body was over budget at 236 with 5 dome rings; 4 rings gives 188. A 0.05 m dome reads fine with 2 inner rings.

**Animation:** BlockParry, 1.0 s; markers BlockOn 0.10, Parry 0.60, ParryEnd 0.70.
- **The stand-in:** a 2.14-stud cylinder on a Motor6D from the LeftLowerArm. Its X axis is the shield's facing.
- **Solve by target:** the shield's centre and facing (part RightVector) on 5 arm channels.
- **Coverage check:** from the front, project the head and chest centres onto the shield plane; covered if within the radius (1.07).
- **First pass:** the shield at y 0.9 covered the head but not the chest (1.3 away), because the crouch drops the chest. Fix: target the midpoint of the head and chest, measured at each key's pose. Both now sit 0.52-0.67 from the centre at every block and parry key.
- **Euler branch flipping:** solving each key independently found different joint solutions for nearly the same shield placement (yaw and roll flipping by 70-100°), giving a 9,022°/s pop. Warm-starting each key from the previous one plus a penalty for straying made the hold drift instead (arm pitch 49 -> 102 while the target was still, error 0.57). The fix: solve each DISTINCT pose once (ready, block, parry), reuse the block pose for every hold key with a +2° breathing offset, and seed the parry from the block.
- **Block entry:** 3 frames with a very front-loaded ease swept the arm about 160° and peaked at 9,060°/s. 6 frames with a softer ease-out peaks at 4,396°/s, inside the study's 2-4 frames at 30 fps.
- **Result:** every solved pose is within 0.09 studs and faces forward (1.00). The longest dead hold is 7 frames at 60 fps (the parry hold).

**Lessons:**
- Solve each distinct pose ONCE and reuse it. Re-solving near-identical targets lands on different joint solutions (branch flips), and continuity penalties cause drift.
- A guard has to protect what matters. Measure coverage (head and chest projected onto the shield) instead of trusting a "shield in front" target.
- Fast entries still need a few frames: about 6 at 60 fps keeps a guard raise under about 4,500°/s.

### Iteration 4 (2026-11-30): lantern + run at 16 studs/s
**Model:** `04_lantern/build.py`.
- 250 tris: base 60, glass 28, roof 46, posts 48, ring 68. Clean on the first try, every piece under budget.
- **Kit reuse:** loft (octagonal rings), add_box and a closed half-torus with end caps for the carry ring. Octagons (8 sides) are enough for a 0.17 m wide prop.

**Animation:** run, 38 frames = 0.633 s per stride.
- **Stride:** 10.1 studs at 16 studs/s. Stance = 6 frames (0.1 s) per foot, the time the foot's ±0.8-stud reach allows. Airborne on 18 of 38 frames.
- **Keyed to the measured default run as the floor:** knee fold -142, thigh +70 / -22, arms +28 / -70 with yaw and roll, elbows 70-110, chest yaw ±17 against hip ±9, head +16..+20, pelvis bob -0.24 / +0.13.
- **Result matches the default:**
  - Knee -141 (default 143), thigh +69 / -21 (default +71 / -19), arm +27 / -69 (default +28 / -70).
  - Chest ±16 against hip ±8 (2:1), pelvis bob 0.37 exactly.
  - No pops, seam 0.
- **Stance solve:**
  - The walk's smoothness weight (0.0006) over only 6 frames held the contact back to about 12.5 studs/s.
  - Lowering it to 0.00015, using the midfoot as the contact for the first half of stance and the toe for the second, and penalising heel or toe sinking gives an average of 15.75 (12-19 per frame). Height stays within ±0.07.

**Lessons:**
- Copy the measured default amplitudes as the floor, and the run reads like Roblox's immediately. My v623 Kairos run was under-scaled by comparison: knee 120, bob about 0.16.
- Solver weights depend on frame count. A smoothness weight tuned for an 18-frame stance over-constrains a 6-frame one, so scale it down as the stance gets shorter.
- At Roblox run speeds the stance is a tiny window (about 0.1 s). The look comes from flight time, knee fold, opposition and counter-twist, not from the contact.

### Iteration 5 (2026-11-30): war hammer + two-handed overhead slam with hitstop
**Model:** `05_hammer/build.py`.
- 240 tris: haft 44 (octagonal, 0.95 m), head 28 (chamfered block = octagonal prism), spikes 12, pommel 44, 4 grip wraps 112. Clean.
- **Readability fix:** the real-scale head (0.11 m) looked like a stick at game distance, so it is now 1.4x (0.2 m long). Props get exaggerated for the game camera; the triangle count stays the same.

**Animation:** HammerSlam, 1.3 s; Hit marker at 0.56, Cancel at 0.9.
- **Plan:** windup to an overhead moving hold (0.38-0.46), a 0.1 s strike accelerating into impact, a deep squat, then recovery.
- **Two-handed:** the right arm is solved by hand position + haft direction, at the keys and on every strike frame. The left hand is solved every 2 frames to a grip point on the haft.
- **First solve:**
  - The right shoulder flipped to anatomically impossible answers (yaw -73..130, roll -158), 6,000-8,600°/s.
  - The left hand was up to 0.70 off its grip.
  - The head stopped 0.54 above the floor.
- **Fix 1, joint limits in the solver:** shoulder pitch -60..180, yaw ±90, roll -90..120 (mirrored for the left), elbow 0..150, wrist ±80 / ±60. Plus one time-ordered solve with continuous seeding. Branch flips are gone; right-arm errors are 0.00-0.20.
- **Fix 2, impact depth:** a deeper squat and a lower impact hand put the head 0.06 above the floor at impact. Head speed peaks at 176-191 studs/s on the impact frames, then stops dead into the hold.
- **Fix 3, the left hand:**
  - In the windup the grip was within reach (1.8 < 2.31) but the solver stuck in a local minimum. Several starting points per frame, keeping the best, fixed it.
  - In the strike the grip was out of reach (2.18-2.43). The real technique: the top hand slides down the haft during a heavy swing, so the grip point slides from 0.8 to 0.25 above the right hand for the strike and back in recovery.
  - Result: on the grip for 37 of 40 frames, worst 0.33.
- **Still open:** the left shoulder peaks around 5,700°/s, because multiple starting points can choose different branches on neighbouring frames. Next time, smooth the solved channel afterwards, or weight continuity higher once a frame is solved.
- **Not filmed:** Studio disconnected (no instances listed) before the quarter-speed take.

**Lessons:**
- Solvers need joint limits. Without them they find anatomically impossible answers that interpolate into wild spins.
- Two-handed weapons: solve the lead arm to the weapon, then the support hand to a grip point. If the support hand cannot reach, change the grip as real fighters do (slide hands together), rather than forcing the arm.
- Several starting points get a solver out of local minima, but they bring branch jumps back. Follow with a continuity pass.
- Exaggerate prop parts that carry the read (hammer head, blade width) about 1.3-1.5x.

### Iteration 6a (2026-11-30): recurve bow (model only; Studio has no place open)
**Model:** `06_bow/build.py`.
- 236 tris: limbs 196, string 12, grip 28. Clean on the first build.
- **Limbs:** one closed sweep of 25 stations along an analytic centre line: y = 0.11·s² (limbs bending toward the string), minus 0.075·r² over the last 26% (the recurve flick).
- **Section:** a flat 4-sided section oriented by the curve's in-plane normal (perpendicular to the tangent, computed by central difference). Width tapers 36 -> 12 mm and thickness 26 -> 10 mm, with a thicker 34 mm riser at the grip.

**Lesson:** for any curved stick (bows, scythe snaths, tails, horns), define the centre line as a function, take the tangent by central difference and the normal in the bend plane, and loft a tapered section along it. One closed sweep keeps it watertight and cheap; 25 stations are enough for a smooth 1.2 m S-curve.

### Iteration 7a (2026-11-30): spear (model only; Studio still has no place open)
**Model:** `07_spear/build.py`.
- 178 tris: shaft 28 (octagon tapering 16 -> 14.5 mm over 1.8 m, so a straight shaft needs only 2 rings), butt cap 44, socket 44, blade 62. Clean on the first build.
- **Blade:** a 4-point diamond section (edge, midrib, edge, midrib) lofted over 9 stations. The width follows a leaf curve (sin of a warped parameter, widest about a third of the way up) and ends in a single tip vertex.
- **Readability note:** at the full-length view the blade (0.28 m) is tiny against the 2.1 m shaft. For the game, scale the blade about 1.4x (same lesson as the hammer).

**Lesson:** long thin weapons have two very different scales (shaft vs. head). Spend triangles only where the silhouette changes: the blade gets stations, the shaft gets 2 rings.

### Iteration 8a (2026-11-30): nasal helmet (model only)
- 484 tris: dome 320 (a shell with thickness, outer + inner surfaces joined at the rim, so it is closed and reads from inside), band 128, nasal 12, cheeks 24. Clean.
- **Fixes:**
  - A flat-shaded dome showed facets; smooth shading on round shells makes 16 sides read as round.
  - The cheek plates splayed outward with either rotation sign. They are now built from explicit vertices (bottoms 2.3 cm in), which removes the guess.
- **Lesson:** when a transform's sign is unclear, place the vertices explicitly rather than iterating on rotation signs.

## Stopped (usage limit, 2026-11-30)
- **Done:** iterations 1-5 (model + animation; 5 not filmed) and the models for 6-8.
- **Left:** the jump (6), the spear 3-hit combo (7) and the roundhouse kick (8), which need Studio with script testingg open; iterations 9-10.

## Round 3 (2026-12-02): modelling + animation loops

### Iteration 9a: bearded hand axe (model)
**Model:** `09_axe/build.py`.
- **New technique, the blade as a thickness field:** the head is a grid over its side profile (x from the poll to the cutting edge). The two faces sit at ±thickness(x)/2, and rims join them round the outline, so it is one closed shell.
  - **Thickness:** 24 mm at the eye -> 1 mm at the edge, mostly in the outer 40% (a convex bevel), so the bevel is real geometry.
  - **The beard:** the bottom contour drops with a smoothstep from 35% of the length out, and hooks down at the edge.
- **Haft:** a curved oval sweep (a slight S centre line like the bow; 1.25:0.8 oval; flared butt).
- **First build: head 360 tris, over its 320 budget.** I had cut the height into 6 rows, but thickness only varies along x, so every height cut was wasted. With one row across the height the head is **100 tris** with the same silhouette and bevel. Total: 280 tris (head 100, haft 172, wedge 8). All clean.
- **Read:** the axe and beard read at a glance. As with the hammer and spear, the head is small against a 0.71 m haft; scale it about 1.3x for the game.

**Lessons:**
- **Subdivide only along the direction the shape changes.** A blade whose thickness varies along its length needs stations along its length and none across its height. Each quad stays planar (both faces are linear in x), so it is cheap and clean.
- **Model a cutting edge as a thickness taper ending in a 1 mm strip, not a zero-width edge.** That keeps the mesh manifold, avoids slivers and still reads as sharp.

### Iteration 10a: treasure chest with a hinged lid (model)
**Model:** `10_chest/build.py`. 220 tris: body 12, lid 28, body straps 48, lid bands 120, lock 12. All clean.
- **Pivots:** the lid, its bands and the lock plate are separate objects with their ORIGIN ON THE HINGE LINE (back top edge). One rotation about X opens the lid in Roblox (a hinge Motor6D or a CFrame tween) with no offset maths. The build asserts it (`PIVOT_OK`), so a later edit cannot silently break the pivot.
- **No z-fighting:** trim sits 3 mm proud of the surface it covers and is its own closed shell. No two faces are coplanar.
- **Budget miss: lid bands 180/140** with three bands. A floating trim tube costs 4 faces per arc segment (outside, inside, 2 edges), and the inside face is never seen. I dropped to two bands (120) and matched the body straps to them (3 -> 2), so each strap reads as one band running over the whole chest.
- **Shading flaw in the render:** the lid is smooth-shaded, so its flat end caps get a dark gradient where they meet the curve. Smooth the curved faces only and keep the caps flat (sharp edges / split normals).

**Lessons:**
- **Separate every moving part with its origin on its joint,** and assert the pivot in the build script.
- **Trim costs more than it looks:** a floating band = 4x the faces of the curve it follows, a quarter of them hidden. Use fewer bands, or cut the band into the base mesh (extra loops + a 3 mm extrude), or put it in the texture.
- **Mixed flat and curved faces need split normals:** set smoothing per face, not per object.

### Iteration 11a: potion bottle (lathe; shading splits measured)
**Model:** `11_potion/build.py`. 408 tris: bottle 240 (12 sides, 10-point profile), cork 48 (8 sides), liquid 120 (a lathe 3 mm inside the glass up to 60%). All clean.
- **Follows up the chest's shading flaw** (dark gradients where flat caps meet curves). Built the bottle twice and measured the base-rim corner normals of the side faces against their own face normals:
  - all faces smooth: **27.6°** off (the side normals lean into the base);
  - caps as flat faces, sides smooth: **12.7°** (the boundary splits; the 12.7° that remains is the normal smooth averaging between side rows).
  - Blender 4.1+ has no auto-smooth: a face's `smooth` flag decides, and an edge between a smooth and a flat face is split automatically.
- **Cork over budget (96/60)** at the bottle's 12 sides and 4 rings. A 2.5 cm part does not need 12 sides on screen: 8 sides and 3 rings give 48.

**Lessons:**
- **Shading is geometry too: measure it.** Corner normal vs face normal on a boundary tells you whether a cap will shade dark, before any render.
- **Set smoothing per face:** curved = smooth, caps and cuts = flat. That gives split normals for free in Blender 4.1+ (and in the exported GLB).
- **Choose the segment count per part by its screen size,** not by inheriting the parent's count.

### Iteration 12a: wooden barrel (first model with UVs, texel density measured)
**Model:** `12_barrel/build.py`. 332 tris: barrel 140 (12 staves x 5 rows + flat caps), hoops 192 (two closed ring tubes, 4 mm proud). All clean.
- **Models 1-11 had NO UVs, so none of them could take a texture.** This one has them, laid out two ways and measured as 3D area / UV area per face, normalised to the mean (1.00 = uniform texel density):

| layout | density range |
|---|---|
| A: one cylindrical wrap, u = k/12, v = arc length | 0.94-1.06 (6% stretch where the barrel bulges) |
| B: every stave its own island, its width per ring proportional to that ring's radius | **1.00-1.00** |

- **The v coordinate uses the profile's ARC LENGTH, not height**, so the curved bulge does not stretch the grain vertically. Caps are planar projections at the same density.
- **Not done yet:** the islands are not packed into 0-1. Staves ≈ 1.08 x 0.38 and the caps sit beside them at u 1.5-2.4. A packing step (scale everything uniformly to fit, 2-4 px padding) is the next thing to add to `model_check.py`, along with an overlap test.

**Lessons:**
- **Every game model needs UVs; check them like topology:** density range, overlaps, 0-1 bounds.
- **Islands follow how the real object is made** (planks, panels, straps). The texture then reads right and does not stretch.
- **Use arc length for v on curved profiles.** Height alone stretches the texture on the curve.

### Iteration 13a: UV stage in `model_check.py` + three-legged stool
**Tool:** `model_check.py` now has a UV stage for every mesh with UVs, run before the audit:
- **Packing:** if build.py sets `PACK = True`, each object's islands are packed into 0-1 (`UV_MARGIN`, default 0.01, rotation allowed).
- **Bounds:** whether the UVs sit inside 0-1.
- **Fill:** share of the 0-1 square covered.
- **Overlap:** pixels covered twice on a 256² raster of the UV triangles.
- **Texel density range:** 3D/UV area per face over the mean.
- It prints a `UV {...}` line.

**Barrel (12) re-checked:** unpacked it ran to u 2.23 (not in 0-1, fill 0.33). With `PACK = True`: in 0-1, **fill 0.64, overlap 0 px, density 1.00-1.01.**

**Model:** `13_stool/build.py`. One object, 130 tris (10-sided dished seat, 3 tapered splayed legs, 3 rungs; the leg tops sit inside the seat underside instead of being merged into it). Clean.
- **UVs by Blender's Smart UV Project** (66° angle limit), then packed: in 0-1, fill 0.61, overlap 0, density **0.95-1.17**. The slightly dished seat faces get their own small islands, which are scaled differently.

| UVs | fill | overlap | density |
|---|---|---|---|
| barrel, hand-built stave islands + pack | 0.64 | 0 | 1.00-1.01 |
| stool, Smart UV Project + pack | 0.61 | 0 | 0.95-1.17 |

**Lessons:**
- **Smart UV Project + pack is good enough for small props** (±17% density). Hand islands matter for big readable surfaces (planks, panels, faces) where 1.00 shows.
- **Packing ~60-65% fill is normal for few, long islands.** Raise it by letting long strips rotate (on) or by splitting very long islands.
- **Intersecting parts** (leg tops buried in the seat) are fine for game props: no weld needed, just no gaps visible. The audit counts them as separate closed shells.

### Iteration 14a: riveted plate, first high -> low NORMAL BAKE (headless Cycles)
**Model:** `14_plate/build.py`.
- **High poly:** a bevelled plate, 8 flattened-dome rivets and a raised cross rib, 1,908 tris, never shipped. **Low poly:** the silhouette box, **12 tris**, with the top face filling 0-1.
- **Bake:** Cycles selected-to-active, tangent normals, 512 px, 4 samples, cage extrusion 0.03, margin 4 px. The map is saved to `out/plate_normal.png` and applied to the low plate for the colour render. The high poly is deleted before the audit.
- **First bake was wrong: 99.5% of texels "detailed".** The map showed a colour gradient over the whole plate, because the high poly was smooth-shaded and the big flat top interpolated its normals from the bevelled corners. Smoothing ONLY the rivet faces brought it to **5.6% detail texels**: just the rivets, the bevel lines and the rib edges.
- **Rivets read as domes:** the centre normal points straight up (z 1.00), and 1 cm off-centre it tilts 28°.
- **The cross rib nearly vanished** in the render. Its top is flat and parallel to the plate, so its normals equal the plate's; only its thin vertical sides bake. A normal map only shows SLOPES.

**Lessons:**
- **The high poly's shading IS the bake:** flat faces must be flat-shaded (or have weighted normals), and only rounded parts smooth. Check the map for a big gradient, which means smoothing went wrong.
- **Raised flat features need bevelled or rounded edges in the high poly** (or an AO/height map) to read. Normal maps carry slopes, not height.
- **The payoff is large:** 1,908 -> 12 tris with the rivets and bevels kept. That is the "detail baked high -> low" rule in practice. Measure the map (share of detail texels, normals at known points) instead of trusting a render.

### Iteration 15a: boulder with a measured LOD chain
**Model:** `15_rock/build.py`.
- **LOD0:** an icosphere (320 tris) displaced by 3 octaves of deterministic noise (lumps 0.22, facets 0.09, chips 0.035), with a flattened base, stretched 1.25x, flat-shaded.
- **LOD1 / LOD2:** Decimate (collapse) to 50% / 15%. All three are clean.
- **New measure, two-sided deviation:** a BVH tree checks both LOD verts -> LOD0 surface and LOD0 verts -> LOD surface. The max is the error in metres, turned into the distance where it drops under 1 pixel (1080p, 70° FOV).

| LOD | tris | deviation | under 1 px beyond |
|---|---|---|---|
| LOD0 | 320 | 0 | always |
| LOD1 | 160 | 19.1 mm (1.4%) | 17 m (60 studs) |
| LOD2 | 48 | 58.4 mm (4.4%) | 52 m (184 studs) |

- **The renders agree:** LOD1 is hard to tell from LOD0; LOD2 keeps the silhouette but loses the chipped facets.
- **Roblox note:** MeshParts get engine LODs automatically (RenderFidelity Automatic). This chain is for hand control (several MeshParts swapped by distance, or StreamingEnabled models) and for choosing the budget: at 60+ studs this rock needs only 160 tris.

**Lessons:**
- **Pick the LOD distance from the measured error, not by eye:** distance = error / tan(pixel angle).
- **Measure deviation both ways.** One direction misses detail the LOD dropped (chips) or added (bulges).
- **Decimate keeps silhouettes well on organic shapes,** about 50% for free. On hard-surface models, hand-made LODs are better (edges collapse badly).

### Iteration 16a: skinned tentacle, first SKIN WEIGHTS measured under a bend
**Model:** `16_tentacle/build.py`. A tapered tube (10 rings x 8 sides, cone tip) on a 4-bone chain, 158 tris, clean. Two weightings, bent 30° at each of the 3 joints (90° total):

| weights | ring area kept at joints | lengthwise edge strain | influences / weight sum |
|---|---|---|---|
| Rigid (100% on the nearest bone) | 1.00 | **0.66..1.28** (34% crushed inside, 28% stretched outside) | 1 / exact |
| Smooth (linear falloff, 2 nearest bones, normalised) | 0.97 | **0.83..1.15** | 2 / exact |

- **My first metric was wrong:** ring cross-section area reads a perfect 1.00 for RIGID skinning, because each ring moves as a solid. The damage is BETWEEN rings, so I added lengthwise edge strain, which catches the crease (inside edges crushed, outside stretched).
- **Smooth blending halves the strain** for a 3% section loss (the mild "candy-wrapper" thinning of linear blend skinning).
- **Roblox rules hold:** ≤ 4 influences per vertex (2 used) and weights summing to 1 (error 0.0000).
- **Render:** one visible kink near the tip, where the joint falls between two rings. Put an edge loop AT each joint (or 2 loops around it) so the blend has geometry to bend.

**Lessons:**
- **Measure deformation where it happens:** edges that span a joint (strain), not shapes that move rigidly.
- **Blend weights over about one bone length and keep the influences ≤ 4, normalised,** for Roblox skinned meshes.
- **Topology follows the rig:** loops at the joints, more of them where the bend is strongest.

### Iteration 17a: the tentacle again, rings PLACED for the rig (follow-up to 16's kink)
**Model:** `17_tentacle_loops/build.py`. Same tapered tube, 8 sides, smooth 2-bone weights, bent 30° per joint. Only the ring heights change:

| ring layout | rings / tris | lengthwise strain | sharpest kink between neighbouring edges |
|---|---|---|---|
| uniform (model 16) | 10 / 158 | 0.83..1.15 | **28°** |
| joint-aware: a ring ON each joint + one each side at ±0.175 of a bone, no rings mid-bone | 11 / 174 | 0.83..1.14 | **13°** |

- **For +16 tris the worst kink halves (28° -> 13°),** which is the visible corner at the tip in 16's render. The strain range barely changes: the kink is a shading/silhouette problem, not a stretch problem, so measure it separately (the angle between consecutive lengthwise edges).
- **Mid-bone rings do nothing:** each bone's middle moves rigidly. All the useful rings belong at the joints.
- **My own bug:** the first joint-aware run cut the list to 10 rings and dropped the END ring (`sorted(zs)[:10]`), stretching the tip cone over 0.29. Whenever a layout is trimmed to a budget, check the ends survive.

**Lessons:**
- **Spend edge loops where the rig bends:** one on the joint and one each side. Rigid spans need only enough rings for the silhouette.
- **Measure kinks (edge-to-edge angle) as well as strain;** they are different defects.

### Iteration 18a: modular wall kit (Wall, Doorway, Corner) on a 4-stud grid, with SEAM checks
**Model:** `18_wall_kit/build.py`. G = 4 studs (1.12 m), wall height 2G, thickness 0.25G centred on the grid line. Pivots on grid corners. Laid out as Wall | Doorway | Wall | Corner. Total 108 tris, all clean.
- **Checks built into the build:**
  - footprint and height are whole multiples of G;
  - the end-profile vertices (y, z) of every piece are identical, so any right end meets any left end vertex-for-vertex.
- **Three defects the checks found, in order:**
  1. **Doorway with free-form pier and lintel quads: 20 non-manifold edges.** T-junctions where the lintel meets the jambs at the door head. Rebuilt as a GRID (x {0, xl, xr, 2G} x z {0, door-head, H}) with the door cell left out and rims joining front and back: 44 tris, 0 non-manifold.
  2. **Seam mismatch:** the plain-box wall had 4 seam verts and the grid doorway 6 (the door-head row), so a T-junction would sit on every wall/door seam. The kit now has a SEAM STANDARD (verts at z = 0, door-head, top on both faces) and every piece's ends use it. Seam profiles now identical (6 = 6).
  3. **Not yet checked:** the Corner is still two plain boxes, so its ends do not follow the seam standard. Next pass: build it from the same slab helper.

**Lessons:**
- **A modular kit needs a seam standard,** the exact vertex profile at every snapping edge, and a check that every piece matches it. Grid-multiple sizes alone do not stop T-junctions across pieces.
- **Model openings (doors, windows) as a grid with a missing cell:** every edge has two faces, with no T-junctions at the frame corners.
- **Shared helpers keep a kit consistent** (`slab` for every straight piece). The piece built differently (Corner) is the one that breaks the standard.

### Iteration 19a: wall kit v2, one generic grid builder (Wall, Doorway, Window, Corner)
**Model:** `19_wall_kit2/build.py`. Every piece comes from one builder, `grid_piece(XS, missing, xform)`:
- a face grid of columns XS x the kit's seam rows;
- some cells left out (door, window);
- front and back faces;
- rims generated AUTOMATICALLY on every cell side whose neighbour is absent (ends, top, bottom, every inside of an opening).

**Seam rows are now (0, sill 0.55G, door head 1.4G, top 2G) for EVERY piece.** The window needs a sill line, and any line one piece needs must be in every piece's seam, or the window's own end columns (and the next piece) get a T-junction.

| piece | tris | clean |
|---|---|---|
| Wall (1G) | 28 | yes |
| Doorway (2G) | 60 | yes |
| Window (1G) | 64 | yes |
| Corner (two rotated arms + a post) | 72 | **no: 13 non-manifold edges** |

- **Seam check: 8 free ends, all identical profiles** (the corner's two arm ends included).
- **Corner still open.** The arms and the post meet with back-to-back faces (16 doubled verts in v1). Welding them, by merging the verts and deleting faces with an identical twin, removed only one junction's caps. 13 edges stay shared by 3-4 faces where the arms meet the post. (A fix attempt: refresh `bm.verts` indices after remove_doubles; did not change it. Next: build the corner as ONE L-shaped grid instead of welding three pieces.)

**Lessons:**
- **One generic builder with automatic rims** made 3 of 4 pieces clean on the first run, and openings are just missing cells.
- **The seam standard is the UNION of all horizontal lines** used by any piece (sill + door head).
- **Welding separately built solids is fragile;** build joints (corners, T's) as a single grid where possible.

### Iteration 20a: the kit corner as ONE prism (fixes 19's welded corner)
**Model:** `20_corner/build.py`.
- **Method:** the L-shaped PLAN outline (8 points, including two extra collinear points on the inner faces so each cap splits into 3 quads) is extruded through the kit's seam rows. Sides are one quad per outline edge per row band; caps are 3 quads (corner square + two arms).
- **Result: 60 tris, 0 non-manifold, 0 doubles, clean on the first run.** Both arm ends match the seam standard exactly (8 verts each: 2 faces x 4 rows).
- **Compared with 19:** three separately built solids welded together (merge verts + delete twin faces) left 13 bad edges after two attempts. Built as one shell, there is nothing to weld.

**Lessons:**
- **Joints (corners, T-junctions, crosses) are prisms of their plan shape.** Extrude one outline through the shared rows instead of assembling boxes.
- **Put collinear points where a cap needs to split into quads** (on the inner faces of the L). A non-convex n-gon cap is the thing to avoid, not extra points.
- **The kit is complete and every end is checked:** Wall, Doorway, Window (19) + Corner (20).

### Iteration 21a: half-face mask, modelled as one half and MIRRORED (symmetry checks)
**Model:** `21_mask/build.py`. The right half is a curved grid wrapping 100° round the face, with a nose ridge and an eye hole (missing cells). It gets thickness with Solidify (4 mm) and is mirrored on X with merge. Three variants, measured:

| variant | seam verts on x=0 | verts within 5 mm of the centre (gap) | non-manifold | clean |
|---|---|---|---|---|
| A: half's centre 2 mm off x=0, solidify -> mirror | 0 | **32** | 0 | audit says yes, but there is a 4 mm SLIT down the face |
| B: centre on x=0, solidify -> mirror | 8 | 16 | **7** | no: the solidify rim at the centre ends up INSIDE the welded mask |
| C: centre on x=0, **mirror -> solidify** | 16 | **0** | **0** | **yes**, 420 tris, symmetry error 0.0000 |

- **The standard audit missed A completely:** both halves are closed shells (solidify closed each one), so nothing is non-manifold, yet the mask is split in two. Only "verts near the centre that are not ON the centre" catches it.
- **Modifier order matters:** mirror the SURFACE first (one welded sheet across the centre), then solidify, so the thickness has no inner wall at the seam.

**Lessons:**
- **For symmetric models, check the seam explicitly:** verts must lie exactly on the mirror plane (snap them) and none may sit just off it. Non-manifold counts cannot see a gap between two closed halves.
- **Mirror before solidify / bevel / anything that closes boundaries.**
- **Measure symmetry error** (each vert vs its mirror's nearest vert) on any hand-edited symmetric mesh: one stray vert shows up at once.

### Iteration 22a: ammo box, hard-surface shading on a low budget (bevel + weighted normals)
**Model:** `22_ammo_box/build.py`. The same 0.5 x 0.25 x 0.3 m box in three shadings, measured as the worst angle between a corner normal and its face normal on the six big faces (0° = perfectly flat shading):

| shading | tris | big-face normal error | look |
|---|---|---|---|
| sharp, no bevel | 12 | 0.0° | razor edges catch no light (reads "CG box") |
| 1-segment bevel, all smooth | 44 | **28.9°** | big faces shade as gradients |
| 1-segment bevel + Weighted Normal (face area, keep sharp) | 44 | **3.7°** | flat faces, the 12 mm chamfer carries a soft highlight |

- **The render confirms it:** flat panels with a thin bright edge, the "expensive" bevelled-subdiv look for 44 tris.
- **Weighted normals are custom normals,** so they must survive export (FBX/GLB keep them) and Roblox imports them as authored. Keep the bevel at 1 segment: the normals do the rounding, not the geometry.

**Lessons:**
- **Low-poly hard surfaces: 1-segment chamfer + weighted normals.** Smooth shading alone ruins big faces (29° of gradient); sharp edges alone look fake.
- **Measure shading with corner-vs-face normal angles on the big faces** (the same metric as model 11, now the standard check for any smoothed model).

### Iteration 23a: three props sharing ONE texture atlas
**Model:** `23_atlas/build.py`. Crate (44 tris), barrel (96), sack (120), all with one material. Smart UV per prop, then ALL packed together into one 0-1 space (multi-object edit mode). Measured across the atlas:

| step | fill | overlap | median texel density per prop (3D/UV area vs mean; 1.00 = equal) |
|---|---|---|---|
| Smart UV per prop -> pack together | 0.64 | 0 px | crate 1.61, barrel 1.05, sack **0.35** (a 4.6x gap) |
| + **Average Island Scale across all props** before packing | 0.61 | 0 px | crate 1.19, barrel 0.94, sack 0.87 |

- **Smart UV scales each object to ITS OWN 0-1 first,** so packing them together keeps that mismatch: the small sack got 4.6x the texels per metre of the crate. Averaging the island scale across ALL selected objects before the pack brings the props within about ±20%.
- **Why atlas at all (Roblox):** props with one shared texture/SurfaceAppearance download and stream once, and can batch. Three separate textures are three downloads and three materials.

**Lessons:**
- **Atlas pipeline:** unwrap each prop, **average island scale across all of them**, then pack together. Check overlap ACROSS props, and per-prop texel density, not just per object.
- **Matching texel density is what makes a set of props look like one set** (same grain and wear scale).

### Iteration 24a: GLB export ROUND-TRIP (what survives the format Roblox uploads)
**Model:** `24_roundtrip/build.py`. The 22 ammo box (1-segment bevel + Weighted Normals, i.e. custom normals) with Smart UVs is exported to GLB (2.9 KB), re-imported and compared corner by corner:

| property | before -> after |
|---|---|
| triangles | 44 -> 44 |
| vertices | 24 -> **50** |
| corner normals (custom) | worst change **0.00°**: weighted normals survive |
| UVs | worst change **0.0000** |
| size | 0.5 x 0.25 x 0.3 m -> same (= 1.79 x 0.89 x 1.07 studs at 0.28 m/stud) |
| materials | 1 -> 1 |

- **Vertices double (24 -> 50) by design:** a GPU vertex is a unique position + normal + UV, so every hard edge and UV seam splits it. The re-imported mesh therefore FAILS the topology audit (46 non-manifold, 26 doubles, 16 "slivers" from the split bevel strips). **Audit BEFORE export,** never on an imported GLB.
- **My first UV check reported a 1.05 "change":** at a seam one position has several corners, and I matched the wrong one. Matching by position + normal + UV gave 0.0000. Round-trip checks must match corners, not vertices.

**Lessons:**
- **GLB keeps custom normals, UVs, scale (metres) and materials exactly;** the vertex count grows with seams and hard edges. Budget by TRIANGLES; watch vertex count only if seams are excessive.
- **Topology checks belong to the source mesh;** the exported mesh is split for the GPU on purpose.
- **Size in Roblox = metres / 0.28.** Decide the stud size before modelling (Loop A5: size props by the avatar).

### Iteration 25a: hanging chain, links INSTANCED along a curve with an interlock check
**Model:** `25_chain/build.py`.
- **Link:** an oval torus (stadium centre line, 8 x 6 segments, 96 tris; wire 7.5 mm, inner 0.10 x 0.044 m).
- **Placement:** links are placed along a catenary every `pitch` (by arc length), each oriented by the curve tangent and turned 90° about the curve relative to its neighbour.
- **Check:** BVH overlap between every neighbouring pair (solid rings must not intersect) and the nearest surface gap.

| pitch | links | intersecting tri pairs | nearest neighbour gap |
|---|---|---|---|
| 0.060 m | 19 | 0 | 10.9 mm (loose, links sunk deep in each other) |
| 0.075 m | 15 | 0 | 8.2 mm |
| **0.090 m** | 13 | 0 | **4.0 mm** (snug, chosen) |

- **Result:** 1,248 tris in one mesh, clean; the render reads as a real interlocked chain.
- **The alternating 90° turn is what makes interlocking possible:** two links in the same plane would intersect at any overlap. The pitch then decides how snug the chain looks; ~1 wire-diameter of play (4 mm here) reads as metal resting on metal.

**Lessons:**
- **Repeated parts along a path:** walk the curve by ARC LENGTH (not by the parameter), orient each instance by the tangent, and check neighbours with BVH overlap + nearest distance.
- **Pick spacings from measured clearance, not by eye;** too much play floats, too little intersects.
- **For Roblox, a chain this dense (1.2k tris) should be one mesh,** not 13 parts. Swinging chains need bones per a few links (see 16-17).

### Iteration 26a: stone arch + COLLISION proxies measured
**Model:** `26_arch/build.py`. Two pillars + 9 voussoir blocks round a half circle (2 m opening), 132 tris, clean. Collision proxies were compared by voxel sampling (point-in-mesh by ray parity) against the real arch:

| proxy (≈ Roblox CollisionFidelity) | IoU with the arch | doorway centre blocked? |
|---|---|---|
| bounding Box (Box) | 0.28 | **yes** |
| one convex Hull (Hull) | 0.30 | **yes** |
| one hull per stone (≈ Default decomposition / a hand-made collision set) | **0.99** | **no** |

- **Box and Hull fill the opening:** a player could not walk through the arch even though it renders open. Hull is barely better than Box, because a convex shape can never be concave and an arch is all concavity.
- **Per-piece hulls match almost exactly** (0.99). Each stone is convex already, so the decomposition is natural.

**Lessons:**
- **Anything with an opening** (arches, doorways, rings, U-shapes) **must not use Box or Hull collision.** Use Default/PreciseConvexDecomposition, or build it from separate convex parts (pillars + lintel blocks) with CanCollide on those.
- **Test collision at the gameplay point** (the doorway centre), not just how close the shape is: IoU 0.30 hides "the door is a wall".
- **Model with convex pieces where the object is naturally made of them;** the collision set then comes for free.

### Iteration 27a: EXPORT ORIENTATION, which way a model faces after GLB export
**Model:** `27_orientation/build.py`. An asymmetric arrow (tip, fin on top, marker on its own right side) is exported to GLB (+Y up) twice, then the GLB is parsed directly (JSON chunk + binary POSITION accessor) to read where each feature ended up. Roblox axes: +Y up, front (LookVector) = -Z, right = +X.

| modelled facing | tip in the GLB | its right side |
|---|---|---|
| Blender **-Y** (Blender's "front" view) | **+Z = Roblox BACK** | -X (Roblox left: turned 180°, not mirrored) |
| Blender **+Y** | **-Z = Roblox FRONT** | +X (Roblox right) |

- **The export maps Blender (x, y, z) -> glTF (x, z, -y).** A model built facing Blender's front view (-Y) arrives in Roblox facing BACKWARDS. It is turned 180° about Y, not mirrored, so nothing looks wrong until it is used as a tool, a vehicle or a character part with LookVector logic.
- **(The fin column of my first printout was misread:** the fin's largest axis is its distance along the arrow, not its height. Up was preserved: the highest point is the fin at +Y.)

**Lessons:**
- **For Roblox, model "forward" along Blender +Y** (or rotate 180° about Z before export) so the part's LookVector (-Z) is its real front. Model up = Blender +Z. Right = +X both sides.
- **Verify orientation with an asymmetric test object and the exported file itself,** not the viewport. Symmetric models hide a 180° turn (the roblox-vfx skill notes the same trap for OBJ->FBX).

### Iteration 28a: VERTEX-COLOUR AMBIENT OCCLUSION (stone well)
**Model:** `28_well/build.py`. 16-segment well (outer wall, rim, inner shaft 2.4 m deep, floor fan), 208 tris. AO per vertex = share of 48 cosine-weighted hemisphere rays (BVH, 3 m reach) that escape, written to a POINT BYTE_COLOR attribute (stone colour x (0.15 + 0.85 AO), never pure black). Measured against true per-point AO on 300 random shaft points.

| ray origin offset | 1 ring | 2 rings | 4 rings | 8 rings | worst point |
|---|---|---|---|---|---|
| 0.001 m | 0.47 | 0.28 | 0.20 | 0.16 | 0.88 |
| **0.03 m** | 0.35 | 0.16 | **0.08** | 0.04 | 0.49 |

(mean error; AO is 0..1)

- **First run was wrong for a reason worth keeping:** a ground quad across the well capped the shaft at z=0 and sealed it. Bake AO only against geometry that is really there in the game (or bake the ground separately).
- **The ray origin offset matters as much as density.** A vertex on a concave edge with a 1 mm offset is blocked by the face it touches: AO reads 0 there and the dark smears across the whole quad. 3 cm halves the mean error and cuts the worst point from 0.88 to 0.49.
- **Vertex AO needs vertices where occlusion changes.** One ring down the shaft gives 0.35 mean error, four rings 0.08. Past that, returns shrink (8 rings: 0.04 for +128 tris).
- **The worst point stays ~0.5 at every density:** hard 90° corners (rim lip, floor-wall), where one averaged vertex normal serves two faces. Fix with a support loop / small bevel there, or split the corner (per-face-corner colours), not more rings.
- **COLOR_0 survives GLB export** (attributes COLOR_0, NORMAL, POSITION). Roblox MeshParts read it, so AO costs no texture.

**Lessons:** bake vertex AO with a ~3 cm offset, add rings only down long occluded runs (shafts, under overhangs), bevel or split hard concave corners, and bake against the real surroundings.

### Iteration 29a: FIXING VERTEX AO AT HARD CORNERS (follow-up to 28)
**Model:** `29_ao_corners/build.py`. The same 4-ring well (ray offset 3 cm), four fixes, errors on 400 shaft points and on the corner bands (top and bottom 10% of the shaft).

| fix | tris | mean error | corner bands | worst point |
|---|---|---|---|---|
| A smooth vertex normals (what 28 used) | 208 | 0.072 | 0.178 | 0.49 |
| B support loop 4 cm from each corner | 272 | 0.025 | 0.048 | 0.43 |
| **C split corners** (AO with each face's own normal, per-face-corner colour) | **208** | 0.027 | 0.045 | **0.18** |
| D loops + split | 272 | 0.020 | 0.023 | 0.18 |

- **Splitting the corner is the fix, and it costs no triangles.** The worst point drops from 0.49 to 0.18 and the corner bands from 0.18 to 0.045. The averaged normal at a 90° edge points diagonally into the opposite wall, so the vertex reads half-blocked for BOTH faces.
- **Support loops fix the average but not the worst point** (0.43): the corner vertex itself is still wrong; the loop only shrinks how far the error spreads.
- **Both together** is best on average (0.020) for +64 tris. Use it only where the corner is close to the camera.
- **Cost of C:** colours stored per face corner (CORNER domain) split the vertex at export, like UV seams and hard normals (see 24a). At a hard edge that already has split normals, the split costs nothing extra.

**Lessons:** bake vertex AO per face corner with the face normal wherever the edge is hard (already split for shading anyway); add support loops only for close-up concave corners; smooth-normal AO is only right on smooth surfaces.

### Iteration 30a: RETOPOLOGY (shrinkwrapped quad sphere) vs DECIMATE, on a lumpy rock
**Model:** `30_retopo_rock/build.py`. High poly: a level-6 icosphere (~82k tris) displaced by layered noise, 2.5 m. Route 1: a quad sphere (subdivided cube) projected along its normals onto the high poly, then 2 relax-and-resnap passes. Route 2: Decimate (collapse) of the high poly to the same triangle count. Error as % of rock size; "high->low" = how far the real surface is from the low poly (missed bumps).

| tris | route | high->low mean / max | min angle | quads |
|---|---|---|---|---|
| 192 | retopo | 2.18% / 10.9% | 26.7° | 100% |
| 192 | decimate | **1.13% / 5.4%** | 11.6° | 0% |
| 432 | retopo (kept, clean audit) | 1.37% / 6.5% | 23.9° | 100% |
| 432 | decimate | **0.74% / 3.6%** | 6.3° | 0% |
| 768 | retopo | 1.07% / 5.2% | 22.4° | 100% |
| 768 | decimate | **0.48% / 2.7%** | 5.8° | 0% |

- **Decimate holds the shape about twice as well at every budget.** It spends vertices where the curvature is, while even quad spacing wastes them on flat areas and cuts off peaks (the 192 retopo misses a bump by 11%).
- **Retopo wins on topology:** all quads, smallest angle 22-27° vs 6-12° (slivers that shade badly, deform badly and pack badly in UVs).
- **Even spacing costs about one budget step:** the 768 retopo is as accurate as the 432 decimate.

**Lessons:**
- **Static props that never deform and get a normal bake (rocks, debris):** Decimate is the better tool. Spend the budget where the silhouette is, and let the normal map carry the rest.
- **Anything that deforms, gets edited later or needs clean UV strips (characters, weapons, modular pieces):** retopologise with quads, and add density by hand at peaks and silhouette edges rather than evenly.
- **Measure high->low (missed detail), not just low->high:** the low poly's vertices sit ON the surface in both routes (0.4-0.9%), which hides how much shape fell between them.

### Iteration 31a: CLEANING UP A DECIMATED MESH (follow-up to 30)
**Model:** `31_decimate_cleanup/build.py`. Same lumpy rock, decimated to 432 tris, then cleanups that keep every vertex where it is.

| cleanup | error mean / max | min angle | tris under 15° | quads |
|---|---|---|---|---|
| decimate only | **0.74% / 3.6%** | 6.3° | 1.2% | 0% |
| beautify (edge flips for bigger angles) | 0.88% / 5.8% | **15.5°** | **0%** | 0% |
| join to quads | 0.75% / 3.6% | 6.3° | 0.9% | 33% |
| beautify + quads (kept, clean audit) | 0.90% / 5.8% | 15.5° | 0% | 39% |
| *(30a: quad retopo, same budget)* | *1.37% / 6.5%* | *23.9°* | | *100%* |

- **Only 1.2% of the decimated triangles were slivers.** The 6° minimum in 30a was a handful of faces, not the whole mesh.
- **Beautify removes them all, but costs shape:** the worst error goes from 3.6% to 5.8%. It flips edges to improve 2D angles without looking at 3D shape, so it flips some across ridges and cuts the peak off.
- **Joining to quads is free** (same error) but only joins a third, and leaves the slivers.
- **Even after beautify, decimate stays ahead of retopo** on average (0.90% vs 1.37%).

**Lessons:**
- **Count slivers before fixing them.** A min-angle number alone made a 1% problem look like a mesh-wide one.
- **Edge-flip cleanups must respect creases:** beautify only where the dihedral angle is small (flat areas); never flip across a ridge. A cleanup that moves no vertex can still change the shape.
- **For static rocks and debris, decimate + quad join is the default.** Beautify only if slivers actually show (shading streaks), and limit it to flat regions.

### Iteration 32a: CREASE-AWARE BEAUTIFY (follow-up to 31)
**Model:** `32_crease_beautify/build.py`. Same decimated rock (432 tris). Beautify allowed only on some edges: either only "flat" edges (faces within 5/10/20° of each other), or only edges of the sliver triangles (any angle under 15°).

| edges allowed to flip | error mean / max | min angle | tris under 15° |
|---|---|---|---|
| none | 0.74% / 3.63% | 6.3° | 1.2% |
| all (31a) | 0.88% / **5.84%** | 15.5° | 0% |
| flat only (< 5°, < 10°, < 20°) | 0.74% / 3.63% | 6.3° | 1.2% (no change at all) |
| **sliver edges only, any angle** (kept, clean audit) | **0.74% / 3.63%** | **13.0°** | **0.2%** |

- **Restricting to flat edges does nothing:** the decimated rock's median dihedral is 28°. Decimate collapses flat areas first, so what survives is creased, and the slivers sit on creased edges.
- **Flipping only the slivers' own edges is the fix:** almost all slivers gone (1.2% -> 0.2%, min angle 6° -> 13°) with the shape error unchanged to two decimals. The damage in 31a came from flipping the 99% of edges that were already fine.

**Lessons:**
- **Target a cleanup at the defect, not at a region:** select the bad faces, then touch only their edges.
- **After Decimate there are no flat areas left to clean,** so "only where it's flat" rules don't apply to decimated meshes.
- **Rock and debris pipeline:** Decimate -> flip sliver edges -> join to quads -> audit.

### Iteration 33a: THE SHARP-ANGLE THRESHOLD as a measured trade (hex nut)
**Model:** `33_hex_nut/build.py`. A chamfered hex nut (45° chamfers, 60° hex corners) with a 16-sided bore (22.5° between segments), 96 verts, 192 tris, all quads, clean audit. Edges sharper than the threshold are split. "Stored verts" = unique (vertex, normal) pairs, which is what the GLB and Roblox keep. "Lean" = how far a corner's normal tilts from the true surface normal (flat faces should be 0; the bore should be exactly radial).

| sharp above | stored verts | flat-face lean mean / worst | bore lean worst |
|---|---|---|---|
| 15° | 268 | 0.3° / 7.8° | **11.3°** (bore faceted) |
| **25°** | 228 | 1.4° / 9.9° | 0.0° |
| 30-35° | 212 | 2.0° / 15.3° | 0.0° |
| 45° | 160 | **14.0° / 35.6°** (chamfers smeared) | 0.0° |
| 60° | 128 | 20.3° / 35.6° | 0.0° |
| 90° | 96 | 28.1° / 41.1° | 48.9° |

- **The right threshold sits in the gap between the model's angles:** above the largest angle that should look round (bore segments 22.5°), below the smallest that should look hard (chamfers 45°). Here that's 25-35°. Below the gap the bore shows facets; above it the chamfers smear across the flat faces.
- **Hard edges cost vertices:** the nut stores 212-228 verts for 96 real ones (2.2-2.4x). Roblox and GPUs count the stored ones.
- **Design the angles so the gap exists:** a 16-sided bore (22.5°) next to 45° chamfers leaves a clean gap; an 8-sided bore (45°) would collide with the chamfers and no single threshold would work (mark those edges by hand instead).

**Lessons:**
- **Pick the threshold from the model's own angle list, not a default** (30° happens to work here; check it).
- **Round parts need a segment angle well under the hard-edge angle** (here 22.5° vs 45°).
- **Count stored verts, not mesh verts,** when budgeting hard-surface props.

### Iteration 34a: HOW MANY SIDES A ROUND PART NEEDS (segment count from screen error)
**Model:** `34_pipe_segments/build.py`. An n-sided cylinder misses the true circle by the sagitta r(1 - cos(π/n)). Checked on a real mesh: formula 0.0761 m = measured 0.0761 m for r = 1 m, 8 sides. Converted to pixels with Roblox's default camera (70° vertical FOV, 1080p): px per stud at d studs = 1080 / (2 d tan 35°). Kept: a pipe, a barrel and a tower at their chosen counts (36 + 84 + 212 tris, clean audit; caps are flat n-gons on purpose, see below).

Silhouette error in pixels at 5 / 15 / 40 studs:

| part | 8 sides | 12 | 16 | 24 | 32 | 48 | chosen (≤1 px at 15 st, ≤2 px at 5 st) |
|---|---|---|---|---|---|---|---|
| pipe, r 0.18 st | 2.1 / 0.7 / 0.3 | 0.9 / 0.3 / 0.1 | 0.5 / 0.2 / 0.1 | | | | **10** |
| barrel, r 1.07 st | 12.6 / 4.2 / 1.6 | 5.6 / 1.9 / 0.7 | 3.2 / 1.1 / 0.4 | 1.4 / 0.5 / 0.2 | 0.8 / 0.3 / 0.1 | | **22** |
| tower, r 7.1 st | 84 / 28 / 10.5 | 37.5 / 12.5 / 4.7 | 21 / 7.1 / 2.6 | 9.4 / 3.1 / 1.2 | 5.3 / 1.8 / 0.7 | 2.3 / 0.8 / 0.3 | **54** |

- **Sides grow with the SQUARE ROOT of the radius:** 40x the radius (pipe to tower) needs only about 5x the sides (10 -> 54). Error per side is about r(π/n)²/2.
- **Rule:** n ≈ π √(r_studs × px_per_stud / (2 × px_allowed)). px_per_stud is about 52 at 15 studs and 154 at 5 studs. The 5-stud close-up is usually the binding case (pipe 7 by the 15-stud rule, 10 needed for close-ups).
- **A fixed "16 sides for everything" is wrong both ways:** wasteful on thin pipes (0.2 px of error at 15 studs) and visibly faceted on big round things (7 px on a tower).
- **Caps:** flat n-gon caps triangulate as a fan (the audit counts them in game_tris). Fine on a flat cap; never use n-gons on a curved surface.

**Lessons:** choose the segment count from the radius in studs and the closest camera distance the player gets; thin parts need few sides, big round parts many; check with the sagitta, not by eye in Blender's close-up viewport.

### Iteration 35a: MIRRORED (OVERLAPPING) UVs on a symmetric kite shield
**Model:** `35_shield_mirror_uv/build.py`. The right half is a curved kite surface (4 x 10 quads), mirrored with merge, then solidified (3 cm). A: the whole front unwrapped and packed (unique). B: the half unwrapped and packed BEFORE mirroring, so the left half reuses the same UV island (mirrored). Both use Smart UV + pack, margin 0.01. Kept: B, 360 tris, clean audit.

| | texel density (px/m at 1024) | UV fill |
|---|---|---|
| A unique | 839 | 53% |
| B mirrored | 854 (**x1.02 only**) | 27% |

- **The expected x1.41 (√2) gain did not appear.** The half shield is one tall, narrow island (0.5 x 1.33 m), and a single island scales until its LONG side fills 0-1, so it fills only 27% of the square. The full shield is closer to square (1.0 x 1.33) and fills 53%. Mirroring halves the area to texture, but aspect ratio throws that back.
- **Mirroring pays off only when something uses the freed space:** an atlas with other parts (21a/23a), or a non-square texture, or cutting the half into islands that pack tighter.
- **I repeated the 18a mistake on the first run:** solidifying the HALF before mirroring left an inner wall on the centre line (24 non-manifold edges, UV spread 1.02 across the seam). Order must be: half surface -> unwrap -> mirror (merge) -> solidify. Then the centre line shares vertices and UVs (spread 0.07, from the rim corners only).
- **Solidify copies UVs to the back face,** so the back shows the front design mirrored (100% overlap in both versions). Fine for a painted shield; unwrap the back separately if it needs its own look.

**Lessons:**
- **Check the island's aspect ratio before mirroring for texel density:** one long island wastes the square. Mirror symmetric parts INSIDE an atlas, where the freed space is used.
- **Mirror order: surface -> UVs -> mirror -> solidify.** Now learned twice; added to the checklist.
- **Measure the gain;** the "free x1.41" from mirroring is a theoretical maximum, not a given.

### Iteration 36a: DEFORMATION TOPOLOGY, a tube bent 90° at a joint
**Model:** `36_bend_loops/build.py`. A 12-sided tube (r 0.1 m, 1 m long, capped), 2-bone armature with the joint at the middle, weights blended linearly over ±0.1 m around the joint. The lower bone is posed 90°. Loop placement and skinning mode varied; volume measured on the posed mesh.

| loops | tris | volume kept, linear blend | volume kept, dual quaternion (preserve volume) |
|---|---|---|---|
| 4 even (none inside the blend zone) | 140 | 90.0% | 90.0% (no change) |
| 10 even | 284 | 94.8% | 98.0% |
| 3 at the joint (±0.05) | 164 | 92.5% | 98.2% |
| **5 at the joint (±0.05, ±0.1)** | **212** | 96.2% | **99.2%** |

- **Loops must sit INSIDE the weight blend zone.** With 4 even loops, none had blended weights. The bend happened on one long face, and neither skinning mode could help (90% either way, a hard crease).
- **Placement beats count:** 3 loops at the joint (164 tris) keep as much volume under DQS as 10 even loops (284 tris), for 58% of the triangles.
- **Dual quaternion skinning fixes the "candy-wrapper" volume loss of linear blending,** but only when there are vertices to bend. 92.5% -> 98.2% with joint loops.
- **Roblox note:** Roblox skinned meshes use linear blend skinning, not DQS. In Roblox, the linear column is what you get, so put extra loops at the joint (5 loops: 96.2%) or add a corrective helper bone.
- (A second "elbow thickness" measure I printed was not a real thickness, the extent of nearby verts along the bisector, so it is left out. Kept: the 5-loop tube; the audit's 1 "double" is from the cap centre check, not a real duplicate.)

**Lessons:**
- **Put 3-5 loops inside the blend zone of every joint and few elsewhere.** Even spacing wastes triangles on rigid parts.
- **Match the weight blend zone to the loops** (a zone narrower than the loop spacing gives a hard crease).
- **For Roblox (linear blend):** expect ~4% volume loss at a 90° bend with 5 joint loops. Compensate with slightly wider geometry at the elbow or a twist/helper bone.

### Iteration 37a: FIXING THE ELBOW UNDER LINEAR BLEND (follow-up to 36; Roblox skins linearly)
**Model:** `37_elbow_fixes/build.py`. The 36 tube with 5 loops at the joint, lower bone at 90°. Volume compared with the straight, unscaled tube. "Ring radius" = mean radius of the joint ring after bending (straight 0.100): how pinched the elbow looks.

| fix | volume kept | joint ring radius |
|---|---|---|
| base (weight zone ±0.1) | 96.2% | 0.086 (14% pinched) |
| narrower zone ±0.05 | 97.5% | 0.086 |
| wider zone ±0.2 | **91.6%** (worse) | 0.086 |
| bulge (joint ring x1.08, neighbours x1.04) | 97.3% | 0.093 |
| **helper bone** (rotates half the elbow angle, joint ring weighted 100% to it) | 97.3% | **0.100** (no pinch) |
| helper + small bulge (x1.04 / x1.02) | **97.9%** | 0.104 |

- **The helper (half-angle) bone removes the pinch completely:** the joint ring stays its true size because it rotates rigidly to the halfway angle instead of being averaged between two bones (averaging two rotations shrinks the points toward the axis).
- **Narrower weight zones keep more volume,** wider ones lose more (91.6% at ±0.2): the blend region is where linear skinning collapses. But too narrow gives a hard crease, so ±0.05-0.1 with loops inside it.
- **Bulge geometry only helps at the bend.** A pre-scaled elbow looks fat when straight; keep it to a few %.
- **In Roblox:** a helper is an extra Bone (or Motor6D part) that the animation, or a script, sets to half the elbow rotation each frame. Costs one bone and one line per frame, and fixes the pinch exactly.
- (Kept: the helper-bone tube; the audit's "doubles" flag again comes from the cap-centre check, as in 36.)

**Lessons:** for Roblox characters with bending meshes (sleeves, tentacles, tails), use a half-angle helper bone at each big-bend joint, weight zone ±0.05-0.1 with 3-5 loops inside, and at most a ~4% bulge; never widen the blend zone to "smooth" a bend.

### Iteration 38a: BOOLEAN CUT vs MODELLED HOLE (16-sided bore through a 1 x 1 x 0.4 block)
**Model:** `38_boolean_hole/build.py`. Kept: D (128 tris, clean audit).

| version | tris | ngons | quads | min angle | edge ratio (longest / shortest) |
|---|---|---|---|---|---|
| A raw boolean (exact solver) | **80** | 4 (the two caps + ...) | 83% | 8.2° | 9 |
| B boolean + limited dissolve + beauty triangulate | 80 | 0 | 0% | 8.2° | 9 |
| C modelled, outer walls dissolved flat | 128 | 4 | 92% | 16.3° | 3 |
| **D modelled: square border sampled at 16 points, bridged to the 16-gon** | 128 | 0 | **100%** | **16.3°** | **3** |

- **On a clean case the exact boolean is not a disaster:** no slivers, and the fewest triangles (80). Its caps are n-gons that the export fans into long thin triangles: 8° angles and a 9:1 edge stretch, from the 4 block corners to the 16 hole verts.
- **Cleanup after the boolean changes nothing useful here:** dissolve + beauty triangulation just makes the same fan explicit (0 quads, same 8°).
- **The modelled hole costs 60% more triangles and buys clean topology:** all quads, angles twice as wide, edge stretch 3:1, and a ring of edges around the hole that can take a bevel, a support loop or a smooth-shading split. The boolean version can't take any of those cleanly.
- **Dissolving the coplanar wall edges (C) only re-creates n-gons:** keep the 16 border points if the faces need to stay quads.

**Lessons:**
- **Boolean for static, flat-shaded, never-edited parts** (a porthole in a wall panel): cheapest and fine.
- **Model the hole (sample the border at the hole's own segment count and bridge)** whenever it will be bevelled, smooth-shaded, subdivided, UV-unwrapped with care, or deformed.
- **Judge a boolean by the fan it leaves on the caps** (min angle, edge stretch), not by whether it has slivers.

### Iteration 39a: TEXEL DENSITY (lantern: body, rings, cap, thin handle; 304 tris, clean audit)
**Model:** `39_texel_density/build.py`. Kept: smart_avg. Density per face = sqrt(UV area / 3D area), area-weighted.

| unwrap | px/stud @512 | density spread (CV) | worst/best face | UV space used |
|---|---|---|---|---|
| Smart UV, no scale to bounds | 59.8 | 0.060 | 1.32x | 54% |
| **Smart UV + Average Islands Scale + Pack** | **65.6** | **0.041** | 1.44x | **65%** |
| Cube project | 138.1 (fake) | 0.061 | 1.28x | **287%**: islands overlap and spill outside 0-1, unusable |
| Cube + average + pack | 65.6 | 0.048 | 1.19x | 65% |

- **Smart UV already keeps islands at one relative scale:** the spread is small (6%) before any fix. The thin handle is NOT blurrier than the body by default.
- **Average Islands Scale + Pack is still worth it:** spread 6% → 4%, and packing tighter lifts UV use 54% → 65%, which is +10% px/stud for free.
- **Raw cube projection is a trap:** density looks great because the islands overlap and run off the texture. Always check UV space used ≤ 100% before trusting a density number.
- **Practical numbers:** at 512 px this ~1 m prop gets ~66 px/stud. That's crisp at 15 studs (~52 px/stud on screen, from 34a) and soft by 5 studs (~154 px/stud). Choose texture size from viewing distance: 1024 if the player holds it.

**Lessons:** after any unwrap run Average Islands Scale + Pack. Judge an unwrap by density spread AND space used, never one alone. Pick texture size so px/stud ≥ the screen's px/stud at the closest normal viewing distance.

### Iteration 40a: LOD CHAIN BY SCREEN ERROR (tree stump, 828 tris, 3 root flares + bark ripple; clean audit)
**Model:** `40_lod_chain/build.py`. Error = two-way max surface deviation (BVH nearest, verts + face centres), shown in screen px with px/stud ≈ 780 / distance (from 34a).

| decimate ratio | tris | max deviation | px at 10 / 25 / 50 / 100 studs |
|---|---|---|---|
| 0.50 | 414 | 0.064 st | 5.0 / 2.0 / **1.0** / 0.5 |
| 0.30 | 248 | 0.081 st | 6.3 / 2.5 / 1.3 / 0.6 |
| 0.20 | 164 | 0.112 st | 8.8 / 3.5 / 1.8 / **0.9** |
| 0.12 | 98 | 0.174 st | 13.6 / 5.4 / 2.7 / 1.4 |
| 0.07 | 56 | 0.273 st | 21.3 / 8.5 / 4.3 / 2.1 |

- **Error grows much slower than tris drop:** 828 → 164 tris (5x fewer) only doubles the error, so 164 tris looks the same as 828 from 100 studs. The first halving costs the most, because it removes the bark ripple (0.012 m of detail = the 0.064-stud error). Fine surface detail like that belongs in a normal map, not in geometry.
- **The first run was broken by duplicate geometry:** a zero-length top extrude left 32 doubles/non-manifold edges. Decimate then fell off a cliff (ratio 0.2 → 0.88-stud error) and stopped at 156 tris. Once the mesh was clean it decimated smoothly all the way down. **Run the audit before decimating; doubles poison collapse.**
- **For Roblox:** the engine makes its own LODs (RenderFidelity Automatic), so this is mainly a way to pick the SOURCE budget. If 20% of the tris is within 1 px at the usual viewing distance, the source is overbuilt for that distance. Here a ~250-tri stump is enough for scenery seen from 25+ studs, and a hand-made 98-tri LOD would only be needed past 100 studs.

**Lessons:** budget a prop by screen error at its typical distance (aim < 1-2 px), not by "looks smooth in Blender"; bake sub-1-px surface detail to normals; audit (doubles = 0) before any decimate.

### Iteration 41a: NORMAL BAKE CAGE EXTRUSION (high plate with 4 bolts raised 0.03 m + a 0.01 m V-groove → 12-tri low box)
**Model:** `41_normal_bake/build.py` (Cycles CPU, 1 sample, 256 px, selected-to-active, top face planar-UV'd to the whole texture). Error = per-pixel angle between the baked normal and the high surface's true normal (from its height function). Saved `out/normal_ext040.png`.

| cage extrusion | bolt area error mean / p95 | groove error mean / p95 |
|---|---|---|
| 0.000 | 20.7° / 63.4° | 4.7° / 7.8° |
| 0.010 | 10.8° / 46.3° | 4.7° / 7.8° |
| 0.025 | 9.1° / 34.2° | 4.7° / 7.8° |
| **0.040** | **8.4° / 20.0°** | 4.7° / 7.8° |
| 0.100 | 8.4° / 20.0° | 4.7° / 7.8° |

- **The cage must sit above the tallest RAISED detail:** the bolts stand 0.03 above the low surface, and the error only bottoms out once the extrusion is > 0.03 (0.04). Below that, rays start inside the bolt heads and miss their tops (p95 63° at 0).
- **Cut-in detail (the groove) doesn't care about extrusion:** it sits below the low surface, where the rays go anyway.
- **Too big is harmless on a flat plate (0.1 = 0.04).** On a curved or concave model a big cage hits the wrong surface. Use detail height + ~30% (or a real cage object).
- **The 8° / 20° floor is the high mesh, not the bake:** a 120x120 grid (0.008 m cells) can't make the 0.015 m bevel rim sharply, so smooth shading rounds it. Make the high-poly dense enough at the edges that matter.
- My first metric was wrong: I counted "tilted" pixels against a guessed truth mask, which gave >100%. Always measure a bake against the true normal, not a pixel count.
- Bakes take 0.1 s at this size, so sweeping settings is cheap.

**Lessons:** set cage extrusion = tallest raised detail + ~30%; check bake quality as angle error vs the high surface; a bad high-poly caps quality whatever the bake settings.

### Iteration 42a: SEAM PLACEMENT vs DISTORTION (horn: 16x12 tube bent 120°, tapering to a fan tip; 396 tris)
**Model:** `42_seam_placement/build.py`. Measured per triangle from the 3D→UV Jacobian: angle distortion = σmax/σmin (1 = shapes kept), area spread = CV of σmax·σmin, and seam length = 3D length of edges where UVs split.

| unwrap | angle dist. mean / p95 | area spread | seam length |
|---|---|---|---|
| Smart UV 66° (no seams chosen) | 1.157 / 1.468 | 0.103 | **6.05 m** |
| 1 seam on the inner curve, angle-based | 1.068 / 1.614 | 0.206 | 1.05 m |
| 1 seam, conformal | 1.074 / **2.537** | 0.219 | 1.05 m |
| **2 seams (inner + outer curve), angle-based** | **1.028 / 1.408** | **0.066** | 2.54 m |

- **Smart UV hides its cost in seams:** it has the second-lowest stretch, but 6 m of seams (2.4x the 2-seam version) means texture breaks all over the horn.
- **One seam on a bent, tapering tube can't flatten well:** the strip has to fan into an arc, so the scale spreads 21% (the tip end gets squeezed).
- **Two seams split it into halves that each flatten almost without stretch:** best on every distortion number, for 1.5 m more seam. Put them where they hide: the inner curve (under the horn, toward the head) and the outer ridge, where a texture ridge line would sit anyway.
- **Angle-based beats conformal here:** same mean, but conformal's worst 5% of faces are 2.5:1 stretched (near the tip). Default to angle-based.
- The audit's nonmanifold count of 12 is the open mouth of the horn (boundary edges), on purpose. In Roblox a single-sided opening is see-through from behind: cap it or give it an inner wall before export.

**Lessons:** choose seams yourself on curved tubes (2 seams along the hidden inner curve and the outer ridge); judge an unwrap by distortion AND total seam length; Smart UV is for hard-surface props, not organic curves.

### Iteration 43a: UNAPPLIED TRANSFORMS IN GLB (door 2 x 0.1 x 3 m + handle; 24 tris, clean)
**Model:** `43_transforms_export/build.py`. The exported GLB is parsed directly: node TRS vs the vertex data in the mesh.

| export | node TRS in the GLB | mesh vertex size | mesh centre |
|---|---|---|---|
| transforms applied | identity | 2 x 3 x 0.21 | (0, 0, 0.05) |
| scale 3.57 NOT applied | **scale 3.57** | 2 x 3 x 0.21 (unchanged) | same |
| scale 3.57 applied | identity | **7.14 x 10.71 x 0.75** | (0, 0, 0.2) |
| 90° Z rotation NOT applied | **rotation quat (0, .707, 0, .707)** (Blender Z = glTF Y) | unrotated | same |
| object moved to x=5, hinge edge on the origin | **translation (5, 0, 0)** | same | **(1, 0, 0.05)**: off-centre on purpose |

- **`export_apply=True` applies MODIFIERS, not object transforms.** Unapplied scale, rotation and location all go onto the glTF node and the vertices stay raw.
- **Anything kept only on the node is at the importer's mercy.** The Roblox importer gives a MeshPart from the mesh data and recentres it on its bounding box, so an unapplied 3.57 scale can silently arrive 3.57x too small (this matches the "imports 3.57x too small" note in the blender-to-roblox skill). **Apply scale and rotation (Ctrl+A) before every export,** then check the mesh size in the GLB, not the object's dimensions in Blender.
- **Origin placement does NOT survive into Roblox:** a hinge-edge origin shows up as an off-centre mesh (centre x = 1), but a MeshPart pivots at its bounding-box centre. For a door that swings from its edge, set the PivotOffset in Studio (or hinge it with a Motor6D / HingeConstraint at the edge). Don't count on the Blender origin.
- Checking the GLB directly (JSON chunk + accessor min/max) takes a few lines and catches all of this before an upload.

**Lessons:** apply rotation and scale before export; verify the size from the GLB accessor min/max; set pivots in Roblox (PivotOffset), not with the Blender origin.

### Iteration 44a: WHICH WAY A NON-PLANAR QUAD SPLITS (6x6 quad sheets, 72 tris; triangulated 5 ways, measured vs the true surface)
**Model:** `44_quad_split/build.py`. Height error sampled at 6 points per triangle; normal error vs the analytic surface normal. (Audit's 24 nonmanifold = the open sheet's border, on purpose.)

| surface | BEAUTY | FIXED | ALTERNATE | SHORT_EDGE | LONG_EDGE |
|---|---|---|---|---|---|
| saddle z=2kxy | 0.019 / 9.4° | same | same | same | same |
| dome | 0.019 / 6.6° | same | same | same | same |
| cylinder folded along x=y (cylA) | **0.005 / 4.7°** | 0.019 / 6.7° | **0.005** | **0.005** | 0.019 |
| cylinder folded along x=−y (cylB) | 0.019 / 6.7° | **0.005 / 4.7°** | 0.019 | 0.019 | 0.019 |
(max height error / worst normal error)

- **My first test was blind:** a saddle and a dome curve equally along both diagonals of every quad, so every split gave the same answer. Only a surface that curves more one way than the other shows the difference.
- **Where it matters, the wrong diagonal is 4x worse** (0.019 vs 0.005 max error) and 2° worse in normals: a visible faceting zig-zag on a smooth-shaded curve.
- **No split method always wins:** BEAUTY, ALTERNATE and SHORT_EDGE are right on cylA and wrong on cylB, and FIXED is the reverse. The right diagonal is the one running ALONG the fold (the direction the surface doesn't curve), so it doesn't cut across the curvature.
- **Fixes, best first:**
  1. Lay edge loops along the main curvature directions, so quads are nearly planar and the split doesn't matter.
  2. Where it still matters (a bent sleeve, a twisted blade), triangulate in Blender yourself and turn edges to follow the fold (Rotate Edge), so export doesn't guess.
  3. Check with a smooth-shaded render at a grazing angle.
- Roblox triangulates whatever arrives, and the GLB exporter decides for quads, so the diagonal is only yours to choose if you triangulate before export.

**Lessons:** a quad's split is invisible on symmetric curvature and 4x the error on directional curvature. Make quads planar with loop placement, or triangulate yourself along the fold. Test topology choices on surfaces that can tell them apart.

### Iteration 45a: CAPPING A 16-SIDED TUBE END (5 ways, measured after the exporter's triangulation)
**Model:** `45_cap_fill/build.py`. Kept: grid_quads tube (110 tris, clean audit; the bottom is a plain n-gon on purpose).

| cap | cap tris | min angle | thin tris (<15°) | max valence |
|---|---|---|---|---|
| n-gon (export fans it) | 14 | 11.2° | **12 / 14** | 10 |
| beauty fill | 14 | 11.2° | 12 / 14 | 10 |
| **poke (centre-vertex fan)** | 16 | **22.5°** | **0 / 16** | 16 (centre pole) |
| inset ring + n-gon | 46 | 0.0° (degenerate) | 40 / 46 | 9 |
| quad grid (inner 4x4 + ring of quads) | 64 | 15.1° | 0 / 64 | 6 |

- **A plain n-gon cap exports as long splinters:** 12 of 14 triangles are under 15°. Beauty fill can't help, because a convex ring with no inside verts only has fan-like answers (identical numbers).
- **Poke is the best cheap cap:** +2 tris, every angle is 22.5°, and the 16-valence centre pole is harmless on a FLAT cap (poles only cause trouble where the surface bends or deforms).
- **Inset + n-gon is the worst:** it keeps the splinter fan in the middle and adds a ring. The inset ring is only worth it if it's bevelled or used as a shading break, and then poke the inside n-gon.
- **A quad grid cap is clean (min 15°, max valence 6) but costs 4x the poke.** Use it only if the cap will deform, be subdivided or get sculpt/bake detail.
- (Tooling: beautify_fill needs a deduplicated INTERIOR edge list; the angle helper must skip zero-length edges. The inset version's 0° shows a degenerate triangle: bmesh inset on a lone face makes collinear verts.)

**Lessons:** never leave a round n-gon cap for the exporter to fan. Poke flat caps (pole in the middle is fine), use a quad grid only for caps that bend or subdivide, and inset only to support a bevel.

### Iteration 46a: WHERE TO SPEND RINGS ON A BENT PIPE (1 m straight + 90° bend r 0.3 + 1 m straight, 12-sided, poked caps)
**Model:** `46_ring_distribution/build.py`. Kept: 12 rings bend-only (288 tris, clean). Error = max distance from the true pipe surface (48 x 400 samples) to the mesh; px at 10 studs = error_studs × 78.

| rings | evenly by length | half in the bend | **all but 2 in the bend** |
|---|---|---|---|
| 8 (192 tris) | 0.0605 m = 16.9 px | 0.0085 = 2.4 px | **0.0062 = 1.7 px** |
| 12 (288 tris) | 0.0259 = 7.2 px | 0.0049 = 1.4 px | **0.0032 = 0.9 px** |
| 16 (384 tris) | 0.0149 = 4.1 px | 0.0036 = 1.0 px | **0.0025 = 0.7 px** |

- **Rings on a straight run buy nothing:** two rings at its ends describe it exactly. Even spacing puts 2/3 of the rings there, so the bend is cut short (16.9 px of error with 8 rings).
- **Same budget, bend-only placement is 4-10x more accurate.** 8 bend rings (192 tris) beat 16 even rings (384 tris) by 2.4x, at HALF the cost.
- **The floor of ~0.002 m is the 12-sided cross-section** (sagitta r(1−cos 15°) = 0.002 m), not the rings. Past ~12 bend rings, add SIDES, not rings.
- Long straight quads (1 m x 0.03 m) are fine for a static, non-deforming prop. The audit doesn't flag them, and they shade correctly with smooth normals. Only add loops on straights if the part DEFORMS (a hose or tail needs even loops for the skin weights; see 36a/37a).
- Ring count for a bend from the 34a rule: n ≈ π√(r_studs·px_per_stud/(2·px)). For r = 1.07 studs, 78 px/stud and 1 px that's ~20 for a full circle, so ~5-6 for a quarter bend. That fits the table: 1 px at 12-16 total rings with 10-14 in the bend.

**Lessons:** spend segments where the curvature is (static props); spend them evenly only where the mesh deforms; when the error stops dropping, the other direction (sides) is the limit.

### Iteration 47a: HIDDEN TRIANGLES IN A KITBASHED MODEL (lamp post from 5 interpenetrating closed shells, post sunk 0.2 m)
**Model:** `47_hidden_faces/build.py`. Three independent tests: buried (every sample point is inside another shell, ray parity), underground (every sample below z=0), and never visible (no ray from 85 viewpoints on the upper sphere hits it first).

| | tris |
|---|---|
| total | 140 |
| fully buried inside another shell | 24 (the post's top/bottom caps, the arm's end caps, the hidden post segment inside the collar/base) |
| fully underground | 10 |
| **never visible from any viewpoint** | **34 (24%)** = 24 + 10 exactly, so the three tests agree |
| after deleting the never-visible tris | **106** (−24%); silhouette coverage 0.0567 → 0.0567 (unchanged) |

- **Quick kitbashing wastes about a quarter of the triangles here** on caps and ends buried in other parts or under the ground. The renderer still pays for them: they're drawn and depth-tested every frame, even though they never show.
- **Deleting them is safe for the silhouette** (identical coverage) but leaves OPEN borders where the shells meet. The audit then reports 44 non-manifold edges. That's fine for a static render mesh in Roblox, but bad for anything that needs a closed volume: Roblox CollisionFidelity hull/precise, a solidify, a boolean, or a bake cage. **Delete hidden faces on the RENDER mesh only; collision can use simple separate parts.**
- **Better at modelling time:** stop the post at the base's top (don't sink it), end the arm on the post's surface without a cap, and leave caps off where a part plugs into another. Then nothing needs deleting afterwards.
- The audit's 40 "slivers" are the 3.2 m post's side quads split into 0.04 x 3.2 m triangles (80:1). That's harmless for a straight static prop (see 46a), but it would be wrong if the post bent.

**Lessons:** run a buried / underground / never-seen pass on every kitbashed prop before export (here −24% for free). Model joins without hidden caps. Keep the deleted-faces version for rendering only.

### Iteration 48a: JOINING PARTS CLEANLY (follow-up to 47's kitbashed lamp post)
**Model:** `48_clean_joins/build.py`. Kept: C. Same lamp post three ways. Thin = smallest angle < 10°. Silhouette = ray coverage from 18 upper viewpoints.

| method | tris | non-manifold edges | thin tris | worst angle | silhouette |
|---|---|---|---|---|---|
| A kitbash + delete never-visible tris (47a) | 106 | 44 | — | — | 0.0567 |
| B exact boolean UNION of the 5 shells (+ cut at the ground) | **200** | **1** | **84** | **0.0°** | 0.0562 |
| **C modelled joins** (post stands ON the base, arm open-ended into post and housing, no hidden caps) | 118 | 28 (all hidden: arm's 2 open ends + post's open bottom) | 40 | 0.9° | 0.0562 |

- **The boolean gives one watertight surface (1 stray non-manifold edge) but nearly doubles the tris (200)** and fills the cut lines with splinters: 84 thin triangles, some 0°. Every intersection curve becomes a fan. This is 38a's lesson at assembly scale: use booleans when a closed volume is the POINT (a collision or bake cage, a 3D print), not for the render mesh.
- **Modelled joins cost +12 tris over the delete-after version and need no clean-up pass.** The open borders sit inside other parts, so they're never visible. Its 40 thin tris are the 2.7 m post sides (long, straight, static, fine per 46a/47a), not cut-line splinters.
- **Silhouettes match within 1%** (0.0567 vs 0.0562; the difference is the 0.2 m of post that used to be sunk below ground).
- The audit's 3 n-gons in C are the post top and the collar caps. Poke them (45a) before export.

**Lessons:**
- **Render mesh:** model joins (stand parts on each other, open-end plugs, no buried caps). That's the cheapest and cleanest option, with nothing to delete afterwards.
- **A closed volume:** boolean union, then accept or clean up the splinters.
- **Never ship the boolean result as the visible mesh without retopo** (2x tris, 0° triangles).

### Iteration 49a: TEXTURE SWIM AFTER DECIMATING A UV'd MESH (lumpy rock, 1280 tris, Smart UV; collapse to 50/25/10 %)
**Model:** `49_decimate_uv_swim/build.py`. For 4000 area-weighted points on the low mesh: the low mesh's own UV vs the ORIGINAL mesh's UV at the nearest original surface point, in texels at 512 px.

| decimate | tris | swim median | swim p95 | surface error p95 |
|---|---|---|---|---|
| plain 0.50 | 640 | 0.9 px | **270.6 px** | 0.0045 m |
| plain 0.25 | 320 | 1.9 px | **343.0 px** | 0.0093 m |
| plain 0.10 | 128 | 4.4 px | **422.1 px** | 0.0204 m |
| seam verts pinned, any ratio | **678 (stalls)** | 0.6 px | **3.8-4.0 px** | **0.020 m** |

- **Decimating a mesh that already has UVs wrecks the texture at the seams:** the median looks fine (1-4 px), but over 5% of the surface reads UVs hundreds of texels away. Collapse merges verts across UV seams, so triangles stretch from one island to another and show unrelated texture.
- **Pinning the seam verts (vertex group, factor 10) keeps the UVs (p95 4 px) but kills the reduction:** it stalls at 678 tris whatever the ratio, and the shape gets WORSE (0.020 m, as bad as the 128-tri plain version) because all the collapsing goes into the interiors.
- The root cause is Smart UV on an organic rock: **308 of 642 verts (48%) sit on a seam.** With seams that dense there's nothing left to safely collapse.
- (The ~530 px "worst" in every row is the metric: right at a seam, the nearest original point can be on the neighbouring island.)

**Lessons:**
- **Order: decimate / retopo first, UV the LOW mesh, then bake colour/normals from the high mesh (41a).** Never decimate a UV'd mesh you plan to reuse the texture on.
- If you have to, unwrap with few seams first (42a), then pin them.
- Judge UV damage by p95, not the median: the median hides seam breakage.

### Iteration 50a: THE 4-INFLUENCE LIMIT (Roblox keeps ≤ 4 bones per vertex; tail 2 m, 8-bone chain, 820 tris, clean)
**Model:** `50_four_influences/build.py`. Smooth Gaussian weights (σ = 0.9 bone), like auto/heat weights. Linear-blend skinning computed directly; error is measured against the all-weights result. Pose = each joint bent 14° (98° curl) and 40° (280° coil).

| weights | 14°/joint max / mean err | 40°/joint max / mean err | worst ring radius loss at 40° |
|---|---|---|---|
| all (reference; 20% of verts had > 4 influences) | 0 | 0 | 4.7% |
| **top 4, renormalised (what Roblox keeps)** | **0.0004 / 0.0001 m** | **0.0011 / 0.0003 m** | 4.7% |
| top 2, renormalised | 0.0069 / 0.0039 | 0.0209 / 0.0100 | 3.0% |
| narrower falloff (σ 0.45) then top 4 | 0.0124 / 0.0080 | 0.0375 / 0.0206 | 3.0% |

- **The 4-influence cap costs almost nothing on a chain:** influences 5+ carry tiny weights (Gaussian tails), so dropping them moves verts ≤ 1 mm even when coiled. **Prune to 4 and renormalise in Blender** (Weights → Limit Total 4, then Normalize All), so what you preview is what Roblox shows.
- **Top 2 and a narrower falloff are DIFFERENT SHAPES, not just errors:** they bend more locally (segmented, joint-like, and they keep more volume, 3.0% vs 4.7% loss). Pick the falloff for the look (whip = wide, armour plates = narrow). Pruning is not the way to sharpen.
- Volume loss is a property of linear blending and the falloff width, not of the cap: at 40°/joint the all-weights and top-4 versions both lose 4.7% of ring radius.
- An un-pruned export leaves the choice of 4 to the importer, and it might not renormalise the same way. Do it yourself.

**Lessons:** limit to 4 + normalise before export (free on chains); choose the falloff width for the motion style; check skinning at the most extreme pose (40°/joint showed 3x the error of 14°).

### Iteration 51a: QUAD OVERSHADING (GPUs shade 2x2 pixel quads; small or thin tris pay for pixels they don't cover)
**Model:** `51_quad_overshade/build.py`. A disc cap is triangulated several ways and rasterised in pure Python at 4 on-screen sizes. overshade = 4 × (2x2 quads each tri touches, summed) / pixels covered; 1.00 = no waste. Audit object: a 24-sided coin with strip-triangulated caps, 92 tris, clean.

| cap | tris | worst angle | 400 px | 100 px | 30 px | 10 px |
|---|---|---|---|---|---|---|
| fan 24 | 22 | 7.5° | 1.06 | 1.25 | 1.86 | 2.80 |
| poke 24 (centre pole) | 24 | 15.0° | 1.05 | 1.20 | 1.72 | 2.85 |
| strip 24 | 22 | 7.5° | 1.05 | 1.28 | 1.77 | 2.30 |
| beauty 24 | 22 | 7.5° | 1.06 | 1.23 | 1.72 | 2.75 |
| strip 96 (too dense) | 94 | 1.9° | 1.18 | **1.65** | 2.13 | 2.55 |
| fan 8 | 6 | 22.5° | 1.02 | **1.09** | 1.43 | 2.22 |

- **At a fixed density, the triangulation pattern hardly matters:** fan, poke, strip and beauty are within ±0.05 at every size. Picking a cap pattern for shading cost is wasted effort; pick it for topology (45a: poles, shading breaks).
- **Density versus screen size is what matters.** At 100 px: 6 tris = 1.09, 22 = 1.25, 94 = 1.65, so 65% of the shading work is wasted on the dense disc. The rough rule is that a tri needs a few hundred covered pixels to waste under ~10%: 1300 px/tri ≈ 1.05-1.09, 330 px ≈ 1.25, 80 px ≈ 1.65.
- **Below ~30 px on screen, every mesh wastes 1.4-2.9x however it is built**, because the edge quads dominate. That's the shading-side case for LOD (40a was the screen-error side): swap to the low LOD before tris fall under ~100 px each.
- Thin slivers cost the most where they are long. The 96-side disc's 1.9° tris push it to 1.18 even at 400 px, where the 24-side versions are at 1.05.

**Lessons:** spend tris where the silhouette needs them, not in flat interiors (a flat cap with 4x the tris costs +30-40% shading at mid distance for no visible gain); check tri pixel size at the distance the asset is usually seen; LOD is a shading saving as well as a vertex saving.

### Iteration 52a: VERTEX SPLITS (the GPU stores one vertex per unique position + normal + UV)
**Model:** `52_vertex_splits/build.py`. A bulged barrel, 16 sides × 6 rings, caps poked: 224 tris and 114 Blender verts, audit clean. gpu verts = unique (vertex, corner normal, UV) over all face corners, i.e. what the exported mesh really carries.

| variant | Blender verts | GPU verts | ×  | verts/tri |
|---|---|---|---|---|
| one island, smooth (reference) | 114 | 114 | 1.00 | 0.51 |
| cylinder unwrap (1 vertical seam + 2 cap islands), smooth | 114 | 153 | 1.34 | 0.68 |
| + hard rim edges **on** those seams | 114 | **153** | 1.34 | 0.68 |
| + one hard band ring **off** the seams | 114 | 170 | 1.49 | 0.76 |
| flat shaded | 114 | **418** | **3.67** | 1.87 |
| Smart UV Project (66°) + hard rims | 114 | 178 | 1.56 | 0.79 |

- **A hard edge placed on a UV seam is free:** the vertex is already split for the UV, so the normal split costs nothing (153 → 153). A hard edge off a seam costs a full ring (+17 = 16 + the seam vert).
- **Flat shading is the most expensive option** (3.7×: every face corner becomes its own vertex). For low-poly faceted looks, accept it knowingly or bake the facets into a normal map on a smooth mesh.
- **Smart UV Project cut 16% more verts than a planned unwrap** (178 vs 153) for the same mesh, because it makes more islands than needed. Unwrap by hand on anything repeated many times.
- Blender's vertex count understates the real cost by 34-267%. Budget against GPU verts (or the re-imported count, see 24a), not Blender's stats panel.

**Lessons:** put hard edges and UV seams on the same edges (cut seams where you want hard edges, and harden edges where you cut seams); avoid flat shading on anything dense; prefer planned unwraps for props that are instanced a lot.

### Iteration 53a: UV PADDING vs MIPMAPS (what's in the gap matters more than how wide it is)
**Model:** `53_uv_padding_mips/build.py`. A 512 px atlas of 8×8 islands (red/green checkerboard on black) is built with different gaps, then box-filtered into a mip chain. Each island is sampled bilinearly at its own edges (0.5 texel inside) at every level. Value = worst colour error (0-1) against the island's true colour. Audit object: a 12-tri crate with 6 islands at an 8 px gap, clean.

| gap (px of 512) | mip0 512 | mip1 256 | mip2 128 | mip3 64 | mip4 32 | mip5 16 |
|---|---|---|---|---|---|---|
| 0 (islands touch) | 0.00 | 0.30 | 0.38 | 0.39 | 0.40 | 0.40 |
| 2, black gap | 0.00 | 0.39 | 0.62 | 0.51 | 0.46 | 0.43 |
| 4, black gap | 0.00 | 0.39 | 0.55 | 0.65 | 0.52 | 0.46 |
| 8, black gap | 0.00 | 0.39 | 0.55 | 0.62 | 0.66 | 0.53 |
| 16, black gap | 0.00 | 0.39 | 0.55 | 0.62 | 0.65 | 0.67 |
| 2 + dilated | 0.00 | 0.18 | 0.32 | 0.38 | 0.39 | 0.40 |
| **8 + dilated** | 0.00 | **0.00** | **0.00** | 0.27 | 0.36 | 0.39 |

- **An empty (background-coloured) gap does nothing for mip bleed, and is even worse than touching islands.** The first mip already filters across the island edge, so whatever lies just outside gets blended in, however wide the gap. A wider black gap only means more black at lower mips (16 px gap: 0.67 error at mip5).
- **Dilation is what fixes it:** fill the gap with each island's own edge colour (Blender bake Margin, Substance dilation, "edge padding"). 8 px of gap, dilated (4 px each side), stays clean to mip2 (128 px). The rule: an island stays clean at mip k if its bleed band is ≥ 2^k px wide on each side.
- Past that, every atlas bleeds (0.3-0.4 by mip3-5, where one texel covers 8-16 px and spans neighbours). Down there the islands themselves are only a few texels, so pick neighbour colours that are similar, or lean on LOD.
- For Roblox (textures ≤ 1024, mips are automatic): bake with Margin ≥ 4 px at 512 (8 at 1024), **extend type = Extend/Adjacent faces, never leave the background clear or black**. Pack islands with a gap at least 2× that margin.

**Lessons:** UV island margin only works if the baker dilates into it; check the bake's margin setting, not just the packing margin; with 4 px bleed per side a 512 texture stays clean down to 128 px on screen.

### Iteration 54a: HOW MANY SIDES DOES A CYLINDER NEED? (outline vs shading)
**Model:** `54_cylinder_sides/build.py`. Analytic comparison of an N-gon with a true circle, plus two pipes (16 sides: 60 tris; 8 sides: 28 tris) with smooth sides and strip caps, audit clean.

| sides | outline error (× radius) | px error at screen radius 10 / 25 / 50 / 100 / 250 px | smooth-shading normal error | Lambert change |
|---|---|---|---|---|
| 6 | 0.134 | 1.3 / 3.4 / 6.7 / 13 / 33 | 1.12° | 0.017 |
| 8 | 0.076 | 0.8 / 1.9 / 3.8 / 7.6 / 19 | 0.46° | 0.007 |
| 12 | 0.034 | 0.3 / 0.9 / 1.7 / 3.4 / 8.5 | 0.13° | 0.002 |
| 16 | 0.019 | 0.2 / 0.5 / 1.0 / 1.9 / 4.8 | 0.06° | 0.001 |
| 24 | 0.009 | 0.1 / 0.2 / 0.4 / 0.9 / 2.1 | 0.02° | 0 |
| 32 | 0.005 | 0.05 / 0.1 / 0.2 / 0.5 / 1.2 | 0.01° | 0 |

Fewest sides for a sub-pixel (< 0.5 px) outline: radius 10 px → 10 (12), 25 px → 16, 50 px → 23 (24), 100 px → 32, 250 px → 50 (52).

- **Smooth shading hides the facets almost completely, even at 8 sides** (0.46° normal error, < 1% brightness change). A low-side cylinder looks wrong only at its **outline**, where the flat edges show as corners. So spend sides on cylinders seen side-on against the sky or background, and fewer on ones seen end-on or buried in other geometry.
- **Sides grow with the square root of screen size:** N ≈ π·√(r_px) for 0.5 px error (from 1 − cos x ≈ x²/2). Doubling the on-screen size needs only √2 more sides. Combined with 40a (px/stud ≈ 780/distance at 70° FOV): a 0.5-stud-radius pipe at 10 studs is ~39 px radius → 20 sides; at 40 studs ~10 px → 10-12.
- Round to a multiple of 4 so the four axis-aligned edges keep a vertex (clean joins, mirror, 90° bends: 37a).
- For hand-held items (r ≈ 25-50 px in first-person close-ups) 16-24 sides; for background props 8-12; LOD down by sides, since the shading barely changes.

**Lessons:** judge cylinder side count by silhouette pixels, not shading; N ≈ π√(screen radius px); a 16-side pipe is right for ~25 px radius and overkill below ~10 px.

### Iteration 55a: ALPHA CARD TRIMMING (transparent pixels inside a card still cost overdraw)
**Model:** `55_card_trimming/build.py`. Two procedural 256² leaf masks (upright, and rotated 40° in the texture) cover 21% of their texture. A k-gon that contains every opaque pixel is fitted as the intersection of k support lines (best of 12 rotations). waste = transparent share of the card's area. Audit object: the 8-gon card for the diagonal leaf, 6 tris.

| card | tris | waste (upright) | waste (diagonal) |
|---|---|---|---|
| full-texture quad (what most cards are) | 2 | **79%** | **79%** |
| fitted quad (rotated to fit) | 2 | 35% | 36% |
| 6-gon | 4 | 23% | 23% |
| **8-gon** | **6** | **13%** | **13%** |
| 12-gon | 10 | 10% | 10% |
| 16-gon | 14 | 7% | 7% |

- **A plain quad shades 4.8 pixels per visible leaf pixel** (79% waste). Just fitting the quad to the shape, with the same 2 tris, cuts that to 1.5. A **6-8-gon gets most of the rest** (13% waste for 4 extra tris). Past 8 sides the returns are tiny (10% → 7% for 4-8 more tris). This is the "particle trimming" trade: a few extra vertices are far cheaper than overdraw on stacked transparent cards.
- Diagonal in the texture costs nothing **once the card can rotate**; it only hurts if the card stays axis-aligned (the full quad).
- **The fit makes slivers:** the audit flagged 2 tris under 4° even with BEAUTY triangulation. Neighbouring support lines meet almost collinear near the long leaf's tip, which gives very short edges. After fitting, merge vertices closer than ~1 texel along the outline (re-check containment) or pick fewer directions near the tips. The open edges (8 non-manifold) are expected on a card.
- Biggest win for Roblox: VFX flipbook planes and foliage. Trim each card to its frames' union shape (a flipbook needs the union of every frame's alpha, so a much looser fit).

**Lessons:** never ship full-texture quads for leaves or particles that stack; 6-8 sides fitted to the alpha is the sweet spot; clean up short edges after automatic fitting.

### Iteration 56a: A BETTER CARD FIT, from the hull with greedy edge removal (follow-up to 55a)
**Model:** `56_card_fit_greedy/build.py`. Same two leaf masks as 55. Start from the exact convex hull of the opaque pixel corners (42-46 verts, 3% waste), then repeatedly remove the edge whose removal adds the least area. Its two neighbouring edges are extended until they meet, so the polygon always still contains every opaque pixel. Triangulated with BEAUTY. Audit object: the diagonal-leaf 6-gon, 4 tris, no slivers (the 6 open edges are expected on a card).

| verts | 55a evenly-spaced lines: waste (up / diag) | **56a greedy from hull: waste (up / diag)** | worst tri angle (up / diag) | slivers < 4° |
|---|---|---|---|---|
| 4 (2 tris) | 35% / 36% | **17% / 15%** | 53° / 40° | 0 |
| 6 (4 tris) | 23% / 23% | **7% / 9%** | 42° / 35° | 0 |
| 8 (6 tris) | 13% / 13% | **5% / 6%** | 35° / 28° | 0 |

- **Greedy removal from the hull halves the waste at every vertex count.** A 4-vert card fitted this way (15-17%) beats 55a's 8-gon (13%) at a third of the tris. The evenly-spaced lines wasted their budget on directions the shape doesn't need (both flat sides of a long leaf want only 2 lines each).
- **No slivers:** removing the cheapest edge first takes out exactly the short tip edges that made 55a's slivers. Worst angle stays 28-53°.
- The method is the cheap version of "minimum-area enclosing k-gon": hull first, then merge edges by least added area. It works for any alpha sprite. For a flipbook, run it on the union of all frames' alpha.
- With this fit, a **6-vert card (4 tris) at 7-9% waste is the sweet spot**: a full quad shades ~4.8 pixels per visible pixel, this one ~1.1.

**Lessons:** fit cards from the convex hull down, not from fixed directions up; least-added-area removal also gives well-shaped tris for free; for foliage and VFX sprites, 4-6 verts is enough.

### Iteration 57a: HARD-SURFACE SHADING, measured (bevel, weighted normals, support loops)
**Model:** `57_hard_surface_shading/build.py`. A 1 m box, bevel 0.05. For barycentric samples across every big-face triangle, the GPU-interpolated corner normal is compared with the true flat normal. "Off" = share of big-face area tilted more than 2° (a visible gradient). Audit object: the 1-segment bevel with weighted normals, 44 tris, clean.

| version | tris | GPU verts | big-face area off > 2° | worst |
|---|---|---|---|---|
| no bevel, smooth | 12 | 8 | 97.8% | 54.7° (the classic "blobby box") |
| no bevel, flat | 12 | 24 | 0% | 0° (but razor edges, no highlight) |
| bevel 1, smooth | 44 | 24 | 97.8% | 28.9° |
| bevel 1, Weighted Normal (default weight 50) | 44 | 24 | 73.3% | 4.2° |
| **bevel 1, Weighted Normal, weight 100** | **44** | **24** | **0%** | **0°** |
| bevel 1, flat | 44 | 96 | 0% | 0° (faceted highlight, 4× verts) |
| bevel 2, Weighted (50) | 108 | 56 | 0% | 1.3° |
| bevel 3, smooth | 188 | 96 | 93.3% | 10.6° |
| support loops (subd style), smooth | 108 | 56 | 16.6% | 54.7° at the corners |

- **The game-ready hard-surface recipe is bevel 1 segment + Weighted Normal at weight 100 (Face Area, Keep Sharp).** Big faces are perfectly flat, the edge gets a rounded highlight, and it costs 44 tris and 24 verts, the same verts as a flat box. Every alternative is worse or dearer.
- **The default weight (50) isn't enough:** the corner verts still lean ~4° toward the chamfer, and that tilt spreads over 73% of each face. Push Weight to 100.
- **More bevel segments without custom normals doesn't fix shading:** a 3-segment smooth bevel still leaves 93% of the faces tilted (it only shrinks the worst angle). The gradient comes from shared smooth normals, not from too few segments.
- **Support loops are a subdivision-modelling habit and don't belong in game meshes:** they cost 108 tris, still leave 17% of the faces tilted, and give a 54.7° pinch at the corners. Skip them in game-res meshes; use the bevel + weighted normals.
- Flat-shaded bevels shade correctly but cost 4× the verts (52a) and look faceted.
- Export: custom normals survive GLB (24a). Roblox keeps imported normals.

**Lessons:** for boxes and hard props: bevel 1, then Weighted Normal at Weight 100, Face Area, Keep Sharp; don't add segments or support loops to fix shading; check the weight value, not just whether the modifier is on.

### Iteration 58a: FOREARM TWIST and the candy-wrapper (linear blend skinning)
**Model:** `58_twist_bones/build.py`. A forearm tube, 24 sides × 20 rings, 0.26 m long, 4 cm radius, twisted at the wrist. LBS computed directly (Roblox skins with linear blend, no dual quaternions). Values: worst ring radius as a fraction of rest, and the largest twist jump between neighbouring rings. Audit object: the tube, 1004 tris, clean (the first budget of 960 forgot the 44 cap tris: always add the caps).

| rig | 90°: radius / step | 160°: radius / step |
|---|---|---|
| hand bone over the last 15% only | 0.75 / **37°** | 0.37 / **124°** (twist snaps at the wrist) |
| one linear ramp elbow → wrist | 0.71 / 6° | **0.17** / 30° (collapses to a string) |
| + 1 twist bone (mid-forearm) | 0.92 / 5° | 0.77 / 10° |
| + 2 twist bones | 0.97 / 5° | 0.89 / 9° |
| + 3 twist bones | 0.98 / 5° | 0.94 / 8° |
| dual quaternion (reference, not available in Roblox) | 1.00 / 5° | 1.00 / 8° |

- **The pinch follows cos(θ / 2(n+1))**, where n = twist bones between elbow and hand. Each bone splits the twist into smaller slices, and LBS loses less on a small slice (90/2 → cos 45° = 0.71; with 1 twist bone cos 22.5° = 0.92; etc.).
- **Weighting the hand near the wrist makes it worse:** the twist all happens in a 15% band (124° in one ring step) and still pinches to 0.37. Spreading weights over the whole forearm smooths the twist but collapses volume at the middle.
- For a full forearm range (~160° pronation), **2 twist bones keep ≥ 89% volume**. One bone is fine up to ~90°. Standard R15 has no twist bones (LowerArm → Hand), so an R15 hand roll past ~60° visibly pinches. Either limit hand roll in animations or add twist bones to a custom skinned rig. Twist bones still count against the 4-influence cap (50a): with tent weights each vertex uses only 2, so it's fine.
- Same rule for the upper arm (shoulder twist) and thigh.

**Lessons:** never let a joint twist > ~60° on 2-bone LBS without a twist bone; distribute twist with evenly spaced twist bones; tent weights between neighbours keep influences at 2.

### Iteration 59a: THIN GEOMETRY ALIASING (wires, antennae, ropes at distance)
**Model:** `59_thin_geometry/build.py`. A 200 px bar sloped 2°, rasterised at 20 sub-pixel offsets with 1 sample per pixel (no AA) and with 4× rotated-grid MSAA. Audit object: an antenna (base + 6-sided mast), 56 tris, clean after a fix: the first build set the mast's bottom cap exactly on the base's top cap, so the two poked centres doubled. Lifting the mast removed the doubled vertex, but the hidden cap stays (47a, 48a: join, don't stack).

| bar width | 1 spp: columns with nothing drawn | 4× MSAA: columns with nothing drawn |
|---|---|---|
| 0.25 px | **75%** (a dotted line) | 4% (faint but continuous) |
| 0.5 px | **50%** | 0% |
| 0.75 px | 25% | 0% |
| ≥ 1 px | 0% | 0% |

- **Without anti-aliasing, gaps = 1 − width:** anything under 1 px breaks into dashes, and as the object moves the dashes crawl along it (the shimmer seen on distant wires). Total coverage stays correct on average (1.00): the problem is where the pixels land, not how many.
- **4× MSAA keeps a sub-pixel line continuous down to ~0.5 px** (just fainter). But Roblox's MSAA depends on the player's graphics settings, and low-end and mobile players often have none. **Design for 1 spp:** keep thin parts ≥ 1 px wide at the distance they're normally seen, otherwise they'll dash.
- Distance where a part hits 1 px (≈ 780/distance px per stud, 40a): a 0.05-stud wire at 39 studs, a 0.1-stud antenna at 78, a 0.2-stud rope at 156. Below that, fade the part out, swap it for a slightly thicker LOD (thicker is fine once it's sub-pixel), or drop it.
- The total-coverage flicker metric (0.1-1.5%) was the wrong measure: a sloped line averages it out. The visible artefact is the gaps.

**Lessons:** count thin parts' pixel width at typical view distance; < 1 px without AA = dotted line; thicken or remove thin details in LODs rather than keeping true thickness.

### Iteration 60a: WHICH SPHERE? (UV sphere vs icosphere vs quad sphere)
**Model:** `60_sphere_types/build.py`. Each type at three densities against the unit sphere. Flat-spot error = 1 − (closest face-plane distance to the centre), in units of the radius. Efficiency = error × tris (lower = more roundness per tri). Audit object: the 5×5-per-face quad sphere, 300 tris, clean.

| sphere | tris | flat-spot error | error × tris | area max/min | worst angle | max valence (after triangulation) |
|---|---|---|---|---|---|---|
| UV 12×6 | 120 | 0.065 | 7.8 | 2.06 | 24° | **12** |
| UV 16×8 | 224 | 0.037 | 8.4 | 2.66 | 20° | **16** |
| UV 32×16 | 960 | 0.010 | 9.2 | **5.15** | **11°** | **32** |
| ico 1 / 2 / 3 | 20 / 80 / 320 | 0.205 / 0.066 / 0.018 | **4.1 / 5.3 / 5.7** | 1.00-1.51 | 54-60° | 5-6 |
| quad 3 / 5 / 10 | 108 / 300 / 1200 | 0.059 / 0.023 / 0.006 | 6.4 / 6.8 / 7.1 | **1.17-1.20** | 32-35° | 7-8 |

- **The icosphere is the roundest per triangle** (~40% better than a UV sphere), with near-equilateral tris. Its weak points: only 4 densities (20/80/320/1280), all-triangle topology, and awkward UVs (seams through triangles, no straight rows).
- **The UV sphere gets worse as it gets denser:** poles collect 32-edge fans, 11° slivers and tris up to 5× bigger at the equator than the poles. Its tris sit at the poles, where the silhouette rarely needs them. Use it only when the UV layout matters most (planet maps, latitude bands), at low counts.
- **Quad sphere (spherified cube) is the game-ready default:** within ~20% of the icosphere's efficiency, the most uniform tris (area ratio ≤ 1.2), clean quads (only 8 valence-3 corners), any density, and an easy UV (6 square islands, or a cubemap). It also deforms and bevels cleanly.
- Same error budget: about 0.02 r (a 2.5-stud ball looks round up close) = ico 3 at 320 tris ≈ quad 5 at 300 ≈ UV ~32×12 at about 600.

**Lessons:** prefer the quad sphere (Blender: subdivided cube + Cast/To Sphere, or this mapping) for balls and heads of props; icosphere for rocks and debris that will be noised and need no clean UV; avoid dense UV spheres.

### Iteration 61a: Triangle order and the vertex cache (61_vertex_cache)
Same grid, four index orders, simulated FIFO post-transform cache. ACMR = verts shaded per triangle (lower is better; ~0.5-0.7 is near ideal for a grid, 3.0 = no reuse). ATVR = times each vertex is shaded (1.0 = once).

| grid | cache | random | Blender (after triangulate) | scanline rows | Forsyth greedy |
|---|---|---|---|---|---|
| 10×10, 200 tris | 16 | 2.67 / 4.42 | 2.10 / 3.47 | 1.10 / 1.82 | **0.69 / 1.15** |
| 10×10 | 32 | 2.32 / 3.83 | 1.20 / 1.98 | **0.60 / 1.00** | 0.67 / 1.11 |
| 30×30, 1800 tris | 16 | 2.96 / 5.54 | 2.03 / 3.81 | 1.03 / 1.94 | **0.69 / 1.30** |
| 30×30 | 32 | 2.91 / 5.45 | 2.03 / 3.81 | 1.03 / 1.94 | **0.68 / 1.27** |

- **Order alone changes vertex work by 4×** on an identical mesh (random 2.9 vs optimised 0.7). A shuffled order (joins, booleans, separate/merge) shades each vertex 5×.
- **Blender's own triangulated order is poor (ACMR ~2.0, each vert shaded ~3.8×)**: its face order after bmesh ops is not cache-friendly.
- **Scanline rows only win when a whole row fits in the cache** (10-wide grid in 32 entries: perfect 1.00). Once rows are wider than the cache (30-wide) it stalls at ACMR 1.0, every vertex shaded twice.
- **The Forsyth greedy order is robust**: ~0.68 at any grid size and either cache size, because it grows a compact patch instead of long rows.
- Audit: 120 "nonmanifold" edges are just the open border of a flat plane (expected here, not a defect).

**Lessons:** triangle order is free performance. Roblox re-processes meshes on import (LODs, its own buffers), so whether it keeps my order is UNVERIFIED; either way, for any engine that keeps your order, run a vertex-cache optimiser (meshoptimizer / Forsyth) as the last export step, and never ship after a random shuffle. Vertex count (52a splits) still matters more for Roblox than order.

### Iteration 62a: Cables from a curve: where the rings go, and how they twist (62_curve_sampling)
5.4 m cable (radius 0.03) with long straights, a tight bend and an S-turn. Worst centreline error (× cable radius) at about the same ring count:

| rings | uniform t (Blender curve resolution) | uniform length | adaptive (insert where error is worst) |
|---|---|---|---|
| ~12 | 2.08 r (10 rings) | 3.38 r | **1.05 r** |
| ~24 | 0.29 r (28 rings) | 1.01 r | **0.29 r (24 rings)** |
| ~48 | 0.12 r (46 rings) | 0.38 r | **0.07 r** |

Ring frames on the adaptive 24 rings: **Frenet worst twist 172° between two rings** (the frame flips at the S-turn's inflection: a pinched, corkscrewed tube) vs **rotation-minimising 0.9°**.

- **Evenly spaced rings are the worst choice:** they waste rings on straights and cut the corner on the bend (3× the adaptive error).
- **Blender's per-span resolution (uniform t) is only good because I placed more control points at the bends**: it spends rings per control point, so it is as good as your point placement. Adaptive does the same job with ~15% fewer rings, and about half the error at 48.
- Rule of thumb: keep the corner cut under ~0.3 r (here ~24 rings for 5.4 m with one tight bend); straights need only their two end rings.
- **Always use rotation-minimising frames for tubes.** Blender's curve bevel uses its own "Minimum" twist mode (default) for this reason; never Frenet/"Tangent" on an S-shape. Check by looking for a sudden corkscrew at inflections.
- Audit: Cable 384 tris (8 sides × 23 spans + poked caps), clean.

**Lessons:** for cables/hoses/ropes, place points (or rings) by curvature, not by distance: put control points at the bends and drop the curve resolution low, or convert and dissolve straight-run rings. Twist mode Minimum.

### Iteration 63a: The mirror seam (63_mirror_seam)
Half a 0.5 m ball (quad sphere, 432 tris mirrored), centre-line verts drifted randomly by up to ±2 mm (about what one sculpt/grab stroke does), then a Mirror modifier:

| case | open edges | widest crack | verts on the wrong side | normal tilt at the seam |
|---|---|---|---|---|
| exact centre, merge 1 mm | 0 | 0 | 0 | 0° |
| drift, no merge | 48 | 4.0 mm | 24 | 9.1° |
| drift, merge 1 mm (default) | **44** | 4.0 mm | 18 | 9.0° |
| drift, merge 5 mm | 0 | 0 | 0 | 0° |
| drift, clip ON + merge 1 mm | 36 | 4.0 mm | 10 | 9.1° |
| **drift, snap centre to x = 0, then merge** | **0** | 0 | 0 | 0° |

- **The default 1 mm merge silently fails once the centre has drifted 2 mm**: the two copies are up to 2× the drift apart, so the gap is 4 mm. 44 open edges = a crack down the middle, an open shell (audit: nonmanifold) and a 9° shading line down the face.
- **Clipping only stops NEW crossings**; verts that already drifted to +x stay off the plane (36 open edges remain).
- A bigger merge (5 mm) works here but is risky: it also welds any real geometry closer than 5 mm to the centre (eyelids, nostrils, a thin nose bridge).
- **The fix is to snap the centre loop to x = 0** (select the centre loop, scale X 0 about the 3D cursor at origin, or set X = 0 in the N panel), then mirror with the default merge. 0 open edges, 0° seam.
- My first run had a 5×5-per-face sphere: an ODD segment count has no vertex column on x = 0, so the half was cut through faces and nothing could merge. Use an even segment count for anything you mirror.
- Audit: HeadMirrored 432 tris, clean.

**Lessons:** before applying a mirror (and before export), snap the centre loop to x = 0, keep the default merge, and give mirrored base meshes an even segment count across the axis.

### Iteration 64a: TRIM SHEET vs UNIQUE ATLAS for buildings (64_trim_sheet)
One 1024² texture either way. Unique atlas = every wall face gets its own UV space (75% packing). Trim sheet = horizontal strips (plaster 512 px for 3 m, brick base 256 px for 0.6 m, cap 128 px for 0.25 m, frame 128 px) that tile along U.

| building (4×4 m rooms in a row, 3 m walls) | wall area | unique atlas | trim sheet (plaster) |
|---|---|---|---|
| 1 room | 48 m² | 128 px/m | 171 px/m |
| 4 rooms | 120 m² | 81 px/m | 171 px/m |
| 16 rooms | 408 m² | **44 px/m** (blurry) | **171 px/m** (unchanged) |

Audit wall (4 × 3 × 0.2 m, front mapped onto strips): **28 tris vs 12 for a plain box**: every strip boundary needs an edge loop. Clean audit.

- **A unique atlas gets blurrier with every room** (density ∝ 1/√area); a trim sheet's density is fixed by the strip height, for any building size. Past about one room a trim sheet wins.
- **The cost is triangles**: one loop per strip boundary (here +16 tris per wall, cheap) and a visible repeat (the plaster tiles every 6 m; break it with decals or a second plaster strip).
- **My sheet had mismatched densities**: base 427 px/m, plaster 171, cap 512. A 3× jump between neighbouring bands shows as a sharp-vs-soft line on the wall. Size each strip as **height in metres × one target density** (at 171 px/m: base 0.6 m = 102 px, cap 0.25 m = 43 px), so all bands match and spare rows go to more strips (frames, a second plaster, a crack strip).
- The UV checker's density range (0.26-2.36) also caught it, plus the unmapped back/end faces; on a real kit map the back too.
- Map bands by cropping V inside the strip (band ≤ strip height), never stretch V to fill: stretching changes density per band.

**Lessons:** for buildings and kits, use a trim sheet with every strip sized for the same px/m; add one edge loop per band; plan a repeat-breaker. Unique atlases are for props (23a), not for anything that grows.

### Iteration 65a: COLLISION FIDELITY (65_collision_fidelity)
A Roblox MeshPart collides with a simplified shape: Box (bounding box), Hull (one convex hull), or Default/PreciseConvexDecomposition (several convex pieces). Measured as collision volume ÷ real volume, plus a walk-through test of a doorway with a 2 × 5 stud player (0.56 × 1.4 m).

| shape | Box | Hull | convex pieces (exact here, built from boxes) | doorway |
|---|---|---|---|---|
| Arch 2 × 2.6 m, 1 × 2 m opening | 1.63× | 1.63× | 1.00× (3 pieces) | Box **blocked**, Hull **blocked**, pieces open |
| L bracket (shelf) | 3.86× | 2.43× | 1.00× (2 pieces) | — |
| Wedge ramp (convex) | 2.00× | **1.00×** | — | — |

- **A single hull fills every hole and inside corner**: the doorway becomes a wall, and a shelf bracket collides like a solid triangle (2.4× its volume). Box is worse still.
- **Hull is exact for convex shapes** (ramp, crate, rock): use Hull there; it is cheaper than a decomposition.
- **Anything with a hole or a concave corner a player can reach** (doors, arches, stairs, U-shapes, rails) needs a decomposition, or better, **separate invisible collision Parts** (CanCollide on, Transparency 1, render mesh CanCollide off): exact, cheap and under my control. Roblox's automatic decomposition is an approximation, so I can't promise its pieces match the 1.00× shown here.
- Model with collision in mind: build hole-y props from convex chunks that can double as collision boxes.
- Audit: Arch 44 tris (budget 48), clean.

**Lessons:** pick CollisionFidelity per shape: Box only for boxes, Hull for convex props, decomposition or hand-placed collision Parts for anything concave. Always walk the player through doors and under arches in a playtest.

### Iteration 66a: SMALL DETAILS: boolean, floater or texture? (66_floaters)
1 × 0.6 × 0.05 m armour panel with 8 rivets (2 cm wide, 6 sides, 6 mm tall).

| method | tris | topology |
|---|---|---|
| boolean union (Exact) | 220 | 3 ngons, **46 slivers < 4°, worst 0.97°**: the panel's top face is fanned out to every rivet |
| **floaters** (separate closed rivets resting on a plain box) | **188** (12 panel + 176 rivets, 32 of them hidden bottoms) | clean audit, the panel stays 12 tris |
| texture / normal map only | 12 | — |

Rivet screen size (40a rule): 0.071 studs wide → **4 px at 14 studs, 2 px at 28, 1 px at 56**.

- **Booleans wreck the surface they touch**: every cut fans long thin triangles across the panel face (46 slivers). Those shade badly and break the "clean quads" rule (topology-very-important). Never ship a raw boolean.
- **Floaters keep the base mesh untouched** and cost less, and the detail can be deleted for a LOD in one step. Their hidden bottoms are waste (32 of 176 tris): triangulate hidden caps with as few tris as possible (a 4-tri fan, not a 6-tri poke) or leave them open if the engine allows it (my audit wants closed shells).
- **A 2 cm rivet is below 2 px past ~28 studs**: as geometry it is only worth it on things seen up close (held weapons, first-person). On world props, paint/normal-map it and spend the 176 tris on the silhouette.
- In Roblox a floater shows a hard shading line where it meets the surface (no normal blending): fine for rivets/bolts/plates, bad for smooth organic blends.

**Lessons:** detail smaller than ~2 px at play distance goes in the texture; up-close detail goes on as floaters; booleans only as a modelling step followed by a clean-up retopo of the cut area (48a).

### Iteration 67a: NEGATIVE SCALE and inside-out meshes (67_negative_scale)
Mirroring an asymmetric part (a right "glove" → left) five ways, then a GLB export + re-import (what Studio receives). Positive signed volume of the stored mesh = faces wound outward; negative = inside-out (Roblox culls back faces, so you would see the inside).

| method | Blender object det | mesh-data volume | in the GLB |
|---|---|---|---|
| object scale X −1, not applied | −1 | + | node keeps scale −1 (det −1), mesh + |
| object scale X −1, **Apply Scale** | +1 | + | clean (det +1, mesh +) |
| vertices scaled −1 (edit mode / bmesh) | +1 | **− (inside-out)** | **inside-out mesh shipped** |
| vertices scaled −1 + flip normals | +1 | + | clean |
| Mirror modifier | +1 | + | clean |

- **Scaling vertices by −1 in Edit Mode turns the mesh inside out** and nothing warns you: the stored winding is reversed and the GLB carries it. Fix: Mesh → Normals → Flip (Shift+N), or Recalculate Outside.
- **Object scale −1 without Apply exports as a negative-scale node** (Blender's "Apply Modifiers" export option does NOT bake object scale). glTF says a viewer must flip the winding for det < 0, but whether Roblox's importer does is UNVERIFIED. Never rely on it.
- **Apply Scale (Ctrl+A) on a negative scale is safe**: Blender flips the winding for you (mesh volume stays +).
- Quick check before any export: signed volume > 0 per closed part (or Face Orientation overlay all blue), and object scale (1,1,1).
- My first "faces pointing inward" metric was noisy on touching shells; signed volume is the reliable test.
- Audit: GloveL_fixed 24 tris, clean.

**Lessons:** mirror with the Mirror modifier or Apply Scale; if you scale −1 in edit mode, flip normals right after; every export has scale (1,1,1) and positive volume.

### Iteration 68a: RIGID-PART JOINTS: hiding the elbow on R15-style limbs (68_rigid_joints)
Separate rigid meshes don't deform, so the ends must cover the joint. 2D side view of an elbow (radius r, pivot at the end centre) bent 30-150°. Gap = uncovered part of the joint disc (radius r round the pivot; the whole disc = 314% r²), i.e. the notch on the outside of the bend:

| end shape | gap at 30° / 60° / 90° / 150° | overlap area at 30 / 90 / 150 (parts inside each other) |
|---|---|---|
| flat cut at the pivot | 25 / 51 / 76 / **130** | 28 / 102 / 281 |
| flat, 0.3 r past the pivot | 0 / 8 / 27 / 73 | 123 / 173 / 343 |
| **rounded (half-sphere) end on the child part** | **0 / 0 / 0 / 0** | 160 / 183 / 308 |
| ball (both ends rounded) | 0 / 0 / 0 / 0 | 315 / 337 / 463 |

- **A flat cut opens a wedge that grows with the bend** (θ/2 · r²): at a 150° crouch, 40% of the joint disc is a visible hole.
- **Overlapping straight ends only delay it**: fine up to ~30°, a notch from 60° on.
- **One rounded end, centred exactly on the pivot, closes the gap at every angle.** Only the child needs it; rounding both (ball joint) just doubles the hidden overlap.
- The overlap is invisible on solid same-colour parts but shows if parts differ in colour or are transparent: keep the rounded cap INSIDE the parent's silhouette at rest.
- The cap must be centred on the joint's actual pivot (Motor6D C0/C1); an off-centre cap reopens a gap: measured in 69a.
- Audit: Forearm_rounded 62 tris (8 sides, hemisphere end 3 rings), clean.

**Lessons:** for R15 / mechanical rigid limbs, give each child part a hemispherical cap of the limb radius centred on the pivot; flat cuts only for joints that bend < ~20°.

### Iteration 69a: JOINT CAP OFFSET (follow-up to 68a; 69_joint_cap_offset)
Gap in the joint disc (% of r², flat cut without a cap = 25 / 51 / 76 / 130) when the forearm's rounded cap is NOT exactly on the pivot:

| cap | 30° | 60° | 90° | 150° |
|---|---|---|---|---|
| centred, radius r | 0 | 0 | 0 | 0 |
| 0.1 r too far INTO the forearm | 1.4 | 5.3 | 9.9 | 18.5 |
| 0.2 r into the forearm | 3.5 | 10.6 | 19.7 | 36.1 |
| 0.1 r out past the pivot | 0 | 0 | 0 | 0 |
| 0.1 r sideways, toward the outside of the bend | 4.7 | 8.4 | 9.9 | 9.9 |
| 0.1 r sideways, toward the inside | 0 | 0 | 0 | 5.3 |
| radius 0.9 r | 5.0 | 10.0 | 14.9 | 25.0 |
| radius 1.1 r | 0 | 0 | 0 | 0 |

- **The forgiving directions are "too big" and "past the pivot"**: both still close the gap. The cost is that the cap pokes out of the parent's silhouette by that amount at rest (this disc metric does not see that), so keep the error small (≤ 0.05 r).
- **The unforgiving ones are "too small" and "sunk into the child"**: a 10% error already leaves 15-25% of a flat cut's gap at deep bends.
- An outward sideways error opens a gap even at small bends (4.7 at 30°).
- So model the cap **5% larger than the limb, centred exactly on the pivot**, and check the pivot (Motor6D C0/C1 or the R15 attachment) before modelling, not after.
- Audit: Forearm_capped (cap 1.05 r) 62 tris, clean. 68a's "not measured" note now points here.

**Lessons:** err on the big side: cap radius 1.05 r on the true pivot. Never let the cap sink into the child part.

### Iteration 70a: FLOATER CARDS ON CURVED SURFACES (follow-up to 66a; 70_curved_floaters)
A label/emblem card floating 2 mm above a curved body. A flat card touches only at its middle, so its edges lift off; bent into n flat segments with corners at R + 2 mm, each segment's middle sags toward the body. Goal: every point within 0-4 mm of the surface (never inside, never visibly floating).

| body | radius | card 5 cm | 10 cm | 20 cm |
|---|---|---|---|---|
| forearm | 0.05 m | flat lifts 7.7 mm → **2 segments** | 22 mm → **4** | 63 mm → **8** |
| pipe | 0.15 m | 4.0 mm → 2 | 10 mm → 3 | 32 mm → 5 |
| barrel | 0.50 m | 2.6 mm → 1 | 4.5 mm → 2 | 12 mm → 3 |

- **Flat cards only work on big radii with small cards**: the edge lift ≈ w²/8R, so it grows with the square of the width.
- **Segment angle rule:** sag = R(1 − cos(φ/2)) ≤ ε → φ ≈ 2√(2ε/R). With ε = 2 mm that is about 32° per segment on a 5 cm arm, 18° on a pipe, 10° on a barrel. Segments = card arc ÷ φ, rounded up.
- **It is cheap**: even the worst case (20 cm card wrapped on an arm) is 16 tris. Never let a card cut into the body (the sunk middle z-fights or disappears).
- **Match the body's own facets where possible**: if the barrel is an N-sided cylinder, place card vertices on the same angles as the barrel's edges and float them along the face normals. Then the gap is exactly ε everywhere, with no sag maths. (Built and measured in 71a.)
- Audit: Emblem_curved 6 tris (3 segments on the barrel), UV 0-1 with uniform density. 8 "nonmanifold" edges = the open card border (a card is meant to be open).

**Lessons:** bend floater cards to the body's curvature with segments of φ ≈ 2√(2ε/R), or snap them to the body's facets; flat cards only when w²/8R < ε.

### Iteration 71a: FLOATER CARD SNAPPED TO THE BODY'S FACETS (follow-up to 70a; 71_facet_snapped_card)
A real barrel is a 16-sided prism, and its faces sit up to 9.6 mm (R(1 − cos π/N)) inside the true circle that 70a assumed. A 20 cm card with a 2 mm target gap, measured against the FACETED barrel:

| card | segments | gap over the card |
|---|---|---|
| 70-style (true-circle bend), centred on a face | 3 | 2.05 .. **10.5 mm** |
| 70-style, centred on an edge | 3 | 0.88 .. **11.6 mm** |
| 70-style, 8 segments | 8 | 2.04 .. 11.6 mm (more segments don't help) |
| **snapped to the facets**, centred on a face | 3 | **2.00 .. 2.04 mm** |
| snapped to the facets, centred on an edge | 2 | 2.00 .. 2.04 mm |

- **70a's maths was right for a true circle and wrong for game geometry**: on a low-poly body the facet error (9.6 mm) is 5× the float gap, so the card hovers visibly over face middles. Adding segments can't fix it, because the card follows the wrong surface.
- **Snapping to the body's own facets gives a uniform 2 mm**: one card column over each barrel edge, offset along the face normal (edges mitred: ε / cos(π/N) along the edge bisector so both faces keep ε). It uses fewer segments too (2-3).
- In Blender: put the card on the body's own faces (duplicate the faces under the card, Shift+D, P to separate, then Solidify/Displace or push along normals by ε) instead of bending a new plane.
- Audit: Emblem_snapped 6 tris, UV 0-1, uniform density; 8 "nonmanifold" = the open card border (expected).

**Lessons:** build floaters FROM the body's faces (duplicate + push along normals), never from an idealised curve. Measure the gap against the low-poly mesh actually shipped.

### Iteration 72a: UNWRAPPING A BENT TUBE (72_tube_unwrap)
Same 8 × 24 tube bent 180° (pipe/handle/horn/cable), three unwraps:

| unwrap | islands | area stretch | worst shear | grain lines bend | texel aspect |
|---|---|---|---|---|---|
| Smart UV Project (default) | **8** | 0.160 | **29.5°** | 300° (islands rotated every which way) | 0.56..1.62 |
| one seam along the length + Unwrap | 1 | 0.162 | 5.3° | **17.6°** (a curved banana strip) | 0.93..1.07 |
| **seam + Follow Active Quads (Length Average)** | 1 | **0.082** | **0°** | **0°** (straight strip) | 0.78..1.00 |

- **Smart UV Project is wrong for tubes**: 8 islands means 8 visible texture seams, sheared quads and grain pointing in random directions. Use it only for hard-surface junk where nothing tiles.
- **Seam + Unwrap gives a curved strip**: low distortion, but a stripe or wood grain would follow a 17.6° banana, and a tiling texture can't repeat along it.
- **Seam + Follow Active Quads gives a dead-straight strip**: grain and stripes follow the tube, and the texture can tile along V. The cost: the inside of the bend is shorter than the outside, so texels there are squashed to 0.78 (density 0.89-1.11). That's acceptable; a straight strip can't avoid it.
- **Gotcha:** Follow Active Quads copies the active quad's UV SHAPE to the whole strip. My first run set that quad to an arbitrary rectangle, and the whole tube got a 4× stretched aspect without any shear warning. Unwrap first (so the active quad has true proportions), then follow.
- A long strip fills only 22% of the square: tile it (set the strip to exactly 0-1 in V and repeat) or pack it beside other parts.
- Audit: Tube_quads 384 tris; 16 "nonmanifold" = the open tube ends (expected for this study object).

**Lessons:** tubes = one seam on the hidden side + Follow Active Quads (after a normal unwrap), then straighten/tile; never Smart UV Project.

### Iteration 73a: NORMAL MAP GREEN CHANNEL, OpenGL vs DirectX (73_normal_green)
A rivet-panel height field (8 domed rivets + 2 horizontal grooves, 128²) baked to an OpenGL (+Y) tangent normal map,
then read as if it were a DirectX (−Y) map, which flips the green channel only. Both maps are saved in `out/`.

| light | shading match with the correct map | inverted pixels (brighter where it should be darker) |
|---|---|---|
| from the side (+U) | **+1.00** | **0%** |
| from above (+V) | **−0.49** | **87%** |
| diagonal (+U+V) | +0.13 | 77% |

Angle error over the sloped pixels (19% of the map): mean 44°, worst 130°.
- **A flipped green channel is invisible under side light** and turns bumps into dents under top light. Rivets go
  half wrong: lit on the correct side horizontally, the wrong side vertically. The horizontal grooves turn fully into ridges.
- **So check a normal map with the light coming from ABOVE**, which is also the usual game sun. A side-lit preview
  passes a broken map.
- The fix is one channel: invert G (in Blender, a Separate/Combine RGB with G = 1 − G, or the exporter's
  "OpenGL" preset in Substance). Never re-bake.
- Roblox's SurfaceAppearance.NormalMap expects OpenGL style per Roblox's docs. **Not verified in Studio here.**
  Blender bakes OpenGL by default; Substance Painter's default export is DirectX, so that is where a flip sneaks in.
- Audit: Panel 2 tris. The 4 "nonmanifold" are the open edges of a single quad (expected). The uv_overlap_px 256 on a
  single 0..1 quad is a quirk of the overlap metric at full-square fill, not a real overlap.

**Lessons:** OpenGL (+Y) for Roblox; preview every normal map with a top light; a "bump that looks like a dent"
only on up/down slopes means the green channel is flipped.

### Iteration 74a: LIMITED DISSOLVE on an over-tessellated hard-surface part (74_limited_dissolve)
A 1 × 0.6 × 0.15 m slab, 3-segment 4 cm bevel, subdivided and triangulated like a CAD/boolean import (3008 tris), with
a shallow 2 cm dish on top. Limited Dissolve at several angle limits, then the exporter's BEAUTY triangulation:

| angle limit | tris | biggest ngon | worst deviation (% of 1 m) | sliver tris (< 5°) | worst angle |
|---|---|---|---|---|---|
| dense input | 3008 | — | — | — | — |
| 0.1° (exactly coplanar only) | 1122 | 11 | 0.00 | 214 | 0.32° |
| **1°** | **210** | 7 | **0.01** | 54 | 1.29° |
| 3° / 5° / 10° | 210 | 7-9 | 0.01 | 54 | 1.29° |
| 20° | 72 | 11 | **1.45** (the dish is flattened) | 23 | 0.87° |

- **1° already does it all: 3008 → 210 tris (−93%) with 0.01% shape change.** Going from 1° to 10° changes nothing,
  because the next "near-coplanar" pair in this part is the dish slope (~12°). Use a low limit (1-5°) and stop: higher
  limits don't save more tris until they start deleting real shape (20° wiped the 2 cm dish, 1.45 cm error).
- 0.1° is not enough on a "flat" import: float noise in the CAD tessellation leaves faces a hair off coplanar.
- **Every reduced level is full of slivers (54 of 210 tris under 5°).** They are not dissolve bugs: a 1.3 cm bevel
  strip running the full 1 m length becomes 2 triangles with a 75:1 aspect. The dense input avoided them only by
  spending 14× the tris. Slivers on straight bevel strips are acceptable (flat, no shading interpolation issue), but they
  pay quad overshading (51a). (Corrected by 75a: cutting the strips does NOT lower the shading waste; leave them uncut.)
- (My shading metric, face normal vs the dense smooth normal, read 25-30° on every row: it measured the 3-segment
  bevel's own 30° facets, not the dissolve. Dropped as uninformative.)
- Audit: 210 tris (budget set to 220), 0 ngons, 0 nonmanifold, 50 slivers flagged = the bevel strips above.

**Lessons:** clean an over-tessellated hard-surface import with Limited Dissolve at 1-5°, never 20°+; expect long
bevel strips to show up as slivers and leave them (75a).

### Iteration 75a: DO LONG BEVEL STRIPS NEED CUTS? (75_strip_overshade; follow-up to 74a)
A strip L px long and w px wide on screen (tilted 7°), split into k segments (2k tris), rasterised; overshade =
4 × 2x2 quads touched / pixels covered (51a; 1.00 = no waste):

| strip on screen | k = 1 | k = 2 | k = 4 | k = 8 | k = 16 |
|---|---|---|---|---|---|
| 400 × 1 px | 2.43 | 2.47 | 2.47 | 2.51 | 2.55 |
| 400 × 2 px | 1.92 | 1.95 | 1.96 | 1.98 | 2.03 |
| 400 × 4 px | 1.51 | 1.53 | 1.53 | 1.56 | 1.61 |
| 400 × 8 px | 1.28 | 1.28 | 1.29 | 1.31 | 1.35 |
| 100 × 1 px | 2.34 | 2.46 | 2.57 | 2.73 | 2.89 |
| 100 × 4 px | 1.53 | 1.58 | 1.62 | 1.68 | 1.88 |
| 100 × 8 px | 1.29 | 1.30 | 1.35 | 1.44 | 1.60 |

- **Cutting a strip never helps, and always costs a little more** (each new edge is another row of shared 2x2 quads).
  My 74a advice to "cut long strips to ≤ 20:1" was wrong; corrected there.
- **The waste is set by the strip's WIDTH on screen, not by its aspect ratio**: about 2.4× at 1 px wide, 1.9× at 2,
  1.5× at 4, 1.3× at 8, the same at 400:1 and 50:1. A sliver tri is only costly because it is thin, and a cut doesn't
  make it fatter.
- So the real choices for a bevel are: keep it (pays ~1.5-2.4× on a few hundred pixels: cheap in absolute terms), or
  drop it at distance via LOD (40a) where it is ≤ 1-2 px wide, or bake it into the normal map (41a) on small props.
- The audit's sliver flag on bevel strips is a false alarm for shading cost. It still matters for UV/texel and
  normal-interpolation reasons on CURVED strips (not tested here).
- Audit: the 74a slab with the bevel strips left uncut, 188 tris, 0 ngons, 0 nonmanifold, 48 "slivers" = the strips.

**Lessons:** don't add cuts to thin strips for shading; the overshading of a thin feature depends on its pixel width,
so control it with LOD or baking, not topology.

### Iteration 76a: BREAKING UP A TILING TEXTURE (76_tile_repetition)
A 4 × 4 ground, one tile of a seamless 3-octave noise per quad, sampled to 256² (64 px per tile). repeat = correlation
of the image with itself shifted exactly one tile (1 = a visible grid). seams = mean jump across quad borders ÷ mean
jump between neighbouring pixels inside a tile (≤ 1 = invisible).

| method | repeat | seams | verdict |
|---|---|---|---|
| plain tiling | **+1.00** | 0.2 | seamless but a perfect grid |
| random UV offset per quad | +0.01 | **7.4** | no grid, hard seams on every edge |
| random mirror flip per quad | +0.25 | 2.0 | half-fixed, visible seams |
| random 90° rotation per quad | +0.17 | **5.1** | no grid, hard seams |
| **2nd layer at a non-integer scale (÷2.37, world-space), 50/50 blend** | **+0.26** | **0.4** | repeat cut 4×, still seamless |

- **Per-quad UV tricks (offset, rotate, flip) kill the repeat but cut a seam at every quad edge.** A seamless texture
  is only seamless against ITSELF in the same orientation: tile edge u=1 matches u=0, not v=0 or a shifted copy. They need
  textures made for it (rotation-safe Wang tiles or a texture with a flat border band), or a decal/rock hiding each edge.
- **The cheap, safe fix is a second layer at a non-integer scale ratio** (2.37 here). Both layers stay seamless, and
  their sum only repeats at the least common multiple of the two periods (practically never). In Roblox: a second
  textured layer (Texture instance with different StudsPerTile, or a SurfaceAppearance plus a Texture/Decal overlay), or
  terrain/MaterialVariant with its own size. (Roblox specifics not tested here.)
- Use an irrational-looking ratio: 2.0 would repeat every 2 tiles. Don't use simple ratios (2, 1.5, 1.25).
- Audit: Ground 32 tris. 16 "nonmanifold" = the open border of a flat plane; uv_overlap 65536 px = every quad stacked on the
  same 0..1 tile, which is the point of tiling (expected, not a fault).

**Lessons:** break a tiling ground with a second layer at a non-integer scale, not by rotating/offsetting UVs per face;
use per-face rotation only with textures authored to be rotation-safe.

### Iteration 77a: UV PACK SHAPE METHOD, bounding box vs convex vs concave (77_pack_shape)
A kit with awkward islands (3 L-brackets, a 16×6 torus, 2 discs, a 3 m strip, a cone), Smart UV + Average Islands
Scale, then Pack Islands at margin 0.01, each shape method with/without rotation. Texel gain = √(fill ratio) vs AABB.

| shape method | rotate | fill | texel density vs AABB | pack time |
|---|---|---|---|---|
| AABB (bounding box) | no | 40.6% | — | 0.00 s |
| AABB | any | 39.2% | −2% | 0.00 s |
| Convex hull | no | 43.9% | +4% | 2.2 s |
| Convex hull | any | 47.2% | +8% | 4.6 s |
| **Concave (exact outline)** | **no** | **47.1%** | **+8%** | 1.3 s |
| Concave | any | 47.2% | +8% | 2.1 s |

- **Concave packing gives the most (+8% texels per stud) and does it without rotation**, so grain/stripe direction
  stays put (72a). L-shapes nest into each other's corners, which only the exact outline can use.
- Rotation adds ~nothing once the shape is concave; it only helps the cruder convex packer. Leave rotation off when
  textures have a direction.
- **The fill is noisy run to run.** The same kit built three ways while I fixed its geometry gave AABB 41-50% and concave
  47-60%; the ranking (concave ≥ convex > AABB, ~+6-9% texels) held every time, the absolute numbers didn't.
- Fill is capped near 50% here by the islands, not the packer: Smart UV cut the torus and the cone into many small
  pieces. Fewer, cleaner islands (hand-placed seams, 42a/72a) raise the ceiling more than any packer setting.
- The kit's density spread is 0.51-1.35 even after Average Islands Scale (Smart UV stretches some faces). Fine for a test kit.
- Build notes: my first L-bracket (extrude + delete) left holes and an internal face (24 nonmanifold, density 0.2-110).
  Rebuilt as an extruded L outline. Final audit clean: 384 tris, 0 ngons, 0 nonmanifold, 0 slivers, 0 overlap.

**Lessons:** pack with shape method Concave, rotation off for directional textures; expect ~+8% texel density over
bounding-box packing; good seams matter more than packer settings.

### Iteration 78a: HOW MANY TEXELS DOES A BAKED BEVEL NEED? (78_baked_bevel_width)
1D cross-section of a 45° chamfer baked into a normal map (box-filtered bake), sampled bilinearly, averaged over 16
sub-texel offsets; light at 45° so the chamfer is the bright edge. peak = reconstructed highlight as a share of the true
one; each mip halves the chamfer's width in texels.

| chamfer width (texels at mip 0) | peak mip 0 | highlight width (true = w) | mip 1 | mip 2 | mip 3 | fades under 50% at |
|---|---|---|---|---|---|---|
| 0.5 | 64% | 1.4 | 37% | 19% | 10% | mip 1 |
| 1 | 90% | 1.7 | 63% | 35% | 19% | mip 2 |
| **2** | **100%** | 2.5 | 89% | 56% | 31% | mip 3 |
| 3 | 100% | 3.5 | 99% | 71% | 41% | mip 3 |
| 4 | 100% | 4.5 | 100% | 83% | 50% | mip 3-4 |
| 8 | 100% | 8.5 | 100% | 100% | 79% | > mip 3 |

- **A baked bevel needs ≥ 2 texels to show its full highlight up close**; at 1 texel it already loses 10% and smears
  to 1.7 texels wide, and a half-texel bevel is a faint blur (64%).
- **It stays readable (≥ 50%) while it is still ≈ 1.5-2 texels wide at the mip in use.** Every doubling of viewing
  distance drops one mip and halves it, so a w-texel bevel reads out to about mip log2(w), i.e. a distance about w/2 times
  the distance where the texture is shown at 1 texel per pixel.
- Practical sizing: bevel width in texels = bevel size (studs) × texel density (px/stud). E.g. a 0.1-stud bevel at
  64 px/stud (39a-style density) = 6.4 texels → full up close and still ~75% at 2 mips. At 16 px/stud the same bevel
  is 1.6 texels: soft up close, gone after one mip. **If the bevel is < 2 texels, model it (57a) or exaggerate it in
  the bake.**
- The bake also widens every bevel by ~0.5-1 texel (bilinear blur): baked bevels look a bit softer than modelled ones.
- Audit: Plate_lowpoly 12 tris, clean.

**Lessons:** size baked edges at ≥ 2 texels (better 3-4) at the asset's texel density; under that, model the bevel or
exaggerate it.

### Iteration 79a: MERGE BY DISTANCE, one threshold can't do both (79_merge_distance)
Test kit: 3 bars, each split into two halves with an open seam of gap 0.05 / 0.5 / 2 mm (duplicated loop), plus 3
boxes with a 1-segment bevel of 1 / 3 / 8 mm (26 faces each). Merge by Distance at several thresholds:

| merge | seams closed | open edges | bevel faces lost (1 / 3 / 8 mm) | tris |
|---|---|---|---|---|
| 0.01 mm | 0 / 3 | 24 | 0 / 0 / 0 | 192 |
| 0.1 mm | 1 / 3 | 16 | 0 / 0 / 0 | 192 |
| 1 mm (Blender default) | 2 / 3 | 8 | 0 / 0 / 0 | 192 |
| 3 mm | 3 / 3 | 0 | **20** / 0 / 0 | 160 |
| 10 mm | 3 / 3 | 0 | **20 / 20** / 0 | 128 |
| **3 mm, boundary verts only** | **3 / 3** | **0** | **0 / 0 / 0** | 192 |
| 10 mm, boundary verts only | 3 / 3 | 0 | 0 / 0 / 0 | 192 |

- **A global merge threshold is a trade:** anything big enough to close a 2 mm seam (3 mm) also collapses a 1 mm bevel
  (20 of its 26 faces). The tri count drop (192 → 160) looks like a saving but is lost detail. A falling tri count
  after a merge is a warning sign, not a win.
- **Merge only the open-boundary verts** (select boundary loops: Select ▸ Select All by Trait ▸ Non Manifold, or
  `v.is_boundary` in bmesh), then Merge by Distance on that selection. Seams have open edges, real details don't, so
  even 10 mm closes every seam and leaves every bevel intact.
- The default 1 mm closes import noise (≤ 0.5 mm) but not a sloppy 2 mm kitbash gap. Check open edges after merging
  (the audit's nonmanifold count) instead of trusting the default.
- Rule of thumb for a global merge: threshold < half the smallest real feature (here < 0.5 mm for the 1 mm bevel).
- Build note: my first run left the inner caps in place (face normals weren't computed yet, so the cap test failed),
  so every "seam" was closed already. Fixed by testing the cap's vertex x instead of its normal.
- Audit: merged kit (boundary-only 3 mm) 192 tris, 0 nonmanifold, clean.

**Lessons:** close seams with a boundary-only merge; a global merge must stay under half the smallest detail; verify
with open-edge count and watch for unexpected tri drops.

### Iteration 80a: TRIANGULATE BEFORE BAKING (80_bake_triangulation)
A tangent-space normal map is stored relative to the low poly's interpolated normal. If the baker splits a quad along
one diagonal and the engine/exporter along the other, the decoded normal is off by the difference between the two
interpolations. Single quads, 4 smooth vertex normals, 33 × 33 samples; light 45° off the face:

| quad | mean error | worst error | worst shading change (N·L) |
|---|---|---|---|
| sphere patch centred on the equator, 10° / 30° / 60° | 0.00° | 0.00° | 0.000 |
| UV-sphere quad 30 × 30°, elevation 0-30° | 0.65° | 2.1° | 0.026 |
| UV-sphere quad, elevation 40-70° | 2.0° | **6.6°** | **0.081** |
| UV-sphere quad, elevation 60-85° (near the pole) | 2.0° | 6.3° | 0.078 |
| bevel corner (1 of 4 normals tilted 45°) | 7.0° | **22.5°** | 0.043 |
| twisted (opposite corners tilted 45°) | 14.4° | **45°** | 0.054 |

- **When the 4 vertex normals form a "parallelogram"** (symmetric quads, e.g. a patch centred on the sphere's equator),
  both diagonals interpolate identically: no error, whatever the curvature. So the problem doesn't show on tidy test
  meshes.
- **It appears where the quad's normals are uneven:** quads toward the poles (top narrower than bottom: up to 6.6° and
  an 8% brightness jump, visible as a diagonal crease) and especially where a quad touches a smoothed bevel or a twist
  (22-45° normal error).
- **Fix: triangulate the low poly before baking** (Triangulate modifier, applied, or exported triangulated), so the
  baker, the GLB file and Roblox all use the same diagonals. The audit object is the triangulated patch (2 tris).
- My Roblox claim is limited: GLB is always triangles, so Roblox can't re-split an exported triangle. The mismatch comes
  from baking on quads while the exporter picks its own diagonals. Bake from the same triangulated mesh you export.
- Audit: SpherePatch_tris 2 tris; 4 "nonmanifold" = the open edges of a single patch (expected).

**Lessons:** triangulate (apply) before baking and export that exact mesh; the error is zero on symmetric quads and
largest on uneven ones (near poles, bevel corners, twists), which is where baked details show a diagonal crease.

### Iteration 81a: A HOLE IN A CURVED SURFACE (81_curved_hole; 38a was a flat block)
A 12-sided hole (r 0.1) through a pipe wall (R 0.5, a patch 2 of 16 segments wide × 0.4 tall), smooth shaded.
Interpolated normal vs the true cylinder normal, sampled over every triangle:

| topology | tris | mean error | worst | area off > 2° | worst tri angle |
|---|---|---|---|---|---|
| boolean-like (patch corners + hole loop, beauty-filled) | 18 | 3.8° | 9.5° | **92%** | 10.5° |
| quad ring (12-point border → 12 hole verts) | 24 | 2.8° | 7.4° | 56% | 19.7° |
| **quad ring + 1 concentric loop** | 48 | **1.5°** | **4.9°** | **26%** | 29.2° |

- On a curved surface the boolean's long fan triangles are chords across the curve: 92% of the patch shades off by
  > 2° (a visible faceted "star" around the hole). On a FLAT part (38a) the same fan shades perfectly, because flat
  triangles have nothing to approximate. **Booleans are fine on flat faces and bad on curved ones.**
- A quad ring with the hole's verts matched to border verts fixes the slivers (worst angle 10.5 → 19.7°) and a third of
  the error; one support loop halfway roughly halves the error again (26% of the area > 2°). That's 30 extra tris, worth
  it on a hero prop seen close, not on background pipes.
- Part of every row's error is the patch's own open border (its vertex normals have no neighbours outside the patch).
  It affects all three equally; on a full pipe the numbers would be lower but in the same order.
- Audit: Pipe_hole_quadring 24 tris; 24 "nonmanifold" = the patch's open outer border + hole rim (an isolated study
  patch, expected).

**Lessons:** never leave a boolean fan on a curved surface; match hole verts to a quad ring, and add one support loop
where it's seen close; the cylinder's segment count must also be divisible so the ring meets real segment lines.

### Iteration 82a: UNIFORM GRID vs ADAPTIVE triangles for a mesh ground (82_terrain_adaptive)
An 8 × 8 m heightfield: a gentle 1.2 m hill, a sharp 0.8 m ridge (0.4 m half-width, wavy), the rest flat. Same
triangle count: a uniform n × n grid vs a dense 128 × 128 grid decimated (Collapse) down to it. Vertical error vs the
true surface on 200² samples:

| tris | uniform RMS / worst | adaptive RMS / worst | adaptive slivers (< 5°) / worst angle |
|---|---|---|---|
| 128 | 8.7 / **78.8 cm** | **1.0 / 7.6 cm** | 2 / 2.1° |
| 288 | 6.0 / 68.5 cm | 0.5 / 4.5 cm | 10 / 1.3° |
| 512 | 5.1 / 54.6 cm | 0.3 / 5.1 cm | 16 / 0.7° |

- **A uniform grid spends its tris on the flat ground and misses the ridge entirely** (worst 55-79 cm: the ridge falls
  between grid lines), even at 4× the tris. The adaptive mesh at 128 tris beats the uniform one at 512 by 7-10× on
  both RMS and worst.
- **Workflow: model/sculpt dense, then decimate to budget** (or place edge loops along ridges and creases by hand); a
  regular grid is only right when the detail is spread evenly or the mesh must deform/LOD uniformly.
- Cost: the decimated mesh has slivers (16 under 5° at 512 tris) and a ragged border (28 boundary edges, 1 double).
  Run the 31a/32a cleanup (crease-aware beautify) and check the borders still meet neighbouring tiles before use.
  Tiled ground pieces need their border verts locked (decimate with a vertex group / pinned boundary) or seams open.
- Audit: Ground_adaptive 511 tris; 28 nonmanifold = the open border of a ground patch (expected), 15 slivers + 1 double
  flagged (the cleanup above).

**Lessons:** for terrain-like meshes put vertices where the shape changes (decimate from dense or loop along ridges);
uniform grids waste most tris on flat areas and can miss narrow features completely.

### Iteration 83a: HOW MANY COLUMNS DOES A WAVING FLAG NEED? (83_flag_wave)
A 2 m flag animated with a travelling wave (amplitude 0.15 m, wavelength 1 m) by moving vertex columns (bones,
vertex animation or a skinned strip). Between columns the mesh is a straight chord. Over 32 phases of the wave:

| columns per wavelength | tris (2 m, 1 row) | worst shape error (% of amplitude) | smallest visible amplitude | worst shading error |
|---|---|---|---|---|
| 2 | 8 | 100% | **0%** (wave vanishes) | 51° |
| 3 | 12 | 50% | 75% | 42° |
| 4 | 16 | 29% | 71% | 34° |
| 6 | 24 | 13% | 87% | 25° |
| **8** | **32** | **7.6%** | **92%** | 19° |
| 12 | 48 | 3.4% | 97% | 13° |
| 16 | 64 | 1.9% | 98% | 10° |

- **At 2 columns per wavelength the wave disappears whenever the columns sit on its zero crossings** (amplitude 0%):
  the flag pulses flat ↔ zig-zag. Same Nyquist trap as 62a/34a, but in time: a travelling wave sweeps through every
  phase, so the worst phase WILL show.
- **The amplitude "breathing" is the visible problem**, more than the shape error: at 4 columns the wave height pulses
  between 71% and 100% every half wavelength travelled. 8 columns per wavelength keeps it within 8% (reads as steady);
  12+ for hero cloth seen close.
- Rule: columns per wavelength ≥ 8, i.e. column spacing ≤ λ/8. For a shorter (choppier) wave, you need more columns,
  or a longer wave. Waves along the flag's height need rows by the same rule; a wave along the length only needs 1-2 rows.
- Shading error stays high (10-19°) even when the shape is good: smooth normals averaged from chords lag the true slope
  on a 43°-steep wave. A normal map can't fix this (it moves); a gentler amplitude/wavelength ratio does.
- Audit: Flag (8 per λ, 2 rows) 64 tris, UVs 0-1 clean; 36 "nonmanifold" = the open edges of a single-sided cloth sheet
  (expected; Roblox would need it double-sided or a back face).

**Lessons:** vertex spacing ≤ wavelength / 8 for any travelling wave (flags, capes, water strips, tails); at ≤ 4 per
wavelength the motion visibly pulses.

### Iteration 84a: NORMAL-MAP PRECISION (84_normal_precision)
8-bit tangent normals measured over 20,000 hemisphere normals, plus painted-bevel slopes and mip shortening:

| store | mean error | 99% | worst |
|---|---|---|---|
| RGB 8-bit (PNG) | 0.17° | 0.32° | 0.38° |
| XY 8-bit, Z rebuilt (BC5-style) | 0.27° | 1.31° | **5.5°** (grazing normals: z = sqrt(1-x²-y²) is steep near 0) |

- **One 8-bit code = 0.45° of tilt.** A painted slope under ~1° is only 1-2 codes: it bands or vanishes. Bake/paint
  shallow details at ≥1° (≥2 codes), or model them. Flat (128,128,255) decodes 0.32° off true (128 isn't exactly 0):
  harmless, but it's why a "flat" normal map is never perfectly flat.
- **Mips shorten bumpy normals:** average length at mip 5 = 1.000 (0.9° bumps), 0.995 (3.8°), 0.975 (8.9°), **0.928
  (15° bumps)**. Without renormalising, distant strong bumps go ~7% darker in diffuse and lose most of their specular
  (the averaged normal is short AND flatter). Keep high-frequency bumps mild, or let roughness rise with distance.
- **Rule:** RGB PNG is precise enough (<0.4°); the risk is in shallow slopes (<1°) and strong fine bumps, not the bits.
- Audit: Plate 44 tris (budget 60), clean. UNVERIFIED in Studio: whether Roblox renormalises sampled normals.

### Iteration 85a: CAP TOPOLOGY OF A TOOTHED OUTLINE (85_gear_cap)
A 12-tooth gear face (48-vertex concave outline; tooth 24° wide, root gap only 6° = 0.084 r), filled six ways and
triangulated (beauty):

| cap | tris | min angle | tris < 15° | longest edge |
|---|---|---|---|---|
| A one 48-gon | 46 | **3.0°** | 19 | 1.60 r |
| B centre fan | 48 | 6.0° | **48 (all)** | 1.00 r |
| C tooth quads + root 24-gon | 46 | 3.0° | 19 | 1.60 r |
| D C + inset quad ring, inner 24-gon | 94 | 3.0° | 40 | 0.96 r |
| **E tooth quads → 12-vertex inner ring → centre fan** | **72** | **14.0°** | **12** | **0.55 r** |
| F as E, inner 12-gon | 70 | 14.0° | 12 | 1.10 r |

- **The slivers come from the short root-gap edges** (0.084 r next to 0.33 r chords): any polygon that keeps them,
  however it's ringed (C, D), splits into 3° needles. Insetting the same 24 vertices (D) doubles tris and slivers.
- **Fix = reduce the vertex count inward:** 24 root vertices → 12 inner vertices (one triangle + one quad per tooth),
  then a 12-spoke fan. Min angle 3° → 14°, longest edge 1.6 → 0.55 r. A centre fan straight from the 48-vertex outline
  (B) is ALL slivers.
- Tooth quad alone is 17.5° min (a 0.2 r tall, 0.4 r wide tooth); the remaining 12 sub-15° tris are those shallow tooth
  tris, not the cap. Taller teeth or one more tip vertex would clear them.
- Same rule as rings on cylinders (34/46): **step density down by halving rings/vertices toward the middle**, never by
  one big ngon. Audit: Gear (cap E both sides) 240 tris (budget 300), 0 ngons, clean.

### Iteration 86a: UNWRAPPING A SPHERE (86_sphere_unwrap)
Three sphere meshes × unwraps, measured per triangle from the 3D→UV Jacobian: stretch = area-weighted s1/s2 (1 = no
shape distortion), density = 95th/5th percentile texel size, GPU verts = unique (vertex, UV) pairs:

| mesh, unwrap | tris | stretch | density spread | GPU verts (seam cost) | fill |
|---|---|---|---|---|---|
| UV sphere 24×12, built-in (equirect) | 528 | **1.70** | **1.97** | 323 (+21%) | 0.92 |
| UV sphere, smart project | 528 | 1.23 | 1.21 | 353 (+33%) | 0.51 |
| **Quad sphere, cube atlas (6 grids)** | **300** | 1.24 | **1.13** | 216 (+42%) | 0.64 (0.96 on a 3:2 map) |
| Quad sphere, smart project | 300 | 1.22 | 1.21 | 216 (+42%) | 0.57 |
| Quad sphere, sphere project | 300 | **singular** (pole tri collapses) | 1.53 | 162 (+7%) | 0.87 |
| Icosphere 3, smart project | 320 | 1.22 | 1.21 | 236 (+46%) | 0.47 |
| Icosphere 3, sphere project | 320 | 1.94 | 1.72 | 173 (+7%) | 0.90 |

- **Equirect (built-in UV sphere UVs / sphere project) is the cheapest in seams (+7-21% verts) and fills the map, but
  pays 1.7-1.9× stretch and ~2× density spread** (poles get pinched, equator gets few texels). On a quad sphere it
  even collapses a pole triangle (infinite stretch): never sphere-project a mesh that has no pole vertices.
- **Cube-atlas quad sphere is the best all-rounder:** fewest tris (300), most even texels (1.13), straight grid
  islands that are easy to paint and pack. Cost: 6 islands = +42% GPU verts, and square cells waste 1/3 of a square
  map (lay it out on a 3:2 texture, or pack 4+2).
- Smart project gives every mesh about the same result (stretch 1.22, spread 1.21) but scatters islands (fill ~0.5).
- **Rule:** textured ball/planet/orb → quad sphere + cube atlas; a ball that only needs a gradient or tiling noise
  → equirect UVs are fine (stretch hidden by low-frequency textures). Audit: QuadSphereCube 300 tris (budget 600),
  clean; UV density range 0.96-1.03 (the 133 overlap px are shared island edges, same false positive as 77a).

### Iteration 87a: T-JUNCTION CRACKS (87_t_junctions)
A T-junction is a vertex sitting on the middle of a neighbour's edge, for example a 2-segment wall piece next to a
1-segment one. Simulated with 20,000 random edges, each with a T-vertex at a random fraction along it, transformed in
float32 (model → world offset X → view) and projected at 1080p, 70° FOV. Gap = the T-vertex's on-screen distance from
its edge. A crack (background showing through) is counted when the gap is over 1/16 px:

| world offset | camera 10 studs: median / 99% gap, cracks | camera 50 studs: cracks |
|---|---|---|
| 0 | 0 / 0 px, 0% | 0% |
| 1,000 | 0.0007 / 0.004 px, 0% | 0% |
| 10,000 | 0.012 / 0.057 px, 0.5% | 0% |
| 30,000 | 0.023 / 0.115 px, **13%** | 0% |
| 100,000 | 0.092 / 0.45 px, **62%** | 6% |
| matched vertices (any offset) | **exactly 0** | 0 |

- **A T-junction is a float-precision crack that waits for distance from the origin.** Near the origin it holds, but at
  30k-100k studs a close camera sees sparkling hairlines along every T-edge. The same mesh joined with matched
  vertices can never crack, because both triangles use the bit-identical vertex.
- Fix in the kit: **give every piece the same vertices along a shared edge** (the right piece gets the left piece's
  mid-height vertex: same 3 heights on both sides). Then merge by distance, which is safe at 1e-5 (79a). Audit:
  WallKit 2+1 columns with matched joins, 44 tris (budget 80), clean.
- Caveat: this models a world-space float32 transform. If Roblox renders camera-relative (likely, UNVERIFIED), big
  offsets matter less, but T-junctions still crack from the rasteriser's edge rules. Matching vertices is free, so
  always do it.

### Iteration 88a: SPLITTING A SIDE BUDGET ACROSS ROUND PARTS (88_segment_allocation)
Five round parts (r 0.05 / 0.1 / 0.2 / 0.4 / 0.8, e.g. rod, grip, pommel, barrel, drum) sharing 80 sides in total.
Silhouette error of n sides = r(1 − cos(π/n)) ≈ r·π²/(2n²), in px at 20 studs (1080p, 70°):

| rule | sides | worst error | worst / best part |
|---|---|---|---|
| uniform (same n) | 16 16 16 16 16 | 0.0154 studs = 0.59 px | 16× |
| linear (n ∝ r, equal edge length) | 3 5 10 21 41 | 0.0250 = **0.96 px** (the 3-sided rod) | 10.7× |
| **sqrt (n ∝ √r, equal error)** | **8 10 14 20 28** | **0.0050 = 0.19 px** | **1.3×** |

- **n ∝ √r is the error-optimal split**, because error ∝ r/n². With the same budget it is 3× more accurate than uniform
  and 5× more than "equal edge length". Uniform would need **1.8× the sides** (28 per part) to match it.
- "Equal edge length" (what tools like Bevel/Screw with a fixed segment length give) starves thin parts: a 3-sided
  rod looks like a triangle prism.
- Sides needed for < 0.5 px at 10 / 20 / 50 studs: r 0.05 → 7/5/3, r 0.1 → 9/7/4, r 0.2 → 13/9/6, r 0.4 → 18/13/8,
  r 0.8 → 25/18/11. **Quick rule: sides ≈ 28·√r at 10 studs viewing, 20·√r at 20 studs** (then round to a multiple
  of 4 so the part mirrors and has flat top/bottom faces). Shading wants ≥ 6 sides even when the silhouette allows fewer.
- Audit: Props_sqrt (5 cylinders, sqrt split, caps triangulated) 300 tris (budget 480), clean.

### Iteration 89a: THREE CENTRES OF A WEAPON (89_pivot_centres)
A war hammer (0.8 m handle + 0.3 m head + pommel) and the same hammer with a long thin 0.45 m spike on top. Compared:
the bounding-box centre (where Roblox puts an imported MeshPart's origin, UNVERIFIED here), the volume centroid (centre
of mass), and the grip (hand 15 cm above the butt):

| mesh | height | bbox centre z | mass centre z | grip z | bbox↔mass | bbox↔grip |
|---|---|---|---|---|---|---|
| hammer | 0.95 m | 0.445 | **0.642** (head-heavy) | 0.150 | **0.197 m** | 0.295 m |
| hammer + spike | 1.40 m | **0.670** | 0.660 | 0.150 | 0.010 m | **0.520 m** |

- **None of the three agree, and cosmetic parts move the import origin a lot while the mass barely moves:** the spike
  (≈2% of the volume) shifts the bbox centre 22.5 cm but the mass centre only 1.8 cm.
- Spinning the part about its import origin (as with a naive `CFrame * Angles` on the part) swings the hand point
  round a 1.05-1.86 stud radius: **6.6-11.7 studs of hand travel per turn**. That's the "weapon orbits the hand" bug.
- **Rule:** never rely on the mesh origin for a held item. Put an explicit grip attachment (or Tool.Grip /
  RigidConstraint at the hand point) and rotate about THAT. Treat the mass centre separately: it decides how a dropped
  or thrown prop tumbles. If the bbox centre must be meaningful, model symmetric padding or keep spikes as a separate
  part.
- Caveat: the shells overlap (handle passes into the head), so the centroid is slightly head-biased; fine for the
  lesson. Audit: Hammer 100 tris (budget 300), 4 planar cap ngons (triangulated on export), clean.

### Iteration 90a: SWEEPING A TUBE ALONG A CURVE: WHICH FRAME? (90_tube_frames)
A cable (8 sides × 96 rings, r 0.08) swept along an S-bend that then climbs over the vertical. Ring orientation from
three frames. Twist jump = rotation of N between neighbouring rings about the tangent:

| frame | worst twist jump | total twist | kinks (> 20°) | worst quad area ratio |
|---|---|---|---|---|
| Frenet (N = curvature direction) | **180°** | 449° | 3 | **0.000** (collapsed) |
| fixed world up (N = up × T) | **180°** (where the cable goes vertical) | 183° | 1 | 0.013 |
| **parallel transport (rotation-minimising)** | **0°** | **0°** | 0 | **0.503** (just inner-bend compression) |

- **Frenet flips 180° at every inflection** (the S-bend has 2, the climb adds 1), and each flip pinches the tube to a
  bow-tie (quad area 0). It's the textbook frame and the wrong one for geometry.
- **A fixed up vector works until the curve points along it:** at the vertical the ring spins 180° in one step.
  This is the rope/cable bug from cross products with Vector3.yAxis in scripts too (CFrame.lookAt with a vertical
  direction).
- **Parallel transport never adds twist** (0° here; on a closed loop it can leave a small end mismatch to spread
  along the length). Blender curves: Twist Method = **Minimum**. Code: carry N forward, project out the new tangent.
- Stripes or UV v-direction follow N, so the frame choice also decides whether a cable's texture spirals.
- Audit: Cable (transport) 1532 tris (budget 1600), clean. Inner-bend quads are 0.5× the outer ones; keep the bend
  radius ≥ 3× the tube radius or they fold.

### Iteration 91a: TORUS SEGMENT SPLIT (91_torus_split)
A torus at a fixed 576 tris (2·M·m), with M sides around the big circle and m around the tube. Worst distance of face
centres and edge midpoints from the true surface, over m = 4…24:

| shape | R/r | best M × m | best M/m (theory √((R+r)/r)) | error | M = m (18×16) | worst split |
|---|---|---|---|---|---|---|
| thin ring / halo | 8.0 | **29 × 10** | 2.90 (3.00) | 0.0098 | 0.0152 (1.5× worse) | 12 × 24: 0.0311 (3.2×) |
| tyre | 2.5 | 24 × 12 | 2.00 (1.87) | 0.0125 | 0.0141 (1.1×) | 72 × 4: 0.0590 (4.7×) |
| fat donut | 1.5 | 24 × 12 | 2.00 (1.58) | 0.0108 | 0.0112 (1.0×) | 72 × 4: 0.0588 |

- **The 88a √-rule holds for a torus: M/m ≈ √((R+r)/r)**, because the outer rim is the big circle that needs the
  sides. Measured optimum within one step of theory every time.
- It matters most for **thin rings** (halo, bracelet, hoop: R/r ≥ 5). An even split wastes 50% and an inverted one is
  3× worse. Fat shapes forgive anything near 1:1-2:1. The real failure is a starved tube (m = 4 reads as a square-
  section ring, 4.7× worse).
- Quick rule: **m = 8-12 for the tube, then M = m·√((R+r)/r)**, rounded to a multiple of 4.
- Audit: Tyre 24 × 12 = 576 tris (budget 600), clean.

### Iteration 92a: SHADING THE TIP OF A SPIKE (92_cone_tip)
A sharp 12-sided cone (half-angle 15°: spikes, horns, teeth, claws), smooth-shaded. Interpolated shading normal vs
the true cone normal over the side surface:

| tip | mean shading error | side area > 5° off | GPU verts (sides) |
|---|---|---|---|
| shared apex (plain smooth cone) | **24.1°** | **83%** | 25 |
| **split apex normals (one per side face)** | **3.1°** | **19%** | 36 |
| tiny cap ring at 95% height | 4.2° | 33% | 36 |
| flat shaded (reference) | 8.7° | 68% | 36 |

- **A plain smooth cone is the worst option, worse even than flat shading:** the single apex vertex averages to
  "straight up the axis", so every side triangle smears from side-facing to up-facing along its length (24° mean).
  On a spike that reads as a glowing/dark stripe running to the tip.
- **Fix: split the apex normals.** Keep ONE apex vertex (manifold, closed) and give each side face its own apex
  normal via custom split normals (`normals_split_custom_set`), with the face's mid-angle side direction. Error drops
  8×. It costs 11 extra GPU verts, same as flat shading. A tiny cap ring is nearly as good but adds tris and a
  sliver-prone ring.
- The same applies to any pole on a thin shape (pencil tips, horns, a wedge's ridge): an averaged pole normal is only
  right on a hemisphere-like cap.
- Audit: Spike 24 tris (budget 40), single apex + split normals: 0 nonmanifold, 0 doubles, clean. (A first try with
  12 separate apex vertices failed the audit: 24 nonmanifold edges, 11 doubles. Split the normals, not the vertices.)

### Iteration 93a: 3D TEXT / LOGO LETTERS (93_text_mesh)
The word "SOG" in Blender's built-in font, extruded 0.05 at size 1, converted to a mesh and triangulated (beauty) at
each curve resolution. Outline error is measured against resolution 24:

| resolution_u | tris (caps + sides) | outline error | cap slivers < 10° | worst cap angle |
|---|---|---|---|---|
| 1 | 128 | 0.110 (S and O read as polygons) | **40%** | 8.2° |
| 2 | 232 | 0.038 | 0 | 19.1° |
| **3** | **336** | **0.021** | **0** | **21.8°** |
| 4 | 440 | 0.013 | 0 | 17.5° |
| 6 | 648 | 0.006 | 0 | 12.2° |
| 12 (Blender's default) | 1272 | 0.0015 | **18%** | 6.2° |

- **Text tris grow linearly with resolution, roughly half caps and half sides.** The error falls about as 1/res².
  Resolution 3 is the sweet spot for a game logo: an outline error of 2% of the letter height, and no slivers.
- **Slivers come back at high resolution.** With dense outline points, the cap fill spans long thin triangles across
  each letter (18% under 10° at res 12, Blender's default). So the default font resolution is wrong both ways for
  games: 4× the tris and worse caps. Too low (res 1) also slivers, from triangles that are flat at the corners.
- Pixel check (40a/88a): 0.021 × letter height in studs × 780 / distance. A 2-stud sign at 20 studs is ~1.6 px, fine.
  Use 4-6 only for hero text seen up close.
- If the caps must be clean quads (for bevels or deformation), retopo the cap with a grid fill and an inset ring
  (85a), not the font fill. Audit: Text_res3 336 tris (budget 1400), clean.

### Iteration 94a: A BRANCH / PIPE T-JOINT (94_branch_junction)
A 45° branch (r 0.12) grown out of an 8-sided trunk (r 0.25, 9 rings), two ways:

| method | tris | ngons | slivers < 10° | worst angle | non-manifold |
|---|---|---|---|---|---|
| boolean union (exact) of trunk + 8-sided cylinder | 180 | **13** | **26** | **2.2°** | 0 |
| **patch: delete a 2×2 quad patch, bridge its 8-vertex loop out through 4 branch rings** | 202 | 3 (planar end caps only) | **0** | **12.5°** | 0 |

- **The boolean is watertight but its topology is game-hostile:** the intersection curve cuts every trunk quad it
  crosses into ngons and needle triangles (26 slivers, 2.2° worst). That shades badly (57a/80a), bakes badly, and
  won't deform. Booleans are fine as a blockout, never as the final mesh.
- **The patch method is the clean T-joint:** a 2×2 quad patch has an 8-vertex boundary, which is exactly an
  8-sided branch. Bridge that loop to circular rings stepping out along the branch direction, matching vertices by
  angle around the branch axis. All quads, no slivers, +12% tris.
- **Rule: branch sides = patch boundary vertices.** 1×1 patch → 4-sided (square) branch; 2×2 → 8; 2×3 → 10. Pick the
  patch to match the branch's side count (88a √-rule: the thinner branch needs fewer sides than the trunk). For a
  branch thinner than one trunk quad, add a support loop around the patch first.
- Audit: Branch_patch 202 tris (budget 260), clean; its 3 planar cap ngons triangulate on export.

### Iteration 95a: FOLIAGE CARD LAYOUT, how many crossed cards and whether one lies flat (95_foliage_cards)
A bush made of 1×1 two-sided alpha cards through one centre, seen orthographically from 120 views over the upper
hemisphere (elevation 0–80°). Coverage = projected area of the union (how full it looks). Overdraw = alpha pixels
drawn per visible pixel (the fill cost).

| layout | tris | worst coverage (view) | worst/best | overdraw mean / max |
|---|---|---|---|---|
| X (2 vertical) | 4 | 0.15 (from above, el 80°) | 0.15 | 1.26 / 2.00 |
| star 3 | 6 | 0.27 (el 80°) | 0.27 | 1.62 / 2.00 |
| star 4 | 8 | 0.34 (el 80°) | 0.33 | 1.98 / 2.68 |
| X + flat card | 6 | 0.70 (side, 45° between cards) | 0.70 | 1.59 / 2.00 |
| **star 3 + flat card** | **8** | **0.85** (side) | **0.81** | 1.94 / 2.42 |

- **Vertical cards vanish from above**, and adding more of them barely helps: 2 → 4 cards only lifts the top-down
  coverage 0.15 → 0.34, for double the overdraw. Every extra vertical card is still edge-on to a camera looking down.
- **One flat card at mid-height fixes it for 2 tris**: X + flat (6 tris) beats star 4 (8 tris) from every
  direction (worst 0.70 vs 0.34) with less overdraw (1.59 vs 1.98). In a Roblox third-person camera looking down
  20–60°, the flat card is the cheapest win.
- **Overdraw grows with the card count**, not the tri count: star 4 draws nearly 2 alpha layers per pixel on
  average. For grass fields (hundreds of tufts) use X + flat. For a close-up bush use star 3 + flat (worst/best 0.81).
- The audit reports 16 non-manifold edges for this object, which is correct for cards: every card edge is an open
  boundary. "clean" is false for that reason only (0 ngons, 0 slivers, 0 doubles, 8/8 tris). Card meshes need the
  non-manifold check skipped, not "fixed".

### Iteration 96a: COLOURING A FLAT-COLOUR LOW-POLY PROP: palette UVs vs unwrap vs one part per colour (96_palette_uv)
A 128-tri mushroom (stem, red cap, 6 white spots, tan gills: 4 colours). GPU vertices = unique position + normal + UV
(52a).

| shading | one colour (floor) | palette UVs (collapsed per face) | smart-project unwrap | 4 MeshParts, one per colour |
|---|---|---|---|---|
| smooth | 68 | **104 (+52%)** | 132 (+94%) | 104 (+52%), **4 draw calls** |
| flat | 243 | 243 (+0%) | 243 (+0%) | 243, 4 draw calls |

- **Palette UVs cost exactly what colour borders cost, and no more.** Every face's UVs collapse onto one point in its
  colour's swatch of a tiny palette texture (4×1 px here). Vertices split only where two colours meet, the same
  count as cutting the model into one part per colour, but in ONE MeshPart and one draw call.
- **A normal unwrap costs nearly twice as much** on a smooth prop (+94%): smart-project adds seams inside areas of
  one colour, and every seam splits vertices too. It also needs a painted texture large enough for padding. Only
  unwrap when the prop needs real texture detail.
- **On a flat-shaded prop, colour is free**: every face already has its own vertices for its normal (243 either
  way), so the colour borders add nothing. Low-poly flat props can use any number of colours at no vertex cost.
- One palette texture can be shared by every prop in a set (like 23a's atlas), so a whole kit costs one texture.
  UNVERIFIED in Roblox: how a 4×1 px texture is filtered and mip-mapped there. If swatches bleed, make each swatch
  8×8 px and keep the UV points at the swatch centres (53a).
- Build fixes on the way: the open stem (16 non-manifold edges) was closed and its top cap was pushed 0.06 inside the
  cap shell. At first the stem top and the gill fan shared a centre vertex on the same plane (1 double, z-fight).
  Audit now clean: 128 tris, 0 ngons, 0 slivers, 0 doubles.

### Iteration 97a: A COIL SPRING: segments per turn, sweep frame, quad shape (97_coil_spring)
Helix tube: coil R 0.3, wire r 0.04, pitch 0.15 per turn, 5 turns. Sag = how far the chord's midpoint sits off the true
helix (px at 20 studs by 59a's rule).

| seg/turn | sag | px @ 20 st | sag / wire r | 6-sided wire tris | quad length:width |
|---|---|---|---|---|---|
| 6 | 0.040 | 5.6 | 100% | 372 | 7.5:1 |
| 8 | 0.023 | 3.2 | 57% | 492 | 5.6:1 |
| **12** | **0.010** | **1.4** | **26%** | **732** | 3.8:1 |
| 16 | 0.006 | 0.8 | 14% | 972 | 2.8:1 |
| 24 | 0.003 | 0.4 | 6% | 1452 | 1.9:1 |

- **Size the segments by the WIRE, not by the coil**: the coil's polygon corners are noticed only when the sag is a
  visible fraction of the wire's own thickness. At about 25% of the wire radius the wire hides them. Sag ≈ R·(π/n)²/2,
  so **n ≈ π·√(R / (2·0.25·r))** = 12.2 here. A thicker wire allows fewer segments.
- **Frenet is the right frame on a helix**: curvature is never 0, so it never flips (90a's problem came from straight
  runs). It is closed-form, so there is no drift. But it **twists 28.6° per turn against a rotation-minimising frame**,
  exactly 360·c/√(R²+c²) (measured −28.6, formula 28.6), which adds up to 143° over 5 turns. Harmless for a plain
  spring. A UV seam or a painted stripe would spiral, so use the RMF (or subtract the formula's twist) when the wire is
  textured.
- **Long quads are fine on a tube** (75a): 3.8:1 along the wire shades cleanly because the wire curves around its
  short axis. Don't add segments just to square the quads. Spend tris on segments per turn (the silhouette) first and
  on wire sides only at close range: 4 sides is enough for a background spring (488 tris at 12 seg/turn).
- Turn clearance: pitch 0.15 − wire diameter 0.08 = 0.07. A compressed spring (pitch < 2r) self-intersects. Clamp
  pitch ≥ 2r + a margin when animating compression by scaling Z.
- Audit: 732 tris (12 seg/turn, 6 sides, poked end caps), clean (0 ngons, 0 slivers, 0 non-manifold, 0 doubles).

### Iteration 98a: CHUNKY LOW-POLY ROCKS, convex hull vs displaced icosphere (98_hull_rocks)
Flat-shaded rocks on a 1 × 0.8 × 0.6 ellipsoid, 10 seeds per generator (means). "Coplanar pairs" = neighbouring tris
within 5° of each other, which shade as one facet.

| generator | tris | slivers <10° | worst angle (mean / any seed) | face area max/min | coplanar pairs |
|---|---|---|---|---|---|
| hull of 42 random surface points | 60.8 | 5.1 | 4.6° / 2.1° | **54** | 13.3 |
| **hull of 42 points with min spacing 0.42** | 59.8 | **1.1** | **12.1°** / 4.2° | **6.4** | 10.3 |
| random hull + limited dissolve 5° + beauty | 57.4 | 2.6 | 6.4° / 2.1° | 41 | 8.8 |
| icosphere (80 tris), vertices ±15% radially | 80.0 | 0 | 34.9° / 32.5° | 2.3 | 16.7 |

- **The quick random-point hull is a sliver factory**: two points that land close together on the surface make a
  needle triangle (5 per rock, worst 2°) and a 54:1 spread of facet sizes. The fix is in the points, not the mesh:
  **throw darts with a minimum spacing** (about 0.4 × the rock radius). That cuts slivers 5 → 1 and the facet spread
  54 → 6 at the same tri count.
- **Cleaning up afterwards doesn't fix it**: limited dissolve + beauty triangulation only merges near-coplanar
  facets. The needles come from close points, not flat regions, and survive (worst angle still 2.1°).
- **The displaced icosphere is perfectly clean** (no slivers, 35° worst angle), but every facet is the same size
  (2.3:1): it reads as a dented ball, not a rock. 17 of its 80 tris also fall near-coplanar under ±15% noise, so it
  has ~63 visible facets for 80 tris, against ~50 for 60 on the spaced hull. UNVERIFIED by eye (no render compared).
- Rule for prop rocks: **spaced-point convex hull** for chunky, varied facets at about 60 tris. The icosphere is for
  pebbles, where uniformity doesn't show.
- bmesh gotchas: `create_icosphere(subdivisions=1)` is the bare 20-tri icosahedron (80 tris needs subdivisions=2).
  `convex_hull` returns the same verts in both geom_interior and geom_unused, so de-duplicate them before deleting.
- Audit: spaced hull, seed 3: 60 tris, clean.

### Iteration 99a: A SPOKED WHEEL, floater spokes vs spokes bridged into the rim (99_spoked_wheel)
5 spokes. Rim: rectangular ring r 0.9–1.0, depth 0.2. Hub r 0.2. "Slivers" here = tris under 10° (the audit's own
threshold is lower: it reports 0 for the connected wheel).

| build | tris | shells | slivers <10° | worst angle | buried / hidden |
|---|---|---|---|---|---|
| floater: closed rim + hub + 5 box spokes pushed in | 260 | 7 | 40 | 5.4° | 20 end-cap tris + the rim/hub faces under them, intersecting |
| **connected: 20-side rim, 10-side hub, spokes bridged hole to hole** | **220** | **1** | 10 | 9.7° | none |

| rim sides | 12 | **15** | 16 | 18 | **20** | 24 |
|---|---|---|---|---|---|---|
| worst spoke offset from a rim quad centre | 12° | **0°** | 9° | 8° | **0°** | 6° |

- **Rim and hub side counts must be multiples of the spoke count**, and both rings must be PHASED so a quad centre
  faces each spoke. Vertices at 2π(i − ½)/S put quad i's centre at angle 2πi/S. Then each spoke is just "delete one
  rim quad + one hub quad, bridge the two 4-vertex holes": all quads, one closed shell, nothing buried.
- **The connected wheel is cheaper as well as cleaner**: 220 vs 260 tris. The floater wastes 20 tris on buried end
  caps, draws the rim and hub faces hidden under every spoke, and its 7 intersecting shells break baking (47a, 48a).
- **24 sides looks like the "rounder" choice, but it can't take 5 spokes** (6° off). For 5 spokes use 15 or 20, for 6
  spokes 12, 18 or 24. Pick the rim count from the spoke count first, then from 34a/54a's roundness rule.
- The connected spokes taper (0.125 wide at the hub, 0.31 at the rim) because each spoke is as wide as one ring
  segment. For parallel spokes, add an extra loop (inset) on the rim's inner face so a narrower quad faces the spoke.
  Same rule as 94a: the branch's size is set by the hole's edge loop.
- Rotational symmetry is a bonus: the connected wheel is 5 identical wedges, so its UVs can overlap per wedge
  (1/5 of the texture area). UNVERIFIED: no UVs built this round.
- Audit: 220 tris, 0 ngons, 0 non-manifold, 0 doubles, clean.

### Iteration 100a: UVs FOR ROUND, SYMMETRIC PARTS: overlapped wedges vs an unrolled strip (100_radial_uvs)
Each UV layout is scaled uniformly (best rotation, no stretch) to fill a 0–1 square. Density is relative to a unique
planar map of the whole shape: ×2 = twice the texels per metre.

| shape | layout | density | UV square used |
|---|---|---|---|
| disc | unique planar | ×1.00 | 79% |
| disc | overlap /2 (half disc) | ×1.17 (ideal √2 = 1.41) | 54% |
| disc | **overlap /4 (quadrant)** | **×2.00 (ideal 2.00)** | 79% |
| disc | overlap /5 | ×2.02 (ideal 2.24) | 64% |
| disc | overlap /8 | ×2.15 (ideal 2.83) | 46% |
| thin ring 0.9–1.0 | unique planar | ×1.00 | **15%** |
| thin ring | overlap /8 | ×3.42 | 22% |
| thin ring | **unrolled strip, 8 stacked rows** | ×2.50 | **93%** |
| thin ring | **unrolled /5, 3 rows** | **×5.02** | 75% |

- **Overlapping N wedges does NOT give √N.** A wedge packs badly into a square, and the thinner it is, the worse:
  /5 gains ×2.02 (not 2.24), /8 only ×2.15 (not 2.83). A half disc (/2) is the worst case, ×1.17, because a 2:1
  shape wastes half the square. **The quadrant (/4) is the sweet spot**: it fits a square exactly (×2.00, 79%).
  Beyond 4-fold, the extra overlap buys almost nothing.
- **Never planar-map a thin ring**: it covers 15% of the texture, the hole and corners are wasted. **Unroll it into a
  straight strip** and stack the strip in rows: 93% use, ×2.5 density from the same texture. Unrolled AND overlapped
  per spoke (/5): ×5.0. Stacking a strip into k rows adds k−1 seams, so overlap first (fewer rows needed: 3 instead of 8).
- Corrected by 101a: the ×2.5 / ×5.0 figures are for a FLAT annulus only. A real rim has side walls (the profile
  here is 0.6 m around, not 0.1), so it gains ×1.68 over planar. Planar still kills half its faces (101a).
- Applies to 99a's wheel: give the rim an unrolled strip, overlapped per spoke wedge (it is 5-fold symmetric), and
  the hub/coin face a quadrant if its design allows 4-fold symmetry.
- Not measured here: overlapping UVs break normal/AO baking (all wedges bake into the same pixels). The usual fix is
  to offset all but one copy by +1 UV unit for the bake (UNVERIFIED in this pipeline).
  Checked in 102a: wrong as stated. With identical wedges, an overlapped AO bake matches the offset bake to noise
  level (0.008). The offset only picks WHICH wedge's bake is kept; neither fixes wedges that sit in different
  surroundings.
- Audit: 20-sided coin, 80 tris, clean.

### Iteration 101a: 100a's rim plan built for real: unrolled, overlapped strip UVs on 99a's rim (101_rim_strip_uvs)
The rim from 99a (20 segments, r 0.9–1.0, depth 0.2: inner, top, outer and bottom walls, 80 quads), 5-fold
symmetric. v walks around the wall profile (0.6 m), u runs along the circumference, and the 5 spoke wedges share
one patch. Density = √(UV area / 3D area) per face.

| layout | dead faces (zero UV area) | density worst/best | layout size (m) | fitted density (/m, best k rows) |
|---|---|---|---|---|
| planar (top-down project) | **40 / 80** (every inner and outer wall) | 1.00 on the rest | 2.00 × 2.00 | 0.50 |
| strip, u = arc at the MID radius | 0 | 0.95 | 1.19 × 0.60 | 0.84 (×1.68) |
| **strip, u = arc at each vertex's own radius** | 0 | **0.99** | 1.26 × 0.60 | 0.83 |

- **A top-down planar map destroys every wall facing sideways**: half the rim's faces get zero UV area, so they
  stretch one texel row across the whole wall. That is worse than 100a's waste figure: it is a defect, not just
  inefficiency.
- **Using each vertex's own radius for u makes density exact** (0.99, the audit agrees: 0.99–1.01). It costs a
  slightly fanned strip (1.26 instead of 1.19 wide, since the outer edge is longer). The mid-radius strip is a clean
  rectangle but squeezes the outer wall and stretches the inner one by ±5%. For a rim this thin, ±5% is invisible,
  so either is fine. Use own-radius when the wall is thick (r0/r1 well below 0.9).
- **Correction to 100a**: its ×5 gain assumed a flat ring with no walls. With walls, the strip's height is the whole
  profile (0.6 here), so the real gain over planar is ×1.68, plus no dead faces. Corrected in 100a.
- The UV check reports 29,656 px of overlap: the 5 wedges, as intended. For baking, offset 4 of the 5 by +1 in u
  (UNVERIFIED here, no bake run). Checked in 102a: not needed for AO when the wedges' surroundings are identical. Exported in one row, scaled into 0–1: 45% fill. Stacking 2 rows would reach the
  fitted 0.84/m but adds a seam per wedge.
- Audit: 160 tris, clean.

### Iteration 102a: BAKING WITH OVERLAPPED UVs, measured (102_overlap_bake)
101a's rim (5 wedges sharing one UV patch), Cycles AO, 128×64 px, 32 samples. Three bakes: **overlap** (all 5
wedges in the patch), **offset** (wedges 2–5 moved +1 in u, so only wedge 1 bakes: the usual advice), **unique**
(each wedge in its own fifth, the true AO of every wedge). Values are AO in 0–1, averaged over the 7,656 covered
texels.

| scene | overlap vs offset: mean / worst diff | true difference between wedges (unique, wedge k vs 1) |
|---|---|---|
| rim alone (symmetric surroundings) | **0.008** / 0.10 | 0.008 (= sample noise) |
| a box next to wedge 1 | **0.120 / 1.00** | **0.119** for every k |

- **With identical wedges, the overlapped bake is fine**: it matches the offset bake to sample noise (0.008, the same
  as two separate wedges differ by noise). The "+1 offset before baking" advice isn't needed for AO in that case.
  Corrected in 100a/101a.
- **With asymmetric surroundings, every shared patch is wrong, and the offset doesn't fix it.** The box changes
  wedge 1's true AO by 0.12 on average, by up to the full range on single texels. The overlapped bake keeps whichever
  wedge wrote last (worst diff 1.0: texels flip between lit and occluded). The offset bake keeps wedge 1's shadow and
  stamps it on all 5. Both are wrong for 4 of the 5 wedges by the same 0.12. Sharing a patch means **one bake for N
  places, so it can only be right if all N places look the same.**
- Rule: **bake shared/overlapped parts in isolation** (or with only symmetric neighbours). Put
  location-specific shading (contact shadows from a neighbouring prop, ground AO) somewhere that isn't shared: a
  second UV set, vertex colour, or the scene's lighting. Offset the copies only to control which wedge wins, not to
  fix anything.
- Cycles bake headless: needs an image texture node set ACTIVE in the object's material, the object selected and
  active, `bpy.ops.object.bake(type="AO")`. An alpha-0 initial image gives a free coverage mask.
- Audit: 160 tris, clean.

### Iteration 103a: VERTEX-COLOUR GRADIENTS NEED EDGE LOOPS, and where to put them (103_vcol_gradient)
A 2 m, 8-sided pillar with fake ground AO by vertex colour: c(h) = 1 − 0.6·e^(−h/0.2). The GPU interpolates colour
linearly between loops, so the drawn ramp is a polyline. Error is counted in 8-bit levels (2–3 levels starts to show
as banding or kinks).

| segments | uniform loops: worst error | adaptive loops: worst error |
|---|---|---|
| 2 | 73 levels | 24 |
| 4 | 41 | 5.8 |
| **6** | 25 | **2.5** |
| 8 | 17 | 1.4 |
| 12 | 8.9 | 0.6 |
| 16 | 5.5 | 0.3 |

| target | uniform | adaptive | pillar tris (uniform vs adaptive) |
|---|---|---|---|
| ≤ 3 levels | 23 segments | **6** | 384 vs **112** |
| ≤ 1 level | 42 | 10 | 688 vs 176 |

- **A vertex-colour gradient is only as smooth as its loops**: with uniform spacing, a simple AO fade needs 23 rings to
  hide banding. A pillar's silhouette needs zero rings, so every one of those tris exists for the colour.
- **Place loops where the colour CURVES, not evenly**: linear interpolation error ≈ spacing²/8·|c″|, so spacing
  ∝ 1/√|c″| equalises it. For an exponential AO fade, the loops crowd at the floor and spread upward (0, 0.07, 0.16,
  0.27, 0.43, 0.70, 2.00 m: each gap ~1.5× the last). **Six adaptive loops beat 23 uniform ones: 3.8× fewer tris.**
- Where colour is linear (c″ = 0), one segment is exact. The long top span (0.70 → 2.00 m) costs nothing.
- If the gradient needs more than ~10 loops even when adaptive, bake it to a texture instead (a 1×64 px ramp on a
  UV strip costs no geometry). UNVERIFIED in Roblox: I haven't checked whether a MeshPart import keeps vertex colours
  at all. Test that before relying on vertex AO in a Roblox asset.
- Audit: 6 adaptive loops, 112 tris, colours written, clean.

### Iteration 104a: A STAIRCASE: boxes vs extruded profile vs side columns (104_staircase)
10 steps (tread 0.3, rise 0.18, width 1.0). A T-junction is a vertex lying inside an edge it isn't part of (87a:
a crack risk).

| build | tris | shells | slivers <10° | worst angle | T-junctions | hidden |
|---|---|---|---|---|---|---|
| one box per step (kitbash) | 120 | 10 | 4 | 9.5° | 18 | 18 touching coplanar faces, z-fight |
| extruded zig-zag profile, side = 1 concave n-gon | **84** | 1 | **26** | **2.6°** | 0 | none |
| side split into one quad per column | 102 | 1 | 4 | 9.5° | **18** | none |
| **side columns including the riser corner (pentagons → tris)** | 120 | 1 | **0** | **10.2°** | **0** | none |

- **The concave side n-gon is the cheapest, and the worst-shaded**: the GPU still has to triangulate the zig-zag, and
  beauty and ear-clip both produce the same 26 needle triangles (2.6°), long fans running from the bottom corners
  up the steps. Cheap tri counts from big n-gons are an illusion.
- **One quad per column (102 tris) hides 18 T-junctions**: each riser's bottom corner sits on the next column's edge
  without being a vertex of it. Same defect as stacking boxes, minus the hidden faces.
- **The clean build makes each column a pentagon that includes that corner** (triangulated for export): 120 tris,
  one shell, 0 slivers, 0 T-junctions. Same count as the boxes, but with no hidden faces, no z-fighting and no
  cracks. Good topology isn't always fewer tris. It is the same tris without defects.
- The audit flags the pentagons as ngons, so they're triangulated before export.
- For gameplay, Roblox stairs usually get an invisible ramp collision proxy (65a); the mesh topology above is for how
  they look.
- Audit: 120 tris, 0 ngons after the export triangulation, clean.

### Iteration 105a: A GRATE / GRILLE, crossing boxes vs welded lattice vs dissolved vs alpha card (105_grate)
4x4 holes in a 2 m panel, bars 0.1 wide, 0.05 thick (all measured in build.py, audit object = welded lattice, clean, 460/460).

| Build | Tris | Problem measured |
|---|---|---|
| A crossing boxes, same thickness | 120 | 50 coplanar squares (0.50 m2) z-fight at the crossings, 0.50 m2 of walls hidden inside the other bar |
| B boxes, Y bars stacked ON TOP | 120 | none visible: 0.25 m2 contact faces never seen; panel 0.10 thick |
| C welded lattice slab (quads) | 460 | 3.8x the tris of B; side walls 0.05 x 0.375 give a 7.6 deg triangle corner |
| D = C + limited dissolve + beauty tri | 372 | worst angle 0.6 deg, 202 corners under 10 deg, tri areas differ 40x: slivers everywhere |
| E alpha card | 2 | 56% of the drawn area is holes (wasted fill); 2 texels/bar needs only a 40 px texture |

- **Lesson 1: for bars that cross, build separate boxes and STACK one direction on top.** Same-thickness crossing boxes always z-fight (their tops are the same plane) and bury walls inside each other; offsetting one set by its own thickness fixes both at zero tri cost. This is also how real grates are welded.
- **Lesson 2: a welded slab is only worth it when it must be ONE closed solid** (a cast iron drain with a flush top). It costs 3.8x here because every hole adds four walls and the lattice splits the faces between holes.
- **Lesson 3: don't limited-dissolve a face with holes.** A face with V verts and H holes triangulates to V + 2H - 2 tris (front 98 vs 130 lattice), but the solver joins holes with long thin bridges: 0.6 deg slivers. Keep the lattice quads (or the boxes).
- **Lesson 4 (thin rule 59a): the bar is 2.3 px at 120 studs**, so geometry holds up close and an alpha card is a fine far LOD (2 tris, tiny texture), not the main mesh: 56% of its fill is holes.

### Iteration 106a: SWORD BLADE CROSS-SECTION and the moving highlight (106_blade_section)
The blade is rolled from -20 to +20 deg against a fixed mirror-like light (lit where the normal is within 2 deg). Dead =
share of roll angles with nothing lit. Pop = biggest jump in lit width between 0.5 deg steps. Travel = how far the
highlight centre slides across the width. Tris are for a straight blade with ONE length segment, tip fan and strip
cap: 4·ring − 2. Audit object: lenticular 4, 0.06 x 0.009 x 0.92 m, 30 tris, clean.

| Section | Ring | GPU verts/section | Tris | Dead | Pop | Travel |
|---|---|---|---|---|---|---|
| diamond, flat | 4 | 8 | 14 | 80% | 0.50 | 0.50 |
| hexagonal (flat centre), flat | 6 | 12 | 22 | 72% | 0.35 | 0.65 |
| lenticular 4, flat | 8 | 16 | 30 | 60% | 0.25 | 0.75 |
| lenticular 8, flat | 16 | 32 | 62 | 21% | 0.13 | 0.87 |
| **lenticular 2, smooth** | 4 | **6** | **14** | **5%** | **0.02** | **1.00** |
| lenticular 4, smooth | 8 | 10 | 30 | 5% | 0.02 | 1.00 |

- **Lesson 1: a flat-faceted blade "blinks".** Each facet has one normal, so the highlight switches the whole facet on
  at one roll angle and off at the next (pop = the full facet width). The diamond is dull 80% of the time.
- **Lesson 2: smooth shading with SHARP cutting edges gives the sliding highlight for free.** Lenticular 2 smooth costs
  the same 14 tris as the diamond, uses FEWER GPU verts (6 vs 8: flat facets split every vertex), and the highlight
  sweeps the full width with no pops. More segments (4, 8) only round the silhouette; the shading is already right at 2.
- **Lesson 3: one length segment for a straight blade.** Length loops buy nothing unless the blade curves or bends.
- **Mark the cutting edges sharp** (split normals). Otherwise the edge vertices average the top and bottom normals and
  point sideways, which dulls the edge. UNVERIFIED in Roblox: whether a MeshPart keeps those split normals exactly
  (52a counted them as split verts in Blender only).
- Dead 5% is the sweep going past the edge normal (±17° for this 0.15/1 thickness). A thicker section widens the
  angle range in which it catches light.

### Iteration 107a: SELECTIVE BEVEL, bevel only the edges a player sees (107_selective_bevel)
A 1 m crate on the floor against a wall: its 4 bottom edges and 4 back edges (7 distinct edges) are never seen. Offset
0.04. "Wasted" = bevel tris on hidden edges. GPU verts assume flat big faces and smooth bevels.

| Option | Edges | Tris | Wasted | GPU verts | Worst angle |
|---|---|---|---|---|---|
| no bevel | 0 | 12 | 0 | 24 | 45 |
| all, 1 seg | 12 | 44 | 20 | 48 | 3.5 |
| visible, 1 seg | 5 | 28 | 0 | 42 | 2.4 |
| all, 2 seg | 12 | 108 | **64** | 80 | 1.9 |
| no bottom, 2 seg | 8 | 76 | 24 | 72 | 1.8 |
| **visible, 2 seg** | 5 | **52** | 0 | 58 | 1.8 |
| visible, 2 seg, floor + wall faces deleted | 5 | 40 | 0 | 42 | 1.8 |

- **Lesson 1: bevelling everything wastes most of it.** 64 of the 96 bevel tris on an all-edges crate sit against the
  floor or wall. Bevelling only the 5 visible edges halves the mesh (108 → 52) with the same look in place.
- **Lesson 2: where a bevel ENDS at an unbevelled edge, its segment verts land on the neighbouring face as collinear
  points.** That face becomes an 8-gon, and any triangulation of it has slivers (4 under 5°, on the bottom and back
  faces here; the probe found none on the visible faces). Only the hidden faces got them because that is where the
  bevels stop. So make the bevels END on faces nobody sees.
- **The 1.8° worst angle on every bevelled option is the long bevel strip itself** (0.03 x 1 m quads): 75a showed those
  need no cuts. It is not a defect.
- **Deleting the never-seen floor/wall faces** removes the slivers and 12 more tris (40) but leaves open borders
  (audit: nonmanifold 15, clean false), so do it on the RENDER mesh of a prop that never moves only, as 67a/hidden-faces
  says. Collision stays a simple box. A prop that can be picked up or moved keeps all 6 faces and bevels all edges
  that can ever be seen.
- Audit object = the deleted-faces version (40 tris, budget 80); not clean by design for the reason above.

### Iteration 108a: SHADING A BEVELLED CYLINDER (108_cylinder_shading; 57a was a box)
16-sided can, r 0.5, h 1, bevel 0.04 on the two rim loops, caps poked (a fan to a centre vertex). The interpolated
normal is compared with the ideal: radial on the side (the band within B of the rim excluded), straight up/down on the
caps. Each cell gives the area off by more than 2°, then the worst angle.
CORRECTED in place (found in 109a): the first run's rim selection also caught the 16 vertical side edges (both ends at
|z| = H/2), so every "bevel" row bevelled the verticals too (192/448 tris). The rows below are the re-run with only the
rims bevelled.

| Build | Tris | GPU verts | Side | Cap |
|---|---|---|---|---|
| all smooth | 64 | 34 | 86%, 34° | 98%, 48° |
| all flat | 64 | 98 | 89%, 11° (faceted) | 0 |
| **smooth + both rim loops marked sharp** | **64** | **66** | **0** | **0** |
| bevel 1, smooth | 128 | 66 | 89%, 22° | 98%, 25° |
| bevel 1, weighted normals | 128 | 66 | 22%, 2.4° | 93%, 8.7° |
| bevel 2, smooth | 192 | 98 | 89%, 11° | 93%, 12° |
| bevel 2, weighted normals | 192 | 98 | 0 (0.7°) | 42%, 2.7° |
| support loops on the side, smooth | 128 | 66 | 0 | 98%, 48° |

- **Lesson 1: on a cylinder, two sharp rim loops are the whole fix.** The side stays round, the caps stay flat, and it
  costs 0 tris and 32 extra GPU verts (the rim splits). A plain smooth bevel bends BOTH the side and the cap.
- **Lesson 2: weighted normals fix the side but fail on a FANNED cap, unlike 57a's box.** They weight each face by AREA,
  and a poked cap is 16 thin slices, each no bigger than the bevel quads beside it, so the rim normals still tilt (8.7° at
  bevel 1). Confirmed in 109a: an ngon cap fixes it.
- **Lesson 3: side support loops fix the side, not the cap** (48°): a support loop only helps the faces it borders.
- Audit object: bevel1_weighted, 128 tris, clean.


### Iteration 109a: A ROUNDED-RIM CAN, bevel + sharp edges vs ngon cap + weighted normals (109_can_rim; answers 108a)
Same can and measure as 108a. This run found 108a's rim-selection bug: an edge whose two ends are both at |z| = H/2 is
not necessarily a rim edge (the vertical side edges are too). Select a rim by "both ends at the SAME z". 108a corrected.

| Build | Tris | GPU verts | Side | Cap |
|---|---|---|---|---|
| bevel 1, smooth (ref) | 128 | 66 | 89%, 22° | 98%, 25° |
| bevel 1, sharp at cap edge only | 128 | 98 | 89%, 22° | 0 |
| **bevel 1, sharp at BOTH bevel edges** | 128 | 130 | **0** | **0** |
| bevel 2, sharp at cap edge | 192 | 130 | 89%, 11° | 0 |
| bevel 3, sharp at cap edge | 256 | 162 | 67%, 7.7° | 0 |
| **bevel 1, ngon caps, weighted** | **124** | **64** | 22%, 2.4° | **0 (1.3°)** |
| **bevel 2, ngon caps, weighted** | 188 | 96 | **0 (0.7°)** | **0 (0.4°)** |
| bevel 1, poked caps, weighted (ref) | 128 | 66 | 22%, 2.4° | 93%, 8.7° |

- **Two ways to a correct rounded-rim can:**
  1. Bevel 1 with BOTH bevel edges sharp: perfect, 128 tris, but 130 GPU verts (every rim vertex splits three ways). The
     bevel band shades on its own, which suits a hard metal rim.
  2. **Bevel 2 + ngon caps + weighted normals:** under 1° everywhere, 188 tris, 96 GPU verts, and the bevel shades as one
     soft roll. This is the soft, rounded look. Bevel 1 with an ngon cap is cheaper (124 / 64) with 2.4° on the side.
- **Sharp at the cap edge alone is not enough.** The side still bends into the bevel (22°), and more segments only
  shrink it slowly (11°, 7.7°). The side needs its own sharp edge or weighted normals.
- **108a lesson 2 confirmed: weighted normals need a big cap face.** The same bevel 1 goes from a cap off by 8.7° (poked)
  to 1.3° (ngon). Poke the cap AFTER the weighted-normal pass if a centre vertex is wanted. Custom normals survive the
  triangulation; Roblox keeping them is UNVERIFIED (as 106a).
- **Plain "sharp rims" (108a, 64 tris) stays the cheapest correct can.** Bevel only when the rounded rim must show in
  the silhouette or catch a highlight.
- Audit object: bevel1_sharpcap, 128 tris, clean.

### Iteration 110a: WHICH SUBDIVISION LEVEL TO SHIP? (110_subdiv_level)
A cushion: box 1 x 1 x 0.3 under Catmull-Clark, plain ("puffy") and with support loops 0.05 in from every edge
("firm"). The reference is level 5. Error = distance between the game mesh and the reference, both ways, as % of the
1.0 size. "L3 → dec" = level 3 decimated (collapse) to the same tri count as L1/L2.

| Shape | Mesh | Tris | Max err | Mean err | Worst angle |
|---|---|---|---|---|---|
| puffy | L1 | 48 | 3.88% | 2.01% | 19.3 |
| puffy | **L2** | 192 | 1.31% | 0.54% | 18.0 |
| puffy | L3 | 768 | 0.39% | 0.12% | 16.6 |
| puffy | L3 → dec to 48 | 48 | 3.42% | 1.01% | 14.3 |
| puffy | L3 → dec to 192 | 192 | **0.89%** | **0.30%** | 11.6 |
| firm | L1 | 432 | 0.47% | 0.12% | 3.6 |
| firm | L2 | 1728 | 0.13% | 0.03% | 2.8 |
| firm | L3 → dec to 432 | 432 | 0.11% | 0.02% | **0.4** |

- **Each level costs 4× the tris and cuts the error about 3.3×.** Pick the level from the error you can see: 40a's
  rule (px = studs·780/dist). A 1-stud cushion at 20 studs is 39 px wide, so 1.3% (L2) is 0.5 px: L2 is enough.
  L1's 3.9% (1.5 px) shows as a lumpy, faceted silhouette.
- **Decimating a higher level beats the native level at the same count** (puffy 192 tris: 0.89% vs 1.31% max, mean
  halved), because collapse puts verts where the curvature is. **It costs topology:** worst angle 18 → 11.6°, and on the
  firm shape 0.4° slivers. The game-ready rules (quads, flow) favour the native level. Decimate only for static props
  that never deform or get edited.
- **Support loops are expensive under subdivision:** they make 9× the faces at every level (firm L1 = 432 vs 48). A firm
  shape is cheaper as a low-poly bevel with normals (57a/109a) than as a subdivided cage.
- **Catmull-Clark SHRINKS the cage:** the 1 m puffy box came out 0.84 m (the audit's size). Model the cage about 19%
  oversize, or check the final size against the brief.
- Audit object: puffy L2, 192 tris, clean, smooth-shaded quads.

### Iteration 111a: HITTING THE BRIEF SIZE UNDER SUBDIVISION: oversized cage vs edge crease (111_subdiv_crease)
110a's cushion (cage 1 x 1 x 0.3, level 2, 192 tris in every case). Flat top = share of the top's area within 5° of
up: how firm it reads.

| Cage | Result size | Flat top |
|---|---|---|
| plain 1 x 0.3 | 0.840 x 0.252 | 19% |
| oversized ×1/0.84 (1.19) | 0.999 x 0.300 | 19% |
| crease 0.3 | 0.984 x 0.295 | 25% |
| crease 0.6 / 0.8 | 1.000 x 0.300 | 93% |
| crease 1.0 | 1.000 x 0.300 | 100% (a plain box) |
| crease 0.3, cage fitted 1.016 x 0.305 | 1.000 x 0.300 | 25% |

- **Lesson 1: oversizing the cage hits the size and keeps the shape.** The shrink is uniform for this box (0.84 on
  both axes), so scale the cage by 1/0.84 = 1.19 for a puffy result at the exact brief size. The factor depends on the
  shape: measure it once (subdivide, read the bounding box, divide) rather than reusing 1.19.
- **Lesson 2: crease is a size AND firmness dial, and it is steep.** 0.3 barely changes the shape (25% flat, 1.6%
  shrink). 0.6 is already almost a hard box (93% flat) at level 2. For a firm cushion, use crease 0.2–0.4 plus a slightly
  fitted cage (1.016 here). Past 0.5 the subdivision does nothing useful: ship the low box with bevels instead (57a).
  How Blender maps crease to subdivision levels is UNVERIFIED (the jump sits between 0.3 and 0.6 at level 2), so measure
  per level.
- **Crease costs nothing:** same 192 tris and the same quad topology as plain, versus 110a's support loops (9×). It is
  the cheap firmness control for subdivided props. Apply the modifier before export: the crease only exists inside
  Blender.
- Audit object: crease 0.3 with the fitted cage, subdivision applied, exactly 1.000 x 1.000 x 0.300, 192 tris, clean.

### Iteration 112a: SOLIDIFY ON CURVED AND FOLDED SHELLS (112_solidify)
Thickness 0.05 given to a gentle shield cap (R 2), a tight 90° bend (inner radius 0.08), a saddle, and a folded ridge
(the two halves 100° apart). Thickness = nearest distance from each vertex of one side to the other side, as a ratio of
0.05. Sides were split by distance to the original surface; the first run's split by face order was wrong for Complex
mode (gave 0–9.6×) and was fixed before these numbers.

| Shape | Simple | Simple + Even | Complex |
|---|---|---|---|
| cap, bend, saddle | 1.00 | 1.00 | 1.00 |
| **ridge (fold)** | **0.86–1.00** (thin at the fold) | 1.00–1.17 | 1.00–1.17 |

Tris: cap/saddle 320, bend 256, ridge 176. All closed (0 non-manifold), no self-overlap, inward or outward.

- **Smooth curvature never needs Even thickness.** On the cap, tight bend and saddle every option gave exactly 1.00. The
  vertex normal already points straight through a smooth surface.
- **A sharp FOLD does.** Plain Simple thins the wall to cos(half the fold's bend) = 0.86 at the crease, which shows as a
  pinched edge on armour ridges and folded plates. Even thickness (or Complex) keeps the faces at full thickness by
  pushing the fold vertex 1/cos further (the 1.17).
- **Complex mode gave the same result as Simple + Even** on all four shapes, at the same tri count. Keep Simple + Even
  (faster, predictable topology) unless the surface has non-manifold edges (T-junctions of fins), which is what Complex
  is for.
- **Offset direction didn't matter here because the thickness (0.05) is smaller than the tightest radius (0.08).**
  Inward on a bend whose radius is smaller than the thickness crosses itself: measured in 113a (inward breaks at
  T ≥ R, outward never does).
- Audit object: shield cap, Simple + Even, applied: 320 tris, clean.

### Iteration 113a: SOLIDIFY A TIGHT BEND THICKER THAN ITS RADIUS (113_solidify_tight; answers 112a)
A 90° bend of radius R 0.08, solidified with T = 0.62R to 2.5R. Offset −1 grows the shell toward the bend's axis
(the concave side); +1 grows it away (the convex side). Volume is compared with the ideal annulus sector. "Past the
axis" = offset verts that went through the bend's centre line.

| T / R | toward the axis (Simple even = Complex) | away from the axis |
|---|---|---|
| 0.62 | thickness 1.00, volume +4%, 0 past | 1.00, −2% |
| 1.00 | 1.00, +8%, **65 verts collapsed onto the axis** | 1.00, −3% |
| 1.50 | **0.78–0.95 thick, volume −25%**, 65 past | 1.00, −4% |
| 2.50 | 0.76–0.95, **volume NEGATIVE (−123%): inside-out** | 1.00, −5% |

- **Rule (measured): toward the concave side, solidify breaks at T ≥ R.** At T = R the inner wall collapses into a
  line along the axis (a degenerate edge of zero-area faces). Past it the wall passes through the axis, thins, and at
  2.5R the solid turns inside out (negative volume, so the normals face inward). **Complex mode does NOT fix it:**
  identical numbers.
- **Away from the axis (convex side) never fails:** full thickness and volume within 5% at every T.
- **So for curled plates, pauldron rims and pipe elbows:** put the thickness on the outside of the curve, or keep
  T < 0.6R (the +4% at 0.62 is the first sign: the inner corners already overlap slightly).
- Note: this run's BVH "crossings" count stayed 0 even for the inside-out case, because the side split by distance to the
  original surface breaks once the shell passes the axis. Volume (signed) is the reliable check for a folded solid.
- Audit object: the bend solidified outward at T = 1.5R: 256 tris, closed, clean.

### Iteration 114a: UNWRAPPING A CONE FRUSTUM: unrolled sector vs rectangle strip (114_cone_uv)
Frustum r 0.5 → 0.25, height 0.6, 16 sides. It unrolls exactly onto an annular sector: outer r 1.30, inner 0.65,
138°. Aniso = worst ratio of a face's two UV scale directions (1 = no squash). Island fill = island area / its own
bounding box (computed analytically). The square-fit fill printed by build.py only describes a lone island in a 0–1
square.

| UV layout | Aniso | Island fill | Island aspect | Seams |
|---|---|---|---|---|
| **unrolled sector, 1 piece** | **1.01** | 59% | 2.3 : 1 | 1 |
| unrolled sector in 2 pieces | 1.01 | 68% | 1.9 : 1 | 2 |
| unrolled sector in 4 pieces | 1.01 | 73% | 1.1 : 1 | 4 |
| rectangle strip, bottom width | 2.01 | 100% | 4.8 : 1 | 1 |
| rectangle strip, mid width | 2.00 | 100% | 3.6 : 1 | 1 |

- **A rectangle strip squashes the texture 2× (= r1 / r2) from one end to the other.** Fine for plain colour or
  vertical stripes. Bad for text, rivets, decals or anything round, which become ovals at the narrow end.
- **The unrolled sector is distortion-free** at 59% fill, and splitting it raises the fill (68% at 2 pieces, 73% at
  4) for one extra seam each. Split at places the player won't see (back of a lamp, under a strap).
- **Which to use: aniso = r1 / r2.** Under about 1.3 (a gentle taper), use the strip: the squash is invisible and it
  packs perfectly. Over 1.5, unroll into sector pieces.
- This run's first try had a seam-closing bug (the last face's UVs wrapped back to column 0: aniso 12–30) and
  overlapping half-sectors (19,688 px overlap flagged by model_check). Both were fixed. The audit object is the 2-piece
  sector (32 tris, 0 overlap, density 1.00). It is an OPEN shade (no caps), hence nonmanifold 32 and clean false, by
  design. A real shade would get Solidify outward (113a).

### Iteration 115a: A CAPSULE, hemisphere rings vs cylinder sides (115_capsule)
Capsule r 0.5, cylinder 1.0; n sides, m rings per hemisphere, pole fans, smooth. Worst error = deepest true-surface point from the mesh (dense samples, BVH).

| n | side err (×r) | cap err ×r at m1 / m2 / m3 / m4 / m6 / m8 | worst angle |
|---|---|---|---|
| 8  | 0.076 | 0.321 / 0.137 / 0.103 / 0.091 (balanced m4) | 20.9° |
| 12 | 0.034 | 0.305 / 0.103 / 0.065 / 0.051 / 0.042 (balanced m6) | 14.5° |
| 16 | 0.019 | 0.300 / 0.091 / 0.051 / 0.037 / 0.027 / 0.024 (balanced m8) | 11.0° |
| 24 | 0.009 | 0.296 / 0.083 / 0.042 / 0.027 / 0.017 / 0.013 | 7.4° |

Tris = 4·n·m (n16 m4 = 256). Audit object Capsule_16x4: 256 tris, clean.
Lessons:
- Side error depends only on n (∝ 1/n²); cap error depends mostly on m, and at m1 the cap is ~0.30r off whatever n is: never m1.
- The cap matches the side's silhouette only at m ≈ n/2, which doubles the tris. Returns fall fast after m ≈ n/4 (n16: m2→m4 halves the error, m4→m8 only −37%).
- Game default: m ≈ n/4 (n16 m4, 256 tris) when the ends are seen less than the side; m ≈ n/2 only for a capsule seen end-on (a pill, a bullet nose).
- Pole fan worst angle = 360/n/2-ish (20.9° at n8 → 7.4° at n24): fine for a smooth-shaded small prop, but for a big cap end it is the thing to watch.

### Iteration 116a: A TORUS, ring segments vs tube segments (116_torus_balance)
Torus R 1 (ring), tube r 0.1 / 0.25 / 0.5; N ring segments × n tube segments (6×5 grid, tris = 2Nn). Worst error =
deepest true-surface point from the mesh. Prediction from the chord errors: balanced at N/n ≈ sqrt((R + r)/r).

| tube r | predicted N/n | best N/n at each budget (64…1536 tris) | example best |
|---|---|---|---|
| 0.10 (thin ring, handle) | 3.3 | 2–4, mostly 3–4 when the budget allows | 384: N24 n8 err 0.016 |
| 0.25 | 2.2 | 2–3 | 384: N24 n8 err 0.029; 256: N16 n8 0.041 |
| 0.50 (fat tyre, donut) | 1.7 | 1–2 | 384: N16 n12 err 0.044 |

Lessons:
- The prediction holds: give the RING more segments than the tube, by sqrt((R + r)/r). A thin handle wants ~3–4×, a donut
  ~1.5×. The default "N = 2n" is only right for r ≈ R/4.
- Off-balance costs: r 0.25 at 288 tris N24 n6 (ratio 4) is worse than 256 tris N16 n8 (ratio 2), i.e. more tris for
  more error.
- Absolute error is not the whole story: a thin tube's silhouette error matters RELATIVE to r (err/r), so for a thin
  ring seen up close keep n ≥ 6 even if the ratio says fewer.
- Audit object Torus_24x8: 384 tris, clean, all quads (a torus has no poles, so no fans).

### Iteration 117a: A ROUNDED BOX, bevel segments vs error (117_rounded_box)
Cube 1×1×1, every edge bevelled r 0.1 (bmesh bevel, profile 0.5), s segments. Error = worst |SDF| of the true rounded box
at face centres and edge midpoints (vertices sit exactly on it, 0.00000).

| s | tris | worst gap (×r) | edge-arc prediction r(1 − cos(π/4s)) | corner |
|---|---|---|---|---|
| 1 | 44 | 0.423 | 0.293 | triangle, no poles |
| 2 | 108 | 0.125 | 0.076 | 8 three-poles |
| 3 | 188 | 0.066 | 0.034 | central triangle, no poles |
| 4 | 300 | 0.040 | 0.019 | 8 three-poles |
| 6 | 588 | 0.018 | 0.009 | 8 three-poles |
| 8 | 972 | 0.010 | 0.005 | 8 three-poles |

Lessons:
- Error falls ~1/s², tris grow ~s² (12 edges × s strips + 8 corner patches): s2 → s4 is 2.8× the tris for 3× less error.
- The worst gap is ~1.5–2× the edge-arc formula: it is at the CORNER patch (a sphere octant made of a few faces), not
  the edges. Judge a rounded box's segment count from its corners.
- Corner topology: odd s ends in one triangle at the corner, even s in a 3-pole (all quads). Both are clean and
  hide well on a sphere-like patch; neither is a problem for game use.
- Game picks: s1 (a chamfer, 44 tris) is 42% of r off: fine when r is tiny on screen (a crate edge). s2 (108) for props
  where the rounding reads. s3–4 only when the rounding is the silhouette (a phone, a pillow block). Note s3 (188) beats
  the 300 of s4 by only 0.026r.
- Audit object RoundBox_s3: 188 tris, clean.

### Iteration 118a: MIRROR SEAM, centre verts off the axis vs merge threshold (118_mirror_seam)
Half head (12×8 UV sphere half, 168 tris mirrored), centre-line verts nudged off x = 0 by up to eps (only + side, or ±),
Mirror modifier on X with merge, threshold T. Measured on the evaluated mesh.

| eps | T 0.001 (default) | T 0.01 |
|---|---|---|
| 0 / 0.0004 | merged: 86 verts, 0 open edges | merged |
| 0.002 | **NOT merged**: 92–96 verts, 22–28 open edges, 6–10 near-doubles, centre 0.001 off | merged |
| 0.006 | **NOT merged**: 97 verts, 28–30 open edges, 11 near-doubles, a 0.006 slot down the middle | merged |
| 0.006, centre snapped to x = 0 first | merged, clean | — |

Lessons:
- A mirror merges a centre vert only if the gap to its own reflection (2·|x|) is under T. With the default 0.001, a
  centre vert just 0.0005 off the axis leaves the seam OPEN: holes down the middle of the model, invisible in a
  smooth-shaded viewport, and the audit's nonmanifold count catches them.
- Verts that went PAST the centre (negative x) also merge when 2·|x| < T, but beyond that they overlap the other half
  (z-fighting fin) instead of leaving a gap.
- Fix, in order: snap every centre vert to x = 0 (Mirror Clipping on while modelling, or a script) and keep T small.
  Raising T to 0.01 also sealed every case here, but a big T will weld real nearby verts on small details near the
  centre (UNVERIFIED here, no such detail in this test).
- Always audit the APPLIED mirror (open edges, doubles), never only the half.
- Audit object Head_mirrored (snapped, T 0.001, applied): 168 tris, clean.

### Iteration 119a: SWEEPING A TUBE along a 3D path, which frame orients the rings (119_sweep_frames)
Hook path: flat run → near-vertical rise → curl over the top (a horn/cable/tentacle). 8 sides, 40 rings, r 0.08.
Three ways to orient each ring; "roll jump" = how far a ring turns about the path vs the previous ring carried along.

| frame | degenerate rings | worst roll jump (mean) | worst quad skew |
|---|---|---|---|
| fixed up-vector (world Z) | 0 (path never exactly vertical) | **60.5°** (5.5) | **55.8°** |
| Frenet (curvature normal) | **10** (straight run has no curvature) | 180° flips | broken |
| parallel transport | 0 | **0.0°** (0.0) | 6.5° (only the path's own bend) |

Lessons:
- A fixed up-vector frame spins the rings as the path passes near vertical: a 60° twist in one segment pinches the
  quads (56° skew) and shows as a twisted, narrowed neck. Exactly vertical, it has no answer at all.
- Frenet frames are undefined on straight runs and flip 180° at inflections: never for modelling.
- Parallel transport (carry the previous ring's normal along by the tangent's rotation) = zero twist, quads only
  skew by the bend itself. Blender curves: Twist Method "Minimum". For a closed loop, spread the leftover end
  mismatch evenly along the length (not tested here, open path).
- Open sweep ends are nonmanifold (16 edges here): cap them (triangle fan, 8 tris each) before the audit.
- Audit object Hook_PT: 640 tris, clean.

### Iteration 120a: CLOSED SWEEP, the twist that does not come back (120_closed_sweep)
Parallel-transport tube (119) around closed paths, 8 sides × 100 rings. On a closed non-planar path the carried
normal returns rotated (holonomy); joining the last ring to the first then shears the seam quads.

| path | holonomy | no fix: worst / seam skew | spread evenly | spread + re-index seam |
|---|---|---|---|---|
| flat circle | 0° | 1.7 / 1.7 | same | same |
| saddle ring (symmetric) | 0° | 4.0 / 4.0 | same | same |
| trefoil knot | **−127.6°** | **43.6 / 43.6** | 7.7 / 3.4 | **5.6 / 2.2** |

Lessons:
- Flat and symmetric loops close by themselves; a knot or any twisted 3D loop can leave a big mismatch (here 128°),
  all dumped into ONE row of quads: a visible pinched band.
- Fix 1: rotate ring i back by mismatch·i/K (spread). The seam is gone; every ring takes 1.3°.
- Fix 2 (best): first absorb whole steps of 360/n by connecting the seam ring to vertex j + steps (here 3 × 45° = 135°),
  then spread only the remainder (+7.4°). Less total twist added, so UVs along the tube stay straighter.
- Blender curves do the spread for you only with Twist Method "Minimum" + smoothing; check the seam on knots anyway.
- Audit object Trefoil (re-indexed): 1600 tris, clean.

### Iteration 121a: UVs on a swept tube, index vs arc length (121_sweep_uv)
Rope 2.34 long, r 0.06 (circumference 0.377), 8 × 33 rings on a path whose parameter is slow at the ends: ring gaps
range 0.006 → 0.132 (22×). U = around (0..1); V along the length three ways. Texel aspect 1 = square.

| V by | texel aspect min / max | spread | V range |
|---|---|---|---|
| ring index | 0.09 / 1.87 | **×21.4** | 1 |
| arc length | 0.14 / 0.19 | ×1.4 | 1 (texture squashed 6.2× along) |
| arc length, 1 V per circumference | **0.84 / 1.16** | ×1.4 | 6.21 (tile V) |

Lessons:
- V by ring index puts the same texture length on a 0.006 ring gap as on a 0.132 one: the pattern bunches and smears
  21×. Always V by ARC LENGTH.
- Then set the V scale to length / circumference so texels are square, and let the texture tile in V (a rope/cable
  texture should tile anyway). model_check density_range 0.87–1.13.
- The leftover ×1.4 is the bend itself (outside of a bend is longer than the inside); fine.
- The real fault is the topology: ring gaps of 0.006 waste 10+ rings at each end. Resample the rings at equal
  arc length before sweeping (curve: resample/"Even" spacing) and the UV problem mostly disappears too.
- Audit object Rope_arc: 512 tris, open ends on purpose (16 boundary edges, rope ends hidden in a knot/mount; cap
  them as in 119 if they show).

### Iteration 122a: WHERE TO PUT THE RINGS on a sweep, uniform vs adaptive (122_adaptive_rings)
Pipe: straight 1.0, 90° elbow r 0.15, straight 0.8, 180° bend r 0.3, straight 0.6 (tube r 0.05, 8 sides). Rings
needed so the centreline's worst sag (chord deviation) ≤ tol. Tris counted without caps.

| tol | uniform arc spacing | adaptive (ring each A° of turn + both ends of each straight) |
|---|---|---|
| 0.010 | 34 rings, 528 tris | A 29.5°: **15 rings, 224 tris** |
| 0.004 | 53 rings, 832 tris | A 18.5°: **19 rings, 288 tris** |
| 0.002 | 74 rings, 1168 tris | A 13.0°: **25 rings, 384 tris** |

Lessons:
- Uniform spacing spends rings on the straights, where they do nothing: adaptive needs **2.3–3× fewer** for the same
  silhouette. A straight needs only its two end rings (more only if it will bend when skinned).
- Sag on a bend of radius r with a ring every A°: r(1 − cos(A/2)). So the WIDEST bend sets A for a single angle; the
  better rule is a per-bend angle A = 2·acos(1 − tol/r): the tight r 0.15 elbow can take 2× the angle step of the
  r 0.3 bend at the same tol (built in 123: true, but it saves only 1–2 rings here, see 123a).
- Skinned tubes (tails, tentacles) are the exception: they need rings where they WILL bend (36_bend_loops), not only
  where the rest pose bends.
- Audit object Pipe_adaptive (15° steps, capped): 352 tris, clean, sag 0.0026.

### Iteration 123a: the per-bend ring rule, built (123_per_bend_rings)
122's pipe again; each bend gets m = ceil(T / (2·acos(1 − tol/r))) equal steps, straights only their end rings.
Sag measured against a dense true path.

| tol | per-bend rings | 122 single-angle rings | measured sag | elbow r 0.15 / bend r 0.3 |
|---|---|---|---|---|
| 0.010 | 14 | 15 | 0.0075 | 3 steps / 7 steps |
| 0.004 | 18 (288 tris capped) | 19 | 0.0037 | 4 / 10 |
| 0.002 | 23 | 25 | 0.0019 | 5 / 14 |

Lessons:
- The formula is exact and safe: every case lands under tol on the first try (no search needed, unlike 122's sweep
  of angles). Use it to place rings directly.
- But the gain over one shared angle is small here (1–2 rings): a tight bend is SHORT, so it holds few rings either
  way. The big win was 122's (stop spacing rings on straights); per-bend tuning is a refinement. 122a's line is
  corrected in place.
- ceil() leaves slack (sag 0.0075 for tol 0.01): for a hard budget, round the step count down where the sag allows.
- Audit object Pipe_perbend (tol 0.004, capped): 288 tris, clean.

### Iteration 124a: A TAPERING BRANCH, dropping sides toward the tip (124_taper_reduction)
Radius 0.2 → 0.02 (exponential) over length 2, 20 rings, capped. Ring silhouette error = r(1 − cos(π/n)). Budget = the
base ring's own error at n 12 (0.0068); halve the sides wherever the error stays under it, with a 2-to-1 reduction row
(1 tri + 1 quad per upper segment).

| plan | tris | worst abs error | worst error / r | odd-valence verts | sides |
|---|---|---|---|---|---|
| constant 12 | 480 | 0.0068 | 0.034 | 0 | all 12 |
| halving 12 → 6 | **384** | 0.0068 | 0.134 | 6 | 12 rings of 12, 8 of 6 |
| constant 6 | 240 | 0.0268 (4× budget) | 0.134 | 0 | all 6 |

Lessons:
- One 2-to-1 reduction row saves 20% here at the SAME absolute silhouette error: the thin half holds 6 sides as well as
  the base holds 12. The 6 → 3 step never paid (a triangle cross-section needs r < 0.014 for this budget).
- Cost: one row of triangles and 6 five-valent verts. Put the reduction row where it will not bend when skinned
  and on the side seen least; smooth shading hides it well on a thin part.
- Absolute vs relative error: with a constant-ABSOLUTE budget the tip gets visibly more faceted relative to its size
  (0.134 r vs 0.034 r). That is right for a silhouette at a distance; for a hero tail seen up close use a relative
  budget (keep n) instead.
- Audit object Branch_reduced: 384 tris, clean (reduction rows pass the sliver and ngon checks).

### Iteration 125a: A BRANCH JOINING A TRUNK, overlap vs boolean (125_branch_junction)
Trunk n12 r 0.2 h 2 (one segment tall), branch n8 r 0.08 len 0.8 at 45°, its base buried in the trunk.

| join | tris | ngons | slivers | open edges | clean |
|---|---|---|---|---|---|
| overlap (two closed meshes, one object) | 72 | 4 (the caps) | 0 | 0 | yes |
| boolean union (Exact) | 76 | 5 (caps + the pierced side face) | 0 | 0 | yes |
| boolean + triangulate the n-gons | 76 | 0 | **8** | 0 | **no** |

Lessons:
- For a game mesh the OVERLAP join is the cheapest and cleanest: no new topology, nothing to fix, and only 4% of the
  branch's area is buried (wasted) inside the trunk. Each part keeps its own clean loops and UVs. Cost: a hard
  intersection line (no fillet), and the buried faces still cost overdraw/tris (here ~2 tris).
- The boolean is tidy here only because the trunk is one tall face: the hole becomes ONE big n-gon (a long side face
  with a hole) that has to be triangulated, and a beauty triangulation of it made 8 slivers. On a real trunk with
  loops, the boolean cuts every face it touches.
- Rule: interpenetrate for props and hard-surface parts that are rigid together; boolean + MANUAL retopology of the
  junction (bridge the hole with quads, 37_elbow_fixes) only when the join must deform or needs a smooth fillet.
- Audit: overlap and raw boolean pass; the triangulated boolean fails on slivers, the lesson's point.

### Iteration 126a: COLLISION / OVERLAP PROXIES, how fat is each stand-in? (126_collision_proxy)
Follows A117 (an avatar forearm's box was as deep as the chest). Proxy volume ÷ mesh volume, and the worst gap = how
far the proxy reaches beyond the real surface (3000 samples on the proxy).

| mesh | world box (AABB) | oriented box (PCA) | cylinder on PCA axis | convex hull |
|---|---|---|---|---|
| forearm (tapered, bent, oval) | ×2.25, gap 0.106 | ×2.27, 0.106 | ×3.34, 0.107 | **×1.27** (110 tris) |
| same forearm tilted 35° | **×5.36, gap 0.490** | ×2.26, 0.106 | ×3.34, 0.106 | ×1.27 |
| L-bracket | ×4.00, gap 0.600 | ×5.08, 0.382 | ×11.2, 0.404 | ×2.50 (16 tris) |

Lessons:
- A world-aligned box is only fair when the part is aligned with the world: tilt the same forearm 35° and it grows
  ×2.4 and reaches 0.49 past the mesh. That is what a part's Size box does in a posed rig (A117): always test in the
  PART's own frame, and even then a box of a bent, tapered, oval limb is 2.25× the limb.
- PCA is not "best fit" for concave shapes: on the L-bracket the principal axis runs diagonally and the oriented
  box is WORSE than the world box (×5.08 vs ×4.00). Use the part's own modelled axes when it has them.
- A single cylinder/capsule around the centroid axis is poor for a bent, oval limb (×3.34): radius is set by the
  worst point. Use 2 capsules per limb, or the real bone line (joint to joint) with a radius from the mesh.
- Convex hull is the tightest single proxy for convex-ish parts (×1.27, 110 tris), but can't see concavity (bracket
  ×2.5): split concave parts into 2–3 hulls (Roblox CollisionFidelity "PreciseConvexDecomposition" does this).
- Audit object Forearm: 176 tris, clean (2 n-gon end caps kept: flat, hidden by the hand/elbow).

### Iteration 127a: CONVEX DECOMPOSITION for collision, how many pieces? (127_convex_parts)
Follows 126 (one hull can't see concavity). Split by hand along the natural parts (ring: equal angle sectors), hull
each piece; total hull volume ÷ mesh volume and hull tris.

| shape | 1 hull | split |
|---|---|---|
| L-bracket | ×2.30, 16 tris | 2 pieces: ≈×1.0, 24 tris |
| U-channel | ×2.56, 12 tris | 3 pieces: ≈×1.0, 36 tris |
| ring (torus 16×8) | ×2.31, 156 tris | 2: ×2.31 · 4: ×1.45 · 8: ×1.10 (304 tris) · 16: ×1.00 (448 tris) |

(L/U mesh volume was grid-sampled, ~8% low, so their split ratios print as 0.91–0.92: read them as ≈1.0.)

Lessons:
- Cut where the shape bends inward (each arm of an L or U = one piece): it goes from ×2.3–2.6 to exact for a few
  extra tris. Hull count = number of convex "arms".
- A ring needs many pieces: 2 halves are no better than 1 (each half-ring's hull still fills the half disc); 8 sectors
  is the knee (×1.10). Its collision then costs more tris (304) than the render mesh (256), so for a thin ring a
  "Box" or no collision (CanCollide off, a few invisible parts) is often the honest game choice.
- Roblox: CollisionFidelity Hull = 1 piece (×2.3 here), PreciseConvexDecomposition = many; for parts players only
  touch from outside, Hull or Box is fine; use decomposition only where something must pass THROUGH the concavity
  (a doorway, a hoop).
- Audit object Ring: 256 tris, clean.

### Iteration 128a: MODELLING A BLOCKY ARM SO IT CAN SWING INWARD (128_shoulder_clip)
Front-view 2D study of A119's clip: torso x ±0.706, arm 0.723×1.141 hanging at x 1.067; roll inward about a pivot d below the arm top; overlap = deepest arm point inside the torso.

| pivot depth d | roll 15 | roll 30 | roll 45 |
|---|---|---|---|
| 0.15 | 0.245 | 0.448 | 0.595 |
| 0.36 | 0.190 | 0.343 | 0.447 |
| 0.60 | 0.128 | 0.223 | 0.277 |
| d 0.36, arm out +0.15 | 0.040 | 0.193 | 0.297 |
| d 0.36, arm out +0.30 | 0.000 | 0.043 | 0.147 |

Rounding the top-inner corner (c 0.2 / 0.36) changed NOTHING at any d: the deepest point is the arm's BOTTOM-inner corner swinging into the torso side, not the top corner. Audit object Arm_rounded 28 tris clean (2 planar ngons from the one-edge bevel).
- Lesson: find which vertex does the clipping before modelling a fix. Here it is the far end of the lever, so rounding the near corner is wasted geometry.
- Lesson: the cheapest fixes are a gap (arm 0.15–0.3 out from the torso) and a deeper pivot; a 0.3 gap clears 15° and leaves 0.04 at 30°. A deeper pivot alone only halves it.
- Lesson: for the default blocky body (fixed geometry) the animation rule from A119 stands (inward roll ≤15° unless raised forward); for custom blocky characters, model a ~0.2–0.3 gap at the shoulder.

### Iteration 129a: FINDING PARTS THAT GO THROUGH EACH OTHER (129_overlap_detect)
After A120 (8 corners of an arm box read 0 while the box sat 0.4 inside the chest): three audits on crossing parts.

| case | verts inside the other | BVH face pairs | shared volume (20³ samples) |
|---|---|---|---|
| plus: 2×0.4 bars crossing | 0 | 8 | 0.064 |
| T: bar end buried in a bar | 0 | 9 | 0.032 |
| thin pin through a block | 0 | 8 | 0.009 |

Audit object Plus_merged (3×3 grid minus corners, extruded): 44 tris, all quads, closed, clean; the two crossing boxes are 24 tris with 0.064 of hidden volume.
- Lesson: a vertex-inside test misses every crossing case. Check interpenetration with `BVHTree.overlap` (face pairs), which catches all three; use sampled volume when you need HOW MUCH.
- Lesson: the T case only read 0 vertices because the bar's sides lie exactly on the other's faces (|x| = 0.2): coplanar faces defeat strict inside tests too, another reason to use face overlap.
- Lesson: overlapping parts are still a valid choice (125a); the audit's job is to make the overlap KNOWN, so list BVH pairs per part pair and decide, rather than trust a vertex test that says "none".

### Iteration 130a: A BLOCKY ARM THAT CAN TWIST (130_twist_chamfer)
A121 left ~0.2 of clip when the upper arm twists 60° for a two-hand grip. Cross-section study (0.723 × 0.878): how far the twisted section reaches past the untwisted inner face.

| section | twist 30 | 45 | 60 | 90 | side tris |
|---|---|---|---|---|---|
| box | 0.171 | 0.205 | **0.199** | 0.078 | 8 |
| chamfer 0.10 | 0.121 | 0.134 | 0.149 | 0.078 | 16 |
| chamfer 0.18 | 0.081 | 0.077 | 0.109 | 0.078 | 16 |
| chamfer 0.25 | 0.046 | 0.028 | 0.074 | 0.078 | 16 |
| 8-gon inside the box | **0.015** | 0.039 | **0.035** | 0.078 | 16 |
| 12-gon inside the box | 0.019 | 0.035 | 0.058 | 0.078 | 24 |

Audit object Arm_chamfer (long edges chamfered 0.18): 28 tris, clean (2 planar octagon caps).
- Confirms A121: the plain box sweeps 0.199 at twist 60, the ~0.2 measured in Studio (A121's cause was derived, now checked).
- Lesson: an 8-sided section inside the same box cuts the twist sweep 6× (0.199 → 0.035) for +8 tris; a 12-gon is no better. The floor (0.078 at 90°) is just the section being deeper than wide: only a rounder section (D ≈ W) removes it.
- Lesson: chamfering keeps the blocky front silhouette (flats stay 0.723 wide) while most of the gain comes from cutting the corners; for custom blocky characters that twist their arms, chamfer the long edges ≥ 0.18 or use an 8-gon.

### Iteration 131a: A TWO-HANDED HILT FROM OVERLAPPING PIECES, OVERLAPS DECLARED (131_hilt_overlap)
Grip sized from the animation side: two blocky hands (0.28 each along the grip) 0.25 apart (A122) + 0.06 margins = 0.65 long; 8-sided (130a). Guard and pommel overlap the grip ends 0.04; overlaps checked with BVH (129a).

| piece | tris | budget | note |
|---|---|---|---|
| Grip (8-sided) | 28 | 40 | clean, planar 8-gon caps |
| Guard (chamfered bar) | 28 | 40 | clean |
| Pommel v1 (8×5 UV sphere) | 64 | 60 | OVER budget, two 8-valence poles |
| Pommel v2 (cube, all edges chamfered 0.045) | 44 | 60 | clean, only 3-valence corners |

Overlaps: Grip/Guard 12 face pairs, Grip/Pommel 16, Guard/Pommel 0: exactly the two intended joins, nothing else. Visible grip 0.61 for the 0.53 the hands need. Total 100 tris.
- Lesson: size a held part from the hands that hold it (hand box height × hands + gap + margins), not by eye.
- Lesson: a fully chamfered cube is the cheap low-poly ball: 44 tris, no poles above valence 3, vs a UV sphere's 64 tris with two n-valence poles.
- Lesson: model_check.py has NO pole check (grep "pole" finds nothing), so the 8-valence UV-sphere poles passed as "clean" apart from the budget. The topology rule (no 6+ poles) is only enforced by eye; add a pole count to the audit (open).
- Lesson: listing BVH pairs per piece pair turns "overlap" into a declared, checkable fact: any pair that should be 0 and isn't is an accident.

### Iteration 132a: THE AUDIT NOW COUNTS POLES, AND 13 EARLIER "CLEAN" MODELS FAIL IT (model_check.py)
131a found model_check.py had no pole check, so the topology rule (no 6+ poles) was enforced by eye. Added `poles6` (verts with ≥ 6 edges) to the audit; `clean` now needs poles6 = 0. Re-ran every build 100–131.

| result | builds |
|---|---|
| poles6 = 0 and clean | 101, 102, 105, 110–113, 116, 117, 120, 126–131 (126/127 forearm/ring, 128–131 this week's) |
| newly failing, 2 poles (triangle-fan caps on a round section) | 100 Coin, 103 Pillar, 108 Can, 109 Can, 115 Capsule (sphere poles), 118 Head, 119 Hook, 122 Pipe, 123 Pipe, 124 Branch |
| newly failing, other | 104 Stairs 18 poles, 106 Blade 1 pole, 125 Tree_bool_clean 12 poles |
| already not clean (open ends / budget, unchanged) | 107, 114, 121 |

- Correction: entries 100a–125a that say "clean" were clean under the OLD audit only; the 13 above break the no-6+-poles rule. Their logged numbers (tris, UV, shading) stand; their topology does not.
- Lesson: the most common offender by far is the triangle-fan cap (10 of 13): every round end closed with `cap_tris` or a UV-sphere pole puts one n-valence vertex there. Use planar n-gon caps (fine for Roblox, they triangulate the same: 131a's grip) or a quad-grid cap (inset ring + quads) when the end is seen and shaded.
- Lesson: a rule that isn't in the audit isn't being followed: the eye passed 13 violations across 26 builds. Every rule from the memory files should map to an audit field.
- Open: 115 Capsule (hemisphere poles) needs a quad-sphere / cube-sphere end to pass; 104 Stairs' 18 poles come from merged step corners (not inspected yet).

### Iteration 133a: CLOSING A ROUND END WITHOUT A POLE (133_cap_types)
132a: 10 of 13 pole failures were triangle-fan caps. Four ways to close an n-sided ring:

| n | fan: tris / valence | n-gon: tris | quad strip: tris / valence / worst aspect | inset + strip: tris |
|---|---|---|---|---|
| 8 | 8 / 8 | 6 | 6 / 3 / 2.4 | 22 |
| 12 | 12 / 12 | 10 | 10 / 3 / 3.7 | 34 |
| 16 | 16 / 16 | 14 | 14 / 3 / 5.0 | 46 |
| 24 | 24 / 24 | 22 | 22 / 3 / 7.6 | 70 |

Quad strip = pair ring vertex i with n−1−i and bridge consecutive pairs (n/2−1 quads). Audit object Can_strip16 (16 sides, strip caps): 60 tris, 0 ngons, poles6 0, clean.
- Lesson: the fan is the worst cap on every count: 2 more tris than the alternatives AND an n-valence pole. Never use `cap_tris=True` / fan caps on game meshes.
- Lesson: the quad strip costs exactly what an n-gon costs (n−2 tris) but is all quads with valence ≤ 3, and it is an EXPLICIT triangulation, so the exporter can't pick a sliver fan for you. Its quads stretch (aspect 2.4 at 8 sides → 7.6 at 24), harmless on a flat cap that is shaded flat.
- Lesson: an inset ring first (inset + strip) costs ~3× the tris for no topology gain on a flat cap; only worth it when the cap is bevelled or subdivided (the ring holds the edge).
- Rule: flat round caps = n-gon (n ≤ 12) or quad strip (any n); bevelled/subdiv caps = inset + strip; spherical ends = quad-sphere (115 still open).

### Iteration 134a: A ROUND END WITH NO POLES: THE CUBE-SPHERE (134_quad_sphere)
115's capsule failed 132a's pole check (UV-sphere poles). Cube-sphere (a subdivided cube pushed onto the sphere) vs UV sphere, r = 1:

| mesh | tris | max valence | worst facet sag | edge max/min |
|---|---|---|---|---|
| cube-sphere s2 | 48 | 4 | 0.125 | 1.3 |
| cube-sphere s3 | 108 | 4 | 0.095 | 1.6 |
| cube-sphere s4 | 192 | 4 | 0.049 | 1.7 |
| UV 8×6 | 80 | 8 | 0.102 | 2.0 |
| UV 12×7 | 144 | 12 | 0.058 | 2.2 |
| UV 16×9 | 256 | 16 | 0.034 | 2.9 |

Audit object Capsule_cube (cube-sphere s4, r 0.5, halves pushed 0.6 apart at the equator loop): 192 tris (115's UV capsule was 256), poles6 0, clean. Fixes the 115 entry in 132a's failing list.
- Lesson: per tri, the cube-sphere is about as round as a UV sphere (s4: 0.049 sag at 192 tris; UV 12×7: 0.058 at 144) with NO poles (valence ≤ 4) and more even edges (1.7 vs 2.2–2.9), so it shades and deforms more evenly.
- Lesson: only EVEN subdivisions have an equator edge loop, so only s2/s4/s6 cube-spheres split into a capsule; s3 has a face row across the equator.
- Lesson: making a capsule = split at the equator loop and move the halves apart; the stretched band becomes the cylinder side for free, no extra ring needed when the side is straight.

### Iteration 135a: THE STAIRCASE'S 18 POLES WERE THE TRIANGULATOR'S (135_stairs_poles)
132a flagged 104's Stairs_columns with 18 poles. Cause: 104 shipped its side pentagons (A bottom-left, B bottom-right, C top-right, D top-left, E riser corner on the left edge) through `triangulate(BEAUTY)`, which picks diagonals that pile up on shared corners. Same mesh, same 120 tris, diagonal chosen by hand:

| side split | tris | max valence | poles6 | worst angle |
|---|---|---|---|---|
| BEAUTY (104 as shipped) | 120 | 7 | 18 | 10.5° |
| A–C: tri ABC + quad ACDE | 120 | 5 | 0 | 9.5° |
| **B–E: tri EAB + quad BCDE** | 120 | 5 | 0 | **10.5°** |

Audit object Stairs_split_BE: 120 tris, poles6 0, clean. Fixes 104 in 132a's failing list.
- Lesson: BEAUTY optimises angles face by face, not valence: it doesn't know that neighbouring columns share the corner, so 2–3 diagonals can land on one vertex (valence 7). Choosing ONE diagonal pattern for the whole repeat keeps each shared vertex at ≤ 1 extra edge.
- Lesson: pick the diagonal whose endpoints are NOT the same vertex in the next repeat: B–E uses B (= next column's A) and E (= previous column's C); neither neighbour adds a diagonal there, so valence stays 5. A–C keeps 0 poles too but gives a worse angle (9.5°).
- Lesson: for any repeated module (stairs, fences, rails), triangulate explicitly in the builder; never hand repeated n-gons to an automatic triangulator and assume it stays clean.

### Iteration 136a: THE BLADE'S ONE POLE IS ITS TIP (136_blade_tip)
132a: 106 Blade_lenticular4 had poles6 = 1. It is the point: the 8-vertex blade section fanned to one tip vertex. Alternative: collapse the section onto a short tip LINE (top and bottom vertices with the same x meet), a 5-vertex ridge.

| tip | tris | max valence | worst angle | tip width (blade 0.06) |
|---|---|---|---|---|
| fan to one vertex (106) | 30 | 8 | **5.7°** | 0 |
| tip line, 15% of the section | 38 | 4 | 25.5° | 0.0072 |
| tip line, 5% | 38 | 4 | 25.5° | 0.0024 |

Audit object Blade_tipline: 38 tris, poles6 0, clean (base kept as one planar 6-gon). Fixes 106 in 132a's list.
- Lesson: a fanned point is a pole AND a sliver source: the fan's thin triangles (5.7°) shade badly on a smooth-shaded blade. The tip line costs 8 more tris, removes both, and at 5% width (0.0024 studs on a 0.06 blade) it reads as a point.
- Lesson: the tip line's width doesn't change the topology or the worst angle, so make it as small as reads sharp; it only has to be non-zero so top and bottom rows of the section have their own edge to meet on.
- Open (user's call, not changed): whether a true apex (cone point, spike tip) should be an allowed exception to the no-6+-poles rule. The audit currently fails it; this fix costs +8 tris per tip.

### Iteration 137a: A GREATSWORD BUILT FROM THIS WEEK'S RULES, CLEAN ON THE FIRST RUN (137_greatsword)
Integration test: grip sized for two blocky hands (131a), 8-sided with quad-strip caps (133a), chamfered-cube pommel (131a), chamfered guard, lenticular blade (106a) with a strip base and a 5%-wide tip line (136a), overlaps checked by BVH (129a).

| piece | tris | budget | poles6 | note |
|---|---|---|---|---|
| GS_Grip | 28 | 40 | 0 | strip caps, 0 ngons (131's grip had 2 n-gon caps) |
| GS_Guard | 28 | 40 | 0 | 2 planar n-gon ends from the bevel |
| GS_Pommel | 44 | 60 | 0 | |
| GS_Blade | 54 | 80 | 0 | 3.2 long, 3 section rings, tip line |
| total | 154 | | | 4.09 long |

Overlaps: Grip/Guard 12, Grip/Pommel 16, Guard/Blade 8 face pairs: exactly the three intended joins, nothing else touching.
- Lesson: every piece passed the stricter audit (poles, budget, manifold) first time, where 13 earlier builds failed it (132a): writing the fixes down as rules (strip caps, chamfered cube, tip line) is what makes them stick.
- Lesson: a blade this long needs only 3 section rings when the taper is linear-ish (106a/122a): the 54-tri blade is the cheapest piece per length.
- Lesson: declaring the expected overlap list up front (3 joins) and comparing against the BVH output is a one-line kit test: any extra pair is an accident.

### Iteration 138a: WHERE IS THE GREATSWORD'S ORIGIN? (138_sword_pivot)
137's sword joined into one mesh (GS_Merged, 154 tris, clean; overlapping shells kept as separate closed pieces in one mesh). Grip centre at z 0.

| point | z from grip centre | note |
|---|---|---|
| grip centre (where the hands are) | 0.000 | Blender origin kept here |
| bounding-box centre | **1.560** | 38% of the 4.09 length, up the blade |
| balance point (volume centroid, one density) | 0.840 | blade 0.0251, guard 0.0172, grip 0.0101, pommel 0.0061 |

- Lesson: a weapon's bounding-box centre is far from where it's held (1.56 here). Anything that positions the mesh by its box centre puts the hands 1.56 off: the hold point has to be stored explicitly (origin at the grip in Blender, plus an offset/attachment on the Roblox side). Whether Roblox keeps the Blender origin or recentres a MeshPart on its box on import is UNVERIFIED here (no upload in this loop); plan for the recentre and carry the 1.56 offset.
- Lesson: the balance point (0.84 up, just above the guard) is where a swing "pivots" for feel; the pommel is what pulls it toward the hands. A heavier pommel moves it down: worth checking when a swing is meant to look heavy vs quick.
- Lesson: volume centroids per piece (divergence formula over triangles) take a few lines and need closed meshes, one more reason the audit insists on manifold pieces. (Overlapping volumes are counted twice; a few % here.)

### Iteration 139a: A DISTANCE LOD FOR THE GREATSWORD (139_sword_lod)
137's sword turned into a parameterised builder (139_sword_lod/sword_lib.py). LOD1: grip 8 → 4 sides, blade section 4 → 2 per side, blade rings 3 → 2, pommel plain cube. Error = farthest LOD0 surface point (verts + face centres) from the LOD1 surface (BVH nearest).

| piece | LOD0 tris | LOD1 tris | max surface error |
|---|---|---|---|
| grip | 28 | 12 | 0.0205 |
| guard | 28 | 28 | 0 (left as is) |
| pommel | 44 | 12 | **0.0300** |
| blade | 54 | 18 | 0.0111 |
| total | 154 | 70 (45%) | 0.030 |

One pixel at 1080p, 70° FOV: 0.026 studs at 20 studs away, 0.052 at 40, 0.104 at 80. All LOD pieces clean, poles6 0.
- Lesson: the worst LOD error (0.030, the pommel's chamfers) is just over 1 px at 20 studs and under 1 px from ~23 studs: switching to LOD1 at ~25 studs is invisible, for 55% fewer tris.
- Lesson: judge an LOD in pixels, not studs: px size = 2·D·tan(FOV/2)/screen height, so the same 0.03 error is 1.2 px at 20 studs and 0.3 px at 80.
- Lesson: the blade, the biggest piece, loses the least (0.011): a thin lenticular section collapsed to a diamond barely moves. The small round parts (pommel chamfer, 8-sided grip) carry the error: cut them first when going further (LOD2).
- Lesson: making the builder take parameters (sides, rings, bevel on/off) turned LOD into one extra call; write builders that way from the start.

### Iteration 140a: AN AUTOMATIC FAN-CAP REPAIR CLEARS ALL 10 FAN FAILURES (140_fan_repair)
132a's 10 fan-cap failures, repaired by a post-pass instead of by hand: run the old build, find every pole (≥ 6 edges) whose faces are ALL triangles (a fan centre), `dissolve_verts` it into one n-gon, refill that n-gon as a quad strip (133a).

| build | object | tris before → after | poles6 before → after | audit |
|---|---|---|---|---|
| 100 | Coin | 80 → 76 | 2 → 0 | clean |
| 103 | Pillar_adaptive | 112 → 108 | 2 → 0 | clean |
| 108 | Can_bevel1_weighted | 128 → 124 | 2 → 0 | clean |
| 109 | Can_b1_sharpcap | 128 → 124 | 2 → 0 | clean |
| 115 | Capsule_16x4 | 256 → 252 | 2 → 0 | clean |
| 118 | Head_mirrored | 168 → 164 | 2 → 0 | clean |
| 119 | Hook_PT | 640 → 636 | 2 → 0 | clean |
| 122 | Pipe_adaptive | 352 → 348 | 2 → 0 | clean |
| 123 | Pipe_perbend | 288 → 284 | 2 → 0 | clean |
| 124 | Branch_reduced | 384 → 380 | 2 → 0 | clean (6 non-planar quads) |

- Lesson: the repair is safe exactly when the pole is a FAN (all triangles around it, not on a boundary): every one of the 20 poles here was, and each repair saves 2 tris. Poles that aren't fans (104's stairs, 125's boolean) are skipped and reported, never guessed at.
- Lesson: on a curved end (115 capsule, 118 head) the fan ring happened to be planar, so the strip quads came out flat; on 124's tapered branch 6 quads are slightly non-planar. The audit only checks n-gons for planarity, so non-planar QUADS pass unseen: worth adding (open).
- Lesson: shading of the strip-filled ends on the curved models (115, 118) was not rendered here: UNVERIFIED by eye; the 134a cube-sphere is still the better end for spheres.
- Bug caught on the way: the first run deleted its own repaired objects (cleanup removed everything new), so the audit saw 0 objects. A "TOTAL_TRIS 0" audit means nothing was checked, never "clean".
- Not done: odd-sided fans (strip needs an even ring); none occurred here.

### Iteration 141a: A QUAD-WARP METRIC IN THE AUDIT (141_quad_warp)
140a found the audit checked flatness only on n-gons, so bent quads passed unseen. model_check.py now reports, per
object, `max_quad_fold` (the angle between a quad's two triangles, worst of both diagonals; scale-free, unlike the
1e-3 m n-gon test) and `warped_quads` (fold > 5°). Report only: NOT part of "clean" (reason below).

Calibration on open planks of 0.3 × 0.25 quads, twisted per segment (planks are open, so non-manifold, as expected):

| twist per segment | 0° | 2° | 5° | 10° | 20° |
|---|---|---|---|---|---|
| max_quad_fold | 0.0 | 3.1 | 7.8 | 15.5 | 30.5 |
| warped_quads (of 4) | 0 | 0 | 4 | 4 | 4 |

(fold ≈ 1.55 × twist for this quad shape; it grows with the quad's aspect ratio, so judge folds, not twist.)

Survey of earlier builds:

| build | object | tris | warped | max fold |
|---|---|---|---|---|
| 140 | 9 FIX_ objects | 76–636 | 0 | 0–0.5 |
| 140 | FIX_Branch_reduced | 380 | 6 | 16.4 (the 6 quads 140a flagged) |
| 137 | GS_Blade | 54 | 4 | 14.5 |
| 134 | Capsule_cube | 192 | 40 | 9.9 |
| 117 | RoundBox_s3 | 188 | 0 | 1.2 |

- Lesson: a warped quad is not always a defect. The cube-sphere's 40 quads fold ~10° because their 4 corners lie on
  a sphere: that is the curvature step of a smooth surface, shaded smooth, so the split doesn't show. That's why
  warp is reported, not failed.
- Lesson: warp IS a problem where the mesh is flat-shaded or the quad crosses a hard feature: the engine picks the
  diagonal on import, and the two splits of a 15° quad give different silhouettes and shading. The 137 blade (4 quads,
  14.5°) and 124's tapered branch (16.4°) are the ones to look at; which quads they are is not checked yet (UNVERIFIED
  which faces; likely the blade's ridge-to-tip quads).
- Rule: compare a quad's fold with its neighbours' curvature step. Fold well above the local step (blade 14.5 on a flat
  blade), or any fold on a flat-shaded mesh, means triangulate it yourself along the diagonal you want (as 135a did for
  the stairs).
- Open: list the warped faces (index + location) and fix the 137 blade.

### Iteration 142a: THE BLADE'S "WARPED" QUADS ARE HARMLESS, AND SPLITTING THEM MAKES SLIVERS (142_warp_fix)
Ran 137's greatsword, listed the quads that 141a flagged, and triangulated each along the diagonal that keeps the solid
convex (4th vertex behind the first triangle's plane); the convex diagonal was also the shorter one on all 4.

| | GS_Blade (137) | GS_Blade_fixed |
|---|---|---|
| tris | 54 | 54 |
| warped quads / max fold | 4 / 14.5° | 0 / 4.5° |
| slivers (< 4°) | 0 | **4** |
| clean | yes | **no** |

- Where they are: all 4 sit at the tip line (z 3.477, 136a), x ±0.047, y ±0.004: the thin edge-bevel strips where
  the edge meets the tip. Their corner angles are fine (67–114°) but they're ~0.28 long and ~0.008 wide, so EITHER
  split makes a 0.6° triangle.
- Lesson: on a thin strip the fold angle overstates the problem. The surface moves out of plane by about
  width × sin(fold) / 2 = 0.008 × 0.25 / 2 ≈ 0.001 m (about 0.004 studs), under a pixel at any game distance (139a). A 14.5° fold
  on a 0.008 strip is invisible; the same fold on a 0.3 quad is 0.04 m and shows.
- Lesson: "fix every warped quad by triangulating it" can turn a clean mesh into a failing one. Measure deviation in
  distance before splitting.
- Rule: judge warp by out-of-plane DISTANCE (compare with the pixel size from 139a), not by angle alone; split only quads
  whose deviation is above about half a pixel at the nearest view distance. 137's blade stays as it was.
- Open: add the deviation (m) to model_check's warp report beside the fold angle; recheck 124's branch (16.4°) by that
  measure.

### Iteration 143a: WARP BY DISTANCE: NONE OF THE FLAGGED QUADS IN MY BUILDS MATTERS (143_warp_distance)
model_check.py now also reports `max_quad_dev_m` (largest distance of a quad's corner from the plane through its
centre along its normal) and `warped_quads_dev` (deviation > 0.005 m). No new geometry: re-ran 141, 137, 140, 134.

| object | size (m) | max fold | quads > 5° | max deviation (m) | quads > 0.005 m |
|---|---|---|---|---|---|
| 141 Twist_2 | 0.3 × 1.0 | 3.1° | 0 | 0.0026 | 0 |
| 141 Twist_5 | 0.3 × 1.0 | 7.8° | 4 | 0.0065 | 4 |
| 141 Twist_10 | 0.3 × 1.0 | 15.5° | 4 | 0.0131 | 4 |
| 141 Twist_20 | 0.3 × 1.0 | 30.5° | 4 | 0.026 | 4 |
| 137 GS_Blade | 0.32 × 3.2 | 14.5° | 4 | **0.0003** | 0 |
| 140 FIX_Branch_reduced | 0.4 × 2.0 | 16.4° | 6 | **0.0022** | 0 |
| 134 Capsule_cube | 1.0 × 2.2 | 9.9° | 40 | **0.0035** | 0 |

- Pixel size (139a: 2·D·tan(FOV/2)/H, FOV 70°, 1080 px): 0.0036 m at 10 studs (2.8 m), 0.0009 m at 2.5 studs.
- Lesson: by distance, the blade's tip strips (0.0003 m) are invisible even in a close-up; the branch (0.0022 m) is
  under a pixel beyond ~6 studs; the capsule (0.0035 m) is about a pixel at 10 studs, and it's smooth-shaded curvature
  anyway. The 50 quads the angle test flagged in 141a are all fine.
- Lesson: angle and distance agree only for full-size quads (the 0.3 m planks); on small or thin quads the angle
  overstates warp 10–50×. The angle tells you the shading might change; the distance tells you whether it can be seen.
- Rule: triage warp with `max_quad_dev_m` against the pixel size at the closest camera distance the asset will be seen
  from; above half a pixel there, hand-triangulate (135a); below it, leave the quad. Both metrics stay report-only.

### Iteration 144a: A BRANCH THROUGH A "PORT" INSTEAD OF A BOOLEAN: CLEAN, ALL QUADS (144_trunk_port)
125a's boolean junction, once triangulated, failed (8 slivers; 132a found 12 poles). Here: the trunk gets 3 rings around the
junction height (z 0.85 / 1.0 / 1.15), a 2×2 patch of its quads (columns 11, 0, 1) is deleted with its centre vertex,
leaving an 8-vertex hole, and the branch's 8-sided base ring is bridged into it (bmesh bridge_loops). Same trunk
(n12, r 0.2, h 2) and branch (n8, r 0.085→0.06, 45° up), caps as quad strips (133a).

| join | tris | ngons | slivers | poles6 | max fold | max deviation | clean |
|---|---|---|---|---|---|---|---|
| 125 overlap (two meshes) | 72 | 4 | 0 | 0 | — | — | yes (buried faces, hard seam) |
| 125 boolean + triangulate | 76 | 0 | 8 | 12 | — | — | no |
| 144 port, base ring perpendicular to the branch | 162 | 0 | 0 | 0 | 109° | 0.0167 m | yes |
| **144 port, base ring projected onto the trunk side** | 162 | 0 | 0 | 0 | 50° | 0.0071 m | yes |

- Lesson: a port gives a connected, all-quad, pole-free junction that the boolean can't: the hole has exactly as many
  verts as the branch ring (8 = the 2×2 patch's border), so the bridge is one quad per edge pair.
- Lesson: the branch's first ring must lie ON the surface it joins. A ring at 90° to a 45° branch has its top edge
  touching the trunk and its bottom edge 0.12 away, so the bridge quads twisted (109° folds, 0.017 m out of plane).
  Projecting that ring along the branch axis onto a plane just off the trunk (an ellipse, like the hole) halved both.
- Remaining warp 0.007 m (≈2 px at 10 studs, 139a): the hole is a 0.2 × 0.3 rectangle on a curved trunk and the ring
  an ellipse; a rounder hole (move the 4 corner verts in ~30%) should fix it. Not done: UNVERIFIED.
- Cost: 162 tris vs 72 for the overlap (+3 trunk rings = 72 tris, bridge 16). Use the port where the junction is
  seen up close; keep the overlap for distant props (125a).

### Iteration 145a: ROUNDING THE PORT'S CORNERS: 30% IS THE SWEET SPOT (145_round_port)
144 plus one change: the hole's 4 corner verts are moved a fraction F of the way toward the removed centre vertex,
making the 8-vert hole rounder to match the branch's oval base ring. Same 162 tris, 0 slivers, 0 poles at every F.

| F | quads > 5° | max fold | max deviation (m) | quads > 0.005 m |
|---|---|---|---|---|
| 0 (144a) | 6 | 50.2° | 0.0071 | 6 |
| 0.15 | 12 | 28.6° | 0.0044 | 0 |
| **0.30** | 12 | **20.4°** | **0.0039** | 0 |
| 0.45 | 16 | 47.6° | 0.0074 | 10 |

- Lesson: matching the hole's shape to the ring's shape is what flattens a bridge: the worst bridge quad drops
  from 0.0071 m to 0.0039 m (about 1 px at 10 studs, 139a) at F 0.3.
- Lesson: moving a vertex warps EVERY quad that uses it. The count of slightly bent quads doubles (6 → 12) because the
  trunk quads outside the corners bend too; the worst one still improves. Past 0.3 the corners pull the trunk quads
  out of shape and both counts climb again (0.45: 10 quads over 0.005 m).
- Lesson: the corners move along a straight line, so they sink slightly below the round trunk (a chord). Moving them
  along the cylinder (keeping radius 0.2) may do better again: not tried.
- Rule: for a port, round the hole by moving its corners ~30% toward the centre; scan the factor and choose by the
  worst deviation, not by the number of bent quads.

### Iteration 146a: KEEP THE MOVED CORNERS ON THE SURFACE: ANOTHER 30% OFF THE WORST WARP (146_port_on_surface)
145 plus one change: after moving each port corner toward the centre, put it back on the trunk (radius 0.2, same z).

| F | 145: corners on a straight line (chord) | 146: corners re-projected onto the cylinder |
|---|---|---|
| 0.15 | 12 quads > 5°, 28.6°, 0.0044 m | 6 quads, 30.4°, 0.0049 m |
| **0.30** | 12 quads, 20.4°, 0.0039 m | **10 quads, 15.1°, 0.0027 m** |
| 0.45 | 16 quads, 47.6°, 0.0074 m (10 over 0.005) | 20 quads, 42.0°, 0.0061 m (6 over 0.005) |

All clean (0 slivers, 0 poles, 162 tris).
- Lesson: when you slide a vertex across a curved surface, slide it ALONG the surface. The straight move sank the corners
  below the trunk (a chord), which bent the trunk quads around them; re-projecting cut the worst warp from 0.0039 to
  0.0027 m (≈0.75 px at 10 studs, 139a) at the best factor.
- 0.3 stays the best factor either way; 144 → 146 together took the joint from 0.0167 m (ring not on the trunk) to
  0.0027 m, a 6× drop, with the same tri count.
- Rule (port recipe, 144–146): 3 rings around the junction, delete a 2×2 patch, round the hole by moving its corners 30% toward the
  centre ON the surface, project the branch's first ring onto the trunk, bridge. Check with max_quad_dev_m.

### Iteration 147a: THE PORT RECIPE HOLDS FROM A 90° TEE TO A STEEP 65° BRANCH (147_port_angles)
146's recipe (corners 30% in, on the surface) with the branch elevation E (0 = horizontal, a 90° tee) and the
port's ring spacing scaled to the branch's footprint: H = K × r / cos(E) (r 0.085; the oval the branch cuts in the trunk
is r tall at E 0 and r/cos E when tilted). 146 was E 45, K 1.25 (H 0.15).

| E \ K | 1.0 | 1.25 | 1.6 |
|---|---|---|---|
| 0° (tee) | 10.8°, 0.0026 m | 11.5°, 0.0026 m | 20.8°, 0.0037 m |
| 20° | 13.3°, 0.0026 m | 13.7°, 0.0026 m | 22.0°, 0.0037 m |
| 45° | 21.1°, 0.0028 m | 15.1°, 0.0027 m | 25.0°, 0.0040 m |
| 65° | 24.6°, 0.0036 m | 15.4°, 0.0030 m | 29.6°, 0.0047 m |

(max fold, max quad deviation). All 12 clean: 0 slivers, 0 poles, 0 open edges, none over 0.005 m.
- Lesson: one rule sizes the port for any branch angle: space the port rings at 1.25 × the branch's footprint
  (r / cos E). That gives the lowest or equal-lowest warp at every angle; too tall a port (1.6×) is always worst.
- Lesson: steeper branches cost more warp (0.0026 m at the tee → 0.0030 m at 65°), because the footprint gets long
  and narrow while the port stays two trunk columns wide. (Corrected by 148a: 2 rows still hold at 75° (0.0031 m); a 3-row port was
  much WORSE, so this guess was wrong.)
- Rule: port recipe = 144–146 + ring spacing H = 1.25 · r / cos(E).

### Iteration 148a: A TALLER PORT FOR STEEP BRANCHES IS WORSE; 2×2 HOLDS TO 75° (148_tall_port)
Rewrote the port as one parameterised build: 2 trunk columns × ROWS rows deleted, the branch gets 2·(2 + ROWS) sides so
its ring matches the hole (8 for 2 rows, 10 for 3), corners 30% in on the surface, ring spacing 1.25·r/cos E.
Sanity check: E 45, 2 rows reproduces 146a exactly (162 tris, 15.1°, 0.0027 m).

| elevation | 2 rows (8-sided branch) | 3 rows (10-sided branch) |
|---|---|---|
| 45° | 162 tris, 15.1°, 0.0027 m | 196 tris, 84.6°, 0.0086 m (3 quads > 0.005) |
| 65° | 162, 15.4°, 0.0030 m | 196, 100.6°, 0.0110 m (5) |
| 75° | 162, 15.4°, 0.0031 m | 196, 110.5°, 0.0126 m (5) |

All clean by the audit (warp is report-only), but 3 rows twists the bridge (85–110° folds).
- Lesson: matching the VERTEX COUNT of hole and ring isn't enough; their vertices must also be spaced alike around the
  loop. A 2 × 3 hole has 3 verts on each long side and 2 on each short side, while the branch ring's 10 are spread
  evenly, so the bridge pairs them off by up to a vertex and every bridge quad twists. A 2×2 hole (2 per side) matches
  an even 8-ring.
- Lesson: my 147a guess ("past 65° use 3 rows") was wrong and is corrected there: the 2×2 port is good to at least
  75° (0.0031 m, under a pixel at 10 studs).
- Rule: keep the port square in vertex count (2×2 for an 8-sided branch, 3×3 → 12 for a 12-sided one); to fit a
  long footprint, stretch the port's ring spacing, not its row count.

### Iteration 149a: UV-UNWRAPPING THE BRANCH JUNCTION: HAND SEAMS BEAT SMART UV, ONE OVERLAP LEFT (149_junction_uv)
The 146 junction (F 0.3, 162 tris) unwrapped two ways, both packed by model_check (margin 0.01):
(a) Smart UV Project, angle 66°; (b) hand seams + angle-based unwrap. Seams (60 edges): trunk back line (the column
facing away from the branch), both cap rims, the hole rim (so branch + bridge make one island), one underside line
along the branch and bridge (the lowest longitudinal edge per segment), the branch tip-cap rim.

| unwrap | islands | UV fill | density range (texel size, mean = 1) | overlapping pixels (256²) |
|---|---|---|---|---|
| Smart UV, 66° | 10 | 0.556 | 0.88 – 1.24 | 0 |
| **hand seams** | 7 | **0.764** | **0.98 – 1.06** | **33** |

- Lesson: seams placed by the shape (cut tubes along one hidden line, cut caps at the rim, cut a joined part at its
  joint) give far more even texel density (±6% vs −12/+24%) and 37% more of the texture used than the automatic
  unwrap, from 3 fewer islands.
- Lesson: the junction's natural cut is the HOLE RIM. The bridge belongs with the branch: it's the branch's flare,
  so its texture should flow from the branch, and the cut sits where the colours would change anyway.
- Not clean yet: 33 overlapping pixels in the hand unwrap, and 7 islands where I expected 5 (trunk, 2 caps,
  branch + bridge, tip cap). Probably the underside picker also cut through the bridge in a second place, and a flap
  folded over (UNVERIFIED: no UV render yet). Next: render the UV layout (the PNG path that 23_atlas used) and fix the picker.
- Rule: for tubes and junctions, mark seams by rule (back line, rims, joint) and check islands + overlap + density
  range; use Smart UV only for rocks and chunks with no clear tube structure.

### Iteration 150a: ONE CONNECTED SEAM PATH FIXES THE OVERLAP; THE FLARE TAKES THE STRETCH (150_seam_path)
149's underside picker took the lowest edge per axial slice, so its cuts didn't join into one line. 150 runs one
Dijkstra path over branch and bridge edges, from the lowest hole-rim vertex to the lowest tip-cap vertex
(cost = length × (1 + 8 × height)). Each island is measured separately (texel scale and the spread inside it).

| unwrap | islands (faces) | overlap px | flipped UV faces | fill | density range | worst island inside |
|---|---|---|---|---|---|---|
| 149 per-slice picker | 7 | 33 | – | 0.764 | 0.98–1.06 | – |
| **150 path, angle-based** | **5** (44 / 24 / 5 / 5 / 3) | **0** | 0 | 0.765 | 0.74–1.32 | branch+bridge 0.75–1.34 |
| 150 path, conformal | 5 | 0 | 0 | 0.767 | 0.76–5.3 | branch+bridge 0.85–5.96 |

- Lesson: a seam must be ONE connected line from rim to rim. Separate disconnected cuts make extra islands and folded
  flaps (149's 33 overlapping pixels). Build seams as graph paths, not per-slice picks.
- Lesson: the trunk, the caps and the tip each lay out flat (±1%); ALL the stretch sits in the branch+bridge island.
  The flare (bridge) is a curved patch that one cut can't flatten evenly: ±33% texel size. 149's "even" ±6%
  came from extra accidental cuts, which cost the overlap.
- Lesson: use angle-based, not conformal, for a flared island. Conformal blew the bridge up to 6× texel size.
- Next (UNVERIFIED): cut the bridge from the branch along the branch's base ring (6 islands). Expect each to flatten within ±10%,
  with the seam hidden in the joint crease.

### Iteration 151a: CUTTING THE FLARE OFF THE BRANCH GIVES A PERFECT UNWRAP (151_flare_cut)
150 plus one seam ring where the bridge faces meet the branch faces (the branch's base ring).

| unwrap | islands (faces) | overlap px | flipped | fill | density range |
|---|---|---|---|---|---|
| 150 (branch + flare one island) | 5 | 0 | 0 | 0.765 | 0.74 – 1.32 |
| **151 flare cut off** | 6 (44 / 16 / 8 / 5 / 5 / 3) | **0** | 0 | 0.763 | **0.99 – 1.00** |

- Confirmed the 150 guess, and better than expected: the 8-face flare and the 16-face branch each lay flat with
  NO measurable stretch (±1%), at the cost of one extra island and no loss of fill (0.765 → 0.763).
- Lesson: a junction unwraps cleanly as trunk | flare | branch | caps. Cut at BOTH rings of the flare (the hole rim and the
  branch base ring); both sit in the joint's crease, where a texture seam hides naturally.
- Seam recipe for tubes with a branch (149–151): back line on the trunk, cap rims, hole rim, flare/branch ring,
  ONE connected underside path (Dijkstra, cost by height) along the branch, tip-cap rim; angle-based unwrap.
- Not verified: how the seams look with a real texture (no render with a checker map yet).

### Iteration 152a: CHECKER TEST OF THE 151 UNWRAP + TWO NEW NUMBERS (152_checker)
151's unwrap under a 16×16 checker (UV map → checker → base colour), rendered, plus two numbers density_range can't see.
- **Anisotropy** (per face: the largest UV/3D edge scale ÷ the smallest; 1.0 = squares stay square): median 1.00, p90 1.00,
  max 1.01. Density (area) and shape (aspect) are both clean, so the trunk, flare and branch are developable enough
  to lie flat once cut at both flare rings.
- **Seams**: 7.17 m total, 68% on hidden faces (normal pointing away from the branch side, or downward).
- Render (col_persp): checks are the same size on the trunk and the branch and stay square across the joint. Seams are
  only visible as a checker phase jump at the hole rim and on the cap rims, as planned.
- Lesson: check UVs with THREE numbers: overlap (0), density_range (≈1) and anisotropy (≈1). A unwrap can pass
  density yet stretch squares into rectangles; anisotropy catches that (worth adding to model_check, UNVERIFIED on other models).
- Lesson: a 68% hidden-seam share is the honest score for a tube junction. The cap rims and the hole rim can't hide;
  put them where material changes anyway (bark ↔ cut wood, trunk ↔ branch).

### Iteration 153a: ANISOTROPY ADDED TO model_check, TESTED ON OLD MODELS (153_aniso_check)
`uv_report` now also gives `aniso_p90` and `aniso_max` (per face: the largest UV/3D edge scale ÷ the smallest; 1.0 = squares stay square).
Re-run on older practice models:

| model | density_range | aniso p90 / max | overlap px |
|---|---|---|---|
| 149 Smart UV | 0.88 – 1.24 | 1.27 / 1.39 | 0 |
| 149 hand seams | 0.98 – 1.06 | 1.01 / 1.08 | 33 |
| 151 flare cut | 0.99 – 1.00 | 1.00 / 1.01 | 0 |
| **121 rope arc (sweep UV)** | 0.87 – 1.13 | **7.05 / 7.38** | 0 |
| 114 cone frustum | 1.00 – 1.00 | 1.01 / 1.01 | 0 |
| 23 atlas crate / barrel / sack | 0.56–1.3 / 0.86–1.14 / 0.81–1.24 | 1.41 / 1.24 / 1.41 | 0 |

- Lesson: anisotropy found a real defect that density missed. The 121 rope's density looked fine (±13%), but its squares are
  stretched 7× in one direction: its U runs along the rope in 0–1 while V wraps the circumference in 0–1, so
  the long rope is squashed lengthwise. Fix (UNVERIFIED): scale U by length / circumference before packing, or tile the texture along U.
- Lesson: Smart UV and box-style unwraps sit around 1.25–1.4 anisotropy; hand seams on developable shapes reach 1.0–1.1.
  Gate: aniso_p90 ≤ 1.3 for hero props, flag anything over 2.
- 100_radial_uvs printed no UV report (its build may not keep a UV layer under this run; not checked).
- PRACTICE PAUSED here at the user's request (2026-12-09).
