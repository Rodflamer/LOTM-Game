# Reference study notes (2026-11-21) - raw, folded into Obsidian later

## 16 TikTok VFX clips (Downloads/*.mov|mp4) -> ref01-16.jpg overview sheets, b*.jpg 10-15 fps bursts
1. brookz34 fire punches down a corridor (ref01, b01): each hit = ONE bright yellow-white core flash (~0.1 s, 1-2 frames),
   then a dark translucent shock ring/disc around the hit, embers flung out that linger ~0.5 s, and a red glow card
   painted on the nearby walls/floor (fake light). Whole hit gone in 0.3 s; embers linger. Light, punchy, readable.
2. brookz34 fire explosion on ragdolls (ref02): fireball sphere with cracked lava texture + a pale shock dome, bodies
   ragdoll and tumble; flames stick to the body for a moment.
3. d86_vfx "clean" orbs (ref03): fire / blue electric / white sparkle, all small, high-contrast cores, thin sparks,
   on black. Clean = few elements, sharp core, no haze.
4. brookz34 purple combat (ref04): purple flash + black ink cracks + white air ring on hits; ragdolls.
5. brookz34 greatsword slam (ref05, b05): rock SLABS pushed out radially and tilted (not round rocks), grey air
   swirls hugging the ground, a vertical dust column, one big white crescent swirl on the spin slash (on 2-3 frames).
6. itsjustfir3 fire ultimate (ref06, b06): dark dome cast over the arena, white star glint at the start, cel-shaded
   toon flames (flat 2-3 tone, hard edges) everywhere, then FULL-SCREEN colour transition frames (white -> orange
   streak wipe -> red) = anime cut.
7. itsjustfir3 red/black orb (ref07): red sphere charging, white-hot core, black hole + pink rim, red smoke.
8. the.forgotten.uni "training to be a vfx pro" (ref08): crossed blade beams, swirl portals, ink-brush impact frame
   (black on white), 4-point star glints with long horizontal flares, jagged blue 2D shards.
9. brookz34 aura showcase (ref09): colour-shifted auras made of thin bright streaks wrapping the body + sparkles;
   finisher = white-out with the character as a black silhouette (impact frame).
10. xylovesanime0 fire impact on rock (ref10): flames + flung molten chunks + scorch ring; looped.
11. sailent.sfx pink cubes (ref11): geometric (cube) particles, neon pink, ground decal circles.
12. hovark_ "first 2D VFX test" (ref12, b12): hand-drawn 2D SMEAR frames on a kicking leg (jagged white
    shapes behind the limb, 1 frame each) + a 2D air spiral at the feet on the spin. Poses are HELD and snap
    between extremes (animated "on twos"): that's what makes it feel anime.
13. kuzzzzee punch barrage + lightning punches (ref13, b13): every punch = a big white starburst sprite for 1-2
    frames at the fist, a straight white thrust line from the fist, and a translucent air RING wrapped round the arm
    that lingers ~0.3 s. Crouched, low, leaning stance; wind-up ~0.3 s; the finisher ends in a brown dust burst +
    white crescents. Lightning version: jagged blue bolts off the fist on each hit.
14. fadewhizz "Haymaker" (ref14): blue electric lines dragged behind the fist along the floor, a glass shock-dome at
    impact, dark skid mark, black debris flecks. Made with Roblox + After Effects + Blender.
15. dev_forgestudio (ref15): anime close-ups, white/black impact frames, spiky crown of flame, red-white energy ring,
    white-out circle.
16. uksd_ TearDrop (ref16, from meinekohassy): thin blue light ribbons swirling, a single point of light that
    stretches to a vertical streak (anticipation), then a bloom of streaks, a swirling energy cocoon, and it ends in
    floating sparkles + a starburst crack on the ground.

### Takeaways (apply)
- An impact is 3 beats: FLASH (1-2 frames, biggest, whitest) -> SHAPE (ring / crescent / starburst, 0.1-0.3 s) ->
  LINGER (embers/sparkles/dust 0.4-0.8 s, small). Our light string already does flash + streak; the missing beat is
  a short-lived shape (air ring) and lingering embers on finishers.
- Fake light: a coloured glow card on nearby floor/walls sells fire without a PointLight blowing the body out.
- Animation: hold the extremes, snap between them (stepped/"on twos" feel) - wind-up held, strike in 1-2 frames,
  recovery held. Low wide stance, lean into punches, hips rotate.
