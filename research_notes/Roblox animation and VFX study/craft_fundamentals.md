# Character Animation Craft Fundamentals (for code-keyframed Roblox R15)

Scope: what makes character animation good, how pros work, turned into rules a beginner can apply when writing keyframes in code. Research note, 2026-11-30.

Source-access note: animationmentor.com, docs.blender.org and animationpodcast.com refused automated fetches (403/429). Claims from those sites come from search-result snippets, not full reads, and are flagged "(snippet)". Numbers marked **[estimate]** are widely repeated practitioner rules of thumb that I could not tie to a fetched primary source. Treat them as starting values to tune, not as sourced facts.

---

## 1. The 12 principles in practice: concrete rules

### Takeaway
Most of what reads as "good" comes down to **spacing** (how far a part moves each frame), **offset** (parts do not start or stop together) and **arcs**. Adding keys does not fix bad spacing. Moving the keys you already have usually does.

### Cited Findings
**Timing vs spacing**
- Timing is how long an idea or action stays on screen (the rhythm). Spacing is the distance a part moves from one frame to the next — [Toniko Pantoja via Cartoon Brew](https://www.cartoonbrew.com/educational/six-animation-mix-ups-toniko-pantoja-215186.html)
- More in-betweens only make motion smoother when they are well spaced. Too many can make it "floaty". Fewer, well-spaced drawings with deliberate holds can hit harder — [Cartoon Brew / Pantoja](https://www.cartoonbrew.com/educational/six-animation-mix-ups-toniko-pantoja-215186.html)
- Timing follows time = distance / speed. A punch over 2 frames reads faster than the same punch over 5 — [Game Developer, Cooper's *Game Anim* excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)

**Slow-in / slow-out as spacing charts**
- Slow-in/slow-out is one specific spacing pattern for starting and stopping naturally. Animation Mentor's charts use keys at frames 1 and 17 and vary only the in-betweens. Changing how many in-betweens bunch near a key makes the ease gentler or sharper. Even spacing equals linear tangents (snippet) — [Animation Mentor](https://www.animationmentor.com/blog/slow-in-and-slow-out-the-12-basic-principles-of-animation/)
- Practice drill: keys at frame 1 and frame 13 (12 frames of timing). Try three versions by changing only the spacing: even, eased, and sudden stop — [Cursa Character Animation Starter Kit](https://cursa.app/en/page/character-animation-starter-kit-timing-spacing-and-ease-without-over-complication)
- A hard stop is a spacing decision. Use large gaps going in, then a near-zero gap on the stop frame. Check the last 3 to 4 frames before any stop. If the gaps collapse too early it feels mushy. If they collapse too late (or never) it feels like sliding — [Cursa](https://cursa.app/en/page/character-animation-starter-kit-timing-spacing-and-ease-without-over-complication)
- A "hit" head turn over 17 frames: small early gaps, a big jump around frames 10 to 14, then a sharp collapse into frame 17. A plain ease-in/out version puts frame 9 slightly *under* halfway — [Cursa](https://cursa.app/en/page/character-animation-starter-kit-timing-spacing-and-ease-without-over-complication)
- Light vs firm hand gesture over 21 frames (keys 1, 11, 18, 21). Light: fairly even spacing from 1 to 11, then a long slow-in from 11 to 21. Firm: small gaps from 1 to 11, bigger gaps from 11 to 18, then a short, sharp slow-in from 18 to 21 — [Cursa](https://cursa.app/en/page/character-animation-starter-kit-timing-spacing-and-ease-without-over-complication)
- For game weight, a **fast-in, slow-out** pattern often sells it (for example, a sword swing that eases back to idle). An instant start can look weightless, so put the weight in the follow-through, not the startup — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)

**Overlap / follow-through / successive breaking of joints**
- Successive breaking of joints: force travels outward from the root, shoulder then elbow then wrist then fingers. The same order applies going up and coming down. In a point, the elbow dips first, the wrist leads forward, and the hand and fingers arrive last — [Brian Lemay, Animation School notes](https://brianlemay.com/Pages/animationschool/animation/1stsemesteranimation/successivebreaking.html)
- Overlap workflow: put a joint's peak a few frames after the base stops, and offset each joint's keys "by a couple of frames". Compare the curves in the graph editor so the offsets form a smooth wave down the chain (snippet) — [Animation Mentor overlap/pendulum tutorial](https://www.animationmentor.com/?p=96605)
- Stagger body parts in game moves (head and torso lead, arm trails, then snaps). Avoid everything arriving on the same frame — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- How much a loose part drags depends on its perceived mass and stiffness. Stiffer parts drag less, softer parts drag more. When the lead mass stops suddenly, its inertia passes into the looser parts — [vectree summary via search](https://vectree.io/c/follow-through-and-overlapping-action)
- Overlap (lagged parts) is a different thing from secondary action (a layer of attitude on top, such as the "pep" in a walk) — [Cartoon Brew / Pantoja](https://www.cartoonbrew.com/educational/six-animation-mix-ups-toniko-pantoja-215186.html)
- **[estimate]** Typical offset at 30 fps: 1 to 2 frames per joint going outward for a stiff or fast body, 2 to 4 frames for a loose or heavy one. Over a whole chain (hip to hand), the end usually lands 3 to 6 frames after the root. This is consistent with "a couple of frames" per joint above.

**Anticipation**
- In games, anticipation is a trade-off. Designers want as little as possible, animators want more. Too little feels weightless, too much feels unresponsive. Enemy (telegraphed) attacks get longer anticipation so players can react. Scale the windup with the damage (risk vs reward) — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Attacks break into three phases: anticipation, attack, recovery. The hit itself is tuned to feel instant, and active hitboxes may last only a few frames — [Game Developer, Dark Souls 3 attack anatomy](https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3)
- Particles, squash/stretch and flashes can stand in for some anticipation frames on player attacks — [itch.io dev comment via search](https://itch.io/post/11697544)
- Heavier actions need more anticipation, wider stances and more time in transition poses — [AnimSchool / Animation Mentor search snippets](https://blog.animschool.edu/tag/animating-force/)
- **[estimate]** Player attack at 30 fps: windup about 3 to 6 frames (0.1 to 0.2 s), strike 1 to 3 frames, recovery 8 to 20 frames that the player can cancel. Enemy or boss telegraph: 12 to 30+ frames (0.4 to 1 s). Non-combat anticipation is commonly about 1/3 to 1/2 the length of the main action.

**Holds and moving holds**
- A moving hold keeps subtle motion going while the pose still reads. It usually drifts from one extreme toward a similar, slightly more exaggerated extreme, held long enough to read — [search summary of Williams; anim.works "Art of the Hold"](https://anim.works/?p=25924); [O'Reilly, Blender 2.5 Character Animation "Hold, but not still"](https://www.oreilly.com/library/view/blender-25-character/9781849513203/ch09s03.html)
- A hold of about 1 to 3 frames can be made by tightening spacing instead of freezing the pose. Two very close frames in a row read as a beat of thought — [Cursa](https://cursa.app/en/page/character-animation-starter-kit-timing-spacing-and-ease-without-over-complication)
- Hold strong poses in recovery so the player can read the move. Hang at the apex of a jump. Accentuate a pose by holding it longer — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- **[estimate]** Moving-hold drift: 2 to 5% of the pose change (a few degrees of rotation on spine and arms) over 6 to 20 frames. A dead freeze in 3D reads as "the animation stopped" after about 6 to 8 frames.

**Ones vs twos**
- Williams is widely quoted: "use twos for normal actions and ones for very fast actions". Most of Snow White is on twos, with ones for accents (search snippet; check the book for exact wording) — [animationpodcast.com "Ones and Twos"](https://animationpodcast.com/?p=34); [iD Tech](https://www.idtech.com/blog/what-does-animating-on-ones-twos-and-threes-mean)
- Inference for Roblox: the engine interpolates every rendered frame, so "twos" only exists as a *style* (stepped/Constant poses). Smooth 3D game motion is effectively always "on ones". Stepped poses are a deliberate anime/stop-motion look.

**Squash and stretch on rigid bodies**
- Preserve volume: stretch on one axis means squash on the others. Many engines do not scale bones, so stretch is sold by extending limbs at takeoff and landing instead — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Squash is not the only way to show weight. Timing, overlap, spacing and eases also carry it — [Cartoon Brew / Pantoja](https://www.cartoonbrew.com/educational/six-animation-mix-ups-toniko-pantoja-215186.html)

**Arcs**
- Motion should follow natural arcs. Breaking one on purpose (the head lags, then snaps after a punch) adds realism. Unintended arc breaks look wrong when a move is repeated many times in play — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Make arcs intentional during polish (snippet) — [AnimSchool spline tag](https://blog.animschool.edu/tag/animation-spline/)

### Inferences
- R15 joints rotate, so the end of every limb already moves on an arc. In code, arcs fail in two places: (a) the **root (HumanoidRootPart / LowerTorso translation)** moving in straight lines between keys, and (b) a big rotation split across two keys that interpolate through an unexpected path (quaternion shortest path). Add a breakdown key whenever a limb rotates more than about 90 degrees between keys **[estimate]**, and make the root's vertical position trace a curve (for example, an up-bump breakdown on any lateral move).
- Offsetting in code is cheap: generate each joint's key times as `t_root + i * offset` going out the chain (LowerTorso, UpperTorso, Head / UpperArm, LowerArm, Hand). This is the single highest-value trick for code-written animation.

### Gaps
- I found no fetched primary source giving exact per-joint offset frame counts, anticipation frame counts or moving-hold amounts. The values above are estimates.

---

## 2. Posing

### Takeaway
A strong pose has one clear line of action (C or S curve), reads as a silhouette, puts the centre of gravity over its support (or visibly not, if falling), and is asymmetrical: the hips and shoulders tilt against each other, and the left and right sides differ.

### Cited Findings
- The line of action is an imaginary line through the pose, usually a broad C or S curve, showing direction and how force is applied — [UW CSE 458 Posing project](https://courses.cs.washington.edu/courses/cse458/10au/content/projects_458/project6a/index.html) (the PDF needs a login; summary via search)
- The line of action also tells the viewer where the character is headed — [AnimSchool pose-appeal tag](https://blog.animschool.edu/tag/pose-appeal/)
- Critique a pose on four points: meaning, silhouette, line of action, contrapposto. Symmetrical poses with no weight shift feel dead. For strong actions (a punch), align the line of action with the direction of force and exaggerate it (snippet) — [Animation Mentor](https://www.animationmentor.com/?p=96066)
- Contrapposto: counter-rotate hips and shoulders. The hip on the weight-bearing side goes up while the opposite shoulder dips — [Tripo3D body-kinesthetic workflow](https://www.tripo3d.ai/uk/blog/explore/body-kinesthetic)
- A small pelvis shift can change the silhouette enough to stop a figure looking rigid — [PoseMyArt standing-pose guide](https://posemy.art/blog/drawing-standing-poses-guide/)
- Block the primary line of action first, check the silhouette before adding detail, then check silhouette and centre of mass on the final pose — [Tripo3D](https://www.tripo3d.ai/uk/blog/explore/body-kinesthetic)
- Weight stays on the grounded foot until the other foot lands. The centre of gravity travels on an arc, not a straight line — [UAL student Maya project](https://nicole.myblog.arts.ac.uk/?p=226)
- If a character's centre of gravity stays comfortably balanced while lifting, the object will not look heavy. The balance has to look strained — [heavy-object search results, Animation Mentor/AnimSchool snippets](https://www.animationmentor.com/?p=89314)
- Straight-vs-curve design: combining curved and straight lines in a pose (for example, fingers reacting to an object's weight) makes it read as realistic — [80.lv, Tyler Gogan tip](https://80.lv/articles/a-quick-tip-on-adding-weight-to-your-3d-animations). Solid drawing includes "straights versus curves" and asymmetry — [Cartoon Brew / Pantoja](https://www.cartoonbrew.com/educational/six-animation-mix-ups-toniko-pantoja-215186.html)
- Clear silhouettes distinguish characters, and appeal relies on simple, readable poses — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Use thumbnails to plan and communicate poses — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Twinning is mostly a lack of overlap and contrast. *Twinned timing* (both sides moving on the same frames) is far more common than twinned poses. The rule can be broken on purpose (snippet) — [Animation Mentor, Shawn Kelly](https://animationmentor.com/?p=4836)
- Further depth: power centre, line of action, contrapposto and serpentine line as one system — [Fonseca thesis (CORE)](https://core.ac.uk/download/46664308.pdf)

### Inferences (R15-specific)
- Pose checklist for a code-authored R15 key **[estimate values]**:
  - Hips (LowerTorso) and shoulders (UpperTorso) counter-tilt by 5 to 15 degrees on Z, plus a small Y twist in opposite directions.
  - Head is not level with the shoulders: a 3 to 10 degree tilt or turn.
  - Left and right arms differ in at least two axes. Left and right knees bend different amounts.
  - The weight-bearing foot sits under the LowerTorso's ground projection.
  - The spine (Waist joint) bends into the C/S curve instead of staying straight.
- Check silhouettes from the gameplay camera (behind and above, roughly 10 to 15 studs away), not from the front. A pose that reads from the front can vanish from behind.
- Blocky R15 parts make straight-vs-curve contrast easy: one straight limb (the supporting leg, or a punching arm locked out) against a curved chain (the spine, the other arm) reads strongly.

### Gaps
- The UW posing PDF and the Animation Mentor pose article could not be fetched in full.

---

## 3. Workflow

### Takeaway
Pros work pose-to-pose: plan (reference, thumbnails), then block in stepped keys (key poses, extremes, breakdowns), then spline, then fix spacing and arcs in the graph editor, then polish (offsets, overlap, moving holds). Games favour pose-to-pose because moves get retimed and cut.

### Cited Findings
- Use pose-to-pose for most game animation: block key poses first, then refine in passes, because animations often get changed or cut. Treat mocap as a starting point and retime it with key poses — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Sir Wade Neistadt's stages: planning, blocking, blocking-plus, splining/refining, polish. He stresses that there are many valid workflows — [Skillshare course pages](https://www.skillshare.com/en/classes/3d-animation-in-blender-use-blocking-for-simple-splining-and-refining/799675854). He also has a downloadable "Animation Planning Worksheet" for main poses and key details (contents not seen) — [Skillshare pose-to-pose class](https://www.skillshare.com/en/classes/3d-animation-basics-in-blender-use-the-pose-to-pose-workflow/1980944041)
- Polish runs from broad to specific. Fix technical issues early in polish (snippet) — [Animation Mentor](https://www.animationmentor.com/?p=100828)
- Fix a pop by redistributing existing keys, not by adding more. Extra keys hide the spacing problem. Move the previous key 1 to 2 frames earlier or later to change the final gap. Keep the last gap small but non-zero unless you want a hard hit. Add a breakdown only when the arc or turn is unclear, and only after adjusting spacing — [Cursa](https://cursa.app/en/page/character-animation-starter-kit-timing-spacing-and-ease-without-over-complication)
- Rotoscoping (tracing footage) differs from heavy reference (studying footage and posing from scratch). Pros use reference heavily — [Cartoon Brew / Pantoja](https://www.cartoonbrew.com/educational/six-animation-mix-ups-toniko-pantoja-215186.html)
- In games, set a frame where the player regains control before the clip ends. The follow-through still plays out if there is no new input — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Blend pitfalls: a long crossfade into a clip that opens with a windup hides the anticipation. Author key poses so they start after the incoming blend has taken over. If the outgoing clip ends before the blend finishes, it freezes and causes a speed discontinuity — [Game Developer, common mistakes in game animation](https://www.gamedeveloper.com/programming/common-mistakes-in-game-animation)
- When stretching motion (for a longer jump, say), scale the existing velocity curve. Do not add constant extra motion, which makes still frames slide — [same](https://www.gamedeveloper.com/programming/common-mistakes-in-game-animation)

**Key types (standard terminology, [estimate] on the numbers)**
- *Keys / storytelling poses*: the poses that tell the action. *Extremes*: the furthest points of a motion. *Breakdowns*: the in-between pose that decides **how** you get from one key to the next (path, arc, which part leads). *In-betweens*: the remaining fill, which the engine interpolates in 3D.
- How a breakdown changes the feel: put the breakdown pose closer to the first key (favouring it) and the motion starts slowly and finishes fast (a snap). Favour the second key and it starts fast and settles slowly. Push the breakdown off the straight path (a dip, or a lead by the wrist or head) to create the arc and the overlap. This is consistent with the spacing-chart material above.
- **[estimate]** Key density for game clips at 30 fps after polish: about 4 to 10 keys per second on the main body controls (root, torso, head). Limbs can be sparser. Combat moves are dense around contact and sparse in recovery. A blocking pass is usually 1 key per 4 to 8 frames.

**Graph editor cleanup** (Blender docs blocked; standard practice, flagged as inference)
- Bezier "Auto" handles can overshoot past a key value. "Auto Clamped" (Blender's default) stops overshoot on keys that are local peaks. Use "Vector" or Linear only for deliberate mechanical or impact frames. Use stepped/Constant only in blocking. (My knowledge of Blender; the doc page returned 403.)
- Gimbal flips: Euler curves jumping by about 360 degrees, or a sudden reversal, between two keys. Fix with Euler filter / discontinuity cleanup, or key in quaternions. In Roblox, Pose CFrames interpolate as rotations, so a pose more than 180 degrees from the previous one takes the short way round. Add a breakdown key.

### Inferences (Roblox code keyframing)
- Map to Roblox: each Keyframe's Pose has `EasingStyle` (Linear, Constant, Cubic, Elastic, Bounce, plus newer CubicV2) and `EasingDirection`. Block with **Constant** to judge poses and timing, then switch to Cubic/CubicV2 for splining. Elastic and Bounce are "free overshoot" and look cheap on a whole body. Keep them for small parts and settles, if anywhere.
- Roblox easing applies **per segment between two keys**, so you cannot see a spline curve. Control spacing by placing breakdown keys and choosing ease direction per segment, as in the hand-drawn spacing charts. A one-sided fast-in-slow-out = EasingDirection In on the approach segment (accelerating into contact) and Out on the departure segment.

### Gaps
- No fetched source gave official keys-per-second guidance for game clips. The Blender manual and Wade's worksheet could not be read.

---

## 4. How animators critique: common notes + self-review checklist

### Takeaway
The recurring notes are: floaty (no weight or contact), twinning (timing more than pose), everything moving at once (no lead/follow hierarchy), pops (bad spacing at the end of a move), broken arcs, dead holds, weak or unclear poses, and in games, sluggish response.

### Cited Findings
- Floatiness comes from no proper connection between the character and the environment, and from forgetting that movement has weight and consequence — [School of Motion](https://schoolofmotion.com/blog/new-to-2d-character-animation-here-are-the-most-common-mistakes-and-how-to-avoid-them)
- Too many evenly spaced in-betweens read as floaty — [Cartoon Brew / Pantoja](https://www.cartoonbrew.com/educational/six-animation-mix-ups-toniko-pantoja-215186.html)
- Twinning = missing overlap and contrast. Twinned timing is the common form — [Animation Mentor, Shawn Kelly (snippet)](https://animationmentor.com/?p=4836)
- Body-mechanics beginner mistakes list, including a "Think spring" section (contents not retrieved) — [Animation Mentor, Brian Mendenhall (snippet)](https://animationmentor.com/?p=4527)
- Pops come from spacing collapsing badly in the last 3 to 4 frames. Three-frame weight check at the fastest point: equal gaps = light or mechanical; a larger middle gap = a push or throw; sharply shrinking gaps = a heavy catch or impact — [Cursa](https://cursa.app/en/page/character-animation-starter-kit-timing-spacing-and-ease-without-over-complication)
- Secondary action must "support and not muddy" the primary action — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Exaggeration levels should stay consistent across a project — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Further lists: [Animator Island "25 fastest ways to fail"](https://www.animatorisland.com/the-25-fastest-ways-to-fail-at-animation/); [Animation Apprentice "five common junior mistakes" (2025)](https://www.animationapprentice.org/blog/five-common-mistakes-made-by-junior-animators-and-how-to-fix-them-5-nov-2025.html) (not fetched)

### Self-review checklist (synthesised from the above; numbers are [estimate])
1. **Read test**: with sound off, from the game camera, at full speed, can you name the action and the mood in one viewing? Play the stepped (Constant) version: does each key read as a strong silhouette?
2. **Line of action**: does every key have a single C or S? Is any key straight and stiff by accident?
3. **Twinning**: are left/right arms or legs mirror images, or keyed on the same frames? Offset one side by 1 to 3 frames and change one angle.
4. **Hierarchy**: what leads? Usually the hips/root (or the head when looking or reacting). Do the outer parts arrive 1 to 3 frames later per joint? Does *everything* start on frame X? If so, stagger it.
5. **Spacing**: scrub the last 4 frames into every stop. Is there a pop (big last gap) or mush (gaps die too early)? Does the fastest point of an attack carry the biggest gap?
6. **Arcs**: trace the head, hands and root. Are they curves? Are any break points deliberate?
7. **Weight**: does the root drop before a jump, a strike or a lift? Is there a compression on landing and an overshoot-and-settle in the hips? Is the centre of gravity over the support foot?
8. **Holds**: does any pose freeze dead for more than about 6 frames? Make it a moving hold.
9. **Contact**: do feet slide or float? Does the root sink into impacts?
10. **Game feel**: windup short enough for a player move? Is there a cancel/regain-control frame? Does the clip still read after a 0.1 to 0.2 s blend in?
11. **Consistency**: is exaggeration similar to the other moves in the set?

### Gaps
- Specific critique notes from 11 Second Club, Jason Ryan and Wade could not be fetched. The checklist synthesises the sources above plus common practice.

---

## 5. Weight and physics

### Takeaway
Weight lives in timing and spacing: heavy things are slow to start, slow to stop, show strain, and dump energy into an impact plus settle. Light things change speed quickly and drag little. The root and hips (or the head) lead, and the joints break in succession behind them.

### Cited Findings
- Heavier objects take more force and more time to accelerate and decelerate. Pick up a bowling ball much slower than a basketball — [SIGGRAPH HyperGraph, Timing and Motion](https://education.siggraph.hosting.acm.org/static/HyperGraph/animation/character_animation/principles/timing.htm)
- Heavy objects get a long slow-in to get moving and a short slow-out. On impact, the heavier object releases more kinetic energy — [UAL student physics blog](https://michaelabrucknerblog.myblog.arts.ac.uk/2021/10/14/animation-physics/) (student source, low authority)
- Heavy lifts need more anticipation, wider stances, more time in transition, and visibly strained balance — [Animation Mentor / AnimSchool snippets](https://blog.animschool.edu/tag/animating-force/)
- The root/torso is the lead mass. Its inertia carries into looser parts when it stops — [vectree](https://vectree.io/c/follow-through-and-overlapping-action)
- The gap between a loose clown and a precise soldier or robot is largely joint tension vs relaxation — [Neff & Fiume, Modeling Tension and Relaxation (UC Davis)](https://www.cs.ucdavis.edu/~neff/papers/relax.pdf)
- Fast in, slow out sells weight in game moves. The head lags, then snaps, after a punch — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Extend limbs at takeoff and landing to sell stretch without bone scaling. Hang at the jump apex — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)

### Inferences / rules of thumb ([estimate], 30 fps)
- **Gravity spacing**: falling objects cover distance in odd-number ratios (1:3:5:7 per equal time step, from constant acceleration). At the apex, keys bunch together. Near the ground the gaps are largest. Use EasingDirection Out (decelerating) going up and In (accelerating) coming down for the root's Y.
- **Landing (character)**: contact frame, then a compression ("down") 2 to 4 frames later with the root at its lowest (knees bent, torso pitched forward, arms carry on down 1 to 2 frames after the torso), then recovery up over 4 to 8 frames with a small overshoot and settle. Heavy: deeper down, longer (6 to 10 frames), smaller overshoot. Light: shallow, 2 to 3 frames, quick bounce.
- **Heavy vs light knobs**: heavy = longer anticipation, slower accel *and* decel, larger root drop, overlap offsets 2 to 4 frames, small overshoot, long settle. Light/quick = short anticipation, snappy fast-in, offsets 1 to 2 frames, bigger bouncy overshoot.
- **Impact**: arrive with the largest gap (no ease-in on the hitting limb), then 1 to 3 frames of near-hold on contact (pairs with hitstop), then follow-through past the target, then a recovery ease-out.
- **Who leads**: locomotion, turns and strikes = hips/root lead. Looks, reactions and "noticing" = eyes then head lead, body follows 2 to 4 frames later. A hit reaction = the struck part leads, the rest drags.

### Gaps
- No fetched source gave frame counts for landing compression or settle. The CMU heavy/light ball lesson page had no numbers.

---

## 6. Appeal and exaggeration for faceless blocky characters

### Takeaway
With no face, emotion comes from the **head angle, spine curve, shoulder height, arm and hand shapes, stance width and timing**. Push poses further than feels natural, hold the key ones longer, and keep a clear silhouette.

### Cited Findings
- Appeal is charisma or personality, not prettiness — [Cartoon Brew / Pantoja](https://www.cartoonbrew.com/educational/six-animation-mix-ups-toniko-pantoja-215186.html)
- Make motion hyper-real: accentuate poses and hold them longer. "Plus" actions so they read from a distant camera. Keep exaggeration consistent — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Secondary action (attitude layered on top, such as the pep in a walk) carries personality — [Cartoon Brew / Pantoja](https://www.cartoonbrew.com/educational/six-animation-mix-ups-toniko-pantoja-215186.html)
- Pauses show a character thinking — [Game Anim excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Clear silhouettes and simple poses read best — [same](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)

### Inferences (R15 emotion vocabulary, [estimate])
- **Confident/aggressive**: chest up (UpperTorso pitched back 5 to 10 degrees), chin slightly down, wide stance, elbows out, fast-in timing, sharp stops.
- **Sad/tired**: head down 15 to 30 degrees, shoulders forward and down, spine C-curve forward, narrow stance, slow even timing, long holds.
- **Happy/excited**: head up, arms high and away from the body, bounce in the root (vertical overshoot), quick timing with overshoot.
- **Fear/surprise**: a quick backward lean (head and torso pull back first), arms up near the chest, a sharp take then a hold.
- **Curious/thinking**: head tilt 10 to 20 degrees on Z, weight on one leg, a hand near the head, moving hold.
- Exaggerate about 1.3 to 2x what looks "right" in the editor viewport. Game cameras are far away, and the clip will blend with others, which softens extremes.
- Hands are blocky on R15 (single parts), so the whole arm line has to carry gesture. Use the LeftHand/RightHand joint rotation (wrist break) for accents.

### Gaps
- No source specific to faceless or blocky-character acting was found. This section is inference built on the general principles.
