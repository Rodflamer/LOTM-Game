# R15 Rigify rig

A Rigify rig fitted to the exact Roblox R15 body (measured from Studio), driving grey R15 blocks.
Animate the Rigify controls in Blender, export, and the animation plays the same on any R15 character in Roblox.

## Files
| File | What |
|---|---|
| `R15_Rigify.blend` | The rig. Objects: `rig` (Rigify controls - animate this), `R15` (hidden bones named after the R15 parts), the 16 blocks, `metarig` (hidden source) |
| `r15_rest.json` | R15 part sizes/positions and joint frames measured in Studio |
| `build_r15_rigify.py` | Rebuilds the .blend from the JSON (`blender -b --factory-startup -P build_r15_rigify.py`) |
| `export_r15_anim.py` | Exports an action to a Luau builder |
| `verify_r15_rigify.py`, `make_test_wave.py` | Checks + the `TestWave` example action |
| `anims/` | Exported animations (`.lua` builder + `.json`) |

## Animating in Blender
1. Open `R15_Rigify.blend`. On the yellow bar click **Allow Execution** (runs Rigify's UI script).
2. Select `rig`, switch to **Pose Mode**. Press **N** → **Item / Rig** tabs for IK/FK switches and layers.
3. Arms/legs start in **FK** (`IK_FK` = 1.0). FK controls: `upper_arm_fk`, `forearm_fk`, `hand_fk`, `thigh_fk`, `shin_fk`, `foot_fk` (.L / .R); body: `torso`, `hips`, `chest`, `neck`, `head`. IK works too (set the slider to 0) — the export reads the final pose either way.
4. Make a new **Action** (Dope Sheet → Action Editor), name it (e.g. `Punch`), set its frame range, key poses. Scene runs at **60 fps**.
5. Conventions measured on this rig: on FK limbs **X negative swings forward**.

## Exporting to Roblox
```
blender -b R15_Rigify.blend --enable-autoexec -P export_r15_anim.py -- Punch ./anims 30
```
(30 = keyframes per second sampled; 15 is fine for most moves.) Then run `anims/Punch.lua` in Studio (command bar or Claude): it builds `ReplicatedStorage.CustomAnims.Punch` (KeyframeSequence). Publish it from the Animation Editor or `KeyframeSequenceProvider` to get an animation ID.

## How exact it is
Every joint is exported as a pure rotation about the real R15 joint (hips may also move), solved from the blocks: `T = (Part0·C0)⁻¹·(Part1·C1)`. Verified 2026-11-17 with `TestWave`: limb movement in Roblox matched Blender within ~0.1 stud on a 3.4-stud arm swing. The default R15 body's own rest data is off by up to ~0.08 studs per joint, so the Blender preview can show tiny gaps at extreme poses; the Roblox result stays connected.
