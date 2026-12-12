# Round 3: 15 YouTube videos (2026-11-21) - raw notes, folded into Obsidian

## 1. CG Loop - "The Only 3D Modeling Tutorial You'll Ever Need" (B9bNxUH_kZo, 8:06) - vintage TV, Blender
Chapters: basic shape 0:00, cutting+bevelling 1:01, optimising topology 2:12, preparing for boolean 2:59,
cleaning boolean geometry 4:00, detail shapes 5:51, final extrusions 7:35.
- Block out from the default cube: stretch/squash into the main rectangles; add an edge loop and extrude for the
  second volume. Cut-outs = edge loops that bound the area, delete faces, fill, slide (GG), bevel.
- Bevels introduce n-gons -> bad under subdivision (subsurf turns every face into quads; >4-sided faces subdivide
  messily). Fix: add an edge loop near the edge, merge the stray vertex into its neighbour -> all quads.
- Bevel until it reaches the next vertices -> two verts in the same spot = "avoid at all cost" -> Merge by Distance.
- Inset + extrude (twice) for the screen recess; deleting hidden n-gons is optional.
- Straighten zig-zag edges before adding detail.
- BOOLEANS = cookie cutter (dough + cutter). Downside: n-gons + manual quad conversion. Prepare the dough with a grid
  of edge loops first. After the boolean: the cutter had 44 verts but the edge has 92 (loops intersect it) ->
  merge each extra (green) vertex into the nearest original (red) one, straighten edges, add loops to unconnected
  verts, fix triangles. Plan the cleanup around the details still to come (they need straight edge flow).
- Fill holes with an n-gon, inset it to make a boundary loop, extrude, inset again, delete the middle n-gon.
- Triangles are OK on flat areas - they subdivide fine; they only hurt on curved surfaces (they make poles).
- Bevel -> close vertex pairs: merge by distance, join (J) leftover pairs, relax geometry by spacing verts evenly.
- Alt+E extrude along normals for an inset rim detail.

## 2. SouthernShotty - "Absolute Beginner's Guide to Topology in Blender +10 Easy Tips" (HUjpeqpd53A, 9:25)
- Topology = how verts/edges/faces come together. Matters for: deformation (extra loops round elbows/mouths),
  subdivision results, performance (fewer faces).
- Tris: stable, flat, but don't subdivide smoothly; a few OK. Game engines triangulate for you - model in quads.
- Quads = gold standard (clean subdivision, loops flow). N-gons (5+): OK only on flat, non-deforming faces.
- Edge flow follows the form (loops round a mouth fade into the face).
- Poles (3 or 5+ edges) aren't mistakes - keep them in flat / non-bending areas (back of hand OK, elbow bad).
- GOOD: mostly quads, even spacing (no stretched or tiny faces, mostly square), loops wrap features, poles in safe
  spots, subdivision-friendly, efficient (minimum geometry for the shape).
- BAD: many tris/n-gons, long skinny faces, loops around small details that wrap the whole model, overlapping loops,
  pole clusters at joints, hidden extra faces/holes.
- 10 fixes: loop cut (Ctrl+R) to break long faces; edge slide (GG) to even spacing; merge (M: first/last/centre)
  e.g. after booleans; dissolve (X) extra loops; Alt+click loop select; knife (K) to reroute loops / kill poles;
  grid fill (Ctrl+F) holes; bridge edge loops; support loops - but not too many, show subsurf in edit mode to see
  the effect, tighten by moving loops closer; delete the bad patch and rebuild inward from good topology (F fill,
  F2 add-on). Learn the quad->tri and quad->n-gon transition patterns.

## 3. Gerg - "Animation in Fighting Games" (s1wQoLab44M, 10:55)
Chapters: animation as information, principles, normal vs special move design, shared animations, contextual
utility, sub-genre adaptation, hitbox disconnect.
- In a fighting game everyone sees the same screen: ANIMATION IS INFORMATION. Ease and timing tell the brain how
  much force is behind an attack.
- The animation must communicate the move's function: a light is small and fast, a heavy is big and slow; the
  hitbox must match what you see (a hadoken that only hits at the hand would be absurd).
- More force -> takes longer to reach max speed (longer wind-up), and releases more force on impact (bigger hit
  reaction / hitstop). Clean cause and effect.
