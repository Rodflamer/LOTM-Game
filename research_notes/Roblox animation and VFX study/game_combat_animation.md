# Professional Game and Combat Animation Design (GDC talks, shipped games)

Scope: concrete, sourced techniques and numbers a Roblox battlegrounds-style game can copy. Research done 2026-11-30 with about 17 search/fetch calls. Several GDC Vault pages are members-only, so a lot of detail comes from secondary summaries. These are flagged where it matters.

## Which specific techniques do the GDC talks teach?

### Takeaway
The talks that could be verified teach five transferable techniques:
- freeze both fighters on hit (hitstop), with victim vibration that shrinks over time (Sakurai)
- clear, held limited-animation keyposes with hand-tuned deformation, for the anime look (Guilty Gear Xrd)
- post-process inertialization instead of cross-fades (Gears of War)
- very few keyframes plus procedural layering and blending (Overgrowth)
- short 3-5 frame blends that "let the blend do the work" (God of War, according to an outside analyst)

### Cited Findings
**Smash Bros / Sakurai on hitstop**
- Sakurai calls hitstop "a crucial effect". The attacker and victim freeze for exactly the same time to emphasise impact. — [Source Gaming translation of Sakurai's Famitsu column](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
- Hitstop length scales with damage, but each attack also has its own modifier:
  - Marth's sword tip gets more hitstop than the blade's edge.
  - Electric attacks automatically get more hitstop.
  - Projectiles get less.
  - There is a hard cap on freeze frames.
  - Hitstop is reduced in free-for-alls, because a frozen pair gives a third player a free hit.
  - Source: [Source Gaming](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
- How the vibration works:
  - Only the victim vibrates in most games. In Smash the attacker also vibrates slightly.
  - Hurtboxes stay still while the visuals shake.
  - Grounded characters shake side to side, airborne characters shake up and down, so feet never clip into the floor.
  - Amplitude starts large and shrinks over the freeze. It is scaled by camera distance so it stays visible when zoomed out.
  - During hitstop the attacker keeps drifting at a tiny speed.
  - The victim goes into the hurt pose with a 4-frame transition that plays during hitstop.
  - Source: [Source Gaming](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
- Community-derived hitlag formula: roughly `damage/3 + 5` frames in Smash 64 international, Brawl and Smash 4, and `+3` in Melee, times attack and victim multipliers.
  - Example: a 15% move is about 10 frames of hitlag in Smash 64, 8 in Melee, 10 in Brawl/Smash 4 and 15 in Ultimate.
  - The wiki's own rendering of the formula is partly garbled, and Ultimate's scaling is unknown.
  - Source: [SmashWiki: Hitlag](https://www.ssbwiki.com/Hitlag)

**Guilty Gear Xrd (Junya C. Motomura, GDC 2015, "GuiltyGearXrd's Art Style: The X Factor Between 2D and 3D")**
- The talk exists on the GDC Vault. — [GDC Vault](https://gdcvault.com/play/1022031/GuiltyGearXrd-s-Art-Style-The)
- The team tried full animation, found it looked too 3D, and chose limited animation (fewer frames) because it gives clearer poses. — [videohighlight summary of the talk](https://videohighlight.com/v/yhGjCzxJV3E); [Game Watch (JP)](https://game.watch.impress.co.jp/docs/news/20150307_691725.html) via search summary
- Every frame is treated as a keyframe, like stop-motion, with no interpolated in-betweens. — [videohighlight summary](https://videohighlight.com/v/yhGjCzxJV3E)
- Deformation and rig:
  - About 500 bones per character.
  - Scale is animated by hand to exaggerate poses.
  - Mesh deformation at each keyframe is left slightly imperfect so the model doesn't read as rigid 3D.
  - Source: [videohighlight summary](https://videohighlight.com/v/yhGjCzxJV3E)
- Shading and lines:
  - Hand-edited vertex normals, especially on faces.
  - Inverted-hull outlines.
  - Vertex-colour channels control outline thickness and lighting thresholds.
  - About 40k triangles per character, with one 2K and two 1K textures.
  - Source: [videohighlight summary](https://videohighlight.com/v/yhGjCzxJV3E)
- Effects: hit effects are 2D image sequences that switch every frame. Jump smoke is modelled frame by frame. Specials and finishers use dynamic camera angles. — [videohighlight summary](https://videohighlight.com/v/yhGjCzxJV3E)
- Arc System Works published the talk and the handout PDF. The PDF is at ggxrd.com but would not load during this research (connection refused). — [ggxrd.com PDF](https://www.ggxrd.com/Motomura_Junya_GuiltyGearXrd.pdf)

**Gears of War 4 / David Bollo, "Inertialization" (GDC 2018)**
- Blended transitions are replaced by a post-process. The difference between the source pose and the target pose is decayed to zero over time, so only one animation state is evaluated.
- This gave a significant performance boost. The talk covers the math for vectors and quaternions.
- Sources: [GDC Vault](https://gdcvault.com/play/1025165/Inertialization-High-Performance-Animation-Transitions); [SIGGRAPH 2017 talk](https://history.siggraph.org/wp-content/uploads/2022/09/2017-Talks-Bollo_High-Performance-Animation-in-Gears-of-War-4.pdf); [Unreal docs](https://dev.epicgames.com/documentation/unreal-engine/BlueprintAPI/Animation/InertialBlending)

**Overgrowth / David Rosen, "An Indie Approach to Procedural Animation" (GDC 2014 Animation Bootcamp)**
- The talk shows fluid, interactive animation built from very few keyframes plus procedural interpolation, layering and physics (Overgrowth, Receiver, Black Shades). — [GDC Vault](https://gdcvault.com/play/1020049/Animation-Bootcamp-An-Indie-Approach); [Game Developer](https://gamedeveloper.com/design/video-an-indie-approach-to-procedural-animation)
- The keyframe count is quoted as 13 in a forum post and 14 in a university slide deck. I found no primary source for either.
- That slide deck describes layering at runtime (legs run, upper body swings, recoil on top) and points out that 15 hand-made clips would need 105 pairwise blends, which is the case for procedural blending. — [TAMU-hosted slides](https://docs.google.com/presentation/d/1U5Xw_2D-boFwxLuuJ-jJ-VqfaYhtesBJoYS93VnicC0/htmlpresent); [Unity forum](https://discussions.unity.com/t/an-indie-approach-to-procedural-animation-gdc-video-talk/538228)

**God of War (2018)**
- Bruno Velazquez (GDC 2019) talked about changing how the studio animated Kratos. Mehdi Yssef was Lead Animator and pitched the axe-throw previs. The "Evolving Combat in God of War for a New Perspective" talk is listed on the GDC Vault. — [Kotaku](https://kotaku.com/at-his-gdc-panel-on-god-of-war-s-animation-sony-santa-1833380861); [GDC Vault](https://gdcvault.com/play/1026423/Evolving-Combat-in-God-of); [PlayStation Blog](https://blog.playstation.com/?p=370399)
- Animation director Kristjan Zadziuk's breakdown (he is an outside analyst, not SMS staff):
  - Stance changes rely on blending rather than dedicated transition clips: "let the blend do the work".
  - The shield/defence stance entry is an estimated 3-5 frame full-body blend.
  - Source: [Game Developer](https://gamedeveloper.com/production/creating-fluid-combat-animations-for-the-new-i-god-of-war-i-)

### Inferences
- For Roblox: run hitstop as a shared freeze on both Animators (`AnimationTrack:AdjustSpeed(0)`), sized by damage with a cap. Shake only the victim's visual root, horizontally when grounded, with amplitude that decays. This copies Sakurai's model directly.
- "Let the blend do the work" maps to short `fadeTime` values on `AnimationTrack:Play` (about 0.05-0.1 s, which is 3-6 frames at 60 fps) instead of authoring transition clips.

### Gaps
- I could not reach primary material for the DMC5, Sekiro, Spider-Man (Insomniac), Monster Hunter, For Honor, Assassin's Creed, Uncharted/TLOU, Hollow Knight or Dead Cells animation talks within the call budget. None of this file's claims come from them.
- The Guilty Gear Xrd handout PDF could not be fetched. Per-shot model tweaks are widely reported, but I did not confirm them from a primary source here.
- I found no GDC talk transcript by Mehdi Yssef himself.

## Attack anatomy: startup, active and recovery; anticipation versus responsiveness; telegraphs; cancels

### Takeaway
- Player attacks: start fast (lights about 3-6 frames at 60 fps, heavies about 8-14), stay active only briefly (2-4 frames), and put the weight into follow-through and held poses rather than wind-up. Use a "regain control" frame so follow-through can be cancelled.
- Enemy attacks: need at least about 340 ms of readable signal and at least about 170-240 ms of held end pose.

### Cited Findings
- Street Fighter 6 frame data:
  - Ryu standing LP: 4 startup, 3 active, +5 on hit, -2 on block.
  - Cammy crouching LP: 3 startup.
  - Lily standing LP: 6 startup.
  - Ryu standing HP: 8 startup, 3 active.
  - Lily standing HP: 11 startup. Lily standing HK: 14 startup.
  - Most moves are minus on block.
  - Sources: [GameSkinny](https://www.gameskinny.com/tips/street-fighter-6-how-to-use-frame-data-in-sf6/); [eXputer](https://exputer.com/guides/street-fighter-6-frame-data/); [Capcom official frame page](https://www.streetfighter.com/6/en-us/character/sagat/frame)
- Jonathan Cooper (*Game Anim*):
  - Animators want more anticipation frames and designers want as few as possible.
  - Too little anticipation loses weight. Too much feels "unresponsive".
  - Longer anticipation should come with bigger payoffs (risk vs reward).
  - NPC telegraphs should run longer than player anticipation.
  - Source: [Game Developer excerpt](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Cooper on follow-through:
  - Add a frame "where the player regains control before the end", so follow-through plays out fully unless new input arrives.
  - Use a fast-in / slow-out swing: "A sword that swings immediately might look light".
  - "The faster a move, the less weight."
  - Hold strong poses after swings so each move reads.
  - Source: [Game Developer](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Cooper on exaggeration and squash: "plus" actions for distant cameras, for example launching an opponent after an uppercut. Engines often can't scale bones, so stretch limbs through posing instead. — [Game Developer](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
- Dark Souls 3 enemy attack anatomy. The phases are opening pose, attack signal, attack, end pose and return.
  - Signal plus attack together: at least about 340 ms, longer for a first encounter.
  - Hitbox active for only 2-4 frames, and often several times larger than the weapon.
  - End pose as bait: at least about 240 ms.
  - End pose before return: at least about 170 ms.
  - Return is the punish window and the longest phase.
  - Human reaction budget: perceive about 100 ms, think about 70 ms, act about 70 ms. Measured DS3 input latency was about 60-100 ms.
  - Source: [Game Developer: Anatomy of an Enemy Attack in Dark Souls 3](https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3)
- Skullgirls' Mariel Cartwright (via search summary): "even a frame of anticipation" improves readability. — [Game Developer 5 tips](https://gamedeveloper.com/design/5-tips-to-make-your-game-animations-better) (search snippet only, not fetched)
- Rayman's jump drops its wind-up for responsiveness. — [Game Developer: Adding weight, part 2](https://gamedeveloper.com/design/adding-weight-to-your-game-design-part-2-anticipation) (search snippet)

### Inferences
- A battlegrounds M1 chain at 60 fps could use:
  - about 4-6 frames startup (70-100 ms)
  - 2-4 active frames
  - about 10-18 recovery frames, with a cancel/regain-control window opening partway through recovery
- Heavies and specials: 8-14+ frames startup, paid back with bigger damage, launch or knockback.
- Telegraphed moves the opponent can block or dodge (ultimates, boss-like moves) should have at least about 340 ms of readable wind-up.
- Server hit detection: keep the hitbox window short (2-4 frames, about 33-66 ms) and generous in size, and line it up with the strike keypose. Use animation markers (`GetMarkerReachedSignal`) rather than wait() timers.

### Gaps
- I found no sourced frame data for Guilty Gear (Dustloop) or Smash startup tables beyond hitlag. The SF6 numbers above are representative examples, not genre averages.
- Smear frames: no source fetched here covered them specifically (Sakurai's column does not mention them).

## Hit reactions: directional reacts, additive flinches, knockdowns, launches, stagger tiers, ragdoll blending

### Takeaway
- Pick the react by hit direction.
- Use additive flinches (authored from the reference pose) on enemies that cannot be interrupted.
- Cut into reacts with zero cross-fade, starting from an already-hurt pose and ending slowly.
- Use a powered ragdoll that follows the animation for physical reacts.
- Pair hit pause (about 2 frames for lights, up to about 0.1 s for heavies) with camera shake scaled by attack weight.

### Cited Findings
- Hit direction and blending ([Peyman Massoudi, "The Role of Animations in Hit Effects"](https://peyman-mass.blogspot.com/2016/03/the-role-of-animations-in-hit-effects.html), also on [Game Developer](https://gamedeveloper.com/programming/the-role-of-animations-in-hit-effects)):
  - Choose the hit animation from the attack direction.
  - Hits that land during specific attack windows get their own reacts.
  - Enemies that can't be interrupted get additive shake layers authored from the reference pose.
- Hit animation shape (same article):
  - Starts from a damaged pose.
  - Ends slowly, with safe blend-out intervals.
  - Cross-fade into the hit is set to zero.
- Hit pause (same article): about 2 frames at 60 fps (about 33 ms) for light hits. For bigger hits use a real pause of about 0.1 s, as in Mortal Kombat, Street Fighter and God of War, rather than time dilation.
- Camera and IK (same article):
  - Camera shake defined by frequency and amplitude across position, rotation and FOV, with fade in/out, scaled up for heavies.
  - FOV narrowing only in 1v1 fights.
  - A spine IK post-process adds variation to block reacts.
- Ragdoll (same article): a powered ragdoll follows the keyframe pose while reacting to forces. Shaky hands were fixed by damping proportional to the input force.
- Unreal practice: montage slots for additive hit reacts rather than a blend space. — [Unreal forum](https://forums.unrealengine.com/t/how-to-do-directional-additive-hit-animations/2063951)
- CryEngine's reaction system always ends death reactions in ragdoll. — [CryEngine docs](https://www.cryengine.com/docs/static/engines/cryengine-3/categories/1638401/pages/1933363)
- Smash's 4-frame transition into the hurt pose plays during hitstop. Vibration is side to side on the ground and up and down in the air. — [Source Gaming](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)

### Inferences
- Roblox stagger tiers, mapping from these sources:
  - Light: an additive-style flinch (a high-priority, low-weight track) over whatever is playing, with about 2-4 frames of hitstop.
  - Medium: a directional react that plays at full weight with `fadeTime` 0, about 5-8 frames of hitstop.
  - Heavy: launch or knockdown, with hitstop capped at about 0.1-0.2 s, camera shake and a get-up animation.
  - Ragdoll only for knockouts and deaths.
- Roblox has no true additive blending for user animations. The closest options are a partial-body flinch at higher priority with lower weight, or procedural Motor6D offsets layered on top (what the "Smash vibration" does). This is my inference, not something these sources cover.

### Gaps
- I found no sourced frame counts for get-up animations, knockdown durations or juggle gravity scaling.
- The Uncharted/TLOU and Spider-Man hit-react systems are not covered.

## Transitions and blending: blend times, cancelling, inertialization, motion matching, root motion

### Takeaway
Combat transitions are short: about 3-5 frames of full-body blend (God of War, estimated). Hits cut in with zero fade. Inertialization is the modern AAA replacement for cross-fades.

### Cited Findings
- God of War defence entry: estimated 3-5 frame full-body blend. Blends replace transition clips. — [Game Developer / Zadziuk](https://gamedeveloper.com/production/creating-fluid-combat-animations-for-the-new-i-god-of-war-i-)
- Zero cross-fade into hit reacts. — [Peyman Massoudi](https://peyman-mass.blogspot.com/2016/03/the-role-of-animations-in-hit-effects.html)
- Inertialization:
  - Transitions as a post-process that decays the source-to-target pose offset, so only one pose is evaluated.
  - Used in Gears of War 4 and now in Unreal ("Inertial Blending").
  - Sources: [GDC Vault](https://gdcvault.com/play/1025165/Inertialization-High-Performance-Animation-Transitions); [SIGGRAPH 2017](https://history.siggraph.org/wp-content/uploads/2022/09/2017-Talks-Bollo_High-Performance-Animation-in-Gears-of-War-4.pdf); [Unreal API](https://dev.epicgames.com/documentation/unreal-engine/BlueprintAPI/Animation/InertialBlending)
- Pairwise transitions blow up combinatorially (15 clips need 105 blends), which is the argument for procedural and blend-based transitions. — [Slides on Rosen-style procedural animation](https://docs.google.com/presentation/d/1U5Xw_2D-boFwxLuuJ-jJ-VqfaYhtesBJoYS93VnicC0/htmlpresent)
- Cooper on cancels: a regain-control frame before the end of the clip. — [Game Developer](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)

### Inferences
- Roblox defaults are about 0.1 s fade. For attacks into attacks, use about 0.05-0.08 s. For hits, use 0 to 0.03 s. Use about 0.15-0.25 s only for locomotion settling.
- Inertialization can be approximated on Roblox by snapping to the new track (fade 0) and then decaying a procedural Motor6D offset that started at the previous pose. This is advanced and optional, and it is my inference.

### Gaps
- Motion matching (Ubisoft For Honor / Clavet GDC 2016), turn-in-place, starts/stops and root-motion vs in-place were not researched within the budget. There are no sourced numbers here.

## Camera and animation together: shake, FOV punches, staging

### Takeaway
Drive shake from a 0-1 "trauma" value that decays, with output = trauma squared (or another power) sampled through Perlin noise. Scale it by attack weight, and use FOV changes sparingly (1v1 only).

### Cited Findings
- Squirrel Eiserloh, "Math for Game Programmers: Juicing Your Cameras With Math" (GDC 2016), covers camera shake and framing. — [GDC Vault](https://gdcvault.com/play/1023146/Math-for-Game-Programmers-Juicing); [Game Developer](https://gamedeveloper.com/programming/video-sprucing-up-cameras-with-math)
- Trauma is a 0-1 value that decays (linearly in several implementations). Visible shake is trauma raised to a power, usually squared, sampled through Perlin noise. Example: 0.2 trauma gives 0.04 shake.
  - These details come from implementations that credit the talk, not from a transcript.
  - Sources: [Bevy example](https://bevy.org/examples/camera/2d-screen-shake/); [gamejuice guide](https://gamejuice.pages.dev/articles/screen-shake-guide)
- Shake channels: position, rotation and FOV, with fade in/out and amplitude scaled by attack weight. FOV narrowing only in 1v1. — [Peyman Massoudi](https://peyman-mass.blogspot.com/2016/03/the-role-of-animations-in-hit-effects.html)
- Guilty Gear Xrd uses dynamic camera angles for specials and finishers. — [videohighlight summary](https://videohighlight.com/v/yhGjCzxJV3E)
- Smash scales vibration amplitude by camera distance. — [Source Gaming](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)

### Inferences
- In Roblox, add trauma on hit (light about 0.15, heavy about 0.4, ultimate about 0.7). Each frame, offset `Camera.CFrame` by noise × trauma² × max angle (for example 3-5 degrees). Decay trauma at about 1.5 per second.
- Add a brief FOV punch of about -3 to -6 degrees on heavy impacts, then ease back out.

### Gaps
- No sourced numbers for real shipped games' shake amplitudes or FOV punch magnitudes.

## Anime 3D look: stepped and limited animation, held key poses, Arc System Works, Genshin/Honkai

### Takeaway
Arc System Works' approach:
- every frame is a hand-set keypose, with no interpolation
- limited frames chosen for pose clarity
- hand-tuned imperfect deformation and bone scaling
- hand-edited normals and inverted-hull outlines
- flipbook hit effects that change every frame

No source confirms that Genshin or Honkai use stepped animation.

### Cited Findings
- Limited animation was chosen over full animation for clarity. Every frame is a keyframe. There are no automatic in-betweens. — [videohighlight summary](https://videohighlight.com/v/yhGjCzxJV3E); [search summary of GDC talk coverage](https://gdcvault.com/play/1022031/GuiltyGearXrd-s-Art-Style-The)
- Per-keyframe deformation imperfections and manual scale animation. About 500 bones. — [videohighlight summary](https://videohighlight.com/v/yhGjCzxJV3E)
- Fan discussion says Xrd's low frame count was deliberate and that Strive uses more frames. (Opinion only.) — [Steam discussion](https://steamcommunity.com/app/520440/discussions/0/2570942392197641710)
- "On twos" means holding each pose for 2 frames, usually at 24 fps. In engines it is done by throttling the animation update rate or turning off interpolation. — [Unreal community tutorial](https://forums.unrealengine.com/t/community-tutorial-unreal-5-3-animating-on-twos-effect/1366940); [Unity forum](https://forum.unity.com/threads/3d-animation-on-twos-in-unity.707120/); [CG-Wire on stepped animation](https://blog.cg-wire.com/stepped-animation)
- Stepped animation in a shipped game is discussed in an 80.lv article on SGX. Not fetched. — [80.lv](https://80.lv/articles/stepped-animation-in-sgx-a-high-tech-approach-to-a-beloved-old-style)

### Inferences
- Roblox interpolates KeyframeSequences, so there are two ways to get the stepped look:
  - Author keyframes with `EasingStyle.Constant` (Roblox supports constant pose easing).
  - Or key every 2-3 frames with constant easing for "on 2s/3s".
- Practical recipe: animate held key poses on 2s/3s for the anime read. Snap into the strike pose (no ease-in), hold it during hitstop, then ease out. Use flipbook hit sparks that change every frame.

### Gaps
- No primary source on HoYoverse (Genshin/Honkai) animation methods.
- The Guilty Gear per-camera ("per-shot") model tweaks are widely cited but were not confirmed from the PDF here.
