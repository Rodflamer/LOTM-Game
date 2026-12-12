# X-Gloves v4 quality overhaul (started 2026-11-21)

Request: "using what you have learned from all of these videos, do a complete overhaul in quality, revamp the
gauntlets for v4, rework all move vfx to have higher quality, cleaner animations, and smoother combat with cleaner
m1 strings and systems".

Rules carried in: one clean read per move · no Trails · wind = the user's own emitters only · no smoke puffs / black
wisps · strings stay light · impact = flash → shape → linger · one shared motion curve · anticipation by absence ·
two colours + a touch of the complement · fake light on the floor · randomise every layer a little.

## Phase 1: smoother combat + cleaner M1 strings (code only) - DONE, place v484
- **Client prediction:** your own M1 / M2 / air / launcher animation starts on the click, not after the server round
  trip (before, the server's start time made the first ~ping of every punch get skipped, so the coil vanished).
  The server stays in charge of hits; a wrong guess is corrected by the server's animation.
- **Hit-confirm cancel:** a landed light hit lets the next one come out early; a whiff keeps the full recovery.
- **M1 string keys rebuilt** with the fighting-game rules: 1-frame anticipation on lights, a snap with overshoot, the
  contact pose held 3-4 frames, a quick recoil, a settle into guard with a small overshoot. Steady rhythm
  (contact at 0.09 / 0.11 / 0.14 / 0.17 / 0.28 s), alternating footwork, hips and shoulders leading.
- FX timing (smears, gusts) follows the predicted start.

## Phase 2: cleaner animations for every other move - DONE, place v485
Air string, M2 string, launcher, breaker, the 21 specials' stances: same key rules, foot planting, follow-through,
no dead holds; idle guard breathing.

## Phase 3: every move's VFX to the quality bar - DONE, place v486
Move by move (base 10 + Dying Will 11): one clean read each, the impact kit, shared motion curves, floor glow instead
of point lights, randomised layers, the user's wind for pressure. Review sheet of screenshots for the user.

## Phase 4: v4 gauntlets
Concept first (renders on the canvas) for the user's OK - uploads are permanent. Clean sub-d hard-surface topology
from the start (support loops, no fan caps, quad spheres, weighted normals), bigger readable shapes, panel lines,
the sky ring. Then bake / split / upload / template swap (v3.1 kept as backup).

## Status
- Phase 1 built and saved (place v484). Tested with simulated mouse clicks on the Test Dummy: Jab -> Cross -> buffered
  Hook chained, hands moving ~1 frame after each click, no script errors. Studio has no network delay, so the online
  gain from prediction is not measurable there. Not yet felt with real keys online.
- Phase 2 built and saved (place v485): Rising Fist, Breaker, Palm Strike, Twin Palm, Ascend, the 4 air hits, Air Slam,
  Flame Punch and 7 special stances (PalmShot, PushBoth, StompDown, Absorb, StepDash, Rise, ArmsUp) now end in a recoil +
  settle, holds drift instead of freezing, the big moves hold their anticipation. All 38 animations pass a headless
  sample check; in Play the ground strings, M2 string, Breaker, launcher -> 4 air hits and two specials ran with no errors.
  The Test Dummy is pinned in place, so juggles must be tested on tyrengramm1. Idle guard breathing was NOT added (it would
  fight the walk animation) - left out on purpose.
- Phase 3 built and saved (place v486): shared fixes (flameRing was drawing NOTHING since the fire meshes went off - now a
  flat ring particle; light() = floor glow + a dimmer PointLight), the X-Burner beam became `layeredBeam()` and now also
  drives Twin Burner (2 palm beams converging + main beam) and Condensed Burner (one thin gold beam), white-hot parts capped
  so wide beams never blow out, the impact kit on Axle / Nova / Cyclone / Cannon / Drill / Stomp / Volley / Twin Burner /
  Eruption / Rising Sun / Condensed, debris on Drill, Twin Burner and Eruption, Zero's Neon blob -> ForceField shell.
  All 21 moves fired in Play with no FX errors; Twin Burner and Condensed checked in screenshots.
- Phase 4 REVISED (user, 2026-11-22): the design revamp was rejected ("return the design to v3 but adjust the topology to
  be 10x cleaner and have that be v4"). v4 = v3 design + clean topology, `make_gauntlets_v4.py` (revamp archived as
  make_gauntlets_v4_revamp_rejected.py / v4_revamp_rejected/). Audit (`audit_build.py`): 2506 -> 107 defects (23x),
  open edges / n-gons / poles6 = 0, 96 flat-cap tris, 11 slivers; game tris 63k -> 70k, biggest mesh 18.9k.
  Wireframes: `render_wire.py` -> v4_topology/cmp_*.jpg.
- WAITING on the user's OK before bake / split / upload (permanent assets) / template swap.
