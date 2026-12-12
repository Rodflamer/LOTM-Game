# Combat Animation and Game Feel (with Roblox Battlegrounds focus)

## 1. The 12 principles applied to games, and how gameplay changes them (responsiveness vs anticipation, startup/active/recovery)

### Takeaway
The principles still apply, but in games anticipation has to compete with responsiveness. Player attacks get short wind-ups with a fast in and a slow out, carried by follow-through that the player can cancel. Enemy or telegraphed attacks get long wind-ups. Every attack splits into startup, active and recovery phases. Pose to pose is the preferred method because game animations get revised and cut so often.

### Cited Findings
- Cooper (Game Anim excerpt): anticipation is "a controversial topic in video games". Designers want as little as possible and animators want as many frames as possible. Enemy wind-ups (telegraphing) should be longer so the player can read them and block or dodge. Bigger attacks get longer wind-ups, which creates a risk-reward balance. — [Game Developer: 12 principles in video games (Cooper)](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Follow-through has fewer gameplay restrictions because the action has already happened. A follow-through that runs too long before control returns still makes the character feel unresponsive. The fix is a frame where the player regains control, after which a new input interrupts the follow-through. Engines without this feature force animators to end actions early. — [Game Developer (Cooper)](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Slow in / slow out: games often need a fast in and a slow out, with the slow out carried by follow-through, so weapons keep their weight without hurting responsiveness. — [Game Developer (Cooper)](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Timing example: a punch over 2 frames reads faster and lighter than one over 5 frames. Holding poses helps players read actions. A character that reaches full speed instantly can look weightless. — [Game Developer (Cooper)](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Other principles in games:
  - Pose to pose is "the preferable method for most game animation".
  - Squash and stretch is usually faked by extending limbs in fast poses, because bone scaling costs memory.
  - Arcs: some deliberate breaks, such as a head snapping back after a punch, add realism.
  - Secondary action is done with additive and partial-body layers.
  - Exaggeration means holding poses longer and accentuating silhouettes ("plusing"), kept consistent across the project.
  - Staging in gameplay comes from level layout and lighting, since the player controls the camera.
  
  — [Game Developer (Cooper)](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Frame-data definitions: startup is the frames before the attack becomes active, active is when it can hit, and recovery is the vulnerable stretch afterwards. Fewer startup frames mean a faster, harder-to-beat attack. Fighting games run at 60 fps, so 1 frame is about 16.7 ms. — [Capcom SF Seminar](https://game.capcom.com/cfn/sfv/column/131432?lang=en); [GameSkinny SF6 frame data](https://www.gameskinny.com/tips/street-fighter-6-how-to-use-frame-data-in-sf6/); [Prima SFV](https://primagames.com/eguides/street-fighter-v-eguide/primer/reading-frame-data)
- Response-time thresholds (citing Mick West): 50-100 ms feels tight, over 100 ms feels delayed and about 200 ms feels sluggish. The author measured Dark Souls 3's input response at about 60-100 ms. — [Game Developer: Anatomy of an enemy attack in DS3](https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3)
- Shadow of the Colossus deliberately trades responsiveness for weight by building anticipation into the controls. This is an exception, not the norm. — [Game Developer search result summary: anticipation in games](https://gamedeveloper.com/design/anticipation-in-games)

### Inferences
- For a Roblox M1, put the visible contact pose within about 100 ms of the click (about 6 frames at 60 fps) so it feels tight. Push the weight into the follow-through and recovery instead of the wind-up.
- Make the "control returns" frame explicit. In Roblox that can be a KeyframeMarker that unlocks the next input, with the rest of the clip playing out underneath unless it is cancelled.

### Gaps
- I did not find Cooper's own frame numbers for player attacks in the excerpt. The only numbers in it are the 2-frame vs 5-frame punch comparison.

## 2. Combat timing numbers: startup/active/recovery, holds, smears, impact frames, hitstop, cancel windows, root motion

### Takeaway
Hitstop scales with attack strength. In fighting games it runs from about 7-9 frames for lights to about 11-16 frames for heavies. Both fighters freeze, the vibration starts large and decays, and there is a cap. Active frames are tiny (2-4 frames in DS3). Holding the strike pose briefly is the most common community fix for weak-feeling hits.

### Cited Findings
- Hitstop ranges:
  - "Most games": light about 9 frames, medium about 11, hard about 13. The SF2 series used about 14 regardless of strength. Jabs that connect freeze about 10 frames. Projectiles freeze only the victim, for about 12 frames. — [Sonic Hurricane: Impact Freeze](https://sonichurricane.com/?p=1043)
  - Capcom's illustrative example uses 8/12/16 frames of hit/block stop for light/medium/heavy. — [Capcom SF Seminar 131545](https://game.capcom.com/cfn/sfv/column/131545?lang=en) (via search summary)
  - KOF XIII: lights 7 frames, heavies 11. — [SRK wiki KOF XIII hitstun](https://srk.shib.live/w/The_King_of_Fighters_XIII/Character_States/Hitstun_Blockstun_state) (via search summary)
  - Guilty Gear: counter hits override the normal hitstop with a set period. — [Dustloop GGST attack attributes](https://dustloop.com/w/GGST/Attack_Attributes) (via search summary)
- Without freeze (e.g. UMK3), attacks "look like they vanish on impact" and chained inputs are harder to read. Freeze also widens the window for cancels and buffering. — [Sonic Hurricane](https://sonichurricane.com/?p=1043)
- Sakurai's rules:
  - Attacker and victim freeze for the same duration, and stronger attacks freeze longer.
  - There is a maximum cap.
  - Slow motion is a separate concept from hitstop.
  - Vibration starts large and shrinks over the freeze. He computes the decay from the known freeze length.
  - The freeze creates "the illusion of force and the transfer of momentum".
  
  — [Source Gaming: Sakurai Famitsu column 490](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/); [GoNintendo: 8 hit stop techniques](https://www.gonintendo.com/contents/13581-sakurai-s-latest-game-dev-video-features-8-hit-stop-techniques)
- Smash hitlag for a 15% move: 8 frames (Melee), 10 (Brawl/Smash 4), 15 (Ultimate). — [SmashWiki Hitlag](https://www.ssbwiki.com/Hitlag) (via search summary)
- Dark Souls 3 enemy attacks:
  - Attack signal plus attack lasts at least 340 ms.
  - Active hitbox lasts only 2-4 frames.
  - End pose lasts at least 170 ms before the return, or at least 240 ms if used as bait. It can be skipped when the attack chains into a combo.
  - Return/recovery is generally the longest phase.
  
  — [Game Developer: DS3 enemy attack](https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3)
- Skullgirls GDC 2014 (Mariel Cartwright): designers may allow "only six frames to deliver a punch". The talk focuses on strong key frames, anticipation and timing within tight frame budgets. — [GDC Vault: Fluid and Powerful Animation within Frame Restrictions](https://gdcvault.com/play/1020575/Animation-Bootcamp-Fluid-and-Powerful); [notes page](https://dandylyons.github.io/notes/Clippings/Making-Fluid-and-Powerful-Animations-For-'Skullgirls'); [80.lv summary](https://80.lv/articles/tips-on-making-fluid-and-powerful-animations)
- DevForum review of a weak-looking combat set: some moves were "too speedy and are missing weight". The advice was to make the strike "stay" for a bit, or it feels weak. — [DevForum: how to make my game feel heavy/grounded / combat feedback threads](https://devforum.roblox.com/t/how-to-make-my-game-feel-heavygrounded/4052215) (via search summary)
- Smears in Roblox: one Moon Animator method uses animation events to show and hide smear meshes (unions) on the smear frame. They cannot be previewed in the timeline and must be checked in game. — [DevForum search summary: smear frames thread](https://devforum.roblox.com/t/advanced-impact-frames/2468478)
- Hit-effect article: use a zero cross-fade into hit reactions and briefly pause time on contact (God of War / SF style). Heavy attacks get more camera-shake amplitude and frequency than lights. — [Game Developer: role of animations in hit effects](https://gamedeveloper.com/programming/the-role-of-animations-in-hit-effects)
- Dash and lunge movement on Roblox (TSB-style):
  - Use BodyVelocity or LinearVelocity, updated each frame on the client, with a "really fast then slow down to a stop" curve (Out easing), not constant speed.
  - Lunge first, then play the swing.
  - Moon Animator root movement either snaps back to the start or doesn't move the player in game, so move the root with physics or code.
  
  — [DevForum: Smooth ability movement like TSB](https://devforum.roblox.com/t/smooth-ability-movement-like-the-strongest-battlegrounds/3022755); [DevForum: CFrame from Moon Animator / battlegrounds skills](https://devforum.roblox.com/t/can-you-use-cframe-from-moon-animator-on-rigs-or-tween-the-movement-in-the-script-when-trying-to-do-skills-similar-to-most-battlegrounds-games/3310698)

### Inferences
- Converted to Roblox at 60 fps, hitstop of 0.05-0.08 s for M1s and 0.12-0.2 s for the 4th M1 or a heavy lines up with the fighting-game ranges above (3-5 frames and 7-12 frames). The roblox shorter end fits because battlegrounds pacing is faster. Freeze both characters (AdjustSpeed(0) on both tracks), add decaying shake on the victim, and cap the value.
- Root motion: animate in place and drive displacement with LinearVelocity using an ease-out speed curve. This also avoids the Moon Animator root-snap problem.

### Gaps
- I found no published startup/active/recovery frame data for TSB, Jujutsu Shenanigans or Heroes Battlegrounds. These games publish no frame data, and the guides cover only gameplay.
- I found no authoritative numbers for smear-frame length. Common practice is 1-2 frames, but I found no source for that.

## 3. Anime battlegrounds style: stepped poses, silhouettes, ultimate camera work, 4-hit M1, dash, knockback

### Takeaway
The anime look in 3D (Guilty Gear Xrd) comes from keyframe-only, stepped/limited animation instead of smooth interpolation, plus anime-style exaggeration. On Roblox, battlegrounds feel comes from a 3-4 hit M1 string with a stun on the 4th hit, ability cancels right after M1s, ease-out dashes and layered impact frames (colour correction, highlight, speed lines).

### Cited Findings
- Arc System Works (CEDEC 2015): the goal was 3D that looks like 2D anime. The team suppressed "3D-looking" qualities, added anime-style exaggeration and drew 2D-style animation in 3D. — [Famitsu CEDEC 2015](https://www.famitsu.com/news/201508/27087024.html) (via search summary)
- Guilty Gear Xrd "set keyframes and used only keyframes to express movement", like sprite or cel animation, instead of interpolating between them. — [Game Watch Impress](https://game.watch.impress.co.jp/docs/news/20150307_691725.html) (via search summary)
- Polycount (informal): the result is "pose based", jumps between major keys and snaps. It uses stepped keys and skips at least every other frame. This is a community observation, not a developer statement. — [Polycount](https://polycount.com/discussion/comment/2064311) (via search summary)
- TSB M1 structure (player guides):
  - A basic string is 3-4 M1s, and four M1s in a row stun the target.
  - Players cancel into an ability right after the 3rd M1.
  - Side-dashing on the 4th M1 creates space.
  - Community "techs" exploit animation timing for resets and extenders.
  
  — [allthings.how TSB burst damage](https://allthings.how/how-to-do-burst-damage-in-the-strongest-battlegrounds/); [Sportskeeda TSB beginner guide](https://sportskeeda.com/roblox-news/the-strongest-battlegrounds-a-beginner-s-guide); [rblxguide TSB techs](https://rblxguide.com/games/the-strongest-battlegrounds/techs) (via search summaries)
- Battlegrounds impact frames on Roblox:
  - Raise saturation with ColorCorrection, switch lighting to black or white for the impact, and recolour characters with Highlight.
  - Use two colour-correction layers so the background is desaturated, not fully black.
  - The sequence seen in references is speed lines, then black correction, then a white highlight on the player, then particles.
  - Hand-drawn frames can be edited in Photopea (desaturate, Torn Edges filter, invert).
  - Colour correction can hide particles, and ViewportFrames can lag.
  
  — [DevForum: Advanced impact frames](https://devforum.roblox.com/t/advanced-impact-frames/2468478); [DevForum: drawn impact frames](https://devforum.roblox.com/t/how-could-i-implement-drawn-impact-frames/2591414)
- Tools: Moon Animator is the community-standard plugin, with export and upload to get an AnimationId. Several users report clips that look different in game than in the editor, and one cause is the animation weighted-blend fix setting. — [DevForum: first time using Moon Animator 2](https://devforum.roblox.com/t/my-first-time-using-moon-animator-2/3085720); [ExitLag Moon Animator guide](https://www.exitlag.com/blog/moon-animator-roblox/) (via search summaries)
- One experienced DevForum developer said the default Roblox animation tools are fine for simple clips, but anyone doing a lot of them will want to learn a better tool, such as Blender or Moon. — [DevForum: how to make a smooth combat system](https://devforum.roblox.com/t/how-to-make-a-smooth-combat-system/1640766) (via search summary)
- Sword-swing feedback: one flick that is much faster than the motion before it reads wrong, so keep speed contrast deliberate. — [DevForum: Sword Swing Animations](https://devforum.roblox.com/t/sword-swing-animations/1989275) (via search summary)

### Inferences
- To get the stepped "on twos" look, use Constant/stepped easing on held key poses, or key every 2 frames with snaps. Use smooth easing only on the follow-through settle. Hold the contact pose for 2-4 frames.
- Treat the 4th M1 as the "heavy": longer startup, bigger silhouette, more hitstop, knockback and camera kick. M1s 1-3 should be fast, with short recovery and a cancel marker.

### Gaps
- I found no interviews with TSB, Jujutsu Shenanigans or Heroes Battlegrounds animators, and no documented camera rules for their ultimates. YouTube tutorials exist but I did not watch them, so the video contents are unverified.
- I found no source on ragdoll or knockback reaction authoring specific to these games.

## 4. Hit reactions (additive), idles, weapon idle, equip/unequip, blending

### Takeaway
Hit reactions should start already in a damaged pose with a zero cross-fade, play fast then settle slowly, and be directional. On uninterruptible states they should be additive or partial-body flinches. On Roblox, blending is governed by AnimationTrack priority, fadeTime (default 0.1 s) and weight. Most "stiff" or "broken" combat animations turn out to be priority conflicts with the idle or toolnone animations.

### Cited Findings
- Hit reactions:
  - Begin from the damaged pose. The animation must not be floaty: fast at the start, slow at the end, with safe blend or cancel intervals.
  - Use a zero cross-fade into hit reactions.
  - Make them directional, and add special reactions depending on the attacker's state.
  - Uninterruptible enemies get additive shakes instead.
  - Player animations should be faster than enemy ones so they stay responsive.
  
  — [Game Developer: role of animations in hit effects](https://gamedeveloper.com/programming/the-role-of-animations-in-hit-effects)
- Additive and partial-body flinches play in upper-body or full-body slots over locomotion. Mask them to the bones they actually affect, or they override every bone. Directional additives can come out mirrored, so check left and right. — [Unreal forums: directional additive hits](https://forums.unrealengine.com/t/how-to-do-directional-additive-hit-animations/2063951); [Unreal forums: additive hit react](https://forums.unrealengine.com/t/additive-hit-react-animaiton/1788656) (via search summaries)
- Roblox has a community AdditiveAnimator module for additive animations on characters. — [DevForum: AdditiveAnimator](https://devforum.roblox.com/t/additiveanimator-additive-animations-on-roblox-characters/3179024) (existence via search; not opened)
- Roblox AnimationTrack:
  - Play(fadeTime = 0.1, weight = 1, speed = 1).
  - AdjustSpeed and AdjustWeight(weight, fadeTime = 0.1).
  - GetMarkerReachedSignal(name) fires on named keyframe markers.
  - Setting speed to 0 and TimePosition freezes a pose, which is how hitstop is done.
  
  — [Roblox AnimationTrack API](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack); [Roblox: using animations](https://create.roblox.com/docs/animation/using)
- Stiff weapon animations came from the weapon idle and slash competing. The fix was idle at Action3 and slash at Action4, and/or replacing the default toolnone animation with a blank one. — [DevForum: why do my animations look stiff](https://devforum.roblox.com/t/why-do-my-animations-look-stiff/2947662)
- The fadeTime parameter controls how much clips blend, and so how snappy or floaty a transition looks. — [DevForum: need help with combat system animations](https://devforum.roblox.com/t/need-help-with-combat-system-animations/3545392) (via search summary)
- Blending pitfalls:
  - Don't blend from a clip that has fewer frames left than the blend length, because it freezes and creates a speed discontinuity.
  - Long blends hide anticipation poses, so author key poses after the blend has taken over.
  - Scale existing speed curves instead of adding constant motion, which causes foot sliding.
  
  — [Game Developer: common mistakes in game animation](https://www.gamedeveloper.com/programming/common-mistakes-in-game-animation)
- Secondary actions such as breathing, fatigue and faces belong on additive or partial layers that can run longer than the player-controlled action. — [Game Developer (Cooper)](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)

### Inferences
- Suggested Roblox settings:
  - Attack clips: Action3/Action4 with fadeTime 0-0.05.
  - Hit reactions: Action4 with fadeTime 0.
  - Idles: fadeTime around 0.2-0.3.
  - Equip: a short Action clip whose final pose matches the first frame of the weapon idle, so they don't pop.
- An idle breathing loop should move chest and shoulders with offset timing (overlap) and keep the feet planted.

### Gaps
- I found no sourced timing numbers for equip/unequip or idle breathing cycles.
- I did not retrieve the full AnimationPriority blending rules from the Roblox docs, because the page didn't state them.

## 5. Common mistakes in amateur Roblox animations

### Takeaway
The recurring amateur faults are:
- Strikes that are too fast with no hold (weightless).
- Constant-speed or linear motion (floaty).
- Priority conflicts with default idle and toolnone animations (stiff).
- Root motion authored in Moon that doesn't carry into the game.
- Foot sliding from constant added motion.
- Blends that swallow anticipation.

### Cited Findings
- Strikes "too speedy" and "missing weight": hold the strike pose. — [DevForum heavy/grounded feel](https://devforum.roblox.com/t/how-to-make-my-game-feel-heavygrounded/4052215) (via search summary)
- Use gradual deceleration and slight action lag to feel heavy. — [DevForum heavy/grounded feel](https://devforum.roblox.com/t/how-to-make-my-game-feel-heavygrounded/4052215) (via search summary)
- Combine easings for smoothness, and copy real-life reference. — [DevForum: tips on smooth animation](https://devforum.roblox.com/t/tips-on-smooth-animation/1025384) (via search summary)
- Animations slide the player and Moon root motion is not applied in game. — [DevForum: animation makes player slide](https://devforum.roblox.com/t/animation-makes-player-slide/1815904); [DevForum: Moon CFrame battlegrounds](https://devforum.roblox.com/t/can-you-use-cframe-from-moon-animator-on-rigs-or-tween-the-movement-in-the-script-when-trying-to-do-skills-similar-to-most-battlegrounds-games/3310698) (via search summaries)
- Priority and toolnone conflicts cause stiffness. — [DevForum: stiff animations](https://devforum.roblox.com/t/why-do-my-animations-look-stiff/2947662)
- An instantly full-speed character looks weightless. Keep arcs and offset body parts (follow-through and overlap). — [Game Developer (Cooper)](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Engine-level mistakes include foot sliding, swallowed anticipation and speed discontinuities. — [Game Developer: common mistakes](https://www.gamedeveloper.com/programming/common-mistakes-in-game-animation)
- Air combat with BodyVelocity "becomes janky", and LinearVelocity or ApplyImpulse didn't fully solve it. No confirmed fix was found. — [DevForum: best to use for air combat](https://devforum.roblox.com/t/best-to-use-for-air-combat/3112442) (via search summary)

### Inferences
- "Everything moving at once" and "robotic arms" are the absence of overlap and arcs. Offset the key times so hips lead, then chest, then shoulder, then arm, then weapon, staggered by 1-2 frames.
- The mismatched speed problem goes both ways. Keep a consistent exaggeration level across a weapon's move set, which Cooper says the lead should enforce.

### Gaps
- I found no Roblox-specific survey or authoritative list of mistakes. The items above come from scattered DevForum threads. The "robotic arms" and "everything moves at once" points rest on general principles, not Roblox-specific sources.
