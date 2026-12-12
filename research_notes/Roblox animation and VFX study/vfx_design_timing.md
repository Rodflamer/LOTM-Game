# Real-time VFX Design and Timing for Stylised/Anime Action Games

Scope: design principles and timing numbers from professional sources, anime-specific techniques, syncing VFX with character animation, key talks/resources, and beginner mistakes plus a review checklist. Research done 2026-11-30 with roughly 16 search/fetch calls. Several primary sources (GDC Vault videos, the Riot style guide PDF itself, Toon Boom Keyser interview) could not be read in full; that is marked under Gaps.

## 1. Core VFX design principles from professionals (readability, hierarchy, value, colour, shape, layering)

### Takeaway
Professional studios put gameplay readability above spectacle: attention must scale with gameplay importance, the primary element gets the highest value/opacity/sharpest shape while secondary elements are dimmer and softer, pure black/white are reserved, and effects must be short and match hitboxes exactly.

### Cited Findings
- Riot's 2017 League of Legends VFX Style Guide (by art director Jin Ho Yang) lists four VFX goals, the first being visual clarity for gameplay; it was written so every Riot team follows the same standard — [Riot Nexus: VFX style guide](https://nexus.leagueoflegends.com/en-us/2017/10/dev-leagues-vfx-style-guide/); [PDF](https://nexus.leagueoflegends.com/wp-content/uploads/2017/10/VFX_Styleguide_final_public_hidpjqwx7lqyx0pjj3ss.pdf)
- Primary vs secondary hierarchy: primary elements carry the gameplay signal with high value, clear silhouette, high opacity and a sharp focal point; secondary elements use lower value, lower opacity, simpler/blurred shapes and subtle movement — [VFX Apprentice: 10 LoL VFX design tips](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips)
- Scale of importance: a basic hit must not look like an ultimate; ultimates should impress but stay within their gameplay space — [VFX Apprentice](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips)
- Value range: avoid 0% pure black and 100% pure white in the body of the effect; use mid values for the body and save the highest value for the instantaneous primary flash — [VFX Apprentice](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips)
- Saturation budget: environment stays low/muted, UI uses localized controlled saturation, VFX get the highest saturation ceiling so they pop in combat — [VFX Apprentice](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips)
- Colour: one dominant hue drives the theme; the complementary accent is desaturated and limited to small highlights or low-frequency secondary particles. Conventions: greener = healing, bluer = frost, orange-red = gunpowder — [VFX Apprentice](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips)
- Shapes/textures: hand-paint shapes mixing soft and hard forms; avoid photographic or noisy procedural textures; stacking too many alpha shapes creates illegible silhouettes — [VFX Apprentice](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips)
- Direction: make the leading edge the brightest, sharpest-contrast part, set against darker low-frequency values; or use motion blur to show direction/speed — [VFX Apprentice](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips). Riot also says projectiles should show travel direction even when still, often by blurring the tail — [Riot: Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/)
- Keep effects short: lingering particles clutter combat, hide targets and cause overdraw; a few extra frames past usefulness can hurt low-spec frame rates — [VFX Apprentice](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips)
- "The amount of attention an ability grabs should match its level of importance" (damage, hard CC, dodgeability); visuals must not imply more dodgeability than the spell has; effect borders must stay visible (Jhin ult borders fixed because they faded) — [Riot: Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/)
- Hitbox accuracy: VFX/hitbox mismatch is called out as a major frustration; skins must keep "clarity parity" with the base and reuse established shape language (e.g. scrolling lines = spell shield) — [Riot: Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/)
- Riot VFX-update posts: readability ranks above thematic resonance when they conflict — [Riot: behind the scenes of VFX updates](https://www.leagueoflegends.com/en-us/news/dev/dev-behind-the-scenes-of-vfx-updates/) (via search snippet only)
- Glow trick: put a shadow/darkened backdrop behind a glow; the dark base gives more headroom so the glow reads brighter — [80.lv: Constructing VFX worthy of League of Legends](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends/)
- Paint textures in greyscale and colour them in-engine with colour-over-lifetime; keep textures simple, their value is in combination — [80.lv](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends/)
- Shape is among the most immediately perceivable attributes; Halo Infinite gives similar-coloured guns different muzzle-flash shapes so they are recognisable; shape can suggest direction. Shared palettes can signal shared mechanics (Halo: kinetic = yellow-orange, shock = pale-to-deep blue); similar hues can be separated by accents (GoW Ragnarok: Hex = magenta with black accents vs Bifrost = indigo with rainbow accents) — [Game Developer: VFX as game design tools](https://gamedeveloper.com/design/vfx-as-game-design-tools-the-ludology-of-vfx-in-god-of-war-ragnarok-and-halo-infinite)
- Telegraphs: GoW Ragnarok parry window = a growing yellow circle on the attacker; Halo muzzle flashes seldom overlap the crosshair (effects must not obstruct play) — [Game Developer](https://gamedeveloper.com/design/vfx-as-game-design-tools-the-ludology-of-vfx-in-god-of-war-ragnarok-and-halo-infinite)
- Strong spells get an audio cue before landing (Zoe Q, Taric stun wind-up) — [Riot: Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/)
- Overwatch: readability was the "bedrock" of hero design (GDC 2017, Petras/Tsang); its shape language uses familiar fundamental shapes (squares, circles) to evoke feelings; Moira's ability shape language was changed because Mercy's two beams differed only in colour — [Cook and Becker: Designing Overwatch](https://www.cookandbecker.com/en/article/378/designing-overwatch.html); [Blizzard concept artist interview](https://overwatch.blizzard.com/en-gb/news/23537427); [Fandom: Moira meta](https://www.fandom.com/articles/overwatch-moira-meta) (all via search snippets)
- GDC 2017 VFX Bootcamp talk "Applying artistic principles to VFX design for games" by Hadidjah Chamberlin (Blizzard) and Jason Keyser (Riot) — [Game Developer video post](https://gamedeveloper.com/art/video-applying-artistic-principles-to-vfx-design-for-games)

### Inferences
- The consistent pro hierarchy is: gameplay info (hitbox, direction, timing) > primary shape > secondary flavour. One bright, sharp primary read per move, everything else dimmer and softer — this matches the user's existing "quality not quantity" rule.
- "Colour differs only" is a known failure (Mercy beams); moves should differ by shape first, colour second.

### Gaps
- Could not read the full Riot style guide PDF; specific saturation ranges or layer-count limits, if any, were not confirmed.
- Did not find a dedicated Overwatch VFX GDC talk transcript; no Supercell or Arc System Works VFX-specific readability guide was found.

## 2. Timing: anticipation -> impact -> dissipation (frames per phase)

### Takeaway
Pros use a non-linear three-stage curve: brief wind-up, impact peaking within the first ~25% of the effect's life, then a long smooth dissipation where the main glow dies first and secondaries fade in sequence. Hit flashes are very short (~0.1 s). Exact per-phase frame counts are mostly community rules of thumb, not published studio standards.

### Cited Findings
- Riot/LoL guidance: avoid linear timing curves; three stages — brief rapid anticipation/cast, impact/pop at peak value and saturation fully active within the **first quarter (25%)** of the lifespan, then smooth dissipation/erosion that cleanly restores the ground — [VFX Apprentice: 10 LoL tips](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips)
- Hit effect: a very short hit frame (author's favourite ~**0.1 s**) flags impact; then remove the main glow first, and let secondaries fade in sequence: flares, then sparks, then lingering dots — [80.lv: Constructing VFX worthy of LoL](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends/)
- Secondary elements (sparkles) may linger longer than the trail for flavour without hurting clarity — [80.lv](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends/)
- VFX Apprentice: timing is "what happens between your first and last frames"; resolve timing first with grey geometric block-ins, polish after; think in intensity over time; phases = wind-up, climax, fall-off; even instant effects need a gradual fall-off for a pleasant outro — [VFX Apprentice: The soul of effects (timing)](https://www.vfxapprentice.com/blog/the-soul-of-effects-what-is-timing-in-vfx)
- Impulse vs rhythm: Impulse-instant skips anticipation and starts at high intensity; Impulse-crescendo builds with several elements (one grows while another shrinks, fast paired with slow); Rhythm-regular for loops (fire, pickups); Rhythm-disruptive varies intensity. Example fireball: rhythm on build-up, impulse on cast, rhythm in travel, impulse on impact — [VFX Apprentice](https://www.vfxapprentice.com/blog/the-soul-of-effects-what-is-timing-in-vfx)
- Pacing above ~60 BPM reads aggressive (attacks); healing effects should be slower than 60 BPM — [VFX Apprentice](https://www.vfxapprentice.com/blog/the-soul-of-effects-what-is-timing-in-vfx)
- In fighting games effects must appear exactly when damage is dealt — [VFX Apprentice](https://www.vfxapprentice.com/blog/the-soul-of-effects-what-is-timing-in-vfx)
- Explosions can scale on a logarithmic curve: rapid early growth, then slow growth so players can read the final size — [Game Developer: VFX as game design tools](https://gamedeveloper.com/design/vfx-as-game-design-tools-the-ludology-of-vfx-in-god-of-war-ragnarok-and-halo-infinite)
- Anime (Demon Slayer analysis): prepare (long) -> strike (short, often a single frame with abrupt pose change) -> relax (long) — [Demon Slayer visual grammar](https://jbsiraudin.github.io/blog/demon-slayer-visual-grammar)
- Community rule of thumb (not a studio source): main action ~3-6 frames, follow-through ~6-12 frames at 60 fps (~200 ms total); sword slash ~12 frames total at 60 fps; cutting follow-through short feels "cheap". Its own ratios are internally inconsistent — [skillselion vfx-realtime skill file](https://skillselion.com/skills/omer-metin/skills-for-antigravity/vfx-realtime)
- RealtimeVFX forum feedback: a bit more anticipation and follow-through "does a lot of heavy lifting"; phases of equal length read poorly — [RealtimeVFX: WIP VFX combo](https://realtimevfx.com/t/wip-vfx-combo-need-feedback/26985)

### Inferences
- Practical numbers to adopt (derived, not a published standard): impact flash 0.05-0.1 s at full value; peak by 25% of lifetime; total hit effect ~0.3-0.6 s; dissipation 2-3x longer than the impact; main glow out first, sparks next, dust/dots last.
- In Roblox terms: Size/Transparency NumberSequences should spike in the first quarter, not ramp linearly; set Lifetime ranges so layers end in a staggered order.

### Gaps
- No published Riot/Blizzard/miHoYo per-phase frame counts were found; the 3-6/6-12 frame numbers come from a non-authoritative skills file.

## 3. Stylised anime VFX specifics (stepped frames, impact frames, smears, flipbooks, toon shading)

### Takeaway
Anime look comes from limited (stepped) animation — effects and characters on twos (12 fps) with key moments on ones — plus high-contrast impact frames, glints/light shapes announcing strikes, and camera shake running at a higher rate than the drawn animation. Arc System Works carried the same keyframe-only, no-interpolation approach into 3D.

### Cited Findings
- Demon Slayer (ufotable) action is mostly 12 fps "on twos"; fast rotations and slow-motion go "on ones" with drawn motion blur (e.g. 4 drawings in 4 frames); camera shake runs at 24 fps to smooth the 12 fps animation — [Demon Slayer visual grammar](https://jbsiraudin.github.io/blog/demon-slayer-visual-grammar)
- Impact frames: a high-contrast frame is inserted at impact; ufotable's version darkens areas; Nozomu Abe uses silhouettes — [Demon Slayer visual grammar](https://jbsiraudin.github.io/blog/demon-slayer-visual-grammar)
- Camera on impact bumps in the direction of the strike, adding artificial motion blur; removing the shake changes the feel substantially — [Demon Slayer visual grammar](https://jbsiraudin.github.io/blog/demon-slayer-visual-grammar)
- Light grammar: each sword strike is announced by a glint, then a light shape and sparks; soft hits get a softer blurrier light; colour codes who acts (blue sword, purple enemy, gold sparks); effects accentuate rather than replace the base animation — [Demon Slayer visual grammar](https://jbsiraudin.github.io/blog/demon-slayer-visual-grammar)
- Guilty Gear Xrd uses limited animation; CEDEC 2015 (Sakamura) says character motion uses keyframes only, borrowing sprite/cel methods rather than interpolating — [Wikipedia: Guilty Gear Xrd](https://en.wikipedia.org/wiki/Guilty_Gear_Xrd); [Game Watch (JP)](https://game.watch.impress.co.jp/docs/news/20150307_691725.html) (via search snippets). GDC 2015 talk by Junya C. Motomura is free on the GDC YouTube channel — [Game Developer](https://gamedeveloper.com/art/video-behind-the-scenes-of-i-guilty-gear-xrd-i-s-striking-2d-3d-art)
- Unverified forum claim: Xrd uses regular 2D effects for most hit sparks, mixing with 3D — [Polycount comment](https://polycount.com/discussion/comment/2598682)
- "Doing 2D style in 3D space" is the core challenge; Chiba Akihito's effects and the anime-effects books by Hara Toru are cited as references — [80.lv: Anime/manga stylized VFX](https://80.lv/articles/animemanga-stylized-vfx)
- Animated shaders on modelled meshes suit speed capsules, shockwaves and beams; mesh particles combine mesh shape with particle-driven lifetime animation — [80.lv: Constructing VFX worthy of LoL](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends/)
- miHoYo (Genshin) describes its look as "PBR based stylized rendering" with two custom pipelines; no VFX-specific talk found — [Unity Dojo slides (miHoYo)](https://es.slideshare.net/UnityTechnologiesJapan/210617-unity-dojo20211mihoyozhenzhongyi)

### Inferences
- For Roblox: run flipbooks at low FlipbookFramerate (~12-15 fps) for a hand-drawn stepped feel, while camera shake/screen effects update every frame (mirrors 12 fps animation + 24 fps shake).
- Impact frame = 1-3 frames (at 60 fps) of high contrast (inverted or black silhouette) on the contact frame, then normal colour; use sparingly for heavy hits so it keeps its value.

### Gaps
- No primary source found for smear-frame specifics, speed-line timing, shock-ring timing, toon-shaded mesh VFX or erosion/dissolve shader parameters from a named studio. Simon Trümpler (simonschreibt.de) breakdowns did not surface in search.

## 4. Syncing VFX with character animation (contact frame, slashes, hitstop, camera shake)

### Takeaway
Spawn VFX on animation events at the contact frame; for slashes, a mesh arc revealed in sync with the swing gives more control than a trail, which breaks on fast swings because it only samples once per frame. Hitstop freezes both characters for longer on heavier hits, with a cap; shake/vibration during the freeze sells it.

### Cited Findings
- Mesh vs trail: trails/ribbons only add a section per frame, so fast swings show hard facets and can break; frame-rate dependent. Meshes give full control of shape/shader but must be redone if the animation changes; ribbons are quicker for simple motion; offset a ribbon toward the blade tip to avoid lag gaps — [RealtimeVFX: weapon slash meshes vs AnimTrail](https://realtimevfx.com/t/ue4-weapon-slash-meshes-vs-animtrail-data/5628)
- Mesh slash = an arc-shaped mesh revealed in sync with the swing — [RealtimeVFX: mesh based sword slashes](https://realtimevfx.com/t/mesh-based-sword-slashes/28342) (via snippet). Emitter loop retriggering is a common cause of slash/animation desync — [RealtimeVFX: general question about sword slash VFX](https://realtimevfx.com/t/general-question-about-sword-slash-vfx/26396) (via snippet)
- Roblox practice: tag animation events (keyframe markers) per slash and spawn a pre-oriented slash mesh on that event — [Roblox DevForum: real-time slash effects syncing to an animation](https://devforum.roblox.com/t/real-time-slash-effects-syncing-to-an-animation/1342154)
- VFX artists should know when a spell fires within the animation, whether it is blockable, and whether it expires by time or distance — [80.lv: Constructing VFX worthy of LoL](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends/)
- Projectile = cast effect + projectile + hit effect; the visual tip must match the collision box — [80.lv](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends/)
- Sakurai: hitstop is a visual effect separate from hitstun; both characters freeze for the same duration; more damage = longer hitstop, with a cap; slow-motion is a separate concept — [Source Gaming: Sakurai Famitsu column vol. 490](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
- Smash characters vibrate during hitstop (horizontal on ground, vertical in air), felt more than seen; Street Fighter II froze both characters "for like 10 frames"; Dark Souls 2's lack of hitstop makes hits read weaker — [critpoints: hitstop](https://critpoints.net/2017/05/17/hitstophitfreezehitlaghitpausehitshit/)
- Community figure (unverified): light ~9, medium ~11, heavy ~13 frames of hitstop in many fighting games — search snippet, [TV Tropes: Hit Stop](https://tvtropes.org/pmwiki/pmwiki.php/Main/HitStop)
- Camera bumps in the strike direction on impact (anime) — [Demon Slayer visual grammar](https://jbsiraudin.github.io/blog/demon-slayer-visual-grammar)

### Inferences
- Order of events on contact frame: hitstop starts -> impact flash/impact frame (0.05-0.1 s) -> hit spark at contact point -> camera kick in strike direction -> on release, dissipation layers play out.
- Whether VFX freeze during hitstop is a style choice; no source confirmed a standard. Freezing the slash/flash but letting sparks continue is a common approach but unverified here.

### Gaps
- No source confirmed whether particles freeze during hitstop in Smash/Street Fighter; no frame data for camera shake duration was found.

## 5. Notable talks/resources, beginner mistakes and review checklist

### Takeaway
Best resources: Riot VFX style guide + "Clarity in League", VFX Apprentice blog (timing, LoL tips), 80.lv LoL VFX breakdown, GDC 2017 VFX Bootcamp (Chamberlin/Keyser), GDC 2015 Guilty Gear Xrd talk, RealtimeVFX forum threads. No authoritative real-time VFX "mistakes checklist" exists online; the checklist below is assembled from the cited principles.

### Cited Findings
- Resources: [Riot VFX style guide](https://nexus.leagueoflegends.com/en-us/2017/10/dev-leagues-vfx-style-guide/), [Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/), [VFX Apprentice timing](https://www.vfxapprentice.com/blog/the-soul-of-effects-what-is-timing-in-vfx), [VFX Apprentice LoL tips](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips), [VFX Apprentice FX timing course](https://www.vfxapprentice.com/courses/fx-timing-principles), [80.lv LoL VFX](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends/), [GDC 2017 artistic principles for VFX](https://gamedeveloper.com/art/video-applying-artistic-principles-to-vfx-design-for-games), [GDC 2015 Guilty Gear Xrd](https://gamedeveloper.com/art/video-behind-the-scenes-of-i-guilty-gear-xrd-i-s-striking-2d-3d-art), [Riot Art Edu: visual effects](https://www.riotgames.com/en/artedu/visual-effects), [Sakurai hitstop](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
- Workflow advice: start crude (one emitter, basic shape, rough colour), add/remove layers incrementally, test components in isolation, gather references (games, anime, real footage), ask for feedback early — [80.lv](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends/)
- Mistakes named by sources: linear timing curves; lingering particles/overdraw; too many stacked alpha shapes; noisy/photo textures; pure black/white bodies; hitbox mismatch; effects that obstruct aim; abilities differing only by colour; equal-length phases; trails on fast swings — sources in sections 1-4 above.

### Inferences — review checklist (synthesised from cited rules)
1. Block-in first: does the grey/white version already feel punchy?
2. One primary read: is there exactly one brightest, sharpest, most opaque element, and does it sit on the gameplay info (hitbox, contact point, direction)?
3. Size matches importance (M1 << special << ultimate).
4. Value: no pure white body; pure-ish white only on the flash/core; dark backing behind glows.
5. Colour: one dominant hue, desaturated small accent; distinct from other moves by shape, not only colour.
6. Timing curve: peak by 25% of lifetime, flash ~0.1 s, dissipation longer than impact, glow dies first then sparks then dust.
7. Phases are unequal: short strike between longer prepare and relax.
8. Synced on the animation's contact event; slash mesh matches blade arc; no loop retrigger.
9. Hitstop scales with damage; camera kicks toward strike direction.
10. Leaves the screen clean fast; no lingering clutter; count overlapping transparent layers.
11. Readable on every map/background and against both light and dark surfaces.

### Gaps
- No Supercell or miHoYo VFX design talk was found; Simon Trümpler and Jason Keyser 2D FX interview content could not be retrieved (Toon Boom page refused connection).
