# Shock-Ram

PAUSED 2026-11-24. Original electric ram gauntlets for "script testingg" (place v546). Full notes: Obsidian `Weapons/Shock-Ram`.

## Stages
| Stage | What | State |
|---|---|---|
| 1 | Coil meter, Ram String (M1), arm animation, arcs, sounds | **Built** (place v546) |
| 2 | Hammer Shot, Triple Tap, Recoil Step | Not started |
| 3 | Pile Driver, Live Wire, Brace | Not started |
| 4 | Overload, air versions, two-player test, balance | Not started |

## Coils (the resource)
Landed punches light coils, moves spend them. A move without enough coils still works, minus the electric part. Built: +1 per punch that lands, max 8, drains 1 every 2 s after 6 s without a hit. Still to build: spending, and +2 per blocked hit on Brace.

## The moves still to build
| Key | Move | What happens | Coils | Damage | Cooldown | Stage |
|---|---|---|---|---|---|---|
| M2 | Hammer Shot | Hold to wind the drum, then one heavy lunging punch | 2 | 14 to 24 | 5 s | 2 |
| Z | Triple Tap | Rams fire one at a time, each a short stun | 3 | 6 + 6 + 10 | 7 s | 2 |
| C | Recoil Step | Fire the rams at the ground to launch yourself any way | 1 | - | 3 s | 2 |
| X | Pile Driver | Leap and slam both fists down; the rams crack the ground | 3 | 22 | 10 s | 3 |
| V | Live Wire | Plant a fist; arcs jump to up to three nearby targets | 4 | 12 each | 12 s | 3 |
| Q | Brace | Crossed arms; each blocked hit lights coils | +2 | - | 4 s | 3 |
| R | Overload | All eight coils: a rush of punches, then both drums fire at once | 8 | 45 | 25 s | 4 |

Air versions (stage 4): M2 dives, X is a straight drop, C works once per jump. All numbers are starting points.

## Rules for the rest
- The hardware does the acting: drum spin, ram stroke, coil lights, vents.
- Electricity = short violet arcs between ram heads and on the target. No trails, circles, smoke or line before punches; nothing blown out to white; wind only from the user's own emitters.
- Server decides hits, damage and coils; every client draws. Game feel on every hit.
- Film each stage on the test dummy before starting the next.

`roblox/*.luau` are exact copies of the Studio scripts. `roblox/make_data.py` writes a generated copy only (`ShockRamRigData.generated.luau`).
