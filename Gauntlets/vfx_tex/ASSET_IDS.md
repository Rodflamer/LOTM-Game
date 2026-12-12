# X-Gloves VFX textures (uploaded 2026-11-20, from the SyphoDev pack)
| File | Asset id | Use |
|---|---|---|
| xg_flame_loop_4x4.png (fire_loop_soft_01) | 71642922117876 | hand / palm flames (Grid4x4 Loop) |
| xg_flame_burst_4x4.png (fire_burst_soft_04) | 71848928508868 | bursts, impacts (Grid4x4 OneShot) |
| xg_wind_gust_4x4.png (wind_gust_glow_02) | 105086138037264 | wind gusts (Grid4x4 OneShot) |
| xg_embers_8x8.png (embers_rise_glow_00) | 123655507828776 | embers (Grid8x8) |
| xg_beam_streaks.png (speed_streaks_glow_02) | 93771141522849 | wind streak beams |
| xg_beam_sine.png (sine_glow_02) | 134019943583054 | wind spiral beams round the forearm |
| xg_beam_fire.png (fire_trail_soft_02, pre-coloured) | 71285916188180 | flamethrower jet beams |

## Pew-style fire rework (2026-11-21) - vfx_tex/pew_style/make_pew_fire.py
- pewflame_4x4 136255468090954 (looping flame clump, colour baked: white core -> butter -> gold -> thin orange edge)
- pewburst_4x4 120848560427846 (one-shot fire burst)
- crescent 106318558216273 (thin tapered arc, white; tint with Color)
- streak 82895092147127 (long thin spark, vertical; VelocityParallel needs Rotation 90)
- wisp_4x4 134992611199214 (black smoke strands, one-shot)
- smoke_4x4 84516901295112 (soft grey puff, one-shot; tint with Color)
- firestrip 100316640081425 (tileable flamethrower beam strip)
- glow: reuse toonglow 118734239312179 (Fireball v2)