- Smears: 1-frame smear shapes on fast limbs are the anime trick for speed.
- Clean = few elements with a sharp bright core; avoid haze.
- Ultimates: dome / screen-colour transitions / silhouette impact frames.

## Tekken 8 - Jin sample combos (youtube wV3GTKQda6s), watched frame by frame (0.067-0.1 s steps)
- Contact pose is HELD: the punching arm is fully extended at contact for ~3-4 frames (0.1 s) while the spark
  blooms, then snaps back. The hold is where the power reads.
- The OTHER fist pulls back to the chest/hip at contact (counter-pull), shoulders and hips turn ~40-45 deg into
  the punch, weight forward over a wide low stance.
- Hit spark: orange-white burst at the contact point for ~3 frames + a few flecks, then gone; the defender folds at
  the waist toward the hit direction.
- Juggle punches come every ~0.25 s, alternating arms; the defender stays folded in the air.
- Big ender: wall break - camera CUTS to a dramatic angle following the defender through the wall, debris flying.

## Fighting-game animation principles (Skullgirls GDC 2014 / Mariel Cartwright, via 80.lv; Schlitter pixelblog)
- Silhouette first; clear attack poses.
- Anticipation: even ONE frame adds readability and power; too much feels like input lag (player moves stay short).
- Favour keys: with few frames, emphasise the important poses (anticipation, contact, follow-through).
- Smears fill big gaps in one frame; follow-through on hair/cloth covers missing in-betweens.
- Overshoot one frame past the contact pose then pull back = snap.
- "Break" limbs (over-extend) for power; players don't notice, they feel it.
- Recovery too long = sticky; frame data: startup (to first active frame) / active / recovery; jabs ~10 f startup,
  hitstop ~8 f on SF heavy hits.

## Modelling: Blender Guru beginner donut 2026 (youtube z-Xl9tGqH14, 4h20, chapters 0:00 basics, 28:16 basic modelling,
## 59:05 organic modelling, 1:30:13 materials, 2:03:46 texturing, 2:35:40 UV unwrapping, 3:09:26 scattering, 3:46:11 lighting)
- Model from REFERENCE images, not imagination - the brain drops the small details (lips, seams, rims) that sell realism.
  Front/side orthographic views are best; with a photo, match proportions by eye (perspective distorts).
- Start from a primitive (cylinder), shape it by selecting edge loops (Alt+click) and scaling / sliding (GG) them;
  subdivision surface for smooth forms.
- Subsurf rounds everything between two loops: to tighten an edge add SUPPORT LOOPS close to it (Ctrl+R) or use an
  EDGE CREASE (Shift+E) - crease = no extra geometry but a little stretching.
- Starfish pole on a cap: inset the cap face to clean it up.
- Apply a modifier (solidify) BEFORE extruding new parts from it, or the modifier also thickens the new part.
- Extrude from a face centred where the part should join so the join is part of the geometry (bevelled blend).
- Bad shading after edits: Shade Smooth, then recalculate normals outward (Shift+N); normals = hidden outward line.
- Fix pinching by sliding loops; add loops only where detail is needed.
- "Imperfection is the digital perfection": perfectly straight = fake; proportional editing to add randomness.
- Fill a ring: N-gon (one face) or triangle fan.
- UV unwrap = cutting a paper model to lay flat: seams (Ctrl+E mark seam) in HIDDEN places, separate parts at their
  joins, live unwrap to watch it, check stretching with a checker/texture; primitives come unwrapped for free.

## Topology (search: Polycount / Frank Polygon threads, Blender Artists, meshy.ai topology guide)
- Support loops: keep them CLOSE to the crease; the gap sets how sharp the highlight is (far = soft putty look).
  Block out the big shapes first, add small loops (bevel/chamfer) last.
- Poles (5+ edges): keep them off curved surfaces, or right next to support loops; they cause shading dimples.
- N-gons: fine on FLAT faces bounded by support loops; avoid on curves. Triangulate the game mesh before export
  (controls how it's split so baked normals match).
- Game mesh: high-poly -> low-poly retopo -> bake normals; quads for deforming parts, tris fine for static props.
- Weighted normals / custom split normals make large flat faces shade flat on a low-poly hard-surface mesh.
