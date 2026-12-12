# Roblox Animator Practice (community playbook, 2024-2026)

Research date: 2026-11-30. Sources are mostly DevForum threads (informal community advice) plus official Roblox docs. Very little first-party material exists from the battlegrounds studios themselves; where a point is my inference rather than a sourced fact it is in an Inferences block.

## 1. Tools and workflows: Moon Animator 2, Roblox Animation Editor, Blender

### Takeaway
Moon Animator 2 is the default tool most working Roblox animators know (rig select, key joints, tracks, scrub, refine). It adds easing styles the engine lacks by baking extra in-between keyframes, has camera CFrame and FOV keying for cutscenes, Easy Weld for rigging, a Character Inserter and markers, and exports a KeyframeSequence. Blender is used when body mechanics or cinematics need more control (graph editor, IK), at the cost of a conversion step.

### Cited Findings
- Built-in Animation Editor easing styles: Linear, Constant (snap, no interpolation), CubicV2, Elastic, Bounce. Directions: In, Out, InOut. Animations run at 30 fps and the timeline reads seconds:frames, so 0:15 is half a second. Priorities from high to low: Action4, Action3, Action2, Action, Movement, Idle, Core. — [Roblox docs: Animation Editor](https://create.roblox.com/docs/animation/editor)
- "Currently, Roblox only supports 5 out of the 11 existing easing styles for animations". Moon Animator adds others such as Sine by inserting extra in-between keyframes. — [DevForum: Add the missing Easing Styles](https://devforum.roblox.com/t/add-the-missing-easing-styles-for-animations/2397709)
- Moon's easing is described as making "a bunch of keyframes to make easingstyles". One explanation users give for Moon animations looking less smooth than Blender ones. Workaround offered: add keys either side of a sharp key, then delete the sharp key. — [DevForum: Moon Animator is not as smooth as Blender?](https://devforum.roblox.com/t/moon-animator-is-not-as-smooth-as-blender/2186238)
- Moon 2 workflow (unofficial guide): easing is set per keyframe (select key, pick type, confirm) and works on CFrame keys too. Camera CFrame keys support cutscenes, and the guide suggests a FOV of about 20-50 for scenes. Subtitles are keyed with Constant easing. Character Inserter lives in the Plugins tab (the author recommends R6). Easy Weld welds and rigs complex models, used alongside RigEdit. Markers: enable the marker track on an item, then numpad * to add. — [DevForum: Getting Started with Moon Animator 2](https://devforum.roblox.com/t/getting-started-with-moon-animator-2-unofficial/476330)
- Same guide: Moon CFrame and Size animations (loose parts) do not export as Roblox animations and "require scripts". Only Motor6D rig animation exports for gameplay. So anything you want to animate in-game (weapons, VFX parts) must be rigged with Motor6D. — [same](https://devforum.roblox.com/t/getting-started-with-moon-animator-2-unofficial/476330)
- Export All writes a KeyframeSequence into the place (commonly ServerStorage), which you then upload. — [Nilo guide](https://nilo.io/articles/export-moon-animator-animation-roblox); [DevForum: How to Export Using Moon Animator 2](https://devforum.roblox.com/t/how-to-export-using-moon-animator-2/2092413)
- One guide's split of the tools: Moon for "tighter control over performance-style motion and more elaborate timelines", Blender "when the movement itself needs external animation craftsmanship", since Blender "adds conversion overhead". (A vendor page, so somewhat biased.) — [Eclipse Animator vs Moon](https://eclipseanimatorroblox.wiki/comparisons/vs-moon-animator)
- Fan battlegrounds content creators credit "Blender - Backgrounds / Roblox Studio / Moon Animator Plugin - Animated r6 characters". TSB-style skill tutorials teach in Moon. — [YouTube TSB video description](https://m.youtube.com/watch?v=dOXGXWb5C0U); [TikTok TSB animation tutorials](https://www.tiktok.com/discover/how-to-add-a-strongest-battleground-animations-in-your-game)
- Blender route: the long-running "Blender rig exporter/animation importer" plugin exports a Studio rig, builds a matching armature in Blender, and imports the animation back. Reported pain points: R15 arm bone offsets, welds looking broken in Blender, and Blender version breakage (4.3 unsupported at one point). No good public IK R15 rig, so "you need to make your own IK rig". — [DevForum thread 34729](https://devforum.roblox.com/t/blender-rig-exporteranimation-importer/34729?page=88)
- To animate tool parts (guns, knives) you add Motor6Ds between the hand and the tool parts. — [DevForum: How to animate Tool Parts](https://devforum.roblox.com/t/topic/359484/1)

### Inferences
- For combat the practical stack is Moon 2 for fast in-Studio blocking with the real weapon/VFX rig, plus Blender (with a custom IK/Rigify-style control rig) for hero moves and cutscenes. This matches the user's existing R15 Rigify pipeline.
- Moon's Back/Elastic/Quart etc. are baked to many keys, so use them deliberately. If you hand-key in Blender, Bezier F-curves give the same overshoot with fewer keys.

### Gaps
- No official Moon Animator 2 docs found listing its exact easing set. My training knowledge says it mirrors Roblox's full EasingStyle enum (Linear, Constant, Sine, Quad, Cubic, Quart, Quint, Expo, Circ, Back, Elastic, Bounce), but that is unverified here.
- No source confirms which tools TSB, Jujutsu Shenanigans, Heroes Battlegrounds or UBG's own animators use.

## 2. Posing blocky R6/R15 bodies

### Takeaway
Blocky rigs look stiff unless you push the poses. Exaggerate beyond real life, drive anticipation through the torso and head, fake missing joints on R6 (detach limbs, treat the hip as the knee), and make limbs lag the body so motion follows arcs. Straight-line keys between poses read as "robot".

### Cited Findings
- R6 has no knees or elbows. "Pretend that the knees for the R6 rig is located at the hip", and the same idea applies to arms. Detaching a limb from the body to exaggerate is "totally fine". Use the torso and head for anticipation, start movement slowly and end fast, add a small recoil. — [DevForum: Advice for positioning R6 limbs](https://devforum.roblox.com/t/advice-for-positoning-r6-limbs-while-animating/1533251)
- To show a punch wind-up on R6, move the whole arm to where a real forearm would be, which disconnects the shoulder from the torso. Stay on R6 because "good animation principles still apply" and R15's extra parts are harder for newer animators (another reply argued for R15). — [DevForum: improve impact of these anims](https://devforum.roblox.com/t/how-could-i-improve-on-the-impact-of-these-anims/1741255)
- Lag between body parts: "the upper body should lurch forward a frame or two behind the punching arm". Add follow-through and a recoil instead of cutting the move off. — [same thread](https://devforum.roblox.com/t/how-could-i-improve-on-the-impact-of-these-anims/1741255)
- Arcs: "If the movement of your character makes arcs, you are doing it well. Otherwise, you are probably making a robot." Avoid "twinning" (keys in straight lines with no in-betweens). Every part except the root gets follow-through and overlap. Push poses further than real life. Key poses first ("goals"), then the in-betweens. — [Jespone's guide to animations](https://devforum.roblox.com/t/jespones-guide-to-animations/225752)
- Recorded beginner errors: arms swinging far too high in a walk, overemphasised arm movement. — [DevForum feedback threads](https://devforum.roblox.com/t/walk-cycle-animation/1657081)

### Inferences
- R6 vs R15: R6 (6 parts) reads as snappier and more "anime battlegrounds" (TSB and Jujutsu Shenanigans are R6). R15 gives elbows, knees, wrists and feet, so use hand and foot rotation, bent elbows and a torso twist (UpperTorso against LowerTorso) to avoid straight-arm robot poses.
- "Clean" combat poses: a strong line of action through the torso, the head leading the turn by 1-2 frames, the off-hand doing something (guard or counter-swing), and weight shifted over the front foot on contact.

### Gaps
- No sourced quantitative guidance such as degrees of twist or lean.

## 3. Battlegrounds conventions (M1s, dashes, block, ultimates, markers)

### Takeaway
The community M1 pattern is a 4-5 hit chain with a knockback or launch on the final hit, animations stored in an ordered table and indexed by a counter. Speed is everything: fast contact frames with anticipation and recoil. Hit and VFX timing is wired through animation event markers (GetMarkerReachedSignal), and animations are usually played client-side for responsiveness.

### Cited Findings
- Start with "a 4 or 5 hit combo that knocks back on the last hit". Animations go in a table indexed by an M1Count, and the last hit becomes a down slam or uptilt depending on a floor raycast. — [DevForum: Creating basic M1s in a battlegrounds game](https://devforum.roblox.com/t/creating-basic-m1s-in-a-battle-ground-game/1446335); [Logic Gate for combat system](https://devforum.roblox.com/t/logic-gate-for-combat-system/3101051)
- Playing the M1 animation locally is smoother and gives quicker response. Server playback is the alternative, with a lag tradeoff. — [DevForum: How to make a smooth combat system](https://devforum.roblox.com/t/how-to-make-a-smooth-combat-system/1640766)
- TSB player meta: cancel into an ability right after the third M1 (burst combos), so cancel windows after hit 3 matter for animation design. — [allthings.how TSB guide](https://allthings.how/?p=56375)
- Speed: "speed is key to some animation mostly animation fighting". The author compares 45-frame and 30-frame versions of a fight. Film reference first. Vary timing so not everything snaps. Avoid generic moves (for example, replace a 360 kick with a slide into the feet). — [DevForum: Tips on smooth animation](https://devforum.roblox.com/t/tips-on-smooth-animation/1025384)
- Easing for impact: abrupt starts and stops kill impact, so set an EasingStyle and EasingDirection per keyframe, and "Cubic is a good one to try". — [DevForum: improve impact](https://devforum.roblox.com/t/how-could-i-improve-on-the-impact-of-these-anims/1741255)
- Markers: animation events are defined on the timeline, read with AnimationTrack:GetMarkerReachedSignal(name), and carry a string parameter. Connect them in a LocalScript. The event track is hidden by default. — [Roblox docs: Animation events](https://create.roblox.com/docs/animation/events)
- Several markers with the same name on one keyframe each fire. — [Roblox docs: KeyframeMarker](https://create.roblox.com/docs/reference/engine/classes/KeyframeMarker)
- Animating VFX properties through markers needs at least one Motor6D-rigged part. Looping animations need a key at the end or markers desync after a few loops. — [DevForum: Animating properties with GetMarkerReachedSignal](https://devforum.roblox.com/t/animating-properties-with-getmarkerreachedsignal/4030483)
- A common in-game "stiff" bug is wrong priority: set the weapon idle to Action3 and the slash to Action4, and replace the default ToolNone animation with an empty one. — [DevForum: Why do my animations look stiff](https://devforum.roblox.com/t/why-do-my-animations-look-stiff/2947662)
- Animations often look stiffer in-game than in Blender or Studio, so expect tuning after import. — [DevForum: why is my animation playing incorrectly](https://devforum.roblox.com/t/why-is-my-animation-playing-incorrectly/3173475)
- Designers want short anticipation for player attacks. Longer telegraphs suit enemy attacks. Overlong follow-through makes the character unresponsive. — [Game Developer: 12 principles in games](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)

### Inferences (not sourced; my estimates from genre convention, to be checked by frame-stepping gameplay video)
- M1 timing at 30 fps (Roblox's animation rate): roughly 3-5 frames of anticipation, a 1-2 frame snap to contact (Out easing such as Quart/Expo Out, or Constant/Linear into the contact key), a 2-4 frame hold on the contact pose (hitstop is usually done in code by AdjustSpeed(0)), then 6-10 frames of recovery with Back or Sine Out. That makes each M1 about 0.35-0.5 s. Put a "Hit" marker on the contact key and a "Cancel" marker where recovery may be interrupted.
- Easing choices that read as "snap": Out on the strike (Quart, Quint, Expo), Back Out on settle poses for overshoot, Constant for 1-frame smear or teleport poses, InOut Sine for idles and breathing. Elastic and Bounce are rarely used on bodies (cartoony), and more on UI and props.
- Idles in this genre are a low, wide guard with a slow 1.5-3 s breathing loop. Dashes are a 1-2 frame lean-in, a strongly leaned held pose, then a settle. Blocks are a crossed-arm guard. Parries are a short snappy flash pose.
- Ultimate cutscenes: animated in Moon with camera CFrame and FOV tracks (narrow FOV, about 20-50 per the Moon guide), the camera driven by a scripted Part or Motor6D bone replayed client-side, and markers firing VFX, sounds and screen shake.

### Gaps
- No published frame data for TSB, Jujutsu Shenanigans, Heroes Battlegrounds, UBG or Blox Fruits animations. Frame counts above are unverified.
- No first-party source on how these studios structure camera cutscenes.

## 4. Common beginner critiques (DevForum) and fixes

### Takeaway
The same critiques recur: stiff motion, no easing, no anticipation, abrupt cut-offs, robotic straight-line paths, over-swinging limbs, everything moving at once, obvious loops, and wrong priority in-game.

### Cited Findings
- "Very stiff, not enough motion" → apply the 12 principles, especially easing and anticipation. — [DevForum: Making animations feel more natural](https://devforum.roblox.com/t/making-animations-feel-more-natural-and-human/2736367)
- Abrupt start and stop → per-key easing (Cubic). Cut-off ending → follow-through and recoil. No power → a wind-up before the punch. Body moves in sync with the arm → lag the torso 1-2 frames. — [DevForum: improve impact](https://devforum.roblox.com/t/how-could-i-improve-on-the-impact-of-these-anims/1741255); [DevForum: combat animation tips](https://devforum.roblox.com/t/any-tips-for-making-good-combat-animations/1413578)
- Instant head turns → offset keys in time (copy keys to different frames). Obvious loop repetition → longer, varied loops. — [DevForum: Tips on smooth animation](https://devforum.roblox.com/t/tips-on-smooth-animation/1025384)
- All-linear keys before you understand easing → don't. Sine In or Quad Out are natural defaults. Straight-line "twinning" → arcs. — [Jespone's guide](https://devforum.roblox.com/t/jespones-guide-to-animations/225752)
- Over-high arm swing in a walk. — [DevForum walk cycle](https://devforum.roblox.com/t/walk-cycle-animation/1657081)
- Stiff in-game but fine in the editor → priority conflict or the default tool animation. — [DevForum stiff](https://devforum.roblox.com/t/why-do-my-animations-look-stiff/2947662)
- Tool choice matters less than fundamentals. "Use easing styles, references and just keep animating." — [DevForum: Tips on Animating](https://devforum.roblox.com/t/tips-on-animating/3091970)

### Gaps
- Reddit (r/robloxgamedev, r/ROBLOXStudio) threads did not surface in search. Hidden Developers content was not accessible.

## 5. Recommended resources

### Takeaway
Community advice points mostly to the general 12 principles of animation (YouTube series), filming your own reference, and DevForum guides (Jespone's guide, the unofficial Moon 2 guide). No Roblox-specific combat animation channel came up repeatedly in what I could find.

### Cited Findings
- The "12 Principles of Animation" YouTube series is recommended for combat anims. — [DevForum: combat tips](https://devforum.roblox.com/t/any-tips-for-making-good-combat-animations/1413578)
- Jespone's guide covers the 12 principles applied to Roblox. Personal practice tips: redo old animations, watch and copy, try every genre, make a cinematic. — [Jespone's guide](https://devforum.roblox.com/t/jespones-guide-to-animations/225752)
- The Unofficial Moon Animator 2 guide. — [DevForum](https://devforum.roblox.com/t/getting-started-with-moon-animator-2-unofficial/476330)
- Blender development resource list. — [DevForum: Blender Development Resources](https://devforum.roblox.com/t/blender-development-resources/298285)
- Official: Animation Editor and Animation events docs. — [create.roblox.com](https://create.roblox.com/docs/animation/events)

### Gaps
- No sourced list of specific Roblox animation YouTubers or courses with their lessons. The searches returned generic "top Roblox YouTuber" lists only.

## 6. Commission market: $5 versus $100 animation

### Takeaway
Rates range from about 50 Robux (effectively free; criticised) through 300-1,000 Robux per animation and 5,000+ Robux for cutscenes, up to about $50-100+ USD per animation from proven animators. Price scales with complexity, type (cutscene, custom rig), rigging work and track record.

### Cited Findings
- Nov 2025 thread: an offer of 50 Robux per animation was called "super super low" (about $0.05). One animator charges 300-1,000 Robux per animation and 5,000+ for cutscenes, another 300-500. A full gun animation set at 400-1,000 Robux was called reasonable. A May 2026 reply says skilled developers with track records charge about $50-100+ USD per animation, and lower rates reflect inexperience. — [DevForum: Am I offering a good price](https://devforum.roblox.com/t/am-i-offering-a-good-price-for-animators-per-animation/4071933)
- Prices vary "by quality, and advanced movement". Big studios pay far more. — [DevForum: How should I price my animations](https://devforum.roblox.com/t/how-should-i-price-my-animations/228161)
- Fiverr examples: about $10/hour, and gigs starting at about $50. — [Fiverr listing](https://www.fiverr.com/tayanreal/make-roblox-animations-for-your-game)

### Inferences
- Quality markers that separate cheap from premium work, based on the critiques above: clear anticipation, contact and recovery phases; per-key easing rather than linear; arcs and overlap (torso lags the arm, head leads); exaggerated readable silhouettes; seamless non-obvious loops; correct priority and markers delivered ready for scripting (Hit, VFX, Cancel); a weapon rigged with Motor6D; and gameplay-length timing (short anticipation for player moves).

### Gaps
- No source explicitly lists "quality markers" for premium commissions. The list above is inferred.
