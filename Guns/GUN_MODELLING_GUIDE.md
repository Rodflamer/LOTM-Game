# Gun modelling guide (Blender → Roblox)

What I learned from the user's reference guns, written so the next gun starts from here.
Code: `gunkit.py` (this folder). Worked example: `../Pistol/make_pistol_v4.py`.

## The two references

| File | How it is built | What to take from it |
|---|---|---|
| `RobloxAssets/pistola1.blend` (Taurus-style, 2019) | ~23 separate parts, each extruded from a circle or plane outline, modifiers applied, flat shading, two-tone (grey slide, black frame) | **Flat 45° chamfers** on every hard edge (not round bevels); recessed details with real depth (round-ended cocking grooves, stepped slide sides, sunken ejection port); small separate parts (sights on bases, knurled hammer, ridged levers, pins); smooth curved frame outline; ribbed grip as geometry |
| `RobloxAssets/M2 .50cal machinegun.blend` | 84 parts with LIVE modifier stacks: Mirror → Boolean (hidden `BOOL*` cutter objects) → Bevel (angle limit, 2–5 segments, round profile 0.5) → Subdivision Surface (1–3) → smooth shading; Array for rivet rows, Solidify for sheet metal; PBR maps on the big parts | **Soft rounded edges everywhere** (thin highlight along every edge), domed rivet rows along plate edges, slotted screws and castellated nuts, layered plates with inset grooves, holes with rounded rims. Game-ready equivalent: `Kit(soft=True)` = 3-segment round bevel + hardened normals + smooth shading |
| `RobloxAssets/Beretta M9 pistol.blend` | ONE low-poly mesh (6.7k tris), fully smooth-shaded, all fine detail from 4K baked maps (base colour, normal, height, roughness) | Correct **proportions and anatomy**, especially the handle: raked grip with palm swell, raised panels in a frame pocket, grooved backstrap, beavertail, thin open trigger guard, magazine baseplate, lanyard loop, levers on pivot pins |

Two valid workflows: **modelled detail** (pistola1, and what gunkit does — works in Roblox with plain materials) and **low-poly + baked maps** (Beretta — needs a SurfaceAppearance with ColorMap/NormalMap/RoughnessMap in Roblox). For Roblox without textures, model the detail.

## Anatomy checklist (what every handgun has)

**Barrel / slide (upper)**
- Bore with a crown; the barrel tip stands slightly proud of the slide/muzzle face.
- Recoil-spring guide (rod end in a housing) under the bore.
- Front sight on a dovetail base; rear sight with a notch; 3 dots (front post + both rear ears).
- Cocking serrations at the rear (sometimes front too): slanted, round-ended, recessed.
- Ejection port on the RIGHT side (+Y) with the chamber hood visible inside.
- Chamfered top edges / flats; slide-to-frame seam line.

**Frame (lower)**
- Dust cover under the barrel, optional accessory rail with transverse slots.
- Trigger guard = a THIN open loop (rounded or squared front, flat bottom), never a solid block with a hole.
- Trigger: curved blade hanging inside the guard, tip forward, on a visible pin.
- Exposed hammer (pivot pin, spur with knurling, often a ring hole) or a striker end.
- Levers on pivot pins: slide stop (left, above the guard), takedown (front), safety/decocker (rear, often ambidextrous), magazine release button (behind the guard).
- Pins: trigger, hammer, sear, slide stop.

**Grip / handle**
- Raked back ~15–20° from vertical; long enough for a full hand (≈ 0.35–0.55 × slide length; a hand cannon with long barrels sits at the low end).
- Palm swell on the backstrap curve; beavertail tang over the web of the hand.
- Grip panels: raised, sitting in a shallow POCKET in the frame, with texture (checkering or ribs), a screw top and bottom, often a medallion.
- Backstrap: vertical grooves. Front strap: horizontal finger grooves.
- Magazine well flared at the bottom; magazine baseplate sticking out below it; optional lanyard loop.

## Proportions that make it read as a gun
- Bore axis sits just above the top of the hand; the grip starts right under the rear of the slide.
- Trigger guard is in front of the grip, its bottom roughly level with 1/3 down the grip.
- Grip front-to-back depth ≈ 0.45 studs for a Roblox pistol; full height ≈ 0.9–1.0 studs.

