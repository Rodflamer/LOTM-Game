# X-Gloves moveset v4: design for approval (2026-11-21, Phase 2)

This is a draft. Nothing below is built yet. Say what to change, cut or rename before I build it.

Sources:
- the moves video (S9DSGts98i8): about 24 skills shown across Dying Will / Hyper / Ultimate;
- the hand-VFX video (Jx9_IS6OotY);
- your VFX sheet;
- Tekken plus Roblox battlegrounds games (TSB, Jujutsu Shenanigans) for systems;
- what the gloves already have (X-Burner, Burning Axle, Zero Point, Cyclone, Nova, Volley, Flight).

Names are inspired by the video's skills, not copied. Moves that already exist keep their current names.

## States
| State | How | Feel |
|---|---|---|
| **Base** | default | Calm and exact. The "X-Glove" side: thrusters, precision, ice, small clean flames. **10 abilities.** |
| **Dying Will Mode** | B (cutscene) | Aggressive. Huge explosions, flame everywhere, faster flight. **11 abilities.** |
| **Ultimate Dying Will Mode** | N while in Dying Will (cutscene) | The final form. **No moves yet**, just the look, the cutscene and stat boosts (more damage, faster flight). B steps back down. |

## Systems that apply to every move
- **Charge:** most moves are HOLD to charge, release to fire. More charge = more damage, bigger size, longer reach. A charge bar shows by the hand and flashes when full. Tapping fires the minimum version.
- **Air variants:** every move has a flight/air version (listed per move). It's picked automatically when you're flying or airborne.
- **Cooldown bars:** one bar per move, for both states, on the left HUD. They switch sets when the state changes.
- **Ground wind pressure** (your wind emitters, scaled to how hard the flame pushes):
  - takeoff and landing gusts;
  - the X-Burner's rear palm pressing the ground;
  - stomps and slams;
  - flying low over the ground pushes a wake;
  - big blasts flatten a ring outward.
- **Tekken / fighting-game rules:**
  - every hit has hitstun and hitstop;
  - launchers start air combos;
  - air hits apply gravity scaling (each air hit floats the target a little less, so combos end);
  - a slam gives a floor bounce (one per combo);
  - wall splat if knocked into a wall;
  - every big move has recovery frames (punishable if it misses);
  - an input buffer;
  - no forward drift unless you hold forward.

## BASE: 10 abilities (calm)
| Key | Move | Ground | Air variant | Charge |
|---|---|---|---|---|
| Z | **X-Burner** (rebuilt like your E beam) | Rear palm braces, front palm fires a sustained beam that **follows the mouse** for 1.5-3.5 s. A recoil gust presses the ground. | Fires downward-forward; the recoil lifts you. | Yes: width, length, duration |
| X | **Burning Axle** | Jet-dash in and blast point-blank. | **Axle Dive**: a diagonal dive punch toward the ground. | Yes: dash length, blast size |
| C | **Sky Step** | A palm-thruster burst in any WASD direction, 2 charges, a short dodge window. | Air burst (also the air dodge). | No |
| V | **Zero Point Seal** | A cold-flame cone freezes the target in ice. | **Frost Drop**: freezes below you and drops the target. | Yes: cone size, freeze time |
| Q | **Sky Guard** | Hold: a calm flame shell blocks. A perfectly timed press parries and stuns the attacker. | Same, in the air. | No (hold) |
| E | **Harmony Pulse** | A ring of calm flame pushes everyone back and slows them. | A downward ring that slams floating enemies. | Yes: radius |
| R | **Cross Cannon** | One compressed flame shot, fast and long range. | 3 quick shots. | Yes: size, pierce |
| T | **Thruster Rise** | Palm-jet uppercut that LAUNCHES the target and carries you up after it (air-combo starter). | **Spiral Drill**: a spinning dive kick down. | Yes: height |
| G | **Pressure Stomp** | Both palms jet into the ground; a wind-pressure shockwave knocks up everyone nearby. | **Meteor Fall**: jets straight down, crater on landing. | Yes: radius, knock-up |
| H | **Breakthrough Absorb** | A short counter stance: absorbs a flame or energy hit and stores it. The next move hits 50% harder. | Same. | No |
| F | Flight | | | |
| B | Enter Dying Will Mode | | | |