- Special move strengths (light/heavy, or held longer = charged) must look different: stronger = heavier,
  more damage, more hitstop, different pose/effects/sound, so players can tell versions apart.
- Shared animations save time and are fine when the moves don't need to be told apart (or are too fast to react to).
- An unusual animation signals an unusual use (Luke's short-range sand blast = a mind-game tool, not a zoning fireball).
- Sub-genres change the rules: SF Alpha = links (wait for recovery), hit-confirm, costly jumps -> slow, readable;
  Marvel vs Capcom = chain cancels light->medium->heavy (cancel recovery into the next startup), bigger effects,
  universal air block, air dashes -> fast, VFX scale signals the power level.

## 4. Dart - "Boxing vs Kung fu" (JCHCuloMIxk, 0:40 stick-node animation, no speech) - frame study 0.083-0.5 s
- Two clear silhouettes and styles: the boxer (blue) keeps a HIGH GUARD between every strike, bobs/weaves, short
  straight punches; the kung-fu fighter (red) uses wide stances and long kicks.
- Exchanges every ~0.15-0.25 s at close range; the guard comes straight back after each punch.
- Dash-ins carry a faint AFTERIMAGE/motion smear (one ghost frame) - speed reads without trails.
- Hits snap the head/torso back; misses slip past (lean out of the line).
- CAMERA does the drama: extreme close-ups on key punches (a motion-blurred fist filling the frame), low wide angle
  on kicks (legs huge in frame), then back to a wide shot to reset space.
- The knockout: slow-motion close-up, a WHITE flash frame, then X-RAY impact frames (inverted colours, the skull
  shown, green then red tint) for ~1 s, then back to normal.

## 5. Twist VFX - "Stylized Explosion VFX Tutorial | Roblox Studio" (J8uIGox3xfU, 16:34)
Chapters: basic setup 0:20, fire emitter 1:20, fireball + smoke layers 2:40, textures 4:08, movement + details 6:14,
glow + shock waves 9:39, wind, embers, polish 12:13.
- Explosion = a FLASH, then debris shooting out. Flash lifetime 0.03-0.05 s; pick a flash texture that is FULL in the
  middle (holes look wrong over the particles underneath); fairly high ZOffset. A second flash underneath with a slightly
  longer lifetime = a "one-two" pop. Stars are good flashes; shrinking size reads better.
- Build order: make the main explosion SHAPE first (a big fire texture, low speed, face camera, at the centre), THEN the
  small outer specks.
- Outer fire bits: emit in a RING - SpreadAngle 180 + VelocityParallel (NOT face-camera circles, which look flat) ->
  reads 3D. HIGH speed + HIGH drag (fling out, stop fast). Beginner mistake: no drag + slow speed = no impact.
  Randomise speed so it doesn't form a sphere.
- Size curve for things that burst: grow FAST then slow (ease-out shape), not linear.
- Smoke: copy the fire, make it black, layer it UNDER everything, raise transparency (visible but not pitch black),
  live a bit LONGER than the flames.
- Fire textures need natural contrast inside them; all-white textures look flat. Fade transparency in/out so nothing
  pops on or cuts off abruptly.
- Embers: an OFF-CENTRE speck texture shrinking while it rotates looks like a drifting ember; small; fade in; lower
  drag + low speed; lifetime matching the smoke; remove random rotation so they rise together; slight envelope.
- Flashing specks: non-circular shapes (cubes/shards) look better; when size pulses, randomise lifetime AND size a lot
  so they don't flash in sync.
- A little realistic smoke under a stylised effect adds texture variety - but mixing styles can look off fast; test it.
- Vertical streak textures pointed OUTWARD (rotation -90, squashed) suit explosions emitting in all directions.
- GLOW over everything: speed 0, face camera, lifetime ~0.8-1, constant size, HIGH ZOffset (pokes through the
  ground, sits over everything), transparency V-shape (fade in fast, fade out slowly), kept subtle.
- Shock wave: a subtle circle texture growing fast at the start; random rotation; don't overpower.
- Wind: Perpendicular, SpreadAngle 180, emit ~5, RANDOMISE SIZE a lot (uniform wind looks like garbage), slight
  rotation (-20..20); add 1-2 larger wind textures; a big face-camera shockwave (black worked to match the smoke).
- Lens flare / rainbow glow: LightEmission 1, big, very transparent - barely noticeable.
- Final check: after adding layers, the main impact may not read any more - scale it back up.

## 6. Gabriel Aguiar - "Unity VFX Graph - Ground Slash Tutorial" (qh3TEYUN6cA, 23:13) - Blender + Krita + VFX Graph
Chapters: modelling the slash 1:32, slash in VFX Graph 5:23, gradient texture 9:27, ground decal trail 11:29, scripts
14:06-16:52, debris in Blender 17:53, debris in VFX Graph 19:04.
- SLASH MESH from a bezier curve: draw the arc from the top view, Extrude 0.3 for height, convert to mesh (Alt+C), one
  edge loop in the middle pushed forward to give it thickness, then flattened; thinner at the top, thicker at the base.
- UVs drive the look: rotate the UVs so U runs along the slash, push the back loop to U=0 and the FRONT edge to U=1 ->
  a plain left-to-right gradient texture makes the leading edge brightest. "UVs are extremely important."
- Shade smooth; export FBX (selected only); Unity scale factor 100 (Blender exports small).
- One particle per slash (single burst), output = MESH particle, set size, rotate 90 to face forward, CULL MODE OFF
  (show both faces), set the PIVOT so the base touches the ground; soft particles fade where it meets geometry.
- Size over life (multiply) starting ~0.5 -> it grows into shape; colour = orange with HDR intensity.
- Texture: white -> transparent gradient (Krita, 2048), "alpha is transparency", wrap = CLAMP (else edge artifacts);
  colour over life white -> black with transparent end = fades out.
- GROUND TRAIL: spawn over DISTANCE (rate per unit 4), world space; a black decal (random size 1.75-2, rotated flat,
  fading out) + a smaller orange decal on top = burnt ground.
- Movement script: the slash snaps to the ground with a downward raycast every physics step (follows any terrain),
  moves by rigidbody velocity, slows with a lerp to zero, destroyed after a delay.
- DEBRIS: Blender Cell Fracture on a cube (source limit >10, recursion 1, noise 1), keep 2 chunks, apply transforms,
  export. Spawn over distance (rate 15): random grey colour matching the ground, random size 0.1-0.66, shrink at the
  end of life, random rotation +-360 on all axes, velocity x/z +-2 and y 0.5-3, gravity, plane collision bounce 0.2
  friction 0.8.

## 7. Gabriel Aguiar - "Unity VFX Graph - Muzzle Flash Effect Tutorial" (HISD_W-EwyE, ~17 min, Unity 6)
Chapters: VFX Graph muzzle, planes mesh in Blender, Flare01 texture in Material Maker, cone mesh, Flare02 texture,
flash, particles.
- A muzzle flash is very short: lifetime 0.1-0.15 s (random).
- Mesh 1 = "bi-plane": two planes crossed at 90 deg, PIVOT at the base (origin set to the base edge - "extremely
  important", so it scales out from the muzzle), centred, UVs so the texture runs vertically. Double-sided (cull off).
- Mesh 2 = a hollow CONE: a 16-vert cylinder with no caps, one end scaled to 0 (the point), project UVs from view
  bounds, a few edge loops pushed out with proportional editing for a bulb shape, pivot at the base.
- Texture (Material Maker, procedural): tiled squeezed circles masked by a rectangle -> warped with a gradient so the
  ends are pointy -> splattered round a circle (5 copies, rotation increment 0.25, random rotation/scale) -> blurred
  (sigma 25) -> multiplied with wavelet noise -> colourised. Reused, splattered 4x, for a sun-burst cone texture.
- Blend ADDITIVE (use alpha on very bright backgrounds). Random scale per shot (x 1.5-2, y 0.6-0.8) and random roll
  0-360 = every shot looks different. Orange-red with HDR intensity 6-8; colour-over-life multiply, alpha fade.
- Size over life (multiply) grows quickly from small.
- FLASH: a camera-facing quad (orient to camera), size ~3, pushed slightly forward, short and bright.
- Sparks: a burst of ~10 quads, life 0.2-0.6, spawned on the base of a cone (radius 0.1) facing forward, speed 5-15,
  no direction blend (they fly straight).

## 8. Eric (game VFX artist) - "Unity Particle System: Beginner To Intermediate" preview (MN9pXlaIlpA) + playlist
Playlist (~30 Unity VFX tutorials): stylized AOE, rising shockwave, thunder, slash/trail/airflow, fireball,
dissolution & explosion, dark shock, sword slash, dragon fire, holy wings, waterball, magic bullet, shields, stylized
trails, ground explosion, weapon effect, arrow. The preview teaches a layered FLAME:
- Work on a BLACK background + dark grey floor so the effect reads; reset positions.
- Randomise almost everything a little (speed, lifetime, size, start rotation, rotation over lifetime both ways) -
  it adds layering and richness; nothing monotonous.
- Colour: fade alpha IN at the start and OUT at the end (natural); bright orange first, darker later.
- LAYER 1 bright flame: additive smoke texture, size shrinks at the end.
- LAYER 2 dark smoke: copy layer 1, material blend = FADE/alpha (not additive) so it reads as solid dark; ORDER IN
  LAYER behind the bright layer; slightly different size/speed/lifetime; darker colour; ends grey-black.
- LAYER 3 sparks: additive glow texture, small, STRETCHED, sorted in front, NOISE for jittery jumps, stay bright.
- LAYER 4 glow: ONE particle, no emitter shape (sits at the centre), glare texture, kept weak so colours don't
  blend into mush; flicker via alpha keys - start alpha MUST equal end alpha or it pops when looping. Soft particles
  fade where it cuts the floor (or just raise it - cheaper).
- LAYER 5 floor glow: a horizontal billboard on the ground = the fire lighting the floor (instead of a real light).
- LAYER 6 flipbook flame: a 6x6 sequence texture via Texture Sheet Animation; more cycles = faster; no rotation.
- As layers pile up, turn each one's brightness DOWN and shrink the core so the middle isn't "puffy or mushy";
  check from several angles for sorting problems.
- Cartoon vs realistic fire: the particle settings are almost the same - the TEXTURES make the style.

## 9. Gabriel Aguiar - "Unity VFX Graph - Magic Orb Effect Tutorial" (7bMOhNUA1bI, 16:30) + his VFX Graph playlist
Playlist: weapon effect, portal, flamethrower, black hole, warp drive, burning paper, loot drop, lightning shader,
muzzle flash, hits and impacts, ground cracks/fissure, heat distortion, BFG shot, character effects, disintegrate,
ice attack, Thunderlord, snow, stylized fire, blood, electricity, meteor rain, stylized smoke.
- An orb = 3 systems driven by a few EXPOSED parameters (size, colour, rates, lifetime) so one asset makes many variants;
  every distance is "size x k", so the whole orb scales with one number.
- TRAILS: spawn in a sphere (radius = size), TURBULENCE moves them, CONFORM TO SPHERE (radius = size x 1.5, attraction
  ~10, stick force ~5) keeps them wrapping the orb -> streaks orbiting a sphere. Thin (0.01-0.02 x size), shrinking
  over life.
- BEAM/core: one particle per second, life 2 s, a big soft glow quad, colour divided down (not blown out), ADDITIVE,
  alpha keys 0 -> 1 -> 0 (fade in and out, no popping).
- DUST: thousands of tiny additive particles (size 0.01-0.02), turbulence + conform to sphere; PERLIN CURL NOISE
  (fed the particle position + time, REMAPPED from -6..6 to -1..1) offsets the sphere centre and the turbulence field
  -> a tight, living cluster round the sphere.
- Two colours (blue + purple, or blue + yellow) for trails vs dust is enough to make it rich.

## 10. Gabriel Aguiar - "EASY EXPLOSIONS in Unity - Particle System vs VFX Graph" (adgeiUNlajY, 12:32)
A 4-layer explosion recipe (numbers worth copying):
| Layer | Count | Life | Speed | Size | Notes |
|---|---|---|---|---|---|
| Sparks | burst 15-25 | 0.2-0.8 | 2-20 (or 5-19 spherical) | 0.05-0.4 | sphere r 0.2, STRETCHED billboard / align to velocity (scale x 0.2-0.8, y 1-2), shrink over life, HDR orange + bloom |
| Flash | 1 | 0.1 | 0 | 5-8 | no shape, big -> small |
| Fire | 10-12 | 0.2-0.4 | 0.5-3 | 0.5-2.25 | sphere r 0.2, big -> small curve, bright orange |
| Smoke | 10-12 | 0.4-0.6 (longer) | 0.25-2 (slower) | 1.5-3 (bigger) | pure black, non-emissive, rendered BEHIND everything (order -1) |
- No looping, rate 0, bursts only. Smoke = copy of fire, darker, bigger, slower, longer, sorted behind.
- Name/sort outputs so render order is explicit (smoke before everything).

## 11. "Unity VFX Tutorial - Lightning effects" (oy67wbtPC9A, 13:21) - realistic lightning from particle trails
- Bolts = particles that leave TRAILS, emitted from a hemisphere aimed down, pulled by a strong force (7..-7), world
  space, killed on ground collision (bounce 0, lifetime loss 1). The particle itself is hidden; only its trail shows.
- NOISE on the particles makes the jagged path. Fast bolts break the noise (trail points too far apart) -> raise the
  SIMULATION SPEED (x4) and scale lifetime/duration by the same amount -> dense points, crisp zig-zags.
- "Principle, most important": the bolt texture is a thin line drawn NEAR THE EDGE of the texture (not the centre), and
  a scrolling FBM noise texture DISTORTS the UVs -> the line can bend across almost 100% of the width. A centred line
  can only bend one way (or looks weird both ways).
- Each trail gets a random noise offset (custom vertex data) so no two bolts look the same.
- Width over trail = a gradient that tapers both ends (smoother tips). Texture scale 0.5-0.6.
- Impact: a SUB-EMITTER on collision - one bright flash, life 0.1, small -> big, plus a light that flicks on for
  that frame; add sparks and a small ground lightning for "heat".
- Applies to Roblox: Beams with a scrolling noisy texture + random TextureOffset, or segmented beams; flash +
  light pulse on the hit point.

## 12. Gabriel Aguiar - "Unity VFX Graph - Stylized Orb" (Y19LzouHe7I, 20:08)
Chapters: duration, background, core, floating particles, sphere, Blender sphere, orb shader, Material Maker voronoi,
shader scroll.
- One DURATION property drives every system's loop (play once for 10 s) so the whole orb lives and dies together.
- BACKGROUND flare: a big (5) soft particle, spawn 2/s + an instant burst of 1, colour = dark purple almost black ->
  fade; SOFT PARTICLES so it doesn't cut through geometry.
- CORE flare: a copy, smaller (2), bright purple with HDR intensity -> white in the middle -> fades.
- Floating motes: tiny (0.01-0.05), bright, spawned in a small sphere (r 0.4), TURBULENCE intensity random 0.5-3,
  frequency 10, shrink at end of life.
- "The trick used in many game effects": a SPHERE MESH that looks lit from the inside and dark outside. Shader:
  render BOTH faces; FRONT faces = dark purple, BACK faces (seen through the holes) = very bright HDR purple
  (is-front-face branch); a VORONOI texture raised to a power + ALPHA CLIP erodes holes into the shell; the texture
  scrolls. Result: a dark cracked shell with glowing light leaking through.
- Voronoi made in Material Maker (procedural voronoi in-shader causes artifacts -> bake a texture).
- Roblox equivalent: two nested spheres - an outer dark shell with a cutout-style texture (transparent holes) and a
  bright Neon/ForceField inner core seen through the holes; or a dark MeshPart + SurfaceAppearance with
  AlphaMode Transparency over a Neon core.

## 13. "Create VFX & animations with Unity's particle system" (mJ3k_DLxRU0, 12:01)
- Ability VFX are particle "animations" with a clear start and stop: rate 0, BURSTS only.
- Duration = how long it EMITS, not how long it lasts. Total length = start delay + duration + max lifetime.
- Lifetime = each particle's countdown; with a single burst, lifetime IS the effect length.
- Speed 0 = stays in place (burn marks, decals, glyphs); negative speed = particles move INWARD (coalescing charge).
- START DELAY sequences the parts of one effect: anything that isn't at t=0 gets a delay (a burn mark at 0.1 s after the
  blast, late embers after the smoke) -> choreography from delays alone.
- Structure: a parent that emits nothing + one child system per job (side smoke, burn mark, late embers...).
- Randomise counts (embers 6-10 per play), lifetimes (1.2-1.6) and speeds (3-4) so a repeated effect never looks the
  same ("each explosion has its own flavour").
- Lightning strike = one particle, life 0.2, speed 0, with a SCROLLING texture -> animated look from a single quad.
- Magic circle (pentagram) = ONE particle with an image, animated purely by SIZE over life (grow a bit) + COLOUR over
  life (fade) + random start rotation. Particles can be any image or mesh.

## 14. Gabriel Aguiar - "Unity VFX Graph - Vertical Beam Attack" (eYzihHPtGJE, 17:53) - very relevant to the X-Burner
Chapters: cylinder mesh 2:10, beam core 3:02, background 4:58, fresnel cylinder 5:56, voronoi layer 8:47, electric
layer 12:55, getting the MOTION right 13:51.
- Mesh: an open cylinder (no caps), moved up so the PIVOT is at the BOTTOM -> it grows from the ground. Scale
  (1, 1, 15) tall.
- Layers = nested cylinders, each slightly wider:
  1. CORE r=1: no texture, HDR colour (50, 17, 9) = blinding orange, grows in height over life (z 0 -> 0.1-0.15 curve).
  2. BACKGROUND r=4.9: dark purple (0.075, 0, 0.22), alpha 2 (opaque), rendered FIRST (behind).
  3. FRESNEL r=5: edges bright, centre transparent (fresnel power ~5.5, HDR (68, 7, 3)) -> a glowing rim.
  4. VORONOI r=5.2: scrolling voronoi with ALPHA CLIP ~0.65-0.7, tiling stretched (x 7.58, y -0.5) -> streaky spikes;
     orange-red HDR (11.3, 1.65, 0.77).
  5. ELECTRIC r=5.4: the same voronoi recoloured BLUE, stretched more (y -0.4), clipped harder (0.8) - just a touch of
     the complementary colour = "punchy anime feeling".
- MOTION is "extremely important": ONE shared curve drives the X/Y scale of every layer - starts at 0, punches out
  past 1 fast (~0.05-0.1), then WOBBLES (above/below 1 at 0.2, 0.3, 0.4 ... speeding up towards the end), then
  collapses to 0 at the end. Without it the beam just grows and pops off.
- Roblox mapping: nested cylinders (Neon core, dark ForceField/back shell, a fresnel-like ForceField rim, scrolling
  streak textures via Beams), all scaled by one wobble curve each frame.

## 15. Gabriel Aguiar - "Unity VFX Graph - Lightning Shader Effect" (40m_HUENh3E, 16:43)
- Two ways to make lightning: hand-drawn FLIPBOOK (best, needs drawing skill) or PROCEDURAL (a shader distorting a line).
- Procedural: a thin RECTANGLE (width 0.1, height 2) whose UVs are LERPED towards a SCROLLING noise (noise scale,
  noise speed via time x speed into the offset); the lerp amount = distortion amount. Colour HDR x rectangle; alpha =
  rectangle.
- Strike: one plane particle, life ~0.5, no movement. Height animated by a curve over age (0 -> 6 by 20-30% of life),
  PIVOT at the top (y=1) so it grows DOWN from the sky; WIDTH curve thins it to nothing at the end (real lightning does).
- Layers: FLASH (life 0.2, size 7, big -> small, additive), GLOW (copy: life 0.6, size 3, half intensity), IMPACT FLASH
  at the bolt's end (offset -1.2) with a DELAY ~0.15 s (when the bolt arrives), IMPACT SPARKS (30, life 0.3-0.8,
  faster upward, stretched along velocity, scale 0.1-0.5) and an IMPACT GLOW, all sharing one impact-delay and
  impact-offset parameter so they stay in sync.
- Two colours: the bolt brighter than everything else; tune timings at play-rate 20 (slow motion).

## Frame study: Vertical Beam end result (eYzihHPtGJE, 7.3-9.1 s at 0.12 s)
Beats: a tiny orbiting charge marker on the ground (~0.8 s) -> one EMPTY frame (the pause before the hit) -> a WHITE
ground flash -> the beam bursts out WIDE with a red ground ring decal -> narrows into a tall streaky column (orange
core, blue electric streaks) with sparks and debris -> the ground ring spreads and fades. The empty frame before
the flash is anticipation by absence.