## Construction rules (gunkit)
1. Draw everything in a **side view** in drawing units (SVG-like: x toward the grip, y down) and extrude across the thickness: `K.prism / K.box / K.outline` (mini path with M L H V Q C).
2. Build each part as its own object, cut details with EXACT booleans (`K.cut`), add proud parts with `K.add`.
3. Finish hard edges with `K.chamfer(ob, width)`. `Kit(soft=False)` = flat 1-segment chamfers + flat shading (pistola1 look); `Kit(soft=True)` = rounded 3-segment bevels with hardened normals + smooth shading (M2/Beretta look, the user's preferred finish since v5). Soft bevels roughly double the triangles: watch the 20k limit. `K.rivets(...)` for domed rivet rows.
4. Model one side (+Y) and `K.mirror_y` for symmetric side parts (panels, levers, plates, bolts).
5. Join parts by **material** into a few objects; each becomes one Roblox MeshPart: keep each < 20,000 triangles (`K.flat_and_report` warns). Checkering is the expensive part — widen the spacing if a panel goes over.
6. Booleans can leave an empty material slot: after cutting, `ob.data.materials.clear()` before assigning the real one.
7. Render with `K.studio_lights_and_camera()` from both sides (+Y shows the ejection port/slide stop), the muzzle, the rear and the grip before showing the user.

## Roblox import notes
- GLB imports at 1 unit = 1 stud; GLB colours arrive grey → set MeshPart Material/Color after insert.
- The model is rotated on insert: measure part offsets in Studio (e.g. Frame→Barrels) to find the axes before setting a Tool Grip.
- Tool: frame/grip part = `Handle`, everything else welded + Massless; Grip position = the grip centre in the Handle's space.

## Blades (learned from Katanas.blend, 2026-11-18)
Measured by slicing the katana blade (`lame`, 678-vert quad cage + Subdivision Surface level 1 viewport / 3 render, all smooth-shaded, UVs for a hamon texture):
- **Cross-section is not a wedge.** Spine (mune) rounded at ~0.75 of full thickness → full thickness → a **fuller groove** (bo-hi) near the spine dipping to ~0.62–0.75 → the **ridge line** (shinogi) at ~35–40% of the width, the thickest point → the flat (ji) falls away in a slight convex curve → a **thin but non-zero edge** (~6% of spine thickness).
- **Distal taper:** thickness drops ~22% base→tip, width ~14%; the tip (kissaki) has its own curved geometry where the ridge runs into the edge.
- **Coloured edge band = hamon:** its border is a wavy line, not a straight band. Model it as a cage column whose position wobbles along the length (two sine waves).
- **Build as a low-poly quad cage + one applied subdivision + smooth shading with sharp-by-angle (~60°).** No booleans on blades; curvature comes from the path (the katana used curve/lattice deforms).
- **Small sharp parts (thorns, barbs, fins) are little blades too:** centre ridge, edges thin, tip pointed, thickness tapering. Flat extruded plates read as cardboard.
- Multi-material meshes: build one mesh with material indices, then `separate(type='MATERIAL')` and join by material = one Roblox MeshPart per material.
- Render with view transform **Standard** for saturated glow colours (AgX turns bright crimson pastel pink, unlike Roblox).
- Worked example: `RobloxAssets/Scythe/make_scythe_v4.py` (`ridged()`, `ridged_thorn()`, katana-section blade).

## Texturing, bevels and extrude (learned from Mjolnir.blend + Sythe.blend, 2026-11-18)
**Mjolnir** (PBR, game-ready): the hammer body is only 302 quads. Its chamfers are real 1-segment geometry with **sharp edges + custom (hardened) normals**; panel slots are inset + extruded. All fine detail is **baked into 2048 px maps**: Base Color (scratches and edge wear), Metallic, Roughness, Normal (baked from a separate 18k-tri "Design" mesh of knotwork), and **Emissive**. The **glowing symbol exists only in the Emissive map**, not in the geometry. Material = Image Textures (UV) → Principled; Normal through a Normal Map node; colour maps sRGB, data maps Non-Color.
**Sythe** (2013): one smooth-shaded mesh, about 90% quads, valence-4. Every spike is **extruded from the body in steps, tapering to a point**, with holding loops (36% thin strips) to keep the shape crisp.

Rules:
1. **Spikes, horns, barbs:** extrude, not prisms. Diamond base face → repeat (extrude_face_region → rotate about Y by curl/steps → translate along the heading → scale about the centre by ~0.8–0.87) → scale the last ring to 0 → pointmerge. Delete the previous cap after each extrude (it stays inside otherwise). Optional side prong: start a second spike from a mid-step centre. Code: `extrude_spike()` / `spike_object()` in `Scythe/make_scythe_v5.py`.
2. **Hard-surface bevels:** bevel modifier with `harden_normals=True` + smooth shading (`hard_chamfer()`), so big faces stay flat-lit and only the chamfer strip catches light.
3. **Surface texture (lava cracks, wear):**
   - smart-UV-unwrap the joined part;
   - build a procedural material (Voronoi DISTANCE_TO_EDGE warped by noise = cracks; a large noise mask so the cracks gather in patches; Pointiness = worn edges; crack height → Bump);
   - **bake** DIFFUSE (colour pass only), EMIT, ROUGHNESS and NORMAL to 1024 px PNGs;
   - swap in a material built only from those maps, and render that (it's what Roblox gets).

   Code: `Scythe/lava_bake.py`.
4. **Symbols and logos = textures:**
   - draw the symbol (PIL) as a colour map plus a glow/emissive map;
   - put them on a lens or face with a **flat planar UV**;
   - overwrite the primitive's own UV layer, because a new layer is not the one that renders.
5. Roblox: baked maps → SurfaceAppearance (ColorMap, NormalMap, RoughnessMap, MetalnessMap); keep each part's maps at 1024 px.

## Matching a reference exactly: trace it (scythe v6, 2026-11-18)
- When the user wants "as similar as possible, curves and all", don't hand-place shapes; **trace the reference image**.
  `Scythe/trace_reference.py`:
  1. colour-segment the image (dark metal vs pink blade; tiny pink bits fold into the metal);
  2. split it across lines perpendicular to the shaft;
  3. run marching squares on a Gaussian-blurred mask;
  4. link the segments as an *undirected* walk (segment directions aren't consistent);
  5. smooth with [¼ ½ ¼] (2 passes) and simplify with RDP (eps ≈ 0.8 px) to kill pixel wobble;
  6. erode the mask 4 and 9 px for inset plate levels.
- **Build the outlines with curve tools:** a 2D Curve with fill BOTH, `extrude` = half-thickness − bevel, `bevel_depth`, `bevel_resolution` 0–1, and `offset = −bevel` to keep the traced silhouette. Rotate X 90°, then convert to a mesh. Stack 2–3 levels (full outline, inset 4 px, inset 9 px) for Mjolnir-style stepped panels.
- **"Part of the handle":** join plates, shaft, ring and ornaments into ONE mesh with one material and one baked texture set (one MeshPart). Apply a Weighted Normal modifier for clean shading.
- **Mjolnir-style band design:** boolean-cut a recessed channel strip into the top plate, then place a chain of small raised ornaments (alternating leaves and diamonds) plus a thin threading rail inside it.
- **Blade metal:** give the blade real UVs from its construction (u along, v across) and write the material in UV space:
  - brushed streaks = noise on (u·3, v·150);
  - colour graded from spine to edge;
  - the hamon wave from the UVs;
  - emission only near the edge (v⁸).

  Bake it (`Scythe/metal_bake.py`). Put the colour band where it will be **visible**: if a guard covers the top 60%, the hamon goes at ~0.87.
- Filter traced point lists with median-of-3 before using them as curves (one bad column makes a dent).

## Gauntlets, rigs and hard surface (learned 2026-11-20 from INFINITY GAUNTLET, Realtime muscles, Animated Book, DeLorean)
**Infinity Gauntlet** (Eevee, 85k tris, 38 meshes, flat diffuse colours):
- The glove body is ONE smooth subdivided mesh (22k tris); all armour is **separate overlapping pieces** on top of it.
- **Each finger = 3 hollow tapered tube segments + a rounded cap**, parented in a chain (knuckle -> middle -> tip) so each joint can be posed by rotating one object. Every segment **overlaps the next with a raised lip ring**, which hides the joint and reads as armour.
- The back plate is a raised panel with **recessed sockets**; the gem sits in a ring with a second ring around it. A pierced bracket frames the centre medallion.
- The cuff flares at the wrist; relief panels use a **Mirror** modifier; a **bead chain** (row of spheres) runs round the rim.
**Realtime muscles** (122 bones, 40k all-quad body): each finger = 3 chained bones from the hand; **helper bones** with Stretch To / Transform constraints driven by the forearm bulge the biceps and elbow (corrective shapes). Roblox R15 has no finger bones, so a glove's fingers are modelled in ONE fixed pose.
**Animated Book** (34 bones): one **Controller** bone drives everything: Limit Rotation limits are driven by expressions of the controller's rotation, Lattice + Shrinkwrap keep the page block in shape, and the page curl is baked to shape keys. Roblox analogue: one state value (e.g. "awakened" 0..1) drives every part procedurally.
**DeLorean** (560k tris, 49 meshes): crisp hard surface **without bevels** = smooth shading + **marked sharp edges + Edge Split** (42 objects); symmetric parts use Mirror; moving parts sit in an **empty hierarchy** (Master -> Extender -> Rotator -> Wheel); ~60 named materials are a **shared palette** reused across meshes; lights/LEDs are Emission materials, screens are glass.

Rules for Roblox gloves/gauntlets:
1. Build at the size of a **1x1-stud blocky forearm**; scale per axis at runtime from LowerArm.Size (avatars vary from 0.5 to 1.25 wide).
2. Glove (welded to Hand) and cuff (welded to LowerArm) are **separate MeshParts**: the wrist bends between them.
3. Fingers: segmented tubes with lips, one fixed relaxed curl. Glowing pieces (core lens) are separate **Neon** parts.
4. One MeshPart can carry several looks: give the parts different procedural materials, then **bake all of them into one atlas** (every material's active image node = the same image).
5. Left and right: model the left, mirror X for the right; the baked maps are shared.