## DYING WILL MODE: 11 abilities (aggressive, exaggerated)
| Key | Move | Ground | Air variant | Charge |
|---|---|---|---|---|
| Z | **Twin Burner** | Both palms fire; two beams cross and detonate in a giant X-shaped explosion. Rear palms brace in a wide stance, and the ground tears up under the recoil. | Fired diagonally down from the sky; the explosion floods the ground. | Yes, 0.5-3 s: everything scales |
| X | **Big Bang Axle** | The jet-dash ends in a huge point-blank explosion that leaves a crater. | **Comet Axle**: a sky-to-ground dive with the same explosion. | Yes |
| C | **Hyper Stream** | A spinning flame vortex round you pulls enemies in, lifts them and blows them out (rework of Cyclone). | An aerial vortex that drags flying enemies. | Yes: radius, pull |
| V | **Nova Fist** | The fist swells into a sun, then a jet-dash detonation. | A diving Nova. | Yes |
| Q | **Flame Mantle** | A mantle of flame wraps you for 4 s: reflects projectiles and burns attackers. | Same. | No |
| E | **Gauntlet Overdrive** | The gloves overheat: the next 4 hits each explode. | Same. | No |
| R | **Sky Volley** | Six palm shots at the target in front. | Rains down from above. | Yes: shot count 4-8 |
| T | **Rising Sun** | A jet uppercut into the sky, then a PILLAR of flame erupts under the target, with flame rings round it (like your VFX sheet's pillars). | **Sunfall**: a pillar fired straight down. | Yes: pillar height |
| G | **Eruption** | Leap and slam: the ground cracks into lava lines and flame spikes burst up in a ring, with fire smoke clouds (your sheet's middle panel). | Dive from the sky into the same eruption. | Yes: radius |
| H | **Condensed Burner** | A thin, hyper-compressed beam: instant, pierces everything in a line, a long-range snipe. | Same. | Yes: damage |
| Y | **Oath Flame** | A 6 s power-up: all moves +30% damage and size, flames burn brighter. Long cooldown. | Same. | No |
| F | Hyper Flight (35% faster) | | | |
| B / N | Calm down / enter Ultimate | | | |
| Passive | Hyper Intuition (kept) | Punches lock on; one hit every 6 s is slipped. | | |

## Combat strings (Phase 4, listed so it fits)
Scythe-style system: VFX kept small, as you asked.
- **M1:** a 5-hit string. Hit 4 changes with input: holding Space = launcher, holding S = knockback ender.
- **M2** (shift-lock only): a heavy fire-palm string.
- **M1+M2:** launcher (Ascension-style).
- **Air M1:** a 4-hit air combo.
- **Air M2:** slam (floor bounce).
- Based on your VFX sheet: a small fist flash plus a fire streak on the punch, and one fire burst on the finisher only.

## Cutscenes
- **Base -> Dying Will:** the camera cuts in on the forehead, the flame ignites, the gloves change, and a flame burst throws a wind ring across the ground.
- **Dying Will -> Ultimate:** dark screen, the flame turns deep and pure, the ring glows, an orbiting camera shot, then a big pressure wave.
- **Calm down:** a short exhale, and the flames go out from the head down.
Each one is 1.5-2.5 s. Only the player transforming gets the camera cut; everyone else sees the effects.

## Questions for you
1. Is 10 base / 11 Dying Will OK, or do you want Dying Will at 12 (one more key)?
2. Is N to enter Ultimate OK?
3. Any moves to swap or rename?
